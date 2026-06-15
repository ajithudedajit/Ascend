import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/student_profile.dart';
import '../providers/onboarding_providers.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  Year? _year;
  Branch? _branch;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final profile = StudentProfile(
      displayName: _nameController.text,
      year: _year!,
      branch: _branch!,
    );
    final ok = await ref.read(onboardingControllerProvider.notifier).submit(profile);
    if (ok && mounted) context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(onboardingControllerProvider);
    final loading = state.isLoading;

    return Scaffold(
      appBar: AppBar(title: const Text('Set up your profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _formKey,
            child: ListView(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  textCapitalization: TextCapitalization.words,
                  validator: (v) => (v == null || v.trim().length < 2)
                      ? 'Enter your name'
                      : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Year>(
                  initialValue: _year,
                  decoration: const InputDecoration(labelText: 'Year'),
                  items: Year.values
                      .map((y) => DropdownMenuItem(value: y, child: Text(y.label)))
                      .toList(),
                  onChanged: (v) => setState(() => _year = v),
                  validator: (v) => v == null ? 'Select your year' : null,
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<Branch>(
                  initialValue: _branch,
                  decoration: const InputDecoration(labelText: 'Branch'),
                  items: Branch.values
                      .map((b) => DropdownMenuItem(value: b, child: Text(b.label)))
                      .toList(),
                  onChanged: (v) => setState(() => _branch = v),
                  validator: (v) => v == null ? 'Select your branch' : null,
                ),
                const SizedBox(height: 32),
                FilledButton(
                  onPressed: loading ? null : _submit,
                  child: loading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Continue'),
                ),
                if (state.hasError)
                  Padding(
                    padding: const EdgeInsets.only(top: 16),
                    child: Text(
                      'Could not save profile. Please try again.',
                      style: TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
