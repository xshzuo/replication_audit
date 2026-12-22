* ======================================================================
* 版本敏感性交叉验证：predict 外推行为是否与估计命令无关
* 方法：分别用 regress / xtreg / reghdfe 三种估计命令，检验 predict 是否
*       都会覆盖「因变量缺失但协变量完整」的观测。
* 若三者行为一致 => 该行为是 Stata predict 的核心设计，而非 reghdfe 特有，
*    因此不随 Stata 版本变化（手册 13→18 逐字一致已证）。
* ======================================================================
* Data directory: LIUQY_DATA env var wins, else ./data
* Usage 1: LIUQY_DATA=/path/to/data stata-se -b script.do
* Usage 2: put the data files in ./data and run as is
* Note: Stata reads shell env vars via `local x : env VAR`. If neither
*       is available, cd fails and the script stops -- it will not
*       silently run against the wrong directory.
version 15
local datadir : env LIUQY_DATA
if "`datadir'" == "" local datadir "./data"
cd "`datadir'"
global ctrl_vars  "ownership firmsize firmage capex_labor lnPatent_before85 "
global ctrl_vars1 "perGDP_growth lnCityPatent85 lnHtechfirm lnHzone"

use 数据, clear
xtset firm_id year

* ---------- A. 原生 regress（无固定效应）----------
regress RD_expense DID_buyall_own $ctrl_vars $ctrl_vars1
local nA = e(N)
predict double hatA, xb
count if missing(RD_expense) & !missing(hatA)
local leakA = r(N)
display "A_regress   N_est=" `nA' " leaked=" `leakA'

* ---------- B. 原生 xtreg, fe ----------
xtreg RD_expense DID_buyall_own $ctrl_vars $ctrl_vars1, fe vce(cluster firm_id)
local nB = e(N)
predict double hatB, xb
count if missing(RD_expense) & !missing(hatB)
local leakB = r(N)
display "B_xtreg_fe  N_est=" `nB' " leaked=" `leakB'

* ---------- C. reghdfe ----------
reghdfe RD_expense DID_buyall_own $ctrl_vars $ctrl_vars1, absorb(firm_id indyear) vce(cluster firm_id)
local nC = e(N)
predict double hatC, xb
count if missing(RD_expense) & !missing(hatC)
local leakC = r(N)
display "C_reghdfe   N_est=" `nC' " leaked=" `leakC'

* ---------- D. 三者泄漏数是否一致 ----------
local same = 0
if `leakA' == `leakB' & `leakB' == `leakC' local same = 1
display "D_consistency all_three_equal=" `same'

* ---------- E. if e(sample) 是否在三种命令下都能消除泄漏 ----------
local nE = 0
foreach cmd in A B C {
  capture drop hatE`cmd'
}
regress RD_expense DID_buyall_own $ctrl_vars $ctrl_vars1
predict double hatE1 if e(sample), xb
count if missing(RD_expense) & !missing(hatE1)
display "E_regress_with_esample leaked=" r(N)

xtreg RD_expense DID_buyall_own $ctrl_vars $ctrl_vars1, fe vce(cluster firm_id)
predict double hatE2 if e(sample), xb
count if missing(RD_expense) & !missing(hatE2)
display "E_xtreg_with_esample  leaked=" r(N)

reghdfe RD_expense DID_buyall_own $ctrl_vars $ctrl_vars1, absorb(firm_id indyear) vce(cluster firm_id)
predict double hatE3 if e(sample), xb
count if missing(RD_expense) & !missing(hatE3)
display "E_reghdfe_with_esample leaked=" r(N)

display "DONE_VER"
