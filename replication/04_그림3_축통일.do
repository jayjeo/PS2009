* ============================================================
* <그림 3> 재작성 — 좌우 축 스케일 상이 지적(심사의견(2) 요구3-(5)) 반영
*   본안 : 단일 y축 (두 계열 공통 축)
*   보조안: 이중 y축이되 좌우 범위를 동일하게 강제
* 입력 : w1.dta  (HSK, year, syntheticID, wei[kg])
*        저자 소속기관의 대외비 자료이므로 본 저장소에 포함하지 않는다.
* 사례 : HSK 8508199000  /  합성품목번호 1511 (8508191000·8508192000·8508199000)
* ============================================================
clear all
set more off

local ROOT "."
local SRC  "w1.dta"
local OUT  "."
local CSV  "."

capture noisily {

    * ---- (1) 가족 합산 ----
    use "`SRC'", clear
    keep if syntheticID==1511
    collapse (sum) wei_family=wei, by(year)
    tempfile fam
    save `fam'

    * ---- (2) 단일 HSK ----
    use "`SRC'", clear
    keep if HSK=="8508199000"
    keep year wei
    rename wei wei_single
    merge 1:1 year using `fam', nogen
    sort year
    tsset year

    replace wei_single = wei_single/1000
    replace wei_family = wei_family/1000
    label var wei_single "단일 HSK 8508199000"
    label var wei_family "합성품목번호 1511 (가족 합산)"

    summarize wei_single, meanonly
    local smin = r(min)
    local smax = r(max)
    summarize wei_family, meanonly
    local fmin = r(min)
    local fmax = r(max)
    display "단일 범위 = `smin' ~ `smax'"
    display "가족 범위 = `fmin' ~ `fmax'"

    export delimited using "`CSV'/fig3_series.csv", replace

    * ---- (3) 본안: 단일 공통 y축 ----
    twoway ///
        (tsline wei_single, lcolor(black) lwidth(medthick) lpattern(solid)) ///
        (tsline wei_family, lcolor(black) lwidth(medthick) lpattern(dash)), ///
        ytitle("수입중량 (톤)", size(small)) ///
        ylabel(0(1000)4000, angle(horizontal) format(%9.0fc)) ///
        yscale(range(0 4200)) ///
        xtitle("연도", size(small)) ///
        xlabel(2010(2)2026) xline(2014, lcolor(gs8) lpattern(shortdash)) ///
        legend(order(1 "기타 진공청소기(8508.19.9000) 단독" 2 "합성품목번호 1511 (가족 합산)") ///
               position(6) cols(1) size(small) region(lstyle(none))) ///
        graphregion(color(white)) plotregion(color(white)) ///
        note("주: 좌·우 구분 없이 하나의 수직축(0∼4,200톤)을 공유한다. 수직 점선은 2014년 관세율표 개정 시점이다.", size(vsmall))
    graph export "`OUT'/fig3_single_axis.png", replace width(1600)
    graph export "`OUT'/fig3_single_axis.pdf", replace

    * ---- (4) 보조안: 이중축이되 범위 동일 ----
    twoway ///
        (tsline wei_single, yaxis(1) lcolor(black) lwidth(medthick) lpattern(solid)) ///
        (tsline wei_family, yaxis(2) lcolor(black) lwidth(medthick) lpattern(dash)), ///
        ytitle("기타 진공청소기(8508.19.9000) 수입중량 (톤)", axis(1) size(small)) ///
        ytitle("합성품목번호 1511 수입중량 (톤)", axis(2) size(small)) ///
        ylabel(200(800)4200, axis(1) angle(horizontal) format(%9.0fc)) ///
        ylabel(200(800)4200, axis(2) angle(horizontal) format(%9.0fc)) ///
        yscale(range(200 4200) axis(1)) yscale(range(200 4200) axis(2)) ///
        xtitle("연도", size(small)) ///
        xlabel(2010(2)2026) xline(2014, lcolor(gs8) lpattern(shortdash)) ///
        legend(order(1 "기타 진공청소기(8508.19.9000) 단독" 2 "합성품목번호 1511 (가족 합산)") ///
               position(6) cols(1) size(small) region(lstyle(none))) ///
        graphregion(color(white)) plotregion(color(white)) ///
        note("주: 좌·우 수직축의 범위를 200∼4,200톤으로 동일하게 맞추었다. 수직 점선은 2014년 관세율표 개정 시점이다.", size(vsmall))
    graph export "`OUT'/fig3_dual_axis_unified.png", replace width(1600)
    graph export "`OUT'/fig3_dual_axis_unified.pdf", replace
}
local rc = _rc
display "RC=`rc'"
exit, clear STATA

