import 'package:flutter/material.dart';
import '../services/user_service.dart';

class EditProfileDialog extends StatefulWidget {
  final String uid;
  final String currentName;
  final String currentTitle;
  final String currentAbout;
  final String currentMobile;

  const EditProfileDialog({
    super.key,
    required this.uid,
    required this.currentName,
    required this.currentTitle,
    required this.currentAbout,
    required this.currentMobile,
  });

  @override
  State<EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<EditProfileDialog> {
  late TextEditingController _nameController;
  late TextEditingController _titleController;
  late TextEditingController _aboutController;
  late TextEditingController _mobileController;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.currentName);
    _titleController = TextEditingController(text: widget.currentTitle);
    _aboutController = TextEditingController(text: widget.currentAbout);
    _mobileController = TextEditingController(text: widget.currentMobile);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _titleController.dispose();
    _aboutController.dispose();
    _mobileController.dispose();
    super.dispose();
  }

  Future<void> _saveChanges() async {
    setState(() => _isLoading = true);
    try {
      await UserService.updateUserProfile(
        uid: widget.uid,
        name: _nameController.text.trim(),
        title: _titleController.text.trim(),
        about: _aboutController.text.trim(),
        mobile: _mobileController.text.trim(),
      ).timeout(
        const Duration(seconds: 5),
        onTimeout: () {
          // If it takes too long, just close the dialog (optimistic consistency)
          // or throw to show error. Let's throw to be safe but close it.
          throw "Connection timed out. Changes may update later.";
        },
      );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        Navigator.pop(context); // Close anyway to prevent sticking
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Note: $e")));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "Edit Profile",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: "Full Name",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: "Job Title",
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _mobileController,
                decoration: const InputDecoration(
                  labelText: "Mobile Number",
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _aboutController,
                decoration: const InputDecoration(
                  labelText: "About Me",
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 20),
              _isLoading
                  ? const CircularProgressIndicator()
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text("Cancel"),
                        ),
                        ElevatedButton(
                          onPressed: _saveChanges,
                          child: const Text("Save"),
                        ),
                      ],
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
