* ======================================================================
* 泄漏观测的年份分布与构成
* 目的：回答"泄漏是否集中在早期年份 / 是否随时间变化"
* 输出：每链每年 泄漏观测数 / 样本内观测数 / 泄漏占比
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

foreach fv in RD_expense RD_labor {
  use 数据, clear
  xtset firm_id year
  reghdfe `fv' DID_buyall_own $ctrl_vars $ctrl_vars1, absorb(firm_id indyear) vce(cluster firm_id)
  local N1 = e(N)
  predict double hat, xb
  * ins = 因变量非缺失口径（与 e(sample) 的差异见 README「口径说明」）
  gen byte ins = !missing(`fv')

  * 按年份统计
  gen byte leak = (ins==0 & !missing(hat))
  tab year leak, row
  * 汇总输出（逐行打印，便于解析）
  forvalues y = 2004/2021 {
    quietly count if year==`y'
    local nt = r(N)
    quietly count if year==`y' & leak==1
    local nl = r(N)
    quietly count if year==`y' & ins==1
    local ni = r(N)
    quietly count if year==`y' & leak==1 & DID_buyall_own==1
    local nlt = r(N)
    local pct = 100*`nl'/`nt'
    display "YEARSTAT `fv' `y' total=`nt' insample=`ni' leaked=`nl' leaked_treated=`nlt' leak_pct=" %6.2f `pct'
  }

  * 泄漏观测的处理组占比 vs 样本内（按年份看是否稳定）
  quietly count if leak==1
  local NL = r(N)
  quietly count if leak==1 & DID_buyall_own==1
  local NLT = r(N)
  quietly count if ins==1
  local NI = r(N)
  quietly count if ins==1 & DID_buyall_own==1
  local NIT = r(N)
  local pt_l = 100*`NLT'/`NL'
  local pt_i = 100*`NIT'/`NI'
  display "POOLSTAT `fv' leak_n=`NL' leak_treated_pct=" %6.2f `pt_l' " ins_n=`NI' ins_treated_pct=" %6.2f `pt_i'

  * 早期 vs 晚期（2010 前/后）泄漏占比对比
  quietly count if year<=2010
  local ne = r(N)
  quietly count if year<=2010 & leak==1
  local nel = r(N)
  quietly count if year>2010
  local nlate = r(N)
  quietly count if year>2010 & leak==1
  local nll = r(N)
  local pe = 100*`nel'/`ne'
  local pl = 100*`nll'/`nlate'
  display "ERASTAT `fv' early_total=`ne' early_leaked=`nel' early_pct=" %6.2f `pe' " late_total=`nlate' late_leaked=`nll' late_pct=" %6.2f `pl'
}
display "DONE_YEAR"
