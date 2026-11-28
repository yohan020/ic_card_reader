import 'package:flutter/widgets.dart';

import '../../../core/localization/app_strings.dart';
import '../domain/card_brand_catalog.dart';
import '../domain/card_diagnostics.dart';

/// The developer tool stores diagnostic values unchanged; only render copy is localized.
String diagnosticCopy(BuildContext context, String source) =>
    usesJapanese(context) ? _copy[source] ?? source : source;

String diagnosticBrandDisplay(BuildContext context, CardBrand brand) {
  if (!usesJapanese(context)) return brand.name;
  if (!RegExp(r'[가-힣]').hasMatch(brand.name)) return brand.name;
  final named = _brands[brand.id];
  if (named != null) return named;
  return brand.aliases
      .split(' ')
      .where((s) => RegExp(r'[ぁ-ゖァ-ヺ一-龯]').hasMatch(s))
      .join(' ');
}

String diagnosticSelectedBrand(BuildContext context, String name) {
  if (usesJapanese(context)) {
    for (final brand in cardBrandCatalog) {
      if (brand.name == name) return diagnosticBrandDisplay(context, brand);
    }
  }
  return name;
}

String diagnosisCandidate(BuildContext context, DiagnosticBrandResult result) {
  if (!usesJapanese(context)) return result.label;
  return switch (result.brand) {
    DiagnosticBrand.icoca => 'ICOCA',
    DiagnosticBrand.toica => 'TOICA',
    DiagnosticBrand.nimoca => 'nimoca',
    DiagnosticBrand.pasmo => 'PASMO',
    DiagnosticBrand.suicaFamily => 'Suica系',
    DiagnosticBrand.hayakaken => 'はやかけん',
    DiagnosticBrand.kitaca => 'Kitaca',
    DiagnosticBrand.manaca => 'manaca',
    DiagnosticBrand.sugoca => 'SUGOCA',
    DiagnosticBrand.ica => 'ICa（金沢）',
    null => '確認できません',
  };
}

const _brands = {
  'hayakaken': 'はやかけん',
  'monorail-suica': 'モノレールSuica',
  'rinkai-suica': 'りんかいSuica',
  'mobile-suica': 'モバイルSuica',
  'mobile-pasmo': 'モバイルPASMO',
  'mobile-icoca': 'モバイルICOCA',
  'ntasu': 'N+（エヌタスカード）',
  'kumamon': 'くまモンのIC CARD',
  'odeca-old': 'odeca（旧型）',
  'kururu-old': 'KURURU（旧型）',
  'odeca-new': 'odeca（地域連携ICカード）',
  'kururu-new': 'KURURU（地域連携ICカード）',
  'ica': 'ICa（金沢）',
  'icecard': 'ICい〜カード',
  'kitami': '北海道北見バスICカード',
  'omi': '近江鉄道バスICカード',
};

