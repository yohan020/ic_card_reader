# 남은 88개 노선 추가 조사

- 확인일: 2026-10-29. 48개 운영사·88개 운영사/법정 노선 조합 전부를 추가 검색·검토했다. 앱 구현/배포/사업자 문의는 하지 않았다.
- 결과: 명시적 미지원 25, 지불수단 기준 미지원 추정 35, 접속역 한정 일부 지원 11, 지원 0, 확인 필요 17.
- 위 숫자/표는 잔여39개 goal까지 반영한 최신 상태다. 이 단계 직후 결과 명시23/추정15/일부11/확인필요39는 followup-88.json과 followup88Audit의 당시 상태에 보존한다. [goal 진행](GOAL_REMAINING_39.md) 참조.
- 검색 질의 111개 / 메타데이터 30묶음. 홈페이지·FAQ·링크·첨부·공식 역 목록도 별도 대조했다. 검색/후보 URL은 판정 근거 자체가 아니다.
- **일부 지원 11건은 전선/역간 여행 지원 확인이 아니다.** 공용 접속역에서 해당 운영사의 직접 승하차 단말이 대상임을 법정 노선에 연결한 것이다. 예를 들어 도부 노다선은 가스카베만 대상이며 오미야·가시와까지 터치 승차 가능하다는 뜻이 아니다. 한 역만 있는 노선은 그 노선 내부의 EMV 역간 여행을 구성할 수 없다.
- 명시적 미지원 중 폐쇄형 역 목록 대조 21건은 해당 운영사·법정 노선에 대상 승하차 역이 없다는 뜻이다. 그 선로를 포함하는 통과 여행이 금지라는 판단은 아니다.
- 법정 노선상 대상 접속역만 있는 일부 지원은 해당 노선의 역간 여행 지원을 뜻하지 않는다. EMV 승차·하차 가능 역을 표시한 것이며 통과 경로 허용 여부와 다르다.
- 폐쇄형 대상 역 목록의 미지원은 해당 운영사·노선에서 직접 승하차 가능한 대상 역이 없다는 뜻이다. 타사 같은 이름 역의 단말은 이전하지 않는다.
- 공식 사이트 접근 실패·정기권/상점/특별열차만의 결제 제한은 일반 노선 전체 미지원 근거로 사용하지 않는다.
- 가격이 오래된 FAQ가 섞인 경우 결제 FAQ의 현행성 한계를 함께 기록한다. 문의·현장 단말 실증은 하지 않았다.

