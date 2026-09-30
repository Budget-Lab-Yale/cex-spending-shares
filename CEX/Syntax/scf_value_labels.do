*-----------------------------------------------------------------------
* scf_value_labels.do
*
* Applies value labels to SCF Summary Extract Public Data variables.
* Definitions are transcribed directly from the Fed's SAS construction
* program ("bulletin.macro.txt"), which is the authoritative source for
* how each summary variable is built and coded.
*   https://www.federalreserve.gov/econres/files/bulletin.macro.txt
*
* Usage: run this AFTER "use"-ing your SCF summary extract .dta file.
*   use "SCFP2022.dta", clear
*   do "scf_value_labels.do"
*
* Uses `capture` throughout so it silently skips any variable that
* isn't present in your particular file/year.
*-----------------------------------------------------------------------

*--- Sex of reference person (HHSEX) ------------------------------------
* Raw SCF coding: 1=male, 2=female
capture label define hhsex_lbl 1 "male" 2 "female"
capture label values hhsex hhsex_lbl

*--- Age category (AGECL) -----------------------------------------------
* 1:<35, 2:35-44, 3:45-54, 4:55-64, 5:65-74, 6:75+
capture label define agecl_lbl 1 "under 35" 2 "35-44" 3 "45-54" ///
    4 "55-64" 5 "65-74" 6 "75 or older"
capture label values agecl agecl_lbl

*--- Education category (EDCL) -------------------------------------------
* 1=no HS diploma/GED, 2=HS diploma/GED, 3=some college/assoc. degree,
* 4=Bachelor's degree or higher
capture label define edcl_lbl 1 "no high school diploma/GED" ///
    2 "high school diploma or GED" 3 "some college or associate's degree" ///
    4 "bachelor's degree or higher"
capture label values edcl edcl_lbl

*--- Marital status (MARRIED) --------------------------------------------
* 1=married/living with partner, 2=neither married nor living with partner
capture label define married_lbl 1 "married/living with partner" ///
    2 "neither married nor living with partner"
capture label values married married_lbl

*--- Life cycle category (LIFECL) ----------------------------------------
* 1=under 55, not married/LWP, no kids
* 2=under 55, married/LWP, no kids
* 3=under 55, married/LWP, kids
* 4=under 55, not married/LWP, kids
* 5=55+, working
* 6=55+, not working
capture label define lifecl_lbl ///
    1 "under 55, not married/LWP, no kids" ///
    2 "under 55, married/LWP, no kids" ///
    3 "under 55, married/LWP, kids" ///
    4 "under 55, not married/LWP, kids" ///
    5 "55 or older, working" ///
    6 "55 or older, not working"
capture label values lifecl lifecl_lbl

*--- Family structure (FAMSTRUCT) -----------------------------------------
* 1=not married/LWP + kids
* 2=not married/LWP + no kids + under 55
* 3=not married/LWP + no kids + 55+
* 4=married/LWP + kids
* 5=married/LWP + no kids
capture label define famstruct_lbl ///
    1 "not married/LWP, has kids" ///
    2 "not married/LWP, no kids, under 55" ///
    3 "not married/LWP, no kids, 55 or older" ///
    4 "married/LWP, has kids" ///
    5 "married/LWP, no kids"
capture label values famstruct famstruct_lbl

*--- Race/ethnicity: two-category (RACECL) --------------------------------
* 1=white non-Hispanic, 2=nonwhite or Hispanic
capture label define racecl_lbl 1 "white non-Hispanic" ///
    2 "nonwhite or Hispanic"
capture label values racecl racecl_lbl

*--- Race/ethnicity: four-category (RACECL4) -------------------------------
* 1=white non-Hispanic, 2=black/African-American non-Hispanic,
* 3=Hispanic or Latino, 4=other or multiple race
capture label define racecl4_lbl 1 "white non-Hispanic" ///
    2 "black/African-American non-Hispanic" 3 "Hispanic or Latino" ///
    4 "other or multiple race"
capture label values racecl4 racecl4_lbl

