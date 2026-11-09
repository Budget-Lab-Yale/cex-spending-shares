/* Accrual
Repeats the entrant/exiter analysis with accrued instead of realized gains.
Fed Z.1 holding gains and asset levels give a revaluation rate per asset
class; each SCF household's accrued income is its holdings times that rate.
Covers total financial assets, corporate equity, real estate, bonds, and a
portfolio of equity + real estate + bonds.
*/

clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

local multiplier = 1000000   // Z.1 series are in millions of dollars

/// ===================================================================
/// STEP 1: Net holding gains (accrual numerator) — from S1M.r
/// ===================================================================

import delimited "raw-data\accrual_fed.csv", clear

rename v1 year
drop if year == "Unit:" | year == "Multiplier:" | year == "Currency:" | year == "Unique Identifier: " | year == "Time Period"
drop if year == "Series Description"

rename v2  chg_networth          // FC152090005
rename v3  netinvest_ttl         // FU152090005
rename v4  netinvest_nonfin      // FU152010005
rename v5  netinvest_re          // FU155035005
rename v6  netinvest_equip       // FU165015205
rename v7  netinvest_ip          // FU165013765
rename v8  netinvest_durables    // FU155111005
rename v9  netinvest_nonprod     // FU155420003
rename v10 netacq_finassets      // FU154090005
rename v11 netincr_liab          // FU154190005
rename v12 holdgain_ttl          // FR152090005
rename v13 holdgain_nonfin       // FR152010005
rename v14 holdgain_re           // FR155035005  ← real estate accrual
rename v15 holdgain_equip        // FR165015205
rename v16 holdgain_ip           // FR165013765
rename v17 holdgain_durables     // FR155111005
rename v18 holdgain_finassets    // FR154090005  ← total financial assets accrual
rename v19 holdgain_debt_sec     // FR154022005  ← bonds accrual
rename v20 holdgain_corp_equi    // FR153064105  ← equity accrual
rename v21 holdgain_noncorp_equi // FR152090205
rename v22 holdgain_ppip         // FR153094305
rename v23 holdgain_mut_fund     // FR153064205
rename v24 holdgain_hedge_fund   // FR153064705
rename v25 holdgain_debt_fund    // FR153064505
rename v26 holdgain_life_ins     // FR153040005
rename v27 holdgain_pension      // FR153050005
rename v28 holdgain_other_fin    // FR153030005
rename v29 othervol_ttl          // FV152090005
rename v30 networth_level_r      // LM152090005 (memo — unused, superseded by STEP 2's FL152090005)
rename v31 dpi                   // FA156012005

destring *, replace
quietly ds year, not
foreach var of varlist `r(varlist)' {
    replace `var' = `var' * `multiplier'
}

keep year holdgain_ttl holdgain_re holdgain_finassets holdgain_debt_sec holdgain_corp_equi

tempfile fed_accrual
save `fed_accrual', replace


/// ===================================================================
/// STEP 2: Asset levels (the denominators), from house_start_val.csv.
/// It has every level series that matches a holding-gain line above.
/// ===================================================================

import delimited "raw-data\house_start_val.csv", clear

rename v1 year
drop if year == "Unit:" | year == "Multiplier:" | year == "Currency:" | year == "Unique Identifier: " | year == "Time Period"
drop if year == "Series Description"

rename v4  re_level          // LM155035005 — real estate (households+nonprofit)
rename v10 fin_level         // FL154090005 — total financial assets
rename v14 debt_sec_level    // LM154022005 — debt securities
rename v23 corp_equi_level   // LM153064105 — corporate equities, including closely held
rename v43 networth_level    // FL152090005 — net worth

keep year re_level fin_level debt_sec_level corp_equi_level networth_level

destring *, replace
foreach var of varlist re_level fin_level debt_sec_level corp_equi_level networth_level {
    replace `var' = `var' * `multiplier'
}

