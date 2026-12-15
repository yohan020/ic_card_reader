# 별칭 후속 감사 큐 — 회사기록 완료와 분리

**최신21차 우선 적용:** [JR 구간대조](JR_SERVICE_REVIEW_21.md)에서14관찰 추가/7범위 보강하여267관찰/본문258/혼합9. 仙台공항의JR도호쿠 구성267,常磐각역254,中央総武255~256,上野東京257~260,湘南新宿261~264,中央/総武빠름265~266은 이미 병합했다. 福北/若松/原田/宇都宮/徳島/牟岐7건도 근거보강했다. 아래 이력의 ‘미병합’ 언급보다 최신 결과를 우선하며, JR직통 나머지 법정 구성/지방애칭 현재성·JR宝塚 구성·仙石東北/秋田/山形은 남는다.全전수/앱승인 아님. [인수](TWENTY_FIRST_HANDOFF.md).

2026-11-02 Goal20차 스냅샷.176회사/596등록노선의한정대조기록은완료했지만전수별칭감사는미완료다. [회사정확형후속](CANDIDATE_FOLLOWUP_20.md)에서12개추가해253관찰/본문244/혼합9다.14개정확후보는독립형미확보/상품·공유문맥한계로현재판정을기록했다.앱/UI/검색/지원판정/버전/배포변경없음.

## A. 남은 검색발췌/혼합9관찰

각관찰의followupChecks에이번접근결과/한계/보류이유를구조화했다. 접근실패는명칭부재나미지원의근거가아니다.본문이있는별도표기/공유브랜드도정확한명칭·법정경계·계약기간을대신입증하지않는다.

