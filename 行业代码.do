
* Step 1：每年先去重 → 存临时文件
forvalues y = 1948/2023 {
    use "F:/数据合集/工商数据/数据/`y'.dta", clear
    keep 行业门类代码 行业大类 行业大类代码 行业中类 行业中类代码 行业小类 行业小类代码
    duplicates drop 行业门类代码 行业大类 行业大类代码 行业中类 行业中类代码 行业小类 行业小类代码, force
    save "F:/数据合集/工商数据/行业/tmp`y'", replace
}


use "F:\数据合集\工商数据\行业\tmp1948.dta", clear
save "F:\数据合集\工商数据\行业\行业append.dta", replace

forvalues y = 1949/2023 {
    append using "F:/数据合集/工商数据/行业/tmp`y'"
	duplicates drop 行业门类代码 行业大类 行业大类代码 行业中类 行业中类代码 行业小类 行业小类代码, force 
}

save "F:\数据合集\工商数据\行业\行业final.dta", replace


***********************