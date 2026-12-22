* 复核 RD_labor 链 bootstrap se 偏大的原因：是否因重抽样后聚类数变化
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
  reghdfe `fv' DID_buyall_own $ctrl_vars $ctrl_vars1, absorb(firm_id indyear) vce(cluster firm_id)
  predict double _hat, xb
  gen byte _ins = !missing(`fv')
  reghdfe tfp_acf _hat $ctrl_vars $ctrl_vars1 if _ins==1, absorb(firm_id indyear) vce(cluster firm_id)
  return scalar b = _b[_hat]
  drop _hat _ins
end

use 数据, clear
* 原始样本：RD_labor 链的聚类数与观测数
reghdfe RD_labor DID_buyall_own $ctrl_vars $ctrl_vars1, absorb(firm_id indyear) vce(cluster firm_id)
predict double hat, xb
gen byte ins = !missing(RD_labor)
reghdfe tfp_acf hat $ctrl_vars $ctrl_vars1 if ins==1, absorb(firm_id indyear) vce(cluster firm_id)
display "ORIG N=" e(N) " N_clust=" e(N_clust) " b=" %9.4f _b[hat] " se_cluster=" %9.4f _se[hat]
* 同一样本下若不聚类
reghdfe tfp_acf hat $ctrl_vars $ctrl_vars1 if ins==1, absorb(firm_id indyear)
display "ORIG se_noCluster=" %9.4f _se[hat]

set seed 20261216
bootstrap b=r(b), reps(200) cluster(firm_id) : twostage RD_labor
display "BOOT N_clust=" e(N_clust) " N_reps=" e(N_reps) " N_misreps=" e(N_misreps)
matrix Bb = e(b)
matrix Vb = e(V)
display "BOOT b=" %9.4f Bb[1,1] " se=" %9.4f sqrt(Vb[1,1])
display "DONE_RECHECK"
