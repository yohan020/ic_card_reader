import 'package:flutter/widgets.dart';

import '../../../l10n/app_localizations.dart';
import '../../../l10n/app_localizations_ko.dart';

export '../../../l10n/app_localizations.dart';
export '../../../l10n/app_localizations_ko.dart';

AppLocalizations strings(BuildContext context) =>
    AppLocalizations.of(context) ?? _koreanStrings;

bool usesEnglish(BuildContext context) => strings(context).localeName == 'en';

bool usesJapanese(BuildContext context) => strings(context).localeName == 'ja';

String localized(
  BuildContext context,
  String korean,
  String english,
  String japanese,
) => switch (strings(context).localeName) {
  'en' => english,
  'ja' => japanese,
  _ => korean,
};

final _koreanStrings = AppLocalizationsKo();
