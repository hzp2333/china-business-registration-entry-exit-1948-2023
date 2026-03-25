***********************
*只保留公司类型样本
*唯一性以公司名字为标准
***********************
* 循环年份：1948–2023
forvalues y = 1948/2021 {

    use "F:/数据合集/工商数据/数据/`y'.dta", clear

    * 保留有统一社会信用代码的企业
    keep if 统一社会信用代码 != ""
	keep if strpos(企业名称, "公司") > 0 
	drop  if 企业名称 ==""
    * 若注册资本缺失，用实缴资本替代
     gen enter = 1
	 replace enter = -1 if (strpos(经营状态, "销") > 0  | strpos(经营状态, "歇") > 0 | strpos(经营状态, "出") > 0  )
    * 只保留需要的变量
    keep 企业名称 行业门类 行业门类代码 省份 城市   统一社会信用代码  人员规模 参保人数 注册资本 实缴资本 公司规模 成立年份 经营状态
    * 若成立年份缺失，设为文件对应年份
    replace 成立年份 = `y' if 成立年份 == .
	local varlist 企业名称 行业门类 行业门类代码 省份 城市   统一社会信用代码  人员规模 参保人数 注册资本 实缴资本 公司规模 成立年份
     foreach var of local varlist {  
         gen flag_`var' = cond(missing(`var'), 0, 1)  
     }  
     egen non_missing = rowtotal(flag*)  
     bysort 统一社会信用代码 (non_missing): gen keep = (_n == _N)   
     capture drop flag*  
     drop if !keep    
     drop non_missing keep 

	rename 企业名称 biddername
    replace biddername = subinstr(biddername,"有限责任公司","有限公司",.)
	replace biddername = regexr(biddername, "\(牵头人\)", "")
	* 替换中文括号 （牵头人）
	replace biddername = regexr(biddername, "（牵头人）", "")
	replace biddername = regexr(biddername, "牵头人）", "")
	replace biddername = regexr(biddername, "（牵头人", "")
	drop if biddername =="/"
	replace biddername = regexr(biddername, "牵头人：", "")
	replace biddername = regexr(biddername, "牵头单位：", "")
    gen biddername_key = ""
    replace biddername_key = ustrregexs(1) if ustrregexm(biddername, "(.*?公司)")
    replace biddername_key = biddername if biddername_key=="" 
    gen biddername_key2 = substr(biddername_key,1,85)
    drop biddername_key
    rename biddername_key2 biddername_key
    * 保存为简洁数据

	local varlist biddername_key 行业门类 行业门类代码 省份 城市   统一社会信用代码  人员规模 参保人数 注册资本 实缴资本 公司规模 成立年份
     foreach var of local varlist {  
         gen flag_`var' = cond(missing(`var'), 0, 1)  
     }  
     egen non_missing = rowtotal(flag*)  
     bysort biddername_key (non_missing): gen keep = (_n == _N)   
     capture drop flag*  
     drop if !keep    
     drop non_missing keep
	    local vars "人员规模 公司规模"
    foreach v of local vars {
        gen `v'_num = regexs(1) if regexm(`v', "([0-9,]+(\.[0-9]+)?)")
		destring `v'_num, replace ignore(",")
		drop `v'
		rename `v'_num  `v'
		di "`v' processed"
    }
	replace 公司规模 = 人员规模 if 公司规模 == . & 人员规模 !=.
	destring 参保人数 注册资本 实缴资本 ,replace force
	replace 实缴资本 = 注册资本 if 实缴资本 == . & 注册资本 !=.
	drop biddername 注册资本 统一社会信用代码 人员规模
	gen enter = 1
	replace enter = -1 if (strpos(经营状态, "销") > 0  | strpos(经营状态, "歇") > 0 | strpos(经营状态, "出") > 0  )
	keep 公司规模 biddername_key  行业门类 行业门类代码 省份  城市 实缴资本  参保人数 成立年份  enter
    save "F:/数据合集/工商数据/简洁数据/`y'.dta", replace
}




