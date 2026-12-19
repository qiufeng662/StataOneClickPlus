* oneclickplus 挑出的最优规格（完整可复制）
clear all
sysuse auto, clear
local Y price
local X mpg
local C headroom
* winsor 5%
replace price = 3748 if price < 3748
replace price = 13466 if price > 13466
replace mpg = 14 if mpg < 14
replace mpg = 34 if mpg > 34
summ price, meanonly
gen yc = ln(price + sqrt(price^2 + 1))
summ mpg, meanonly
gen xc = ln(mpg - r(min) + 1)
regress yc xc headroom
