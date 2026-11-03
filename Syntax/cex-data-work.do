/* SCF coding
Builds a CEX household file for 2000-2025 with demographics and income
variables recoded to match SCF definitions. Saves a full quarterly version
(for delta_comps) and a one-record-per-household version (for the SCF
comparison), then writes 2021 income summary tables.
*/

clear all
set more off
cd "C:\Users\mh2892\Documents\CEX"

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
			// Stack the five files for year `x': this year's Q1-Q4 and next year's Q1.
			// survey_marker records the source file (1 = this Q1, 2-4 = Q2-Q4,
			// 5 = next Q1). From 2020 on, Q1 comes from the previous year's folder.
			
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
				tostring NEWID, replace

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
				tostring NEWID, replace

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
				tostring NEWID, replace
				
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
				tostring NEWID, replace
			}
		
			tab survey_marker, m
			
		if `x' == 24 {
			// 2024 calls food at home GROCERCQ; rename it to match earlier years
			capture rename GROCERCQ FDHOMECQ 
		}
		
		if `x' <= 3 {
			rename FINCBTAX FINCBTXM
		}
					capture drop hh_id_derived
					* Household (CU) id: NEWID without its last digit, which is the
					* interview number (BLS PUMD Q&A #26). NEWID has 7 digits through
					* 2014 and 8 after.
					gen hh_id_derived = substr(NEWID, 1, strlen(NEWID) - 1)

					* Flag one record per household per year, taking the Q2 file first
					* when there is one. Any record would do: BLS collects income in the
					* 1st and 4th interviews, and survey_marker is the quarter file, not
					* the interview number.
					gen marker_priority = survey_marker
					replace marker_priority = 0 if survey_marker == 2   // Q2 file sorts first

					* Flagged rather than dropped, so the full quarterly data can be saved too
					bysort hh_id_derived (marker_priority): gen byte keep_cu = (_n == 1)
					drop marker_priority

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
	
	clear 
	use `year_2025'
		forvalues i = 2000/2024 {
		append using `year_`i'', force
	}




rename *, lower

* Diagnostic: records per household per year (the full quarterly data is still in memory)
gen cuid_check = substr(newid, 1, strlen(newid) - 1)
duplicates report cuid_check year
bys cuid_check year: gen n_records = _N
tab n_records


*----------------------------------------------------------*
* Demographic harmonization: CEX -> SCF-comparable buckets
* (with value labels matching SCF codebook definitions)
*----------------------------------------------------------*


format age_ref %9.0f
*--- marital status ---*
destring marital1, replace
gen married = (marital1==1)
recode married (1=1) (0=2), gen(married_scfcode)
label define married_lbl 1 "Married/living with partner" ///
    2 "Neither married nor living with partner", replace
label values married_scfcode married_lbl
label variable married_scfcode "Marital status of reference person"

*--- kids ---*
gen kids = perslt18
label variable kids "Number of children in CU (CEX: persons under 18)"

*--- education category ---*
destring educ_ref, replace
gen edcl = .
 replace edcl = 1 if educ_ref <= 11
 replace edcl = 2 if educ_ref == 12
 replace edcl = 3 if inrange(educ_ref, 13, 14)
 replace edcl = 4 if educ_ref >= 15
label define edcl_lbl 1 "No high school diploma/GED" ///
    2 "High school diploma or GED" ///
    3 "Some college or Assoc. degree" ///
    4 "Bachelor's degree or higher", replace
label values edcl edcl_lbl
label variable edcl "Education category of reference person"

*--- race/ethnicity ---*
destring ref_race, replace
destring hisp_ref, replace
destring origin1, replace

gen racecl4 = .
replace racecl4 = 1 if ref_race==1 & hisp_ref==2
replace racecl4 = 2 if ref_race==2 & hisp_ref==2
		replace racecl4 = 1 if ref_race==1 & origin1==2
		replace racecl4 = 2 if ref_race==2 & origin1==2	
replace racecl4 = 3 if hisp_ref==1
replace racecl4 = 4 if !inlist(ref_race,1,2) & hisp_ref==2

replace racecl4 = ref_race if mi(racecl4) & inlist(ref_race, 1, 2)
replace racecl4 = 4 if mi(racecl4)   // other races (ref_race 3-6) go to "Other"; their raw codes don't match these labels
label define racecl4_lbl 1 "White non-Hispanic" ///
    2 "Black/African-American non-Hispanic" ///
    3 "Hispanic or Latino" ///
    4 "Other or multiple race", replace
label values racecl4 racecl4_lbl
label variable racecl4 "Race/ethnicity category of reference person"

*--- urbanicity ---*
destring bls_urbn, replace 
gen reg_urban = bls_urbn
label define urban_lbl 1 "MSA" 2 "Non-MSA", replace
label values reg_urban urban_lbl
label variable reg_urban "Urbanicity"

*--- region ---*
destring region, replace force   // force: non-numeric missing codes become .
gen reg_region = region
label define region_lbl 1 "Northeast" 2 "North Central" ///
    3 "South" 4 "West", replace
label values reg_region region_lbl
label variable reg_region "Census region"

*--- life-cycle category ---*
gen lifecl = .
replace lifecl = 1 if age_ref<55 & married_scfcode!=1 & kids==0
replace lifecl = 2 if age_ref<55 & married_scfcode==1 & kids==0
replace lifecl = 3 if age_ref<55 & married_scfcode==1 & kids>0
replace lifecl = 4 if age_ref<55 & married_scfcode!=1 & kids>0
* Categories 5 and 6 need a CEX employment-status variable and are not built yet
label define lifecl_lbl ///
    1 "Ref person <55, not married/LWP, no children" ///
    2 "Ref person <55, married/LWP, no children" ///
    3 "Ref person <55, married/LWP, children" ///
    4 "Ref person <55, not married/LWP, children" ///
    5 "Ref person 55+, working" ///
    6 "Ref person 55+, not working", replace
label values lifecl lifecl_lbl
label variable lifecl "Life-cycle category"

*--- family structure ---*
gen famstruct = .
replace famstruct = 1 if married_scfcode!=1 & kids>=1
replace famstruct = 2 if married_scfcode!=1 & kids==0 & age_ref<55
replace famstruct = 3 if married_scfcode!=1 & kids==0 & age_ref>54
replace famstruct = 4 if married_scfcode==1 & kids>=1
replace famstruct = 5 if married_scfcode==1 & kids==0
label define famstruct_lbl ///
    1 "Not married/LWP, children" ///
    2 "Not married/LWP, no children, ref person <55" ///
    3 "Not married/LWP, no children, ref person 55+" ///
    4 "Married/LWP, children" ///
    5 "Married/LWP, no children", replace
label values famstruct famstruct_lbl
label variable famstruct "Family structure category"


*--- homeownership class ---*
destring cutenure, replace
gen housecl = .
replace housecl = 1 if inlist(cutenure, 1, 2, 3)   // owned, w/ or w/o mortgage, or mortgage status not reported
replace housecl = 2 if inlist(cutenure, 4, 5, 6)   // rented, occupied w/o cash rent, or student housing

label define housecl_lbl 1 "Owns (ranch/farm/mobile home/house/condo/coop/etc.)" ///
    2 "Otherwise", replace
label values housecl housecl_lbl
label variable housecl "Homeownership class of reference person's CU"

tempfile base
save `base', replace   // full dataset, all years

// Split the data into yearly files and stack them back together. Nothing is
// done to each year inside the loop, so the data comes out unchanged apart from row order.
clear
forvalues i = 2000/2025 {
	use `base', clear
	keep if year == "`i'"
	tempfile yr_`i'
	save `yr_`i'', replace
}

clear
use `yr_2025'
forvalues i = 2000/2024 {
	append using `yr_`i''
}

rename age_ref age
rename fsalaryx wageinc 
rename finlwt21 wgt

drop married
rename married_scfcode married

destring year, replace
/// fsalaryx is missing in 2004-2005, so fsalarym (mean of fsalary1-fsalary5) stands in for it; see https://www.bls.gov/cex/csxguide.pdf
replace wageinc = fsalarym if year == 2004 | year == 2005

rename fincbtxm inc_no_kg

// Interest and dividends: valid blanks ("A") become 0, other gaps take the imputed mean intrdvxm
replace intrdvx = 0 if intrdvx_ == "A" & mi(intrdvxm)
replace intrdvx = intrdvxm if mi(intrdvx) 

keep if inc_no_kg > 0   // positive income only

// Full quarterly data (every record); delta_comps needs it for the mo_scope weights
save "raw-data/cex-all-years-full", replace

// One record per household per year, for the SCF comparison
keep if keep_cu == 1
drop keep_cu
save "raw-data/cex-all-years", replace



	// 2021 income summary tables, comparable to the SCF ones
	keep if year == 2021

	// rowtotal counts missing as 0; most missing values are flagged "A" (valid blank, no income)
	egen transfothinc = rowtotal(othregx welfarex othrincx fssix)

	// Table 1: mean, share negative, share zero, and percentiles over all records
	local xvars fsmpfrmx intrdvx frretirx transfothinc inc_no_kg wageinc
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

	file open texout using "working-data/summary-tables/income_summary_cex.tex", write replace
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



	// Table 2: same variables, with percentiles over positive values only
	local xvars fsmpfrmx intrdvx frretirx transfothinc inc_no_kg wageinc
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

		* Mean among positive values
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

	file open texout using "working-data/summary-tables/inc_sum_cex_no0_cex.tex", write replace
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
