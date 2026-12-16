import 'package:supabase_flutter/supabase_flutter.dart';

import 'space_model.dart';
import 'spaces_remote_source.dart';

/// Supabase implementation of [SpacesRemoteSource]: owns the client, the
/// queries (column names, RPCs, realtime streams) and the row → entity
/// conversion (PR #2 review, clean architecture).
class SupabaseSpacesRemoteSource implements SpacesRemoteSource {
  SupabaseSpacesRemoteSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Space>> listMySpaces() async {
    final rows = await _client
        .from('spaces')
        .select(
          'id, name, owner_id, invite_code, currency, role:space_members(role)',
        )
        .order('created_at');
    return _rowsToSpaces(rows);
  }

  @override
  Stream<List<Space>> watchMySpaces() => _client
      .from('spaces')
      .stream(primaryKey: ['id'])
      .order('created_at')
      .map(_rowsToSpaces);

  @override
  Future<Space> createSpace({
    required String name,
    required String currency,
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

  @override
  Future<void> joinByCode({required String code}) => _client.rpc(
    'join_space_by_code',
    params: {'p_code': code.trim().toUpperCase()},
  );

  @override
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

  @override
  Future<void> leaveSpace({required String spaceId}) =>
      _client.from('space_members').delete().eq('space_id', spaceId);

  /// Members plus each member's basic profile — profiles come from a second
  /// query because PostgREST has no FK between space_members and profiles
  /// (both point at auth.users); migration 0008 grants co-member profile
  /// visibility.
  @override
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

  @override
  Future<void> removeMember({
    required String spaceId,
    required String userId,
  }) => _client
      .from('space_members')
      .delete()
      .eq('space_id', spaceId)
      .eq('user_id', userId);

  @override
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
