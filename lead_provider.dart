import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/lead.dart';
import '../../features/leads/data/lead_repository.dart';

final leadProvider = StreamProvider<List<Lead>>((ref) {
  return ref.watch(leadRepositoryProvider).watchLeads();
});
