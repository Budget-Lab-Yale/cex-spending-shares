/* Delta comparisons
Computes spending gaps (deltas) between pairs of household groups for each
year, 2000-2025: income decile 10 vs. 1, spending decile 10 vs. 1, income
decile 10 vs. 9, homeowners vs. everyone else, and ages 45-54 vs. 55-65.
Each delta is the difference in mean annual spending divided by mean spending
across all households. Results go to working-data/deltas.xlsx, one sheet per
comparison. Uses the full quarterly CEX data for the mo_scope weights.

Each sheet has three measures:
  delta           - the gap in units of that year's average household spending
  dollar_val      - the gap in that year's own dollars (delta * that year's avg spending)
  dollar_val_2025 - the same gap in 2025 dollars, inflated with CPI-U
                    (dollar_val * CPI_2025 / CPI_t)
*/

clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

use "raw-data/cex-all-years-full.dta", clear


	// Population weight, BLS PUMD guide section 6.3. mo_scope is how many of the
	// interview's three reference months fall in this calendar year;
	// pop = (wgt/4) * (mo_scope/3).
		destring qintrvmo, replace
		gen mo_scope = .
			replace mo_scope = 0 if qintrvmo == 1 & inlist(survey_marker, 1, 2, 3, 4)
			replace mo_scope = 1 if qintrvmo == 2 & inlist(survey_marker, 1, 2, 3, 4)
			replace mo_scope = 2 if qintrvmo == 3 & inlist(survey_marker, 1, 2, 3, 4)
			replace mo_scope = 3 if qintrvmo > 3  & inlist(survey_marker, 1, 2, 3, 4)

			replace mo_scope = 3 if qintrvmo == 1 & survey_marker == 5
			replace mo_scope = 2 if qintrvmo == 2 & survey_marker == 5
			replace mo_scope = 1 if qintrvmo == 3 & survey_marker == 5

			
			gen pop = .
			
			replace pop = (wgt/4)*(mo_scope/3)
			
			// eothentc has no cq/pq split; renamed and given a zero pq for consistency
			// with cleaning-and-merging (only totexpcq is used here)
			rename eothentc eothentcq
			gen eothentpq = 0

			// Calendar-year total spending, BLS website method:
			// markers 2-4: cq + pq; marker 5: pq only; marker 1: cq only
			local expen_vars totexpcq

		foreach x of varlist `expen_vars' {
		local pqvar = subinstr("`x'", "cq", "pq", .)
		
		gen `x'_website = .
			replace `x'_website = `x' + `pqvar' if inlist(survey_marker, 2, 3 ,4)
			replace `x'_website = `pqvar' if survey_marker == 5
			replace `x'_website = `x' if survey_marker == 1


		}

		// Income and spending deciles, computed within each year so that nominal
		// growth does not push later years into the top decile
		gen decile_inc = .
		gen decile_exp = .
		levelsof year, local(yrs)
		foreach yr of local yrs {
			capture drop temp_dec
			xtile temp_dec = inc_no_kg [pw=pop] if year == `yr', nq(10)
			replace decile_inc = temp_dec if year == `yr'
			drop temp_dec
			xtile temp_dec = totexpcq_website [pw=pop] if year == `yr', nq(10)
			replace decile_exp = temp_dec if year == `yr'
			drop temp_dec
		}

		// Doing some calculations here for the numerical example in the article 
