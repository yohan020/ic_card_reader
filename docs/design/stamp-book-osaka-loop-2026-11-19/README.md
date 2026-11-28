# JR 오사카 순환선 도장 그림

[JR 서일본 공식 노선 자료](https://www.jr-odekake.net/railroad/ticket/guide/assets/pdf/stipulation/2024/covenant2-03.pdf)의 본선 19역을 오사카역에서 후쿠시마 방면으로 도는 순서로 정리했다. 직통으로 이어지는 외부 노선은 포함하지 않는다. 소재는 주변 지역·시설을 연상시키는 앱 창작 그림으로, 공식 도장이나 방문 인증이 아니다.

내장 이미지 생성으로 역마다 그림을 한 장씩 제작한다. 기존 미도스지선과 같은 단색 인주 선화이며, 원형 틀·일본어 역명·수집 체크는 그림에 포함하지 않는다. 같은 역명이더라도 오사카 메트로의 자산을 재사용하지 않는다.

| 순서 | 역 | 소재 | 참고 |
| --- | --- | --- | --- |
| 1 | 오사카 (大阪) | 역의 거대한 아치 지붕 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |
| 2 | 후쿠시마 (福島) | 골목의 작은 카페 | 창작 소재 |
| 3 | 노다 (野田) | 도매시장의 생선 상자 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |
| 4 | 니시쿠조 (西九条) | 갈라지는 철길 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |
| 5 | 벤텐초 (弁天町) | 오사카항을 연상시키는 닻 | [지역·시설 참고](https://osaka-info.jp/experience/ja/osaka/spot/282) |
| 6 | 다이쇼 (大正) | 강을 오가는 작은 예인선 | [지역·시설 참고](https://osaka-info.jp/spot/rakugo-naniwa-cruise/) |
| 7 | 아시하라바시 (芦原橋) | 동네의 북 제작 문화 | [지역·시설 참고](https://www.jinken-osaka.jp/pdf/souzou/09/all.pdf) |
| 8 | 이마미야 (今宮) | 에비스 축제 복조리 | [지역·시설 참고](https://osaka-info.jp/event/imamiyaebisu-tokaebisu/) |
| 9 | 신이마미야 (新今宮) | 신세카이의 쿠시카쓰 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |
| 10 | 덴노지 (天王寺) | 시텐노지 오층탑 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |
| 11 | 데라다초 (寺田町) | 이름에서 착안한 논과 새싹 | 창작 소재 |
| 12 | 모모다니 (桃谷) | 이름에서 착안한 복숭아 | 창작 소재 |
| 13 | 쓰루하시 (鶴橋) | 골목의 야키니쿠 석쇠 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |
| 14 | 다마쓰쿠리 (玉造) | 구슬 장인에서 착안한 곡옥 | [지역·시설 참고](https://www.city.osaka.lg.jp/kensetsu/page/0000009691.html) |
| 15 | 모리노미야 (森ノ宮) | 철도 차량 정비 풍경 | [지역·시설 참고](https://www.westjr.co.jp/west_moves/move_05/) |
| 16 | 오사카조코엔 (大阪城公園) | 오사카성 천수각 | [지역·시설 참고](https://osaka-info.jp/special/dc/event/?theme%5B%5D=water) |
| 17 | 교바시 (京橋) | 지명에서 착안한 다리 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |
| 18 | 사쿠라노미야 (桜ノ宮) | 강변의 벚꽃 | [지역·시설 참고](https://osaka-info.jp/experience/ja/osaka/spot/458) |
| 19 | 덴마 (天満) | 덴마 기리코 유리 | [지역·시설 참고](https://www.westjr.co.jp/company/info/issue/bsignal/11_vol_136/area/index.html) |

## 파일과 범위

- `png/`: 생성 원본(투명 PNG). `webp/`: 비율을 유지해 변환한 512×344 투명 WebP.
- `generation.json`: 역별 프롬프트·소재 및 출처. `asset-check-v2.json`: 현재 출력 파일 크기와 SHA-256.
- [19역 비교용 미리보기](contact-sheet-v2.png) · [전체 묶음](osaka-loop-stamps-v2.zip): PNG 원본 19장과 WebP 19장.
- 앱 연결·IC 수집 확인은 [구현 기록](IMPLEMENTATION.md)에 별도 정리했다.

v2에서는 니시쿠조를 직선 본선과 오른쪽으로 휘는 분기선에 각각 두 줄 레일과 침목이 보이는 그림으로 다시 제작했다. 나머지 18역의 그림은 그대로다. 덴노지 오층탑 그림은 미도스지선에서도 사용하지만, 운영사별 역 ID와 수집 기록은 공유하지 않는다.

개별 투명 PNG 19장과 512×344 투명 WebP 19장을 검증했다. v1 ZIP과 그림 파일은 비교용으로 보존한다.
