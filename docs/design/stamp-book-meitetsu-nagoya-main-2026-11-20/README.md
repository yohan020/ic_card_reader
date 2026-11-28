# 메이테쓰 나고야 본선 스탬프 제작 원장

2026-11-20 · [메이테쓰 공식 역 안내](https://www.meitetsu.co.jp/train/station_info/line01/)에 따라 도요하시(NH01)–메이테쓰기후(NH60) [전 구간 60역](STATION_ORDER.md)을 대상으로 잡았다. 앱·수집 코드·노선도는 이 단계에서 변경하지 않았다.

제작 이후 앱 연결과 전체/구간 노선도는 [앱 적용 기록](IMPLEMENTATION.md)을 참고한다.

**제작 완료: 60/60역.** 첫 배치 6종을 바이트 단위로 유지하고 나머지 54종을 내장 이미지 생성으로 제작했다. 동일 지역의 시설과 축제가 중복되는 곳은 서로 다른 사물이나 관점으로 구분했다. NH48 시마우지나가는 독립 대표 소재를 확인하기 어려워 실제 표석이 아닌 창작 도안으로 표시했다. 지역 참고와 역에서의 직접 접근도 원장에서 구분한다.

- [60종 전체 모아보기](contact-sheet-full.png)
- [PNG 원본 60개·512×344 WebP 60개 ZIP](meitetsu-nagoya-main-stamps.zip)
- [60역 소재·출처·역과의 관계](MOTIFS.md)
- [60역 생성 기록과 프롬프트](generation-full.json)
- [60역 규격·알파·SHA-256 검사 원장](asset-check-full.json)

NH01–NH60 공식 원장 대응, PNG·WebP 디코딩과 투명 알파, WebP 규격·해시 중복 없음, 첫 6종 원본 해시 보존, ZIP 120개 항목의 해시 일치를 검증했다. 모아보기에서 일본어 역명과 그림의 배치 및 인접 도장 구분을 육안으로 확인했다. Flutter 정적 분석은 기존 15건·신규 0건이다. 앱 빌드·배포는 하지 않았다.

## 첫 그림 배치

| 역 | 소재 | 선정 근거 |
| --- | --- | --- |
| NH01 도요하시 | 역 앞 노면전차 | 도요하시시가 역 앞 노면전차를 지역 교통의 상징으로 소개한다. 그림 소재일 뿐, 노면전차를 스탬프 수집 대상으로 추가하는 것은 아니다. [출처](https://www.city.toyohashi.lg.jp/33982.htm) |
| NH13 히가시오카자키 | 오카자키성 천수각 | 오카자키시 관광협회가 히가시오카자키역에서 오카자키성 공원까지 도보 15분으로 안내한다. [출처](https://okazaki-kanko.jp/okazaki-park/access/) |
| NH25 아리마쓰 | 아리마쓰 시보리 염색 천 | 나고야시 공식 관광 코스가 아리마쓰역과 전통 시보리 지역을 직접 연결한다. [출처](https://db.nagoya-info.jp/course/detail/8/) |
| NH33 진구마에 | 아쓰타 신궁 지붕 | 진구마에역에서 아쓰타 신궁 동문까지 도보 3분으로 안내된다. [출처](https://db.nagoya-info.jp/spot/detail/11/) |
| NH36 메이테쓰나고야 | 행선지별 승차 위치가 표시된 지하 승강장 | 메이테쓰가 행선지별 승차 위치의 색상·번호 안내를 직접 설명한다. 바닥 줄로 단순화해 지하철 나고야 도장(쌍둥이 타워)과 구분한다. [출처](https://www.meitetsu.co.jp/train/centrair/station_1201/index.html) |
| NH60 메이테쓰기후 | 긴카산 로프웨이 | 메이테쓰기후역 4번 승강장에서 버스로 기후공원에 도착해 로프웨이를 이용하는 관광 접근 경로다. 역 바로 앞 시설은 아니다. [출처](https://www.gifucvb.or.jp/sightseeing/gifu-castle.php?eid=00001) |

기존 수첩과 동일한 인주색 선화·투명 배경으로 중심 그림만 생성한다. 이중 원형 테두리와 일본어 역명은 미리보기에서 합성하며, WebP에는 글자나 원을 담지 않는다. 공식 도장이나 로고의 복제가 아니다.

## 두 번째 그림 배치

| 역 | 소재 | 선정 근거 |
| --- | --- | --- |
| NH04 고 | 히가시미카와 후루사토 공원의 전망 언덕 / Higashi-Mikawa Furusato Park overlook | 공식 산책 코스에 공원 다음 지점으로 고역이 나온다. [출처](https://www.toyokawa-map.net/model_course/000002.html) |
| NH05 고유 | 고유 숙장의 소나무 가로수 / Goyu pine avenue | 고유역에서 소나무길 자료관까지 도보 약 5분. [출처](https://www.city.toyokawa.lg.jp/shisetsu/bunka_kyoiku/1/16563.html) |
| NH06 메이덴아카사카 | 아카사카 숙장의 오하시야 / Ohashiya inn | 메이덴아카사카역에서 출발하는 공식 산책 코스가 오하시야를 지난다. [출처](https://www.toyokawa-map.net/model_course/000002.html) |
| NH10 후지카와 | 후지카와 숙장의 보라색 보리 이삭 / Fujikawa-juku purple barley | 관광협회가 후지카와 숙장의 무라사키무기 재배를 소개한다. 그림은 인주색 한 가지로 표현한다. [출처](https://okazaki-kanko.jp/feature/michinoeki.hujikawa-juku/top) |
| NH24 주쿄케이바조마에 | 주쿄 경마장의 경주마와 트랙 / Chukyo racehorse and track | JRA는 주쿄케이바조마에역에서 서문까지 도보 약 10분으로 안내한다. [출처](https://www.jra.go.jp/facilities/race/chukyo/access/) |
| NH37 사코 | 산업기술기념관의 직기 / Industrial museum loom | 기념관이 사코역에서 도보 3분으로 안내한다. [시설 소개](https://www.tcmit.org/about/outline)는 옛 사코 공장과 직물 기술을 설명한다. [출처](https://www.tcmit.org/visit/access) |
| NH39 니시비와지마 | 니시비와지마 도매상 가옥 / Nishibiwajima wholesale house | 기념관은 니시비와지마역·후타쓰이리역 모두 도보 7분이다. 그림 중복을 막기 위해 현재는 이름이 같은 NH39에만 배정한다. [출처](https://www.city.kiyosu.aichi.jp/shisetsu_annai/kanko_shisetsu_sonota/tonyakinenkan.html) |
| NH44 신키요스 | 기요스성 앞 오테바시 / Kiyosu Castle bridge | 신키요스역에서 성까지 도보 15분이다. 성보다 붉은 오테바시를 중심에 그려 NH13과 구별한다. [출처](https://www.city.kiyosu.aichi.jp/shisetsu_annai/kanko_shisetsu_sonota/kiyosujo.html) |
| NH47 고노미야 | 하다카 마쓰리에서 소원을 묶는 대나무 / Konomiya festival bamboo | 봉납 대나무에 기원 천을 묶는 행사를 신사가 설명한다. [접근 안내](https://www.konomiya.or.jp/access)는 역 북쪽 출구에서 도보 3분. [출처](https://www.konomiya.or.jp/hadakamatsuri) |
| NH50 메이테쓰이치노미야 | 이치노미야 다나바타 축제의 족자 장식 / Ichinomiya Tanabata streamers | 시 공식 관광 안내가 역 앞에 설치되는 축제 후키나가시 장식을 소개한다. [출처](https://www.138ss.com/feature/detail/49/) |

## 배치 이력

- [첫 도장 6종 모아보기](contact-sheet.png)
- [역별 영문 소재·출처·생성 기록](generation.json)
- [PNG·WebP 규격·해시 검사](asset-check.json)
- [두 번째 도장 10종 모아보기](contact-sheet-second.png)
