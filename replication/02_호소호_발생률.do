* ============================================================
* 02_호소호_발생률.do
*   호(4단위)·소호(6단위)별로 소속 HSK 10단위 코드 중
*   분화 또는 수렴을 겪은 코드의 비율을 산출한다. (온라인 부록 S1·S2)
*
*   변동 횟수의 정의
*     간선을 그 양쪽 끝 코드 모두에 귀속시킨다. 한쪽에만 귀속시키면
*     신설 코드와 폐지 코드의 변동이 0 이 되어 표가 왜곡된다.
*   분모
*     2010~2026 전 기간에 한 번이라도 유효했던 HSK 10단위 고유 코드 수
*
*   입력  edge_flags.dta, hsk_concordance_2010_2026.dta
*   출력  code_counts.dta, rates_ho.csv, rates_soho.csv
* ============================================================
clear all
set more off
local N = 3

use "edge_flags.dta", clear
keep HS_old HS_new is_div is_con

preserve
    keep HS_old is_div is_con
    rename HS_old HSK
    tempfile side1
    save `side1'
restore
keep HS_new is_div is_con
rename HS_new HSK
append using `side1'

gen byte is_chg = (is_div | is_con)
collapse (sum) div_cnt = is_div con_cnt = is_con chg_cnt = is_chg, by(HSK)
tempfile cnt
save `cnt'

use "hsk_concordance_2010_2026.dta", clear
keep HSK
duplicates drop
merge 1:1 HSK using `cnt', nogen keep(master match)
foreach v in div_cnt con_cnt chg_cnt {
    replace `v' = 0 if missing(`v')
}
gen str4 ho   = substr(HSK, 1, 4)
gen str6 soho = substr(HSK, 1, 6)
gen str2 ryu  = substr(HSK, 1, 2)
compress
save "code_counts.dta", replace

foreach lv in ho soho {
    use "code_counts.dta", clear
    gen byte one  = 1
    gen byte chg1 = (chg_cnt >= 1)
    gen byte chgN = (chg_cnt >= `N')
    gen byte divN = (div_cnt >= `N')
    gen byte conN = (con_cnt >= `N')
    collapse (sum) n_code = one (mean) chg1 chgN divN conN, by(`lv')
    foreach v in chg1 chgN divN conN {
        replace `v' = 100 * `v'
        format `v' %6.2f
    }
    label variable n_code "HSK 코드수"
    label variable chg1   "1개이상 변동(%)"
    label variable chgN   "3개이상 변동(%)"
    label variable divN   "3개이상 분화(%)"
    label variable conN   "3개이상 수렴(%)"
    export delimited using "rates_`lv'.csv", replace
    count
    display "`lv' 행수 = " r(N)
}
exit, clear STATA
