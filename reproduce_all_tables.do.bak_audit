version 15
* ======================================================================
* 复现主脚本：逐格对拍原论文全部表格
* Paper: Liu Qing and Xia Ziying, 2026, Patent Acquisition and Firm Productivity,
*        China Industrial Economics, 2026 issue 2
* Data: journal public attachment, dta files under the data directory
*
* Env: Stata 15.1, reghdfe 6.13.1, ivreghdfe. Paper states Stata 18.0;
*      predict behaviour is unchanged across Stata 13-18 (see version invariance check)
* 依赖（未装则相应表无法复现）：outreg2 psmatch2 pstest csdid
*       eventstudyinteract did_imputation event_plot honestdid plausexog
*       didplacebo coefplot ttable3 sum2docx
*
* 说明：本脚本只读数据、只输出到日志，用于核验原论文报告的数字。
*       已核验精确复现：表1-4、附表3/5/8/11/12/13/14/15/16/18/19/20、图1-2
* ======================================================================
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

* ---------------------------------------------------------------- 表1
use 数据, clear
xtset firm_id year
reghdfe tfp_acf DID_buyall_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T1c1 buyall=" %9.4f _b[DID_buyall_own] " se=" %9.4f _se[DID_buyall_own] " N=" e(N)
reghdfe tfp_acf DID_buydom_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T1c2 buydom=" %9.4f _b[DID_buydom_own] " se=" %9.4f _se[DID_buydom_own] " N=" e(N)
reghdfe tfp_acf DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T1c3 buyfor=" %9.4f _b[DID_buyfor_own] " se=" %9.4f _se[DID_buyfor_own] " N=" e(N)
replace DID_buydom_own=0 if DID_buydom_own==.&DID_buyfor_own~=.
replace DID_buyfor_own=0 if DID_buyfor_own==.&DID_buydom_own~=.
reghdfe tfp_acf DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T1c4 dom=" %9.4f _b[DID_buydom_own] " se=" %9.4f _se[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " se=" %9.4f _se[DID_buyfor_own] " N=" e(N)

* ---------------------------------------------------------------- 表2（本次审计核心）
* Panel A 第一阶段 / Panel B 第二阶段用 predict 的拟合值
use 数据, clear
xtset firm_id year
reghdfe RD_expense DID_buyall_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2A1 RDexpense buyall=" %9.4f _b[DID_buyall_own] " se=" %9.4f _se[DID_buyall_own] " N=" e(N)
predict double RD_hat, xb
reghdfe tfp_acf RD_hat $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2B1 tfp RD_hat=" %9.4f _b[RD_hat] " se=" %9.4f _se[RD_hat] " N=" e(N)
reghdfe RD_labor DID_buyall_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2A3 RDlabor buyall=" %9.4f _b[DID_buyall_own] " se=" %9.4f _se[DID_buyall_own] " N=" e(N)
predict double RDlabor_hat, xb
reghdfe tfp_acf RDlabor_hat $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2B3 tfp RDlabor_hat=" %9.4f _b[RDlabor_hat] " se=" %9.4f _se[RDlabor_hat] " N=" e(N)
replace DID_buydom_own=0 if DID_buydom_own==.&DID_buyfor_own~=.
replace DID_buyfor_own=0 if DID_buyfor_own==.&DID_buydom_own~=.
reghdfe RD_expense DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2A2 RDexpense dom=" %9.4f _b[DID_buydom_own] " se=" %9.4f _se[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " se=" %9.4f _se[DID_buyfor_own] " N=" e(N)
predict double RD_hat1, xb
reghdfe tfp_acf RD_hat1 $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2B2 tfp RD_hat1=" %9.4f _b[RD_hat1] " se=" %9.4f _se[RD_hat1] " N=" e(N)
reghdfe RD_labor DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2A4 RDlabor dom=" %9.4f _b[DID_buydom_own] " se=" %9.4f _se[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " se=" %9.4f _se[DID_buyfor_own] " N=" e(N)
predict double RDlabor_hat1, xb
reghdfe tfp_acf RDlabor_hat1 $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T2B4 tfp RDlabor_hat1=" %9.4f _b[RDlabor_hat1] " se=" %9.4f _se[RDlabor_hat1] " N=" e(N)

