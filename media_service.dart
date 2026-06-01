import 'package:image_picker/image_picker.dart';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final mediaServiceProvider = Provider<MediaService>((ref) => MediaService());

class MediaService {
  final _picker = ImagePicker();

  /// Returns compressed image bytes. Works on Android, iOS, and Web.
  Future<List<int>?> pickAndCompressImageBytes({
    ImageSource source = ImageSource.camera,
  }) async {
    final XFile? photo = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );
    if (photo == null) return null;

    final originalBytes = await photo.readAsBytes();

    // flutter_image_compress works on mobile; on web it returns null — fall back to original
    final XFile? compressed = await FlutterImageCompress.compressWithList(
      originalBytes,
      quality: 70,
      minWidth: 1024,
    ).then((bytes) => bytes.isNotEmpty
        ? XFile.fromData(bytes, mimeType: 'image/jpeg')
        : null)
        .catchError((_) => null);

    if (compressed != null) {
      return await compressed.readAsBytes();
    }
    return originalBytes;
  }
}
