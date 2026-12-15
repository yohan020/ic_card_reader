# ODPT 전국 시간표 제공 현황 — 2026-12-10

## 조사 범위와 한계

- 2026-12-10 공개 ODPT CKAN 카탈로그를 읽었다. GTFS/GTFS-JP 검색 7페이지를 name 오름차순으로 조회하고 열차/역/버스 시간표 태그 및 ‘時刻表’ 키워드 58건을 교차 확인했다. 모은 항목의 개별 상세 페이지에서 라이선스/설명/교통수단 태그를 확인했으며 실패 페이지는0개다.
- 주 수집 완료 UTC: 2026-12-10T07:13:00.394Z. 공개 목록만 읽었고 로그인/개발자 토큰/시간표 ZIP/API 본문/카드 정보는 사용하지 않았다. 앱·데이터·설정·빌드·배포는 변경하지 않았다.
- 정적 시간표 관련 카탈로그 항목167개: GTFS125 + 열차 JSON10 + 역 JSON15 + 버스 운행편 JSON11 + 정류장 JSON3 + 항공 시간표 JSON3. 서로 다른 URL 기준이며 **회사 수/현행 피드 수/이용 가능 노선 수가 아니다.** 구형 종료 항목·라이선스별 중복·한 사업자 여러 항목을 포함한다. 같은 ‘時刻表’ 검색에서 나온 실시간 전용5항목은 정적 시간표 목록에서 제외했다.
- GTFS125개는 태그 기준 버스88·여객 철도13·선박23, 철도 태그 없는 JR화물1이다. 검색 엔진의 이전 스냅샷에는 전체124/선박22가 보였으나 직접 읽은 현 목록은125/23이었다. 본 보고서는 직접 조회한 URL 목록 수를 사용한다.
- 열차 JSON/역 JSON/GTFS를 사업자 단위로 합치면 **여객 철도18개 사업자·교통국**을 확인했다. JR화물은 별도1개다. 열차/역 JSON이 수도권 중심이라는 사실을 일본 철도 전체가 제공된다는 뜻으로 확대하지 않는다.
- 이번에는 모든 원본 피드의 stop_times·calendar·최신 유효기간·발착 결손·노선별 전체 범위를 감사한 것이 아니다. ‘제공됨’은 카탈로그에 자료가 있다는 뜻이며 즉시 앱 내장/출시 가능 판정이 아니다. 철도/버스회사 이름이 목록에 있어도 그 회사의 모든 노선과 직통 타사 구간이 포함된다고 단정하지 않는다.
- 모든 GTFS에는 stop_times가 있을 것으로 기대할 수 있지만 개별 원본의 도착값·추정 여부·열차 연결은 별도 검사한다. 역별 출발표를 정확한 열차별 도착표로 취급하지 않는다. 기본 라이선스의 기존 ODPT 네 기준은 프로젝트 규칙을 따르고 CC BY/CC0/GTFS-RU 등 독립 라이선스의 권리는 보존한다.

## 철도 전체 요약 — 여객18개 + 화물 별도

