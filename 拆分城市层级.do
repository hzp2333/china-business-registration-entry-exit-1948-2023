version 15.1
clear all
set more off

* ============================================
* 将现有总表拆分为单独的省市层级结果文件
* 输出：
* 1. 市级-年份
* 2. 市级-行业-年份
* 3. 省级-年份
* 4. 省级-行业-年份
* 对门类 / 中类 / 小类分别生成
* ============================================

local root "F:/桌面/工商注册数据企业进入退出"

capture program drop split_region_panels
program define split_region_panels
    syntax, INPUT(string) OUTPUTTAG(string) INDUSTRYLABEL(string) ROOT(string)

    use "`input'", clear

    * 市级-年份
    preserve
        keep if 统计口径 == "地区-年份" & 地区层级 == "市级"
        drop 地区层级 统计口径 地区名称
        capture confirm variable 行业名称
        if !_rc {
            drop 行业名称
        }
        capture confirm variable 行业代码
        if !_rc {
            drop 行业代码
        }
        order 省份 城市 year enter_sum entry_count exit_count firm_total ///
              entry_rate exit_rate net_rate
        sort 省份 城市 year
        compress
        save "`root'/工商注册数据1948_2023企业进入退出_市级_年份_`outputtag'.dta", replace
    restore

    * 市级-行业-年份
    preserve
        keep if 统计口径 == "地区-行业-年份" & 地区层级 == "市级"
        drop 地区层级 统计口径 地区名称
        order 省份 城市 行业名称 行业代码 year enter_sum entry_count exit_count ///
              firm_total entry_rate exit_rate net_rate
        label variable 行业名称 "`industrylabel'"
        label variable 行业代码 "`industrylabel'代码"
        sort 省份 城市 行业代码 行业名称 year
        compress
        save "`root'/工商注册数据1948_2023企业进入退出_市级_行业年份_`outputtag'.dta", replace
    restore

    * 省级-年份
    preserve
        keep if 统计口径 == "地区-年份" & 地区层级 == "省级"
        drop 地区层级 统计口径 地区名称
        capture confirm variable 城市
        if !_rc {
            drop 城市
        }
        capture confirm variable 行业名称
        if !_rc {
            drop 行业名称
        }
        capture confirm variable 行业代码
        if !_rc {
            drop 行业代码
        }
        order 省份 year enter_sum entry_count exit_count firm_total ///
              entry_rate exit_rate net_rate
        sort 省份 year
        compress
        save "`root'/工商注册数据1948_2023企业进入退出_省级_年份_`outputtag'.dta", replace
    restore

    * 省级-行业-年份
    preserve
        keep if 统计口径 == "地区-行业-年份" & 地区层级 == "省级"
        drop 地区层级 统计口径 地区名称
        capture confirm variable 城市
        if !_rc {
            drop 城市
        }
        order 省份 行业名称 行业代码 year enter_sum entry_count exit_count ///
              firm_total entry_rate exit_rate net_rate
        label variable 行业名称 "`industrylabel'"
        label variable 行业代码 "`industrylabel'代码"
        sort 省份 行业代码 行业名称 year
        compress
        save "`root'/工商注册数据1948_2023企业进入退出_省级_行业年份_`outputtag'.dta", replace
    restore
end

split_region_panels, ///
    input("`root'/工商注册数据1948_2023企业进入退出_menlei.dta") ///
    outputtag("行业门类") ///
    industrylabel("行业门类") ///
    root("`root'")

split_region_panels, ///
    input("`root'/企业进入退出中级.dta") ///
    outputtag("中类行业") ///
    industrylabel("行业中类") ///
    root("`root'")

split_region_panels, ///
    input("`root'/工商注册数据1948_2023企业进入退出_xiaolei.dta") ///
    outputtag("小类行业") ///
    industrylabel("行业小类") ///
    root("`root'")

display "已完成：门类 / 中类 / 小类 的 省级/市级 年份与行业年份 文件拆分。"
