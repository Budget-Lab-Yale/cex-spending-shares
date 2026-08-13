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
		
	if `x' >= 20 & `x' <= 23 {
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
				gen year = "20`x'"
			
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
	
	if `x' == 21 {
		rename *, upper
	}
}


// simple cleaning to make the tables easier

forvalues yr = 2000/2024 {
	use `year_`yr'', clear	
	describe 
	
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

		xtile decile = fincbtxm [pw=finlwt21], nq(10)
		tablist decile fincbtxm
		
		
		// This code merges in what I did in the "fixing stuff" do file. It takes in the negative incomes and inputes what they would be given their expenditures 
		
		tempfile `yr'_dta
		save ``yr'_dta', replace 
		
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
		
		// need to take totals across the different quarters
		
	// calculating the new weight according to Section 6.3 
		destring qintrvmo, replace
		gen mo_scope = .
			forvalues i = 1/4 {
				replace mo_scope = 0 if qintrvmo == 1 & survey_marker == `i'
				replace mo_scope = 1 if qintrvmo == 2 & survey_marker == `i'
				replace mo_scope = 2 if qintrvmo == 3 & survey_marker == `i'
				replace mo_scope = 3 if qintrvmo > 3 & survey_marker == `i'
			}
			
				replace mo_scope = 3 if qintrvmo == 1 & survey_marker == 5
				replace mo_scope = 2 if qintrvmo == 2 & survey_marker == 5
				replace mo_scope = 1 if qintrvmo == 3 & survey_marker == 5
			
			tablist qintrvmo mo_scope survey_marker

			
			gen pop = .
			
			replace pop = (finlwt21/4)*(mo_scope/3)
			tablist pop
			
			bysort decile: gen pop_decile = (finlwt21/4)*(mo_scope/3)
			tablist pop_decile decile

			
		//	bysort decile: egen denominator = total(pop)
		//	tab denominator,m
			
			
		//pop weights seem reasonable
			bysort decile: egen pop_check = total(pop_decile) 
			tab decile, summarize(pop_check)
			drop pop_check 
			
			
		//WEBSITE METHOD	
			// for q2, 3 and 4 I need to aggregage -cq and -pq expenditures 
			// for q5 only use pq
			// for q1 only use cq
			
			local expen_vars fdhomecq fdawaycq alcbevcq houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq apparcq transcq cartkncq cartkucq gasmocq mainrpcq vehfincq vrntlocq vehinscq pubtracq healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq pettoycq eothentc perscacq readcq educacq tobacccq misc1cq cashcocq perinscq lifinscq totexpcq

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
			collapse (sum) pop_decile, by(decile)
			
			tempfile pop_dec_sum 
			save `pop_dec_sum', replace 
		restore
		
		preserve
			merge m:1 decile using `pop_dec_sum'
			gen fincbtxm_wtd = fincbtxm * pop_decile

			collapse (sum) fincbtxm_wtd pop, by(decile)

			gen fincbtxm_annual = fincbtxm_wtd / pop
			
			keep *_annual decile
					
			tempfile fin_annual_dec
			save `fin_annual_dec', replace
		restore 
		
		
			collapse (sum) *_website [pw = finlwt21], by(decile)
			
	
	local durable furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website cartkncq_website cartkucq_website textilcq_website owndwecq_website
	local nondurable fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website readcq_website ntlgascq_website elctrccq_website allfulcq_website

	* ===== 2. Survival vs Luxury =====
	local survival fdhomecq_website owndwecq_website proptxcq_website mrpinscq_website ntlgascq_website elctrccq_website allfulcq_website telephcq_website watrpscq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website healthcq_website hlthincq_website medsrvcq_website cartkncq_website cartkucq_website vehinscq_website vehfincq_website pubtracq_website perinscq_website lifinscq_website perscacq_website textilcq_website

	local luxury fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website entertcq_website feeadmcq_website eothentc_website pettoycq_website readcq_website domsrvcq_website othlodcq_website vrntlocq_website

	* ===== 3. Consumption (Goods) vs Service =====
	local consumption fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website readcq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website ntlgascq_website elctrccq_website allfulcq_website cartkncq_website cartkucq_website textilcq_website watrpscq_website

	local service entertcq_website mainrpcq_website vehfincq_website vrntlocq_website vehinscq_website pubtracq_website healthcq_website hlthincq_website medsrvcq_website feeadmcq_website eothentc_website telephcq_website housopcq_website domsrvcq_website perinscq_website lifinscq_website mrpinscq_website othlodcq_website
	
	
	
	preserve 
	
		egen services_ttl = rowtotal(`service')
		egen consumption_ttl = rowtotal(`consumption')
		egen luxury_ttl = rowtotal(`luxury')
		egen survival_ttl = rowtotal(`survival')
		egen durable_ttl = rowtotal(`durable')
		egen nondurable_ttl = rowtotal(`nondurable')

		foreach x in services consumption luxury survival durable nondurable {
			gen `x'_share_expen = `x'_ttl/`total_expen'		 
		}

		gen year = `yr'
		keep *_share_expen year decile
		
		tempfile cat_`yr'
		save `cat_`yr'', replace
		
	restore
		

			merge m:1 decile using `pop_dec_sum'
				drop _merge 

			merge m:1 decile using `fin_annual_dec'
			drop _merge 
			
			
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
		
		
		local durable furntrcq_website_annual flrcvrcq_website_annual majappcq_website_annual 	smlappcq_website_annual misceqcq_website_annual pettoycq_website_annual cartkncq_website_annual cartkucq_website_annual textilcq_website_annual owndwecq_website_annual

		local nondurable fdhomecq_website_annual fdawaycq_website_annual alcbevcq_website_annual tobacccq_website_annual apparcq_website_annual gasmocq_website_annual predrgcq_website_annual medsupcq_website_annual perscacq_website_annual readcq_website_annual ntlgascq_website_annual elctrccq_website_annual allfulcq_website_annual


* ===== 2. Survival vs Luxury =====

local survival fdhomecq_website_annual owndwecq_website_annual proptxcq_website_annual mrpinscq_website_annual ntlgascq_website_annual elctrccq_website_annual allfulcq_website_annual telephcq_website_annual watrpscq_website_annual apparcq_website_annual gasmocq_website_annual predrgcq_website_annual medsupcq_website_annual healthcq_website_annual hlthincq_website_annual medsrvcq_website_annual cartkncq_website_annual cartkucq_website_annual vehinscq_website_annual vehfincq_website_annual pubtracq_website_annual perinscq_website_annual lifinscq_website_annual perscacq_website_annual textilcq_website_annual

local luxury fdawaycq_website_annual alcbevcq_website_annual tobacccq_website_annual furntrcq_website_annual flrcvrcq_website_annual majappcq_website_annual smlappcq_website_annual misceqcq_website_annual entertcq_website_annual feeadmcq_website_annual eothentc_website_annual pettoycq_website_annual readcq_website_annual domsrvcq_website_annual othlodcq_website_annual vrntlocq_website_annual


* ===== 3. Consumption (Goods) vs Service =====

local consumption fdhomecq_website_annual fdawaycq_website_annual alcbevcq_website_annual tobacccq_website_annual furntrcq_website_annual flrcvrcq_website_annual majappcq_website_annual smlappcq_website_annual misceqcq_website_annual pettoycq_website_annual readcq_website_annual apparcq_website_annual gasmocq_website_annual predrgcq_website_annual medsupcq_website_annual perscacq_website_annual ntlgascq_website_annual elctrccq_website_annual allfulcq_website_annual cartkncq_website_annual cartkucq_website_annual textilcq_website_annual watrpscq_website_annual

local service entertcq_website_annual mainrpcq_website_annual vehfincq_website_annual vrntlocq_website_annual vehinscq_website_annual pubtracq_website_annual healthcq_website_annual hlthincq_website_annual medsrvcq_website_annual feeadmcq_website_annual eothentc_website_annual telephcq_website_annual housopcq_website_annual domsrvcq_website_annual perinscq_website_annual lifinscq_website_annual mrpinscq_website_annual othlodcq_website_annual

local neither_tax_transfer proptxcq_website_annual cashcocq_website_annual


egen services_ttl = rowtotal(`service')
egen consumption_tll = rowtotal(`consumption')
egen luxury_ttl = rowtotal(`luxury')
egen survival_ttl = rowtotal(`survival')
egen durable_ttl = rowtotal(`durable')
egen nondurable_ttl = rowtotal(`nondurable')



		
		keep *_annual *_share_* decile totexpcq_* *_ttl *_tll
		
		
		
		append using `ttl_means'
		
			order decile, first    
			sort decile       

			gen year = `yr'
			
			
			// want to see how much each decile spends relative to total income, so to do that, will have to divide
			
			gen decile_share_expen = totexpcq_website/`total_expen'
		
		tempfile working_`yr'
		save `working_`yr'', replace
		
		
	preserve 
			xpose, clear varname
			
		foreach v of varlist v* {
			local dval = `v'[1]      
			rename `v' decile`dval'
		}



		drop if _varname == "decile" 
		rename _varname category
		rename decile0 all
			
			order category all 		
			
			format all decile* %9.2f
			
			gen year = `yr'

				keep if regexm(category, "website")
				sort category
				save "working-data/website-data_`yr'", replace 
				
				export delimited "working-data/years/web_data_`yr'", replace
	restore

}



forvalues i = 2000/2023 {
	append using `working_`i''
	
}
save "working-data/time-series-expen-data", replace
export delimited "working-data/time-series-expen-data", replace

clear 

use `cat_2024'
forvalues i = 2000/2023 {
	append using `cat_`i''
	
}
save "working-data/share-by-spending-cat", replace
