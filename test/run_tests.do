* ============================================================
*  run_tests.do — oneclickplus 自动化回归测试
*  每次改动 ado 后运行：do test/run_tests.do
*  全部 PASS 才算通过。不写真实绝对路径。
* ============================================================
clear all
set more off
capture log close
local here : pwd
local root = substr("`here'", 1, strrpos("`here'", "\")-1)
adopath + "`root'"
log using "test_results.log", text replace

local pass 0
local fail 0

program define chk
    args name rc expect
    local rcval = `rc'
    if `rcval' == `expect' {
        di as txt "PASS: `name' (rc=`rcval')"
    }
    else {
        di as err "FAIL: `name' (rc=`rcval', expected `expect')"
    }
end

* ---- T1 基础 + 精度 ----
clear
set obs 200
set seed 11
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
gen c2 = runiform()
quietly reg y d c1 c2
local t0 = _b[d]/_se[d]
capture noisily oneclickplus y c1 c2, core(d)
local rc = _rc
chk "T1 basic" `rc' 0
use subset.dta, clear
keep if strpos(subset,"c1")>0 & strpos(subset,"c2")>0
local diff = abs(t[1]-`t0')
if `diff' < 1e-10 di as txt "PASS: T1 precision (diff=`diff')"
else di as err "FAIL: T1 precision (diff=`diff')"

* ---- T2 transform(basic) 多轮换变量 ----
clear
set obs 200
set seed 12
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
capture noisily oneclickplus y c1, core(d) transform(basic)
local rc = _rc
chk "T2 multi-transform" `rc' 0

* ---- T3 transform(all) 含负值 ----
clear
set obs 200
set seed 13
gen y = rnormal()
gen d = rnormal()
gen c1 = runiform()
capture noisily oneclickplus y c1, core(d) transform(all)
local rc = _rc
chk "T3 transform all negative" `rc' 0

* ---- T4 winsor + transform 组合 ----
clear
set obs 200
set seed 14
gen y = rnormal(10,2)
gen d = rnormal(5,1)
gen c1 = runiform()
capture noisily oneclickplus y c1, core(d) winsor(5) transform(basic)
local rc = _rc
chk "T4 winsor+transform" `rc' 0

* ---- T5 缺失值：core / ctrl / cluster / aw ----
clear
set obs 200
set seed 15
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
gen c2 = runiform()
gen w = runiform()+0.5
gen cl = mod(_n,10)
replace d = . in 1/5
replace c1 = . in 6/10
replace w  = . in 11/15
replace cl = . in 16/20
quietly reg y d c1 c2 [aw=w], vce(cluster cl)
local n0 = e(N)
capture noisily oneclickplus y c1 c2, core(d) aw(w) cluster(cl)
local rc = _rc
chk "T5 missing values" `rc' 0
use subset.dta, clear
if N[1] == `n0' di as txt "PASS: T5 sample size (N=`n0')"
else di as err "FAIL: T5 sample size (N=" N[1] ", expect `n0')"

* ---- T6 权重为 0 ----
clear
set obs 100
set seed 16
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
gen w = runiform()
replace w = 0 in 1/5
quietly reg y d c1 [aw=w]
local n0 = e(N)
capture noisily oneclickplus y c1, core(d) aw(w)
use subset.dta, clear
if N[1] == `n0' di as txt "PASS: T6 zero weight (N=`n0')"
else di as err "FAIL: T6 zero weight"

* ---- T7 单聚类报错 ----
clear
set obs 100
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
gen cl = 1
capture noisily oneclickplus y c1, core(d) cluster(cl)
local rc = _rc
chk "T7 single cluster rejects" `rc' 198

* ---- T8 长变量名 32 字符 ----
clear
set obs 100
gen y = runiform()
gen d = runiform()
local LC "aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa"
gen `LC' = runiform()
gen c2 = runiform()
capture noisily oneclickplus y `LC' c2, core(d)
local rc = _rc
chk "T8 long varname" `rc' 0

* ---- T9 always() 多个必控 + 精度 ----
clear
set obs 200
set seed 19
gen y = runiform()
gen d = runiform()
gen size = runiform()
gen lev = runiform()
gen c1 = runiform()
gen c2 = runiform()
quietly reg y d size lev c1 c2
local t0 = _b[d]/_se[d]
capture noisily oneclickplus y c1 c2, core(d) always(size lev)
local rc = _rc
chk "T9 always()" `rc' 0
use subset.dta, clear
keep if strpos(subset,"c1")>0 & strpos(subset,"c2")>0
if abs(t[1]-`t0') < 1e-10 di as txt "PASS: T9 always precision"
else di as err "FAIL: T9 always precision"

* ---- T10 direction() ----
clear
set obs 200
set seed 20
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
replace y = 2*d + runiform()
capture noisily oneclickplus y c1, core(d) direction(positive) tail(one)
local rc = _rc
chk "T10 direction()" `rc' 0
use subset.dta, clear
quietly count if positive==0
if r(N)==0 di as txt "PASS: T10 no negative rows"
else di as err "FAIL: T10 negative rows=" r(N)

* ---- T11 always 与 core 冲突 ----
clear
set obs 100
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
capture noisily oneclickplus y c1, core(d) always(d)
local rc = _rc
chk "T11 always=core rejects" `rc' 198

* ---- T12 大样本 N>32740 (long) ----
clear
set obs 40000
set seed 22
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
capture noisily oneclickplus y c1, core(d)
local rc = _rc
chk "T12 large N" `rc' 0
use subset.dta, clear
if N[1]==40000 di as txt "PASS: T12 N stored as long"
else di as err "FAIL: T12 N=" N[1]

* ---- T13 聚类 p 值 t(G-1) 口径 ----
clear
set obs 20
gen cl = _n
expand 5
set seed 23
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
quietly reg y d c1, vce(cluster cl)
local p0 = 2*ttail(e(df_r), abs(_b[d]/_se[d]))
capture noisily oneclickplus y c1, core(d) cluster(cl)
use subset.dta, clear
keep if strpos(subset,"c1")>0
if abs(pval[1]-`p0') < 1e-10 di as txt "PASS: T13 cluster p uses t(G-1)"
else di as err "FAIL: T13 cluster p"

* ---- T14 FE + cluster + winsor + transform + always 全组合 ----
clear
set obs 100
gen id = _n
expand 3
bysort id: gen year = _n
set seed 24
gen y2 = runiform()
gen d2 = runiform()
gen wv = runiform()+0.5
gen sz = runiform()
gen c1b = runiform()
capture noisily oneclickplus y2 c1b, core(d2) always(sz) fe(both) feid(id) fetid(year) cluster(year) aw(wv) winsor(1) transform(basic)
local rc = _rc
chk "T14 full combo" `rc' 0

* ---- T15 副作用：用户数据不被改 ----
clear
set obs 100
set seed 25
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
gen marker = 999
capture noisily oneclickplus y c1, core(d)
local n_after = _N
capture confirm variable marker
local m_rc = _rc
capture confirm variable _ocp_const
local o_rc = _rc
if `n_after'==100 & `m_rc'==0 & `o_rc'==111 {
    di as txt "PASS: T15 no side effects"
}
else {
    di as err "FAIL: T15 side effects (N=`n_after' marker=`m_rc' _ocp=`o_rc')"
}

* ---- T16 if 条件 ----
sysuse auto, clear
capture noisily oneclickplus price headroom trunk if foreign==0, core(mpg)
local rc = _rc
chk "T16 if condition" `rc' 0

* ---- T17 空 if ----
clear
set obs 100
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
gen flag = 0
capture noisily oneclickplus y c1 if flag==1, core(d)
local rc = _rc
chk "T17 empty if" `rc' 0
use subset.dta, clear
if _N==0 di as txt "PASS: T17 empty result"
else di as err "FAIL: T17 nonempty result"

* ---- T18 无控制变量 ----
clear
set obs 100
gen y = runiform()
gen d = runiform()
capture noisily oneclickplus y, core(d)
local rc = _rc
chk "T18 no controls" `rc' 0

* ---- T19 save() 与 r() 返回值 ----
clear
set obs 100
set seed 99
gen y = runiform()
gen d = runiform()
gen c1 = runiform()
capture noisily oneclickplus y c1, core(d) save("ocp_test_out.dta")
local rc = _rc
chk "T19 save()" `rc' 0
capture confirm file "ocp_test_out.dta"
if _rc == 0 & r(best_b) != . & r(best_se) != . {
    di as txt "PASS: T19 save file and r() values"
}
else {
    di as err "FAIL: T19 save file or r() values"
}
capture erase "ocp_test_out.dta"

di ""
di "=== TEST SUITE DONE ==="
log close
exit
