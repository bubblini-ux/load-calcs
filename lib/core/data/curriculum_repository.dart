import 'dart:convert';
import 'package:flutter/services.dart' show AssetBundle, rootBundle;
import '../models/curriculum_models.dart';

class CurriculumRepository {
  const CurriculumRepository._();

  static const String seedAssetPath = 'assets/data/curriculum_seed.json';

  static CurriculumCatalog? _catalogCache;

  static void clearCache() {
    _catalogCache = null;
  }

  static Future<CurriculumCatalog> loadCatalog({AssetBundle? bundle}) async {
    if (bundle == null && _catalogCache != null) {
      return _catalogCache!;
    }
    final loader = bundle ?? rootBundle;
    final raw = await loader.loadString(seedAssetPath);
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final catalog = CurriculumCatalog.fromJson(decoded);
    if (bundle == null) {
      _catalogCache = catalog;
    }
    return catalog;
  }

  static Future<List<CurriculumRelease>> loadReleases({
    AssetBundle? bundle,
  }) async {
    final catalog = await loadCatalog(bundle: bundle);
    return catalog.releases;
  }

  static Future<CurriculumRelease?> getReleaseById(
    String id, {
    AssetBundle? bundle,
  }) async {
    final releases = await loadReleases(bundle: bundle);
    for (final release in releases) {
      if (release.id == id) return release;
    }
    return null;
  }
}
