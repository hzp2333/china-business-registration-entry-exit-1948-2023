version 15.1
clear all
set more off

* 基于合并后的企业注册数据，输出一张总表：
* 同时包含
* 1. 地区-年份层面的进入退出数和率
* 2. 地区-行业门类-年份层面的进入退出数和率
* 3. 省级和市级两种地区层级

local data_file    "F:/数据合集/工商数据/简洁数据/merged_1948_2023.dta"
local out_dir      "F:/数据合集/工商数据/简洁数据"

local province_var "省份"
local city_var     "城市"
local year_var     "成立年份"
local industry_var "行业门类"
local enter_var    "enter"

use "`data_file'", clear

keep `province_var' `city_var' `year_var' `industry_var' `enter_var'
drop if missing(`province_var') | missing(`year_var') | missing(`enter_var')

* 进入和退出标记。
gen entry_count = (`enter_var' == 1)
gen exit_count  = (`enter_var' == -1)

tempfile city_year province_year city_year_industry province_year_industry all_result

* 一、市级：地区-年份
preserve
drop if missing(`city_var')
collapse (sum) enter_sum=`enter_var' ///
         (sum) entry_count=entry_count ///
         (sum) exit_count=exit_count ///
         (count) firm_total=`enter_var', by(`province_var' `city_var' `year_var')

gen entry_rate = entry_count / firm_total
gen exit_rate  = exit_count  / firm_total
gen net_rate   = enter_sum   / firm_total
gen 地区层级 = "市级"
gen 统计口径 = "地区-年份"
gen 地区名称 = `city_var'
gen `industry_var' = ""

order 统计口径 地区层级 地区名称 `province_var' `city_var' `industry_var' `year_var' ///
      enter_sum entry_count exit_count firm_total entry_rate exit_rate net_rate

save `city_year', replace
restore

* 二、省级：地区-年份
preserve
collapse (sum) enter_sum=`enter_var' ///
         (sum) entry_count=entry_count ///
         (sum) exit_count=exit_count ///
         (count) firm_total=`enter_var', by(`province_var' `year_var')

gen entry_rate = entry_count / firm_total
gen exit_rate  = exit_count  / firm_total
gen net_rate   = enter_sum   / firm_total
gen 地区层级 = "省级"
gen 统计口径 = "地区-年份"
gen 地区名称 = `province_var'
gen `city_var' = ""
gen `industry_var' = ""

order 统计口径 地区层级 地区名称 `province_var' `city_var' `industry_var' `year_var' ///
      enter_sum entry_count exit_count firm_total entry_rate exit_rate net_rate

save `province_year', replace
restore

* 三、市级：地区-行业门类-年份
preserve
drop if missing(`city_var') | missing(`industry_var')
collapse (sum) enter_sum=`enter_var' ///
         (sum) entry_count=entry_count ///
         (sum) exit_count=exit_count ///
         (count) firm_total=`enter_var', by(`province_var' `city_var' `industry_var' `year_var')

gen entry_rate = entry_count / firm_total
gen exit_rate  = exit_count  / firm_total
gen net_rate   = enter_sum   / firm_total
gen 地区层级 = "市级"
gen 统计口径 = "地区-行业门类-年份"
gen 地区名称 = `city_var'

order 统计口径 地区层级 地区名称 `province_var' `city_var' `industry_var' `year_var' ///
      enter_sum entry_count exit_count firm_total entry_rate exit_rate net_rate

save `city_year_industry', replace
restore

* 四、省级：地区-行业门类-年份
preserve
drop if missing(`industry_var')
collapse (sum) enter_sum=`enter_var' ///
         (sum) entry_count=entry_count ///
         (sum) exit_count=exit_count ///
         (count) firm_total=`enter_var', by(`province_var' `industry_var' `year_var')

gen entry_rate = entry_count / firm_total
gen exit_rate  = exit_count  / firm_total
gen net_rate   = enter_sum   / firm_total
gen 地区层级 = "省级"
gen 统计口径 = "地区-行业门类-年份"
gen 地区名称 = `province_var'
gen `city_var' = ""

order 统计口径 地区层级 地区名称 `province_var' `city_var' `industry_var' `year_var' ///
      enter_sum entry_count exit_count firm_total entry_rate exit_rate net_rate

save `province_year_industry', replace
restore

* 合并成一张总表。
use `city_year', clear
append using `province_year'
append using `city_year_industry'
append using `province_year_industry'

sort 统计口径 地区层级 `province_var' `city_var' `industry_var' `year_var'

label variable 统计口径        "统计口径"
label variable 地区层级        "地区层级"
label variable 地区名称        "地区名称"
label variable `province_var'  "省份"
label variable `city_var'      "城市"
label variable `industry_var'  "行业门类"
label variable `year_var'      "成立年份"
label variable enter_sum       "enter 加总值"
label variable entry_count     "进入企业数"
label variable exit_count      "退出企业数"
label variable firm_total      "样本企业总数"
label variable entry_rate      "进入率"
label variable exit_rate       "退出率"
label variable net_rate        "净进入率"


label data "工商注册数据合并样本（1948-2023）处理人黄展鹏"

save "`out_dir'工商注册数据1948_2023企业进入退出.dta", replace
export delimited using "`out_dir'/all_enter_exit_indicators.csv", replace


