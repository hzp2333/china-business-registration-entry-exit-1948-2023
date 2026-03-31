version 15.1
clear all
set more off

****************************************************
* 路径设置
****************************************************
local root "F:/数据合集/工商数据"
local raw_dir "`root'/数据"
local clean_dir "`root'/简洁数据"
local final_dir "`root'/结果"

****************************************************
* 行业层级选择（只改这里）
* 可选：空值 / menlei / zhonglei / xiaolei
****************************************************
local industry_level "xiaolei"

****************************************************
* 自动匹配行业变量
****************************************************
local industry_var ""
local industry_code_var ""
local industry_label ""
local output_suffix "noindustry"
local industry_keep_vars ""

if "`industry_level'" == "menlei" {
    local industry_var "行业门类"
    local industry_code_var "行业门类代码"
    local industry_label "行业门类"
    local output_suffix "menlei"
    local industry_keep_vars "`industry_var' `industry_code_var'"
}
else if "`industry_level'" == "zhonglei" {
    local industry_var "行业中类"
    local industry_code_var "行业中类代码"
    local industry_label "行业中类"
    local output_suffix "zhonglei"
    local industry_keep_vars "`industry_var' `industry_code_var'"
}
else if "`industry_level'" == "xiaolei" {
    local industry_var "行业小类"
    local industry_code_var "行业小类代码"
    local industry_label "行业小类"
    local output_suffix "xiaolei"
    local industry_keep_vars "`industry_var' `industry_code_var'"
}

****************************************************
* 一、逐年清洗（1948–2021）
****************************************************
forvalues y = 1948/2021 {

    use "`raw_dir'/`y'.dta", clear

    keep if 统一社会信用代码 != ""
    keep if strpos(企业名称, "公司") > 0
    drop if 企业名称 ==""

    gen enter = 1
    replace enter = -1 if (strpos(经营状态, "销") > 0  | strpos(经营状态, "歇") > 0 | strpos(经营状态, "出") > 0)

    keep 企业名称 `industry_keep_vars' 省份 城市 统一社会信用代码 ///
         人员规模 参保人数 注册资本 实缴资本 公司规模 成立年份 enter 核准日期 成立日期

    replace 成立年份 = `y' if 成立年份 == .

    local varlist 企业名称 `industry_keep_vars' 省份 城市 统一社会信用代码 ///
                  人员规模 参保人数 注册资本 实缴资本 公司规模 成立年份 核准日期 成立日期

    foreach var of local varlist {
        gen flag_`var' = cond(missing(`var'), 0, 1)
    }

    egen non_missing = rowtotal(flag*)
    bysort 统一社会信用代码 (non_missing): gen keep = (_n == _N)
    drop flag* non_missing
    drop if !keep
    drop keep

    rename 企业名称 biddername
    replace biddername = subinstr(biddername,"有限责任公司","有限公司",.)
    replace biddername = regexr(biddername, "\(牵头人\)", "")
    replace biddername = regexr(biddername, "（牵头人）", "")
    replace biddername = regexr(biddername, "牵头人）", "")
    replace biddername = regexr(biddername, "（牵头人", "")
    replace biddername = regexr(biddername, "牵头人：", "")
    replace biddername = regexr(biddername, "牵头单位：", "")
    drop if biddername =="/"

    gen biddername_key = ""
    replace biddername_key = ustrregexs(1) if ustrregexm(biddername, "(.*?公司)")
    replace biddername_key = biddername if biddername_key==""
    gen biddername_key2 = substr(biddername_key,1,85)
    drop biddername_key
    rename biddername_key2 biddername_key

    local varlist biddername_key `industry_keep_vars' 省份 城市 统一社会信用代码 ///
                  人员规模 参保人数 注册资本 实缴资本 公司规模 成立年份 核准日期 成立日期

    foreach var of local varlist {
        gen flag_`var' = cond(missing(`var'), 0, 1)
    }

    egen non_missing = rowtotal(flag*)
    bysort biddername_key (non_missing): gen keep = (_n == _N)
    drop flag* non_missing
    drop if !keep
    drop keep

    local vars "人员规模 公司规模"
    foreach v of local vars {
        gen `v'_num = regexs(1) if regexm(`v', "([0-9,]+(\.[0-9]+)?)")
        destring `v'_num, replace ignore(",")
        drop `v'
        rename `v'_num `v'
    }

    replace 公司规模 = 人员规模 if 公司规模 == . & 人员规模 !=.
    destring 参保人数 注册资本 实缴资本 , replace force
    replace 实缴资本 = 注册资本 if 实缴资本 == . & 注册资本 !=.

    drop biddername 注册资本 统一社会信用代码 人员规模

    save "`clean_dir'/`y'.dta", replace
}