|사업자 / 주 지역|열차 JSON|역 JSON|GTFS|조건·판단|
|---|---|---|---|---|
|도쿄메트로 / 도쿄권|있음|있음|있음|기본 라이선스·앱9노선 반영, 직통 타사 제외|
|도쿄도 교통국 / 도쿄|있음|있음|있음|CC BY4.0·지하철/사쿠라트램/닛포리도네리 자료, 앱 지하철4노선 반영|
|도쿄 임해고속철도(린카이) / 도쿄|있음|있음|있음|기본 라이선스·앱8역 반영, JR 구간 제외|
|수도권 신도시철도(TX) / 도쿄~이바라키|있음|있음|있음|기본 라이선스·추가 후보|
|다마 도시 모노레일 / 도쿄|있음|있음|있음|기본 라이선스·추가 후보|
|요코하마시 교통국 / 가나가와|있음|있음|있음|기본 라이선스·시영지하철 후보|
|유리카모메 / 도쿄|미발견|있음|미발견|기본 라이선스·역별 시간표, 열차 연결/도착 검증 필요|
|JR동일본 / 간토 일부|있음|있음|있음|챌린지2026 제한·신칸센 제외·장기 배포 허가 별도|
|게이오 / 도쿄권|있음|있음|있음|챌린지2026 제한|
|도부 / 간토|있음|있음|있음|챌린지2026 제한|
|소테쓰 / 가나가와권|있음|있음|있음|챌린지2026 제한|
|오다큐 / 도쿄·가나가와권|미발견|있음|미발견|챌린지2026 제한·역별 시간표|
|게이큐 / 도쿄·가나가와권|미발견|있음|미발견|챌린지2026 제한·역별 시간표|
|세이부 / 도쿄·사이타마권|미발견|있음|미발견|챌린지2026 제한·역별 시간표|
|도큐 / 도쿄·가나가와권|미발견|있음|미발견|챌린지2026 제한·역별 시간표|
|교토시 교통국 / 교토|미발견|미발견|있음|기본 라이선스이지만 설명에 챌린지2026 기간 한정 공개 명시|
|하코다테시 기업국 / 홋카이도|미발견|미발견|있음|시전 GTFS·GTFS-RU 별도 조건|
|도사덴 교통 / 고치|미발견|미발견|있음|노면전차 GTFS·CC BY4.0·비수도권 추가 후보|
|JR화물 / 지역별 화물|해당 없음|해당 없음|있음|챌린지2026 제한·여객 하차 알림 대상 아님|

‘미발견’은 위 검색 범위의 시간표 형식에 한한 판정이다. 운행정보/역정보/지도만 있는 사업자를 시간표 제공자로 추가하지 않았다. 과거 노면전차 스탬프 제외 결정은 하차 알림 시간표 이용 가능성과 별개이며 이번 조사만으로 어떤 기능도 추가하지 않는다.

## 중요한 이용 조건과 운영 한계

