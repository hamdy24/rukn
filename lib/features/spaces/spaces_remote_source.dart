import 'space_model.dart';

/// Data-source contract for Spaces (PR #2 review, clean architecture):
/// the repository depends on this abstraction and never on a Supabase
/// client. Row → [Space] / [SpaceMember] conversion happens inside the
/// Supabase implementation, not here and not in the repository.
abstract class SpacesRemoteSource {
  /// Spaces the current user belongs to (RLS-scoped server-side).
  Future<List<Space>> listMySpaces();

  Stream<List<Space>> watchMySpaces();

  Future<Space> createSpace({required String name, required String currency});

  /// Accepting an invite links the partner to that Space (FR-SPC-03).
  Future<void> joinByCode({required String code});

  Future<Space> updateSpace({
    required String spaceId,
    required String name,
    required String currency,
  });

  Future<void> leaveSpace({required String spaceId});

  Future<List<SpaceMember>> listMembers(String spaceId);

  Future<void> removeMember({required String spaceId, required String userId});

  Future<void> deleteSpace(String spaceId);
}
