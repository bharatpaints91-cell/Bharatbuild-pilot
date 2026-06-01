import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/services/supabase_service.dart';
import '../../auth/data/auth_repository.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(supabaseServiceProvider).currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: EdgeInsets.all(20.w),
        children: [
          Center(
            child: CircleAvatar(
              radius: 44,
              backgroundColor: Theme.of(context)
                  .colorScheme
                  .primary
                  .withValues(alpha: 0.15),
              child: Icon(Icons.person,
                  size: 48, color: Theme.of(context).colorScheme.primary),
            ),
          ),
          SizedBox(height: 20.h),
          if (user != null) ...[
            _InfoTile(
              icon: Icons.phone,
              label: 'Phone',
              value: user.phone ?? 'Not set',
            ),
            _InfoTile(
              icon: Icons.badge_outlined,
              label: 'User ID',
              value: user.id,
            ),
          ],
          SizedBox(height: 32.h),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
            ),
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  const _InfoTile(
      {required this.icon, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12.h),
      child: ListTile(
        leading: Icon(icon, color: Theme.of(context).colorScheme.primary),
        title: Text(label,
            style: TextStyle(fontSize: 12.sp, color: Colors.grey[600])),
        subtitle: Text(value,
            style: TextStyle(fontSize: 15.sp, fontWeight: FontWeight.w600)),
      ),
    );
  }
}
