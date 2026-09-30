clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"

use "working-data/time-series-expen-data", clear 

preserve 
	keep if decile == 0 
	keep year fincbtxm_annual 
		
		// index it to 2014
		local base = 2014

		egen base_val = max(cond(year == `base', fincbtxm_annual, .))

		gen inc_index = 100 * fincbtxm_annual / base_val
		
		twoway line inc_index year, sort
		
		tempfile inc_all_years
		save `inc_all_years', replace
	 
	/// use the balance sheet and index to 2014
	import delimited "raw-data\house_start_val.csv", clear

		rename v1 year
		drop if year == "Unit:" | year == "Multiplier:" | year == "Currency:" | year == "Unique Identifier: " | year == "Time Period"
		drop if year == "Series Description"

		rename v4  re_level          // LM155035005 — real estate (households+nonprofit)
		rename v10 fin_level         // FL154090005 — total financial assets
		rename v14 debt_sec_level    // LM154022005 — debt securities
		rename v23 corp_equi_level   // LM153064105 — corporate equities (blended, pre-adjustment)
		rename v43 networth_level    // FL152090005 — net worth

		keep year re_level fin_level debt_sec_level corp_equi_level networth_level

		destring *, replace
		foreach var of varlist re_level fin_level debt_sec_level corp_equi_level networth_level {
			replace `var' = `var' * 1000000
		}

		local base = 2014

foreach var of varlist re_level fin_level debt_sec_level corp_equi_level networth_level {
    egen base_`var' = max(cond(year == `base', `var', .))
    gen index_`var' = 100 * `var' / base_`var'
    drop base_`var'
}
		keep year index_* 
		merge 1:1 year using `inc_all_years'
	 
	 drop if year < 2000
	 	
		twoway ///
    (line inc_index year, sort lcolor(navy) lwidth(medthick)) ///
    (line index_corp_equi_level year, sort lcolor(maroon) lwidth(medthick) lpattern(dash)), ///
    xline(`base', lcolor(gs8) lpattern(shortdash)) ///
    yline(100, lcolor(gs12) lpattern(dot)) ///
    title("Income vs. corporate equity holdings", size(medlarge)) ///
    subtitle("Index, `base' = 100") ///
    xtitle("") ///
    ytitle("Index (`base' = 100)") ///
    xlabel(2000(4)2024, angle(0)) ///
    ylabel(, angle(0) format(%9.0f) grid glcolor(gs14)) ///
    legend(order(1 "Household income" 2 "Corporate equities") ///
           position(6) rows(1) region(lstyle(none))) ///
    note("Source: CEX; Federal Reserve Z.1") ///
    graphregion(color(white)) plotregion(margin(small))
				

	 
	restore

	
	

// building a line graph of totexp by decile over time 
// x-axis: year
// y axis: totexp 
// lines: deciles 
		drop if year < 2004


				// index it to 2014
		local base = 2014

		bysort decile: egen base_val = max(cond(year == `base', fincbtxm_annual, .))

		gen inc_index = 100 * fincbtxm_annual / base_val
		


twoway (line inc_index year if decile == 1, sort) ///
       (line inc_index year if decile == 5, sort) ///
       (line inc_index year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 5 "Decile 5" 10 "Decile 10")) ///
	    xline(`base', lcolor(gs8) lpattern(shortdash)) ///
    yline(100, lcolor(gs12) lpattern(dot)) ///
    title("% change in Income by Decile", size(medlarge)) ///
    subtitle("Index, `base' = 100") ///
    xtitle("") ///
    ytitle("Index (`base' = 100)") ///
    xlabel(2000(4)2024, angle(0)) ///
    ylabel(, angle(0) format(%9.0f) grid glcolor(gs14)) 

		
	graph export "working-data/graphs/inc_year_decile.png", replace

		
twoway (line decile_share_expen year if decile == 1, sort) ///
       (line decile_share_expen year if decile == 5, sort) ///
       (line decile_share_expen year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 5 "Decile 5" 10 "Decile 10"))
		graph export "working-data/graphs/share_expen_decile.png", replace	
	
	
	
	use "working-data/share-by-spending-cat", clear
	
	merge 1:1 year decile using "working-data/time-series-expen-data"
	drop if _merge != 3
	drop if mi(decile)
	drop _merge
	
	drop if year < 2004
	// want to do a gap graph where it subtracts decile 10 and decile 1 
	
preserve 

gen gap_share_services = . 
gen gap_share_consumption = . 
gen gap_share_survival = . 
gen gap_share_luxury = . 
gen gap_share_durable = . 
gen gap_share_nondurable = . 
gen gap_decile_share_expen = . 
	
	forvalues yr = 2004/2024 {
		foreach var of varlist share_* decile_share_expen {
			sum `var' if decile == 10 & year == `yr' 
			local `var'_10 = r(mean) 
			
			sum `var' if decile == 1 & year == `yr' 
			local `var'_1 = r(mean) 
			
			replace gap_`var' = ``var'_10' - ``var'_1' if year == `yr'
		}
	}
	
	collapse (mean) gap_*, by(year)
	
twoway (line gap_share_services year, sort) ///
       (line gap_share_consumption year, sort) ///
       (line gap_share_survival year, sort) ///
       (line gap_share_luxury year, sort) ///
       (line gap_share_durable year, sort) ///
       (line gap_share_nondurable year, sort) ///
       (line gap_decile_share_expen year, sort), ///
       yscale(range(0)) ylabel(#6, angle(horizontal))
	   
restore 
		/// making sure this all adds up to one
			/// May not add up to one because the different categories don't include all possible variables that are used to calculate the total expenditure variable. Does this matter? 
				/// May not because we're only interested in patterns 
				/// May matter if it impacts the different shares in a nonuniform way
	
		twoway (line share_services year if decile == 1, sort) ///
       (line share_services year if decile == 2, sort) ///
       (line share_services year if decile == 3, sort) ///
       (line share_services year if decile == 4, sort) ///
       (line share_services year if decile == 5, sort) ///
       (line share_services year if decile == 6, sort) ///
       (line share_services year if decile == 7, sort) ///
       (line share_services year if decile == 8, sort) ///
       (line share_services year if decile == 9, sort) ///
       (line share_services year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Services Expenditure by Decile")
			graph export "working-data/graphs/share_services.png", replace

	
	twoway (line share_consumption year if decile == 1, sort) ///
       (line share_consumption year if decile == 2, sort) ///
       (line share_consumption year if decile == 3, sort) ///
       (line share_consumption year if decile == 4, sort) ///
       (line share_consumption year if decile == 5, sort) ///
       (line share_consumption year if decile == 6, sort) ///
       (line share_consumption year if decile == 7, sort) ///
       (line share_consumption year if decile == 8, sort) ///
       (line share_consumption year if decile == 9, sort) ///
       (line share_consumption year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Consumption Expenditure by Decile")
			graph export "working-data/graphs/share_consumption.png", replace


	twoway (line share_survival year if decile == 1, sort) ///
       (line share_survival year if decile == 2, sort) ///
       (line share_survival year if decile == 3, sort) ///
       (line share_survival year if decile == 4, sort) ///
       (line share_survival year if decile == 5, sort) ///
       (line share_survival year if decile == 6, sort) ///
       (line share_survival year if decile == 7, sort) ///
       (line share_survival year if decile == 8, sort) ///
       (line share_survival year if decile == 9, sort) ///
       (line share_survival year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on 'Survival goods' by Decile")
			graph export "working-data/graphs/share_survival.png", replace

	twoway (line share_luxury year if decile == 1, sort) ///
       (line share_luxury year if decile == 2, sort) ///
       (line share_luxury year if decile == 3, sort) ///
       (line share_luxury year if decile == 4, sort) ///
       (line share_luxury year if decile == 5, sort) ///
       (line share_luxury year if decile == 6, sort) ///
       (line share_luxury year if decile == 7, sort) ///
       (line share_luxury year if decile == 8, sort) ///
       (line share_luxury year if decile == 9, sort) ///
       (line share_luxury year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on 'Luxury goods' by Decile")
			graph export "working-data/graphs/share_luxury.png", replace
	
	twoway (line share_durable year if decile == 1, sort) ///
       (line share_durable year if decile == 2, sort) ///
       (line share_durable year if decile == 3, sort) ///
       (line share_durable year if decile == 4, sort) ///
       (line share_durable year if decile == 5, sort) ///
       (line share_durable year if decile == 6, sort) ///
       (line share_durable year if decile == 7, sort) ///
       (line share_durable year if decile == 8, sort) ///
       (line share_durable year if decile == 9, sort) ///
       (line share_durable year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on Durable goods by Decile")
			graph export "working-data/graphs/share_durable.png", replace
		
	twoway (line share_nondurable year if decile == 1, sort) ///
       (line share_nondurable year if decile == 2, sort) ///
       (line share_nondurable year if decile == 3, sort) ///
       (line share_nondurable year if decile == 4, sort) ///
       (line share_nondurable year if decile == 5, sort) ///
       (line share_nondurable year if decile == 6, sort) ///
       (line share_nondurable year if decile == 7, sort) ///
       (line share_nondurable year if decile == 8, sort) ///
       (line share_nondurable year if decile == 9, sort) ///
       (line share_nondurable year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on Nondurable goods by Decile")
			graph export "working-data/graphs/share_nondurable.png", replace

	
	
	use "working-data/share_inc_decile", clear
	
		twoway (line dec_inc_share year if decile == 1, sort) ///
       (line dec_inc_share year if decile == 2, sort) ///
       (line dec_inc_share year if decile == 3, sort) ///
       (line dec_inc_share year if decile == 4, sort) ///
       (line dec_inc_share year if decile == 5, sort) ///
       (line dec_inc_share year if decile == 6, sort) ///
       (line dec_inc_share year if decile == 7, sort) ///
       (line dec_inc_share year if decile == 8, sort) ///
       (line dec_inc_share year if decile == 9, sort) ///
       (line dec_inc_share year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Share of Total Income by Decile")
			graph export "working-data/graphs/share_income.png", replace
		