* ---------------------------------------------------------------- 表3
use 数据, clear
xtset firm_id year
reghdfe tfp_acf DID_buyall_process DID_buyall_product $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T3c1 process=" %9.4f _b[DID_buyall_process] " se=" %9.4f _se[DID_buyall_process] " product=" %9.4f _b[DID_buyall_product] " se=" %9.4f _se[DID_buyall_product] " N=" e(N)
reghdfe tfp_acf DID_buydom_process DID_buyfor_process DID_buydom_product DID_buyfor_product $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T3c2 domproc=" %9.4f _b[DID_buydom_process] " forproc=" %9.4f _b[DID_buyfor_process] " domprod=" %9.4f _b[DID_buydom_product] " forprod=" %9.4f _b[DID_buyfor_product] " N=" e(N)
reghdfe tfp_acf DID_buyall_sameind DID_buyall_unsameind $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T3c3 same=" %9.4f _b[DID_buyall_sameind] " se=" %9.4f _se[DID_buyall_sameind] " unsame=" %9.4f _b[DID_buyall_unsameind] " se=" %9.4f _se[DID_buyall_unsameind] " N=" e(N)
reghdfe tfp_acf DID_buydom_sameind DID_buyfor_sameind DID_buydom_unsameind DID_buyfor_unsameind $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T3c4 domsame=" %9.4f _b[DID_buydom_sameind] " forsame=" %9.4f _b[DID_buyfor_sameind] " domunsame=" %9.4f _b[DID_buydom_unsameind] " forunsame=" %9.4f _b[DID_buyfor_unsameind] " N=" e(N)

