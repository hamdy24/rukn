import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import 'category.dart';
import 'categories_repository.dart';

final categoriesRepositoryProvider = Provider<CategoriesRepository>((ref) {
  if (!AppConfig.hasSupabaseConfig) {
    throw StateError('Supabase not configured (config.json missing)');
  }
  return CategoriesRepository(Supabase.instance.client);
});

/// Live category list for a space (seeded defaults + custom ones).
final categoriesProvider =
    StreamProvider.autoDispose.family<List<Category>, String>(
  (ref, spaceId) {
    if (spaceId.isEmpty || !AppConfig.hasSupabaseConfig) {
      return const Stream.empty();
    }
    return ref.watch(categoriesRepositoryProvider).watchCategories(spaceId);
  },
);

/// id → name lookup for rendering item group headers; unknown ids (and the
/// null category of an uncategorized item) map to null → 'Uncategorized'.
String categoryLabel(List<Category> categories, String? categoryId) {
  if (categoryId == null) return 'Uncategorized';
  for (final c in categories) {
    if (c.id == categoryId) return c.name;
  }
  return 'Uncategorized';
}
