clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"

foreach adj in kg inc{
use "working-data/`adj'_adjusted/time-series-expen-data", clear 



// building a lnie graph of totexp by decile over time 
// x-axis: year
// y axis: totexp 
// lines: deciles 

twoway (line fincbtxm_annual year if decile == 1, sort) ///
       (line fincbtxm_annual year if decile == 2, sort) ///
       (line fincbtxm_annual year if decile == 3, sort) ///
       (line fincbtxm_annual year if decile == 4, sort) ///
       (line fincbtxm_annual year if decile == 5, sort) ///
       (line fincbtxm_annual year if decile == 6, sort) ///
       (line fincbtxm_annual year if decile == 7, sort) ///
       (line fincbtxm_annual year if decile == 8, sort) ///
       (line fincbtxm_annual year if decile == 9, sort) ///
       (line fincbtxm_annual year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10"))
		
	graph export "working-data/graphs/scf/`adj'_adjusted/inc_year_decile.png", replace


twoway (line totexpcq_website_annual year if decile == 1, sort) ///
       (line totexpcq_website_annual year if decile == 2, sort) ///
       (line totexpcq_website_annual year if decile == 3, sort) ///
       (line totexpcq_website_annual year if decile == 4, sort) ///
       (line totexpcq_website_annual year if decile == 5, sort) ///
       (line totexpcq_website_annual year if decile == 6, sort) ///
       (line totexpcq_website_annual year if decile == 7, sort) ///
       (line totexpcq_website_annual year if decile == 8, sort) ///
       (line totexpcq_website_annual year if decile == 9, sort) ///
       (line totexpcq_website_annual year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10"))
		graph export "working-data/graphs/scf/`adj'_adjusted/expen_year_decile.png", replace

		
twoway (line decile_share_expen year if decile == 1, sort) ///
       (line decile_share_expen year if decile == 2, sort) ///
       (line decile_share_expen year if decile == 3, sort) ///
       (line decile_share_expen year if decile == 4, sort) ///
       (line decile_share_expen year if decile == 5, sort) ///
       (line decile_share_expen year if decile == 6, sort) ///
       (line decile_share_expen year if decile == 7, sort) ///
       (line decile_share_expen year if decile == 8, sort) ///
       (line decile_share_expen year if decile == 9, sort) ///
       (line decile_share_expen year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10"))
		graph export "working-data/graphs/scf/`adj'_adjusted/share_expen_decile.png", replace

		
		// dropping negatives here cause they mess up the fung shue of my graphs
	preserve 
		drop if year < 2004
		twoway (line totexpcq_website_share_inc year if decile == 1, sort) ///
			   (line totexpcq_website_share_inc year if decile == 2, sort) ///
			   (line totexpcq_website_share_inc year if decile == 3, sort) ///
			   (line totexpcq_website_share_inc year if decile == 4, sort) ///
			   (line totexpcq_website_share_inc year if decile == 5, sort) ///
			   (line totexpcq_website_share_inc year if decile == 6, sort) ///
			   (line totexpcq_website_share_inc year if decile == 7, sort) ///
			   (line totexpcq_website_share_inc year if decile == 8, sort) ///
			   (line totexpcq_website_share_inc year if decile == 9, sort) ///
			   (line totexpcq_website_share_inc year if decile == 10, sort), ///
			legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
				5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
				9 "Decile 9" 10 "Decile 10"))
			graph export "working-data/graphs/scf/`adj'_adjusted/share_inc_decile.png", replace

		
	restore
	
	
	
	twoway (line services_ttl year if decile == 1, sort) ///
       (line services_ttl year if decile == 2, sort) ///
       (line services_ttl year if decile == 3, sort) ///
       (line services_ttl year if decile == 4, sort) ///
       (line services_ttl year if decile == 5, sort) ///
       (line services_ttl year if decile == 6, sort) ///
       (line services_ttl year if decile == 7, sort) ///
       (line services_ttl year if decile == 8, sort) ///
       (line services_ttl year if decile == 9, sort) ///
       (line services_ttl year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Services Expenditure by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/services.png", replace
	
	twoway (line consumption_ttl year if decile == 1, sort) ///
       (line consumption_ttl year if decile == 2, sort) ///
       (line consumption_ttl year if decile == 3, sort) ///
       (line consumption_ttl year if decile == 4, sort) ///
       (line consumption_ttl year if decile == 5, sort) ///
       (line consumption_ttl year if decile == 6, sort) ///
       (line consumption_ttl year if decile == 7, sort) ///
       (line consumption_ttl year if decile == 8, sort) ///
       (line consumption_ttl year if decile == 9, sort) ///
       (line consumption_ttl year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Consumption Expenditure by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/consumption.png", replace


	twoway (line survival_ttl year if decile == 1, sort) ///
       (line survival_ttl year if decile == 2, sort) ///
       (line survival_ttl year if decile == 3, sort) ///
       (line survival_ttl year if decile == 4, sort) ///
       (line survival_ttl year if decile == 5, sort) ///
       (line survival_ttl year if decile == 6, sort) ///
       (line survival_ttl year if decile == 7, sort) ///
       (line survival_ttl year if decile == 8, sort) ///
       (line survival_ttl year if decile == 9, sort) ///
       (line survival_ttl year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on 'Survival goods' by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/survival.png", replace
		
	twoway (line luxury_ttl year if decile == 1, sort) ///
       (line luxury_ttl year if decile == 2, sort) ///
       (line luxury_ttl year if decile == 3, sort) ///
       (line luxury_ttl year if decile == 4, sort) ///
       (line luxury_ttl year if decile == 5, sort) ///
       (line luxury_ttl year if decile == 6, sort) ///
       (line luxury_ttl year if decile == 7, sort) ///
       (line luxury_ttl year if decile == 8, sort) ///
       (line luxury_ttl year if decile == 9, sort) ///
       (line luxury_ttl year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on 'Luxury goods' by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/luxury.png", replace
		
	twoway (line durable_ttl year if decile == 1, sort) ///
       (line durable_ttl year if decile == 2, sort) ///
       (line durable_ttl year if decile == 3, sort) ///
       (line durable_ttl year if decile == 4, sort) ///
       (line durable_ttl year if decile == 5, sort) ///
       (line durable_ttl year if decile == 6, sort) ///
       (line durable_ttl year if decile == 7, sort) ///
       (line durable_ttl year if decile == 8, sort) ///
       (line durable_ttl year if decile == 9, sort) ///
       (line durable_ttl year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on Durable goods by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/durable.png", replace
		
	twoway (line nondurable_ttl year if decile == 1, sort) ///
       (line nondurable_ttl year if decile == 2, sort) ///
       (line nondurable_ttl year if decile == 3, sort) ///
       (line nondurable_ttl year if decile == 4, sort) ///
       (line nondurable_ttl year if decile == 5, sort) ///
       (line nondurable_ttl year if decile == 6, sort) ///
       (line nondurable_ttl year if decile == 7, sort) ///
       (line nondurable_ttl year if decile == 8, sort) ///
       (line nondurable_ttl year if decile == 9, sort) ///
       (line nondurable_ttl year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on Nondurable goods by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/nondurable.png", replace
	
	
	
	
	use "working-data/`adj'_adjusted/share-by-spending-cat", clear
	
		/// making sure this all adds up to one
			/// May not add up to one because the different categories don't include all possible variables that are used to calculate the total expenditure variable. Does this matter? 
				/// May not because we're only interested in patterns 
				/// May matter if it impacts the different shares in a nonuniform way
	
		twoway (line share_services year if decile == 1, sort) ///
       (line share_services year if decile == 2, sort) ///
       (line share_services year if decile == 3, sort) ///
       (line share_services year if decile == 4, sort) ///
       (line share_services year if decile == 5, sort) ///
       (line share_services year if decile == 6, sort) ///
       (line share_services year if decile == 7, sort) ///
       (line share_services year if decile == 8, sort) ///
       (line share_services year if decile == 9, sort) ///
       (line share_services year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Services Expenditure by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/share_services.png", replace

	
	twoway (line share_consumption year if decile == 1, sort) ///
       (line share_consumption year if decile == 2, sort) ///
       (line share_consumption year if decile == 3, sort) ///
       (line share_consumption year if decile == 4, sort) ///
       (line share_consumption year if decile == 5, sort) ///
       (line share_consumption year if decile == 6, sort) ///
       (line share_consumption year if decile == 7, sort) ///
       (line share_consumption year if decile == 8, sort) ///
       (line share_consumption year if decile == 9, sort) ///
       (line share_consumption year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Consumption Expenditure by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/share_consumption.png", replace


	twoway (line share_survival year if decile == 1, sort) ///
       (line share_survival year if decile == 2, sort) ///
       (line share_survival year if decile == 3, sort) ///
       (line share_survival year if decile == 4, sort) ///
       (line share_survival year if decile == 5, sort) ///
       (line share_survival year if decile == 6, sort) ///
       (line share_survival year if decile == 7, sort) ///
       (line share_survival year if decile == 8, sort) ///
       (line share_survival year if decile == 9, sort) ///
       (line share_survival year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on 'Survival goods' by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/share_survival.png", replace

	twoway (line share_luxury year if decile == 1, sort) ///
       (line share_luxury year if decile == 2, sort) ///
       (line share_luxury year if decile == 3, sort) ///
       (line share_luxury year if decile == 4, sort) ///
       (line share_luxury year if decile == 5, sort) ///
       (line share_luxury year if decile == 6, sort) ///
       (line share_luxury year if decile == 7, sort) ///
       (line share_luxury year if decile == 8, sort) ///
       (line share_luxury year if decile == 9, sort) ///
       (line share_luxury year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on 'Luxury goods' by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/share_luxury.png", replace
	
	twoway (line share_durable year if decile == 1, sort) ///
       (line share_durable year if decile == 2, sort) ///
       (line share_durable year if decile == 3, sort) ///
       (line share_durable year if decile == 4, sort) ///
       (line share_durable year if decile == 5, sort) ///
       (line share_durable year if decile == 6, sort) ///
       (line share_durable year if decile == 7, sort) ///
       (line share_durable year if decile == 8, sort) ///
       (line share_durable year if decile == 9, sort) ///
       (line share_durable year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on Durable goods by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/share_durable.png", replace
		
	twoway (line share_nondurable year if decile == 1, sort) ///
       (line share_nondurable year if decile == 2, sort) ///
       (line share_nondurable year if decile == 3, sort) ///
       (line share_nondurable year if decile == 4, sort) ///
       (line share_nondurable year if decile == 5, sort) ///
       (line share_nondurable year if decile == 6, sort) ///
       (line share_nondurable year if decile == 7, sort) ///
       (line share_nondurable year if decile == 8, sort) ///
       (line share_nondurable year if decile == 9, sort) ///
       (line share_nondurable year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Total Expenditure on Nondurable goods by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/share_nondurable.png", replace

	
	
	use "working-data/`adj'_adjusted/share_inc_decile", clear
	
		twoway (line dec_inc_share year if decile == 1, sort) ///
       (line dec_inc_share year if decile == 2, sort) ///
       (line dec_inc_share year if decile == 3, sort) ///
       (line dec_inc_share year if decile == 4, sort) ///
       (line dec_inc_share year if decile == 5, sort) ///
       (line dec_inc_share year if decile == 6, sort) ///
       (line dec_inc_share year if decile == 7, sort) ///
       (line dec_inc_share year if decile == 8, sort) ///
       (line dec_inc_share year if decile == 9, sort) ///
       (line dec_inc_share year if decile == 10, sort), ///
	legend(order(1 "Decile 1" 2 "Decile 2" 3 "Decile 3" 4 "Decile 4" ///
		5 "Decile 5" 6 "Decile 6" 7 "Decile 7" 8 "Decile 8" ///
		9 "Decile 9" 10 "Decile 10")) title("Share of Total Income by Decile")
			graph export "working-data/graphs/scf/`adj'_adjusted/share_income.png", replace
		
}