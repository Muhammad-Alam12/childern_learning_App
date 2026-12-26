import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers.dart';
import '../router/app_router.dart';

/// Counts time while a child screen is visible and the app is in front.
class UsageTicker extends ConsumerStatefulWidget {
  const UsageTicker({super.key, required this.child});
  final Widget child;

  static const tick = Duration(seconds: 15);

  @override
  ConsumerState<UsageTicker> createState() => _UsageTickerState();
}

class _UsageTickerState extends ConsumerState<UsageTicker> with WidgetsBindingObserver {
  Timer? _timer;
  bool _foreground = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(UsageTicker.tick, (_) => _onTick());
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (!_foreground) ref.read(audioProvider).stop();
  }

  void _onTick() {
    if (!_foreground) return;
    final router = ref.read(routerProvider);
    final path = currentPath(router);
    if (!isChildRoute(path)) return;
    if (ref.read(appProvider).activeChild == null) return;
    ref.read(appProvider.notifier).addUsage(UsageTicker.tick.inSeconds);
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
