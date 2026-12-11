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
    String? icon,
    String? color,
  }) async {
    // icon/color omitted (not null) so the column defaults apply.
    final row = <String, dynamic>{'space_id': spaceId, 'name': name.trim()};
    if (icon != null) row['icon'] = icon;
    if (color != null) row['color'] = color;
    await _client.from('categories').insert(row);
  }

  /// Full edit (J-15): rename + recolor/re-icon in one write. Duplicate
  /// names within a space are rejected by the DB unique index — the error
  /// surfaces to the caller's snackbar.
  Future<void> update({
    required String categoryId,
    required String name,
    required String icon,
    required String color,
  }) => _client
      .from('categories')
      .update({'name': name.trim(), 'icon': icon, 'color': color})
      .eq('id', categoryId);

  Future<void> delete(String categoryId) =>
      _client.from('categories').delete().eq('id', categoryId);
}
