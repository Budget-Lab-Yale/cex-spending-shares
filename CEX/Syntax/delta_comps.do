clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"

use "raw-data/cex-all-years.dta", clear

drop decile
	// calculating the new weight according to Section 6.3 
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
			
		xtile decile_inc = inc_no_kg [pw=pop], nq(10)
		xtile decile_exp = totexpcq [pw=pop], nq(10)   // total spending in this quarter

					
			// this is just for completeness
			rename eothentc eothentcq
			gen eothentpq = 0
			
			local expen_vars totexpcq

		foreach x of varlist `expen_vars' {
		local pqvar = subinstr("`x'", "cq", "pq", .)
		
		gen `x'_website = .
			replace `x'_website = `x' + `pqvar' if inlist(survey_marker, 2, 3 ,4)
			replace `x'_website = `pqvar' if survey_marker == 5
			replace `x'_website = `x' if survey_marker == 1
		

		}
		
	
			
	// have to nest all calculations in preserves and restores 
	
	
	// first difference: ((avg spending of top decile) - (avg spending of bottom decile))/(avg total spending)

	// DENOMINATOR (FOR ALL CALCULATIONS)
		preserve

			collapse (sum) pop, by(year)
						
			keep year pop
			
			tempfile pop_sum
			save `pop_sum', replace
			
		restore 
		
		// There is no real documentation on how to do the shares. Going with general intuition

		
		preserve
			collapse (sum) *_website [pw = wgt], by(year)
						
			merge m:1 year using `pop_sum'
			drop _merge 
			
				gen ttl_avg_spending = totexpcq_website/pop
			
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr'
				local ttl_avg_spending_`yr' = r(mean)
		}
		
		
	restore 
	
	
	// NUMERATOR
	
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

			// annual spending for each category
			gen ttl_avg_spending = totexpcq_website/pop_decile
			
			drop if mi(decile_inc)
			
			sort year decile
			
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 1
				local dec1_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 10
				local dec10_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			forvalues yr = 2001/2024 {
				replace delta = (`dec10_avg_spending_`yr'' - `dec1_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
			
			keep year delta 
			collapse (mean) delta, by(year)
			
			export excel "working-data/deltas", sheet("dec10_v_dec1", replace)
		
		restore 
		
		
		
		/// Deciles of expenditures 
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

			// annual spending for each category
			gen ttl_avg_spending = totexpcq_website/pop_decile
			
			drop if mi(decile_exp)
			
			sort year decile_exp
			
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_exp == 1
				local dec1_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_exp == 10
				local dec10_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			forvalues yr = 2001/2024 {
				replace delta = (`dec10_avg_spending_`yr'' - `dec1_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
			
			keep year delta 
			collapse (mean) delta, by(year)
			export excel "working-data/deltas", sheet("dec10_v_dec1_expen", replace)

		
		restore 
		
		
		
		// for deciles 9 and 10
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

			// annual spending for each category
			gen ttl_avg_spending = totexpcq_website/pop_decile
			
			drop if mi(decile_inc)
			
			sort year decile
			
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 9
				local dec9_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & decile_inc == 10
				local dec10_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			forvalues yr = 2001/2024 {
				replace delta = (`dec10_avg_spending_`yr'' - `dec1_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
			
			keep year delta 
			collapse (mean) delta, by(year)
			
			export excel "working-data/deltas", sheet("dec10_v_dec9", replace)
		
		restore 
		
		
		
		
		// home owners and non home owners 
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

			// annual spending for each category
			gen ttl_avg_spending = totexpcq_website/pop_house
			
			drop if mi(housecl)
			
			sort year housecl
			
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & housecl == 1
				local owns_avg_spending_`yr' = r(mean)
			}
		
		forvalues yr = 2001/2024 {
			quietly summarize ttl_avg_spending if year == `yr' & housecl == 2
				local other_avg_spending_`yr' = r(mean)
			}
			
		
			gen delta = .
			forvalues yr = 2001/2024 {
				replace delta = (`owns_avg_spending_`yr'' - `other_avg_spending_`yr'')/(`ttl_avg_spending_`yr'') if year == `yr'
				}
			
			keep year delta 
			collapse (mean) delta, by(year)
			export excel "working-data/deltas", sheet("own_v_rent", replace)

		
		restore 	
		
		
		