| 운영사 | 노선 | 종전 | 추가 조사 후 | 대상 역/근거 |
|---|---|---|---|---|
| ラクテンチ | 別府ラクテンチケーブル線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-001](DECISIONS.md) |
| 阿武隈急行 | 阿武隈急行線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-028](DECISIONS.md) |
| 鞍馬寺 | 鞍馬山鋼索鉄道 | 확인 필요 | 확인 필요 | [D-G39-002](DECISIONS.md) |
| 伊賀鉄道 | 伊賀線 | 확인 필요 | 확인 필요 | [D-G39-003](DECISIONS.md) |
| 一畑電車 | 大社線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-004](DECISIONS.md) |
| 一畑電車 | 北松江線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-004](DECISIONS.md) |
| 一般財団法人青函トンネル記念館 | 青函トンネル竜飛斜坑線 | 확인 필요 | 확인 필요 | [D-G39-005](DECISIONS.md) |
| 横浜シーサイドライン | 金沢シーサイドライン | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-034](DECISIONS.md) |
| 関東鉄道 | 常総線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-006](DECISIONS.md) |
| 関東鉄道 | 竜ヶ崎線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-006](DECISIONS.md) |
| 紀州鉄道 | 紀州鉄道線 | 확인 필요 | 확인 필요 | [D-G39-007](DECISIONS.md) |
| 京成電鉄 | 松戸線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-008](DECISIONS.md) |
| 京福電気鉄道 | 鋼索線 | 확인 필요 | 미지원 - 명시적 확인 | [D-F-026](DECISIONS.md) |
| 近江鉄道 | 多賀線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-030](DECISIONS.md) |
| 近江鉄道 | 八日市線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-030](DECISIONS.md) |
| 近江鉄道 | 本線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-030](DECISIONS.md) |
| 九州旅客鉄道 | 吉都線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-001](DECISIONS.md) |
| 九州旅客鉄道 | 久大線 | 확인 필요 | 일부 지원 | 久留米 / [D-F-002](DECISIONS.md) |
| 九州旅客鉄道 | 宮崎空港線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-003](DECISIONS.md) |
| 九州旅客鉄道 | 後藤寺線 | 확인 필요 | 일부 지원 | 新飯塚 / [D-F-004](DECISIONS.md) |
| 九州旅客鉄道 | 佐世保線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-005](DECISIONS.md) |
| 九州旅客鉄道 | 三角線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-006](DECISIONS.md) |
| 九州旅客鉄道 | 指宿枕崎線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-007](DECISIONS.md) |
| 九州旅客鉄道 | 大村線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-008](DECISIONS.md) |
| 九州旅客鉄道 | 筑肥線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-009](DECISIONS.md) |
| 九州旅客鉄道 | 長崎線 | 확인 필요 | 일부 지원 | 鳥栖 / [D-F-010](DECISIONS.md) |
| 九州旅客鉄道 | 唐津線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-011](DECISIONS.md) |
| 九州旅客鉄道 | 日田彦山線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-012](DECISIONS.md) |
| 九州旅客鉄道 | 日南線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-013](DECISIONS.md) |
| 九州旅客鉄道 | 日豊線 | 확인 필요 | 일부 지원 | 小倉・西小倉 / [D-F-014](DECISIONS.md) |
| 九州旅客鉄道 | 肥薩線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-015](DECISIONS.md) |
| 九州旅客鉄道 | 豊肥線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-016](DECISIONS.md) |
| 高松琴平電気鉄道 | 琴平線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-037](DECISIONS.md) |
| 高松琴平電気鉄道 | 志度線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-037](DECISIONS.md) |
| 高松琴平電気鉄道 | 長尾線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-037](DECISIONS.md) |
| 阪堺電気軌道 | 阪堺線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-031](DECISIONS.md) |
| 阪堺電気軌道 | 上町線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-031](DECISIONS.md) |
| 皿倉登山鉄道 | 帆柱ケーブル線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-009](DECISIONS.md) |
| 山形鉄道 | フラワー長井線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-032](DECISIONS.md) |
| 四国ケーブル | 八栗ケーブル | 확인 필요 | 확인 필요 | [D-G39-010](DECISIONS.md) |
| 四日市あすなろう鉄道 | 内部線 | 확인 필요 | 확인 필요 | [D-G39-011](DECISIONS.md) |
| 四日市あすなろう鉄道 | 八王子線 | 확인 필요 | 확인 필요 | [D-G39-011](DECISIONS.md) |
| 鹿島臨海鉄道 | 大洗鹿島線 | 확인 필요 | 미지원 - 명시적 확인 | [D-G39-012](DECISIONS.md) |
| 若桜鉄道 | 若桜線 | 확인 필요 | 확인 필요 | [D-G39-013](DECISIONS.md) |
| 秋田内陸縦貫鉄道 | 秋田内陸線 | 확인 필요 | 확인 필요 | [D-G39-014](DECISIONS.md) |
| 十国峠 | 十国鋼索線 | 확인 필요 | 확인 필요 | [D-G39-015](DECISIONS.md) |
| 小湊鐵道 | 小湊鐵道線 | 확인 필요 | 확인 필요 | [D-G39-016](DECISIONS.md) |
| 上田電鉄 | 別所線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-017](DECISIONS.md) |
| 上毛電気鉄道 | 上毛線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-038](DECISIONS.md) |
| 真岡鐵道 | 真岡線 | 확인 필요 | 미지원 - 명시적 확인 | [D-G39-018](DECISIONS.md) |
| 水間鉄道 | 水間線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-019](DECISIONS.md) |
| 青い森鉄道 | 青い森鉄道線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-033](DECISIONS.md) |
| 多摩都市モノレール | 多摩都市モノレール線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-020](DECISIONS.md) |
| 大井川鐵道 | 井川線 | 확인 필요 | 확인 필요 | [D-G39-021](DECISIONS.md) |
| 丹後海陸交通 | 天橋立鋼索鉄道 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-022](DECISIONS.md) |
| 筑波観光鉄道 | 筑波山鋼索鉄道線 | 확인 필요 | 확인 필요 | [D-G39-023](DECISIONS.md) |
| 銚子電気鉄道 | 銚子電気鉄道線 | 확인 필요 | 확인 필요 | [D-G39-024](DECISIONS.md) |
| 津軽鉄道 | 津軽鉄道線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-025](DECISIONS.md) |
| 天竜浜名湖鉄道 | 天竜浜名湖線 | 확인 필요 | 미지원 - 명시적 확인 | [D-F-027](DECISIONS.md) |
| 土佐くろしお鉄道 | 阿佐線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-026](DECISIONS.md) |
| 土佐くろしお鉄道 | 宿毛線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-026](DECISIONS.md) |
| 土佐くろしお鉄道 | 中村線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-026](DECISIONS.md) |
| 島原鉄道 | 島原鉄道線 | 확인 필요 | 확인 필요 | [D-G39-027](DECISIONS.md) |
| 東武鉄道 | 宇都宮線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-017](DECISIONS.md) |
| 東武鉄道 | 越生線 | 확인 필요 | 일부 지원 | 坂戸 / [D-F-018](DECISIONS.md) |
| 東武鉄道 | 亀戸線 | 확인 필요 | 일부 지원 | 曳舟 / [D-F-019](DECISIONS.md) |
| 東武鉄道 | 桐生線 | 확인 필요 | 일부 지원 | 太田 / [D-F-020](DECISIONS.md) |
| 東武鉄道 | 佐野線 | 확인 필요 | 일부 지원 | 館林 / [D-F-021](DECISIONS.md) |
| 東武鉄道 | 小泉線 | 확인 필요 | 일부 지원 | 太田・館林 / [D-F-022](DECISIONS.md) |
| 東武鉄道 | 大師線 | 확인 필요 | 일부 지원 | 西新井 / [D-F-023](DECISIONS.md) |
| 東武鉄道 | 野田線 | 확인 필요 | 일부 지원 | 春日部 / [D-F-024](DECISIONS.md) |
| 東葉高速鉄道 | 東葉高速線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-028](DECISIONS.md) |
| 比叡山鉄道 | 比叡山鉄道線 | 확인 필요 | 확인 필요 | [D-G39-029](DECISIONS.md) |
| 肥薩おれんじ鉄道 | 肥薩おれんじ鉄道線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-029](DECISIONS.md) |
| 富士山麓電気鉄道 | 河口湖線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-030](DECISIONS.md) |
| 富士山麓電気鉄道 | 大月線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-030](DECISIONS.md) |
| 名古屋ガイドウェイバス | ガイドウェイバス志段味線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-031](DECISIONS.md) |
| 名古屋鉄道 | 羽島線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 名古屋鉄道 | 蒲郡線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 名古屋鉄道 | 三河線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 名古屋鉄道 | 瀬戸線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 名古屋鉄道 | 知多新線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 名古屋鉄道 | 築港線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 名古屋鉄道 | 津島線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 名古屋鉄道 | 豊川線 | 확인 필요 | 미지원 - 명시적 확인 | 대상 역 없음 / [D-F-025](DECISIONS.md) |
| 由利高原鉄道 | 鳥海山ろく線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-G39-032](DECISIONS.md) |
| 立山黒部貫光 | 鋼索線 | 확인 필요 | 미지원 - 지불수단 안내 기준 추정 | [D-F-035](DECISIONS.md) |
| 流鉄 | 流山線 | 확인 필요 | 확인 필요 | [D-G39-033](DECISIONS.md) |

