* ======================================================================
* 制度性披露断点稳健性检验
* 用途：R&D 披露的分阶段制度特征（2004-05 为 0%、RD_labor 在 2013-14 归零
*       后 2015 跳到 93.6%）说明缺失不是随机的。本脚本检验：剔除第一阶段
*       完全无观测的年份后，12 格修正前后的结论是否改变。
* 判定：若剔除断点年份后 12 格仍全部由显著变为不显著，则泄漏结论不依赖
*       纯外推年份。
* 输出：BREAKSTAT 行，每行一条 (chain, tfp, 口径, 系数, se, p, N)
* ======================================================================
version 15
* Data directory: LIUQY_DATA env var wins, else ./data
local datadir : env LIUQY_DATA
if "`datadir'" == "" local datadir "./data"
cd "`datadir'"
global ctrl_vars  "ownership firmsize firmage capex_labor lnPatent_before85 "
global ctrl_vars1 "perGDP_growth lnCityPatent85 lnHtechfirm lnHzone"

local CH_FIRST "RD_expense RD_labor RD_expense RD_labor"
local CH_NAME  "L1_RDexp_all L2_RDlab_all L3_RDexp_domfor L4_RDlab_domfor"

forvalues c = 1/4 {
  local fv : word `c' of `CH_FIRST'
  local cn : word `c' of `CH_NAME'

  use 数据, clear
  xtset firm_id year

  if `c' >= 3 {
    replace DID_buydom_own=0 if DID_buydom_own==.&DID_buyfor_own~=.
    replace DID_buyfor_own=0 if DID_buyfor_own==.&DID_buydom_own~=.
  }

  * ---- 动态识别第一阶段完全无观测的年份 ----
  levelsof year, local(yrs)
  local dropyrs ""
  foreach y of local yrs {
    count if year==`y' & !missing(`fv')
    if r(N)==0 local dropyrs "`dropyrs' `y'"
  }
  local ndrop : word count `dropyrs'
  display "BREAKYEARS `cn' `fv' n=" `ndrop' " years:" "`dropyrs'"

  * ---- 断点年份的样本规模 ----
  local nbreak = 0
  foreach y of local dropyrs {
    count if year==`y'
    local nbreak = `nbreak' + r(N)
  }
  display "BREAKN `cn' obs_in_break_years=" `nbreak'

  * ---- 剔除断点年份后重做两阶段 ----
  foreach y of local dropyrs {
    drop if year==`y'
  }
  xtset firm_id year

  if `c' == 1 | `c' == 2 {
    reghdfe `fv' DID_buyall_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
  }
  else {
    reghdfe `fv' DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
  }
  local N1 = e(N)

  predict double hat, xb
  * 注意：in_sample = !missing(`fv') 与 e(sample) 不完全等价。
  * 实测差异：RD_expense 46 个、RD_labor 84 个观测因变量非缺失但协变量缺失，
  * 故不进入 e(sample)。这些观测的 predict, xb 亦为缺失，第二阶段本就排除，
  * 因此两种口径下第二阶段 b/se/N 逐位相同（已验证）。
  gen byte in_sample = !missing(`fv')

  count if in_sample==0 & !missing(hat)
  local leak = r(N)
  local Ntot = _N
  display "BREAKLEAK `cn' N_first=" `N1' " N_total=" `Ntot' " leaked=" `leak'

  foreach dv in tfp_acf tfp_lp tfp_op {
    reghdfe `dv' hat $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
    local bF = _b[hat]
    local seF = _se[hat]
    local NF = e(N)
    local pF = 2*ttail(e(df_r), abs(_b[hat]/_se[hat]))
    display "BREAKSTAT `cn' `dv' FULL b=" %9.4f `bF' " se=" %9.4f `seF' " p=" %7.4f `pF' " N=" `NF'

    reghdfe `dv' hat $ctrl_vars $ctrl_vars1 if in_sample==1, a(firm_id indyear) vce(cluster firm_id)
    local bI = _b[hat]
    local seI = _se[hat]
    local NI = e(N)
    local pI = 2*ttail(e(df_r), abs(_b[hat]/_se[hat]))
    local shrink = 100*(1-`bI'/`bF')
    display "BREAKSTAT `cn' `dv' INSAMP b=" %9.4f `bI' " se=" %9.4f `seI' " p=" %7.4f `pI' " N=" `NI' " shrink=" %6.1f `shrink'
  }
}
display "DONE_BREAK"
