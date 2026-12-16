import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/supabase/supabase_schema.dart';
import 'space_model.dart';
import 'spaces_remote_source.dart';

/// Row shape returned for every space read: the space columns plus the
/// member's role (PR #2 review: identifiers come from supabase_schema).
const _spaceRowSelect =
    '$kColId, $kColName, $kColOwnerId, $kColInviteCode, $kColCurrency, '
    '$kColRole:$kTableSpaceMembers($kColRole)';

/// Supabase implementation of [SpacesRemoteSource]: owns the client, the
/// queries (column names, RPCs, realtime streams) and the row → entity
/// conversion (PR #2 review, clean architecture).
class SupabaseSpacesRemoteSource implements SpacesRemoteSource {
  SupabaseSpacesRemoteSource(this._client);

  final SupabaseClient _client;

  @override
  Future<List<Space>> listMySpaces() async {
    final rows = await _client
        .from(kTableSpaces)
        .select(_spaceRowSelect)
        .order(kColCreatedAt);
    return _rowsToSpaces(rows);
  }

  @override
  Stream<List<Space>> watchMySpaces() => _client
      .from(kTableSpaces)
      .stream(primaryKey: [kColId])
      .order(kColCreatedAt)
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
        .from(kTableSpaces)
        .insert({kColName: name, kColOwnerId: userId, kColCurrency: currency})
        .select(_spaceRowSelect)
        .single();
    return _rowsToSpaces([row]).first;
  }

  @override
  Future<void> joinByCode({required String code}) => _client.rpc(
    kRpcJoinSpaceByCode,
    params: {kParamCode: code.trim().toUpperCase()},
  );

  @override
  Future<Space> updateSpace({
    required String spaceId,
    required String name,
    required String currency,
  }) async {
    final row = await _client
        .from(kTableSpaces)
        .update({kColName: name, kColCurrency: currency})
        .eq(kColId, spaceId)
        .select(_spaceRowSelect)
        .single();
    return _rowsToSpaces([row]).first;
  }

  @override
  Future<void> leaveSpace({required String spaceId}) =>
      _client.from(kTableSpaceMembers).delete().eq(kColSpaceId, spaceId);

  /// Members plus each member's basic profile — profiles come from a second
  /// query because PostgREST has no FK between space_members and profiles
  /// (both point at auth.users); migration 0008 grants co-member profile
  /// visibility.
  @override
  Future<List<SpaceMember>> listMembers(String spaceId) async {
    final memberRows = await _client
        .from(kTableSpaceMembers)
        .select('$kColUserId, $kColRole, $kColJoinedAt')
        .eq(kColSpaceId, spaceId)
        .order(kColJoinedAt);
    if (memberRows.isEmpty) return const [];

    final userIds = memberRows.map((r) => r[kColUserId] as String).toList();
    final profileRows = await _client
        .from(kTableProfiles)
        .select('$kColUserId, $kColEmail, $kColDisplayName')
        .inFilter(kColUserId, userIds);
    final profiles = {for (final p in profileRows) p[kColUserId] as String: p};

    return memberRows.map((m) {
      final p = profiles[m[kColUserId]];
      return SpaceMember.fromMap({
        ...m,
        kColEmail: p?[kColEmail],
        kColDisplayName: p?[kColDisplayName],
      });
    }).toList();
  }

  @override
  Future<void> removeMember({
    required String spaceId,
    required String userId,
  }) => _client
      .from(kTableSpaceMembers)
      .delete()
      .eq(kColSpaceId, spaceId)
      .eq(kColUserId, userId);

  @override
  Future<void> deleteSpace(String spaceId) =>
      _client.from(kTableSpaces).delete().eq(kColId, spaceId);

  List<Space> _rowsToSpaces(List<Map<String, dynamic>> rows) {
    // Realtime stream rows carry no embedded space_members(role) — derive
    // owner from owner_id (schema allows only owner/editor).
    final uid = _client.auth.currentUser?.id;
    return rows.map((row) {
      final member = row[kColRole];
      final role = (member is Map && member[kColRole] != null)
          ? member[kColRole] as String
          : (row[kColOwnerId] == uid ? kRoleOwner : kRoleEditor);
      return Space.fromMap({...row, kColRole: role});
    }).toList();
  }
}
