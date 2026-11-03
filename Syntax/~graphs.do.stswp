/* Graphs
Builds the project's figures: income against Fed Z.1 holding gains, spending
by decile over time, gaps in spending shares between deciles 10 and 1,
top-decile composition (sigma) for realized and accrued gains, and the range
of deltas. All images go to working-data/graphs.
*/

clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

use "working-data/expen_dec_spending", clear
twoway (line decile_share_expen year if decile_expen == 1, sort) ///
       (line decile_share_expen year if decile_expen == 5, sort) ///
       (line decile_share_expen year if decile_expen == 10, sort), ///
    legend(order(1 "Decile 1" 2 "Decile 5" 3 "Decile 10"))
graph export "working-data/graphs/share_expen_decile_ex.png", replace




use "working-data/time-series-expen-data", clear

preserve
	keep if decile == 0
	keep year fincbtxm_annual

		// Mean income for all households (decile 0), indexed to 2014 = 100
		local base = 2004

		egen base_val = max(cond(year == `base', fincbtxm_annual, .))

		gen inc_index = 100 * fincbtxm_annual / base_val
		
		twoway line inc_index year, sort   // quick look; not exported

		tempfile inc_all_years
		save `inc_all_years', replace
	 
	/// Z.1 balance-sheet levels; year-over-year changes are indexed to 2014 = 100
	import delimited "raw-data\house_start_val.csv", clear

		rename v1 year
		drop if year == "Unit:" | year == "Multiplier:" | year == "Currency:" | year == "Unique Identifier: " | year == "Time Period"
		drop if year == "Series Description"

		rename v4  re_level          // LM155035005 — real estate (households+nonprofit)
		rename v10 fin_level         // FL154090005 — total financial assets
		rename v14 debt_sec_level    // LM154022005 — debt securities
		rename v23 corp_equi_level   // LM153064105 — corporate equities, including closely held
		rename v43 networth_level    // FL152090005 — net worth

		keep year re_level fin_level debt_sec_level corp_equi_level networth_level

		destring *, replace
		foreach var of varlist re_level fin_level debt_sec_level corp_equi_level networth_level {
			replace `var' = `var' * 1000000
		}
		
		* tsset needs one row per year, which the aggregate Z.1 data has
tsset year



local base = 2004

foreach var of varlist re_level fin_level debt_sec_level corp_equi_level networth_level {
    * change in level from t-1 to t, assigned to year t
    gen `var'_diff = D.`var'

    * Index each change so the base year equals 100
    summ `var'_diff if year==`base', meanonly
    gen index_`var'_diff = 100 * `var'_diff / r(mean)
}
keep year index_*
merge 1:1 year using `inc_all_years'
drop _merge

drop if year < 2000

* Bring in the Z.1 holding-gain flows (holdgain_*) saved by accrual.do
merge 1:1 year using "working-data/clean-accrual"
drop if _merge != 3
drop _merge
sort year

* Index each annual holding-gain flow to the base year (no compounding)
foreach c in corp_equi re finassets debt_sec ttl {
    capture drop flow_`c'
    quietly sum holdgain_`c' if year == `base', meanonly
    gen flow_`c' = 100 * holdgain_`c' / r(mean)    // equals 100 at base year
}

twoway ///
    (line inc_index year, sort lcolor(navy) lwidth(medthick)) ///
    (line flow_corp_equi year, sort lcolor(maroon) lwidth(medthick) lpattern(dash)) ///
    (line flow_ttl year, sort lcolor(gs6) lwidth(medthick) lpattern(shortdash)), ///
    xline(`base', lcolor(gs8) lpattern(shortdash)) ///
    yline(100, lcolor(gs12) lpattern(dot)) ///
    title("Income vs. annual accrued holding gains", size(medlarge)) ///
    subtitle("Index, `base' = 100; annual holding-gain flows from Fed Z.1 (S1M.r)") ///
    xtitle("") ///
    ytitle("Index (`base' = 100)") ///
    xlabel(2000(5)2025, angle(0)) ///
    ylabel(, angle(0) format(%9.0f) grid glcolor(gs14)) ///
    legend(order(1 "Household income" 2 "Corporate equities" 3 "Net worth") ///
           position(6) rows(2) region(lstyle(none))) ///
    note("Source: CEX; Federal Reserve Z.1") ///
    graphregion(color(white)) plotregion(margin(small))

graph export "working-data/graphs/accrual_flow_comparison.png", replace

	restore

	
	

// Mean annual spending for deciles 1, 5 and 10 from 2004 on, each indexed to
// its own 2014 value
		drop if year < 2004



		local base = 2004

		bysort decile: egen base_val = max(cond(year == `base', totexpcq_website_annual, .))

		gen expen_index = 100 * totexpcq_website_annual / base_val
		


twoway (line expen_index year if decile == 1, sort) ///
       (line expen_index year if decile == 5, sort) ///
       (line expen_index year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 5" 3 "Decile 10")) ///
	    xline(`base', lcolor(gs8) lpattern(shortdash)) ///
    yline(100, lcolor(gs12) lpattern(dot)) ///
    title("% change in Consumption by Decile", size(medlarge)) ///
    subtitle("Index, `base' = 100") ///
    xtitle("") ///
    ytitle("Index (`base' = 100)") ///
    xlabel(2000(5)2025, angle(0)) ///
    ylabel(, angle(0) format(%9.0f) grid glcolor(gs14)) 
	graph export "working-data/graphs/expen_year_change.png", replace
	

// Each decile's share of all households' total spending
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
	// Gap graph: decile 10 minus decile 1, for each spending-category share and
	// for the share of total spending
	
preserve 

gen gap_share_services = . 
gen gap_share_consumption = . 
gen gap_share_survival = . 
gen gap_share_luxury = . 
gen gap_share_durable = . 
gen gap_share_nondurable = . 
gen gap_decile_share_expen = . 
	
	forvalues yr = 2004/2025 {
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
		
		/// Charts for sigma (top-decile composition) and delta

		// Realized gains (sigmas-kg) next to the accrued portfolio (sigmas-acc)
	import excel "working-data\sigmas-kg.xlsx", sheet("Sheet1") clear
	
	rename A year 
	rename B entrants_kg
	rename C exiters_kg
	
	drop if mi(year)
	destring *, replace
	
		tempfile kg 
		save `kg', replace
	
		import excel "working-data\sigmas-acc.xlsx", sheet("portfolio") clear
	 
	rename A year 
	rename B entrants_acc
	rename C exiters_acc 
	
	merge 1:1 year using `kg'
	drop if _merge !=3 
	drop _merge 
	

	foreach var of varlist entrants_* exiters_* {
		replace `var' = `var'*100
	}
	
	
	// Shares in percentage points; "everyone else" in the top decile is 10 minus
	// the mean of the entrant and exiter shares
	foreach x in kg acc {
		egen mean_ent_exit_`x' = rowmean(entrants_`x' exiters_`x')
		gen everyone_else_`x' = 10 - mean_ent_exit_`x'

	}

	
// ---- reshape so each year has two rows: 1 = Portfolio, 2 = Realized ----
keep year mean_ent_exit_acc mean_ent_exit_kg everyone_else_acc everyone_else_kg
expand 2
bysort year: gen source = _n

label define src 1 "Portfolio" 2 "Realized"
label values source src

// ---- four stacked pieces so each source gets its own entrant/exiter color ----
gen ent_port  = mean_ent_exit_acc    if source == 1
gen ent_real  = mean_ent_exit_kg     if source == 2
gen else_port = everyone_else_acc    if source == 1
gen else_real = everyone_else_kg     if source == 2
foreach v of varlist ent_port ent_real else_port else_real {
    replace `v' = 0 if missing(`v')
}

// ---- one graph, bars next to each other within each year ----
graph bar (asis) ent_port ent_real else_port else_real, ///
    over(source, label(nolabel)) ///
    over(year, label(angle(45))) ///
    stack ///
    bar(1, color(cranberry)) bar(2, color(navy)) ///
    bar(3, color(gs12)) bar(4, color(gs14)) ///
    legend(order(1 "Entrants and exiters (Portfolio)" ///
                 2 "Entrants and exiters (Realized gains)" ///
                 3 "Everyone else") position(6) rows(1) size(small)) ///
    ytitle("Percentage points") ///
    title("Top decile composition by year: Portfolio vs. Realized Gains") ///
    graphregion(color(white)) ///
    ylabel(0(2)10, nogrid)

graph export "working-data/graphs/sigma_combined.png", width(2400) replace


	/// Accrued gains: one chart per category from sigmas-acc.xlsx

	// Total financial assets
	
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

	
	// Corporate equity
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
		
	
	// Bonds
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
			

	/// Delta range chart: one row per comparison, read from deltas.xlsx

	// Income decile 10 vs. 1
	import excel "working-data\deltas.xlsx", sheet("dec10_v_dec1") clear

	rename A year 
	rename D dec10_v_dec1
	
	tempfile dec10_v_dec1
	save `dec10_v_dec1', replace 
	
	
	// Spending decile 10 vs. 1
	import excel "working-data\deltas.xlsx", sheet("dec10_v_dec1_expen") clear

	rename A year 
	rename D dec10_v_dec1_expen
	
	tempfile dec10_v_dec1_expen
	save `dec10_v_dec1_expen', replace 
	
	
	// Income decile 10 vs. 9
	import excel "working-data\deltas.xlsx", sheet("dec10_v_dec9") clear

	rename A year 
	rename D dec10_v_dec9
	
	tempfile dec10_v_dec9
	save `dec10_v_dec9', replace 
	
	
	// Homeowners vs. everyone else
	import excel "working-data\deltas.xlsx", sheet("own_v_rent") clear

	rename A year 
	rename D own_v_rent
	
	tempfile own_v_rent
		save `own_v_rent', replace
	
		// Ages 45-54 vs. 55-65, then merge all five comparisons by year
		import excel "working-data\deltas.xlsx", sheet("age_45_65") clear

	rename A year 
	rename D age_45_65
	
	merge 1:1 year using `dec10_v_dec9'
		drop _merge 
	
	merge 1:1 year using `dec10_v_dec1_expen'
		drop _merge 
		
	merge 1:1 year using `dec10_v_dec1'
		drop _merge 
	
	merge 1:1 year using `own_v_rent'
		drop _merge 

* ---- reshape long; ypos 5 = top row, 1 = bottom row ----
rename dec10_v_dec1       delta4
rename dec10_v_dec9       delta3
rename dec10_v_dec1_expen delta2
rename own_v_rent         delta1
rename age_45_65          delta5

reshape long delta, i(year) j(ypos)

* ---- min / max and the years they occur ----
bysort ypos: egen dmax    = max(delta)
bysort ypos: egen dmin    = min(delta)
bysort ypos: egen max_yr  = max(cond(delta == dmax, year, .))
bysort ypos: egen min_yr  = max(cond(delta == dmin, year, .))
bysort ypos: gen  tag     = (_n == 1)

* ---- rescale to $ thousands ----
foreach v in delta dmin dmax {
    gen `v'_k = `v' / 1000
}

* ---- clean labels ----
gen lab_max = "\$" + string(dmax_k, "%9.0fc") + "(" + string(max_yr, "%4.0f") + ")"
gen lab_min = "\$" + string(dmin_k, "%9.0fc") + "(" + string(min_yr, "%4.0f") + ")"

* ---- plot ----
local blue "31 97 141"

twoway ///
    (rspike dmin_k dmax_k ypos if tag, horizontal ///
        lcolor("`blue'%40") lwidth(medthick)) ///
    (scatter ypos delta_k, ///
        msymbol(Oh) mcolor(gs10) msize(small)) ///
    (scatter ypos dmax_k if tag, ///
        msymbol(O) mcolor("`blue'") msize(large) ///
        mlabel(lab_max) mlabposition(12) mlabcolor(gs4) mlabsize(medsmall)) ///
    (scatter ypos dmin_k if tag, ///
        msymbol(O) mfcolor(white) mlcolor("`blue'") mlwidth(medthick) msize(large) ///
        mlabel(lab_min) mlabposition(6) mlabcolor(gs4) mlabsize(medsmall)), ///
    ylabel(5 "Ages 45-54 vs. 55-65" ///
           4 "Income decile 10 vs. 1" ///
           3 "Income decile 10 vs. 9" ///
           2 "Spending decile 10 vs. 1" ///
           1 "Owners vs. renters", ///
           angle(0) noticks nogrid labsize(medsmall)) ///
    yscale(range(0.4 5.6) noline) ytitle("") ///
    xlabel(0(50)300, format(%9.0fc) labsize(medsmall) grid glcolor(gs14) glwidth(vthin)) ///
    xscale(range(-50 320)) ///
    xtitle("Spending gap between groups, \$ thousands (2025 dollars)", size(medsmall) margin(t=3)) ///
    title("Range of spending gaps, 2000–2025", position(11) span size(large)) ///
    subtitle("Filled dot = max, open dot = min across 26 years (year in parentheses); grey circles = individual years", ///
        position(11) span size(small) color(gs6)) ///
    legend(off) ///
    scheme(s1mono) ///
    xsize(11) ysize(6.5) ///
    graphregion(color(white) margin(l=4 r=10 t=3 b=3)) ///
    plotregion(color(white) margin(medium))

graph export "working-data/graphs/delta_range.png", width(2800) replace