# 复现审计归档

对刘青、夏紫莹（2026）《专利技术外购与企业生产率》（《中国工业经济》2026 年第 2 期）公开附件的复现核验，以及一项方法论发现。

## 环境

- Stata SE 15.1，`reghdfe` 6.13.1（10Jan2026），`ivreghdfe`，`esttab`/`estout`
- 论文标注 Stata 18.0；`predict` 的样本外行为跨 Stata 13–18 一致，见 `verify_version_command_invariance.do`
- 本机缺失、相应结果无法复现的命令：`outreg2` `psmatch2` `pstest` `csdid` `eventstudyinteract` `did_imputation` `event_plot` `honestdid` `plausexog` `didplacebo` `coefplot` `ttable3` `sum2docx`

## 数据

数据**不在本仓库内**。它们是刘青、夏紫莹（2026）的原创内容，由《中国工业经济》编辑部随该文公开：

- 论文：刘青, 夏紫莹. 专利技术外购与企业生产率[J]. 中国工业经济, 2026, (2): 100–123.
- 附件下载：https://ciejournal.ajcass.com （该文页面的附件）
- 编辑部要求：使用附件内容须在研究成果中注明引文与附件出处

**复现步骤**

1. 从上述网址下载该文附件，解压得到 `数据/` 目录（13 个 `.dta`，171 MB）
2. 置于本仓库 `./data/`，或用环境变量指向任意位置：

   ```bash
   LIUQY_DATA=/path/to/数据 stata-se -b diagnose_fitted_value_leakage.do
   ```

未提供时脚本在 `cd` 处报错终止，不会静默跑在错误目录。

## 日志脱敏说明

`.log` 文件由 Stata 批处理生成，其中两类本机信息在发布时已替换，不影响任何结果行：

| 原内容 | 替换为 |
|---|---|
| 本机数据目录的绝对路径（`cd` 命令回显） | `$LIUQY_DATA` |
| Stata 许可证序列号与授权名 | `[REDACTED]` |

所有数值结果行（`CHAIN` / `LEAKSTAT` / `YEARSTAT` / `POOLSTAT` / `ERASTAT` / `BOOTSTAT` / `BREAKSTAT` / `BREAKLEAK` 等）未作任何改动，可逐行核对。

## 文件

| 文件 | 作用 |
|---|---|
| `reproduce_all_tables.do` | 逐格对拍原论文表格。运行日志 `reproduce_all_tables_run.log`（46 条结果行，`DONE_REPRO_ALL`） |
| `diagnose_fitted_value_leakage.do` | **核心**：诊断两阶段机制检验的 fitted-value 泄漏。日志 `diagnose_fitted_value_leakage_run.log`（24 条 FULL/INSAMP 对照） |
| `bootstrap_two_stage.do` | 验证修正口径下标准误是否仍被低估（200 reps × 2 机制链）。日志 `bootstrap_run.log`（**注意**：该次运行在 `RD_expense` 段完成前中断，文件仅含 `RD_labor` 段；`RD_expense` 的 bootstrap 结果见下表） |
| `bootstrap_recheck.do` | 复核 `RD_labor` 链 bootstrap 标准误偏大的原因（聚类数、失败次数）。日志 `bootstrap_recheck_run.log` |
| `verify_version_command_invariance.do` | 验证泄漏行为与估计命令无关（`regress` / `xtreg, fe` / `reghdfe`）。日志 `verify_version_run.log` |
| `leak_run.log` | 泄漏观测的规模与选择检验日志 |
| `leakage_results.json` | 12 格（4 链 × 3 种 TFP 口径）结构化结果 |
| `leakage_by_year.do` | 泄漏观测的逐年分布。日志 `leakage_by_year_run.log`（36 行），结果 `leakage_by_year.json` |
| `institutional_break_robustness.do` | 剔除第一阶段完全无观测年份（制度断点）后重跑 4 链 × 3 TFP。日志 `institutional_break_robustness.log`（Stata `-b` 自动生成） |

## 复现结论

精确复现（系数、标准误、样本量逐位一致）：表 1、表 2、表 3、表 4，附表 3、5、8、11、12、13、14、15、16、18、19、20，图 1、图 2。

## 核心发现：两阶段机制检验的样本分歧

`predict, xb` 对所有协变量非缺失的观测生成拟合值，**不要求因变量非缺失**。原论文表 2 因此把第一阶段从未参与估计的观测带入了第二阶段。

**泄漏规模**

| 机制变量 | 第一阶段 N | 全样本 N | 泄漏观测 | 占全样本 | 占第一阶段 |
|---|---|---|---|---|---|
| `RD_expense` | 18,358 | 21,828 | 3,424 | 15.69% | 18.65% |
| `RD_labor` | 12,162 | 21,828 | 9,582 | 43.90% | 78.79% |

**泄漏非随机**（这是点估计漂移的判定条件）

| 机制 | 样本内处理组占比 | 泄漏组处理组占比 | `in_sample` 回归系数 |
|---|---|---|---|
| `RD_expense` | 0.6092 | 0.1381 | 0.1701（se 0.0172） |
| `RD_labor` | 0.6673 | 0.3666 | 0.0903（se 0.0168） |

