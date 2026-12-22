* bootstrap 验证：修正口径下第二阶段标准误是否仍被低估
* 关键：bootstrap 内不能用 xtset，改用 absorb() 直接指定固定效应变量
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

capture program drop twostage
program define twostage, rclass
  version 15
  args fv
  * 第一阶段（不依赖 xtset）
  reghdfe `fv' DID_buyall_own $ctrl_vars $ctrl_vars1, absorb(firm_id indyear) vce(cluster firm_id)
  predict double _hat, xb
  gen byte _ins = !missing(`fv')
  * 第二阶段：修正口径
  reghdfe tfp_acf _hat $ctrl_vars $ctrl_vars1 if _ins==1, absorb(firm_id indyear) vce(cluster firm_id)
  return scalar b = _b[_hat]
  drop _hat _ins
end

foreach fv in RD_expense RD_labor {
  use 数据, clear

  * 解析值：修正口径
  reghdfe `fv' DID_buyall_own $ctrl_vars $ctrl_vars1, absorb(firm_id indyear) vce(cluster firm_id)
  local N1 = e(N)
  predict double hat, xb
  gen byte ins = !missing(`fv')
  reghdfe tfp_acf hat $ctrl_vars $ctrl_vars1 if ins==1, absorb(firm_id indyear) vce(cluster firm_id)
  local b_an = _b[hat]
  local se_an = _se[hat]
  local N_in = e(N)

  display "=== SPEC `fv' ==="
  display "  N_first=" `N1' " N_insample=" `N_in'
  display "  analytic  b=" %9.4f `b_an' " se=" %9.4f `se_an'

  set seed 20261216
  quietly bootstrap b=r(b), reps(200) cluster(firm_id) : twostage `fv'
  local reps = e(N_reps)
  * bootstrap 把结果存为 _bs_b
  matrix Bb = e(b)
  local b_boot = Bb[1,1]
  matrix Vb = e(V)
  local se_boot = sqrt(Vb[1,1])

  display "  bootstrap b=" %9.4f `b_boot' " se=" %9.4f `se_boot' " reps=" `reps'
  local ratio = `se_boot'/`se_an'
  display "  se_ratio boot/analytic=" %6.3f `ratio'
  display "  BOOTSTAT `fv' analytic_se=" %9.4f `se_an' " bootstrap_se=" %9.4f `se_boot' ///
          " ratio=" %6.3f `ratio' " reps=" `reps' " N_clust=" e(N_clust) " N_misreps=" e(N_misreps)
}
display "DONE_BOOT"