const _copy = {
  '이 읽기 방식에서는 진단을 지원하지 않아요.': 'この読み取り方法は診断に対応していません。',
  '카드 한 장을 기기 뒷면 NFC 위치에 대 주세요.': '端末背面のNFCアンテナにカードを1枚かざしてください。',
  '실험 결과를 개발 터미널에 출력했어요. 카드에 적힌 실제 브랜드와 비교해 주세요.':
      '試験結果を開発用ターミナルに出力しました。カードに記載されたブランドと比較してください。',
  'NFC-F 메타데이터를 확인할 수 없는 카드예요.': 'このカードのNFC-Fメタデータを確認できません。',
  '기기의 NFC 설정을 확인해 주세요.': '端末のNFC設定をご確認ください。',
  '시간이 초과됐어요. 다시 시도해 주세요.': 'タイムアウトしました。もう一度お試しください。',
  '진단을 완료하지 못했어요. 카드를 다시 대 주세요.': '診断を完了できませんでした。カードをもう一度かざしてください。',
  '진단을 완료하지 못했어요. 다시 시도해 주세요.': '診断を完了できませんでした。もう一度お試しください。',
  '진단을 취소했어요.': '診断を中止しました。',
  '카드 브랜드 진단 (개발용)': 'カードブランド診断（開発用）',
  '개발용 진단이 활성화되지 않았어요.': '開発用診断が無効になっています。',
  '카드 브랜드 판별 테스트': 'カードブランド判別テスト',
  '브랜드를 선택하지 않아도 바로 스캔할 수 있어요. 실제 브랜드 입력은 결과 대조용 선택 사항이에요.':
      'ブランドを選ばずに読み取れます。実際のブランドは結果を照合するための任意入力です。',
  '실제 브랜드 입력 (선택 사항)': '実際のブランドを入力（任意）',
  '시스템 코드·PMm과 일부 서비스의 존재 여부를 확인해요. 서비스 내용은 읽지 않아요. IDm·카드 번호·잔액·이용내역은 출력하거나 서버로 전송하지 않아요. 개발 터미널의 로그는 별도로 남을 수 있어요.':
      'システムコード・PMm・一部サービスの有無のみ確認します。サービスの内容は読み取りません。IDm・カード番号・残高・利用履歴は出力も送信もしません。開発用ターミナルのログは別途残る場合があります。',
  '메타데이터를 개발 터미널에 출력하는 데 동의해요.': '開発用ターミナルにメタデータを出力することに同意します。',
  '카드 확인 중…': 'カードを確認中…',
  '카드 스캔 및 판별 테스트': 'カードを読み取り、判別を試す',
  '취소': 'キャンセル',
  '개발용 후보 표시이며 일반 스캔의 지원 범위와 다를 수 있어요.': '開発用の候補です。通常の読み取りの対応範囲と異なる場合があります。',
  '공개 자료의 서비스 조합과 일치해요. 우리 실물 카드로는 아직 검증하지 않았어요.':
      '公開資料のサービスの組み合わせと一致します。実物のカードでは未検証です。',
  '실측한 서비스 조합과 일치해요. KURURU 등 지역연계형과 개별 상품은 구분하지 못해요.':
      '実測したサービスの組み合わせと一致します。KURURUなどの地域連携ICカードや個別商品は区別できません。',
  '실측한 서비스 조합과 일치해요. 다른 세대·파생 카드까지 검증된 결과는 아니에요.':
      '実測したサービスの組み合わせと一致します。世代違いや派生カードは未検証です。',
  '실측한 ICa 시스템 코드와 일치해요. 모든 카드에 대한 고유성은 검증되지 않았어요.':
      '実測したICaのシステムコードと一致します。全カードでこれが固有であるかは未検証です。',
  '시스템 정보를 정상적으로 확인하지 못했어요.': 'システム情報を正常に確認できませんでした。',
  '현재 실험 규칙에서 다루지 않는 시스템이에요.': '現在の試験ルールの対象外です。',
  '서비스 정보가 불완전해요. 카드를 다시 대 주세요.': 'サービス情報が不完全です。カードをもう一度かざしてください。',
  '서로 다른 브랜드의 특징이 함께 발견됐어요.': '異なるブランドの特徴が同時に見つかりました。',
  '현재 실측 조합과 일치하지 않아요. 추측하지 않아요.': '現在の実測パターンと一致しないため、判別できません。',
  '확인 불가': '確認できません',
  '카드 브랜드 선택': 'カードブランドを選択',
  '카드에 적힌 브랜드를 선택해 주세요.': 'カードに記載されているブランドを選んでください。',
  '진단용 목록이며, 자동 식별·잔액·이용내역 지원 목록은 아니에요.':
      '診断用の一覧です。自動判別や残高・利用履歴の読み取りに対応するカードの一覧ではありません。',
  '브랜드 검색 (한국어·영문·일본어)': 'ブランドを検索（日本語・韓国語・英語）',
  '직접 입력': '直接入力',
  '검색 결과가 없어요. 직접 입력해 주세요.': '見つかりませんでした。直接入力してください。',
  '브랜드 직접 입력': 'ブランドを直接入力',
  '브랜드 이름': 'ブランド名',
  '카드 번호·이름 등 개인정보는 입력하지 마세요.': 'カード番号や氏名などの個人情報は入力しないでください。',
  '선택': '選択',
  '브랜드 이름을 입력해 주세요.': 'ブランド名を入力してください。',
  '40자 이내로 입력해 주세요.': '40文字以内で入力してください。',
  '줄바꿈이나 제어 문자는 사용할 수 없어요.': '改行や制御文字は使用できません。',
  '카드 번호 대신 브랜드 이름만 입력해 주세요.': 'カード番号ではなく、ブランド名だけを入力してください。',
  '전국 상호이용': '全国相互利用',
  '파생 상품·모바일 참고': '関連商品・モバイル',
  '홋카이도': '北海道',
  '도호쿠': '東北',
  '간토': '関東',
  '간토·고신에쓰': '関東・甲信越',
  '도카이·호쿠리쿠': '東海・北陸',
  '주부': '中部',
  '긴키': '近畿',
  '주고쿠·시코쿠': '中国・四国',
  '규슈·오키나와': '九州・沖縄',
  '구형·종료 카드 참고': '旧型・終了したカード',
};
