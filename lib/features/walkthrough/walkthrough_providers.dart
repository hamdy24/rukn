import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kWalkthroughSeenKey = 'walkthrough_seen';

/// Whether the first-run walkthrough has been seen (onboarding contract:
/// never show it twice, always replayable from the home screen).
final walkthroughSeenProvider =
    AsyncNotifierProvider<WalkthroughSeenNotifier, bool>(
      WalkthroughSeenNotifier.new,
    );

class WalkthroughSeenNotifier extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(kWalkthroughSeenKey) ?? false;
  }

  /// Marks the walkthrough as seen — updates state first so the route
  /// guard flips synchronously, then persists.
  Future<void> markSeen() async {
    state = const AsyncData(true);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kWalkthroughSeenKey, true);
  }

  /// Stage 7 Settings "Replay intro" (J-10) — makes the walkthrough
  /// reachable again without clearing the rest of the user's preferences.
  Future<void> reset() async {
    state = const AsyncData(false);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(kWalkthroughSeenKey, false);
  }
}
