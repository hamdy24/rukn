import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/config/app_config.dart';
import '../../core/supabase/supabase_client_provider.dart';
import 'categories_repository.dart';
import 'category.dart';
import 'supabase_categories_remote_source.dart';

final categoriesRepositoryProvider = Provider<CategoriesRepository>(
  (ref) => CategoriesRepository(
    SupabaseCategoriesRemoteSource(ref.watch(supabaseClientProvider)),
  ),
);

/// Live category list for a space (seeded defaults + custom ones).
final categoriesProvider = StreamProvider.autoDispose
    .family<List<Category>, String>((ref, spaceId) {
      if (spaceId.isEmpty || !AppConfig.hasSupabaseConfig) {
        return const Stream.empty();
      }
      return ref.watch(categoriesRepositoryProvider).watchCategories(spaceId);
    });

/// id → name lookup for rendering item group headers; unknown ids (and the
/// null category of an uncategorized item) map to null → 'Uncategorized'.
String categoryLabel(List<Category> categories, String? categoryId) {
  if (categoryId == null) return 'Uncategorized';
  for (final c in categories) {
    if (c.id == categoryId) return c.name;
  }
  return 'Uncategorized';
}
