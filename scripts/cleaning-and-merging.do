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

// have to stack previous quarters of data to get avg annual expenditure.
use "raw-data\intrvw24\2024\fmli241x", clear
	gen survey_marker = 1

	// quick rename, variable is something else in the other sheets
	rename FDHOMECQ GROCERCQ
	
append using "raw-data\intrvw24\2024\fmli251"
	replace survey_marker = 5 if mi(survey_marker) 

	
append using "raw-data\intrvw24\2024\fmli242"
	replace survey_marker = 2 if mi(survey_marker)
	
append using "raw-data\intrvw24\2024\fmli243"
	replace survey_marker = 3 if mi(survey_marker)

append using "raw-data\intrvw24\2024\fmli244"
	replace survey_marker = 4 if mi(survey_marker)

	tab survey_marker, m


describe 

// simple cleaning to make the tables easier
rename *, lower

foreach x of varlist bathrmq age_ref age2 bedroomq fam_size num_auto 	perslt18 {
		format `x' %8.0g
	}



sum fincbtxm, detail

// Two people have negative income. Recode as 0 but flagged for future reference 
gen neg_inc_marker = 1 if fincbtxm < 0
	replace neg_inc_marker = 0 if mi(neg_inc_marker)
	replace fincbtxm = 0 if fincbtxm < 0
	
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
	tablist decile fincbtax
	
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
		
	// RICCO METHOD
		// Try to add cq and pq regardless 
		local expen_vars grocercq fdawaycq alcbevcq houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq apparcq transcq cartkncq cartkucq gasmocq mainrpcq vehfincq vrntlocq vehinscq pubtracq healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq pettoycq eothentc perscacq readcq educacq tobacccq misc1cq cashcocq perinscq lifinscq totexpcq

	foreach x of varlist `expen_vars' {
    local pqvar = subinstr("`x'", "cq", "pq", .)
	
	gen `x'_website = .
		replace `x'_website = `x' + `pqvar' if inlist(survey_marker, 2, 3 ,4)
		replace `x'_website = `pqvar' if survey_marker == 5
		replace `x'_website = `x' if survey_marker == 1
	
	gen `x'_ricco = .
		replace `x'_ricco = `x' + `pqvar'
		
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
		collapse (sum) *_website *_ricco [pw = finlwt21]
	
		gen merge_key = 1 
		
		merge m:1 merge_key using `pop_sum'
		drop _merge
		merge m:1 merge_key using `fin_annual'
		drop _merge 
		
		foreach x of varlist *_website *_ricco {
			gen `x'_annual = `x'/pop
		}
		
		foreach x of varlist *_website *_ricco {
			gen `x'_share_income = `x'_annual/fincbtxm_annual
		}
	
		foreach x of varlist *_website {
			gen `x'_share_expen_web = `x'_annual/totexpcq_website_annual
		}
		
		foreach x of varlist *_ricco {
			gen `x'_share_expen_ric = `x'_annual/totexpcq_ricco_annual
		}
		

		gen decile = 0
		keep *_annual *_share_* decile

		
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
	
	
		collapse (sum) *_website *_ricco [pw = finlwt21], by(decile)
		
		merge m:1 decile using `pop_dec_sum'
			drop _merge 

		merge m:1 decile using `fin_annual_dec'
		drop _merge 

		
	foreach x of varlist *_website *_ricco {
		gen `x'_annual = `x'/pop_decile
	}
	
		foreach x of varlist *_website *_ricco {
			gen `x'_share_inc = `x'_annual/fincbtxm_annual
	}
	
		foreach x of varlist *_website {
			gen `x'_share_expen_web = `x'_annual/totexpcq_website_annual
	}
	
		foreach x of varlist *_ricco {
			gen `x'_share_expen_ric = `x'_annual/totexpcq_ricco_annual
		}
		
	
	keep *_annual *_share_* decile
	
	
	
	append using `ttl_means'
	
		order decile, first    
		sort decile       
		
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

	preserve 
		keep if regexm(category, "website")
		sort category
		save "working-data/website-data", replace 
		
		export delimited "working-data/web_data", replace
		
	restore 
	
	preserve 
		keep if regexm(category, "ricco")
		sort category
		save "working-data/ricco-data", replace 
		
		export delimited "working-data/ric_data", replace

	restore 
		
	
	
/* Below are commands the may be used at a later time. for now, using method above


	
	
		/* Try to look for the totals that are already there
	egen food_ttl_1 = rowtotal(grocercq fdawaycq) if survey_marker == 1
	egen food_ttl_5 = rowtotal(grocerpq fdawaypq) if survey_marker == 5
	egen food_ttl_other = rowtotal(grocercq fdawaycq) if inlist(survey_marker, 2, 3, 4) 
	
	egen food_ttl = rowtotal(food_ttl_1 food_ttl_5 food_ttl_other)

	tablist food_ttl*    /// all good 
	
	drop food_ttl_*
	

	egen vehicle_purchase_1 = rowtotal(cartkncq cartkucq othvehcq) if survey_marker == 1
	egen vehicle_purchase_5 = rowtotal(cartknpq cartkupq othvehpq) if survey_marker == 5
	egen vehicle_purchase_other = rowtotal(cartkncq cartkucq othvehcq) if inlist(survey_marker, 2, 3, 4)
	
	egen vehicle_purchase = rowtotal(vehicle_purchase_1 vehicle_purchase_5 vehicle_purchase_other)
	
	tablist vehicle_purchase*      /// all good
	
	drop vehicle_purchase_*
	
	
	egen vehicle_expenses_1 = rowtotal(mainrpcq vehfincq vrntlocq vehinscq) if survey_marker == 1
	egen vehicle_expenses_5 = rowtotal(mainrppq vehfinpq vrntlopq vehinspq) if survey_marker == 5
	egen vehicle_expenses_other = rowtotal(mainrpcq vehfincq vrntlocq vehinscq) if inlist(survey_marker, 2, 3, 4)
	
	egen vehicle_expenses = rowtotal (vehicle_expenses_1 vehicle_expenses_5 vehicle_expenses_other)
	
	tablist vehicle_expenses*
	
	drop vehicle_expenses_*
*/
	
e

	// Need to take the sums for categories and then divide by the pop number?
	
	
	collapse (mean) grocercq fdawaycq food_ttl tfoodawc alcbevcq ///
	houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ///
	ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq ///
	othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq ///
	apparcq transcq vehicle_purchase cartkncq cartkucq gasmocq ///
	mainrpcq vehfincq vrntlocq vehinscq vehicle_expenses pubtracq ///
	healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq ///
	pettoycq eothentc perscacq readcq educacq tobacccq misc1cq ///
	cashcocq perinscq lifinscq ///
    [pw=pop], by(decile)

	
	// This gets me close but it doesn't make any sense 
	foreach x of varlist grocercq fdawaycq food_ttl tfoodawc alcbevcq /// 
	houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ///
	ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq ///
	othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq ///
	apparcq transcq vehicle_purchase cartkncq cartkucq gasmocq ///
	mainrpcq vehfincq vrntlocq vehinscq vehicle_expenses pubtracq ///
	healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq ///
	pettoycq eothentc perscacq readcq educacq tobacccq misc1cq ///
	cashcocq perinscq lifinscq ///
	{
		gen `x'_annual = `x' * 4
	}
	
	save "working-data/exp-data", replace
	
*/
