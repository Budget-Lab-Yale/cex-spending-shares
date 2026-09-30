clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"


// stocks first (delta PQ)
import delimited "raw-data\stocks.csv", clear 

local multiplier = 1000000
foreach x of varlist v2-v34{
	local var_descrip = `x'[1]
	label variable `x' "`var_descrip'"
}

rename v1 year 

drop if year == "Series Description" | year == "Unit:" | year == "Multiplier:" | year == "Currency:" | year == "Unique Identifier: " 

foreach x of varlist v2-v34 {
    local var_name = `x'[1]
    local var_name = subinstr("`var_name'", ".", "_", .)   // replace . with _
    rename `x' stock_`var_name'
}

drop if year == "Time Period"

destring *, replace
foreach x of varlist stock_* {
	replace `x' = `x' * `multiplier'
}

gen dataset = "stocks"

tempfile stocks 
save `stocks', replace

/// transactions next (delta Q)
import delimited "raw-data\transactions.csv", clear 
local multiplier = 1000000
foreach x of varlist v2-v51{
	local var_descrip = `x'[1]
	label variable `x' "`var_descrip'"
}

rename v1 year 

drop if year == "Series Description" | year == "Unit:" | year == "Multiplier:" | year == "Currency:" | year == "Unique Identifier: " 

foreach x of varlist v2-v51 {
    local var_name = `x'[1]
    local var_name = subinstr("`var_name'", ".", "_", .)   // replace . with _
    rename `x' trans_`var_name'
}

drop if year == "Time Period"

destring *, replace
foreach x of varlist trans_* {
	replace `x' = `x' * `multiplier'
}

gen dataset = "transactions"

merge 1:1 year using `stocks'
drop _merge


/// dropping liabilities 
drop trans_FA154190005_A-trans_FA157005005_A stock_FL154190005_A-stock_FL543077073_A
/// codes in question 	FA153064105 (S1M.t) 	LM153064105 (S1M.s) 

// keeping total assets and corporate equity for each group 
keep stock_FL154090005_A trans_FA153064105_A trans_FA154090005_A stock_LM153064105_A year


sort year 
gen delta_ttl_assets = stock_FL154090005_A - stock_FL154090005_A[_n-1]
gen delta_corp_equ = stock_LM153064105_A - stock_LM153064105_A[_n-1]

drop if mi(delta_ttl_assets)

gen accrue_cap_equi = delta_corp_equ - trans_FA153064105_A
gen accrue_ttl_assets = delta_ttl_assets - trans_FA154090005_A

keep accrue_* year 
tostring year, replace

tempfile fa
save `fa', replace 




		// start with total means and see how that works 
// look into cq and pq and timing thing 

// two types of files, 
	// split into two folders or all in one
	// trying not to manipulate the overall structure of the files so will be working with this. 

	// did it in one annoying loop
	
	// Claude helped me build this program (the blasphamy)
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


