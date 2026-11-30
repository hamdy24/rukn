import 'package:supabase_flutter/supabase_flutter.dart';

import 'category.dart';

/// Category CRUD, space-scoped (FR-CAT-02). Deletes rely on the FK
/// `items.category_id on delete set null` — items survive without a category.
class CategoriesRepository {
  CategoriesRepository(this._client);

  final SupabaseClient _client;

  Stream<List<Category>> watchCategories(String spaceId) => _client
      .from('categories')
      .stream(primaryKey: ['id'])
      .eq('space_id', spaceId)
      .order('created_at')
      .map((rows) => rows.map(Category.fromMap).toList());

  Future<void> create({
    required String spaceId,
    required String name,
  }) async {
    await _client.from('categories').insert({
      'space_id': spaceId,
      'name': name.trim(),
    });
  }

  /// Duplicate names within a space are rejected by the DB unique index —
  /// the error surfaces to the caller's snackbar.
  Future<void> rename({
    required String categoryId,
    required String name,
  }) =>
      _client
          .from('categories')
          .update({'name': name.trim()})
          .eq('id', categoryId);

  Future<void> delete(String categoryId) =>
      _client.from('categories').delete().eq('id', categoryId);
}
