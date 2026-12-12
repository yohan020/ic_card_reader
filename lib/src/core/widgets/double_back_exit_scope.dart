import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../localization/app_strings.dart';

/// Guards only the Android app's root route. Pushed pages and popups retain
/// their normal back behavior and never count as an exit attempt.
class DoubleBackExitScope extends StatefulWidget {
  const DoubleBackExitScope({super.key, required this.child});

  final Widget child;

  @override
  State<DoubleBackExitScope> createState() => _DoubleBackExitScopeState();
}

class _DoubleBackExitScopeState extends State<DoubleBackExitScope>
    with WidgetsBindingObserver {
  Timer? _exitWindow;
  bool _exiting = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  void _reset() {
    _exitWindow?.cancel();
    _exitWindow = null;
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed) _reset();
  }

  @override
  void dispose() {
    _reset();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _back() async {
    if (_exiting || ModalRoute.isCurrentOf(context) != true) return;
    final messenger = ScaffoldMessenger.of(context);
    if (_exitWindow?.isActive ?? false) {
      _reset();
      messenger.hideCurrentSnackBar();
      _exiting = true;
      try {
        await SystemNavigator.pop();
      } finally {
        _exiting = false;
      }
      return;
    }
    _exitWindow = Timer(const Duration(seconds: 2), _reset);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        key: const ValueKey('double-back-exit-hint'),
        content: Text(
          localized(
            context,
            '뒤로가기를 한 번 더 누르면 종료돼요.',
            'Press back again to exit.',
            'もう一度戻ると終了します。',
          ),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // The route dependency rebuilds this guard when a child route/modal opens.
    if (ModalRoute.isCurrentOf(context) != true) _reset();
    final android = !kIsWeb && defaultTargetPlatform == TargetPlatform.android;
    return PopScope<void>(
      canPop: !android,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && android) unawaited(_back());
      },
      child: widget.child,
    );
  }
}
