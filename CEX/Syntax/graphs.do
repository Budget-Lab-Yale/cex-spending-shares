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
		
		* one row per year required (aggregate level data)
tsset year



		local base = 2014

foreach var of varlist re_level fin_level debt_sec_level corp_equi_level networth_level {
* value at t-1 assigned to year t
gen `var'_lag = L.`var'

* re-index so the base year still equals 100
summ `var'_lag if year==`base', meanonly
gen index_`var'_lag = 100 * `var'_lag / r(mean)
}
		keep year index_* 
		merge 1:1 year using `inc_all_years'
	 
	 drop if year < 2000
	 	
		twoway ///
			(line inc_index year, sort lcolor(navy) lwidth(medthick)) ///
			(line index_corp_equi_level_lag year, sort lcolor(maroon) lwidth(medthick) lpattern(dash)) ///
			(line index_re_level_lag year, sort lcolor(forest_green) lwidth(medthick) lpattern(dash)) ///
			(line index_fin_level_lag year, sort lcolor(orange) lwidth(medthick)) ///
			(line index_debt_sec_level_lag year, sort lcolor(purple) lwidth(medthick) lpattern(dash)) ///
			(line index_networth_level_lag year, sort lcolor(gs6) lwidth(medthick) lpattern(shortdash)), ///
			xline(`base', lcolor(gs8) lpattern(shortdash)) ///
			yline(100, lcolor(gs12) lpattern(dot)) ///
			title("Income vs. balance-sheet holdings", size(medlarge)) ///
			subtitle("Index, `base' = 100; holdings are prior-year level") ///
			xtitle("") ///
			ytitle("Index (`base' = 100)") ///
			xlabel(2000(4)2024, angle(0)) ///
			ylabel(, angle(0) format(%9.0f) grid glcolor(gs14)) ///
			legend(order(1 "Household income" 2 "Corporate equities" 3 "Real estate" ///
						 4 "Total financial assets" 5 "Bonds" 6 "Net worth") ///
				   position(6) rows(2) region(lstyle(none))) ///
			note("Source: CEX; Federal Reserve Z.1") ///
			graphregion(color(white)) plotregion(margin(small))
		graph export "working-data/graphs/inc_type_comparison.png", replace
	 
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
    legend(order(1 "Decile 1" 2 "Decile 5" 3 "Decile 10"))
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
	   	graph export "working-data/graphs/gap_consump_type.png", replace

	   