* 循环年份：1948–2023
forvalues y = 2022/2023 {

    use "F:/数据合集/工商数据/数据/`y'.dta", clear
	 gen enter = 1
	 replace enter = -1 if (strpos(经营状态, "销") > 0  | strpos(经营状态, "歇") > 0 | strpos(经营状态, "出") > 0  )
    * 保留有统一社会信用代码的企业
    keep if 统一社会信用代码 != ""
	keep if strpos(企业名称, "公司") > 0 
	drop  if 企业名称 ==""
    * 若注册资本缺失，用实缴资本替代
    

    * 只保留需要的变量
    keep 企业名称 行业门类 行业门类代码 省份 城市   统一社会信用代码   参保人数 注册资本 实缴资本 公司规模 成立年份 经营状态
    * 若成立年份缺失，设为文件对应年份
    replace 成立年份 = `y' if 成立年份 == .
	
	local varlist 企业名称 行业门类 行业门类代码 省份 城市   统一社会信用代码   参保人数 注册资本 实缴资本 公司规模 成立年份
     foreach var of local varlist {  
         gen flag_`var' = cond(missing(`var'), 0, 1)  
     }  
     egen non_missing = rowtotal(flag*)  
     bysort 统一社会信用代码 (non_missing): gen keep = (_n == _N)   
     capture drop flag*  
     drop if !keep    
     drop non_missing keep 

	rename 企业名称 biddername
    replace biddername = subinstr(biddername,"有限责任公司","有限公司",.)
	replace biddername = regexr(biddername, "\(牵头人\)", "")
	* 替换中文括号 （牵头人）
	replace biddername = regexr(biddername, "（牵头人）", "")
	replace biddername = regexr(biddername, "牵头人）", "")
	replace biddername = regexr(biddername, "（牵头人", "")
	drop if biddername =="/"
	replace biddername = regexr(biddername, "牵头人：", "")
	replace biddername = regexr(biddername, "牵头单位：", "")
    gen biddername_key = ""
    replace biddername_key = ustrregexs(1) if ustrregexm(biddername, "(.*?公司)")
    replace biddername_key = biddername if biddername_key=="" 
    gen biddername_key2 = substr(biddername_key,1,85)
    drop biddername_key
    rename biddername_key2 biddername_key
    * 保存为简洁数据

	local varlist biddername_key 行业门类 行业门类代码 省份 城市   统一社会信用代码   参保人数 注册资本 实缴资本 公司规模 成立年份
     foreach var of local varlist {  
         gen flag_`var' = cond(missing(`var'), 0, 1)  
     }  
     egen non_missing = rowtotal(flag*)  
     bysort biddername_key (non_missing): gen keep = (_n == _N)   
     capture drop flag*  
     drop if !keep    
     drop non_missing keep
	 
	 
	    local vars "公司规模"
    foreach v of local vars {
        gen `v'_num = regexs(1) if regexm(`v', "([0-9,]+(\.[0-9]+)?)")
		destring `v'_num, replace ignore(",")
		drop `v'
		rename `v'_num  `v'
		di "`v' processed"
    }
	destring 参保人数 注册资本 实缴资本 ,replace force
	replace 实缴资本 = 注册资本 if 实缴资本 == . & 注册资本 !=.
	drop biddername 注册资本 统一社会信用代码 
	gen enter = 1
	replace enter = -1 if (strpos(经营状态, "销") > 0  | strpos(经营状态, "歇") > 0 | strpos(经营状态, "出") > 0  )
	keep 公司规模 biddername_key  行业门类 行业门类代码 省份  城市 实缴资本  成立年份  enter 参保人数
    save "F:/数据合集/工商数据/简洁数据/`y'.dta", replace
}


****************************

* 纵向合并 1948-2023 年的年度 dta 文件。
local input_dir  "F:/数据合集/工商数据/简洁数据"
local output_file "F:/数据合集/工商数据/简洁数据/merged_1948_2023.dta"

* 先读入第一年，作为主数据集。
use "`input_dir'/1948.dta", clear

* 依次把后续年份追加进来。
forvalues y = 1949/2023 {
    di as text "Appending `y'.dta ..."
    append using "`input_dir'/`y'.dta", force
}

* 压缩存储类型，尽量减少文件体积。
compress

* 保存合并后的总表。
save "`output_file'", replace

di as result "Finished: `output_file'"

