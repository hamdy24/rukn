import 'package:supabase_flutter/supabase_flutter.dart';

import 'space_model.dart';

/// Spaces CRUD + join-by-code (FR-SPC-01…05).
class SpacesRepository {
  SpacesRepository(this._client);

  final SupabaseClient _client;

  /// Spaces the current user belongs to (RLS-scoped server-side).
  Future<List<Space>> listMySpaces() async {
    final rows = await _client
        .from('spaces')
        .select('id, name, owner_id, invite_code, currency, role:space_members(role)')
        .order('created_at');
    return _rowsToSpaces(rows);
  }

  Stream<List<Space>> watchMySpaces() => _client
          .from('spaces')
          .stream(primaryKey: ['id'])
          .order('created_at')
          .map(_rowsToSpaces);

  Future<Space> createSpace({
    required String name,
    String currency = 'EGP',
  }) async {
    final userId = _client.auth.currentUser?.id ??
        (throw StateError('Cannot create a space while signed out'));
    final row = await _client
        .from('spaces')
        .insert({'name': name, 'owner_id': userId, 'currency': currency})
        .select('id, name, owner_id, invite_code, currency, role:space_members(role)')
        .single();
    return _rowsToSpaces([row]).first;
  }

  /// Accepting an invite links the partner to that Space (FR-SPC-03).
  Future<void> joinByCode({required String code}) =>
      _client.rpc('join_space_by_code', params: {'p_code': code.trim().toUpperCase()});

  Future<void> leaveSpace({required String spaceId}) =>
      _client.from('space_members').delete().eq('space_id', spaceId);

  static List<Space> _rowsToSpaces(List<Map<String, dynamic>> rows) {
    return rows.map((row) {
      final member = row['role'];
      final role = (member is Map && member['role'] != null)
          ? member['role'] as String
          : 'editor';
      return Space.fromMap({...row, 'role': role});
    }).toList();
  }
}
