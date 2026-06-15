import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/admin_providers.dart';

/// Admin landing screen. Role-gated on the client for UX; all writes are
/// re-authorized server-side by Cloud Functions.
class AdminScreen extends ConsumerWidget {
  const AdminScreen({super.key});

  static const _collections = {
    'internships': 'Add Internship',
    'hackathons': 'Add Hackathon',
    'certifications': 'Add Certification',
    'notes': 'Add Notes',
    'pyqs': 'Add PYQ',
    'experiences': 'Add Senior Experience',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(isAdminProvider);

    if (!isAdmin) {
      return const Scaffold(
        body: Center(child: Text('Access denied')),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Admin')),
      body: ListView(
        children: [
          for (final entry in _collections.entries)
            ListTile(
              leading: const Icon(Icons.add_box_outlined),
              title: Text(entry.value),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/admin/create', extra: entry.key),
            ),
        ],
      ),
    );
  }
}