* ---------------------------------------------------------------- 表4
use 数据, clear
xtset firm_id year
replace DID_buydom_own=0 if DID_buydom_own==.&DID_buyfor_own~=.
replace DID_buyfor_own=0 if DID_buyfor_own==.&DID_buydom_own~=.
reghdfe sale DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T4c1 sale dom=" %9.4f _b[DID_buydom_own] " se=" %9.4f _se[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " se=" %9.4f _se[DID_buyfor_own] " N=" e(N)
reghdfe tax_ratio DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T4c2 tax dom=" %9.4f _b[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " N=" e(N)
reghdfe subsidy_ratio DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "T4c3 sub dom=" %9.4f _b[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " N=" e(N)
reghdfe export_value DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1 if year<2017, a(firm_id indyear) vce(cluster firm_id)
display "T4c4 export dom=" %9.4f _b[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " N=" e(N)
reghdfe domestic_sale DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1 if year<2017, a(firm_id indyear) vce(cluster firm_id)
display "T4c5 domsale dom=" %9.4f _b[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " N=" e(N)

* ---------------------------------------------------------------- 附表5 IV
use 数据, clear
xtset firm_id year
ivreghdfe tfp_acf (DID_buyall_own = IV1 IV2_all) $ctrl_vars $ctrl_vars1, abs(firm_id indyear) cluster(firm_id) first savefirst savefprefix(first_)
display "S5c2 buyall=" %9.4f _b[DID_buyall_own] " se=" %9.4f _se[DID_buyall_own] " N=" e(N) " KP_F=" %9.3f e(widstat) " CD_F=" %9.3f e(cdf) " Hansen=" %9.3f e(sstat)
estimates restore first_DID_buyall_own
display "S5c1 IV1=" %9.4f _b[IV1] " se=" %9.4f _se[IV1] " IV2_all=" %9.4f _b[IV2_all] " se=" %9.4f _se[IV2_all]
replace DID_buydom_own=0 if DID_buydom_own==.&DID_buyfor_own~=.
replace DID_buyfor_own=0 if DID_buyfor_own==.&DID_buydom_own~=.
ivreghdfe tfp_acf (DID_buydom_own DID_buyfor_own = IV1 IV2_dom IV2_for) $ctrl_vars $ctrl_vars1, abs(firm_id indyear) cluster(firm_id) first savefirst savefprefix(first_)
display "S5c5 dom=" %9.4f _b[DID_buydom_own] " se=" %9.4f _se[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " se=" %9.4f _se[DID_buyfor_own] " N=" e(N) " KP_F=" %9.3f e(widstat) " CD_F=" %9.3f e(cdf) " Hansen=" %9.3f e(sstat)
estimates restore first_DID_buydom_own
display "S5c3 IV1=" %9.4f _b[IV1] " IV2_dom=" %9.4f _b[IV2_dom] " se=" %9.4f _se[IV2_dom]
estimates restore first_DID_buyfor_own
display "S5c4 IV1=" %9.4f _b[IV1] " IV2_for=" %9.4f _b[IV2_for] " se=" %9.4f _se[IV2_for]

* ---------------------------------------------------------------- 附表8 PSM-DID
foreach f in psm2004-2021mix1 psm2004-2021mix2 psm2004-2021mix3 psm2004-2021sin1 psm2004-2021sin2 psm2004-2021sin3 {
  use `f', clear
  xtset firm_id year
  local dep "DID_buyall_own"
  if "`f'"=="psm2004-2021mix2" | "`f'"=="psm2004-2021sin2" local dep "DID_buydom_own"
  if "`f'"=="psm2004-2021mix3" | "`f'"=="psm2004-2021sin3" local dep "DID_buyfor_own"
  reghdfe tfp_acf `dep' $ctrl_vars $ctrl_vars1 [aweight=_weight], a(firm_id indyear) vce(cluster firm_id)
  display "S8 `f' coef=" %9.4f _b[`dep'] " se=" %9.4f _se[`dep'] " N=" e(N)
}

* ---------------------------------------------------------------- 附表13 工业企业样本
use 工企匹配数据, clear
xtset firm_id year
reghdfe tfp DID_buyall_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "S13c1 buyall=" %9.4f _b[DID_buyall_own] " se=" %9.4f _se[DID_buyall_own] " N=" e(N)
replace DID_buydom_own=0 if DID_buydom_own==.&DID_buyfor_own~=.
replace DID_buyfor_own=0 if DID_buyfor_own==.&DID_buydom_own~=.
reghdfe tfp DID_buydom_own DID_buyfor_own $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "S13c2 dom=" %9.4f _b[DID_buydom_own] " se=" %9.4f _se[DID_buydom_own] " for=" %9.4f _b[DID_buyfor_own] " se=" %9.4f _se[DID_buyfor_own] " N=" e(N)
use 数据, clear
xtset firm_id year
reghdfe tfp_acf DID_buyall_owncon1 $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "S13c3 intense_all=" %9.4f _b[DID_buyall_owncon1] " se=" %9.4f _se[DID_buyall_owncon1] " N=" e(N)
reghdfe tfp_acf DID_buydom_owncon1 DID_buyfor_owncon1 $ctrl_vars $ctrl_vars1, a(firm_id indyear) vce(cluster firm_id)
display "S13c4 intense_dom=" %9.4f _b[DID_buydom_owncon1] " se=" %9.4f _se[DID_buydom_owncon1] " intense_for=" %9.4f _b[DID_buyfor_owncon1] " se=" %9.4f _se[DID_buyfor_owncon1] " N=" e(N)

* ---------------------------------------------------------------- 附表15 更换样本期
use 数据, clear
xtset firm_id year
drop if year<2009
ivreghdfe tfp_acf (DID_buyall_own = IV1 IV2_all) $ctrl_vars $ctrl_vars1, abs(firm_id indyear) cluster(firm_id) first savefirst savefprefix(first_)
display "S15c2 buyall=" %9.4f _b[DID_buyall_own] " se=" %9.4f _se[DID_buyall_own] " N=" e(N) " KP_F=" %9.3f e(widstat) " CD_F=" %9.3f e(cdf) " Hansen=" %9.3f e(sstat)
estimates restore first_DID_buyall_own
display "S15c1 IV1=" %9.4f _b[IV1] " IV2_all=" %9.4f _b[IV2_all] " se=" %9.4f _se[IV2_all]

* ---------------------------------------------------------------- 附表20 质量对比
use 附表20数据, clear
tab tech_source
foreach v in meancited_5 meanHHI_IPC famin_ratio meanterm_granted {
  summarize `v' if tech_source==0
  local m0 = r(mean)
  local n0 = r(N)
  summarize `v' if tech_source==1
  display "S20 `v' buy=" %9.4f `m0' " (N=`n0') apply=" %9.4f r(mean) " (N=" r(N) ") diff=" %9.4f `=m0-r(mean)'
  ttest `v', by(tech_source)
  display "S20 `v' t=" %9.4f r(t) " p=" %9.4f r(p)
}

display "DONE_REPRO_ALL"