foreach scen in ttl_assets cap_equi{
	foreach run in 1 2 3 {
		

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


		// simple cleaning to make the tables easier

		forvalues yr = 2000/2024 {
			use `year_`yr'', clear	
			describe 
			
			rename *, lower
			tostring newid, replace 
			
			sum fincbtxm, detail

			// Based on the answer to question 41 in the BLS Q&A website for the CEX data. I am assuming that they are taking the income as is, so I will too.
			
				xtile decile = fincbtxm [pw=finlwt21], nq(10)
				quietly summarize finlwt21 if decile == 10
				local dec10_n = r(sum)
				
				quietly summarize finlwt21 if decile == 1
				local dec1_n = r(sum)
				
				quietly summarize finlwt21 
				local ttl_n = r(sum)
				
				// This code merges in what I did in the "fixing stuff" do file. It takes in the negative incomes and inputes what they would be given their expenditures 
				
				tempfile `yr'_dta
				save ``yr'_dta', replace 
				
			if `yr' >= 2015 {
				use "working-data/fixed-stuff/neg_inc_newid", clear 
				keep if year == "`yr'" 
				merge 1:m newid fincbtxm totexpcq totexppq using ``yr'_dta'
				
				replace decile = dec_pred_log_ttl if !missing(dec_pred_log_ttl) & decile != dec_pred_log_ttl		
				tablist decile dec_pred_log_ttl
				drop dec_pred_log_ttl _merge
			}
			
				else {
					
					keep if fincbtxm < 0 & mi(newid)
					tempfile `yr'_neg_inc
					save ``yr'_neg_inc', replace
					
					
					use "working-data/fixed-stuff/neg_inc_no_newid", clear
					keep if year == "`yr'"
					merge 1:1 fincbtxm totexpcq totexppq using ``yr'_neg_inc'
					
					append using ``yr'_dta'
					
					replace decile = dec_pred_log_ttl if !missing(dec_pred_log_ttl) & decile != dec_pred_log_ttl			
					drop dec_pred_log_ttl _merge

				}
				
			
						
				// here is where you can implement the new income experiments
				merge m:1 year using `fa' 
				drop if _merge != 3
				drop _merge
				
			if "`scen'" == "ttl_assets" {
				
				drop accrue_cap_equi
								// split evenly 
					// When split evenly, this will essentially override the work i'm doing with the neg incomes
				if `run' == 1 {
					
					gen even_cap_gains = accrue_ttl_assets/`ttl_n' 
					
					gen new_inc = even_cap_gains + fincbtxm
					
					xtile new_decile = new_inc [pw=finlwt21], nq(10)
					
					drop decile fincbtxm
					
					rename new_decile decile 
					rename new_inc fincbtxm
					
				}
				
				/// All to the top
				if `run' == 2 {
					// have to weight ttl_n, divide by number of people in decile 10 
					gen all_top_gains = accrue_ttl_assets/`dec10_n' if decile == 10
						replace all_top_gains = 0 if mi(all_top_gains)
					
					gen new_inc = all_top_gains + fincbtxm
					xtile new_decile = new_inc [pw=finlwt21], nq(10)
					
					drop decile fincbtxm
					
					rename new_decile decile 
					rename new_inc fincbtxm
					
				}
				
				
				// All to the bottom
				if `run' == 3 {					
					gen all_bottom_gains = accrue_ttl_assets/`dec1_n' if decile == 1
						replace all_bottom_gains = 0 if mi(all_bottom_gains)
					
					gen new_inc = all_bottom_gains + fincbtxm
					xtile new_decile = new_inc [pw=finlwt21], nq(10)
					
					drop decile fincbtxm
					
					rename new_decile decile 
					rename new_inc fincbtxm
					
				}

				
			}
					
					else {
						drop accrue_ttl_assets
								// split evenly 
					// When split evenly, this will essentially override the work i'm doing with the neg incomes
				if `run' == 1 {
					
					gen even_cap_gains = accrue_cap_equi/`ttl_n' 
					
					gen new_inc = even_cap_gains + fincbtxm
					
					xtile new_decile = new_inc [pw=finlwt21], nq(10)
					
					drop decile fincbtxm
					
					rename new_decile decile 
					rename new_inc fincbtxm
					
				}
				
				/// All to the top
				if `run' == 2 {
					// have to weight ttl_n, divide by number of people in decile 10 
					gen all_top_gains = accrue_cap_equi/`dec10_n' if decile == 10
						replace all_top_gains = 0 if mi(all_top_gains)
					
					gen new_inc = all_top_gains + fincbtxm
					xtile new_decile = new_inc [pw=finlwt21], nq(10)
					
					drop decile fincbtxm
					
					rename new_decile decile 
					rename new_inc fincbtxm
					
				}
				
				
				// All to the bottom
				if `run' == 3 {					
					gen all_bottom_gains = accrue_cap_equi/`dec1_n' if decile == 1
						replace all_bottom_gains = 0 if mi(all_bottom_gains)
					
					gen new_inc = all_bottom_gains + fincbtxm
					xtile new_decile = new_inc [pw=finlwt21], nq(10)
					
					drop decile fincbtxm
					
					rename new_decile decile 
					rename new_inc fincbtxm
					
				}
						
			}
				
			// calculating the new weight according to Section 6.3 
				destring qintrvmo, replace
				gen mo_scope = .
					forvalues i = 1/4 {
						replace mo_scope = 0 if qintrvmo == 1 & survey_marker == `i'
						replace mo_scope = 1 if qintrvmo == 2 & survey_marker == `i'
						replace mo_scope = 2 if qintrvmo == 3 & survey_marker == `i'
						replace mo_scope = 3 if qintrvmo > 3 & survey_marker == `i'
					}
					
						replace mo_scope = 3 if qintrvmo == 1 & survey_marker == 5
						replace mo_scope = 2 if qintrvmo == 2 & survey_marker == 5
						replace mo_scope = 1 if qintrvmo == 3 & survey_marker == 5
					
					tablist qintrvmo mo_scope survey_marker

					
					gen pop = .
					
					replace pop = (finlwt21/4)*(mo_scope/3)
					tablist pop
					
					bysort decile: gen pop_decile = (finlwt21/4)*(mo_scope/3)
					tablist pop_decile decile

					
				//	bysort decile: egen denominator = total(pop)
				//	tab denominator,m
					
					
				//pop weights seem reasonable
					bysort decile: egen pop_check = total(pop_decile) 
					tab decile, summarize(pop_check)
					drop pop_check 
					
					
				//WEBSITE METHOD	
					// for q2, 3 and 4 I need to aggregage -cq and -pq expenditures 
					// for q5 only use pq
					// for q1 only use cq
					
					local expen_vars fdhomecq fdawaycq alcbevcq houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq apparcq transcq cartkncq cartkucq gasmocq mainrpcq vehfincq vrntlocq vehinscq pubtracq healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq pettoycq eothentc perscacq readcq educacq tobacccq misc1cq cashcocq perinscq lifinscq totexpcq

				foreach x of varlist `expen_vars' {
				local pqvar = subinstr("`x'", "cq", "pq", .)
				
				gen `x'_website = .
					replace `x'_website = `x' + `pqvar' if inlist(survey_marker, 2, 3 ,4)
					replace `x'_website = `pqvar' if survey_marker == 5
					replace `x'_website = `x' if survey_marker == 1
				

				}
				
				// I also have to find the shares
				
				// pop already exists on the uncollapsed data from earlier in your script
				
					//Doing this both by the totals and by deciles
				preserve 
					collapse (sum) pop 
					gen merge_key = 1 
					
					tempfile pop_sum 
					save `pop_sum', replace
				restore 
				

				/// Annual income variable. This variable is already in an annual format. This is just reweighting it relative to the equations online
				preserve
					gen fincbtxm_wtd = fincbtxm * pop

					collapse (sum) fincbtxm_wtd pop
					
					local ttl_inc = fincbtxm_wtd[1]
					gen fincbtxm_annual = fincbtxm_wtd / pop
					
					keep *_annual 
					gen merge_key = 1
					
					tempfile fin_annual
					save `fin_annual', replace
				restore 
				
				// There is no real documentation on how to do the shares. Going with general intuition

				
				
				preserve
					collapse (sum) *_website [pw = finlwt21]
					local total_expen = totexpcq_website[1]
			
					gen merge_key = 1 
					
					merge m:1 merge_key using `pop_sum'
					drop _merge
					merge m:1 merge_key using `fin_annual'
					drop _merge 
					
					foreach x of varlist *_website {
						gen `x'_annual = `x'/pop
					}
					
					foreach x of varlist *_website {
						gen `x'_share_inc = `x'_annual/fincbtxm_annual
					}
				
					foreach x of varlist *_website {
						gen `x'_share_expen = `x'_annual/totexpcq_website_annual
					}
					

					gen decile = 0
					keep *_annual *_share_* decile totexpcq_*

					
					tempfile ttl_means
					save `ttl_means', replace
				restore

				
				
				

				/// Doing this by decile now 
				preserve
					collapse (sum) pop_decile, by(decile)
					
					tempfile pop_dec_sum 
					save `pop_dec_sum', replace 
				restore
				
				preserve
					merge m:1 decile using `pop_dec_sum'
					gen fincbtxm_wtd = fincbtxm * pop_decile
					drop _merge

					collapse (sum) fincbtxm_wtd pop, by(decile)
					
					gen fincbtxm_annual = fincbtxm_wtd / pop
					
					keep *_annual decile fincbtxm_wtd
							
					tempfile fin_annual_dec
					save `fin_annual_dec', replace
				restore 
				
				
				preserve 
				
					* ===== 1. Durable vs Nondurable =====
					local durable furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website cartkncq_website cartkucq_website textilcq_website owndwecq_website
					local nondurable fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website readcq_website ntlgascq_website elctrccq_website allfulcq_website

					* ===== 2. Survival vs Luxury =====
					local survival fdhomecq_website owndwecq_website proptxcq_website mrpinscq_website ntlgascq_website elctrccq_website allfulcq_website telephcq_website watrpscq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website healthcq_website hlthincq_website medsrvcq_website cartkncq_website cartkucq_website vehinscq_website vehfincq_website pubtracq_website perinscq_website lifinscq_website perscacq_website textilcq_website
					local luxury fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website entertcq_website feeadmcq_website eothentc_website pettoycq_website readcq_website domsrvcq_website othlodcq_website vrntlocq_website

					* ===== 3. Consumption (Goods) vs Service =====
					local consumption fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website readcq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website ntlgascq_website elctrccq_website allfulcq_website cartkncq_website cartkucq_website textilcq_website watrpscq_website
					local service entertcq_website mainrpcq_website vehfincq_website vrntlocq_website vehinscq_website pubtracq_website healthcq_website hlthincq_website medsrvcq_website feeadmcq_website eothentc_website telephcq_website housopcq_website domsrvcq_website perinscq_website lifinscq_website mrpinscq_website othlodcq_website
					local neither_tax_transfer proptxcq_website cashcocq_website


					* deduplicated master list (union removes repeats)
					local alllist : list durable | nondurable
					local alllist : list alllist | survival
					local alllist : list alllist | luxury
					local alllist : list alllist | consumption
					local alllist : list alllist | service
					local alllist : list alllist | neither_tax_transfer

					collapse (sum) `alllist' [pw = finlwt21]
					
						egen services = rowtotal(`service')
						egen consumption = rowtotal(`consumption')
						egen luxury = rowtotal(`luxury')
						egen survival = rowtotal(`survival')
						egen durable = rowtotal(`durable')
						egen nondurable = rowtotal (`nondurable')
						
						gen merge_key = 1 
						keep service consumption luxury survival durable nondurable merge_key
						
						
						tempfile cat_ttls_`yr'_`run'
						save `cat_ttls_`yr'_`run'', replace
			
		restore
		
			
				
					collapse (sum) *_website [pw = finlwt21], by(decile)

					merge m:1 decile using `pop_dec_sum'
						drop _merge 

					merge m:1 decile using `fin_annual_dec'
					drop _merge 
					
					gen merge_key = 1 
					
					merge m:1 merge_key using `cat_ttls_`yr'_`run''
					drop _merge merge_key
					
					// annual spending for each category
				foreach x of varlist *_website {
					gen `x'_annual = `x'/pop_decile
				}
				
					// share of spending relative to income
				foreach x of varlist *_website {
					gen `x'_share_inc = `x'_annual/fincbtxm_annual
				}
					
					// share of spending relative to expenditures
					foreach x of varlist *_website {
						gen `x'_share_expen = `x'_annual/totexpcq_website_annual
				}
				
				
					local durable furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website cartkncq_website cartkucq_website textilcq_website owndwecq_website
					local nondurable fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website readcq_website ntlgascq_website elctrccq_website allfulcq_website

					* ===== 2. Survival vs Luxury =====
					local survival fdhomecq_website owndwecq_website proptxcq_website mrpinscq_website ntlgascq_website elctrccq_website allfulcq_website telephcq_website watrpscq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website healthcq_website hlthincq_website medsrvcq_website cartkncq_website cartkucq_website vehinscq_website vehfincq_website pubtracq_website perinscq_website lifinscq_website perscacq_website textilcq_website
					local luxury fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website entertcq_website feeadmcq_website eothentc_website pettoycq_website readcq_website domsrvcq_website othlodcq_website vrntlocq_website

					* ===== 3. Consumption (Goods) vs Service =====
					local consumption fdhomecq_website fdawaycq_website alcbevcq_website tobacccq_website furntrcq_website flrcvrcq_website majappcq_website smlappcq_website misceqcq_website pettoycq_website readcq_website apparcq_website gasmocq_website predrgcq_website medsupcq_website perscacq_website ntlgascq_website elctrccq_website allfulcq_website cartkncq_website cartkucq_website textilcq_website watrpscq_website
					local service entertcq_website mainrpcq_website vehfincq_website vrntlocq_website vehinscq_website pubtracq_website healthcq_website hlthincq_website medsrvcq_website feeadmcq_website eothentc_website telephcq_website housopcq_website domsrvcq_website perinscq_website lifinscq_website mrpinscq_website othlodcq_website
					local neither_tax_transfer proptxcq_website cashcocq_website

					
		egen services_ttl = rowtotal(`service')
		egen consumption_ttl = rowtotal(`consumption')
		egen luxury_ttl = rowtotal(`luxury')
		egen survival_ttl = rowtotal(`survival')
		egen durable_ttl = rowtotal(`durable')
		egen nondurable_ttl = rowtotal(`nondurable')


			preserve 
				foreach x in services consumption luxury survival durable nondurable {
					gen share_`x' = `x'_ttl/`x'
				}
				gen year = `yr'
				keep share_* year decile
				
				tempfile cat_shares_`yr'_`run'
				save `cat_shares_`yr'_`run'', replace
			restore

					
				keep *_annual *_share_* decile totexpcq_*  *_ttl fincbtxm_wtd
				
				
				
				append using `ttl_means'
				
					order decile, first    
					sort decile       

					gen year = `yr'
					
					
					// want to see how much each decile spends relative to total income, so to do that, will have to divide
					
					gen decile_share_expen = totexpcq_website/`total_expen'
					
					gen dec_inc_share = fincbtxm_wtd/`ttl_inc'
				
				tempfile working`run'_`yr'
				save `working`run'_`yr'', replace
		}



	forvalues i = 2000/2023 {
		append using `working`run'_`i''
		
	}

	preserve 
	keep year dec_inc_share decile
	drop if mi(decile)
	save "working-data/income-experiments/accrued-gains/`scen'/share_inc_`run'", replace
restore

keep fincbtxm_annual totexpcq_website_annual decile_share_expen totexpcq_website_share_inc services_ttl consumption_ttl survival_ttl luxury_ttl durable_ttl nondurable_ttl decile year
	drop if mi(decile)
save "working-data/income-experiments/accrued-gains/`scen'/expen-data`run'", replace


clear 

use `cat_shares_2024_`run''
forvalues i = 2000/2023 {
	append using `cat_shares_`i'_`run''
	
}
	drop if mi(decile)
save "working-data/income-experiments/accrued-gains/`scen'/share-by-cat_`run'", replace


}
}
