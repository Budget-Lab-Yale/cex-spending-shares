	// 3 years have 0 income for decile 1 (2000-2003), going to check them in a different do file to avoid messing with the loop that works 
	
/* Below are commands the may be used at a later time. for now, using method above


	
	
		/* Try to look for the totals that are already there
	egen food_ttl_1 = rowtotal(grocercq fdawaycq) if survey_marker == 1
	egen food_ttl_5 = rowtotal(grocerpq fdawaypq) if survey_marker == 5
	egen food_ttl_other = rowtotal(grocercq fdawaycq) if inlist(survey_marker, 2, 3, 4) 
	
	egen food_ttl = rowtotal(food_ttl_1 food_ttl_5 food_ttl_other)

	tablist food_ttl*    /// all good 
	
	drop food_ttl_*
	

	egen vehicle_purchase_1 = rowtotal(cartkncq cartkucq othvehcq) if survey_marker == 1
	egen vehicle_purchase_5 = rowtotal(cartknpq cartkupq othvehpq) if survey_marker == 5
	egen vehicle_purchase_other = rowtotal(cartkncq cartkucq othvehcq) if inlist(survey_marker, 2, 3, 4)
	
	egen vehicle_purchase = rowtotal(vehicle_purchase_1 vehicle_purchase_5 vehicle_purchase_other)
	
	tablist vehicle_purchase*      /// all good
	
	drop vehicle_purchase_*
	
	
	egen vehicle_expenses_1 = rowtotal(mainrpcq vehfincq vrntlocq vehinscq) if survey_marker == 1
	egen vehicle_expenses_5 = rowtotal(mainrppq vehfinpq vrntlopq vehinspq) if survey_marker == 5
	egen vehicle_expenses_other = rowtotal(mainrpcq vehfincq vrntlocq vehinscq) if inlist(survey_marker, 2, 3, 4)
	
	egen vehicle_expenses = rowtotal (vehicle_expenses_1 vehicle_expenses_5 vehicle_expenses_other)
	
	tablist vehicle_expenses*
	
	drop vehicle_expenses_*
*/
	
e

	// Need to take the sums for categories and then divide by the pop number?
	
	
	collapse (mean) grocercq fdawaycq food_ttl tfoodawc alcbevcq ///
	houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ///
	ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq ///
	othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq ///
	apparcq transcq vehicle_purchase cartkncq cartkucq gasmocq ///
	mainrpcq vehfincq vrntlocq vehinscq vehicle_expenses pubtracq ///
	healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq ///
	pettoycq eothentc perscacq readcq educacq tobacccq misc1cq ///
	cashcocq perinscq lifinscq ///
    [pw=pop], by(decile)

	
	// This gets me close but it doesn't make any sense 
	foreach x of varlist grocercq fdawaycq food_ttl tfoodawc alcbevcq /// 
	houscq sheltcq owndwecq proptxcq mrpinscq othlodcq utilcq ///
	ntlgascq elctrccq allfulcq telephcq watrpscq housopcq domsrvcq ///
	othhexcq textilcq furntrcq flrcvrcq majappcq smlappcq misceqcq ///
	apparcq transcq vehicle_purchase cartkncq cartkucq gasmocq ///
	mainrpcq vehfincq vrntlocq vehinscq vehicle_expenses pubtracq ///
	healthcq hlthincq medsrvcq predrgcq medsupcq entertcq feeadmcq ///
	pettoycq eothentc perscacq readcq educacq tobacccq misc1cq ///
	cashcocq perinscq lifinscq ///
	{
		gen `x'_annual = `x' * 4
	}
	e
	save "working-data/exp-data", replace
	
*/