import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/site_update.dart';
import '../../features/timeline/data/timeline_repository.dart';

final timelineProvider =
    StreamProvider.family<List<SiteUpdate>, String>((ref, leadId) {
  return ref.watch(timelineRepositoryProvider).watchTimeline(leadId);
});
