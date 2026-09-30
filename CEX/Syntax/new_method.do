clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

foreach x in 2022 2019 2016 2013 2010 2007 2004 2001 1998 {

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

foreach x in 2022 2019 2016 2013 2010 2007 2004 2001 1998 {

use `scf_`x'', clear

* Build the deflator (reciprocal of the SAS CPIADJ factor), keyed by survey year
gen double cpi_deflator = .
replace cpi_deflator = 2400/4376 if year == 1997
replace cpi_deflator = 2614/4376 if year == 2000
replace cpi_deflator = 2785/4376 if year == 2003
replace cpi_deflator = 3058/4376 if year == 2006
replace cpi_deflator = 3204/4376 if year == 2009
replace cpi_deflator = 3438/4376 if year == 2012
replace cpi_deflator = 3548/4376 if year == 2015
replace cpi_deflator = 3775/4376 if year == 2018
replace cpi_deflator = 4376/4376 if year == 2021

* Apply to every dollar variable in the SAS ARRAY VALUE{*} list
* (asset, debt, net worth, income, and payment variables)
foreach v of varlist income networth asset debt fin liq cds nmmf stocks ///
	bond retqliq savbnd cashli othma othfin nfin vehic houses oresre ///
	nnresre bus othnfin mrthel resdbt othloc ccbal bnpl install odebt ///
	kgtotal kghouse kgore kgbus kgstmf tpay mortpay conspay revpay ///
	equity deq vlease reteq norminc checking saving mma call homeeq ///
	irakh veh_inst edn_inst oth_inst heloc nh_mort wageinc ///
	bussefarminc intdivinc kginc ssretinc transfothinc {
	replace `v' = `v' * cpi_deflator
}


gen inc_no_kg = income - kginc
keep if inc_no_kg > 0

sum inc_no_kg [aw = wgt]
	local mean_no_kg = r(mean)
	
sum income [aw = wgt]
	local mean_w_kg = r(mean)


xtile decile_no_kg = inc_no_kg [pw=wgt], nq(10)
xtile decile_kg = income [pw=wgt], nq(10)

gen group_a = 1 if decile_no_kg == 10 
	replace group_a = 0 if mi(group_a)
		
gen group_b = 1 if decile_kg == 10 
	replace group_b = 0 if mi(group_b)

	
gen overlap = 1 if group_a == 1 & group_b == 1
	replace overlap = 0 if mi(overlap)
	

sum overlap [aw = wgt] if group_b == 1
	local frac_overlap = r(mean)
	
	gen sigma = (1-`frac_overlap')/10
	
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
	
gen has_kg = 1 if kginc > 0 
	replace has_kg = 0 if mi(has_kg)

gen self_emp_mark = 1 if occat1 == 2 
	replace self_emp_mark = 0 if mi(self_emp_mark)
	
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

	
	//  their income (income and inc_no_kg), gains (kginc), net worth (networth), age (age), self-employment (occat1)
	

// deciles 

* entrants
estpost tabstat income inc_no_kg kginc networth age occat1 self_emp_mark if type == "enter" [aw=wgt], ///
    statistics(mean p50 count) columns(statistics)
est store A

* exiters
estpost tabstat income inc_no_kg kginc networth age occat1 self_emp_mark if type == "exit" [aw=wgt], ///
    statistics(mean p50 count) columns(statistics)
est store B

*overlap
estpost tabstat income inc_no_kg kginc networth age occat1 self_emp_mark if type == "overlap" [aw=wgt], ///
    statistics(mean p50 count) columns(statistics)
est store C


* Combine into one table
esttab A B C using "working-data/new-method/sum_table_decile_`x'.tex", replace ///
    cells("mean(fmt(%9.2f) label(Mean)) p50(fmt(%9.2f) label(Median)) count(fmt(%9.0f) label(Total))") ///
    mtitles("Entrants" "Exiters" "Overlap") ///
    label ///
    title("Summary Statistics by Group") ///
    varlabels(income "Income" inc_no_kg "Income (excl. capital gains)" ///
              kginc "Capital Gains Income" networth "Net Worth" ///
              age "Age" occat1 "Employment Category" self_emp_mark "Self Employment")
				  
	tempfile new_scf_`x'
	
	save `new_scf_`x'', replace
	
}

foreach yr in 2022 2019 2016 2013 2010 2007 2004 2001 {
	append using `new_scf_`yr''
}

save "working-data/clean_scf", replace


capture postutil clear
postfile handle year entrant_mean exiter_mean using entrant_exiter_results, replace

foreach x in 2021 2018 2015 2012 2009 2006 2003 2000 1997 {  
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



