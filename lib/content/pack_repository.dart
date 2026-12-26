import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'pack.dart';
import 'pack_validator.dart';

/// Loads every pack listed in `assets/packs/index.json`.
///
/// Packs are bundled with the app, so loading is local and fast. An invalid
/// pack is skipped (and reported in debug builds) rather than crashing.
class PackRepository {
  PackRepository(this.bundle);
  final AssetBundle bundle;

  static const indexPath = 'assets/packs/index.json';
  static String packPath(String id) => 'assets/packs/$id/pack.json';

  Future<List<String>> packIds() async {
    final raw = await bundle.loadString(indexPath);
    final j = jsonDecode(raw) as Map<String, dynamic>;
    return (j['packs'] as List).cast<String>();
  }

  Future<Pack> load(String id) async {
    final raw = await bundle.loadString(packPath(id));
    return Pack.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  }

  Future<Map<String, Pack>> loadAll() async {
    final out = <String, Pack>{};
    for (final id in await packIds()) {
      try {
        final pack = await load(id);
        final issues = PackValidator.validate(pack);
        if (issues.isNotEmpty) {
          debugPrint('Pack $id has problems:\n${issues.join('\n')}');
        }
        if (pack.letters.isEmpty) continue;
        out[id] = pack;
      } catch (e) {
        debugPrint('Pack $id failed to load: $e');
      }
    }
    return out;
  }
}
