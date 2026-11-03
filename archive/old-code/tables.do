/* Table making 
Author: Melody

Main objective: Format the table to replicate online results
End result: 

*/

clear all 
set more off 
cd "C:\Users\mh2892\Documents\CEX"

//load in data (starting with website method)

use "working-data/website-data", clear
e
// formatting tables

table category (decile*)
