/* Cleaning and merging 
Author: Melody HG

Main objective: Manipulate FMLI to build tables
End result: Data frame of stats that are used to build the replication tables

*/

clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"

// start with total means and see how that works 
// look into cq and pq and timing thing 

// two types of files, 
	// split into two folders or all in one
	// trying not to manipulate the overall structure of the files so will be working with this. 

	// did it in one annoying loop
	
	// Claude helped me build this program (the blasphamy)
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

forvalues x = 0/24 {
	
		local prev_yr = `x'-1
		local next_yr = `x'+1
		// have to stack previous quarters of data to get avg annual expenditure.
		
	if `x' >= 20 & `x' <= 24 {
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
		// quick rename, variable is something else in the other sheets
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
// simple cleaning to make the tables easier

forvalues yr = 2000/2024 {
	use `year_`yr'', clear	
	
	rename *, lower
	tostring newid, replace 
	
	sum fincbtxm, detail

	// Based on the answer to question 41 in the BLS Q&A website for the CEX data. I am assuming that they are taking the income as is, so I will too.
	// Would it be worth trying to expolate who of the negative earners are higher income based on their consumption levels?
		
	// Creating the deciles via the table on the website 
	/* Switch to calculating within the data for the deciles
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
			
			replace pop = (finlwt21/4)*(mo_scope/3)
			
			
		//	bysort decile: egen denominator = total(pop)
		//	tab denominator,m
			
						
			xtile decile = fincbtxm [pw=pop], nq(10)
			
			// just going to drop people who have negative income
			drop if fincbtxm < 0
			
			
	/*				
		tempfile `yr'_dta
		save ``yr'_dta', replace 
		
				// This code merges in what I did in the "fixing stuff" do file. It takes in the negative incomes and inputes what they would be given their expenditures 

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
			
		//WEBSITE METHOD	
			// for q2, 3 and 4 I need to aggregage -cq and -pq expenditures 
			// for q5 only use pq
			// for q1 only use cq
			
			// this is just for completeness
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
		
		// I also have to find the shares
		
		// pop already exists on the uncollapsed data from earlier in your script
		
			//Doing this both by the totals and by deciles
		preserve 
			collapse (sum) pop 
			gen merge_key = 1 
			
			tempfile pop_sum 
			save `pop_sum', replace
		restore 
		

		/// Annual income variable. This variable is already in an annual format. This is just reweighting it relative to the equations online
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
		
		// There is no real documentation on how to do the shares. Going with general intuition

		
		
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

		
		
		

		/// Doing this by decile now 
		preserve			
			gen fincbtxm_wtd = fincbtxm * pop

			collapse (sum) fincbtxm_wtd pop, by(decile)
								
			gen fincbtxm_annual = fincbtxm_wtd / pop
			rename pop pop_decile
			
			keep *_annual decile fincbtxm_wtd pop_decile
			
					
			tempfile fin_annual_dec
			save `fin_annual_dec', replace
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
	
	
	
	
		
			collapse (sum) *_website [pw = finlwt21], by(decile)
			
			merge m:1 decile using `fin_annual_dec'
			drop _merge 
			
			gen merge_key = 1 
			
			merge m:1 merge_key using `cat_ttls_`yr''
			drop _merge merge_key
			
			// annual spending for each category
		foreach x of varlist *_website {
			gen `x'_annual = `x'/pop_decile
		}
		
			// share of spending relative to income
		foreach x of varlist *_website {
			gen `x'_share_inc = `x'_annual/fincbtxm_annual
		}
			
			// share of spending relative to expenditures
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
			
			
			// want to see how much each decile spends relative to total income, so to do that, will have to divide
			
			gen decile_share_expen = totexpcq_website/`total_expen'
			gen dec_inc_share = fincbtxm_wtd/`ttl_inc'

		
		tempfile working_`yr'
		save `working_`yr'', replace
		
}



forvalues i = 2000/2023 {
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

use `cat_shares_2024'
forvalues i = 2000/2023 {
	append using `cat_shares_`i''
	
}


save "working-data/share-by-spending-cat", replace