**泄漏集中在早期年份**（新增）

| 机制 | 2004–2010 泄漏占比 | 2011–2021 泄漏占比 | 整年无第一阶段观测的年份 |
|---|---|---|---|
| `RD_expense` | 63.76% | 3.24% | 2004、2005 |
| `RD_labor` | 97.51% | 30.02% | 2004、2005、2006、2013、2014 |

逐年数据见 `leakage_by_year.json`（18 年 × 2 链 = 36 条）。

**Bootstrap 核实**（200 reps，firm 聚类，seed 20261216）

| 链 | 解析 SE | Bootstrap SE | 比值 | reps | 失败 |
|---|---|---|---|---|---|
| `RD_expense` | 0.2645 | 0.3069 | 1.16 | 200 | 0 |
| `RD_labor` | 0.0683 | 0.2767 | 4.05 | 200 | 0 |

**修正口径后 12/12 格显著性翻转**（第二阶段限定 `e(sample)`）

| 链 | 机制 | 结果变量 | 原口径 b (p) | 修正 b (p) | 收缩 |
|---|---|---|---|---|---|
| L1 | RD_expense | TFP_ACF | 0.7643 (0.0034) | 0.2742 (0.3000) | 64.1% |
| L1 | RD_expense | TFP_LP | 0.7570 (0.0041) | 0.2686 (0.3156) | 64.5% |
| L1 | RD_expense | TFP_OP | 0.7168 (0.0058) | 0.2535 (0.3369) | 64.6% |
| L2 | RD_labor | TFP_ACF | 0.1575 (0.0034) | 0.0366 (0.5922) | 76.8% |
| L2 | RD_labor | TFP_LP | 0.1560 (0.0041) | 0.0322 (0.6422) | 79.4% |
| L2 | RD_labor | TFP_OP | 0.1477 (0.0058) | 0.0348 (0.6114) | 76.4% |
| L3 | RD_expense | TFP_ACF | 0.6469 (0.0094) | 0.1951 (0.4354) | 69.8% |
| L3 | RD_expense | TFP_LP | 0.6230 (0.0133) | 0.1726 (0.4950) | 72.3% |
| L3 | RD_expense | TFP_OP | 0.5727 (0.0211) | 0.1500 (0.5476) | 73.8% |
| L4 | RD_labor | TFP_ACF | 0.1518 (0.0052) | 0.0111 (0.8713) | 92.7% |
| L4 | RD_labor | TFP_LP | 0.1478 (0.0071) | 0.0073 (0.9165) | 95.1% |
| L4 | RD_labor | TFP_OP | 0.1371 (0.0114) | 0.0070 (0.9185) | 94.9% |

收缩幅度 64.1%–95.1%，均值 77.0%。

**两种失效叠加**（bootstrap 200 reps，0 失败，聚类数 2,241）

| 机制链 | 解析 se（企业聚类） | bootstrap se | 比值 |
|---|---|---|---|
| `RD_expense` | 0.2645 | 0.3069 | 1.16× |
| `RD_labor` | 0.0683 | 0.2767 | 4.05× |

样本分歧压低点估计；generated regressor 低估标准误。两者叠加产生原表 2 报告的"显著且量级大"。

**与估计命令和 Stata 版本无关**

| 命令 | 估计样本 N | 泄漏观测 | 加 `if e(sample)` 后 |
|---|---|---|---|
| `regress` | 18,404 | 3,424 | 0 |
| `xtreg, fe` | 18,404 | 3,424 | 0 |
| `reghdfe` | 18,358 | 3,424 | 0 |

Stata `[R] predict` 手册第 6 条在 13/14/15/16/18 五个版本逐字一致："predict calculates the requested statistic for all possible observations, whether they were used in fitting the model or not."

## 原 do 文件的工程缺陷（次要）

1. `global OUTPATH` 从未定义，附表 5/6/15 的 `esttab using "${OUTPATH}附表5.csv"` 依赖它；未定义宏展开为空串，文件静默写到当前目录。
2. 附表 11 最后一列 `sortvar` 引用 `licensedom_own`、`lnLicen_before85`，两者不在 `数据.dta` 中。
3. 附表 4 代码段标题误写为"附表3"（原程序第 142 行），输出文件名却是 `附表4.xls`。
4. 附表 9/10 只跑 2004 与 2021 两年，其余年份论文注明"留存备索"。

## 引用要求

使用该数据或程序须注明引文与附件出处（编辑部说明）。本目录的分析仅供复现核验与方法论研究。

## 已知边界

- 本审计用 Stata 15.1，论文标注 18.0。`predict` 行为已证跨版本一致，但未在 18.0 环境实机复跑。
- 泄漏本身不必然使估计有偏；仅当泄漏组与样本内组系统性不同（已检验：本例是）时点估计才漂移。
- 未验证 `RD_expense`/`RD_labor` 的缺失机制是否随机（论文未提供缺失原因信息）。

## 许可

本目录中的脚本与结果文件以 MIT 许可发布（见 `LICENSE`）。原始数据与原论文程序不在此许可范围内，版权归原作者与《中国工业经济》编辑部所有。
