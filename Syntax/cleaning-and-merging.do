/* Cleaning and merging 
Author: Melody HG

Stacks the CEX interview (FMLI) files for 2000-2025, builds calendar-year
spending with the BLS method, and collapses it into means and shares for all
households and by income decile. The output feeds the replication tables and
the time-series graphs.

*/

clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"

// Each calendar year needs five FMLI files: that year's Q1 ("1x") file, its
// Q2-Q4 files, and the next year's Q1 file, since every interview asks about
// the previous three months. The raw folders keep the BLS layout, and one loop
// builds the file names for every year.

	// append_upper: appends an FMLI file after upper-casing its variable names,
	// because variable-name case differs across years.
	cap program drop append_upper
program define append_upper
	args filepath
	preserve
	use "`filepath'", clear
	rename *, upper
	tempfile tmp
	save `tmp', replace
	restore
	append using `tmp'
end

forvalues x = 0/25 {
	
		local prev_yr = `x'-1
		local next_yr = `x'+1
		// Stack the five files for year `x'. survey_marker records the source file:
		// 1 = this year's Q1, 2-4 = Q2-Q4, 5 = next year's Q1. The folder and file
		// names change format across years, hence the separate branches. From 2020
		// on, Q1 comes from the previous year's folder (fmliYY1), which has no 1x file.
		
	if `x' >= 20 & `x' <= 25 {
		use "raw-data\intrvw`prev_yr'\fmli`x'1", clear
			rename *, upper
			gen survey_marker = 1
			
		append_upper "raw-data\intrvw`x'\fmli`next_yr'1"
		replace survey_marker = 5 if mi(survey_marker) 
		
		append_upper "raw-data\intrvw`x'\fmli`x'2"
		replace survey_marker = 2 if mi(survey_marker)
		
		append_upper "raw-data\intrvw`x'\fmli`x'3"
		replace survey_marker = 3 if mi(survey_marker)

		append_upper "raw-data\intrvw`x'\fmli`x'4"
		replace survey_marker = 4 if mi(survey_marker)
			gen year = "20`x'"

	}
	
	if `x' >= 10 & `x' < 20 {
		use "raw-data\intrvw`x'\fmli`x'1x", clear
			rename *, upper
			gen survey_marker = 1
		
		append_upper "raw-data\intrvw`x'\fmli`next_yr'1"
		replace survey_marker = 5 if mi(survey_marker) 
		
		append_upper "raw-data\intrvw`x'\fmli`x'2"
		replace survey_marker = 2 if mi(survey_marker)
		
		append_upper "raw-data\intrvw`x'\fmli`x'3"
		replace survey_marker = 3 if mi(survey_marker)

		append_upper "raw-data\intrvw`x'\fmli`x'4"
		replace survey_marker = 4 if mi(survey_marker)
			gen year = "20`x'"

	}
	
		if `x' == 9 {
			use "raw-data\intrvw0`x'\fmli0`x'1x", clear
				rename *, upper
				gen survey_marker = 1
		
			append_upper "raw-data\intrvw0`x'\fmli`next_yr'1"
				replace survey_marker = 5 if mi(survey_marker) 
		
			append_upper "raw-data\intrvw0`x'\fmli0`x'2"
				replace survey_marker = 2 if mi(survey_marker)
		
			append_upper "raw-data\intrvw0`x'\fmli0`x'3"
				replace survey_marker = 3 if mi(survey_marker)

			append_upper "raw-data\intrvw0`x'\fmli0`x'4"
				replace survey_marker = 4 if mi(survey_marker)
				gen year = "200`x'"
			
		}
	
		if `x' <= 8 {
			use "raw-data\intrvw0`x'\fmli0`x'1x", clear
				rename *, upper
				gen survey_marker = 1
		
			append_upper "raw-data\intrvw0`x'\fmli0`next_yr'1"
				replace survey_marker = 5 if mi(survey_marker) 
		
			append_upper "raw-data\intrvw0`x'\fmli0`x'2"
				replace survey_marker = 2 if mi(survey_marker)
		
			append_upper "raw-data\intrvw0`x'\fmli0`x'3"
				replace survey_marker = 3 if mi(survey_marker)
			
			append_upper "raw-data\intrvw0`x'\fmli0`x'4"
				replace survey_marker = 4 if mi(survey_marker)
				gen year = "200`x'"

		}
	

		tab survey_marker, m
		
	if `x' == 24 {
		// 2024 calls food at home GROCERCQ; rename it to match earlier years
		capture rename GROCERCQ FDHOMECQ 
	}
	
	if `x' <= 3 {
		rename FINCBTAX FINCBTXM
	}
	
	if `x' < 10 {
		tempfile year_200`x'
		save `year_200`x'', replace
	}
	else {
		tempfile year_20`x'
		save `year_20`x'', replace
	}
	
}

clear
// Build the spending measures and decile summaries one year at a time

forvalues yr = 2000/2025 {
	use `year_`yr'', clear	
	
	rename *, lower
	tostring newid, replace 
	
	sum fincbtxm, detail

	// Income (fincbtxm) is used as reported, following question 41 of the BLS CE Q&A.
	// Open question: whether negative-income households should be placed in higher
	// deciles based on their spending.

	// Old approach, kept for reference: fixed income cutpoints from the BLS tables.
	// Deciles are now computed from the data with xtile below.
	/*
	gen cutpoints = .
		replace cutpoints = 15000 if _n == 1
		replace cutpoints = 30000 if _n == 2
		replace cutpoints = 40000 if _n == 3
		replace cutpoints = 50000 if _n == 4
		replace cutpoints = 70000 if _n == 5
		replace cutpoints = 100000 if _n == 6
		replace cutpoints = 150000 if _n == 7
		replace cutpoints = 200000 if _n == 8
		*/

				
	// Population weight, BLS PUMD guide section 6.3. mo_scope is how many of the
		// interview's three reference months fall in this calendar year;
		// pop = (finlwt21/4) * (mo_scope/3).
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
			
			replace pop = (finlwt21/4)*(mo_scope/3)
			
			
		//	bysort decile: egen denominator = total(pop)
		//	tab denominator,m
			
						
			xtile decile = fincbtxm [pw=pop], nq(10)
			
			// Negative-income households are dropped after deciles are assigned
			drop if fincbtxm < 0
			
			
	/*				
		tempfile `yr'_dta
		save ``yr'_dta', replace 
		
				// Disabled: merges in deciles imputed for negative-income households in
				// "fixing stuff.do", which predicts their decile from their spending.

	if `yr' >= 2015 {
		use "working-data/fixed-stuff/neg_inc_newid", clear 
		keep if year == "`yr'" 
		merge 1:m newid fincbtxm totexpcq totexppq using ``yr'_dta'
		
		replace decile = dec_pred_log_ttl if !missing(dec_pred_log_ttl) & decile != dec_pred_log_ttl		
		tablist decile dec_pred_log_ttl
		drop dec_pred_log_ttl _merge
	}
	
		else {
			
			keep if fincbtxm < 0 & mi(newid)
			tempfile `yr'_neg_inc
			save ``yr'_neg_inc', replace
			
			
			use "working-data/fixed-stuff/neg_inc_no_newid", clear
			keep if year == "`yr'"
			merge 1:1 fincbtxm totexpcq totexppq using ``yr'_neg_inc'
			
			append using ``yr'_dta'
			
			replace decile = dec_pred_log_ttl if !missing(dec_pred_log_ttl) & decile != dec_pred_log_ttl			
			tablist decile dec_pred_log_ttl if fincbtxm < 0
			drop dec_pred_log_ttl _merge

		}