merge 1:1 year using `fed_accrual'
drop _merge

tempfile fed_levels_gains
save `fed_levels_gains', replace


/* ===================================================================
/// STEP 3 (disabled): closely held equity adjustment, from corp_equi_l223.csv
/// (F51.1.s / old L.223). Would subtract closely held equity to get a
/// publicly traded level comparable to SCF's STOCKS variable.
/// ===================================================================

import delimited "raw-data\corp_equi_l223.csv", clear

rename v1 year
drop if year == "Unit:" | year == "Multiplier:" | year == "Currency:" | year == "Unique Identifier: " | year == "Time Period"
drop if year == "Series Description"

rename v61 closely_held    // LM883164125 — closely held equity, all domestic sectors

keep year closely_held

destring *, replace
replace closely_held = closely_held * `multiplier'

merge 1:1 year using `fed_levels_gains'
drop _merge

* the adjusted, publicly-traded-only equity level:
gen corp_equi_level_public = corp_equi_level - closely_held
*/
tsset year


/// ===================================================================
/// STEP 4: Revaluation rates = holding gains in year t / level at the
/// end of t-1. ttl uses total financial assets, not net worth. Equity
/// uses the unadjusted level (corp_equi_level), since STEP 3 is disabled.
/// ===================================================================

gen reval_rate_ttl       = holdgain_finassets / L.fin_level
gen reval_rate_re        = holdgain_re        / L.re_level
gen reval_rate_debt_sec  = holdgain_debt_sec  / L.debt_sec_level
gen reval_rate_corp_equi = holdgain_corp_equi / L.corp_equi_level

keep year reval_rate_ttl reval_rate_re reval_rate_debt_sec reval_rate_corp_equi holdgain_*
order year reval_rate_ttl reval_rate_corp_equi reval_rate_re reval_rate_debt_sec

save "working-data/clean-accrual", replace


/// ===================================================================
/// STEP 5: Merge the rates into the SCF data and compute accrued income
/// for total financial assets, equity, real estate and bonds. Holdings
/// are deflated back one year (stock / (1 + rate)), and accrued income
/// is that prior-year stock times the rate.
/// ===================================================================

merge 1:m year using "working-data/clean_scf.dta"
drop if _merge != 3
drop _merge

* Drop new_method's realized-gains group variables; they are rebuilt per category below
drop group_* overlap* entrant exit

* Category → SCF variable: ttl→fin, corp_equi→stocks, re→houses, debt_sec→bond
foreach pair in "ttl fin" "corp_equi stocks" "re houses" "debt_sec bond" {
    local cat  : word 1 of `pair'
    local scfv : word 2 of `pair'

    gen stock_tm1_`cat' = `scfv' / (1 + reval_rate_`cat')
    gen accrued_income_`cat' = stock_tm1_`cat' * reval_rate_`cat'
    gen inc_accrued_`cat' = inc_no_kg + accrued_income_`cat'
}

/// ===================================================================
/// STEP 5b: The "portfolio" category adds up equity, real estate and
/// bonds: their prior-year stocks and their accrued income. There is
/// no separate portfolio rate.
/// ===================================================================

gen stock_tm1_portfolio     = stock_tm1_corp_equi + stock_tm1_re + stock_tm1_debt_sec
gen accrued_income_portfolio = accrued_income_corp_equi + accrued_income_re + accrued_income_debt_sec
gen inc_accrued_portfolio    = inc_no_kg + accrued_income_portfolio

* Current-year portfolio holdings, shown in the portfolio table
gen portfolio_stock_t = stocks + houses + bond

/// ===================================================================
/// STEP 6: Top-decile groups for each category, with deciles computed
/// within each year. Group A = top decile of income without gains;
/// group B = top decile of income plus accrued gains. delta_`cat' is
/// the share of group B not in group A (all years pooled), divided by 10.
/// ===================================================================

