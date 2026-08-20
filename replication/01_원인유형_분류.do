* ============================================================
* 01_원인유형_분류.do
*   정정된 신구 대조표에서 유효 변경 매핑을 추출하고
*   변경 수준(류/호/소호) 및 관계(분화·수렴)를 판정한다.
*
*   입력  t12.dta            (HS_old year_old HS_new year_new)
*   출력  edge_flags.dta     간선 단위 플래그
*         tab_type.csv       유형별 빈도
*         tab_type_rel.csv   유형 x 관계 교차표
* ============================================================
clear all
set more off

use "t12.dta", clear

* 자기 매핑 제거 — 가족 식별에 정보를 더하지 않는다
drop if HS_old == HS_new
count
assert r(N) == 7397

gen str12 trans = string(year_old) + "-" + string(year_new)

foreach w in 2 4 6 {
    gen str`w' hs`w'_old = substr(HS_old, 1, `w')
    gen str`w' hs`w'_new = substr(HS_new, 1, `w')
}

* 변경 수준
gen str1 lvl = "D"
replace lvl = "C" if hs2_old == hs2_new
replace lvl = "B" if hs4_old == hs4_new
replace lvl = "A" if hs6_old == hs6_new

* 유형 — 변경 수준 하나로 결정되므로 상호배타이고 합이 7,397 이다
gen str2 type = "T1"
replace type = "T2" if lvl == "B"
replace type = "T3" if lvl == "A"

label define typelbl 1 "T1 류·호 간 재배치" 2 "T2 국제 6단위 개정 파급" 3 "T3 소호 내 하위 4자리 재편"
gen byte typen = 1
replace typen = 2 if type == "T2"
replace typen = 3 if type == "T3"
label values typen typelbl

* WCO 협약 개정 시행연도 — 사유가 아니라 시점이다
gen byte wco_year = inlist(year_new, 2012, 2017, 2022)

* 관계 — 개정 시점별 out/in 차수
* 그룹 내 서로 다른 값의 개수 — 외부 패키지 없이 기본 명령만 사용한다
egen long _go = group(trans HS_old)
egen long _gon = group(trans HS_old HS_new)
bysort _gon: gen byte _fo = (_n == 1)
bysort _go: egen outdeg = total(_fo)

egen long _gn = group(trans HS_new)
egen long _gno = group(trans HS_new HS_old)
bysort _gno: gen byte _fn = (_n == 1)
bysort _gn: egen indeg = total(_fn)

drop _go _gon _fo _gn _gno _fn
gen byte is_div = (outdeg >= 2)
gen byte is_con = (indeg  >= 2)

gen byte rel = 1
replace rel = 2 if is_div & is_con
replace rel = 3 if is_div & !is_con
replace rel = 4 if !is_div & is_con
label define rellbl 1 "1:1 재번호" 2 "복합(분화+수렴)" 3 "분화(1:N)" 4 "수렴(N:1)"
label values rel rellbl

compress
save "edge_flags.dta", replace

tabulate typen wco_year, row
tabulate typen rel

preserve
    contract typen wco_year
    export delimited using "tab_type.csv", replace
restore
preserve
    contract typen rel
    export delimited using "tab_type_rel.csv", replace
restore

exit, clear STATA

