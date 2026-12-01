
# 논문 원문
- 정덕재. (2026). 합성품목번호를 사용한 대한민국 HSK의 시계열 연계. 관세학회지, 27(3), 297-336. 10.62789/krsc.2026.27.3.297

# [중요] HSK 시계열 연계표 데이터
- 본 논문의 출판 당시에는 HSK 시계열 연계표 데이터가 외부적으로 공개되지 않고 내부적으로만 사용가능하다고 잘못 알았음
- 출판 이후 확인결과 이 데이터는 아래의 위치에서 외부적으로 공개되고 있으므로, 본 논문에서 소개된 코드를 재활용해서 데이터 처리 절차를 거쳐서 합성품목번호 산출이 실제로 가능함
  - 재정경제부 웹페이지 > 행정예고 > 통합품목분류표 > 각 연도의 신구 대비표 자료
- 주의할 점은 본 논문이 사용한 내부용 버전의 데이터와 위 웹페이지에서 공개하는 외부용 버전의 데이터가 동일하지 않다는 점임
  - 따라서 본 논문에서 제공하는 Stata 코드를 기계적으로 적용하면 작동하지 않을 것이고, 외부용 데이터에 맞추어서 일부 코드 수정이 필요할 것임

# 합성품목번호-HSK 매칭 뷰어 (exe 프로그램)
- 아래 링크에서 다운로드 받아서 사용
- [https://home-7k2m.synology.me:5001/d/s/18FSSMgz7Qqkv7X5m5qjo1ZLYy9Fnort/KyeL8l9eLr0gHFmR3sdzZUmzjn8hdMyO-OLtA84EeZg0](https://home-7k2m.synology.me:5001/d/s/18FSSMgz7Qqkv7X5m5qjo1ZLYy9Fnort/KyeL8l9eLr0gHFmR3sdzZUmzjn8hdMyO-OLtA84EeZg0)

# 합성품목번호 산출을 하는 STATA와 Python 코드
- 어떤 코드를 사용하든 행 단위로 완벽히 동일한 산출물을 출력함
  - STATA code: korean_hsk_concordance.do
  - Python code: verify_concordance.py

# [replication 폴더](https://github.com/jayjeo/PS2009/blob/main/replication/00_README.md)
- 재현 코드(STATA 및 Python)와 중간 산출물을 제공

# [replication/paper_appendix 폴더](https://github.com/jayjeo/PS2009/blob/main/replication/paper_appendix/00_README.md)
- 논문에 사용된 표의 검산용 CSV 6종을 제공

# [online_supplement 폴더](https://github.com/jayjeo/PS2009/blob/main/online_supplement/00_README.md)
- 온라인 부록 CSV 14종을 제공

# Python 코드의 실행
- 모든 종류의 Python code는 최초로 실행하기 전에 한번만 패키지를 설치해야한다. 
  - CMD에서 'pip install -r requirements.txt' 명령어로 설치
