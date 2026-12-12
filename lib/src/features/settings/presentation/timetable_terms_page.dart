import 'package:flutter/material.dart';

import '../../../core/localization/app_strings.dart';
import '../../../core/widgets/app_ui.dart';
import '../../alighting_timer/data/hanzomon_metadata.g.dart';
import '../../alighting_timer/data/tokyo_metro_metadata.g.dart';
import '../../alighting_timer/data/rinkai_metadata.g.dart';

/// Data-specific terms. Does not override independent open-source/data licenses.
class TimetableTermsPage extends StatelessWidget {
  const TimetableTermsPage({super.key});

  static String title(BuildContext context) => localized(
    context,
    '시간표 데이터 이용 안내·약관',
    'Timetable data terms',
    '時刻表データの利用案内・規約',
  );

  @override
  Widget build(BuildContext context) {
    String l(String ko, String en, String ja) => localized(context, ko, en, ja);
    final contact = l(
      '앱·데이터 이용 문의는 운영사·ODPT가 아닌 개발자에게 보내 주세요.',
      'For app or data-use questions, contact the developer, not the operator or ODPT.',
      'アプリ・データ利用に関するお問い合わせは、事業者やODPTではなく開発者へお願いします。',
    );
    final sections = [
      (
        l('적용 범위', 'Scope', '適用範囲'),
        l(
          '이 조항은 앱에 수록된 ODPT 기본 라이선스 적용 도쿄메트로·린카이선 시간표에 적용돼요. 앱 기능을 통해 여행 구간을 검색하고 하차 알림을 예약하는 용도에 한해 제공해요.',
          'These terms apply to the embedded Tokyo Metro and Rinkai Line timetables under the ODPT Basic License. They are provided only for journey searches and alighting alerts through app features.',
          '本規約はODPT基本ライセンスの対象となるアプリ内の東京メトロ・りんかい線時刻表に適用します。アプリの機能による区間検索と降車通知の設定のために提供します。',
        ),
      ),
      (
        l('데이터 보호', 'Data protection', 'データの保護'),
        l(
          '원본·복제물·복원 가능한 파생 데이터의 추출, 재이용, 재배포와 이를 위한 리버스엔지니어링·보호조치 우회를 금지합니다. 다운로드·내보내기·외부 API를 제공하지 않습니다. 관계 법령상 제한할 수 없는 권리와 별도 오픈소스·공개 데이터 라이선스의 권리는 제한하지 않습니다.',
          'Extraction, reuse or redistribution of source data, copies or reconstructable derivatives, and reverse engineering or bypassing protections for those purposes, are prohibited. No download, export or external API is provided. This does not restrict rights that cannot lawfully be limited, or rights under separate open-source or open-data licenses.',
          '元データ・複製物・復元可能な派生データの抽出、再利用、再配布、およびそのためのリバースエンジニアリングや保護措置の回避を禁止します。ダウンロード・エクスポート・外部APIは提供しません。法令上制限できない権利や、別のオープンソース・オープンデータライセンス上の権利は制限しません。',
        ),
      ),
      (
        l('출처·취득일', 'Source and retrieval', '出典・取得日'),
        l(
          '도쿄메트로 / 공공교통 오픈데이터센터(ODPT), 한조몬선 GTFS. 취득: $hanzomonRetrievedAtJst · 피드 $hanzomonFeedVersion. 앱 전용 형식과 검색 결과로 가공했습니다. 기본 라이선스와 개별 조건을 따르며 철도회사 공식 앱이 아닙니다. 제공자는 데이터의 정확성·완전성을 보장하지 않습니다.',
          'Tokyo Metro / Public Transportation Open Data Center (ODPT), Hanzomon GTFS. Retrieved $hanzomonRetrievedAtJst · feed $hanzomonFeedVersion. Converted to an app-specific model and journey results. Subject to the Basic License and specific conditions. This is not an official railway app. Providers do not guarantee data accuracy or completeness.',
          '東京メトロ／公共交通オープンデータセンター（ODPT）の半蔵門線GTFS。取得：$hanzomonRetrievedAtJst・フィード$hanzomonFeedVersion。アプリ専用形式と検索結果に加工しています。基本ライセンスおよび個別条件に従い、鉄道会社の公式アプリではありません。提供者はデータの正確性・完全性を保証しません。',
        ),
      ),
      (
        l(
          '추가 8개 노선 출처·취득일',
          'Eight additional lines: source and retrieval',
          '追加8路線の出典・取得日',
        ),
        l(
          '긴자·마루노우치(지선 포함)·히비야·도자이·지요다(기타아야세 포함)·유라쿠초·난보쿠·후쿠토신선. 도쿄메트로 / ODPT 공식 GTFS를 앱 전용 형식으로 가공했어요. 취득: $metroRetrievedAtJst · 피드 $metroFeedVersion · 범위 $metroValidFrom~$metroValidThrough. 타사 직통 구간과 급행 통과역은 예약 대상에서 제외해요. 위 데이터 보호·면책·갱신·문의 조건이 동일하게 적용돼요.',
          'Ginza, Marunouchi (branch included), Hibiya, Tozai, Chiyoda (Kita-ayase included), Yurakucho, Namboku and Fukutoshin. Tokyo Metro / ODPT official GTFS, converted for this app. Retrieved $metroRetrievedAtJst · feed $metroFeedVersion · coverage $metroValidFrom–$metroValidThrough. Other operators and rapid pass points are excluded. The same data-protection, disclaimer, update and contact terms apply.',
          '銀座・丸ノ内（支線を含む）・日比谷・東西・千代田（北綾瀬を含む）・有楽町・南北・副都心線。東京メトロ／ODPTの公式GTFSをアプリ専用形式に加工しています。取得：$metroRetrievedAtJst・フィード$metroFeedVersion・範囲$metroValidFrom〜$metroValidThrough。他社直通区間や快速通過駅は予約対象外です。上記のデータ保護・免責・更新・問い合わせ条件を同様に適用します。',
        ),
      ),
      (
        l('린카이선 출처·취득일', 'Rinkai Line: source and retrieval', 'りんかい線の出典・取得日'),
        l(
          '도쿄 임해고속철도 / ODPT 공식 GTFS를 앱 전용 형식으로 가공했어요. 취득: $rinkaiRetrievedAtJst · 피드 $rinkaiFeedVersion · 범위 $rinkaiValidFrom~$rinkaiValidThrough. 신키바~오사키 8역만 지원하며 JR 직통 구간은 제외해요. 공개 시각은 분 단위여서 실제 도착 초를 보장하지 않아요. 미확인 연말연시(2026-12-29~2027-01-04)는 예약을 지원하지 않아요. 위 데이터 보호·면책·갱신·문의 조건이 동일하게 적용돼요.',
          'Tokyo Waterfront Area Rapid Transit / ODPT official GTFS, converted for this app. Retrieved $rinkaiRetrievedAtJst · feed $rinkaiFeedVersion · coverage $rinkaiValidFrom–$rinkaiValidThrough. Only the 8 stations from Shin-kiba to Osaki are supported; JR through-service segments are excluded. Published minutes do not guarantee actual arrival seconds. Unverified year-end dates (2026-12-29–2027-01-04) are unavailable. The same data-protection, disclaimer, update and contact terms apply.',
          '東京臨海高速鉄道／ODPTの公式GTFSをアプリ専用形式に加工しています。取得：$rinkaiRetrievedAtJst・フィード$rinkaiFeedVersion・範囲$rinkaiValidFrom〜$rinkaiValidThrough。新木場〜大崎の8駅のみ対応し、JR直通区間は対象外です。公開時刻は分単位で実際の到着秒は保証しません。未確認の年末年始（2026-12-29〜2027-01-04）は予約に対応しません。上記のデータ保護・免責・更新・問い合わせ条件を同様に適用します。',
        ),
      ),
      (
        l('갱신·이용 시 유의사항', 'Updates and limitations', '更新・ご利用上の注意'),
        l(
          '시간표 변경은 앱 업데이트로 반영해요. 최신 버전을 이용해 주세요. 도쿄메트로 수록 피드 범위는 $hanzomonValidFrom~$hanzomonValidThrough이며, 린카이선은 위 별도 범위를 따라요. 미확인 연말연시(2026-12-29~2027-01-04)는 예약을 지원하지 않아요. 실제 운행과 다를 수 있고 지연·운휴를 반영하지 않으므로 역·차내 안내를 우선 확인해 주세요.',
          'Timetable changes are delivered through app updates; please use the latest version. Tokyo Metro feed coverage is $hanzomonValidFrom–$hanzomonValidThrough; Rinkai Line uses its separate range above. Unverified year-end dates (2026-12-29–2027-01-04) are unavailable. Times may differ from actual operations and exclude live disruptions. Follow station and onboard announcements.',
          '時刻表の変更はアプリ更新で反映します。最新版をご利用ください。東京メトロの収録範囲は$hanzomonValidFrom〜$hanzomonValidThroughで、りんかい線は上記の別の範囲に従います。未確認の年末年始（2026-12-29〜2027-01-04）は予約に対応しません。実際の運行と異なる場合があり、遅延・運休は反映しません。駅・車内の案内を優先してください。',
        ),
      ),
      (
        l('개발자 문의', 'Developer contact', '開発者へのお問い合わせ'),
        '$contact\niccardreader10@gmail.com\nhttps://www.odpt.org/\nhttps://developer.odpt.org/terms/data_basic_license.html',
      ),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(title(context))),
      body: AppPage(
        children: [
          Text(
            l('시행일: 2026-12-09', 'Effective: 2026-12-09', '適用開始日：2026-12-09'),
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: 20),
          for (final section in sections) ...[
            Semantics(
              header: true,
              child: Text(
                section.$1,
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            const SizedBox(height: 7),
            SelectableText(
              section.$2,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.55),
            ),
            const SizedBox(height: 22),
          ],
        ],
      ),
    );
  }
}