****************************************************
* 二、逐年清洗（2022–2023）
****************************************************
forvalues y = 2022/2023 {

    use "`raw_dir'/`y'.dta", clear

    keep if 统一社会信用代码 != ""
    keep if strpos(企业名称, "公司") > 0
    drop if 企业名称 ==""

    gen enter = 1
    replace enter = -1 if (strpos(经营状态, "销") > 0  | strpos(经营状态, "歇") > 0 | strpos(经营状态, "出") > 0)

    keep 企业名称 `industry_keep_vars' 省份 城市 统一社会信用代码 ///
         参保人数 注册资本 实缴资本 公司规模 成立年份 enter 核准日期 成立日期

    replace 成立年份 = `y' if 成立年份 == .

    local varlist 企业名称 `industry_keep_vars' 省份 城市 统一社会信用代码 ///
                  参保人数 注册资本 实缴资本 公司规模 成立年份 核准日期 成立日期

    foreach var of local varlist {
        gen flag_`var' = cond(missing(`var'), 0, 1)
    }

    egen non_missing = rowtotal(flag*)
    bysort 统一社会信用代码 (non_missing): gen keep = (_n == _N)
    drop flag* non_missing
    drop if !keep
    drop keep

    rename 企业名称 biddername
    replace biddername = subinstr(biddername,"有限责任公司","有限公司",.)
    replace biddername = regexr(biddername, "\(牵头人\)", "")
    replace biddername = regexr(biddername, "（牵头人）", "")
    replace biddername = regexr(biddername, "牵头人）", "")
    replace biddername = regexr(biddername, "（牵头人", "")
    replace biddername = regexr(biddername, "牵头人：", "")
    replace biddername = regexr(biddername, "牵头单位：", "")
    drop if biddername =="/"

    gen biddername_key = ""
    replace biddername_key = ustrregexs(1) if ustrregexm(biddername, "(.*?公司)")
    replace biddername_key = biddername if biddername_key==""
    gen biddername_key2 = substr(biddername_key,1,85)
    drop biddername_key
    rename biddername_key2 biddername_key

    local varlist biddername_key `industry_keep_vars' 省份 城市 统一社会信用代码 ///
                  参保人数 注册资本 实缴资本 公司规模 成立年份 核准日期 成立日期

    foreach var of local varlist {
        gen flag_`var' = cond(missing(`var'), 0, 1)
    }

    egen non_missing = rowtotal(flag*)
    bysort biddername_key (non_missing): gen keep = (_n == _N)
    drop flag* non_missing
    drop if !keep
    drop keep

    gen 公司规模_num = regexs(1) if regexm(公司规模, "([0-9,]+(\.[0-9]+)?)")
    destring 公司规模_num, replace ignore(",")
    drop 公司规模
    rename 公司规模_num 公司规模

    destring 参保人数 注册资本 实缴资本 , replace force
    replace 实缴资本 = 注册资本 if 实缴资本 == . & 注册资本 !=.

    drop biddername 注册资本 统一社会信用代码

    save "`clean_dir'/`y'.dta", replace
}

****************************************************
* 三、合并
****************************************************
use "`clean_dir'/1948.dta", clear
save "`clean_dir'/工商append.dta", replace

