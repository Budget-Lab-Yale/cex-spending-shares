clear all 
set more off 

cd "C:\Users\mh2892\Documents\CEX"

use "working-data/time-series-expen-data", clear 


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
		
	graph export "working-data/graphs/inc_year_decile.png", replace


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
		graph export "working-data/graphs/expen_year_decile.png", replace

		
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
		graph export "working-data/graphs/share_expen_decile.png", replace

		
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
			graph export "working-data/graphs/share_inc_decile.png", replace

		
	restore
		
