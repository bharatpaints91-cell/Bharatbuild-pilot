import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/profile.dart';
import '../../features/profile/data/profile_repository.dart';

final currentProfileProvider = FutureProvider<Profile?>((ref) async {
  return ref.watch(profileRepositoryProvider).fetchCurrentProfile();
});
