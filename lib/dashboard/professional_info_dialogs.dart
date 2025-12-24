import 'package:flutter/material.dart';
import '../services/user_service.dart';

class AddExperienceDialog extends StatefulWidget {
  final String uid;
  const AddExperienceDialog({super.key, required this.uid});
  @override
  State<AddExperienceDialog> createState() => _AddExperienceDialogState();
}

class _AddExperienceDialogState extends State<AddExperienceDialog> {
  final _roleController = TextEditingController();
  final _companyController = TextEditingController();
  final _durationController = TextEditingController();
  final _descriptionController = TextEditingController();
  bool _isLoading = false;

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      await UserService.addExperience(widget.uid, {
        'role': _roleController.text.trim(),
        'company': _companyController.text.trim(),
        'duration': _durationController.text.trim(),
        'description': _descriptionController.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Experience"),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _roleController,
              decoration: const InputDecoration(
                labelText: "Role (e.g. Senior dev)",
              ),
            ),
            TextField(
              controller: _companyController,
              decoration: const InputDecoration(labelText: "Company"),
            ),
            TextField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: "Duration (e.g. 2020 - 2023)",
              ),
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
          ],
        ),
      ),
      actions: [
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _save, child: const Text("Add")),
      ],
    );
  }
}

class AddEducationDialog extends StatefulWidget {
  final String uid;
  const AddEducationDialog({super.key, required this.uid});
  @override
  State<AddEducationDialog> createState() => _AddEducationDialogState();
}

class _AddEducationDialogState extends State<AddEducationDialog> {
  final _degreeController = TextEditingController();
  final _schoolController = TextEditingController();
  final _yearController = TextEditingController();
  bool _isLoading = false;

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      await UserService.addEducation(widget.uid, {
        'degree': _degreeController.text.trim(),
        'school': _schoolController.text.trim(),
        'year': _yearController.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Education"),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _degreeController,
              decoration: const InputDecoration(
                labelText: "Degree (e.g. B.Tech)",
              ),
            ),
            TextField(
              controller: _schoolController,
              decoration: const InputDecoration(labelText: "University/School"),
            ),
            TextField(
              controller: _yearController,
              decoration: const InputDecoration(
                labelText: "Year (e.g. 2019-2023)",
              ),
            ),
          ],
        ),
      ),
      actions: [
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _save, child: const Text("Add")),
      ],
    );
  }
}

class AddProjectDialog extends StatefulWidget {
  final String uid;
  const AddProjectDialog({super.key, required this.uid});
  @override
  State<AddProjectDialog> createState() => _AddProjectDialogState();
}

class _AddProjectDialogState extends State<AddProjectDialog> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _linkController = TextEditingController();
  bool _isLoading = false;

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      await UserService.addProject(widget.uid, {
        'title': _titleController.text.trim(),
        'description': _descController.text.trim(),
        'link': _linkController.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Project"),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(labelText: "Project Title"),
            ),
            TextField(
              controller: _descController,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
            TextField(
              controller: _linkController,
              decoration: const InputDecoration(
                labelText: "Link (GitHub/Live)",
              ),
            ),
          ],
        ),
      ),
      actions: [
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _save, child: const Text("Add")),
      ],
    );
  }
}

class AddCertificationDialog extends StatefulWidget {
  final String uid;
  const AddCertificationDialog({super.key, required this.uid});
  @override
  State<AddCertificationDialog> createState() => _AddCertificationDialogState();
}

class _AddCertificationDialogState extends State<AddCertificationDialog> {
  final _nameController = TextEditingController();
  final _issuerController = TextEditingController();
  final _yearController = TextEditingController();
  bool _isLoading = false;

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      await UserService.addCertification(widget.uid, {
        'name': _nameController.text.trim(),
        'issuer': _issuerController.text.trim(),
        'year': _yearController.text.trim(),
      });
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Add Certification"),
      content: SingleChildScrollView(
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Certification Name",
              ),
            ),
            TextField(
              controller: _issuerController,
              decoration: const InputDecoration(
                labelText: "Issuer (e.g. Google)",
              ),
            ),
            TextField(
              controller: _yearController,
              decoration: const InputDecoration(labelText: "Year"),
            ),
          ],
        ),
      ),
      actions: [
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _save, child: const Text("Add")),
      ],
    );
  }
}

class EditSkillsDialog extends StatefulWidget {
  final String uid;
  final List<dynamic> currentSkills;
  const EditSkillsDialog({
    super.key,
    required this.uid,
    required this.currentSkills,
  });
  @override
  State<EditSkillsDialog> createState() => _EditSkillsDialogState();
}

class _EditSkillsDialogState extends State<EditSkillsDialog> {
  final _controller = TextEditingController();
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _controller.text = widget.currentSkills.join(", ");
  }

  Future<void> _save() async {
    setState(() => _isLoading = true);
    try {
      List<String> skills = _controller.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList();
      await UserService.updateSkills(widget.uid, skills);
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted)
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Error: $e")));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text("Edit Skills"),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text("Enter skills separated by commas"),
          TextField(
            controller: _controller,
            decoration: const InputDecoration(
              labelText: "Skills (e.g. Flutter, Dart)",
            ),
            maxLines: 3,
          ),
        ],
      ),
      actions: [
        _isLoading
            ? const CircularProgressIndicator()
            : ElevatedButton(onPressed: _save, child: const Text("Save")),
      ],
    );
  }
}
