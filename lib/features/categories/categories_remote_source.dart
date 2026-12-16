import 'category.dart';

/// Data-source contract for Categories (PR #2 review, clean architecture):
/// the repository depends on this abstraction, never on a Supabase client.
/// Row → [Category] conversion happens inside the Supabase implementation.
abstract class CategoriesRemoteSource {
  Stream<List<Category>> watchCategories(String spaceId);

  Future<void> create({required String spaceId, required String name});

  Future<void> rename({required String categoryId, required String name});

  Future<void> delete(String categoryId);
}
