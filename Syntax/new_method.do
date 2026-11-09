/* New method (realized capital gains)
Compares top-decile membership in the SCF with and without realized capital
gains. Households in the top decile only when gains are counted are entrants,
those in it only without gains are exiters, and those in both are overlap.
Saves the pooled SCF file (clean_scf, used by accrual.do), summary tables by
group, and entrant/exiter shares by year (sigmas-kg.xlsx).
*/

clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

// Load each SCF summary extract, apply value labels, and set year to the
// income year (survey year - 1)
foreach x in 2025 2022 2019 2016 2013 2010 2007 2004 2001 1998 {

	use "raw-data/rscfp`x'", clear
	do "Syntax/scf_value_labels.do"

	* Y1    = case ID x implicate number (unique per record)
	* YY1   = household case ID (same across the 5 implicates)
	* wgt   = SCF sampling weight
	* KGINC = realized capital gain/loss income for the year

	gen year = `x' - 1

	tempfile scf_`x'
	save `scf_`x'', replace

}

foreach x in 2025 2022 2019 2016 2013 2010 2007 2004 2001 1998 {

use `scf_`x'', clear

* Deflator: the reciprocal of the Fed's SAS CPIADJ factor, keyed by income year
* (survey year - 1), with 2021 = 1
* WILL NEED TO ADD THIS FOR 20205
gen double cpi_deflator = .
replace cpi_deflator = 2400/4789 if year == 1997
replace cpi_deflator = 2614/4789 if year == 2000
replace cpi_deflator = 2785/4789 if year == 2003
replace cpi_deflator = 3058/4789 if year == 2006
replace cpi_deflator = 3204/4789 if year == 2009
replace cpi_deflator = 3438/4789 if year == 2012
replace cpi_deflator = 3548/4789 if year == 2015
replace cpi_deflator = 3775/4789 if year == 2018
replace cpi_deflator = 4376/4789 if year == 2021
replace cpi_deflator = 4789/4789 if year == 2024

* Applied to every dollar variable in the Fed's SAS VALUE{*} array
* (assets, debt, net worth, income and payments)
foreach v of varlist income networth asset debt fin liq cds nmmf stocks ///
	bond retqliq savbnd cashli othma othfin nfin vehic houses oresre ///
	nnresre bus othnfin mrthel resdbt othloc ccbal bnpl install odebt ///
	kgtotal kghouse kgore kgbus kgstmf tpay mortpay conspay revpay ///
	equity deq vlease reteq norminc checking saving mma call homeeq ///
	irakh veh_inst edn_inst oth_inst heloc nh_mort wageinc ///
	bussefarminc intdivinc kginc ssretinc transfothinc {
	replace `v' = `v' * cpi_deflator
}


// Income without realized capital gains; only positive values are kept
gen inc_no_kg = income - kginc
keep if inc_no_kg > 0

sum inc_no_kg [aw = wgt]
	local mean_no_kg = r(mean)
	
sum income [aw = wgt]
	local mean_w_kg = r(mean)


// Top decile without gains (group A) and with gains (group B). sigma is the
// share of group B not in group A, divided by 10.
xtile decile_no_kg = inc_no_kg [pw=wgt], nq(10)
xtile decile_kg = income [pw=wgt], nq(10)
		// Doing some calculations here for the numerical example in the article 


gen group_a = 1 if decile_no_kg == 10 
	replace group_a = 0 if mi(group_a)
		
gen group_b = 1 if decile_kg == 10 
	replace group_b = 0 if mi(group_b)

	
gen overlap = 1 if group_a == 1 & group_b == 1
	replace overlap = 0 if mi(overlap)
	

sum overlap [aw = wgt] if group_b == 1
	local frac_overlap = r(mean)
	
	gen sigma = (1-`frac_overlap')/10
	
// Same idea for the top 5% and top 1% (delta_5, delta_1); not used downstream
xtile perc_no_kg = inc_no_kg [pw=wgt], nq(100)
xtile perc_kg = income [pw=wgt], nq(100)

gen group_a_5 = 1 if perc_no_kg >= 95 
	replace group_a_5 = 0 if mi(group_a_5)
		
gen group_b_5 = 1 if perc_kg >= 95  
	replace group_b_5 = 0 if mi(group_b_5)

	
gen overlap_5 = 1 if group_a_5 == 1 & group_b_5 == 1
	replace overlap_5 = 0 if mi(overlap_5)
	

sum overlap_5 [aw = wgt]
	local frac_overlap_5 = r(mean)
	
	gen delta_5 = (1-`frac_overlap_5')/10
	
	
	gen group_a_1 = 1 if perc_no_kg >= 99
	replace group_a_1 = 0 if mi(group_a_1)
		
gen group_b_1 = 1 if perc_kg >= 99  
	replace group_b_1 = 0 if mi(group_b_1)

	
gen overlap_1 = 1 if group_a_1 == 1 & group_b_1 == 1
	replace overlap_1 = 0 if mi(overlap_1)
	

sum overlap_1 [aw = wgt]
	local frac_overlap_1 = r(mean)
	
	gen delta_1 = (1-`frac_overlap_1')/10
	
// Indicators for having realized gains and for self-employment (occat1 == 2)
gen has_kg = 1 if kginc > 0
	replace has_kg = 0 if mi(has_kg)

gen self_emp_mark = 1 if occat1 == 2 
	replace self_emp_mark = 0 if mi(self_emp_mark)
	
	// Entrants: top decile only with gains. Exiters: only without. Overlap: both.
	gen type = ""
		replace type = "enter" if group_a == 0 & group_b == 1 
		replace type = "exit" if group_a == 1 & group_b == 0
		replace type = "overlap" if group_a == 1 & group_b == 1
		
	gen entrant = 1 if type == "enter"
		replace entrant = 0 if mi(entrant)
		
	gen exiter = 1 if type == "exit"
		replace exiter = 0 if mi(exiter)
	
	sum entrant [aw=wgt], detail
		local entrant_`x' = r(mean)
		
	sum exiter [aw=wgt], detail
		local exiter_`x' = r(mean)

	
	// The tables below describe each group by income, inc_no_kg, kginc, networth, age, occat1 and self_emp_mark
	


				  
	tempfile new_scf_`x'
	
	save `new_scf_`x'', replace
	
}



// 1998 is already in memory from the last pass of the loop; append the rest
foreach yr in 2025 2022 2019 2016 2013 2010 2007 2004 2001 {
	append using `new_scf_`yr''
}

sum income if decile_kg == 10 & year == 2003 [aw = wgt], detail
sum inc_no_kg if decile_no_kg == 10 & year == 2003 [aw = wgt], detail

save "working-data/clean_scf", replace

// 2025 survey only (income year 2024), the only year with totspendnh; used
// by the spending-gap section at the end of this file
preserve
	keep if year == 2024
	tempfile scf_2025_clean
	save `scf_2025_clean', replace
restore

// Summary tables by group (top income decile, all years pooled)

* entrants
estpost tabstat income inc_no_kg kginc networth age occat1 self_emp_mark if type == "enter" [aw=wgt], ///
    statistics(mean p50 count) columns(statistics)
matrix hh = e(count) / 5   // each household appears once per implicate (5)
estadd matrix count = hh, replace
est store A

* exiters
estpost tabstat income inc_no_kg kginc networth age occat1 self_emp_mark if type == "exit" [aw=wgt], ///
    statistics(mean p50 count) columns(statistics)
matrix hh = e(count) / 5   // each household appears once per implicate (5)
estadd matrix count = hh, replace
est store B

* overlap
estpost tabstat income inc_no_kg kginc networth age occat1 self_emp_mark if type == "overlap" [aw=wgt], ///
    statistics(mean p50 count) columns(statistics)
matrix hh = e(count) / 5   // each household appears once per implicate (5)
estadd matrix count = hh, replace
est store C


* Combine into one table. `x' still holds 1998 from the loop above, so the file
* is named sum_table_decile_1998.tex even though it covers all years.
esttab A B C using "working-data/new-method/sum_table_decile.tex", replace ///
    cells("mean(fmt(%9.2f) label(Mean)) p50(fmt(%9.2f) label(Median)) count(fmt(%9.0fc) label(Households))") ///
    mtitles("Entrants" "Exiters" "Overlap") ///
    label noobs ///
    title("Summary Statistics by Group") ///
    varlabels(income "Income" inc_no_kg "Income (excl. capital gains)" ///
              kginc "Capital Gains Income" networth "Net Worth" ///
              age "Age" occat1 "Employment Category" self_emp_mark "Self Employment")
				  
				  
				  
// Share of households that are entrants and exiters, by year, exported to sigmas-kg.xlsx
capture postutil clear
postfile handle year entrant_mean exiter_mean using entrant_exiter_results, replace

foreach x in 2024 2021 2018 2015 2012 2009 2006 2003 2000 1997 {  
    sum entrant [aw=wgt] if year == `x', detail
    local entrant_`x' = r(mean)
    
    sum exiter [aw=wgt] if year == `x', detail
    local exiter_`x' = r(mean)
    
    post handle (`x') (`entrant_`x'') (`exiter_`x'')
}

postclose handle

use entrant_exiter_results, clear
list, clean

	export excel "working-data/sigmas-kg", replace



/// ===================================================================
/// Spending gap between realized-gains entrants and exiters, using
/// totspendnh (total spending excluding housing). totspendnh exists only
/// in the 2025 SCF (income year 2024), so this is one number:
///   delta           = (mean spending of entrants - mean spending of exiters)
///                     / mean spending of all households in the analysis sample
///   dollar_val      = delta * mean spending of all households (2024 dollars)
///   dollar_val_2025 = dollar_val * CPI_2025 / CPI_2024 (CPI-U annual averages)
/// Means pool the 5 implicates with [aw=wgt]. Output:
/// working-data/spending-delta.xlsx, sheet "realized". accrual.do writes the
/// accrued (portfolio) version to the same file, sheet "accrued_portfolio".
/// ===================================================================

use `scf_2025_clean', clear

sum totspendnh [aw=wgt]
	local spend_all = r(mean)
sum totspendnh [aw=wgt] if type == "enter"
	local spend_enter = r(mean)
sum totspendnh [aw=wgt] if type == "exit"
	local spend_exit = r(mean)

// CPI-U, all items, U.S. city average, not seasonally adjusted, annual average
import delimited "raw-data\CPIAUCNS.csv", clear
	gen year = real(substr(observation_date, 1, 4))
	collapse (mean) cpiaucns, by(year)
	foreach yr in 2024 2025 {
		summarize cpiaucns if year == `yr', meanonly
		local cpi_`yr' = r(mean)
	}

clear
set obs 1
gen year = 2024
gen delta = (`spend_enter' - `spend_exit') / `spend_all'
gen dollar_val = delta * `spend_all'
gen dollar_val_2025 = dollar_val * (`cpi_2025' / `cpi_2024')

list, clean
export excel "working-data/spending-delta", sheet("realized", replace) firstrow(variables)



