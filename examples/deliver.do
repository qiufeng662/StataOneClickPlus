* ============================================================
*  deliver.do — 改参数块，运行，得到最优规格和可复现代码
*  支持：变换 / 缩尾 / 加权 / 聚类 / 单尾 / 个体FE / 时间FE / 双向FE
* ============================================================
clear all
set more off
* 找 oneclickplus.ado：当前目录、上一级、上两级都试一遍
local here : pwd
adopath + "`here'"
local up1 = substr("`here'", 1, strrpos("`here'", "\")-1)
if "`up1'" != "" adopath + "`up1'"
local up2 = substr("`up1'", 1, strrpos("`up1'", "\")-1)
if "`up2'" != "" adopath + "`up2'"
capture which oneclickplus
if _rc {
    di as err "找不到 oneclickplus.ado。请保持仓库目录结构，把 oneclickplus.ado 和 examples 放在同一层，或把 ado 复制到 do 文件所在目录。"
    exit 111
}

* ================= 用户只需改这里 =================
sysuse auto, clear                          /* 你的数据：use "你的数据.dta", clear */
local Y   price                             /* 因变量 */
local X   mpg                               /* 核心解释变量 */
local CTRL headroom trunk weight            /* 候选控制变量 */
local PW  0.05                              /* 目标显著性 */
local WINSOR 5                              /* 缩尾 5/1，不要就留空 */
local TRANSFORM basic                       /* none/basic/all */
local TAIL two                              /* two/one */
local FE none                               /* none/individual/time/both */
local FEID ""                               /* 个体ID变量（FE=individual/both时填） */
local FETID ""                              /* 时间ID变量（FE=time/both时填） */
local CLUSTER ""                            /* 聚类变量，如 id；不要就留空 */
local WEIGHT ""                             /* 权重变量（aw），不要就留空 */
* ================================================

* 组装选项
local opts transform(`TRANSFORM') p(`PW') tail(`TAIL')
if "`WINSOR'" != "" local opts `opts' winsor(`WINSOR')
if "`CLUSTER'" != "" local opts `opts' cluster(`CLUSTER')
if "`WEIGHT'" != "" local opts `opts' aw(`WEIGHT')
if "`FE'" != "none" {
    local opts `opts' fe(`FE')
    if "`FEID'" != "" local opts `opts' feid(`FEID')
    if "`FETID'" != "" local opts `opts' fetid(`FETID')
}

di _n "===== 搜索全部规格 ====="
timer clear 1
timer on 1
oneclickplus `Y' `CTRL', core(`X') `opts'
timer off 1
timer list 1

local best_sub  `r(best_subset)'
local best_ytr  `r(best_ytr)'
local best_xtr  `r(best_xtr)'
local best_ws   `r(best_ws)'
local best_p    `r(best_p)'
local best_t    `r(best_t)'

di _n "===== 挑出的最优规格 ====="
di as txt "变换: y=`best_ytr' x=`best_xtr'  缩尾:`best_ws'  FE:`FE'  聚类:`CLUSTER'"
di as txt "控制变量: `best_sub'"
di as txt "t = `best_t'   p = `best_p'"

* ------- 生成完整可复制 do -------
capture file close fh
file open fh using "best_spec.do", write replace
file write fh "* oneclickplus 挑出的最优规格（完整可复制）" _n
file write fh "clear all" _n
file write fh "sysuse auto, clear" _n
file write fh "local Y `Y'" _n
file write fh "local X `X'" _n
file write fh "local C `best_sub'" _n

* 缩尾切点（数值写死，保证可复制）
if "`best_ws'" != "raw" {
    local wpl 5
    if "`best_ws'" == "w1" local wpl 1
    local wph = `=100-`wpl''
    quietly _pctile `Y', p(`wpl' `wph')
    local loYv = r(r1)
    local hiYv = r(r2)
    quietly _pctile `X', p(`wpl' `wph')
    local loXv = r(r1)
    local hiXv = r(r2)
    file write fh "* winsor `wpl'%" _n
    file write fh "replace `Y' = `loYv' if `Y' < `loYv'" _n
    file write fh "replace `Y' = `hiYv' if `Y' > `hiYv'" _n
    file write fh "replace `X' = `loXv' if `X' < `loXv'" _n
    file write fh "replace `X' = `hiXv' if `X' > `hiXv'" _n
}
* 变换变量（与引擎一致：减最小值+1）
if "`best_ytr'" != "raw" {
    quietly summ `Y', meanonly
    local ymin = r(min)
    file write fh "summ `Y', meanonly" _n
    if "`best_ytr'" == "ln" file write fh "gen yc = ln(`Y' - r(min) + 1)" _n
    if "`best_ytr'" == "asinh" file write fh "gen yc = ln(`Y' + sqrt(`Y'^2 + 1))" _n
    if "`best_ytr'" == "sqrt" file write fh "gen yc = sqrt(`Y' - r(min))" _n
    if "`best_ytr'" == "inv" file write fh "gen yc = 1/(`Y' - r(min) + 1)" _n
}
else {
    file write fh "gen yc = `Y'" _n
}
if "`best_xtr'" != "raw" {
    quietly summ `X', meanonly
    local xmin = r(min)
    file write fh "summ `X', meanonly" _n
    if "`best_xtr'" == "ln" file write fh "gen xc = ln(`X' - r(min) + 1)" _n
    if "`best_xtr'" == "asinh" file write fh "gen xc = ln(`X' + sqrt(`X'^2 + 1))" _n
    if "`best_xtr'" == "sqrt" file write fh "gen xc = sqrt(`X' - r(min))" _n
    if "`best_xtr'" == "inv" file write fh "gen xc = 1/(`X' - r(min) + 1)" _n
}
else {
    file write fh "gen xc = `X'" _n
}
* 回归命令
local regcmd "regress yc xc `best_sub'"
if "`FE'" == "individual" local regcmd "xtreg yc xc `best_sub', fe"
if "`FE'" == "both" local regcmd "xtreg yc xc `best_sub', fe"
if "`CLUSTER'" != "" local regcmd "`regcmd' vce(cluster `CLUSTER')"
if "`WEIGHT'" != "" local regcmd "`regcmd' [aw=`WEIGHT']"
file write fh "`regcmd'" _n
file close fh
di as txt "完整可复制代码 -> best_spec.do"

exit
