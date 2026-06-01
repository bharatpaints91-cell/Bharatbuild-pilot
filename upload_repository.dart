import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/services/supabase_service.dart';
import '../../../shared/models/site_update.dart';

final uploadRepositoryProvider =
    Provider<UploadRepository>((ref) => UploadRepository(ref.read(supabaseServiceProvider)));

class UploadRepository {
  final SupabaseService _service;
  UploadRepository(this._service);

  /// Uploads raw bytes to Supabase Storage. Works on Android, iOS, and Web.
  Future<String> uploadBytes(
    String bucket,
    String path,
    List<int> bytes, {
    String contentType = 'image/jpeg',
  }) async {
    await _service.client.storage.from(bucket).uploadBinary(
      path,
      bytes,
      fileOptions: FileOptions(contentType: contentType, upsert: false),
    );
    return _service.client.storage.from(bucket).getPublicUrl(path);
  }

  Future<void> saveUpdateRecord(SiteUpdate update) async {
    await _service.client.from('site_updates').insert(update.toJson());
  }
}
