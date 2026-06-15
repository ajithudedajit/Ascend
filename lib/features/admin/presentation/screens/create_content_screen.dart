import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers/admin_providers.dart';

/// Generic content creation form. The field set adapts to the target
/// collection. Client validation mirrors the server zod schema; the server
/// re-validates and is the source of truth.
class CreateContentScreen extends ConsumerStatefulWidget {
  const CreateContentScreen({super.key, required this.collection});
  final String collection;

  @override
  ConsumerState<CreateContentScreen> createState() =>
      _CreateContentScreenState();
}

class _CreateContentScreenState extends ConsumerState<CreateContentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fields = <String, TextEditingController>{};

  bool get _isDocument =>
      widget.collection == 'notes' || widget.collection == 'pyqs';
  bool get _isExperience => widget.collection == 'experiences';

  List<String> get _fieldNames {
    if (_isExperience) return ['authorName', 'company', 'role', 'content'];
    if (_isDocument) return ['title', 'subject', 'branch', 'year', 'fileUrl'];
    return ['title', 'description', 'organizer', 'applyLink'];
  }

  @override
  void initState() {
    super.initState();
    for (final f in _fieldNames) {
      _fields[f] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (final c in _fields.values) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final data = <String, Object?>{
      for (final e in _fields.entries)
        if (e.value.text.trim().isNotEmpty) e.key: e.value.text.trim(),
    };
    if (_isDocument) data['fileSize'] = 0; // populated by upload flow
    final ok = await ref
        .read(createContentControllerProvider.notifier)
        .submit(widget.collection, data);
    if (ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Created')));
      context.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(createContentControllerProvider);
    return Scaffold(
      appBar: AppBar(title: Text('Create ${widget.collection}')),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              for (final f in _fieldNames)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: TextFormField(
                    controller: _fields[f],
                    decoration: InputDecoration(labelText: f),
                    maxLines: f == 'content' || f == 'description' ? 4 : 1,
                    validator: (v) {
                      final optional = f == 'applyLink';
                      if (!optional && (v == null || v.trim().isEmpty)) {
                        return 'Required';
                      }
                      return null;
                    },
                  ),
                ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: state.isLoading ? null : _submit,
                child: state.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text('Create'),
              ),
              if (state.hasError)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  child: Text(
                    'Could not create. Check your permissions and inputs.',
                    style: TextStyle(color: Theme.of(context).colorScheme.error),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
