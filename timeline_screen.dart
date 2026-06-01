import 'package:image_picker/image_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../shared/providers/timeline_provider.dart';
import '../widgets/timeline_item.dart';
import '../widgets/add_text_update_dialog.dart';
import '../../upload/services/media_service.dart';
import '../../upload/data/upload_repository.dart';
import '../../../shared/models/site_update.dart';
import '../../../core/services/supabase_service.dart';

class TimelineScreen extends ConsumerWidget {
  final String leadId;
  const TimelineScreen({super.key, required this.leadId});

  Future<void> _handlePhotoUpload(WidgetRef ref, BuildContext context) async {
    final mediaService = ref.read(mediaServiceProvider);
    final uploadRepo  = ref.read(uploadRepositoryProvider);
    final user        = ref.read(supabaseServiceProvider).currentUser;
    if (user == null) return;

    final bytes = await mediaService.pickAndCompressImageBytes();
    if (bytes == null) return;

    try {
      final path = '$leadId/${DateTime.now().millisecondsSinceEpoch}.jpg';
      final url  = await uploadRepo.uploadBytes('site-assets', path, bytes);

      if (!context.mounted) return;

      final update = SiteUpdate(
        id: '',
        leadId: leadId,
        createdBy: user.id,
        updateType: 'image',
        mediaUrl: url,
        createdAt: DateTime.now(),
      );
      await uploadRepo.saveUpdateRecord(update);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Upload failed: ${e.toString()}')),
        );
      }
    }
  }

  void _showTextDialog(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => AddTextUpdateDialog(leadId: leadId),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timelineAsync = ref.watch(timelineProvider(leadId));

    return Scaffold(
      appBar: AppBar(title: const Text('Site Timeline')),
      body: timelineAsync.when(
        data: (updates) => updates.isEmpty
            ? const Center(
                child: Text('No updates yet. Be the first to post!'))
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: updates.length,
                itemBuilder: (_, i) => TimelineItem(update: updates[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
      ),
      bottomNavigationBar: BottomAppBar(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            IconButton(
              icon: const Icon(Icons.camera_alt),
              tooltip: 'Photo',
              onPressed: () => _handlePhotoUpload(ref, context),
            ),
            IconButton(
              icon: const Icon(Icons.photo_library),
              tooltip: 'Gallery',
              onPressed: () async {
                final mediaService = ref.read(mediaServiceProvider);
                final uploadRepo  = ref.read(uploadRepositoryProvider);
                final user        = ref.read(supabaseServiceProvider).currentUser;
                if (user == null) return;
                final bytes = await mediaService.pickAndCompressImageBytes(
                  source: ImageSource.gallery,
                );
                if (bytes == null) return;
                try {
                  final path = '$leadId/${DateTime.now().millisecondsSinceEpoch}.jpg';
                  final url  = await uploadRepo.uploadBytes('site-assets', path, bytes);
                  if (!context.mounted) return;
                  await uploadRepo.saveUpdateRecord(SiteUpdate(
                    id: '', leadId: leadId, createdBy: user.id,
                    updateType: 'image', mediaUrl: url, createdAt: DateTime.now(),
                  ));
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Upload failed: ${e.toString()}')),
                    );
                  }
                }
              },
            ),
            IconButton(
              icon: const Icon(Icons.mic),
              tooltip: 'Voice note — Sprint 2',
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Voice notes coming in Sprint 2')),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.edit),
              tooltip: 'Text note',
              onPressed: () => _showTextDialog(context),
            ),
          ],
        ),
      ),
    );
  }
}
