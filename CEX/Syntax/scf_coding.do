clear all 
set more off 
cd "C:\Users\mh2892\Documents\CEX"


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
			// quick rename, variable is something else in the other sheets
			capture rename GROCERCQ FDHOMECQ 
		}
		
		if `x' <= 3 {
			rename FINCBTAX FINCBTXM
		}
					capture drop hh_id_derived
					gen hh_id_derived = substr(NEWID, 1, 7)

					* rank each household's records so survey_marker==2 (the interview
					* where income is actually collected) sorts first; anything else
					* is a fallback if #2 wasn't fielded for that household-year
					gen marker_priority = survey_marker
					replace marker_priority = 0 if survey_marker == 2   // force #2 to rank first

					bysort hh_id_derived (marker_priority): keep if _n == 1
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
	use `year_2024'
		forvalues i = 2000/2023 {
		append using `year_`i'', force
	}




rename *, lower

* CUID (first 7 digits of NEWID) should identify the household independent of quarter
gen cuid_check = substr(newid, 1, 7)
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

replace racecl4 = ref_race if mi(racecl4)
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
destring region, replace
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
* 5/6 require CEX employment-status variable -- not built out yet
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
save `base', replace   // your original, full dataset

clear
forvalues i = 2001/2024 {
	use `base', clear
	keep if year == "`i'"
	xtile decile = fincbtxm [pweight=finlwt21], nq(10)
	tempfile yr_`i'
	save `yr_`i'', replace
}

clear
use `yr_2024'
forvalues i = 2001/2023 {
	append using `yr_`i''
}

rename age_ref age
rename fsalaryx wageinc 
rename finlwt21 wgt

drop married
rename married_scfcode married

destring year, replace
/// doing this because missing the fsalaryx variable and this document makes this variable seem like the next best thing  https://www.bls.gov/cex/csxguide.pdf  (fsalarym = mean(fsalary1-fsalary5))
replace wageinc = fsalarym if year == 2004 | year == 2005

rename fincbtxm inc_no_kg

replace intrdvx = 0 if intrdvx_ == "A" & mi(intrdvxm)
replace intrdvx = intrdvxm if mi(intrdvx) 

keep if inc_no_kg > 0

save "raw-data/cex-all-years", replace



	keep if year == 2021
	
	gen transfothinc = othregx + welfarex + othrincx + fssix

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
