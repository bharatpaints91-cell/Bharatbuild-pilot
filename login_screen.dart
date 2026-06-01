import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../data/auth_repository.dart';
import '../../../core/theme/app_theme.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  bool _isLoading = false;
  String? _error;

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  bool _isValidPhone(String phone) {
    // Accept +91XXXXXXXXXX or 10-digit Indian number
    final clean = phone.replaceAll(RegExp(r'\s'), '');
    return RegExp(r'^(\+91)?[6-9]\d{9}$').hasMatch(clean);
  }

  String _normalizePhone(String phone) {
    final clean = phone.replaceAll(RegExp(r'\s'), '');
    if (clean.startsWith('+91')) return clean;
    if (clean.length == 10) return '+91$clean';
    return clean;
  }

  Future<void> _handleLogin() async {
    final rawPhone = _phoneController.text.trim();
    if (!_isValidPhone(rawPhone)) {
      setState(() => _error = 'Enter a valid 10-digit Indian mobile number');
      return;
    }
    setState(() { _isLoading = true; _error = null; });
    try {
      final phone = _normalizePhone(rawPhone);
      await ref.read(authRepositoryProvider).sendOtp(phone);
      if (mounted) context.push('/verify', extra: phone);
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(24.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.construction, size: 56,
                  color: AppTheme.primaryOrange),
              SizedBox(height: 16.h),
              Text(
                'BharatBuild',
                style: TextStyle(
                  fontSize: 32.sp,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.primaryOrange,
                ),
              ),
              SizedBox(height: 8.h),
              Text(
                'Construction tracking for your team',
                style: TextStyle(fontSize: 15.sp, color: AppTheme.concreteGray),
              ),
              SizedBox(height: 40.h),
              Text('Mobile Number',
                  style: TextStyle(
                      fontSize: 13.sp, fontWeight: FontWeight.w600)),
              SizedBox(height: 8.h),
              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                onChanged: (_) {
                  if (_error != null) setState(() => _error = null);
                },
                decoration: InputDecoration(
                  hintText: '98765 43210',
                  prefixText: '+91  ',
                  prefixIcon: const Icon(Icons.phone_android),
                  errorText: _error,
                ),
              ),
              SizedBox(height: 24.h),
              _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : ElevatedButton(
                      onPressed: _handleLogin,
                      child: const Text('Get OTP'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