|관찰ID|회사 / 관찰명 / 등록선|현재보류이유|이번확인출처와실제결과|
|---|---|---|---|
|ALIAS-027|伊予鉄道 / 伊予鉄 / 회사서비스|shared_brand_legal_attribution_pending: 현행웹은그룹/철도/버스가伊予鉄안내를공유한다.법인伊予鉄道/伊予鉄バス를같은회사로합치지않으며철도운영사단독약칭의명시정의는이번미확보.|[primary_body_shared_brand](https://www.iyotetsu.co.jp/railbus/) · [primary_body_legal_rail_company](https://www.iyotetsu.co.jp/group/group/officers/iyorail.html) · [primary_body_two_legal_companies](https://www.iyotetsu.co.jp/whatsnew/2026/0107.html)|
|ALIAS-032|上毛電気鉄道 / 上電 / 회사서비스|definition_pdf_body_unavailable: 규약검색발췌의직접정의는유지하나PDF본문미회수.2026친구회본문上電사용은추가확인했어도정의본문이회수된것으로승격하지않음.|[cache_miss](https://jomorailway.com/supporters/kiyaku20230610.pdf) · [tool_unavailable](https://www.jomorailway.com/supporters/kiyaku20230610.pdf) · [primary_body_current_usage](https://jomorailway.com/supporters/index.htm)|
|ALIAS-088|南海電気鉄道 / 汐見橋線 / 高野線|exact_spelling_body_pending: 2026시각표는高野線（汐見橋方面）/현행목록은高野線부분으로안내.정확형汐見橋線은과거PDF표제만으로본문승격하지않음.|[primary_body_different_exact_heading](https://kensaku.nankai.co.jp/sp/T5?USR=PC&d=1&dw=0&slCode=308-0) · [primary_body_koya_partial_section](https://www.nankai.co.jp/traffic/railway.html?line=shiomibashi_line) · [pdf_zero_extracted_lines](https://www.nankai.co.jp/traffic/jikoku/pdf/shiomibashi_2/k_01.pdf)|
|ALIAS-158|京成電鉄 / 成田スカイアクセス / 成田空港線|large_document_body_unavailable: 2018요람51,625,527바이트로본문제한.線접미사있음/없음의각기존근거와노선/열차차이를유지.|[tool_size_limit_51625527_bytes](https://www.keisei.co.jp/keisei/tetudou/joy_keisei/pdf/youran2018.pdf)|
|ALIAS-160|名古屋市 / 名城線 / 2号線名城線|legal_component_extent_pending: 백년사21,813,880바이트로본문미회수.현재여객名城線/名港線안내를법정2/4호전체경계확정으로확대하지않음.|[tool_size_limit_21813880_bytes](https://www.kotsu.city.nagoya.jp/pdf/100th/名古屋市営交通百年史%20%20第２編%20%20第４章%20%20地下鉄事業.pdf)|
|ALIAS-161|名古屋市 / 名城線 / 4号線名城線|legal_component_extent_pending: 백년사21,813,880바이트로본문미회수.현재여객名城線/名港線안내를법정2/4호전체경계확정으로확대하지않음.|[tool_size_limit_21813880_bytes](https://www.kotsu.city.nagoya.jp/pdf/100th/名古屋市営交通百年史%20%20第２編%20%20第４章%20%20地下鉄事業.pdf)|
|ALIAS-176|多摩都市モノレール / 多摩モノレール / 多摩都市モノレール線|current_body_timeout: 과거도쿄도공식명칭대응/2025직원발언은유지.이번현재역안내본문timeout을부재/연장구간포함근거로해석하지않음.|[timeout](https://www.tama-monorail.co.jp/monorail/station/tama-center/fare.html) · [timeout](https://www.tama-monorail.co.jp/monorail/)|
|ALIAS-182|銚子電気鉄道 / 銚子電鉄 / 회사서비스|body_access_forbidden: 공식회사페이지발췌는유지.본문접근제한을회피하거나법인명정의본문확보라고표현하지않음.|[http_403](https://www.choshi-dentetsu.jp/railway/1815/)|
|ALIAS-183|銚子電気鉄道 / 犬吠崖っぷちライン / 銚子電気鉄道線|term_extension_unverified: 2025공지는2026-03말예정기간/검색시각표노출은있으나연장확정본문미확보.무기한현행명승인금지.|[http_403](https://www.choshi-dentetsu.jp/news/7117/) · [http_403](https://www.choshi-dentetsu.jp/timetable/)|

## B. 관찰배열 미병합 서술후보

[02~04의45회사](PROSE_MERGE_18.md)는행별신규13/기존재사용/보류/상품등제외의처리위치를연결했다.회사약칭의최신후속은[정확후보26개판정](CANDIDATE_FOLLOWUP_20.md)을우선한다.小田急/京王/京成/西武/京急3형/阪堺2형/岳鉄/京福電鉄/すいてつ는242~253에추가했으므로계속미병합이라고기록하지않는다.14미확보는부재판정이아니며같은상품검색을무한반복할필요도없다. 京王新線부분·札幌법인/서비스·岡電현행철도귀속·市内/郊外·ライトライン층위는별도범위감사가남았다. 愛環(Aikan)線을괄호삭제형愛環線확인으로부풀리지않는다.

[05~08의58회사](PROSE_MERGE_19.md)도각행의처리위치를연결했다.02~08합계103회사행과원본문서의일대일대조를Node로검증.신규21의구간/과거명/회사·서비스/시스템층위는대장에병합했지만**표의보류는그대로남는다.** 다음은두처리표잔여열의정확이름·법정경계·현행성을종료대조한다. 회사기록큐0/서술처리표존재는전수완료나별칭부재인증이아니다.

- 회사정확형은Goal20후속표의12추가/14현재근거판정으로추적한다.범위감사다음대상은기관서비스귀속 熊本市電/鹿児島市電/札幌市営地下鉄/仙台市地下鉄·札幌법인社団/財団차이·岡電철도문맥이다.14미확보는유의미한공식대체자료가있을때재검토하며회사큐0/새관찰수로지우지않음.
- 케이블/시스템·범위: 御岳山/高尾山ケーブルカー,黒部トロッコ電車,嵯峨野노선서비스,あすなろう線2법정선,箱根登山電車8.9km강조vs15.0km법정·별도케이블,こあら号시스템/차량층위,江ノ電노선서비스.
- JR구성/여객범위: JR宝塚線의東海道大阪~尼崎,仙台空港アクセス線의JR東北仙台~名取 구성ID,徳島선법정경계vs서비스,牟岐선이관후현재구간,JR규슈나머지지방애칭/若松구간. 福北ゆたか線가고시마구성은241추가했으므로미병합으로남기지않음.
- 분류/현재성: 広電市内線·이요테쓰市内/郊外·고베みどりのUライン의현재서비스/역사슬로건·명명권기간·등록밖선구와서비스차이. 모든옛자료/운휴공지에서현재별칭·결제지원판정을추론하지않음.

## C. 범위/현행성 및 잔여후보

- [대조10](COMPANY_REVIEW_10.md)의JR추가계통/지방애칭(湘南新宿/上野東京/아키타·야마가타/中央総武등),도큐법정서비스경계·과거법인/직통구별.
- [대조11](COMPANY_REVIEW_11.md)의하코다테2/5계통vs4법정선·도야마철도/궤도/환경선vs차량명·시오미바시정확형/고야산케이블접미사·레트로명명권기간.
- [대조12](COMPANY_REVIEW_12.md)의나고야2/4호법정경계·홋카이도本線접미사/일부애칭범위·아케테쓰/요테쓰 공식안내단축형과독립정의근거 차이.
- 기존106후보중4미연결은 [개별평가](CANDIDATE_REVIEW.md)에이미사유를보존했다.정식명자체2/리아스동철자범위차이1/하치노헤공식이름미확보1을다시확정별칭으로만들지않는다.
- 모든수동문서행의미확정사항과최신근거를교차하여종료판정을기록한다. 회사큐0/본문수준만으로 wholeSurveyComplete 또는 appReady를true로바꾸지않는다.