restore 
		
		/// charts for delta and sigma 
		
		// REALIZED GAINS
	import excel "working-data\sigmas-kg.xlsx", sheet("Sheet1") clear
	
	rename A year 
	rename B entrants
	rename C exiters 
	
	foreach var of varlist entrants exiters{
		replace `var' = `var'*100
	}
	
	egen mean_ent_exit = rowmean(entrants exiters)
	gen everyone_else = 10 - mean_ent_exit
	
	graph bar (asis) mean_ent_exit everyone_else, over(year, label(angle(45))) stack ///
    bar(1, color(cranberry)) bar(2, color(gs12)) ///
    legend(order(1 " Mean of Entrants and exiters" 2 "Everyone else") position(6) rows(1)) ///
    ytitle("Percentage points") ///
    title("Top decile composition by year(Realized Gains)") ///
    graphregion(color(white)) ///
    ylabel(0(2)10, nogrid)
		graph export "working-data/graphs/sigma_kginc.png", replace

	 	
	/// ACCRUAL 
	
	// ttl fin assets
	
	 import excel "working-data\sigmas-acc.xlsx", sheet("ttl") clear
	 
	rename A year 
	rename B entrants
	rename C exiters 
	
	foreach var of varlist entrants exiters{
		replace `var' = `var'*100
	}
	
	egen mean_ent_exit = rowmean(entrants exiters)
	gen everyone_else = 10 - mean_ent_exit
	
	graph bar (asis) mean_ent_exit everyone_else, over(year, label(angle(45))) stack ///
    bar(1, color(cranberry)) bar(2, color(gs12)) ///
    legend(order(1 " Mean of Entrants and exiters" 2 "Everyone else") position(6) rows(1)) ///
    ytitle("Percentage points") ///
    title("Top decile composition by year (Total Financial Assets)") ///
    graphregion(color(white)) ///
    ylabel(0(2)10, nogrid)
		graph export "working-data/graphs/sigma_acc_ttl.png", replace

	
	// corporate equity
		 import excel "working-data\sigmas-acc.xlsx", sheet("corp_equi") clear
	 
	rename A year 
	rename B entrants
	rename C exiters 
	
	foreach var of varlist entrants exiters{
		replace `var' = `var'*100
	}
	
	egen mean_ent_exit = rowmean(entrants exiters)
	gen everyone_else = 10 - mean_ent_exit
	
	graph bar (asis) mean_ent_exit everyone_else, over(year, label(angle(45))) stack ///
    bar(1, color(cranberry)) bar(2, color(gs12)) ///
    legend(order(1 " Mean of Entrants and exiters" 2 "Everyone else") position(6) rows(1)) ///
    ytitle("Percentage points") ///
    title("Top decile composition by year (Corporate Equity)") ///
    graphregion(color(white)) ///
    ylabel(0(2)10, nogrid)
		graph export "working-data/graphs/sigma_acc_equi.png", replace

	
	// Real estate 
			 import excel "working-data\sigmas-acc.xlsx", sheet("re") clear
	 
	rename A year 
	rename B entrants
	rename C exiters 
	
	foreach var of varlist entrants exiters{
		replace `var' = `var'*100
	}
	
	egen mean_ent_exit = rowmean(entrants exiters)
	gen everyone_else = 10 - mean_ent_exit
	
	graph bar (asis) mean_ent_exit everyone_else, over(year, label(angle(45))) stack ///
    bar(1, color(cranberry)) bar(2, color(gs12)) ///
    legend(order(1 " Mean of Entrants and exiters" 2 "Everyone else") position(6) rows(1)) ///
    ytitle("Percentage points") ///
    title("Top decile composition by year (Real Estate)") ///
    graphregion(color(white)) ///
    ylabel(0(2)10, nogrid)
		graph export "working-data/graphs/sigma_acc_re.png", replace
		
	
	//bonds
		 import excel "working-data\sigmas-acc.xlsx", sheet("debt_sec") clear
	 
	rename A year 
	rename B entrants
	rename C exiters 
	
	foreach var of varlist entrants exiters{
		replace `var' = `var'*100
	}
	
	egen mean_ent_exit = rowmean(entrants exiters)
	gen everyone_else = 10 - mean_ent_exit
	
	graph bar (asis) mean_ent_exit everyone_else, over(year, label(angle(45))) stack ///
    bar(1, color(cranberry)) bar(2, color(gs12)) ///
    legend(order(1 " Mean of Entrants and exiters" 2 "Everyone else") position(6) rows(1)) ///
    ytitle("Percentage points") ///
    title("Top decile composition by year (Bonds)") ///
    graphregion(color(white)) ///
    ylabel(0(2)10, nogrid)
		graph export "working-data/graphs/sigma_acc_bonds.png", replace
		
	// re + equi + bonds 
	import excel "working-data\sigmas-acc.xlsx", sheet("portfolio") clear
	 
	rename A year 
	rename B entrants
	rename C exiters 
	
	foreach var of varlist entrants exiters{
		replace `var' = `var'*100
	}
	
	egen mean_ent_exit = rowmean(entrants exiters)
	gen everyone_else = 10 - mean_ent_exit
	
	graph bar (asis) mean_ent_exit everyone_else, over(year, label(angle(45))) stack ///
    bar(1, color(cranberry)) bar(2, color(gs12)) ///
    legend(order(1 " Mean of Entrants and exiters" 2 "Everyone else") position(6) rows(1)) ///
    ytitle("Percentage points") ///
    title("Top decile composition by year (Portfolio)") ///
    graphregion(color(white)) ///
    ylabel(0(2)10, nogrid)
		graph export "working-data/graphs/sigma_acc_portfolio.png", replace

	

	/// DELTAS 
	
	//dec10_v_dec1
	import excel "working-data\deltas.xlsx", sheet("dec10_v_dec1") clear

	rename A year 
	rename B dec10_v_dec1
	
	tempfile dec10_v_dec1
	save `dec10_v_dec1', replace 
	
	
	//dec10_v_dec1_expen
	import excel "working-data\deltas.xlsx", sheet("dec10_v_dec1_expen") clear

	rename A year 
	rename B dec10_v_dec1_expen
	
	tempfile dec10_v_dec1_expen
	save `dec10_v_dec1_expen', replace 
	
	
	//dec10_v_dec9
	import excel "working-data\deltas.xlsx", sheet("dec10_v_dec9") clear

	rename A year 
	rename B dec10_v_dec9
	
	tempfile dec10_v_dec9
	save `dec10_v_dec9', replace 
	
	
	//own_v_rent
	import excel "working-data\deltas.xlsx", sheet("own_v_rent") clear

	rename A year 
	rename B own_v_rent
	

	
	merge 1:1 year using `dec10_v_dec9'
		drop _merge 
	
	merge 1:1 year using `dec10_v_dec1_expen'
		drop _merge 
		
	merge 1:1 year using `dec10_v_dec1'
		drop _merge 
	

	* ---- reshape long; ypos 4 = top row, 1 = bottom row ----
