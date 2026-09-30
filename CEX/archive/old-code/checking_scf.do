clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

*=========================================================================
* PART A: Load and stack SCF waves, deflate to real dollars
*=========================================================================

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

foreach x in 2022 2019 2016 2013 2010 2007 2004 2001 {

	append using `scf_`x''

}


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

xtile decile = inc_no_kg [pw=wgt], nq(10)
tabstat inc_no_kg, by(decile) stat(min max)

gen has_kg = 1 if kginc > 0 
	replace has_kg = 0 if mi(has_kg)
	
	
	
/// BUILDING TABLES FOR JOHN 
/*summary stats for each component of income, X:

(all of these should be weighted)

mean 
fraction of population with X < 0 
fraction of population with X == 0
min
p10
p25
p50 (median)
p75
p90
p95
p99
max
*/


preserve
	keep if year == 2021

	local xvars bussefarminc intdivinc kginc ssretinc transfothinc norminc equitinc inc_no_kg income wageinc
	local nvars : word count `xvars'

	matrix results = J(`nvars', 12, .)
	local rownames ""

	local i = 0
	foreach x of local xvars {
		local ++i
		local rownames `"`rownames' `x'"'

		sum `x' [aw=wgt], detail
		matrix results[`i',1]  = r(mean)
		matrix results[`i',4]  = r(min)
		matrix results[`i',5]  = r(p10)
		matrix results[`i',6]  = r(p25)
		matrix results[`i',7]  = r(p50)
		matrix results[`i',8]  = r(p75)
		matrix results[`i',9]  = r(p90)
		matrix results[`i',10] = r(p95)
		matrix results[`i',11] = r(p99)
		matrix results[`i',12] = r(max)

		sum `x' [aw=wgt] if `x' < 0 & !missing(`x')
		local sum_neg = r(sum_w)
		sum `x' [aw=wgt] if !missing(`x')
		local sum_tot = r(sum_w)
		matrix results[`i',2] = `sum_neg' / `sum_tot'

		sum `x' [aw=wgt] if `x' == 0
		local sum_zero = r(sum_w)
		matrix results[`i',3] = `sum_zero' / `sum_tot'
	}

	matrix rownames results = `rownames'
	matrix colnames results = mean frac_neg frac_zero min p10 p25 p50 p75 p90 p95 p99 max

	matrix list results, format(%9.2f)

	matrix M = results
	local nrows = rowsof(M)
	local ncols = colsof(M)
	local cnames : colnames M
	local rnames : rownames M

	file open texout using "working-data/summary-tables/income_summary_scf.tex", write replace
matrix M = results
local nrows = rowsof(M)
local ncols = colsof(M)
local cnames : colnames M
local rnames : rownames M

file write texout "\begin{tabular}{l*{`ncols'}{r}}" _n
file write texout "\hline\hline" _n
file write texout "Variable"
foreach c of local cnames {
    file write texout " & `c'"
}
file write texout " \\" _n
file write texout "\hline" _n

forvalues i = 1/`nrows' {
    local rn : word `i' of `rnames'
    file write texout "`rn'"
    forvalues j = 1/`ncols' {
        local val = M[`i',`j']
        file write texout " & " %9.2f (`val')
    }
    file write texout " \\" _n
}

file write texout "\hline\hline" _n
file write texout "\end{tabular}" _n
file close texout




	keep if year == 2021


	local xvars bussefarminc intdivinc kginc ssretinc transfothinc norminc equitinc inc_no_kg income wageinc
	local nvars : word count `xvars'
	matrix results = J(`nvars', 13, .)
	local rownames ""
	local i = 0
	foreach x of local xvars {
		local ++i
		local rownames `"`rownames' `x'"'

		* Percentiles among positive-valued records only
		sum `x' [aw=wgt] if `x' > 0 & !missing(`x'), detail
		matrix results[`i',5]  = r(min)
		matrix results[`i',6]  = r(p10)
		matrix results[`i',7]  = r(p25)
		matrix results[`i',8]  = r(p50)
		matrix results[`i',9]  = r(p75)
		matrix results[`i',10] = r(p90)
		matrix results[`i',11] = r(p95)
		matrix results[`i',12] = r(p99)
		matrix results[`i',13] = r(max)

		* Unconditional mean (all records)
		sum `x' [aw=wgt]
		matrix results[`i',1] = r(mean)

		* Mean conditional on positive income
		sum `x' [aw=wgt] if `x' > 0 & !missing(`x')
		matrix results[`i',2] = r(mean)

		sum `x' [aw=wgt] if `x' < 0 & !missing(`x')
		local sum_neg = r(sum_w)
		sum `x' [aw=wgt] if !missing(`x')
		local sum_tot = r(sum_w)
		matrix results[`i',3] = `sum_neg' / `sum_tot'

		sum `x' [aw=wgt] if `x' == 0
		local sum_zero = r(sum_w)
		matrix results[`i',4] = `sum_zero' / `sum_tot'
	}
	matrix rownames results = `rownames'
	matrix colnames results = mean mean_pos frac_neg frac_zero min p10 p25 p50 p75 p90 p95 p99 max
	matrix list results, format(%9.2f)

	matrix M = results
	local nrows = rowsof(M)
	local ncols = colsof(M)
	local cnames : colnames M
	local rnames : rownames M

	file open texout using "working-data/summary-tables/inc_sum_scf_no0s.tex", write replace
	file write texout "\begin{tabular}{l*{`ncols'}{r}}" _n
	file write texout "\hline\hline" _n
	file write texout "Variable"
	foreach c of local cnames {
	    file write texout " & `c'"
	}
	file write texout " \\" _n
	file write texout "\hline" _n
	forvalues i = 1/`nrows' {
	    local rn : word `i' of `rnames'
	    file write texout "`rn'"
	    forvalues j = 1/`ncols' {
	        local val = M[`i',`j']
	        file write texout " & " %9.2f (`val')
	    }
	    file write texout " \\" _n
	}
	file write texout "\hline\hline" _n
	file write texout "\end{tabular}" _n
	file close texout
restore
	
	
	
	
	

*=========================================================================
* PART A2: SCF income (excl. capital gains) vs. CEX income before taxes
*=========================================================================

preserve
	collapse (mean) inc_no_kg [pweight = wgt], by(year)

	merge 1:m year using "working-data/time-series-expen-data"

	keep if _merge == 3 & decile == 0
	gen ratio = inc_no_kg/fincbtxm_annual
	keep year inc_no_kg fincbtxm_annual ratio

	*----------------------------------------------------------*
	* Export inc_no_kg / fincbtxm_annual / ratio table to LaTeX
	*----------------------------------------------------------*

	sort year

	file open comptable using "working-data/income_comparison_table.tex", write replace

	file write comptable "\begin{table}[htbp]" _n
	file write comptable "\centering" _n
	file write comptable "\caption{SCF Income (Net of Capital Gains) vs. CEX Income Before Taxes}" _n
	file write comptable "\label{tab:income_comparison}" _n
	file write comptable "\begin{tabular}{lrrr}" _n
	file write comptable "\toprule" _n
	file write comptable "Year & Income excl.\ Cap.\ Gains & CEX Income Before Taxes & Ratio \\\\" _n
	file write comptable "\midrule" _n

	local N = _N
	forvalues i = 1/`N' {
		local yr  = year[`i']
		local inc : display %12.2fc inc_no_kg[`i']
		local fin : display %12.2fc fincbtxm_annual[`i']
		local rat : display %9.3f ratio[`i']

		file write comptable "`yr' & `inc' & `fin' & `rat' \\\\" _n
	}

	file write comptable "\bottomrule" _n
	file write comptable "\end{tabular}" _n
	file write comptable "\end{table}" _n

	file close comptable
restore

*=========================================================================
* PART B: SCF -> CEX capital gains imputation: full pipeline
*
* Step 1: Estimate regression in SCF
* Step 2: Save SCF benchmark totals (actual kginc, by year)
* Step 3: Apply the regression to CEX to generate kginc_hat
* Step 4: Compute CEX imputed totals, by year
* Step 5: Compute scaling factor (SCF benchmark / CEX imputed) per year
* Step 6: Apply scaling factor, save final adjusted CEX file
*=========================================================================

eststo clear

eststo scf_model: regress kginc ///
	c.age c.age##c.age ///
	i.married ///
	kids ///
	i.edcl ///
	i.racecl4 ///
	i.housecl ///
	i.decile ///
	year ///
	[aweight=wgt] if has_kg == 1, vce(cluster yy1)
	estimates store scf_model


eststo prob_kg:	logit has_kg ///
	c.age##c.age ///
	i.married ///
	kids ///
	i.edcl ///
	i.racecl4 ///
	i.housecl ///
	i.decile ///
	year ///
	, vce(cluster yy1)
	estimates store prob_kg

esttab scf_model prob_kg using "working-data/scf_kginc_regression.tex", replace ///
	booktabs ///
	label ///
	b(%9.3f) se(%9.3f) ///
	star(* 0.10 ** 0.05 *** 0.01) ///
	title("SCF Regression: Predicting Capital Gains Income") ///
	mtitles("KGINC") ///
	stats(N r2_a, labels("Observations" "Adj. R-squared") fmt(%9.0fc %9.3f)) ///
	nonotes addnotes("Standard errors clustered by household (YY1). * p<0.10, ** p<0.05, *** p<0.01.")



// see min and max for each decile to check for weird cutoffs 
// conditional distribution, given shared x variables, what do we know about the conditional distribution of the y variable of interest 
// what is the prob you have? If you do, how much? 
// regress only on the subset of those who DO have capital gains 
// Among the people who do have gains, what is the mean given characters
// create 2 records of every obs, make one yes and one no, sample mean = original record sample mean * prob of yes from logit 

// weight = 1000 with some characteristics, based on logit, suppose 40% chance of kg, take record, split into 2, one is yes (give them a sample weight of 1000 * .4) and one is no (sample weight * 1-.4) 
// Reasoning: why does this adjustment improves? We know kg are unevenly distributed across and within income groups. Once included in CEX, does it change consumption share metrics over time? If you don't split it up into 0 and non-zero income ranks, then it is smearing where people are moving. Provides a better picture 

// Given machine-ary, should try to see the diff between 2-stage linear logit thing and ML random forest  (divides the buckets for each x variable and combinations of those x variables that divides the data up in a way that predicts your Y variable)
	// Rather than turning a cont variable into buckets, figures out where to place the cutoff that maximizes the predictive value to get your y variable 
	// Decision trees to map to capital gains and randomly samples from one of those values 
	// Maybe use as a robustness test 

	
	
*---  Compute SCF's own actual (not predicted) kginc total, by year ----
preserve
	collapse (mean) kginc_actual_total = kginc [pweight=wgt], by(year)
	tempfile scf_kginc_benchmark
	save `scf_kginc_benchmark', replace
	list
restore

preserve
	collapse (mean) inc_benchmark = inc_no_kg [pweight=wgt], by(year)
	tempfile scf_inc_bm
	save `scf_inc_bm'
restore

*=========================================================================
* PART C: CEX -- apply the SCF regression, generate kginc_hat
*=========================================================================

use "raw-data/cex-all-years.dta", clear
* must contain: age, married, kids, edcl, racecl4, housecl, wageinc, year,
* and your CEX population weight (assumed "wgt" below -- change if
* your variable name differs), all coded/constructed to match SCF's
* definitions as closely as possible.

estimates restore prob_kg 
predict p_kg, pr

duplicates report 
duplicates drop
// there are 12174 pairs of complete dups, making the exec decision to drop. will want to look into why they are complete dups?

// summary stats on the different components of income 
// weighted mean, median, 10th, 25, 75, 90 (moments of distribution) 

expand 2
bysort year newid: gen marker = _n 
tab marker,m  
// only ones and twos, good 

gen kg_wgt = wgt * p_kg if marker == 1
replace kg_wgt = wgt * (1-p_kg) if marker == 2

estimates restore scf_model
predict kginc_hat_xb, xb

gen kginc_hat = kginc_hat_xb if marker == 1
replace kginc_hat = 0 if marker == 2


*--- Compute CEX's imputed kginc total, by year -------------------------
preserve
	collapse (mean) kginc_hat_total = kginc_hat [pweight=kg_wgt], by(year)
	tempfile cex_kginc_hat_totals
	save `cex_kginc_hat_totals', replace
restore

preserve
	collapse (mean) inc_ttl = inc_no_kg [pweight=kg_wgt], by(year)
	tempfile cex_inc_hat_ttls
	save `cex_inc_hat_ttls', replace
restore

*=========================================================================
* Build scaling factors and apply them
*=========================================================================

*--- Merge SCF benchmark totals onto CEX imputed kginc totals -----------
preserve
	use `cex_kginc_hat_totals', clear
	merge 1:1 year using `scf_kginc_benchmark'

	* SCF is only fielded every 3 years, so most CEX years won't have an
	* exact match. Interpolate the benchmark across CEX years using the
	* SCF wave points you do have.
	tsset year
	ipolate kginc_actual_total year, gen(kginc_benchmark_interp) epolate

	*--- Compute the scaling factor, by year -----------------------------
	gen scale_factor_kg = kginc_benchmark_interp / kginc_hat_total

	keep year scale_factor_kg
	tempfile kginc_scale_factors
	save `kginc_scale_factors', replace
restore

*--- Merge SCF benchmark totals onto CEX income totals -------------------
preserve
	use `cex_inc_hat_ttls', clear
	merge 1:1 year using `scf_inc_bm'

	tsset year
	ipolate inc_benchmark year, gen(inc_benchmark_interp) epolate

	gen scale_factor_inc = inc_benchmark_interp / inc_ttl

	keep year scale_factor_inc
	tempfile inc_scale_factors
	save `inc_scale_factors', replace
restore


*=========================================================================
* PART D: Apply the scaling factors to household-level CEX predictions
*=========================================================================

use "raw-data/cex-all-years.dta", clear
estimates restore scf_model
predict kginc_hat, xb

merge m:1 year using `kginc_scale_factors'
drop if _merge==2
drop _merge

merge m:1 year using `inc_scale_factors'
drop if _merge==2
drop _merge

gen kginc_hat_adj_kg  = kginc_hat * scale_factor_kg
gen kginc_hat_adj_inc = kginc_hat * scale_factor_inc


gen inc_kg_adj = kginc_hat_adj_kg + inc_no_kg
gen inc_inc_adj = kginc_hat_adj_inc + inc_no_kg


drop if year == 2000

save "working-data/kg_inc", replace



*=========================================================================
* PART E: Table -- mean kginc_hat and kginc_hat_adj by year x decile,
* with a "Total" row per year
*=========================================================================

* income deciles WITHIN each year (so "decile 10" means top 10% for
* that specific year, not pooled across the whole panel)


*--- by-decile means, population-weighted ---*
preserve
	collapse (mean) mean_kginc_hat=kginc_hat ///
					mean_kginc_hat_adj=kginc_hat_adj_kg ///
					mean_inc_hat_adj = kginc_hat_adj_inc [pweight=wgt], ///
					by(year decile)
	tempfile bydecile
	save `bydecile'
restore

*--- year-level totals (all deciles pooled) ---*
preserve
	collapse (mean) mean_kginc_hat=kginc_hat ///
					mean_kginc_hat_adj=kginc_hat_adj_kg ///
					mean_inc_hat_adj=kginc_hat_adj_inc [pweight=wgt], ///
					by(year)
	gen decile = 0
	tempfile totals
	save `totals'
restore

*--- combine and label ---*
use `bydecile', clear
append using `totals'

label define decile_lbl 0 "Total" 1 "1 (lowest)" 2 "2" 3 "3" 4 "4" ///
	5 "5" 6 "6" 7 "7" 8 "8" 9 "9" 10 "10 (highest)", replace
label values decile decile_lbl
label variable mean_kginc_hat "Mean predicted kginc (unadjusted)"
label variable mean_kginc_hat_adj "Mean predicted kginc (scaled to SCF kg benchmark)"
label variable mean_inc_hat_adj "Mean predicted kginc (scaled to SCF income benchmark)"

sort year decile
order year decile mean_kginc_hat mean_kginc_hat_adj mean_inc_hat_adj

list, sepby(year) clean

*----------------------------------------------------------*
* Export kginc_hat / kginc_hat_adj / inc_hat_adj by year x decile table to LaTeX
*----------------------------------------------------------*

* assumes the combined dataset from the previous step is in memory:
* year decile mean_kginc_hat mean_kginc_hat_adj mean_inc_hat_adj

sort year decile

file open kgtable using "working-data/kginc_by_year_decile.tex", write replace

file write kgtable "\begin{longtable}{llrrr}" _n
file write kgtable "\caption{Mean Predicted Capital Gains Income by Year and Decile} \label{tab:kginc_by_year_decile} \\" _n
file write kgtable "\toprule" _n
file write kgtable "Year & Decile & Mean \$\hat{kginc}\$ (unadj.) & Mean \$\hat{kginc}\$ (kg-adj.) & Mean \$\hat{kginc}\$ (inc-adj.) \\" _n
file write kgtable "\midrule" _n
file write kgtable "\endfirsthead" _n
file write kgtable "\multicolumn{5}{c}{\tablename\ \thetable{} -- continued} \\" _n
file write kgtable "\toprule" _n
file write kgtable "Year & Decile & Mean \$\hat{kginc}\$ (unadj.) & Mean \$\hat{kginc}\$ (kg-adj.) & Mean \$\hat{kginc}\$ (inc-adj.) \\" _n
file write kgtable "\midrule" _n
file write kgtable "\endhead" _n
file write kgtable "\midrule \multicolumn{5}{r}{\textit{Continued on next page}} \\" _n
file write kgtable "\endfoot" _n
file write kgtable "\bottomrule" _n
file write kgtable "\endlastfoot" _n

local prioryear = .
local N = _N
forvalues i = 1/`N' {
	local yr = year[`i']
	local dec = decile[`i']
	local mh : display %9.2fc mean_kginc_hat[`i']
	local ma : display %9.2fc mean_kginc_hat_adj[`i']
	local mi : display %9.2fc mean_inc_hat_adj[`i']
	local declbl : label (decile) `dec'

	if `yr' != `prioryear' & `prioryear' != . {
		file write kgtable "\midrule" _n
	}

	if "`declbl'" == "Total" {
		file write kgtable "`yr' & \textbf{Total} & \textbf{`mh'} & \textbf{`ma'} & \textbf{`mi'} \\" _n
	}
	else {
		file write kgtable " & `declbl' & `mh' & `ma' & `mi'  \\" _n
	}

	local prioryear = `yr'
}

file write kgtable "\bottomrule" _n
file write kgtable "\end{longtable}" _n

file close kgtable






