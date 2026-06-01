import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../shared/providers/lead_provider.dart';
import '../widgets/site_card.dart';
import '../../auth/data/auth_repository.dart';

class SiteListScreen extends ConsumerWidget {
  const SiteListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final leadsAsync = ref.watch(leadProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('BharatBuild'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_outline),
            tooltip: 'Profile',
            onPressed: () => context.push('/profile'),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sign out',
            onPressed: () => ref.read(authRepositoryProvider).signOut(),
          ),
        ],
      ),
      body: leadsAsync.when(
        data: (leads) => leads.isEmpty
            ? const _EmptyState()
            : ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: leads.length,
                itemBuilder: (context, i) => SiteCard(lead: leads[i]),
              ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.cloud_off, size: 48, color: Colors.grey),
                const SizedBox(height: 12),
                Text('Could not load sites',
                    style: TextStyle(color: Colors.grey[600])),
                const SizedBox(height: 8),
                Text(e.toString(),
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                    textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/create-site'),
        icon: const Icon(Icons.add),
        label: const Text('New Site'),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.construction, size: 72, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text('No sites yet',
              style: TextStyle(fontSize: 18, color: Colors.grey[600])),
          const SizedBox(height: 8),
          Text('Tap + New Site to get started',
              style: TextStyle(color: Colors.grey[400])),
        ],
      ),
    );
  }
}
