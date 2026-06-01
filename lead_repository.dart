import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/lead.dart';
import '../../profile/data/profile_repository.dart';

final leadRepositoryProvider =
    Provider<LeadRepository>((ref) => LeadRepository(
          ref.read(supabaseServiceProvider),
          ref.read(profileRepositoryProvider),
        ));

class LeadRepository {
  final SupabaseService _service;
  final ProfileRepository _profileRepo;

  LeadRepository(this._service, this._profileRepo);

  Stream<List<Lead>> watchLeads() {
    return _service.client
        .from('leads')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((data) => data.map((j) => Lead.fromJson(j)).toList());
  }

  Future<void> createLead(Lead lead) async {
    final profile = await _profileRepo.fetchCurrentProfile();
    await _service.client.from('leads').insert({
      ...lead.toJson(),
      'created_by': _service.currentUser!.id,
      'business_id': profile?.businessId,
    });
  }

  Future<void> updateStage(String leadId, String stageId) async {
    await _service.client
        .from('leads')
        .update({'current_stage_id': stageId})
        .eq('id', leadId);
  }
}
