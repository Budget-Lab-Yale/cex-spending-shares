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
		
	if `x' >= 20 & `x' <= 23 {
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

		}
	

		tab survey_marker, m
		
	if `x' == 24 {
		// quick rename, variable is something else in the other sheets
		capture rename GROCERCQ FDHOMECQ 
	}
	
	if `x' <= 3 {
		rename FINCBTAX FINCBTXM
	}
	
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



forvalues i = 2000/2023 {
	append using `year_`i'', force
}


		xtile decile = FINCBTXM [pw=FINLWT21], nq(10)

		xtile decile_expen = TOTEXPPQ [pw=FINLWT21], nq(10)
		

keep NEWID FINCBTXM *CQ TOTEXPPQ decile decile_expen FINLWT21 year

// idea: build a predictive model that takes in someone's spending and spits out the income that they would be in given their consumption despite having negative spending.
//		compare this to the expenditure deciles and see if it makes sense 
//		This could be done with a regression, however, how to apply this to the entire thing of data that I have is the question

corre decile decile_expen
misstable summarize *CQ
drop MENSIXCQ-WOMGRLCQ GIFTAPCQ CHLDAPCQ ADLTAPCQ 

	/// semi strong ish positive correlation
	
	order NEWID year FINCBTXM FINLWT21 decile* *CQ

	regress decile FOODCQ-MISCX4CQ  [pw=FINLWT21], r
		predict decile_pred_disagg 

	regress decile TOTEXPCQ [pw=FINLWT21], r
		predict decile_pred_ttl 
		
	format decile_pred_disagg decile_pred_ttl %9.0f
	
	//ologit decile FOODCQ HOUSCQ APPARCQ TRANSCQ HEALTHCQ ENTERTCQ EDUCACQ [pw=FINLWT21], r
	//	predict p1_dis p2_dis p3_dis p4_dis p5_dis p6_dis p7_dis p8_dis p9_dis p10_dis

				
		ologit decile TOTEXPCQ [pw=FINLWT21], r
	//ologit decile TOTEXPCQ-RETPENCQ [pw=FINLWT21], r
			predict p1 p2 p3 p4 p5 p6 p7 p8 p9 p10

		egen maxp = rowmax(p1 p2 p3 p4 p5 p6 p7 p8 p9 p10)
		//egen maxp_dis = rowmax(p1_dis p2_dis p3_dis p4_dis p5_dis p6_dis p7_dis p8_dis p9_dis p10_dis)
gen dec_pred_log_ttl = .
//gen dec_pred_log_dis = .

forvalues d = 1/10 {
    replace dec_pred_log_ttl = `d' if p`d' == maxp
  //  replace dec_pred_log_dis = `d' if p`d' == maxp_dis
}


	/// Informs the dropping of variables above. The missing values makes it difficult for the logit to predict where those people are decile wise. These also aren't categories with massive spending. Its mostly clothes
	
	keep if FINCBTXM < 0
	

	
	// logit feels more accurate when looking at the expenditure and relative income (kind of because the income metric is all over the place)
	keep NEWID year dec_pred_log_ttl FINCBTXM TOTEXPCQ TOTEXPPQ
	tostring NEWID, replace
	
	preserve 
	// has newid versus doesn't because I have to merge them in different ways 
		keep if !mi(NEWID)
		
		// ok there are dups, but for our purposes, we can treat them like the same observation in this dataset and them do a m:1 merge in the other do file. Can treat these as the same observation 
		duplicates tag year NEWID FINCBTXM TOTEXPCQ TOTEXPPQ, gen(dtag)
list NEWID year FINCBTXM TOTEXPCQ TOTEXPPQ dec_pred_log_ttl if dtag > 0, sepby(NEWID)

		duplicates drop
		drop dtag

		rename *, lower 
		
		save "working-data/fixed-stuff/neg_inc_newid", replace
		
	restore 
	
	// doesn't have newid 
	preserve 
		keep if mi(NEWID)
		
		rename *, lower
		unique year fincbtxm totexpcq totexppq
		
		save "working-data/fixed-stuff/neg_inc_no_newid", replace
	restore