import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_state.dart';

/// Saves [AppState] on the device after every change.
///
/// Losing progress is the top complaint parents have about kids' apps, so the
/// store keeps the previous good copy as a backup and falls back to it if the
/// main copy is ever unreadable. Usage data older than 60 days is trimmed.
class ProgressStore {
  ProgressStore(this.prefs);
  final SharedPreferences prefs;

  static const key = 'harf.state.v1';
  static const backupKey = 'harf.state.v1.backup';

  AppState load() {
    for (final k in [key, backupKey]) {
      final raw = prefs.getString(k);
      if (raw == null) continue;
      try {
        return AppState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
      } catch (e) {
        debugPrint('Harf: could not read $k ($e), trying backup');
      }
    }
    return AppState();
  }

  Future<void> save(AppState state, {DateTime? now}) async {
    _trimUsage(state, now ?? DateTime.now());
    final encoded = jsonEncode(state.toJson());
    final previous = prefs.getString(key);
    // Both writes start synchronously (the in-memory copy updates at once), so
    // overlapping saves can never reorder; then wait for the disk.
    await Future.wait([
      if (previous != null && previous != encoded) prefs.setString(backupKey, previous),
      prefs.setString(key, encoded),
    ]);
  }

  static void _trimUsage(AppState state, DateTime now) {
    final cutoff = dayKey(now.subtract(const Duration(days: 60)));
    for (final days in state.usageSeconds.values) {
      days.removeWhere((d, _) => d.compareTo(cutoff) < 0);
    }
    state.bonusMinutes.removeWhere((k, _) => k.split('|').last.compareTo(cutoff) < 0);
  }
}
