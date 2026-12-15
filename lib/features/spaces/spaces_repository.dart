import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/utils/currency.dart';
import 'space_model.dart';

/// Spaces CRUD + join-by-code (FR-SPC-01…05).
class SpacesRepository {
  SpacesRepository(this._client);

  final SupabaseClient _client;

  /// Spaces the current user belongs to (RLS-scoped server-side).
  Future<List<Space>> listMySpaces() async {
    final rows = await _client
        .from('spaces')
        .select(
          'id, name, owner_id, invite_code, currency, role:space_members(role)',
        )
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
    String currency = kCurrencyEgp,
  }) async {
    final userId =
        _client.auth.currentUser?.id ??
        (throw StateError('Cannot create a space while signed out'));
    final row = await _client
        .from('spaces')
        .insert({'name': name, 'owner_id': userId, 'currency': currency})
        .select(
          'id, name, owner_id, invite_code, currency, role:space_members(role)',
        )
        .single();
    return _rowsToSpaces([row]).first;
  }

  /// Accepting an invite links the partner to that Space (FR-SPC-03).
  Future<void> joinByCode({required String code}) => _client.rpc(
    'join_space_by_code',
    params: {'p_code': code.trim().toUpperCase()},
  );

  /// Members update a Space's name/currency from Edit Space (FR-SPC-02 —
  /// owner and editor both have full CRUD). RLS: `spaces_update_member`
  /// (migration 0013) — before it, any PATCH failed 42501.
  Future<Space> updateSpace({
    required String spaceId,
    required String name,
    required String currency,
  }) async {
    final row = await _client
        .from('spaces')
        .update({'name': name, 'currency': currency})
        .eq('id', spaceId)
        .select(
          'id, name, owner_id, invite_code, currency, role:space_members(role)',
        )
        .single();
    return _rowsToSpaces([row]).first;
  }

  Future<void> leaveSpace({required String spaceId}) =>
      _client.from('space_members').delete().eq('space_id', spaceId);

  /// Members of a space (RLS: owner sees every row, editor only self) plus
  /// each member's basic profile — profiles come from a second query because
  /// PostgREST has no FK between space_members and profiles (both point at
  /// auth.users); migration 0008 grants co-member profile visibility.
  Future<List<SpaceMember>> listMembers(String spaceId) async {
    final memberRows = await _client
        .from('space_members')
        .select('user_id, role, joined_at')
        .eq('space_id', spaceId)
        .order('joined_at');
    if (memberRows.isEmpty) return const [];

    final userIds = memberRows.map((r) => r['user_id'] as String).toList();
    final profileRows = await _client
        .from('profiles')
        .select('user_id, email, display_name')
        .inFilter('user_id', userIds);
    final profiles = {for (final p in profileRows) p['user_id'] as String: p};

    return memberRows.map((m) {
      final p = profiles[m['user_id']];
      return SpaceMember.fromMap({
        ...m,
        'email': p?['email'],
        'display_name': p?['display_name'],
      });
    }).toList();
  }

  /// Owner removes a member (FR-SPC-05); RLS `members_delete_own_or_owner`.
  Future<void> removeMember({
    required String spaceId,
    required String userId,
  }) => _client
      .from('space_members')
      .delete()
      .eq('space_id', spaceId)
      .eq('user_id', userId);

  /// Owner deletes the whole space (cascade) — RLS `spaces_delete_owner`.
  Future<void> deleteSpace(String spaceId) =>
      _client.from('spaces').delete().eq('id', spaceId);

  List<Space> _rowsToSpaces(List<Map<String, dynamic>> rows) {
    // Realtime stream rows carry no embedded space_members(role) — derive
    // owner from owner_id (schema allows only owner/editor).
    final uid = _client.auth.currentUser?.id;
    return rows.map((row) {
      final member = row['role'];
      final role = (member is Map && member['role'] != null)
          ? member['role'] as String
          : (row['owner_id'] == uid ? kRoleOwner : kRoleEditor);
      return Space.fromMap({...row, 'role': role});
    }).toList();
  }
}