gen decile_no_acc = .
levelsof year, local(yrs)
foreach yr of local yrs {
    capture drop temp_dec
    xtile temp_dec = inc_no_kg [pw=wgt] if year == `yr', nq(10)
    replace decile_no_acc = temp_dec if year == `yr'
}
capture drop temp_dec

gen group_a = 1 if decile_no_acc == 10
    replace group_a = 0 if mi(group_a)


foreach cat in ttl corp_equi re debt_sec portfolio {

    gen dec_acc_`cat' = .
    foreach yr of local yrs {
        capture drop temp_dec
        xtile temp_dec = inc_accrued_`cat' [pw=wgt] if year == `yr', nq(10)
        replace dec_acc_`cat' = temp_dec if year == `yr'
    }
    capture drop temp_dec

    gen group_b_`cat' = 1 if dec_acc_`cat' == 10
        replace group_b_`cat' = 0 if mi(group_b_`cat')

    gen overlap_`cat' = 1 if group_a == 1 & group_b_`cat' == 1
        replace overlap_`cat' = 0 if mi(overlap_`cat')

    sum overlap_`cat' [aw=wgt] if group_b_`cat' == 1
        local frac_overlap_`cat' = r(mean)
    gen delta_`cat' = (1 - `frac_overlap_`cat'') / 10

    gen type_`cat' = ""
        replace type_`cat' = "enter"   if group_a == 0 & group_b_`cat' == 1
        replace type_`cat' = "exit"    if group_a == 1 & group_b_`cat' == 0
        replace type_`cat' = "overlap" if group_a == 1 & group_b_`cat' == 1

    gen entrant_`cat' = 1 if type_`cat' == "enter"
        replace entrant_`cat' = 0 if mi(entrant_`cat')
    gen exiter_`cat' = 1 if type_`cat' == "exit"
        replace exiter_`cat' = 0 if mi(exiter_`cat')

    * Current-year holdings shown in each category's table
    local statvar = cond("`cat'"=="corp_equi","stocks", ///
                     cond("`cat'"=="re","houses", ///
                     cond("`cat'"=="debt_sec","bond", ///
                     cond("`cat'"=="portfolio","portfolio_stock_t","fin"))))

    estpost tabstat inc_no_kg inc_accrued_`cat' accrued_income_`cat' stock_tm1_`cat' `statvar' networth age occat1 self_emp_mark if type_`cat' == "enter" [aw=wgt], ///
        statistics(mean p50 count) columns(statistics)
    matrix hh = e(count) / 5   // each household appears once per implicate (5)
    estadd matrix count = hh, replace
    est store A

    estpost tabstat inc_no_kg inc_accrued_`cat' accrued_income_`cat' stock_tm1_`cat' `statvar' networth age occat1 self_emp_mark if type_`cat' == "exit" [aw=wgt], ///
        statistics(mean p50 count) columns(statistics)
    matrix hh = e(count) / 5   // each household appears once per implicate (5)
    estadd matrix count = hh, replace
    est store B

    estpost tabstat inc_no_kg inc_accrued_`cat' accrued_income_`cat' stock_tm1_`cat' `statvar' networth age occat1 self_emp_mark if type_`cat' == "overlap" [aw=wgt], ///
        statistics(mean p50 count) columns(statistics)
    matrix hh = e(count) / 5   // each household appears once per implicate (5)
    estadd matrix count = hh, replace
    est store C

    esttab A B C using "working-data/new-method/sum_table_`cat'_accrued.tex", replace ///
        cells("mean(fmt(%9.2f) label(Mean)) p50(fmt(%9.2f) label(Median)) count(fmt(%9.0fc) label(Households))") ///
        mtitles("Entrants" "Exiters" "Overlap") ///
        label noobs ///
        title("Summary Statistics by Group (Accrued `cat'')")
}


/// ===================================================================
/// STEP 7: Entrant/exiter shares by year, one sheet per category in
/// sigmas-acc.xlsx. Reuses (and overwrites) entrant_exiter_results.dta.
/// ===================================================================

