import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/app_config.dart';
import 'space_model.dart';
import 'spaces_repository.dart';
import 'supabase_spaces_remote_source.dart';

const _kLastSpaceKey = 'last_active_space_id';

final spacesRepositoryProvider = Provider<SpacesRepository>((ref) {
  if (!AppConfig.hasSupabaseConfig) {
    throw StateError('Supabase not configured (config.json missing)');
  }
  return SpacesRepository(SupabaseSpacesRemoteSource(Supabase.instance.client));
});

/// Live list of spaces the signed-in user belongs to (FR-SPC-01).
final spacesProvider = StreamProvider<List<Space>>((ref) {
  if (!AppConfig.hasSupabaseConfig) return const Stream.empty();
  return ref.watch(spacesRepositoryProvider).watchMySpaces();
});

/// Members of [spaceId] with basic profiles — the Home header's member
/// count and Household Updates actor names (one fetch per space; the
/// caller falls back gracefully while loading or offline).
final spaceMembersProvider = FutureProvider.autoDispose
    .family<List<SpaceMember>, String>((ref, spaceId) async {
      if (spaceId.isEmpty || !AppConfig.hasSupabaseConfig) return const [];
      return ref.watch(spacesRepositoryProvider).listMembers(spaceId);
    });

/// Last active space, persisted across restarts (FR-SPC-04).
final lastActiveSpaceIdProvider =
    AsyncNotifierProvider<LastActiveSpaceNotifier, String?>(
      LastActiveSpaceNotifier.new,
    );

/// The space id that is safe to query with: the stored selection when it
/// still exists, otherwise the first available space (handles stale ids left
/// behind by leaving/deleting a space), or '' when there are none.
String resolveActiveSpaceId(List<Space> spaces, String storedId) {
  if (spaces.isEmpty) return '';
  return spaces.any((s) => s.id == storedId) ? storedId : spaces.first.id;
}

class LastActiveSpaceNotifier extends AsyncNotifier<String?> {
  @override
  Future<String?> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kLastSpaceKey);
  }

  Future<void> select(String spaceId) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLastSpaceKey, spaceId);
    state = AsyncData(spaceId);
  }
}