sum inc_no_kg if decile_inc == 10 & year == 2003 [aw = wgt], detail


				
	// Each calculation runs inside preserve/restore so the household data stays intact.
	// Every delta, by year:
	//   (mean spending of group 1 - mean spending of group 2) / mean spending of all households
	// where mean spending = weighted total spending / total population weight.

	// Denominator: mean spending across all households, by year
		preserve

			collapse (sum) pop, by(year)
						
			keep year pop
			
			tempfile pop_sum
			save `pop_sum', replace
			
		restore 
		
	preserve
			collapse (sum) *_website [pw = wgt], by(year)
						
			merge m:1 year using `pop_sum'
			drop _merge 
			
				gen ttl_avg_spending = totexpcq_website/pop
			
		forvalues yr = 2000/2025 {
			qui summarize ttl_avg_spending if year == `yr'
				local ttl_avg_spending_`yr' = r(mean)
		}
		
		
	
	
	// CPI-U, all items, U.S. city average, not seasonally adjusted, annual average
	import delimited "raw-data\CPIAUCNS.csv", clear 
		gen year = real(substr(observation_date, 1, 4))	
		
		collapse (mean) cpiaucns, by(year)
		
		// Keep 2000 onward so cpi_2000-cpi_2003 are defined
		drop if year < 2000
		
		forvalues yr = 2000/2025 {
			summarize cpiaucns if year == `yr', meanonly
			local cpi_`yr' = r(mean)
		}
		restore 

	// Income decile 10 vs. decile 1
	
		preserve
			collapse (sum) pop, by(year decile_inc)
			rename pop pop_decile_ttl
			
			drop if mi(decile_inc)
			tempfile pop_dec_sum 
			save `pop_dec_sum', replace 
			
		restore		
		
		preserve
			collapse (sum) *_website [pw = wgt], by(decile_inc year)

			merge m:1 decile year using `pop_dec_sum'
				drop _merge 

			// Mean annual spending per household in the group
			gen ttl_avg_spending = totexpcq_website/pop_decile
			
			drop if mi(decile_inc)
			
			sort year decile
			
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 1
				local dec1_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 10
				local dec10_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			gen dollar_val = .
			forvalues yr = 2000/2025 {
				replace delta = (`dec10_avg_spending_`yr'' - `dec1_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
				
			forvalues yr = 2000/2025 {
				replace dollar_val = delta * (`ttl_avg_spending_`yr'') if year == `yr'
				}
			
			// Same gap in 2025 dollars (CPI-U)
			gen dollar_val_2025 = .
			forvalues yr = 2000/2025 {
				replace dollar_val_2025 = dollar_val * (`cpi_2025' / `cpi_`yr'') if year == `yr'
				}
			
			// Check: ratio should be 1 in 2025 and > 1 in earlier years
			gen cpi_factor_check = dollar_val_2025 / dollar_val
			list year cpi_factor_check if inlist(year, 2000, 2003, 2025), noobs
			drop cpi_factor_check
			
			keep year delta dollar_val dollar_val_2025
			collapse (mean) delta dollar_val dollar_val_2025, by(year)
			
			export excel "working-data/deltas", sheet("dec10_v_dec1", replace)
		
		restore 
		
		
		
		/// Spending decile 10 vs. decile 1
		preserve
			collapse (sum) pop, by(year decile_exp)
			rename pop pop_decile_ttl
			
			drop if mi(decile_exp)
			tempfile pop_dec_sum 
			save `pop_dec_sum', replace 
			
		restore		
		
		preserve
			collapse (sum) *_website [pw = wgt], by(decile_exp year)

			merge m:1 decile year using `pop_dec_sum'
				drop _merge 

			// Mean annual spending per household in the group
			gen ttl_avg_spending = totexpcq_website/pop_decile
			
			drop if mi(decile_exp)
			
			sort year decile_exp
			
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_exp == 1
				local dec1_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_exp == 10
				local dec10_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			gen dollar_val = .
			forvalues yr = 2000/2025 {
				replace delta = (`dec10_avg_spending_`yr'' - `dec1_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
			
			forvalues yr = 2000/2025 {
				replace dollar_val = delta * `ttl_avg_spending_`yr'' if year == `yr'
				}
			
			// Same gap in 2025 dollars (CPI-U)
			gen dollar_val_2025 = .
			forvalues yr = 2000/2025 {
				replace dollar_val_2025 = dollar_val * (`cpi_2025' / `cpi_`yr'') if year == `yr'
				}
			
			keep year delta dollar_val dollar_val_2025
			collapse (mean) delta dollar_val dollar_val_2025, by(year)
			export excel "working-data/deltas", sheet("dec10_v_dec1_expen", replace)

		
		restore 
		
		
		
		// Income decile 10 vs. decile 9
		preserve
			collapse (sum) pop, by(year decile_inc)
			rename pop pop_decile_ttl
			
			drop if mi(decile_inc)
			tempfile pop_dec_sum 
			save `pop_dec_sum', replace 
			
		restore		
		
		
		preserve
			collapse (sum) *_website [pw = wgt], by(decile_inc year)

			merge m:1 decile year using `pop_dec_sum'
				drop _merge 

			// Mean annual spending per household in the group
			gen ttl_avg_spending = totexpcq_website/pop_decile
			
			drop if mi(decile_inc)
			
			sort year decile
			
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 9
				local dec9_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 10
				local dec10_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			gen dollar_val = .
			forvalues yr = 2000/2025 {
				replace delta = (`dec10_avg_spending_`yr'' - `dec9_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
				
			forvalues yr = 2000/2025 {
				replace dollar_val = delta * (`ttl_avg_spending_`yr'') if year == `yr'
				}
			
			// Same gap in 2025 dollars (CPI-U)
			gen dollar_val_2025 = .
			forvalues yr = 2000/2025 {
				replace dollar_val_2025 = dollar_val * (`cpi_2025' / `cpi_`yr'') if year == `yr'
				}

			keep year delta dollar_val dollar_val_2025
			collapse (mean) delta dollar_val dollar_val_2025, by(year)

			export excel "working-data/deltas", sheet("dec10_v_dec9", replace)
		
		restore 
		
		
		
		
		// Homeowners vs. everyone else (housecl 1 vs. 2)
		preserve
			collapse (sum) pop, by(year housecl)
			rename pop pop_house
			
			drop if mi(housecl)
			tempfile pop_home 
			save `pop_home', replace 
			
		restore		
		
		preserve
			collapse (sum) *_website [pw = wgt], by(housecl year)

			merge m:1 housecl year using `pop_home'
				drop _merge 

			// Mean annual spending per household in the group
			gen ttl_avg_spending = totexpcq_website/pop_house
			
			drop if mi(housecl)
			
			sort year housecl
			
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & housecl == 1
				local owns_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & housecl == 2
				local other_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			gen dollar_val = .
			forvalues yr = 2000/2025 {
				replace delta = (`owns_avg_spending_`yr'' - `other_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
				
			forvalues yr = 2000/2025 {
				replace dollar_val = delta * `ttl_avg_spending_`yr'' if year == `yr'
				}
			
			// Same gap in 2025 dollars (CPI-U)
			gen dollar_val_2025 = .
			forvalues yr = 2000/2025 {
				replace dollar_val_2025 = dollar_val * (`cpi_2025' / `cpi_`yr'') if year == `yr'
				}
			
			keep year delta dollar_val dollar_val_2025
			collapse (mean) delta dollar_val dollar_val_2025, by(year)
			export excel "working-data/deltas", sheet("own_v_rent", replace)

		
		restore 	
		
		
			// Ages 45-54 vs. 55-65. The sample is cut to ages 45-65 for this last
			// comparison; the denominator is still mean spending across all
			// households. The owns_/other_ local names are reused from the block above.
			keep if age >= 45 & age <= 65

		gen in_range = 1 if age >= 45 & age <= 54
			replace in_range = 0 if mi(in_range)


				// Population weight by age group
		preserve
			collapse (sum) pop, by(year in_range)
			rename pop pop_age
			
			drop if mi(in_range)
			tempfile pop_age 
			save `pop_age', replace 
			
		restore		
		
		preserve
			collapse (sum) *_website [pw = wgt], by(in_range year)

			merge m:1 in_range year using `pop_age'
				drop _merge 

			// Mean annual spending per household in the group
			gen ttl_avg_spending = totexpcq_website/pop_age
			
			drop if mi(in_range)
			
			sort year in_range
			
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & in_range == 1
				local owns_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2000/2025 {
			quietly summarize ttl_avg_spending if year == `yr' & in_range == 0
				local other_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			gen dollar_val = .
			forvalues yr = 2000/2025 {
				replace delta = (`owns_avg_spending_`yr'' - `other_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
				
			forvalues yr = 2000/2025 {
				replace dollar_val = delta * `ttl_avg_spending_`yr'' if year == `yr'
				}
			
			// Same gap in 2025 dollars (CPI-U)
			gen dollar_val_2025 = .
			forvalues yr = 2000/2025 {
				replace dollar_val_2025 = dollar_val * (`cpi_2025' / `cpi_`yr'') if year == `yr'
				}
			
			keep year delta dollar_val dollar_val_2025
			collapse (mean) delta dollar_val dollar_val_2025, by(year)
			export excel "working-data/deltas", sheet("age_45_65", replace)