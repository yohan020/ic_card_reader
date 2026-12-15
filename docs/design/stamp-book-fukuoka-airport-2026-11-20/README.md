# 후쿠오카시 지하철 공항선 도장

[후쿠오카시 지하철 공식 노선·역 목록](https://subway.city.fukuoka.lg.jp/schedule/) 기준 메이노하마에서 후쿠오카공항까지의 공항선 13역을 제작 대상으로 삼았다. 하코자키선, 나나쿠마선, 직통 JR 구간은 이번 그림 배치에 포함하지 않는다.

기존 수첩과 동일한 인주색(#AB4E3C) 계열의 단색 선화를 내장 이미지 생성으로 역마다 한 장씩 만든다. 아래 지역·시설 자료는 소재 선정의 참고이며, 공식 심볼·공식 도장·지도 이미지를 복제하지 않는다. 테두리, 일본어 역명, 수집 체크는 앱이 나중에 합성한다.

| 번호 | 역 | 그림 소재 | 참고 |
| --- | --- | --- | --- |
| K01 | 메이노하마 (姪浜) | 옛 가라쓰 가도 상가 | [지역·시설 참고](https://bunkazai.city.fukuoka.lg.jp/courses/detail/20) |
| K02 | 무로미 (室見) | 무로미강 시라오와 전통 어살 | [지역·시설 참고](https://www.city.fukuoka.lg.jp/nishiku/c-shinko/charm/marugoto/nisikunotakara_kuizu.html) |
| K03 | 후지사키 (藤崎) | 사루타히코 신사의 원숭이 가면에서 착안 | [지역·시설 참고](https://www.city.fukuoka.lg.jp/sawaraku/sawaraku-tamatebako/kankou/saru.html) |
| K04 | 니시진 (西新) | 상점가 손수레 | [지역·시설 참고](https://gofukuoka.jp/zh-tw/articles/detail/bb5cdd79-98f4-4657-9435-b568de409fbd) |
| K05 | 도진마치 (唐人町) | 돔 경기장과 야구공 | [지역·시설 참고](https://gofukuoka.jp/articles/detail/b5e8cde0-3e6c-437d-bd5c-b2c62b80b96b) |
| K06 | 오호리공원 (大濠公園) | 연못 위 우키미도 | [지역·시설 참고](https://gofukuoka.jp/files/download/ArticleBlocks/f093a85e-a726-4e0a-a51b-6b15c81ff571/value01/value02) |
| K07 | 아카사카 (赤坂) | 후쿠오카성 돌담에서 착안 | [지역·시설 참고](https://www.city.fukuoka.lg.jp/jutaku-toshi/toshikeikan/ordinance_keikan/documents/kihon_6.pdf) |
| K08 | 텐진 (天神) | 번화가 쇼핑백 | [지역·시설 참고](https://gofukuoka.jp/ko/route/detail/b52dd2dd-a009-4291-ae76-7bff8f61144a) |
| K09 | 나카스카와바타 (中洲川端) | 나카스의 야타이 | [지역·시설 참고](https://gofukuoka.jp/yatai/img/yataimap_eng.pdf) |
| K10 | 기온 (祇園) | 하카타 기온 야마카사에서 착안한 가마 | [지역·시설 참고](https://www.gofukuoka.jp/articles/detail/713f1a18-2d08-47f2-817e-80c3365923d6) |
| K11 | 하카타 (博多) | 하카타오리 직물과 북 | [지역·시설 참고](https://www.gofukuoka.jp/en/spots/detail/27178) |
| K12 | 히가시히에 (東比恵) | 히에 유적에서 착안한 토기 | [지역·시설 참고](https://subway.city.fukuoka.lg.jp/eki/stations/higashihie.php?lan=ja) |
| K13 | 후쿠오카공항 (福岡空港) | 이륙하는 여객기와 활주로 | [지역·시설 참고](https://www.fukuoka-airport.jp/ko/access/subway.html) |

이 그림이 앱에 연결된 방식과 IC 수집 범위는 [앱 적용 기록](IMPLEMENTATION.md)을 참고한다. 나나쿠마선 하카타는 해당 노선 추가 시 별도 대조한다.

## 검수 및 파일

- [13종 모아보기](contact-sheet.png): 역 순서와 소재 구분을 시각 검수했다. 크림색은 미리보기용이다.
- [투명 PNG 원본과 앱용 투명 WebP ZIP](fukuoka-airport-stamps.zip): 각 형식 13개. WebP는 512×344이며 알파 채널을 검증했다.
- [역별 생성 프롬프트·출처](generation.json)와 [크기·해시 검증 기록](asset-check.json).
