clear all
set more off

cd "f:/桌面/工商注册数据企业进入退出"

local new_label "滑翔闪清洗（48-23工商注册数据）"

use "工商注册数据1948_2023企业进入退出_省级_年份_小类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_省级_年份_小类行业.dta", replace

use "工商注册数据1948_2023企业进入退出_省级_年份_行业门类.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_省级_年份_行业门类.dta", replace

use "工商注册数据1948_2023企业进入退出_省级_年份_中类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_省级_年份_中类行业.dta", replace

use "工商注册数据1948_2023企业进入退出_省级_行业年份_小类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_省级_行业年份_小类行业.dta", replace

use "工商注册数据1948_2023企业进入退出_省级_行业年份_行业门类.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_省级_行业年份_行业门类.dta", replace

use "工商注册数据1948_2023企业进入退出_省级_行业年份_中类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_省级_行业年份_中类行业.dta", replace

use "工商注册数据1948_2023企业进入退出_市级_年份_小类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_市级_年份_小类行业.dta", replace

use "工商注册数据1948_2023企业进入退出_市级_年份_行业门类.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_市级_年份_行业门类.dta", replace

use "工商注册数据1948_2023企业进入退出_市级_年份_中类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_市级_年份_中类行业.dta", replace

use "工商注册数据1948_2023企业进入退出_市级_行业年份_小类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_市级_行业年份_小类行业.dta", replace

use "工商注册数据1948_2023企业进入退出_市级_行业年份_行业门类.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_市级_行业年份_行业门类.dta", replace

use "工商注册数据1948_2023企业进入退出_市级_行业年份_中类行业.dta", clear
label data "`new_label'"
save "工商注册数据1948_2023企业进入退出_市级_行业年份_中类行业.dta", replace

use "行业编码.dta", clear
label data "`new_label'"
save "行业编码.dta", replace
