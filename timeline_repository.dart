import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/site_update.dart';

final timelineRepositoryProvider =
    Provider<TimelineRepository>((ref) => TimelineRepository(ref.read(supabaseServiceProvider)));

class TimelineRepository {
  final SupabaseService _service;
  TimelineRepository(this._service);

  Stream<List<SiteUpdate>> watchTimeline(String leadId) {
    return _service.client
        .from('site_updates')
        .stream(primaryKey: ['id'])
        .eq('lead_id', leadId)
        .order('created_at', ascending: false)
        .map((data) => data.map((j) => SiteUpdate.fromJson(j)).toList());
  }

  Future<void> postUpdate(SiteUpdate update) async {
    await _service.client.from('site_updates').insert(update.toJson());
  }
}
