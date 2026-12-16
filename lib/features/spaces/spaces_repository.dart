import '../../core/utils/currency.dart';
import 'space_model.dart';
import 'spaces_remote_source.dart';

/// Spaces CRUD + join-by-code (FR-SPC-01…05).
///
/// Domain-facing facade over [SpacesRemoteSource] (PR #2 review, clean
/// architecture): the repository no longer constructs or holds a Supabase
/// client, and row → entity conversion lives in the remote source.
class SpacesRepository {
  SpacesRepository(this._remoteSource);

  final SpacesRemoteSource _remoteSource;

  /// Spaces the current user belongs to (RLS-scoped server-side).
  Future<List<Space>> listMySpaces() => _remoteSource.listMySpaces();

  Stream<List<Space>> watchMySpaces() => _remoteSource.watchMySpaces();

  Future<Space> createSpace({
    required String name,
    String currency = kCurrencyEgp,
  }) => _remoteSource.createSpace(name: name, currency: currency);

  /// Accepting an invite links the partner to that Space (FR-SPC-03).
  Future<void> joinByCode({required String code}) =>
      _remoteSource.joinByCode(code: code);

  /// Members update a Space's name/currency from Edit Space (FR-SPC-02 —
  /// owner and editor both have full CRUD). RLS: `spaces_update_member`
  /// (migration 0013) — before it, any PATCH failed 42501.
  Future<Space> updateSpace({
    required String spaceId,
    required String name,
    required String currency,
  }) => _remoteSource.updateSpace(
    spaceId: spaceId,
    name: name,
    currency: currency,
  );

  Future<void> leaveSpace({required String spaceId}) =>
      _remoteSource.leaveSpace(spaceId: spaceId);

  /// Members of a space (RLS: owner sees every row, editor only self) plus
  /// each member's basic profile.
  Future<List<SpaceMember>> listMembers(String spaceId) =>
      _remoteSource.listMembers(spaceId);

  /// Owner removes a member (FR-SPC-05); RLS `members_delete_own_or_owner`.
  Future<void> removeMember({
    required String spaceId,
    required String userId,
  }) => _remoteSource.removeMember(spaceId: spaceId, userId: userId);

  /// Owner deletes the whole space (cascade) — RLS `spaces_delete_owner`.
  Future<void> deleteSpace(String spaceId) =>
      _remoteSource.deleteSpace(spaceId);
}
