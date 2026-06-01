import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../data/lead_repository.dart';
import '../../../shared/models/lead.dart';
import '../../../shared/models/construction_stage.dart';

class CreateSiteScreen extends ConsumerStatefulWidget {
  const CreateSiteScreen({super.key});

  @override
  ConsumerState<CreateSiteScreen> createState() => _CreateSiteScreenState();
}

class _CreateSiteScreenState extends ConsumerState<CreateSiteScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _clientNameController = TextEditingController();
  final _clientPhoneController = TextEditingController();
  String _selectedStage = 'excavation';
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _clientNameController.dispose();
    _clientPhoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);
    try {
      final lead = Lead(
        id: '',
        name: _nameController.text.trim(),
        address: _addressController.text.trim().isEmpty
            ? null
            : _addressController.text.trim(),
        currentStage: _selectedStage,
        clientName: _clientNameController.text.trim().isEmpty
            ? null
            : _clientNameController.text.trim(),
        clientPhone: _clientPhoneController.text.trim().isEmpty
            ? null
            : _clientPhoneController.text.trim(),
        createdAt: DateTime.now(),
      );
      await ref.read(leadRepositoryProvider).createLead(lead);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to create site: ${e.toString()}')),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Site')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(20.w),
          children: [
            _label('Site Name *'),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(hintText: 'e.g. Sharma Residence, Sector 22'),
              validator: (v) => (v == null || v.isEmpty) ? 'Required' : null,
            ),
            SizedBox(height: 16.h),
            _label('Address'),
            TextFormField(
              controller: _addressController,
              decoration: const InputDecoration(hintText: 'Full site address'),
            ),
            SizedBox(height: 16.h),
            _label('Client Name'),
            TextFormField(
              controller: _clientNameController,
              decoration: const InputDecoration(hintText: 'Homeowner / Client'),
            ),
            SizedBox(height: 16.h),
            _label('Client Phone'),
            TextFormField(
              controller: _clientPhoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(hintText: '+91 98765 43210'),
            ),
            SizedBox(height: 16.h),
            _label('Starting Stage'),
            DropdownButtonFormField<String>(
              value: _selectedStage,
              decoration: InputDecoration(
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              items: ConstructionStage.all.map((s) => DropdownMenuItem(
                value: s.id,
                child: Text(s.label),
              )).toList(),
              onChanged: (v) => setState(() => _selectedStage = v!),
            ),
            SizedBox(height: 32.h),
            _isLoading
                ? const Center(child: CircularProgressIndicator())
                : ElevatedButton(
                    onPressed: _submit,
                    child: const Text('Create Site'),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
        padding: EdgeInsets.only(bottom: 6.h),
        child: Text(text,
            style: TextStyle(fontSize: 13.sp, fontWeight: FontWeight.w600)),
      );
}
