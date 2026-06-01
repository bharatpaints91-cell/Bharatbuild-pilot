import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/profile.dart';

final profileRepositoryProvider =
    Provider<ProfileRepository>((ref) => ProfileRepository(ref.read(supabaseServiceProvider)));

class ProfileRepository {
  final SupabaseService _service;
  ProfileRepository(this._service);

  Future<Profile?> fetchCurrentProfile() async {
    final uid = _service.currentUser?.id;
    if (uid == null) return null;
    final response = await _service.client
        .from('profiles')
        .select()
        .eq('id', uid)
        .maybeSingle();
    if (response == null) return null;
    return Profile.fromJson(response as Map<String, dynamic>);
  }

  Future<void> upsertProfile(Profile profile) async {
    await _service.client.from('profiles').upsert(profile.toJson());
  }

  Future<void> updateName(String fullName) async {
    final uid = _service.currentUser!.id;
    await _service.client
        .from('profiles')
        .update({'full_name': fullName})
        .eq('id', uid);
  }
}