forvalues y = 1949/2023 {
    append using "`clean_dir'/`y'.dta"

    replace 成立日期 = mdy(1,1,成立年份) if missing(成立日期) & !missing(成立年份)
    format 成立日期 %td

    local varlist 实缴资本 `industry_keep_vars' 省份 城市 参保人数 ///
                  成立年份 biddername_key 公司规模 核准日期 成立日期

    foreach var of local varlist {
        gen flag_`var' = cond(missing(`var'), 0, 1)
    }

    egen non_missing = rowtotal(flag*)
    bysort biddername_key (non_missing): gen keep = (_n == _N)

    drop flag* non_missing
    drop if !keep
    drop keep
}

save "`clean_dir'/merged_1948_2023.dta", replace

****************************************************
* 四、指标计算
****************************************************
use "`clean_dir'/merged_1948_2023.dta", clear

gen year = year(核准日期)

if "`industry_level'" != "" {
    keep 省份 城市 year `industry_var' `industry_code_var' enter
}
else {
    keep 省份 城市 year enter
    gen 行业名称 = ""
    gen 行业代码 = ""
}
drop if missing(省份) | missing(year) | missing(enter)

if "`industry_level'" != "" {
    gen 行业名称 = `industry_var'
    gen 行业代码 = `industry_code_var'
}

label variable 行业名称 "行业名称"
label variable 行业代码 "行业代码"

gen entry_count = (enter == 1)
gen exit_count  = (enter == -1)

tempfile city_year province_year city_year_industry province_year_industry

* 市级-年份
preserve
drop if missing(城市)
collapse (sum) enter_sum=enter (sum) entry_count (sum) exit_count ///
         (count) firm_total=enter, by(省份 城市 year)

gen entry_rate = entry_count / firm_total
gen exit_rate  = exit_count  / firm_total
gen net_rate   = enter_sum   / firm_total
gen 地区层级 = "市级"
gen 统计口径 = "地区-年份"
gen 地区名称 = 城市
gen 行业名称 = ""
gen 行业代码 = ""

save `city_year', replace
restore

* 省级-年份
preserve
collapse (sum) enter_sum=enter (sum) entry_count (sum) exit_count ///
         (count) firm_total=enter, by(省份 year)

gen entry_rate = entry_count / firm_total
gen exit_rate  = exit_count  / firm_total
gen net_rate   = enter_sum   / firm_total
gen 地区层级 = "省级"
gen 统计口径 = "地区-年份"
gen 地区名称 = 省份
gen 城市 = ""
gen 行业名称 = ""
gen 行业代码 = ""

save `province_year', replace
restore

if "`industry_level'" != "" {
    * 市级-行业-年份
    preserve
    drop if missing(城市) | missing(行业名称)
    collapse (sum) enter_sum=enter (sum) entry_count (sum) exit_count ///
             (count) firm_total=enter, by(省份 城市 行业名称 行业代码 year)

    gen entry_rate = entry_count / firm_total
    gen exit_rate  = exit_count  / firm_total
    gen net_rate   = enter_sum   / firm_total
    gen 地区层级 = "市级"
    gen 统计口径 = "地区-行业-年份"
    gen 地区名称 = 城市

    save `city_year_industry', replace
    restore

    * 省级-行业-年份
    preserve
    drop if missing(行业名称)
    collapse (sum) enter_sum=enter (sum) entry_count (sum) exit_count ///
             (count) firm_total=enter, by(省份 行业名称 行业代码 year)

    gen entry_rate = entry_count / firm_total
    gen exit_rate  = exit_count  / firm_total
    gen net_rate   = enter_sum   / firm_total
    gen 地区层级 = "省级"
    gen 统计口径 = "地区-行业-年份"
    gen 地区名称 = 省份
    gen 城市 = ""

    save `province_year_industry', replace
    restore
}

* 合并输出
use `city_year', clear
append using `province_year'
if "`industry_level'" != "" {
    append using `city_year_industry'
    append using `province_year_industry'
}

sort 统计口径 地区层级 省份 城市 行业名称 行业代码 year

label variable 行业名称 "`industry_label'"
label variable 行业代码 "`industry_label'代码"

save "`final_dir'/工商注册数据1948_2023企业进入退出_`output_suffix'.dta", replace
export delimited using "`final_dir'/all_enter_exit_indicators_`output_suffix'.csv", replace