1. [챌린지2026](https://challenge2026.odpt.org/) 실시 기간은2026-07-01~2027-03-12다. 제한 데이터의 이용/배포 조건은 라이선스 원문·개별 조건·허가를 따르며, 기간 종료 후 장기 내장이 자동 허용된다고 표현하지 않는다.
2. [교토 시영지하철](https://ckan.odpt.org/dataset/kyoto_municipal_transportation_kyoto_city_subway_gtfs)은 라이선스 칸만 보면 기본 라이선스이나 본문/리소스 설명에는 기간 한정 공개가 명시된다. ‘기본=무조건 장기 사용 가능’으로 분류하지 않는다.
3. [하코다테 시전](https://ckan.odpt.org/dataset/hakodate_city_alllines)은 기타 라이선스로 표시되고 GTFS-RU를 연결한다. 일반 CC BY 또는 기존 ODPT 기본 라이선스 회신과 혼동하지 않는다. GTFS-RU 내용/서비스 형태별 절차는 도입 전에 확인한다.
4. [시모덴 버스 ODPT판](https://ckan.odpt.org/dataset/shimoden_shimoden_bus_gtfs_realtime)은 기본 라이선스 표시 외에 안내 서비스의 사전 연락·내용/품질 승인 등 개별 조건이 명시돼 있다. 우노 버스/시모덴 GTFS-RU판도 별도 규칙·제한을 확인한다. 이 원본 설명을 무시하고 일괄 ‘즉시 추가 가능’으로 분류하지 않는다.
5. 게이오·니시도쿄·오다큐의 구형 버스 JSON은 제공 종료가 명시돼 있고 현행 GTFS 대체를 안내한다. 다마린 폐지자료와 일본중앙버스 오쿠타노 단독 종료자료도 현행 범위를 구분한다. 원본 ZIP을 받지 않은 이번 조사에서는 나머지 항목의 피드 현행성을 확정하지 않는다.
6. 이번 카탈로그/키워드 조회에서 오사카메트로·JR서일본·난카이·게이한·나고야시 지하철·메이테쓰·후쿠오카시 지하철·삿포로시 지하철·JR홋카이도/JR도카이/JR규슈의 여객 시간표 항목은 확인되지 않았다. ODPT 외 공급처까지 없다는 뜻은 아니다. 명칭에 ‘철도’가 있어도 후나키철도/시모덴은 여기서 버스 데이터다. 나고야 SRT는 지하철이 아니라 버스 태그 자료다.

## 철도 데이터셋 상세 / 공식 링크

|공식 데이터셋 / 링크|형태|카탈로그 라이선스|확인 사항|
|---|---|---|---|
|[函館市電](https://ckan.odpt.org/dataset/hakodate_city_alllines)|GTFS/GTFS-JP|기타 / GTFS-RU 확인|GTFS-RU 별도 조건|
|[JR東日本 鉄道関連情報](https://ckan.odpt.org/dataset/jreast_tokyo_area)|GTFS/GTFS-JP|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[JR貨物 コンテナ時刻表 鉄道関連情報](https://ckan.odpt.org/dataset/jrfreight_chonly_container)|GTFS/GTFS-JP|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[京王電鉄 鉄道関連情報](https://ckan.odpt.org/dataset/keio_train)|GTFS/GTFS-JP|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[京都市営地下鉄](https://ckan.odpt.org/dataset/kyoto_municipal_transportation_kyoto_city_subway_gtfs)|GTFS/GTFS-JP|ODPT 기본|기본 라이선스 표기 + 챌린지2026 기간 한정 공개|
|[相模鉄道 鉄道関連情報](https://ckan.odpt.org/dataset/sotetsu_train)|GTFS/GTFS-JP|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[東武鉄道 鉄道関連情報](https://ckan.odpt.org/dataset/tobu_train)|GTFS/GTFS-JP|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[とさでん交通 路面電車](https://ckan.odpt.org/dataset/tosaden_traffic_streetcar)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[首都圏新都市鉄道（つくばエクスプレス） 鉄道関連情報](https://ckan.odpt.org/dataset/train-mir)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[多摩都市モノレール 鉄道関連情報](https://ckan.odpt.org/dataset/train-tamamonorail)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都交通局 鉄道関連情報](https://ckan.odpt.org/dataset/train-toei)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京メトロ 鉄道関連情報](https://ckan.odpt.org/dataset/train-tokyometro)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京臨海高速鉄道 鉄道関連情報](https://ckan.odpt.org/dataset/train-twr)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[横浜市営地下鉄](https://ckan.odpt.org/dataset/yokohama_municipal_train)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[JR東日本 列車時刻表](https://ckan.odpt.org/dataset/jreast__r_train_timetable)|열차 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[京王電鉄 列車時刻表](https://ckan.odpt.org/dataset/keio__r_train_timetable)|열차 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[首都圏新都市鉄道（つくばエクスプレス） 列車時刻表](https://ckan.odpt.org/dataset/r_train_timetable-mir)|열차 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[多摩都市モノレール 列車時刻表](https://ckan.odpt.org/dataset/r_train_timetable-tamamonorail)|열차 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都交通局 列車時刻表](https://ckan.odpt.org/dataset/r_train_timetable-toei)|열차 JSON|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京メトロ 列車時刻表](https://ckan.odpt.org/dataset/r_train_timetable-tokyometro)|열차 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京臨海高速鉄道 列車時刻表](https://ckan.odpt.org/dataset/r_train_timetable-twr)|열차 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[横浜市交通局 列車時刻表](https://ckan.odpt.org/dataset/r_train_timetable-yokohamamunicipal)|열차 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[相模鉄道 列車時刻表](https://ckan.odpt.org/dataset/sotetsu__r_train_timetable)|열차 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[東武鉄道 列車時刻表](https://ckan.odpt.org/dataset/tobu__r_train_timetable)|열차 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[JR東日本 駅時刻表](https://ckan.odpt.org/dataset/jreast__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[京急電鉄 駅時刻表](https://ckan.odpt.org/dataset/keikyu__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[京王電鉄 駅時刻表](https://ckan.odpt.org/dataset/keio__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[小田急電鉄 駅時刻表](https://ckan.odpt.org/dataset/odakyu__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[首都圏新都市鉄道（つくばエクスプレス） 駅時刻表](https://ckan.odpt.org/dataset/r_station_timetable-mir)|역 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[多摩都市モノレール 駅時刻表](https://ckan.odpt.org/dataset/r_station_timetable-tamamonorail)|역 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都交通局 駅時刻表](https://ckan.odpt.org/dataset/r_station_timetable-toei)|역 JSON|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京メトロ 駅時刻表](https://ckan.odpt.org/dataset/r_station_timetable-tokyometro)|역 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京臨海高速鉄道 駅時刻表](https://ckan.odpt.org/dataset/r_station_timetable-twr)|역 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[横浜市交通局 駅時刻表](https://ckan.odpt.org/dataset/r_station_timetable-yokohamamunicipal)|역 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[ゆりかもめ 駅時刻表](https://ckan.odpt.org/dataset/r_station_timetable-yurikamome)|역 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[西武鉄道 駅時刻表](https://ckan.odpt.org/dataset/seibu__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[相模鉄道 駅時刻表](https://ckan.odpt.org/dataset/sotetsu__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[東武鉄道 駅時刻表](https://ckan.odpt.org/dataset/tobu__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[東急電鉄 駅時刻表](https://ckan.odpt.org/dataset/tokyu__r_station_timetable)|역 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|

## 버스 GTFS 전체 목록 — 88개 항목

회사별 전선 보장 목록이 아니라 지방자치단체 서비스·별도 계통·중복 라이선스·과거 자료를 포함한 데이터셋 목록이다.

|공식 데이터셋 / 링크|형태|카탈로그 라이선스|확인 사항|
|---|---|---|---|
|[赤磐市広域路線バス・市民バス](https://ckan.odpt.org/dataset/akaiwa_city_all_lines)|GTFS/GTFS-JP|CC0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[秋葉バス](https://ckan.odpt.org/dataset/akiha_bus_service_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[秋田市 マイタウン・バス、中心市街地循環バスぐるる](https://ckan.odpt.org/dataset/akita_city_akita_city_bus)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[青森市営バス路線情報](https://ckan.odpt.org/dataset/aomori_city_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[朝日自動車株式会社](https://ckan.odpt.org/dataset/asahi_bus_20261001)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[上越市（新潟県） バス関連情報](https://ckan.odpt.org/dataset/b_bus_gtfs_jp-city_joetsu_niigata)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[三豊市（香川県） バス関連情報](https://ckan.odpt.org/dataset/b_bus_gtfs_jp-city_mitoyo_kagawa)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都交通局 バス関連情報](https://ckan.odpt.org/dataset/b_bus_gtfs_jp-toei)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[小豆島町（香川県） バス関連情報](https://ckan.odpt.org/dataset/b_bus_gtfs_jp-town_shodoshima_kagawa)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[大新東株式会社](https://ckan.odpt.org/dataset/daishinto_radiantcity_yokohama)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[株式会社群馬バス](https://ckan.odpt.org/dataset/gunma_bus_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[群馬中央バス株式会社](https://ckan.odpt.org/dataset/gunmachuo_bus_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東村山市コミュニティバス グリーンバス](https://ckan.odpt.org/dataset/higashi_murayama_city_alllines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東大和市コミュニティバス「ちょこバス」](https://ckan.odpt.org/dataset/higashiyamato_city_all_lines_cc0)|GTFS/GTFS-JP|CC0|같은 서비스의 라이선스별 중복 항목|
|[東大和市コミュニティバス「ちょこバス」](https://ckan.odpt.org/dataset/higashiyamato_city_all_lines_ccby4)|GTFS/GTFS-JP|CC BY 4.0|같은 서비스의 라이선스별 중복 항목|
|[東大和市コミュニティバス「ちょこバス」](https://ckan.odpt.org/dataset/higashiyamato_city_all_lines_odpt)|GTFS/GTFS-JP|ODPT 기본|같은 서비스의 라이선스별 중복 항목|
|[文京区コミュニティバス「Bーぐる」](https://ckan.odpt.org/dataset/hitachi_automobile_transportation_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[千代田区地域福祉交通「風ぐるま」](https://ckan.odpt.org/dataset/hitachi_automobile_transportation_chiyoda_alllines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[北区コミュニティバス「Kバス」](https://ckan.odpt.org/dataset/hitachi_automobile_transportation_kita_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[拓殖バス 都市間高速バス・空港連絡バス（市内ホテル回り線）](https://ckan.odpt.org/dataset/hokkaido_takushoku_bus_takusyoku_highway_line)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[拓殖バス 一般路線](https://ckan.odpt.org/dataset/hokkaido_takushoku_bus_takusyoku_regular_line)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都稲城市 コミュニティバス（iバス）](https://ckan.odpt.org/dataset/inagi_city_ibas_a_course)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[伊予鉄バス](https://ckan.odpt.org/dataset/iyotetsu_bus_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[伊豆箱根バス株式会社](https://ckan.odpt.org/dataset/izuhakone_bus_izhb)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[上信ハイヤー株式会社](https://ckan.odpt.org/dataset/joshin_hire_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[株式会社上信観光バス 乗合事業課](https://ckan.odpt.org/dataset/joshin_kanko_bus_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[十王自動車](https://ckan.odpt.org/dataset/juo_bus_isesaki_honjo_line)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[関越交通バス](https://ckan.odpt.org/dataset/kan_etsu_transportation_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[関東バス株式会社](https://ckan.odpt.org/dataset/kanto_bus_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[川崎鶴見臨港バス株式会社](https://ckan.odpt.org/dataset/kawasaki_tsurumi_rinko_bus_allrinko)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[京福バス（路線バス）](https://ckan.odpt.org/dataset/keifuku_bus_keifuku_rosen)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[京王バス](https://ckan.odpt.org/dataset/keio_bus_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[京成バス千葉ウエスト](https://ckan.odpt.org/dataset/keisei_transit_bus_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[県交北部交通 路線バス](https://ckan.odpt.org/dataset/kenko_hokubu_kotsu_localbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[きよバス](https://ckan.odpt.org/dataset/kiyose_city_kiyo_bus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[高知高陵交通 路線バス](https://ckan.odpt.org/dataset/kochi_koryo_kotsu_localbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[高知西南交通 高速バス](https://ckan.odpt.org/dataset/kochi_seinan_traffic_express)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[高知西南交通 路線バス](https://ckan.odpt.org/dataset/kochi_seinan_traffic_localbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[高知西南交通 四万十まちなか循環周遊バス](https://ckan.odpt.org/dataset/kochi_seinan_traffic_loopbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[高知西南交通 四万十川バス](https://ckan.odpt.org/dataset/kochi_seinan_traffic_riverbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[高知西南交通 しまんと・あしずり号](https://ckan.odpt.org/dataset/kochi_seinan_traffic_shimaashibus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[高知県観光コンベンション協会 MY遊バス](https://ckan.odpt.org/dataset/kochi_tabi_myyubus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都国分寺市地域バスぶんバス](https://ckan.odpt.org/dataset/kokubunji_city_kokubunji_city_bunbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都国立市コミュニティワゴンあおやぎっこ](https://ckan.odpt.org/dataset/kunitachi_city_kunitachi_city_aoyagikko)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[国立市コミュニティバスくにっこ](https://ckan.odpt.org/dataset/kunitachi_city_kunitachi_city_kunikko)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[京都バス](https://ckan.odpt.org/dataset/kyoto_bus_all_lines)|GTFS/GTFS-JP|ODPT 기본|같은 사업자의 정류장 표현 방식별 항목|
|[京都バス](https://ckan.odpt.org/dataset/kyoto_bus_all_lines_anotherversion)|GTFS/GTFS-JP|ODPT 기본|같은 사업자의 정류장 표현 방식별 항목|
|[京都市営バス](https://ckan.odpt.org/dataset/kyoto_municipal_transportation_kyoto_city_bus_gtfs)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都町田市 コミュニティバス、市民バス](https://ckan.odpt.org/dataset/machida_city_all_lines)|GTFS/GTFS-JP|CC0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[松江市交通局](https://ckan.odpt.org/dataset/matsue_city_traffic_office_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[群馬県みどり市路線バス](https://ckan.odpt.org/dataset/midori_city_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[三宅村営バス](https://ckan.odpt.org/dataset/miyake_vill_all_line)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[瑞穂町コミュニティバス](https://ckan.odpt.org/dataset/mizuho_town_all_lines)|GTFS/GTFS-JP|CC BY 4.0|일부 운행 변경/종료 안내 있음; 자료 전체 종료로 단정하지 않음|
|[永井バス（永井運輸株式会社）](https://ckan.odpt.org/dataset/nagai_transportation_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[（2024年10月1日廃止）玉村町乗合タクシーたまりん](https://ckan.odpt.org/dataset/nagai_transportation_tamarin)|GTFS/GTFS-JP|CC BY 4.0|2024-10-01 폐지, 현행 경로 안내에서 제외|
|[名古屋市 SRT](https://ckan.odpt.org/dataset/nagoya_housing_city_planning_bureau_nagoya_srt_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[日本中央バス 全線 (2025.9/30までは奥多野線を除く)](https://ckan.odpt.org/dataset/nippon_chuo_bus_maebashi_area)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[日本中央バス 奥多野線](https://ckan.odpt.org/dataset/nippon_chuo_bus_okutano_area)|GTFS/GTFS-JP|CC BY 4.0|단독 제공 종료; 전선 데이터로 통합|
|[西東京バス](https://ckan.odpt.org/dataset/nishi_tokyo_bus_nt_bus)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[西東京市はなバス](https://ckan.odpt.org/dataset/nishitokyo_city_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[小田急バス](https://ckan.odpt.org/dataset/odakyu_bus_aii_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[大島バス](https://ckan.odpt.org/dataset/oshima_bus_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[大利根交通バス](https://ckan.odpt.org/dataset/otone_kotsu_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[西武バス バス関連情報](https://ckan.odpt.org/dataset/seibu_bus__b-bus_gtfs)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[仙台市交通局 バス関連情報（GTFS-JP及びGTFSリアルタイム）](https://ckan.odpt.org/dataset/sendai_municipal_bus_realtime_information)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[船木鉄道株式会社](https://ckan.odpt.org/dataset/sentetsu_bus_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[株式会社四万十交通 路線バス フィーダー線](https://ckan.odpt.org/dataset/shimanto_kotsu_feederbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[株式会社四万十交通 路線バス](https://ckan.odpt.org/dataset/shimanto_kotsu_localbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[下津井電鉄株式会社（路線バス ODPTライセンス版 GTFS/GTFS Realtime](https://ckan.odpt.org/dataset/shimoden_shimoden_bus_gtfs_realtime)|GTFS/GTFS-JP|ODPT 기본|안내 서비스 사전 연락·품질 승인 등 개별 조건|
|[下津井電鉄株式会社（路線バス GTFS-RUライセンス版）](https://ckan.odpt.org/dataset/shimoden_shimoden_gtfs_static)|GTFS/GTFS-JP|기타 / GTFS-RU 확인|GTFS-RU·개별 조건·사전 절차 확인|
|[小豆島オリーブバス](https://ckan.odpt.org/dataset/shodoshima_olive_bus_alllines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[須崎市 市営バス](https://ckan.odpt.org/dataset/susaki_city_citybus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[立川市 くるりんバス](https://ckan.odpt.org/dataset/tachikawa_city_kururin_bus_alllines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[よしいバス](https://ckan.odpt.org/dataset/takasaki_city_yosiibus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[コミュニティバス（江戸バス）](https://ckan.odpt.org/dataset/tokyo_chuo_city_alldata)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[杉並区グリーンスローモビリティ](https://ckan.odpt.org/dataset/tokyo_suginami_city_green_slow_mobility)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[台東区コミュニティバス](https://ckan.odpt.org/dataset/tokyo_taito_city_megurin_ccby40)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[目黒区コミュニティバス](https://ckan.odpt.org/dataset/tokyu_bus_tokyubus_community_meguro_city)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[大田区コミュニティバス](https://ckan.odpt.org/dataset/tokyu_bus_tokyubus_community_ota_city)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[品川区コミュニティバス](https://ckan.odpt.org/dataset/tokyu_bus_tokyubus_community_shinagawa_city)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[土佐市ドラゴンバス](https://ckan.odpt.org/dataset/tosa_city_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[とさでん交通 空港連絡バス](https://ckan.odpt.org/dataset/tosaden_traffic_airportbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[とさでん交通 路線バス](https://ckan.odpt.org/dataset/tosaden_traffic_regularbus)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[川崎市バス](https://ckan.odpt.org/dataset/transportation_bureau_city_of_kawasaki_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[小金井市CoCoバス（野川・七軒家循環）](https://ckan.odpt.org/dataset/tsukuba_kankou_kotsu_co_co_bus_nogawa)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[宇野自動車（路線バス）](https://ckan.odpt.org/dataset/uno_bus_all_lines)|GTFS/GTFS-JP|기타 / GTFS-RU 확인|GTFS-RU·개별 조건·사전 절차 확인|
|[青森県青森市 コミュニティバス](https://ckan.odpt.org/dataset/urban_development_aomori_city_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[横浜市営バス](https://ckan.odpt.org/dataset/yokohama_municipal_bus)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|

## 버스 JSON 시간표 / 정류장 시간표 — 14개 항목

|공식 데이터셋 / 링크|형태|카탈로그 라이선스|확인 사항|
|---|---|---|---|
|[東京都交通局 バス時刻表](https://ckan.odpt.org/dataset/b_bus_timetable-toei)|버스 운행편 JSON|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[横浜市交通局 バス時刻表](https://ckan.odpt.org/dataset/b_bus_timetable-yokohamamunicipal)|버스 운행편 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[神奈川中央交通 バス時刻表](https://ckan.odpt.org/dataset/kanachu__b_bus_timetable)|버스 운행편 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[【提供終了】京王バス バス時刻表](https://ckan.odpt.org/dataset/keio_bus__b-bus_timetable)|버스 운행편 JSON|ODPT 기본|JSON 제공 종료; 현행 GTFS 대체 확인|
|[国際興業 バス時刻表](https://ckan.odpt.org/dataset/kokusai_kogyo_bus__b_bus_timetable)|버스 운행편 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[【提供終了】西東京バス バス時刻表](https://ckan.odpt.org/dataset/nishi_tokyo_bus__b-bus_timetable)|버스 운행편 JSON|ODPT 기본|JSON 제공 종료; 현행 GTFS 대체 확인|
|[【提供終了】小田急バス バス時刻表](https://ckan.odpt.org/dataset/odakyu_bus__b-bus_timetable)|버스 운행편 JSON|ODPT 기본|JSON 제공 종료; 현행 GTFS 대체 확인|
|[西武バス バス時刻表](https://ckan.odpt.org/dataset/seibu_bus__b-bus_timetable)|버스 운행편 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[相鉄バス バス時刻表](https://ckan.odpt.org/dataset/sotetsu_bus__b-bus_timetable)|버스 운행편 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東武バス バス時刻表](https://ckan.odpt.org/dataset/tobu_bus__b_bus_timetable)|버스 운행편 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|
|[東急バス バス時刻表](https://ckan.odpt.org/dataset/tokyu_bus__b-bus_timetable)|버스 운행편 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京都交通局 バス停時刻表](https://ckan.odpt.org/dataset/b_busstop_timetable-toei)|정류장 JSON|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[【提供終了】京王バス バス停時刻表](https://ckan.odpt.org/dataset/keio_bus__b-busstop_timetable)|정류장 JSON|ODPT 기본|JSON 제공 종료; 현행 GTFS 대체 확인|
|[東急バス バス停時刻表](https://ckan.odpt.org/dataset/tokyu_bus__b-busstop_timetable)|정류장 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|

## 선박 GTFS 전체 목록 — 23개 항목

|공식 데이터셋 / 링크|형태|카탈로그 라이선스|확인 사항|
|---|---|---|---|
|[マルエーフェリー フェリー関連情報](https://ckan.odpt.org/dataset/a_line_ferry_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[備後商船 フェリー関連情報](https://ckan.odpt.org/dataset/bingo_shosen_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[富士急マリンリゾート フェリー関連情報](https://ckan.odpt.org/dataset/f_ferry_gtfs-fujikyumarineresort)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[羽幌沿海フェリー フェリー関連情報](https://ckan.odpt.org/dataset/f_ferry_gtfs-haboroenkaiferry)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[日豊汽船 フェリー関連情報](https://ckan.odpt.org/dataset/f_ferry_gtfs-nippokisen)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[酒田市定期航路事業所 フェリー関連情報](https://ckan.odpt.org/dataset/f_ferry_gtfs-sakataferryoffice)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[富士山清水港クルーズ フェリー関連情報](https://ckan.odpt.org/dataset/f_ferry_gtfs-shimizucruise)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[阪九フェリー株式会社](https://ckan.odpt.org/dataset/hankyu_ferry_schedul_hankyu)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[姫島村（大分県） フェリー関連情報](https://ckan.odpt.org/dataset/himeshima_vill_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[斎島汽船 フェリー関連情報](https://ckan.odpt.org/dataset/itsukishima_kisen_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[桜島フェリー定期航路](https://ckan.odpt.org/dataset/kagoshima_city_maritime_bureau_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[九商フェリー フェリー関連情報](https://ckan.odpt.org/dataset/kyusho_ferry_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[丸文松島汽船 フェリー関連情報](https://ckan.odpt.org/dataset/marubun_kisen_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[株式会社名門大洋フェリー](https://ckan.odpt.org/dataset/meimon_taiyo_ferry_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[オクシリアイランドフェリー](https://ckan.odpt.org/dataset/okushiri_island_ferry_okushiri_esashi_ferry_route)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[四国開発フェリー株式会社（オレンジフェリー）](https://ckan.odpt.org/dataset/orange_ferry_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[三和商船株式会社](https://ckan.odpt.org/dataset/sanwa_merchant_vessel_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[周防灘フェリー フェリー関連情報](https://ckan.odpt.org/dataset/suonada_ferry_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[須崎市 市営巡航船](https://ckan.odpt.org/dataset/susaki_city_cityferry)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[種子屋久高速船 フェリー関連情報](https://ckan.odpt.org/dataset/taneyaku_kousokusen_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東海汽船](https://ckan.odpt.org/dataset/tokai_kisen_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[TOKYO CRUISE](https://ckan.odpt.org/dataset/tokyo_cruise_ship_all_lines)|GTFS/GTFS-JP|CC BY 4.0|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[宇和島運輸株式会社](https://ckan.odpt.org/dataset/uwajima_unyu_all_lines)|GTFS/GTFS-JP|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|

## 항공 시간표 — 3개 항목

ANA는 국내/국제선, JAL은 국내선, TIAT는 하네다 국제선 시간표가 명시돼 있다. 공항 실시간 출도착과 정적 스케줄을 구분하고 제공 범위 전체성을 별도 확인한다.

|공식 데이터셋 / 링크|형태|카탈로그 라이선스|확인 사항|
|---|---|---|---|
|[全日空 フライト時刻表](https://ckan.odpt.org/dataset/a_flightschedule-ana)|항공 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[日本航空 フライト時刻表](https://ckan.odpt.org/dataset/a_flightschedule-jal)|항공 JSON|ODPT 기본|최신 자원·유효기간·개별 조건은 도입 전 확인|
|[東京国際空港ターミナル フライト時刻表](https://ckan.odpt.org/dataset/a_flightschedule-tiat)|항공 JSON|챌린지 제한|챌린지2026 범위, 장기 내장 배포 별도 확인|

## 재확인 방법과 검증 기록

- 공식 [열차 시간표 JSON 목록](https://ckan.odpt.org/dataset/?tags=列車時刻表-train_timetable), [역 시간표 JSON 목록](https://ckan.odpt.org/dataset/?tags=駅時刻表-station_timetable), [GTFS 전체 목록](https://ckan.odpt.org/dataset/?res_format=GTFS%2FGTFS-JP)을 다시 읽는다. 페이지를 끝까지 확인하고 URL로 중복 제거한다. 개별 데이터셋의 라이선스 칸뿐 아니라 본문과 리소스 설명도 읽는다.
- 날짜/버전이 여러 개인 자료는 현행/차기/과거 자원을 구분하고 ZIP 실제 calendar·stop_times·노선·발착 근거를 추가 검사한 뒤 앱 후보로 확정한다. 이번에는 이를 전수 수행하지 않았다.
- 수집125GTFS + JSON36 + 키워드 추가정적6 =167개 URL, 주 수집 상세페이지 실패0, ‘時刻表’58건 교차 확인. 추가 실시간 전용5개는 별도 확인 후 제외했다. 자료의 종료/중복과 회사 수를 섞지 않도록 점검했다.
- 문서/진행 기록만 변경했다. 앱 코드·시간표·키/토큰·버전·빌드·배포는 변경하지 않아 Flutter 분석/테스트는 실행하지 않았다. 공개 메타데이터 읽기 명령 종료 및 잔여 작업 프로세스를 확인한다.

