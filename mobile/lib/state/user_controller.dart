import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_profile.dart';
import 'providers.dart';

/// Loads and updates the current [UserProfile].
class UserController extends AsyncNotifier<UserProfile> {
  @override
  Future<UserProfile> build() => ref.watch(appDatabaseProvider).getProfile();

  /// Persists [profile] and reflects it in state. There is no loading state in
  /// between, which would restart Home's scene.
  Future<void> save(UserProfile profile) async {
    state = await AsyncValue.guard(() async {
      await ref.read(appDatabaseProvider).saveProfile(profile);
      return profile;
    });
  }
}

final userProfileProvider = AsyncNotifierProvider<UserController, UserProfile>(
  UserController.new,
);