capture erase "working-data/sigmas-acc.xlsx"

foreach cat in ttl corp_equi re debt_sec portfolio {
    preserve
        capture postutil clear
        postfile handle year entrant_mean exiter_mean using entrant_exiter_results, replace

        foreach x in 2024 2021 2018 2015 2012 2009 2006 2003 2000 1997 {
            sum entrant_`cat' [aw=wgt] if year == `x', detail
            local entrant_m = r(mean)

            sum exiter_`cat' [aw=wgt] if year == `x', detail
            local exiter_m = r(mean)

            post handle (`x') (`entrant_m') (`exiter_m')
        }

        postclose handle
        use entrant_exiter_results, clear
        list, clean

        export excel "working-data/sigmas-acc", sheet("`cat'", replace)
    restore
}


/// ===================================================================
/// STEP 8: Mean accrued income (accrued_income_`cat') of entrants and of
/// exiters by year, and the gap between them:
/// diff_`cat' = accrued_inc_entrant_`cat' - accrued_inc_exiter_`cat'.
/// One row per year, saved as accrued-diff-entrant-exiter.
/// ===================================================================

preserve
    foreach cat in ttl corp_equi re debt_sec portfolio {
        gen accrued_inc_entrant_`cat' = accrued_income_`cat' if type_`cat' == "enter"
        gen accrued_inc_exiter_`cat'  = accrued_income_`cat' if type_`cat' == "exit"
    }

    collapse (mean) accrued_inc_entrant_* accrued_inc_exiter_* [aw=wgt], by(year)

    foreach cat in ttl corp_equi re debt_sec portfolio {
        gen diff_`cat' = accrued_inc_entrant_`cat' - accrued_inc_exiter_`cat'
        order accrued_inc_entrant_`cat' accrued_inc_exiter_`cat' diff_`cat', last
    }

    sort year
    list year diff_*, clean

    save "working-data/accrued-diff-entrant-exiter", replace
    export delimited "working-data/accrued-diff-entrant-exiter", replace
restore


/// ===================================================================
/// STEP 9: Spending gap between portfolio entrants and exiters, using
/// totspendnh (total spending excluding housing). totspendnh exists only
/// in the 2025 SCF (income year 2024), so this is one number:
///   delta           = (mean spending of entrants - mean spending of exiters)
///                     / mean spending of all households in the analysis sample
///   dollar_val      = delta * mean spending of all households (2024 dollars)
///   dollar_val_2025 = dollar_val * CPI_2025 / CPI_2024 (CPI-U annual averages)
/// Means pool the 5 implicates with [aw=wgt]. Output:
/// working-data/spending-delta.xlsx, sheet "accrued_portfolio". new_method.do
/// writes the realized-gains version to the same file, sheet "realized".
/// ===================================================================

preserve
    sum totspendnh [aw=wgt] if year == 2024
        local spend_all = r(mean)
    sum totspendnh [aw=wgt] if year == 2024 & type_portfolio == "enter"
        local spend_enter = r(mean)
    sum totspendnh [aw=wgt] if year == 2024 & type_portfolio == "exit"
        local spend_exit = r(mean)

    // CPI-U, all items, U.S. city average, not seasonally adjusted, annual average
    import delimited "raw-data\CPIAUCNS.csv", clear
        gen year = real(substr(observation_date, 1, 4))
        collapse (mean) cpiaucns, by(year)
        foreach yr in 2024 2025 {
            summarize cpiaucns if year == `yr', meanonly
            local cpi_`yr' = r(mean)
        }

    clear
    set obs 1
    gen year = 2024
    gen delta = (`spend_enter' - `spend_exit') / `spend_all'
    gen dollar_val = delta * `spend_all'
    gen dollar_val_2025 = dollar_val * (`cpi_2025' / `cpi_2024')

    list, clean
    export excel "working-data/spending-delta", sheet("accrued_portfolio", replace) firstrow(variables)
restore