## 48개 운영사별 확인 범위

### ラクテンチ

- 2026-10-29 / guidance_found_but_inconclusive
- 유원지 입장권 결제 FAQ와 케이블 승차를 분리해야 한다. 케이블 독립 EMV 여부를 확인할 안내가 여전히 부족하다.
- 조회 기록: [search-000.json](followup-88-searches/search-000.json), [search-018.json](followup-88-searches/search-018.json), [search-019.json](followup-88-searches/search-019.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://rakutenchi.jp/guidance/faq/)

### 阿武隈急行

- 2026-10-29 / official_guidance_read
- 정리권과 운임함 납부를 설명한 일반 승차 안내 및 공식 FAQ의 표 구매 절차를 대조했다. EMV 직접 승차 안내는 없어 지불수단 기준 추정이다. 교통IC 불가 문구만의 판정은 아니다.
- 조회 기록: [search-000.json](followup-88-searches/search-000.json), [search-015.json](followup-88-searches/search-015.json)
- 채택 출처: [F-006](https://www.abukyu.co.jp/wp-content/uploads/2026/07/%E3%83%AF%E3%83%B3%E3%83%9E%E3%83%B3%E4%B9%97%E9%99%8D%E6%A1%88%E5%86%85.pdf), [F-017](https://www.abukyu.co.jp/quest/)

### 鞍馬寺

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 입산 안내는 케이블 기부금과 이용 조건만 안내한다. 현금·카드 등 지불수단 목록이 없어 확인 필요를 유지한다.
- 조회 기록: [search-000.json](followup-88-searches/search-000.json), [search-018.json](followup-88-searches/search-018.json), [search-019.json](followup-88-searches/search-019.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://kuramadera.or.jp/nyuzan.html)

### 伊賀鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 2025-02-01 IC 이용 가이드와 2026 공지를 대조했으나 IC 이용·온라인 정기권 구매 설명만 확인했다. 일반 승차 전체의 EMV 여부를 배제할 종합 안내가 부족하다.
- 조회 기록: [search-000.json](followup-88-searches/search-000.json), [search-018.json](followup-88-searches/search-018.json), [search-025.json](followup-88-searches/search-025.json), [search-026.json](followup-88-searches/search-026.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.igatetsu.co.jp/igatetsu/wp-content/uploads/2025/01/20250201goannai.pdf)

### 一畑電車

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 무인화 공지와 전철 승차/지불수단을 추가 검색했으나 확인 가능한 제한은 특정 역·시간 또는 표 구매였다. 두 노선 전체의 직접 EMV 미지원으로 확대하지 않는다.
- 조회 기록: [search-001.json](followup-88-searches/search-001.json), [search-014.json](followup-88-searches/search-014.json), [search-015.json](followup-88-searches/search-015.json), [search-018.json](followup-88-searches/search-018.json), [search-026.json](followup-88-searches/search-026.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://railway.ichibata.co.jp/)

### 一般財団法人青函トンネル記念館

- 2026-10-29 / guidance_found_but_inconclusive
- 닷피 青函トンネル記念館의 케이블 포함 표 안내와 공식 아오모리 관광 소개를 확인했다. 결제수단/개찰 방식이 분리되지 않았고 동명 타 시설과 혼동하지 않는다.
- 조회 기록: [search-001.json](followup-88-searches/search-001.json), [search-013.json](followup-88-searches/search-013.json), [search-015.json](followup-88-searches/search-015.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://aomori-tourism.com/spot/detail_68.html)

### 横浜シーサイドライン

- 2026-10-29 / official_guidance_read
- 현행 일반 운송 규정 제4조는 현금·특인 결제 및 별도 PASMO 규칙을 정한다. 일반 승차권 안내와 대조해 직접 EMV 미지원으로 추정한다. 현금만이라고 단정하지 않는다.
- 조회 기록: [search-001.json](followup-88-searches/search-001.json)
- 채택 출처: [F-012](https://www.seasideline.co.jp/fare_ticket/document/pass_rule.pdf)

### 関東鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 철도 일반 승차권 및 PASMO 안내까지 열람했다. 일반 표 종류·IC 설명은 있지만 전체 운임 지불수단을 열거하지 않아 常総線·竜ヶ崎線을 미지원으로 확정/추정할 근거가 부족하다.
- 조회 기록: [search-001.json](followup-88-searches/search-001.json), [search-015.json](followup-88-searches/search-015.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.kantetsu.co.jp/train/ticket), [2](https://www.kantetsu.co.jp/train/iccard)

### 紀州鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 철도 페이지 및 일반 승차·지불수단을 추가 검색했다. 종이표·운임 정보만으로 현행 전체 결제수단을 확정할 수 없어 확인 필요다.
- 조회 기록: [search-002.json](followup-88-searches/search-002.json), [search-013.json](followup-88-searches/search-013.json), [search-025.json](followup-88-searches/search-025.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://kitetsu.jp/railway/)

### 京成電鉄

- 2026-10-29 / guidance_found_but_inconclusive
- 松戸線을 명시해 EMV와 일반 승차 안내를 재검색했다. 타 노선 공통 안내의 적용 범위가 여전히 불명확하다. 광보 인터뷰 보도는 보조 단서로만 보관하고 직접 공식 자료 기준을 유지했다.
- 조회 기록: [search-002.json](followup-88-searches/search-002.json), [search-016.json](followup-88-searches/search-016.json), [search-023.json](followup-88-searches/search-023.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.keisei.co.jp/news/)

### 京福電気鉄道

- 2026-10-29 / official_guidance_read
- 케이블·로프웨이는 현금만 결제 가능하다는 FAQ 답변을 확인했다. 교통IC 불가만을 확대 해석한 판정이 아니다. 본문 일부 운임은 구형이므로 운임 금액을 사용하지 않는다. 嵐電 및 별도 회사 叡山電鉄와 구분한다.
- 조회 기록: [search-002.json](followup-88-searches/search-002.json), [search-016.json](followup-88-searches/search-016.json)
- 채택 출처: [F-004](https://www.keifuku.co.jp/cms/eizan_howto/)

### 近江鉄道

- 2026-10-29 / official_guidance_read
- 2026-03-01 개정 일반 승차 안내에서 ICOCA 잔액·현금 정리권 방식 및 일반 종이표 종료를 확인했다. 직접 EMV는 안내되지 않아 미지원 추정이다. iCONPASS 온라인 카드 구매를 직접 승차로 보지 않는다.
- 조회 기록: [search-002.json](followup-88-searches/search-002.json), [search-025.json](followup-88-searches/search-025.json)
- 채택 출처: [F-008](https://www.ohmitetudo.co.jp/railway/icoca-2025/)

### 九州旅客鉄道

- 2026-10-29 / official_pdf_and_map_station_scope_read
- 공식 2026-09-18 시행 PDF와 현행 지도·FAQ를 대조했다. 92개 대상 역을 N02와 연결해 4개 노선은 접속역 한정 일부 지원, 나머지 12개는 대상 승하차 역 없음으로 분리했다. 통과 경로 이용 가능성과는 다른 판정이다.
- 조회 기록: [station-scope-review.json](followup-88-searches/station-scope-review.json)
- 채택 출처: [F-001](https://www.jrkyushu.co.jp/railway/touch/pdf/news260908_1.pdf)

### 高松琴平電気鉄道

- 2026-10-29 / official_guidance_read
- 2026-08-26 추기가 있는 일반 승차 개정은 현금 정산·디지털 화면 제시표·계속 제공하는 IruCa/전국 교통IC를 설명한다. 직접 EMV는 없어 미지원 추정이다. QR로 표를 사서 보여주는 방식은 직접 터치와 다르다.
- 조회 기록: [search-003.json](followup-88-searches/search-003.json), [search-027.json](followup-88-searches/search-027.json)
- 채택 출처: [F-015](https://www.kotoden.co.jp/publichtm/kotoden/new/2026/press20260819.pdf)

### 阪堺電気軌道

- 2026-10-29 / official_search_index_answer
- 공식 일반 승차 안내의 검색 색인에 현금·교통IC 지불수단 열거를 확인했다. 직접 본문은 503이어서 색인 확인과 구분하고 미지원 추정으로만 분류한다.
- 조회 기록: [search-003.json](followup-88-searches/search-003.json), [search-027.json](followup-88-searches/search-027.json)
- 채택 출처: [F-009](https://www.hankai.co.jp/guide/howto/)

### 皿倉登山鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 일반 FAQ·운임·단체 양식을 구분해 확인했다. 현금 한정은 단체 신청이나 2026-01-01 특정 시간대에 한정되어 일반 케이블 전체로 확대하지 않았다.
- 조회 기록: [search-003.json](followup-88-searches/search-003.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.sarakurayama-cablecar.co.jp/faq/), [2](https://www.sarakurayama-cablecar.co.jp/fare/)

### 山形鉄道

- 2026-10-29 / official_guidance_read
- 일반 승차 가이드는 현금·승차권·정기권 준비와 운임함 정산을 설명한다. 현재 사이트에서 연결하는 첨부자료와 앱 표 구매 안내를 대조해 직접 EMV 미지원으로 추정한다.
- 조회 기록: [search-003.json](followup-88-searches/search-003.json), [search-012.json](followup-88-searches/search-012.json), [search-016.json](followup-88-searches/search-016.json), [search-019.json](followup-88-searches/search-019.json)
- 채택 출처: [F-010](https://flower-liner.jp/wp/wp-content/uploads/2025/01/norikata.pdf)

### 四国ケーブル

- 2026-10-29 / guidance_found_but_inconclusive
- 八栗 케이블 일반 결제수단을 추가 검색했으나 공식 본문을 확보하지 못했다. 관광 플랫폼의 카드 이용 가능도 직접 EMV 승차 근거가 아니다.
- 조회 기록: [search-004.json](followup-88-searches/search-004.json), [search-017.json](followup-88-searches/search-017.json), [search-024.json](followup-88-searches/search-024.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.shikoku-cable.co.jp/)

### 四日市あすなろう鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 IC 이용 PDF와 2026 시 자료를 추가 확인했지만 IC 안내는 전체 지불수단 목록이 아니다. 두 노선 일반 결제수단 범위가 불충분해 확인 필요다.
- 조회 기록: [search-004.json](followup-88-searches/search-004.json), [search-019.json](followup-88-searches/search-019.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://yar.co.jp/imgdata/202108061309294.pdf)

### 鹿島臨海鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 2018 아카이브의 다국어 정리권·운임함 안내를 찾았으나 현행성을 확정하지 못했다. 2026 운임표만으로 오래된 지불수단 안내를 최신으로 인증하지 않았다.
- 조회 기록: [search-004.json](followup-88-searches/search-004.json), [search-017.json](followup-88-searches/search-017.json), [search-022.json](followup-88-searches/search-022.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.rintetsu.co.jp/category/news/inform/page/40)

### 若桜鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 노선 일반 승차·현금·EMV를 추가 검색했다. 행사/관광 소개 외 적용 가능한 현행 지불수단 안내를 확보하지 못해 확인 필요다.
- 조회 기록: [search-004.json](followup-88-searches/search-004.json), [search-013.json](followup-88-searches/search-013.json), [search-016.json](followup-88-searches/search-016.json), [search-020.json](followup-88-searches/search-020.json), [search-021.json](followup-88-searches/search-021.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://wakatetsu.co.jp/)

### 秋田内陸縦貫鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 일반 운임표와 현금/카드 지불수단을 재검색했다. 관광열차/사전 표 구매와 일반 운임 결제를 분리할 현행 근거가 부족하다.
- 조회 기록: [search-005.json](followup-88-searches/search-005.json), [search-020.json](followup-88-searches/search-020.json), [search-021.json](followup-88-searches/search-021.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.akita-nairiku.com/fare/)

### 十国峠

- 2026-10-29 / guidance_found_but_inconclusive
- 현행 공식 케이블 운임·영업시간 페이지를 열람했다. 카드로 표 구매하는 방식과 직접 터치 승차 여부를 구분할 지불수단·개찰 안내가 없어 유지한다.
- 조회 기록: [search-005.json](followup-88-searches/search-005.json), [search-014.json](followup-88-searches/search-014.json), [search-017.json](followup-88-searches/search-017.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.jukkoku-cable.jp/guide/index.html)

### 小湊鐵道

- 2026-10-29 / additional_discovery_only
- 일반열차·원맨 승차와 지불수단을 추가 검색했다. 버스/정기권/트롤리의 제한을 일반 小湊鐵道線 전체로 확대할 근거가 없어 확인 필요다.
- 조회 기록: [search-005.json](followup-88-searches/search-005.json), [search-022.json](followup-88-searches/search-022.json), [search-024.json](followup-88-searches/search-024.json)

### 上田電鉄

- 2026-10-29 / guidance_found_but_inconclusive
- 우에다시 QR 승차 안내·운영사 IC/표 안내를 재대조했다. 별도 카드 결제와 직접 EMV 승차를 구분할 현행 일반 지불수단 목록 부족으로 유지한다.
- 조회 기록: [search-005.json](followup-88-searches/search-005.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.city.ueda.nagano.jp/soshiki/kotu/36632.html)

### 上毛電気鉄道

- 2026-10-29 / official_municipal_search_index_answer
- 시 교통정책과 운영임을 확인한 공식 교통포털의 2026 IC 도입 이후 안내를 색인 본문으로 읽었다. 현금/종이표와 IC/MaaS 승차 절차에 직접 EMV가 없어 추정으로 분류한다. 운영사 구형 현금 안내만으로 판단하지 않는다.
- 조회 기록: [search-006.json](followup-88-searches/search-006.json), [search-027.json](followup-88-searches/search-027.json)
- 채택 출처: [F-016](https://maebashimobility.jp/traffic/railroad/jomorailway_howtoride), [F-021](https://maebashimobility.jp/contact)

### 真岡鐵道

- 2026-10-29 / guidance_found_but_inconclusive
- 일반열차와 SL을 명시하여 추가 검색했다. 현금만이라는 공식 문구는 SL 구매 안내에서 확인되어 일반열차 전체 미지원 근거로 사용하지 않았다.
- 조회 기록: [search-006.json](followup-88-searches/search-006.json), [search-012.json](followup-88-searches/search-012.json), [search-022.json](followup-88-searches/search-022.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.moka-railway.co.jp/sl-guide/)

### 水間鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 원맨 승차/PiTaPa PDF를 재검색했다. 기존 자료가 오래되어 현재 일반열차 지불수단 전체를 나타내는지 확인이 부족하다.
- 조회 기록: [search-006.json](followup-88-searches/search-006.json), [search-020.json](followup-88-searches/search-020.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.suitetsu.com/train/infomation/image/train_infomation.pdf)

### 青い森鉄道

- 2026-10-29 / official_guidance_read
- 공식 일반 승차 안내는 정리권·승차권·운임함·잔돈 준비를 설명한다. 2026-03-14 역 안내는 신용카드를 창구의 정기권·회수권 구매로 한정한다. 두 안내를 대조해 직접 EMV는 미지원 추정이며 단순 IC 미지원 때문이 아니다.
- 조회 기록: [search-006.json](followup-88-searches/search-006.json)
- 채택 출처: [F-011](https://aoimorirailway.com/lang_jp/wanman/), [F-018](https://aoimorirailway.com/archives/top-side/eigyou?q=archives%2Ftop-side%2Feigyou)

### 多摩都市モノレール

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 FAQ 검색 색인은 표·PASMO 안내이나 실제 접속은 2026-10-29에도 서버 점검 화면이다. 최신 도입 여부를 배제할 충분한 지불수단 본문을 확보하지 못했다.
- 조회 기록: [search-007.json](followup-88-searches/search-007.json), [search-023.json](followup-88-searches/search-023.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.tama-monorail.co.jp/inquiry/faq/)

### 大井川鐵道

- 2026-10-29 / guidance_found_but_inconclusive
- 井川線을 명시하여 별도 조사했다. 2026 관광 상품화·표 사전구매 등 변화가 있어 대이가와 본선 원맨전차 FAQ를 대신 적용하지 않고 보류했다.
- 조회 기록: [search-007.json](followup-88-searches/search-007.json), [search-026.json](followup-88-searches/search-026.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://daitetsu.jp/newsrelease)

### 丹後海陸交通

- 2026-10-29 / guidance_found_but_inconclusive
- 2026-09 노선버스 EMV 도입은 확인되나 케이블과 다른 교통수단이다. 기존 시설별 결제표도 표 구매용이므로 케이블 직접 EMV 여부를 확정하지 않았다.
- 조회 기록: [search-007.json](followup-88-searches/search-007.json), [search-026.json](followup-88-searches/search-026.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.tankai.jp/routebus/), [2](https://www.tankai.jp/tw/about-us/available-payment-methods/)

### 筑波観光鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 케이블 운임과 일반 FAQ를 열람했다. 지급수단을 열거하지 않는 운임표·운행조건으로 미지원 추정하지 않고 유지한다.
- 조회 기록: [search-007.json](followup-88-searches/search-007.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://mt-tsukuba.com/cablecar-fare/), [2](https://mt-tsukuba.com/faq/)

### 銚子電気鉄道

- 2026-10-29 / additional_discovery_only
- 일반 승차 현금 안내를 추가 검색했으나 공식 현금 제한 단서는 상품 판매 또는 앱 패스 구매에 한정된다. 승차 전체에 확대하지 않는다.
- 조회 기록: [search-008.json](followup-88-searches/search-008.json), [search-014.json](followup-88-searches/search-014.json), [search-024.json](followup-88-searches/search-024.json)

### 津軽鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 일반열차로 좁혀 재검색했으나 현재 찾은 공식 카드 불가 문구는 2026-12 이후 스토브열차 안내다. 현재 일반열차를 확정하지 않는다.
- 조회 기록: [search-008.json](followup-88-searches/search-008.json), [search-022.json](followup-88-searches/search-022.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://tsutetsu.com/lp)

### 天竜浜名湖鉄道

- 2026-10-29 / official_guidance_read
- 역 승차권 구매 및 차내 운임 정산은 현금만 가능하다는 일반 승차 안내를 확인했다. 앱 승차권 사전 구매는 직접 EMV 승차와 다르다.
- 조회 기록: [search-008.json](followup-88-searches/search-008.json), [search-020.json](followup-88-searches/search-020.json), [search-021.json](followup-88-searches/search-021.json)
- 채택 출처: [F-005](https://www.tenhama.co.jp/about/geton/)

### 土佐くろしお鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 일반 운임·승차 안내와 QR 등 결제를 추가 검색했다. 공식 정기권 구매 제한 외 세 노선 일반 지불수단을 포괄하는 충분한 본문을 확보하지 못했다.
- 조회 기록: [search-008.json](followup-88-searches/search-008.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.tosakuro.com/fare-pass)

### 島原鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 FAQ 목록에서 개별 답변과 원맨 승차 링크를 따라갔으나 실제 열람은 유지보수 페이지였다. 철도·버스·페리 공통 메뉴의 문구를 철도에 확대하지 않았다.
- 조회 기록: [search-009.json](followup-88-searches/search-009.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.shimatetsu.co.jp/support/faq/), [2](https://www.shimatetsu.co.jp/railway/way/)

### 東武鉄道

- 2026-10-29 / official_html_station_scope_read
- 현행 구간·개별 대상 역 목록과 N02를 대조해 7개 노선의 접속역 한정 일부 지원과 宇都宮線의 대상 역 없음을 분리했다. 新栃木와 栃木를 혼동하지 않고 노선 전체 여행 지원으로 표시하지 않는다.
- 조회 기록: [search-009.json](followup-88-searches/search-009.json), [search-012.json](followup-88-searches/search-012.json), [station-scope-review.json](followup-88-searches/station-scope-review.json)
- 채택 출처: [F-002](https://www.tobu.co.jp/campaign/touch-payment/)

### 東葉高速鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 일반 승차권·IC 안내는 읽었지만 표 종류 목록은 전체 지불수단 목록이 아니다. 関東鉄道와 같은 기준으로 보수 검증하여 잠정 미지원 추정은 채택하지 않고 확인 필요를 유지한다.
- 조회 기록: [search-009.json](followup-88-searches/search-009.json), [search-023.json](followup-88-searches/search-023.json)
- 채택 출처: [F-014](https://www.toyokosoku.co.jp/ticket/regular), [F-020](https://www.toyokosoku.co.jp/ticket/iccard)

### 比叡山鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 현재 공식 도메인 sakamoto-cable.jp의 운임·시각표·앱 표 구매 안내를 확인했다. 카드 결제는 앱 구매이고 일반 케이블 직접 EMV 여부는 여전히 분리되지 않는다.
- 조회 기록: [search-009.json](followup-88-searches/search-009.json), [search-024.json](followup-88-searches/search-024.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://sakamoto-cable.jp/guide/), [2](https://sakamoto-cable.jp/asct/)

### 肥薩おれんじ鉄道

- 2026-10-29 / official_guidance_read
- 2025-01-22 창구 단말은 표 구매용이고 승하차 개찰용이 아님을 명시한다. 무인역·발매기·차내에서는 사용할 수 없다. 일반 승차 안내와 대조해 직접 EMV는 미지원 추정으로 분류한다. 단말 구매 제한을 회사 전체의 명시적 EMV 부인으로 과장하지 않는다.
- 조회 기록: [search-010.json](followup-88-searches/search-010.json)
- 채택 출처: [F-007](https://www.hs-orange.com/common/UploadFileOutput.ashx?c_id=3&flid=3189&id=982&sub_id=2), [F-022](https://www.hs-orange.com/hpkiji/pub/List.aspx?c_id=3&class_id=52&class_set_id=1)

### 富士山麓電気鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 공식 FAQ를 열람하고 일반 승차권·특급 구매 공지를 대조했다. 사전 카드 결제와 차내 상품 결제는 직접 EMV 이용 근거가 아니며 일반 두 노선 지불수단 목록이 부족하다.
- 조회 기록: [search-010.json](followup-88-searches/search-010.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.fujikyu-railway.jp/qanda/)

### 名古屋ガイドウェイバス

- 2026-10-29 / guidance_found_but_inconclusive
- 가이드웨이 고가 구간 적용 일반 승차·EMV를 재검색했다. 운영사 사이트는 403이고 시내버스 일반 안내를 자동 적용할 수 없어 확인 필요를 유지한다.
- 조회 기록: [search-010.json](followup-88-searches/search-010.json), [search-023.json](followup-88-searches/search-023.json), [search-025.json](followup-88-searches/search-025.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.guideway.co.jp/)

### 名古屋鉄道

- 2026-10-29 / official_html_station_scope_read
- 현행 howto의 16개 대상 역과 8개 노선의 N02 역 목록을 대조해 모두 교집합 0을 확인했다. 구형 FAQ 13역 목록을 대신 쓰지 않았으며 직접 승하차 가능 여부만 판정했다.
- 조회 기록: [search-010.json](followup-88-searches/search-010.json), [search-012.json](followup-88-searches/search-012.json), [station-scope-review.json](followup-88-searches/station-scope-review.json)
- 채택 출처: [F-003](https://www.meitetsu.co.jp/train/ticket_fare/touch_payment/howto/)

### 由利高原鉄道

- 2026-10-29 / guidance_found_but_inconclusive
- 일반열차 승차·지불수단을 추가 검색했으나 공식 쇼핑몰·여행상품 결제만 확인됐다. 鳥海山ろく線 일반 운임 미지원 근거로 사용하지 않았다.
- 조회 기록: [search-011.json](followup-88-searches/search-011.json), [search-013.json](followup-88-searches/search-013.json), [search-017.json](followup-88-searches/search-017.json), [search-021.json](followup-88-searches/search-021.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.obako5.com/)

### 立山黒部貫光

- 2026-10-29 / official_guidance_read
- 관계 운영사 간사이전력의 알펜루트 안내는 각 역에서 현금/카드로 표 구매·인도를 설명한다. 운영사 승차 안내와 대조해 立山·黒部 두 케이블의 직접 EMV 미지원으로 추정한다. 카드로 표 구매 가능과 구분한다.
- 조회 기록: [search-011.json](followup-88-searches/search-011.json)
- 채택 출처: [F-013](https://www.kurobe-dam.com/whatis/qa.html), [F-019](https://www.alpen-route.com/access_new/fare/ticket.html)

### 流鉄

- 2026-10-29 / guidance_found_but_inconclusive
- www 공식 일반표/정기표 안내를 재조회했으나 직접 요청은 시간초과/502였다. 공식 색인의 카드 불가 문구는 정기권 설명과 인접해 일반 승차 전체 범위가 충분히 확정되지 않았다.
- 조회 기록: [search-011.json](followup-88-searches/search-011.json), [search-014.json](followup-88-searches/search-014.json)
- 추가 조회 후보(범위 부족/접근 실패 포함): [1](https://www.ryutetsu.jp/guide/guide_2.html), [2](https://www.ryutetsu.jp/guide/guide_4.html)

## 역 목록 대조 기준

- JR규슈: 2026-09-18 시행 공식 PDF의 49/27/16/6개 역 구간을 현재 안내 지도와 교차 확인하고 중복 제거한 92역을 입력으로 보존했다. N02 노선별 역과 교집합을 계산했다.
- 도부: 현행 공식 구간/개별 역 안내를 N02 노선별 역과 대조했다. 宇都宮線의 新栃木와 대상인 栃木를 구분했다.
- 메이테쓰: 현행 howto의 16역을 우선하며 구형 FAQ의 13역과 혼동하지 않는다. 대상 8개 노선 모두 교집합 0이다.
