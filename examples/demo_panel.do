* 面板 demo：验证 FE 覆盖 + 全旋钮拓展仍成立
clear all
set more off
capture log close
* 找 oneclickplus.ado：当前目录、上一级、上两级都试一遍
local here : pwd
adopath + "`here'"
local up1 = substr("`here'", 1, strrpos("`here'", "\")-1)
if "`up1'" != "" adopath + "`up1'"
local up2 = substr("`up1'", 1, strrpos("`up1'", "\")-1)
if "`up2'" != "" adopath + "`up2'"
capture which oneclickplus
if _rc {
    di as err "找不到 oneclickplus.ado。请保持仓库目录结构，或把 ado 复制到 do 文件所在目录。"
    exit 111
}
log using "demo_panel.log", text replace

* 造面板数据
sysuse auto, clear
gen int id = _n
expand 4
bysort id: gen int year = 2019 + _n
set seed 42
gen double y = price/1000 + 0.4*mpg + 0.2*headroom + 0.1*year + runiform()
gen double x = mpg
gen double c1 = headroom
gen double c2 = trunk
gen double c3 = weight/1000
xtset id year
order id year y x c1 c2 c3

local Y y
local X x
local CORE_CTRL c1 c2 c3
local PW 0.05

* adopath 已在开头设置

di _n "===== A) 个体FE + 全旋钮：验证覆盖原版FE能力并拓展 ====="
timer clear 1
timer on 1
oneclickplus `Y' `CORE_CTRL', core(`X') p(`PW') ///
    fe(individual) feid(id) transform(basic) winsor(5) cluster(year)
timer off 1
timer list 1
local best_p `r(best_p)'
local best_t `r(best_t)'
local best_sub `r(best_subset)'

di _n "===== B) 引擎报告的最优规格 ====="
di as txt "变换: y=`r(best_ytr)' x=`r(best_xtr)'  缩尾: `r(best_ws)'"
di as txt "控制变量: `best_sub'"
di as txt "t=`best_t'  p=`best_p'"
di as txt "（完整可复制代码见 deliver.do 生成的 best_spec.do）"

log close
exit
