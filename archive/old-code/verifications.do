clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"
use "raw-data/cex-all-years.dta", clear

drop if year < 2005

egen inc_check = rowtotal(fsalarym fnonfrmm ffrmincm frretirm fssixm unemplxm compensm welfarem intearnm finincxm pensionm inclosam inclosbm chdothxm aliothxm othrincm foodsmpm)

format inc_check %11.0g
	
	gen diff_marker = 1 if inc_check != inc_no_kg 
	replace diff_marker = 0 if mi(diff_marker)
	
	
gen double raw_diff = inc_no_kg - inc_check
format raw_diff %20.15f
list raw_diff if diff_marker == 1 & abs(inc_no_kg - inc_check) < 1	

drop diff_marker
gen diff_marker = (abs(inc_no_kg - inc_check) > 0.01) if !mi(inc_no_kg, inc_check)
replace diff_marker = 1 if mi(inc_no_kg) != mi(inc_check)

sum raw_diff, detail
	tab diff_marker, m