*--- Race/ethnicity: five-category (RACECL5) --------------------------------
* 1=white non-Hispanic, 2=black/African-American non-Hispanic,
* 3=Hispanic or Latino, 4=Asian, 5=other or multiple race
capture label define racecl5_lbl 1 "white non-Hispanic" ///
    2 "black/African-American non-Hispanic" 3 "Hispanic or Latino" ///
    4 "Asian" 5 "other or multiple race"
capture label values racecl5 racecl5_lbl

*--- Race/ethnicity: five-category, alt version (RACE) -----------------------
* 1=white non-Hispanic, 2=black/African-American, 3=Hispanic,
* 4=Asian, 5=other
capture label define race_lbl 1 "white non-Hispanic" ///
    2 "black/African-American" 3 "Hispanic" 4 "Asian" 5 "other"
capture label values race race_lbl

*--- Work status of reference person (OCCAT1) --------------------------------
* 1=work for someone else, 2=self-employed/partnership,
* 3=retired/disabled (or not working, 65+), 4=other not working (under 65)
capture label define occat1_lbl 1 "works for someone else" ///
    2 "self-employed/partnership" ///
    3 "retired/disabled or not working, age 65+" ///
    4 "other not working, under age 65"
capture label values occat1 occat1_lbl

*--- Occupation category, public-data coding (OCCAT2) -------------------------
* 1=managerial/professional, 2=technical/sales/services,
* 3=other (production/craft/repair/operators/laborers/farm), 4=not working
capture label define occat2_lbl 1 "managerial/professional" ///
    2 "technical/sales/services" ///
    3 "other (production, craft, repair, laborers, farm)" ///
    4 "not working"
capture label values occat2 occat2_lbl

*--- Industry category, public-data coding (INDCAT) ---------------------------
* Public-data version collapses categories 2 and 3:
* 1=mining/construction/manufacturing, 2=all other industries, 4=not working
capture label define indcat_lbl 1 "mining, construction, manufacturing" ///
    2 "all other industries" 4 "not working"
capture label values indcat indcat_lbl

*--- Homeownership class (HOUSECL) --------------------------------------------
* 1=owns primary residence (incl. ranch/farm/mobile home/condo/coop),
* 2=does not own
capture label define housecl_lbl 1 "owns primary residence" ///
    2 "does not own primary residence"
capture label values housecl housecl_lbl

*--- Spending vs. income in past year (WSAVED) ---------------------------------
* 1=spending exceeded income, 2=spending equaled income,
* 3=spending was less than income
capture label define wsaved_lbl 1 "spending exceeded income" ///
    2 "spending equaled income" 3 "spending less than income"
capture label values wsaved wsaved_lbl

*--- Whether household saved (SAVED) --------------------------------------------
* 1=spent less than income, 0=all other cases
capture label define saved_lbl 0 "did not spend less than income" ///
    1 "spent less than income"
capture label values saved saved_lbl

*--- Income category, 5-group (INCCL2) --------------------------------------------
* 1=<$10,000, 2=$10,000-24,999, 3=$25,000-49,999,
* 4=$50,000-99,999, 5=$100,000+
capture label define inccl2_lbl 1 "under $10,000" ///
    2 "$10,000 to $24,999" 3 "$25,000 to $49,999" ///
    4 "$50,000 to $99,999" 5 "$100,000 or more"
capture label values inccl2 inccl2_lbl

*--- Net worth percentile group (NWCAT) --------------------------------------------
* 1=0-24.9, 2=25-49.9, 3=50-74.9, 4=75-89.9, 5=90-100
capture label define nwcat_lbl 1 "0-24.9 percentile" ///
    2 "25-49.9 percentile" 3 "50-74.9 percentile" ///
    4 "75-89.9 percentile" 5 "90-100 percentile"
capture label values nwcat nwcat_lbl

display as text ""
display as text "Value labels applied where the corresponding variable exists in this dataset."
display as text "Run 'describe' to confirm labeling, and 'codebook <varname>' for full detail on any variable."