rename dec10_v_dec1       delta4
rename dec10_v_dec9       delta3
rename dec10_v_dec1_expen delta2
rename own_v_rent         delta1
reshape long delta, i(year) j(ypos)

* ---- min / max and the years they occur ----
bysort ypos: egen dmax    = max(delta)
bysort ypos: egen dmin    = min(delta)
bysort ypos: egen max_yr  = max(cond(delta == dmax, year, .))
bysort ypos: egen min_yr  = max(cond(delta == dmin, year, .))
bysort ypos: gen  tag     = (_n == 1)

gen lab_max = string(dmax, "%4.2f") + " (" + string(max_yr) + ")"
gen lab_min = string(dmin, "%4.2f") + " (" + string(min_yr) + ")"


* ---- plot ----
local blue "31 97 141"

twoway ///
    (rspike dmin dmax ypos if tag, horizontal ///
        lcolor("`blue'%55") lwidth(vthick)) ///
    (scatter ypos delta, ///
        msymbol(O) mcolor(gs9) msize(small)) ///
    (scatter ypos dmax if tag, ///
        msymbol(O) mcolor("`blue'") msize(large) ///
        mlabel(lab_max) mlabposition(12) mlabcolor(gs6) mlabsize(small)) ///
    (scatter ypos dmin if tag, ///
        msymbol(O) mfcolor(white) mlcolor("`blue'") mlwidth(thick) msize(large) ///
        mlabel(lab_min) mlabposition(6) mlabcolor(gs6) mlabsize(small)), ///
    ylabel(4 "Decile 10 vs. 1" ///
           3 "Decile 10 vs. 9" ///
           2 "Decile 10 vs. 1 (expenditure)" ///
           1 "Owners vs. renters", ///
           angle(0) noticks nogrid labsize(medsmall)) ///
    yscale(range(0.5 4.5)) ytitle("") ///
    xlabel(0.5(0.5)2.5, format(%3.1f) grid glcolor(gs14) glwidth(thin)) ///
    xscale(range(0.2 2.6)) ///
    xtitle("Delta") ///
    title("Range of deltas, 2001–2024", position(11) span size(large)) ///
    subtitle("Filled dot = max, open dot = min across 24 years (year in parentheses); grey dots = individual years", ///
        position(11) span size(small) color(gs6)) ///
    legend(off) ///
    graphregion(color(white)) plotregion(color(white) margin(small))

graph export "working-data/graphs/delta_range.png", replace
	

	
	
