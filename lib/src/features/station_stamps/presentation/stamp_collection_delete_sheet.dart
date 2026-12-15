import 'package:flutter/material.dart';

import '../../../core/widgets/settings_delete_dialog.dart';

Future<bool?> confirmClearStationStamps(BuildContext context) =>
    showSettingsDeleteDialog(context, stamps: true);
