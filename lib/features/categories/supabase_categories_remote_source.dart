import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_schema.dart';
import 'categories_remote_source.dart';
import 'category.dart';

/// Supabase implementation of [CategoriesRemoteSource]: owns the client,
/// the queries and the row → entity conversion (PR #2 review, clean
/// architecture).
class SupabaseCategoriesRemoteSource implements CategoriesRemoteSource {
  SupabaseCategoriesRemoteSource(this._client);

  final SupabaseClient _client;

  @override
  Stream<List<Category>> watchCategories(String spaceId) => _client
      .from(kTableCategories)
      .stream(primaryKey: [kColId])
      .eq(kColSpaceId, spaceId)
      .order(kColCreatedAt)
      .map((rows) => rows.map(Category.fromMap).toList());

  @override
  Future<void> create({required String spaceId, required String name}) async {
    await _client.from(kTableCategories).insert({
      kColSpaceId: spaceId,
      kColName: name.trim(),
    });
  }

  /// Duplicate names within a space are rejected by the DB unique index —
  /// the error surfaces to the caller's snackbar.
  @override
  Future<void> rename({required String categoryId, required String name}) =>
      _client
          .from(kTableCategories)
          .update({kColName: name.trim()})
          .eq(kColId, categoryId);

  @override
  Future<void> delete(String categoryId) =>
      _client.from(kTableCategories).delete().eq(kColId, categoryId);
}
