// User policy 2026-11-15: streetcar/LRT services are outside stamp scope.
// NOT an IC non-acceptance decision and NOT a deletion of resolver data.
// N02 legal "tramway" class also contains subways, so do not filter by class.
export const tramPolicySource='https://www.jtpa.or.jp/contents2/lrt/020.html';
const operators=new Set([
 '一般社団法人札幌市交通事業振興公社','函館市','宇都宮ライトレール',
 '万葉線','福井鉄道','阪堺電気軌道','広島電鉄','岡山電気軌道',
 'とさでん交通','長崎電気軌道','熊本市','鹿児島市',
]);
const routes=new Map([
 ['東急電鉄',['世田谷線']],
 ['東京都',['荒川線']],
 ['豊橋鉄道',['東田本線']],
 ['富山地方鉄道',['安野屋線','呉羽線','支線','富山駅南北接続線','富山港線','富山都心線']],
 ['京福電気鉄道',['北野線','嵐山本線']],
 ['京阪電気鉄道',['京津線','石山坂本線']],
 ['伊予鉄道',['花園線','城南線','城北線','大手町線','本町線','連絡線']],
]);
export const isStampExcludedTram=line=>operators.has(line.operator)||routes.get(line.operator)?.includes(line.route)===true;
