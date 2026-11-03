// Runs the full pipeline in order. Each step reads files saved by earlier ones:
//   cleaning-and-merging  CEX spending by decile    -> time-series-expen-data, share-by-spending-cat
//   scf_coding            CEX households, SCF codes  -> cex-all-years, cex-all-years-full
//   new_method            SCF realized-gains groups  -> clean_scf, sigmas-kg
//   accrual               SCF accrued-gains groups   -> clean-accrual, sigmas-acc
//   delta_comps           spending gaps by group     -> deltas
//   graphs                all figures                -> working-data/graphs

clear all
set more off

cd "C:\Users\mh2892\Documents\CEX"

do "Syntax/cleaning-and-merging.do"
do "Syntax/cex-data-work.do"
do "Syntax/new_method.do"
do "Syntax/accrual.do"
do "Syntax/delta_comps.do"
do "Syntax/graphs.do"
