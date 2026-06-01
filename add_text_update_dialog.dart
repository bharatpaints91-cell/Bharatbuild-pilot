import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../shared/models/site_update.dart';
import '../../upload/data/upload_repository.dart';
import '../../../core/services/supabase_service.dart';

class AddTextUpdateDialog extends ConsumerStatefulWidget {
  final String leadId;
  const AddTextUpdateDialog({super.key, required this.leadId});

  @override
  ConsumerState<AddTextUpdateDialog> createState() => _AddTextUpdateDialogState();
}

class _AddTextUpdateDialogState extends ConsumerState<AddTextUpdateDialog> {
  final _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    setState(() => _isLoading = true);
    try {
      final user = ref.read(supabaseServiceProvider).currentUser!;
      final update = SiteUpdate(
        id: '',
        leadId: widget.leadId,
        createdBy: user.id,
        updateType: 'text',
        contentText: text,
        createdAt: DateTime.now(),
      );
      await ref.read(uploadRepositoryProvider).saveUpdateRecord(update);
      if (mounted) Navigator.of(context).pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to post: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Add Note'),
      content: TextField(
        controller: _controller,
        maxLines: 4,
        decoration: const InputDecoration(
          hintText: 'e.g. Brickwork complete on east wall. Plumbing starts tomorrow.',
        ),
        autofocus: true,
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        _isLoading
            ? const Padding(
                padding: EdgeInsets.all(12),
                child: SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
              )
            : ElevatedButton(
                style: ElevatedButton.styleFrom(
                  minimumSize: Size(80.w, 40.h),
                ),
                onPressed: _submit,
                child: const Text('Post'),
              ),
      ],
    );
  }
}
