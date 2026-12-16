import 'category.dart';
import 'categories_remote_source.dart';

/// Category CRUD, space-scoped (FR-CAT-02). Deletes rely on the FK
/// `items.category_id on delete set null` — items survive without a category.
///
/// Domain-facing facade over [CategoriesRemoteSource] (PR #2 review, clean
/// architecture): no Supabase client, row → entity conversion in the remote
/// source.
class CategoriesRepository {
  CategoriesRepository(this._remoteSource);

  final CategoriesRemoteSource _remoteSource;

  Stream<List<Category>> watchCategories(String spaceId) =>
      _remoteSource.watchCategories(spaceId);

  Future<void> create({required String spaceId, required String name}) =>
      _remoteSource.create(spaceId: spaceId, name: name);

  /// Duplicate names within a space are rejected by the DB unique index —
  /// the error surfaces to the caller's snackbar.
  Future<void> rename({required String categoryId, required String name}) =>
      _remoteSource.rename(categoryId: categoryId, name: name);

  Future<void> delete(String categoryId) => _remoteSource.delete(categoryId);
}
