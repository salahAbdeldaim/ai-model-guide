import 'package:flutter/material.dart';

import '../core/utils/validators.dart';
import '../models/student_profile.dart';

/// Student profile form reused by onboarding and profile editing.
///
/// It owns its [GlobalKey] and controller, validates before submitting, and
/// disposes the controller when removed from the tree.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.submitLabel,
    required this.onSubmit,
    this.initialProfile,
    this.compact = false,
  });

  final String submitLabel;
  final ValueChanged<StudentProfile> onSubmit;
  final StudentProfile? initialProfile;

  /// Tighter spacing so onboarding fits one phone screen.
  final bool compact;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends State<ProfileForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late String _level;
  late String _interest;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialProfile?.name ?? '',
    );
    _level = widget.initialProfile?.level ?? StudentProfile.studyLevels.first;
    _interest =
        widget.initialProfile?.interest ?? StudentProfile.interests.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    widget.onSubmit(
      StudentProfile(
        name: _nameController.text.trim(),
        level: _level,
        interest: _interest,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          TextFormField(
            controller: _nameController,
            textInputAction: TextInputAction.next,
            decoration: const InputDecoration(
              labelText: 'اسمك',
              hintText: 'مثال: صلاح',
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: Validators.studentName,
          ),
          SizedBox(height: widget.compact ? 10 : 16),
          DropdownButtonFormField<String>(
            initialValue: _level,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'مستواك الدراسي',
              prefixIcon: Icon(Icons.school_outlined),
            ),
            items: StudentProfile.studyLevels
                .map(
                  (level) => DropdownMenuItem<String>(
                    value: level,
                    child: Text(level),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) {
              if (value != null) setState(() => _level = value);
            },
            validator: Validators.requiredChoice,
          ),
          SizedBox(height: widget.compact ? 10 : 16),
          DropdownButtonFormField<String>(
            initialValue: _interest,
            isExpanded: true,
            decoration: const InputDecoration(
              labelText: 'اهتمامك الرئيسي',
              prefixIcon: Icon(Icons.interests_outlined),
            ),
            items: StudentProfile.interests
                .map(
                  (interest) => DropdownMenuItem<String>(
                    value: interest,
                    child: Text(interest),
                  ),
                )
                .toList(growable: false),
            onChanged: (value) {
              if (value != null) setState(() => _interest = value);
            },
            validator: Validators.requiredChoice,
          ),
          SizedBox(height: widget.compact ? 14 : 24),
          FilledButton.icon(
            onPressed: _submit,
            icon: const Icon(Icons.arrow_back),
            label: Text(widget.submitLabel),
          ),
        ],
      ),
    );
  }
}
