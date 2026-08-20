* ============================================================
* 03_류별.do
*   류(2단위)별 변동 경험 비율과 변경 유형 구성비.
*   (본문 <표 Ⅴ-3> · 온라인 부록 S23)
*   입력  code_counts.dta, edge_flags.dta
*   출력  tab_ryu.csv
* ============================================================
clear all
set more off

use "code_counts.dta", clear
gen byte one  = 1
gen byte chg1 = (chg_cnt >= 1)
gen byte chg3 = (chg_cnt >= 3)
collapse (sum) n_code = one (mean) chg1 chg3 div_m = div_cnt con_m = con_cnt, by(ryu)
replace chg1 = 100 * chg1
replace chg3 = 100 * chg3
tempfile ryu
save `ryu'

use "edge_flags.dta", clear
gen str2 ryu = substr(HS_old, 1, 2)
contract ryu typen
reshape wide _freq, i(ryu) j(typen)
forvalues j = 1/3 {
    capture confirm variable _freq`j'
    if _rc {
        gen _freq`j' = 0
    }
    rename _freq`j' T`j'
    replace T`j' = 0 if missing(T`j')
}
merge 1:1 ryu using `ryu', nogen
foreach v in T1 T2 T3 {
    replace `v' = 0 if missing(`v')
}
egen T_tot = rowtotal(T1 T2 T3)
forvalues j = 1/3 {
    gen sh`j' = 100 * T`j' / T_tot
    format sh`j' %5.1f
}
format chg1 chg3 div_m con_m %6.2f
label variable n_code "HSK 코드수"
label variable chg1   "변동경험(%)"
label variable chg3   "3개이상 변동(%)"
label variable div_m  "평균 분화수"
label variable con_m  "평균 수렴수"
label variable sh1    "T1 비중(%)"
label variable sh2    "T2 비중(%)"
label variable sh3    "T3 비중(%)"
order ryu n_code chg1 chg3 div_m con_m T1 T2 T3 sh1 sh2 sh3
gsort -chg1
export delimited using "tab_ryu.csv", replace
list ryu n_code chg1 chg3 div_m con_m sh1 sh2 sh3 in 1/12, noobs
exit, clear STATA
