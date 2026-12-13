import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/student_profile.dart';
import 'app_providers.dart';

/// Holds the saved student profile, or null before onboarding.
class ProfileNotifier extends Notifier<StudentProfile?> {
  @override
  StudentProfile? build() {
    return ref.watch(localStorageServiceProvider).readProfile();
  }

  Future<void> save(StudentProfile profile) async {
    await ref.read(localStorageServiceProvider).saveProfile(profile);
    state = profile;
  }

  Future<void> clear() async {
    await ref.read(localStorageServiceProvider).clearProfile();
    state = null;
  }
}

final profileProvider = NotifierProvider<ProfileNotifier, StudentProfile?>(
  ProfileNotifier.new,
);
