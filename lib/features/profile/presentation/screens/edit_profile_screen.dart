import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../onboarding/domain/entities/student_profile.dart';
import '../../domain/entities/user_profile.dart';
import '../providers/profile_providers.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  Year? _year;
  Branch? _branch;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save(UserProfile current) async {
    if (!_formKey.currentState!.validate()) return;
    final updated = UserProfile(
      uid: current.uid,
      email: current.email,
      displayName: _nameController.text,
      year: _year,
      branch: _branch,
      photoUrl: current.photoUrl,
    );
    final ok = await ref.read(profileEditControllerProvider.notifier).save(updated);
    if (ok && mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(profileProvider);
    final editState = ref.watch(profileEditControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: profileAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => const Center(child: Text('Could not load profile')),
        data: (profile) {
          if (profile == null) return const SizedBox.shrink();
          if (!_initialized) {
            _nameController.text = profile.displayName;
            _year = profile.year;
            _branch = profile.branch;
            _initialized = true;
          }
          return Padding(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: ListView(
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Full name'),
                    validator: (v) => (v == null || v.trim().length < 2)
                        ? 'Enter your name'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Year>(
                    initialValue: _year,
                    decoration: const InputDecoration(labelText: 'Year'),
                    items: Year.values
                        .map((y) =>
                            DropdownMenuItem(value: y, child: Text(y.label)))
                        .toList(),
                    onChanged: (v) => setState(() => _year = v),
                    validator: (v) => v == null ? 'Select your year' : null,
                  ),
                  const SizedBox(height: 16),
                  DropdownButtonFormField<Branch>(
                    initialValue: _branch,
                    decoration: const InputDecoration(labelText: 'Branch'),
                    items: Branch.values
                        .map((b) =>
                            DropdownMenuItem(value: b, child: Text(b.label)))
                        .toList(),
                    onChanged: (v) => setState(() => _branch = v),
                    validator: (v) => v == null ? 'Select your branch' : null,
                  ),
                  const SizedBox(height: 32),
                  FilledButton(
                    onPressed: editState.isLoading ? null : () => _save(profile),
                    child: editState.isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Save'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