*/
			
		// Calendar-year spending, BLS website method (the *_website variables):
			//   markers 2-4 (Q2-Q4 files): current + previous quarter (cq + pq)
			//   marker 5 (next year's Q1): previous quarter only (pq)
			//   marker 1 (this year's Q1): current quarter only (cq)

			// eothentc has no cq/pq split; renamed and given a zero pq so it fits the loop
			rename eothentc eothentcq
			gen eothentpq = 0
			
			local expen_vars fdhomecq fdawaycq alcbevcq houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq apparcq transcq cartkncq cartkucq gasmocq mainrpcq vehfincq vrntlocq vehinscq pubtracq healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq pettoycq eothentcq perscacq readcq educacq tobacccq misc1cq cashcocq perinscq lifinscq totexpcq

		foreach x of varlist `expen_vars' {
		local pqvar = subinstr("`x'", "cq", "pq", .)
		
		gen `x'_website = .
			replace `x'_website = `x' + `pqvar' if inlist(survey_marker, 2, 3 ,4)
			replace `x'_website = `pqvar' if survey_marker == 5
			replace `x'_website = `x' if survey_marker == 1
		

		}
		
		xtile decile_expen = totexpcq_website [pw=pop], nq(10)
		
		// Means and shares are computed for all households (saved as decile 0) and
		// by decile. Start with the total population weight.
		preserve 
			collapse (sum) pop 
			gen merge_key = 1 
			
			tempfile pop_sum 
			save `pop_sum', replace
		restore 
		

		/// Mean annual income: fincbtxm is already annual, so it is only weighted by pop (BLS formulas)
		preserve
			gen fincbtxm_wtd = fincbtxm * pop

			collapse (sum) fincbtxm_wtd pop
			
			local ttl_inc = fincbtxm_wtd[1]
			gen fincbtxm_annual = fincbtxm_wtd / pop
			
			keep *_annual 
			gen merge_key = 1
			
			tempfile fin_annual
			save `fin_annual', replace
		restore 
		
		// BLS does not document expenditure shares. Each category's mean is divided by
		// mean income (_share_inc) and by mean total spending (_share_expen).

		
		
		preserve
			collapse (sum) *_website [pw = finlwt21]
			local total_expen = totexpcq_website[1]
	
			gen merge_key = 1 
			
			merge m:1 merge_key using `pop_sum'
			drop _merge
			merge m:1 merge_key using `fin_annual'
			drop _merge 
			
			foreach x of varlist *_website {
				gen `x'_annual = `x'/pop
			}
			
			foreach x of varlist *_website {
				gen `x'_share_inc = `x'_annual/fincbtxm_annual
			}
		
			foreach x of varlist *_website {
				gen `x'_share_expen = `x'_annual/totexpcq_website_annual
			}
			

			gen decile = 0
			keep *_annual *_share_* decile totexpcq_*

			
			tempfile ttl_means
			save `ttl_means', replace
		restore

		
		
		
		
		preserve 
		
			* ===== 1. Durable vs Nondurable =====
			local durable furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website cartkncq_website cartkucq_website textilcq_website owndwecq_website
			local nondurable fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website readcq_website ntlgascq_website elctrccq_website allfulcq_website

			* ===== 2. Survival vs Luxury =====
			local survival fdhomecq_website owndwecq_website proptxcq_website mrpinscq_website ntlgascq_website elctrccq_website allfulcq_website telephcq_website watrpscq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website healthcq_website hlthincq_website medsrvcq_website cartkncq_website cartkucq_website vehinscq_website vehfincq_website pubtracq_website perinscq_website lifinscq_website perscacq_website textilcq_website
			local luxury fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website entertcq_website feeadmcq_website eothentcq_website pettoycq_website readcq_website domsrvcq_website othlodcq_website vrntlocq_website

			* ===== 3. Consumption (Goods) vs Service =====
			local consumption fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website readcq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website ntlgascq_website elctrccq_website allfulcq_website cartkncq_website cartkucq_website textilcq_website watrpscq_website
			local service entertcq_website mainrpcq_website vehfincq_website vrntlocq_website vehinscq_website pubtracq_website healthcq_website hlthincq_website medsrvcq_website feeadmcq_website eothentcq_website telephcq_website housopcq_website domsrvcq_website perinscq_website lifinscq_website mrpinscq_website othlodcq_website
			local neither_tax_transfer proptxcq_website cashcocq_website


			* Build a deduplicated master list (union removes repeats)
			local alllist : list durable | nondurable
			local alllist : list alllist | survival
			local alllist : list alllist | luxury
			local alllist : list alllist | consumption
			local alllist : list alllist | service
			local alllist : list alllist | neither_tax_transfer

			collapse (sum) `alllist' [pw = finlwt21]
			
				egen services = rowtotal(`service')
				egen consumption = rowtotal(`consumption')
				egen luxury = rowtotal(`luxury')
				egen survival = rowtotal(`survival')
				egen durable = rowtotal(`durable')
				egen nondurable = rowtotal (`nondurable')
				
				gen merge_key = 1 
				keep services consumption luxury survival durable nondurable merge_key
				
				
				tempfile cat_ttls_`yr'
				save `cat_ttls_`yr'', replace
	
restore
	
	
	
		
		// ===== By expenditure decile =====
		// Same calculations as the income-decile section below, but households are
		// grouped by decile_expen (deciles of totexpcq_website) instead of income.
		// Runs inside preserve/restore so the income-decile section is unaffected;
		// the results are saved on their own as expen_dec_spending.

			/// Income by expenditure decile
		preserve
			gen fincbtxm_wtd = fincbtxm * pop

			collapse (sum) fincbtxm_wtd pop, by(decile_expen)

			gen fincbtxm_annual = fincbtxm_wtd / pop
			rename pop pop_decile_expen

			keep *_annual decile_expen fincbtxm_wtd pop_decile_expen

			tempfile fin_annual_dec_expen
			save `fin_annual_dec_expen', replace
		restore

		preserve
			collapse (sum) *_website [pw = finlwt21], by(decile_expen)

			merge 1:1 decile_expen using `fin_annual_dec_expen'
			drop _merge

			gen merge_key = 1

			merge m:1 merge_key using `cat_ttls_`yr''
			drop _merge merge_key

			// Mean annual spending per household, by category
			foreach x of varlist *_website {
				gen `x'_annual = `x'/pop_decile_expen
			}

			// Category spending as a share of the decile's mean income
			foreach x of varlist *_website {
				gen `x'_share_inc = `x'_annual/fincbtxm_annual
			}

			// Category spending as a share of the decile's mean total spending
			foreach x of varlist *_website {
				gen `x'_share_expen = `x'_annual/totexpcq_website_annual
			}

			// Category totals and each decile's share of them. The category locals
			// (durable, survival, ...) are the ones defined in the block above.
			egen services_ttl = rowtotal(`service')
			egen consumption_ttl = rowtotal(`consumption')
			egen luxury_ttl = rowtotal(`luxury')
			egen survival_ttl = rowtotal(`survival')
			egen durable_ttl = rowtotal(`durable')
			egen nondurable_ttl = rowtotal(`nondurable')

			foreach x in services consumption luxury survival durable nondurable {
				gen share_`x' = `x'_ttl/`x'
			}

			keep *_annual *_share_* share_* decile_expen totexpcq_* *_ttl fincbtxm_wtd

			// All-household row: ttl_means stores it as decile 0
			append using `ttl_means'
			replace decile_expen = 0 if decile == 0
			drop decile

			order decile_expen, first
			sort decile_expen

			gen year = `yr'

			// Each decile's share of all households' total spending and total income
			gen decile_share_expen = totexpcq_website/`total_expen'
			gen dec_inc_share = fincbtxm_wtd/`ttl_inc'

			tempfile expen_dec_`yr'
			save `expen_dec_`yr'', replace
		restore


		// ===== By income decile =====
				/// Same income calculation, by decile
		preserve
			gen fincbtxm_wtd = fincbtxm * pop

			collapse (sum) fincbtxm_wtd pop, by(decile)

			gen fincbtxm_annual = fincbtxm_wtd / pop
			rename pop pop_decile

			keep *_annual decile fincbtxm_wtd pop_decile


			tempfile fin_annual_decile
			save `fin_annual_decile', replace
		restore

			collapse (sum) *_website [pw = finlwt21], by(decile)

			merge m:1 decile using `fin_annual_decile'
			drop _merge

			gen merge_key = 1

			merge m:1 merge_key using `cat_ttls_`yr''
			drop _merge merge_key


			// Mean annual spending per household, by category
		foreach x of varlist *_website {
			gen `x'_annual = `x'/pop_decile
		}

			// Category spending as a share of the decile's mean income
		foreach x of varlist *_website {
			gen `x'_share_inc = `x'_annual/fincbtxm_annual
		}

			// Category spending as a share of the decile's mean total spending
			foreach x of varlist *_website {
				gen `x'_share_expen = `x'_annual/totexpcq_website_annual
		}


			local durable furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website cartkncq_website cartkucq_website textilcq_website owndwecq_website
			local nondurable fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website readcq_website ntlgascq_website elctrccq_website allfulcq_website

			* ===== 2. Survival vs Luxury =====
			local survival fdhomecq_website owndwecq_website proptxcq_website mrpinscq_website ntlgascq_website elctrccq_website allfulcq_website telephcq_website watrpscq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website healthcq_website hlthincq_website medsrvcq_website cartkncq_website cartkucq_website vehinscq_website vehfincq_website pubtracq_website perinscq_website lifinscq_website perscacq_website textilcq_website
			local luxury fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website entertcq_website feeadmcq_website eothentcq_website pettoycq_website readcq_website domsrvcq_website othlodcq_website vrntlocq_website

			* ===== 3. Consumption (Goods) vs Service =====
			local consumption fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website readcq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website ntlgascq_website elctrccq_website allfulcq_website cartkncq_website cartkucq_website textilcq_website watrpscq_website
			local service entertcq_website mainrpcq_website vehfincq_website vrntlocq_website vehinscq_website pubtracq_website healthcq_website hlthincq_website medsrvcq_website feeadmcq_website eothentcq_website telephcq_website housopcq_website domsrvcq_website perinscq_website lifinscq_website mrpinscq_website othlodcq_website
			local neither_tax_transfer proptxcq_website cashcocq_website

			
egen services_ttl = rowtotal(`service')
egen consumption_ttl = rowtotal(`consumption')
egen luxury_ttl = rowtotal(`luxury')
egen survival_ttl = rowtotal(`survival')
egen durable_ttl = rowtotal(`durable')
egen nondurable_ttl = rowtotal(`nondurable')


	preserve
		foreach x in services consumption luxury survival durable nondurable {
			gen share_`x' = `x'_ttl/`x'
		}
		gen year = `yr'
		keep share_* year decile
		
		tempfile cat_shares_`yr'
		save `cat_shares_`yr'', replace
	restore

			
		keep *_annual *_share_* decile totexpcq_*  *_ttl fincbtxm_wtd
		
		
		
		append using `ttl_means'
		
			order decile, first    
			sort decile       

			gen year = `yr'
			
			
			// Each decile's share of all households' total spending and total income
			gen decile_share_expen = totexpcq_website/`total_expen'
			gen dec_inc_share = fincbtxm_wtd/`ttl_inc'


		tempfile working_`yr'
		save `working_`yr'', replace
		
}



forvalues i = 2000/2024 {
	append using `working_`i''
	
}

preserve 
	keep year dec_inc_share decile 
	save "working-data/share_inc_decile", replace
restore


keep fincbtxm_annual totexpcq_website_annual decile_share_expen totexpcq_website_share_inc services_ttl consumption_ttl survival_ttl luxury_ttl durable_ttl nondurable_ttl decile year 
save "working-data/time-series-expen-data", replace
export delimited "working-data/time-series-expen-data", replace


clear 

use `cat_shares_2025'
forvalues i = 2000/2024 {
	append using `cat_shares_`i''
	
}


save "working-data/share-by-spending-cat", replace


// Expenditure-decile results, kept separate from the income-decile files above
clear

forvalues i = 2000/2025 {
	append using `expen_dec_`i''
}

order year decile_expen, first
sort year decile_expen

save "working-data/expen_dec_spending", replace
export delimited "working-data/expen_dec_spending", replace


