
clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

foreach adj in inc kg {
forvalues yr = 2001/2023 {

	use "working-data/kg_inc", clear
	keep if year == `yr'


	cap drop decile
		xtile decile = inc_`adj'_adj [pw=wgt], nq(10)
		
		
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
			
			replace pop = (wgt/4)*(mo_scope/3)
			
			bysort decile: gen pop_decile = (wgt/4)*(mo_scope/3)

			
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
			gen fincbtxm_wtd = inc_`adj'_adj * pop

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
			collapse (sum) *_website [pw = wgt]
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
			gen fincbtxm_wtd = inc_`adj'_adj * pop_decile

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


			* Build a deduplicated master list (union removes repeats)
			local alllist : list durable | nondurable
			local alllist : list alllist | survival
			local alllist : list alllist | luxury
			local alllist : list alllist | consumption
			local alllist : list alllist | service
			local alllist : list alllist | neither_tax_transfer

			collapse (sum) `alllist' [pw = wgt]
			
				egen services = rowtotal(`service')
				egen consumption = rowtotal(`consumption')
				egen luxury = rowtotal(`luxury')
				egen survival = rowtotal(`survival')
				egen durable = rowtotal(`durable')
				egen nondurable = rowtotal (`nondurable')
				
				gen merge_key = 1 
				keep service consumption luxury survival durable nondurable merge_key
				
				
				tempfile cat_ttls_`yr'
				save `cat_ttls_`yr'', replace
	
restore
	
	
			collapse (sum) *_website [pw = wgt], by(decile)	
	

			merge m:1 decile using `pop_dec_sum'
				drop _merge 

			merge m:1 decile using `fin_annual_dec'
			drop _merge 
			
			gen merge_key = 1 
			
			merge m:1 merge_key using `cat_ttls_`yr''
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
		
		tempfile cat_shares_`yr'
		save `cat_shares_`yr'', replace
	restore

			
		keep *_annual *_share_* decile totexpcq_*  *_ttl fincbtxm_wtd
		
		
		
		append using `ttl_means'
		
			order decile, first    
			sort decile       
			
			
			// want to see how much each decile spends relative to total income, so to do that, will have to divide
			
			gen decile_share_expen = totexpcq_website/`total_expen'
			gen dec_inc_share = fincbtxm_wtd/`ttl_inc'
			gen year = `yr'

		
		tempfile working_`yr'
		save `working_`yr'', replace
		
		

}



forvalues i = 2001/2022 {
	append using `working_`i''
	
}

preserve 
	keep year dec_inc_share decile 
	save "working-data/`adj'_adjusted/share_inc_decile", replace
restore


keep fincbtxm_annual totexpcq_website_annual decile_share_expen totexpcq_website_share_inc services_ttl consumption_ttl survival_ttl luxury_ttl durable_ttl nondurable_ttl decile year 
save "working-data/`adj'_adjusted/time-series-expen-data", replace


clear 

use `cat_shares_2023'
forvalues i = 2001/2022 {
	append using `cat_shares_`i''
	
}


save "working-data/`adj'_adjusted/share-by-spending-cat", replace

}