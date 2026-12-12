// Explicit name equivalences only. Do not strip arbitrary station qualifiers.
export const stationAliases = [
 ['東京モノレール','浜松町','モノレール浜松町','https://www.tokyo-monorail.co.jp/company/pdf/brochure.pdf'],
 ['東京モノレール','羽田空港国際線ビル','羽田空港第3ターミナル','https://www.cab.mlit.go.jp/tcab/pdf/20191216_hanedameisyou.pdf'],
 ['東京モノレール','羽田空港第1ビル','羽田空港第1ターミナル','https://www.cab.mlit.go.jp/tcab/pdf/20191216_hanedameisyou.pdf'],
 ['東京モノレール','羽田空港第2ビル','羽田空港第2ターミナル','https://www.cab.mlit.go.jp/tcab/pdf/20191216_hanedameisyou.pdf'],
 ['大阪モノレール','柴原','柴原阪大前','https://www.osaka-monorail.co.jp/know/history/'],
 ['東武鉄道','江曾島','江曽島','https://www.tobu.co.jp/railway/guide/station/info/4109/'],
 ['西日本旅客鉄道','下祗園','下祇園','https://eki.jr-odekake.net/top?id=0801703'],
 ['西日本鉄道','西鉄福岡','西鉄福岡（天神）','https://www.nishitetsu.jp/train/rosen/?line=tenjin'],
];
export const identityMerges=[
 ['東日本旅客鉄道','武蔵小杉','https://www.jreast.co.jp/estation/stations/1527.html'],
 ['東京地下鉄','池袋','https://www.tokyometro.jp/station/ikebukuro/index.html'],
];
// New source values conflict with the application's earlier licensed snapshot.
// Keep the existing resolver untouched; withhold these codes from NEW stamp IDs
// until an independent code-level fixture/review resolves the disagreement.
export const quarantinedCodes=['0/6/77','0/6/87','0/33/161','0/128/244'];
