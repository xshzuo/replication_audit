* ======================================================================
* fitted-value leakage 诊断脚本（可复用）
* 用途：检查两阶段机制检验中 predict, xb 是否把第一阶段因变量缺失的观测
*       带入第二阶段，以及修正样本口径后结论是否稳健。
*
* 用法：改下方 CH_FIRST / CH_NAME / treat 定义即可套用到任意论文的 do 文件。
* 判定：若 leaked>0 且 insample 口径下 p>=0.05 而 full 口径下 p<0.05，
*       则该机制结论依赖样本外推。
* ======================================================================
version 15
* Data directory: LIUQY_DATA env var wins, else ./data
* Usage 1: LIUQY_DATA=/path/to/data stata-se -b script.do
* Usage 2: put the data files in ./data and run as is
* Note: Stata reads shell env vars via `local x : env VAR`. If neither
*       is available, cd fails and the script stops -- it will not
*       silently run against the wrong directory.
local datadir : env LIUQY_DATA
if "`datadir'" == "" local datadir "./data"
cd "`datadir'"
global ctrl_vars  "ownership firmsize firmage capex_labor lnPatent_before85 "
global ctrl_vars1 "perGDP_growth lnCityPatent85 lnHtechfirm lnHzone"

* ---- 定义待诊断的机制链 ----
local CH_FIRST "RD_expense RD_labor RD_expense RD_labor"
local CH_NAME  "L1_RDexp_all L2_RDlab_all L3_RDexp_domfor L4_RDlab_domfor"

forvalues c = 1/4 {
  local fv : word `c' of `CH_FIRST'
  local cn : word `c' of `CH_NAME'

  use 数据, clear
  xtset firm_id year

  * 链3/4 按原 do 文件先做 replace（控制组设定）
  if `c' >= 3 {
    replace DID_buydom_own=0 if DID_buydom_own==.&DID_buyfor_own~=.
    replace DID_buyfor_own=0 if DID_buyfor_own==.&DID_buydom_own~=.
  }

  * ---- 第一阶段 ----
  if `c' == 1 | `c' == 2 {
    reghdfe `fv' DID_buyall_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
  }
  else {
    reghdfe `fv' DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
  }
  local N1 = e(N)

  * ---- 关键：predict 默认对所有协变量非缺失观测生成拟合值 ----
  predict double hat, xb
  * 注意：in_sample = !missing(`fv') 与 e(sample) 不完全等价。
  * 实测差异：RD_expense 46 个、RD_labor 84 个观测因变量非缺失但协变量缺失，
  * 故不进入 e(sample)。这些观测的 predict, xb 亦为缺失，第二阶段本就排除，
  * 因此两种口径下第二阶段 b/se/N 逐位相同（已验证）。
  gen byte in_sample = !missing(`fv')

  count if in_sample==0 & !missing(hat)
  local leak = r(N)
  local Ntot = _N
  local pct_tot = 100*`leak'/`Ntot'
  local pct_first = 100*`leak'/`N1'
  display "CHAIN `cn' `fv': N_first=`N1' N_total=`Ntot' leaked=`leak' (" %5.2f `pct_tot' "% of total, " %5.2f `pct_first' "% of first-stage)"

  * ---- 泄漏是否随机：处理组比例差异 ----
  summarize DID_buyall_own if in_sample==1
  local mt_in = r(mean)
  summarize DID_buyall_own if in_sample==0
  local mt_out = r(mean)
  display "  treated share: in-sample=" %6.4f `mt_in' "  leaked=" %6.4f `mt_out'
  reg DID_buyall_own in_sample $ctrl_vars $ctrl_vars1, vce(cluster firm_id)
  display "  selection on in_sample: b=" %9.4f _b[in_sample] " se=" %9.4f _se[in_sample]

  * ---- 第二阶段：两种样本口径 ----
  foreach dv in tfp_acf tfp_lp tfp_op {
    reghdfe `dv' hat $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
    local bF = _b[hat]
    local seF = _se[hat]
    local NF = e(N)
    local pF = 2*ttail(e(df_r), abs(_b[hat]/_se[hat]))

    reghdfe `dv' hat $ctrl_vars $ctrl_vars1 if in_sample==1, a(firm_id indyear) vce(cluster firm_id)
    local bI = _b[hat]
    local seI = _se[hat]
    local NI = e(N)
    local pI = 2*ttail(e(df_r), abs(_b[hat]/_se[hat]))

    local shrink = 100*(1-`bI'/`bF')
    display "  `cn' `dv' FULL   b=" %9.4f `bF' " se=" %9.4f `seF' " p=" %7.4f `pF' " N=" `NF'
    display "  `cn' `dv' INSAMP b=" %9.4f `bI' " se=" %9.4f `seI' " p=" %7.4f `pI' " N=" `NI'
    display "  `cn' `dv' SHRINK=" %6.1f `shrink' "%"
  }
}
display "DONE_DIAG"
