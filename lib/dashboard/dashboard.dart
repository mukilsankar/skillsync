import 'dart:io';
import 'package:flutter/foundation.dart'; // [NEW] for kIsWeb
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:firebase_auth/firebase_auth.dart'; // [NEW]
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:read_pdf_text/read_pdf_text.dart';
import 'package:url_launcher/url_launcher.dart'; // [NEW]
import '../services/apyhub_service.dart';
import '../services/user_service.dart'; // [NEW]
import 'package:job/Screens/menudrawer/menudrawer.dart';
import 'jobmatching.dart';
import 'edit_profile_dialog.dart'; // [NEW]
import 'professional_info_dialogs.dart'; // [NEW]

class UserDashboard extends StatefulWidget {
  const UserDashboard({super.key});

  @override
  State<UserDashboard> createState() => _UserDashboardState();
}

class _UserDashboardState extends State<UserDashboard> {
  bool _isResumeUploading = false;
  bool _isAvatarUploading = false;
  List<String> _jobSuggestions = [];
  User? currentUser = FirebaseAuth.instance.currentUser;

  Future<void> _pickAndUploadResume(String? currentResumeName) async {
    if (currentUser == null) return;

    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null) {
        setState(() => _isResumeUploading = true);

        PlatformFile platformFile = result.files.single;
        String fileName = platformFile.name;

        File? file;
        Uint8List? bytes;

        if (kIsWeb) {
          bytes = platformFile.bytes;
        } else {
          if (platformFile.path != null) {
            file = File(platformFile.path!);
          }
        }

        // Extract Text (Mobile Only & Supported Platforms)
        String extractedText = "";
        try {
          // Check for mobile platforms safely without crashing web
          if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
            if (file != null) {
              extractedText = await ReadPdfText.getPDFtext(file.path);
            }
          }
        } catch (e) {
          debugPrint("Text extraction failed or unsupported: $e");
          extractedText = "";
        }

        // Upload using Service
        await UserService.uploadResume(
          uid: currentUser!.uid,
          file: file,
          bytes: bytes,
          fileName: fileName,
          extractedText: extractedText,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Resume Uploaded Successfully!")),
          );
        }

        // Fetch Suggestions
        if (extractedText.isNotEmpty) {
          _fetchSuggestions(extractedText);
        } else {
          _fetchSuggestions("Software Engineer");
        }
      }
    } catch (e) {
      debugPrint("Error uploading resume: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Upload Failed: $e")));
      }
    } finally {
      if (mounted) setState(() => _isResumeUploading = false);
    }
  }

  Future<void> _pickAndUploadAvatar() async {
    if (currentUser == null) return;
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.image,
      );

      if (result != null) {
        setState(
          () => _isAvatarUploading = true,
        ); // Reuse uploading state or add new one if needed

        PlatformFile platformFile = result.files.single;
        String fileName = platformFile.name;

        File? file;
        Uint8List? bytes;

        if (kIsWeb) {
          bytes = platformFile.bytes;
        } else {
          if (platformFile.path != null) {
            file = File(platformFile.path!);
          }
        }

        await UserService.uploadProfileImage(
          uid: currentUser!.uid,
          file: file,
          bytes: bytes,
          fileName: fileName,
        );

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Avatar Updated Successfully!")),
          );
        }
      }
    } catch (e) {
      debugPrint("Error uploading avatar: $e");
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text("Upload Failed: $e")));
      }
    } finally {
      if (mounted) setState(() => _isAvatarUploading = false);
    }
  }

  Future<void> _fetchSuggestions(String content) async {
    String payload = content.length > 2000
        ? content.substring(0, 2000)
        : content;
    final suggestions = await ApyHubService.fetchRelatedJobs(payload);
    if (mounted) {
      setState(() {
        _jobSuggestions = suggestions;
      });
    }
  }

  void _showEditProfile(Map<String, dynamic> userData) {
    showDialog(
      context: context,
      builder: (context) => EditProfileDialog(
        uid: currentUser!.uid,
        currentName: userData['name'] ?? '',
        currentTitle: userData['title'] ?? '',
        currentAbout: userData['about'] ?? '',
        currentMobile: userData['mobile'] ?? '',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (currentUser == null) {
      return const Center(child: Text("Please Login"));
    }

    return StreamBuilder<DocumentSnapshot>(
      stream: UserService.getUserStream(currentUser!.uid),
      builder: (context, snapshot) {
        // Fallback variables from FirebaseAuth
        String name = currentUser!.displayName ?? 'User';
        String email = currentUser!.email ?? '';
        String title = 'Job Seeker';
        String about = 'No bio available.';
        String? resumeUrl;
        String? resumeName;
        String mobile = "";

        if (snapshot.hasData && snapshot.data!.exists) {
          var userData = snapshot.data!.data() as Map<String, dynamic>;
          name = userData['name'] ?? name;
          title = userData['title'] ?? title;
          about = userData['about'] ?? about;
          resumeUrl = userData['resumeUrl'];
          resumeName = userData['resumeName'];
          email = userData['email'] ?? email;
          mobile = userData['mobile'] ?? "";
        }

        // Pass complete data map even if synthesized
        Map<String, dynamic> userData = {
          'name': name,
          'title': title,
          'about': about,
          'mobile': mobile,
          'email': email,
          'photoUrl': snapshot.hasData && snapshot.data!.exists
              ? (snapshot.data!.data() as Map<String, dynamic>)['photoUrl']
              : null,
        };

        return Scaffold(
          // backgroundColor: const Color(0xFFF2F6F9), // Removed to allow Theme to control background
          appBar: AppBar(
            title: Text(
              "My Profile",
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            centerTitle: true,
            backgroundColor: Colors.transparent,
            elevation: 0,
            leading: Builder(
              builder: (context) => IconButton(
                icon: const Icon(
                  Icons.sort,
                  color: Colors.blueAccent,
                  size: 30,
                ),
                onPressed: () => Scaffold.of(context).openDrawer(),
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings_outlined, color: Colors.black),
                onPressed: () {},
              ),
            ],
          ),
          drawer: const AppDrawer(),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              children: [
                // 👤 Profile Header
                _buildProfileHeader(name, title, userData),

                const SizedBox(height: 30),

                // 📤 Upload Resume Button
                _buildResumeSection(resumeUrl, resumeName),

                const SizedBox(height: 30),

                // --- EXPERIENCE ---
                _buildSectionHeader(
                  "Work Experience",
                  () => showDialog(
                    context: context,
                    builder: (_) => AddExperienceDialog(uid: currentUser!.uid),
                  ),
                ),
                const SizedBox(height: 10),
                ...((userData['experience'] as List<dynamic>? ?? []).map(
                  (e) => _buildExperienceItem(e),
                )),
                if ((userData['experience'] as List<dynamic>? ?? []).isEmpty)
                  const Text(
                    "No experience added yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                const SizedBox(height: 30),

                // --- EDUCATION ---
                _buildSectionHeader(
                  "Education",
                  () => showDialog(
                    context: context,
                    builder: (_) => AddEducationDialog(uid: currentUser!.uid),
                  ),
                ),
                const SizedBox(height: 10),
                ...((userData['education'] as List<dynamic>? ?? []).map(
                  (e) => _buildEducationItem(e),
                )),
                if ((userData['education'] as List<dynamic>? ?? []).isEmpty)
                  const Text(
                    "No education added yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                const SizedBox(height: 30),

                // --- SKILLS ---
                _buildSectionHeader(
                  "Skills",
                  () => showDialog(
                    context: context,
                    builder: (_) => EditSkillsDialog(
                      uid: currentUser!.uid,
                      currentSkills: userData['skills'] as List<dynamic>? ?? [],
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: ((userData['skills'] as List<dynamic>? ?? [])
                      .map((e) => _buildSkillChip(e.toString()))
                      .toList()),
                ),
                if ((userData['skills'] as List<dynamic>? ?? []).isEmpty)
                  const Text(
                    "No skills added yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                const SizedBox(height: 30),

                // --- PROJECTS ---
                _buildSectionHeader(
                  "Projects",
                  () => showDialog(
                    context: context,
                    builder: (_) => AddProjectDialog(uid: currentUser!.uid),
                  ),
                ),
                const SizedBox(height: 10),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: ((userData['projects'] as List<dynamic>? ?? [])
                        .map((e) => _buildProjectCard(e))
                        .toList()),
                  ),
                ),
                if ((userData['projects'] as List<dynamic>? ?? []).isEmpty)
                  const Text(
                    "No projects added yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                const SizedBox(height: 30),

                // --- CERTIFICATIONS ---
                _buildSectionHeader(
                  "Certifications",
                  () => showDialog(
                    context: context,
                    builder: (_) =>
                        AddCertificationDialog(uid: currentUser!.uid),
                  ),
                ),
                const SizedBox(height: 10),
                ...((userData['certifications'] as List<dynamic>? ?? []).map(
                  (e) => _buildCertificationItem(e),
                )),
                if ((userData['certifications'] as List<dynamic>? ?? [])
                    .isEmpty)
                  const Text(
                    "No certifications added yet.",
                    style: TextStyle(color: Colors.grey),
                  ),
                const SizedBox(height: 30),

                // 🔥 Job Suggestions CTA
                _buildJobSuggestionCard(context),

                if (_jobSuggestions.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  // Show Fetched Suggestions
                  _buildSuggestionsList(),
                ],

                const SizedBox(height: 30),

                // --- SAVED JOBS ---
                if ((userData['savedJobs'] as List<dynamic>? ?? [])
                    .isNotEmpty) ...[
                  _buildSectionHeader(
                    "Saved Jobs",
                    () {},
                  ), // No add button needed here really, or maybe "See All"
                  const SizedBox(height: 10),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: ((userData['savedJobs'] as List<dynamic>? ?? [])
                          .map((e) => _buildProjectCard(e))
                          .toList()), // Reusing ProjectCard for now as it looks similar
                    ),
                  ),
                  const SizedBox(height: 30),
                ],

                // 📊 Stats Grid
                Row(
                  children: [
                    Expanded(
                      child: _buildStatCard(
                        ((userData['savedJobs'] as List?)?.length ?? 0)
                            .toString(),
                        "Saved Jobs",
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard("5", "Applied", Colors.blue),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStatCard("2", "Interviews", Colors.green),
                    ),
                  ],
                ),

                const SizedBox(height: 30),

                // 📝 About Me
                _buildSection(
                  title: "About Me",
                  onEdit: () => _showEditProfile(userData),
                  child: Text(
                    about,
                    style: GoogleFonts.poppins(
                      color: Colors.grey.shade600,
                      height: 1.6,
                      fontSize: 13,
                    ),
                  ),
                ),

                const SizedBox(height: 100), // Bottom padding
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildResumeSection(String? resumeUrl, String? resumeName) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 20,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            "My Resume",
            style: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : const Color(0xFF2D3142),
            ),
          ),
          const SizedBox(height: 16),
          _isResumeUploading
              ? const CircularProgressIndicator()
              : ElevatedButton.icon(
                  onPressed: () => _pickAndUploadResume(resumeName),
                  icon: const Icon(Icons.upload_file),
                  label: Text(
                    resumeUrl == null ? "Upload Resume" : "Update Resume",
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blueAccent,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                  ),
                ),
          if (resumeUrl != null && resumeUrl.isNotEmpty) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () async {
                final uri = Uri.parse(resumeUrl);
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri);
                } else {
                  debugPrint("Could not launch $resumeUrl");
                }
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.description, color: Colors.green, size: 20),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      "View: $resumeName",
                      style: GoogleFonts.poppins(
                        color: Colors.green,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestionsList() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "AI Recommended Roles",
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _jobSuggestions
              .map(
                (role) => Chip(
                  label: Text(role),
                  backgroundColor: Colors.blue.shade50,
                  labelStyle: GoogleFonts.poppins(color: Colors.blue.shade900),
                ),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _buildProfileHeader(
    String name,
    String title,
    Map<String, dynamic> userData,
  ) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: CircleAvatar(
                radius: 50,
                backgroundImage:
                    (userData['photoUrl'] != null &&
                        userData['photoUrl'].isNotEmpty)
                    ? NetworkImage(userData['photoUrl'])
                    : const NetworkImage(
                        'https://i.pravatar.cc/300',
                      ), // Fallback
                backgroundColor: Colors.white,
                onBackgroundImageError: (_, __) {
                  debugPrint("Error loading avatar image");
                },
                child:
                    (userData['photoUrl'] == null ||
                        userData['photoUrl'].isEmpty)
                    ? const Icon(Icons.person, size: 50, color: Colors.grey)
                    : null,
              ),
            ),
            GestureDetector(
              onTap: () {
                // Ensure we are not already uploading
                if (!_isAvatarUploading) _pickAndUploadAvatar();
              },
              child: Container(
                padding: const EdgeInsets.all(8), // Increased touch area
                decoration: const BoxDecoration(
                  color: Colors.blueAccent,
                  shape: BoxShape.circle,
                ),
                child: _isAvatarUploading
                    ? const Padding(
                        padding: EdgeInsets.all(2.0),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.camera_alt,
                        color: Colors.white,
                        size: 20,
                      ), // Changed icon to camera
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Text(
          name,
          style: GoogleFonts.poppins(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF2D3142),
          ),
        ),
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey.shade500,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildJobSuggestionCard(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const JobMatchingScreen()),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF2E3192), Color(0xFF1BFFFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF2E3192).withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Job Matches",
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${_jobSuggestions.isNotEmpty ? _jobSuggestions.length : 12} New Recommendations",
                    style: GoogleFonts.poppins(
                      color: Colors.white.withOpacity(0.8),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, color: Colors.white, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(String count, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            count,
            style: GoogleFonts.poppins(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white
                  : color,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              fontSize: 12,
              color: Theme.of(context).textTheme.bodyMedium?.color,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Widget child,
    required VoidCallback onEdit,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: GoogleFonts.poppins(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Theme.of(context).brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF2D3142),
              ),
            ),
            GestureDetector(
              onTap: onEdit,
              child: Icon(Icons.edit, size: 18, color: Colors.grey.shade400),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.grey.withOpacity(0.05),
                blurRadius: 20,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: child,
        ),
      ],
    );
  }

  Widget _buildSectionHeader(String title, VoidCallback onAdd) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: GoogleFonts.poppins(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).brightness == Brightness.dark
                ? Colors.white
                : const Color(0xFF2D3142),
          ),
        ),
        IconButton(
          icon: const Icon(Icons.add_circle, color: Colors.blueAccent),
          onPressed: onAdd,
        ),
      ],
    );
  }

  Widget _buildExperienceItem(Map<String, dynamic> data) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data['role'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          Text(
            "${data['company'] ?? ''} • ${data['duration'] ?? ''}",
            style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
          ),
          if (data['description'] != null) ...[
            const SizedBox(height: 8),
            Text(
              data['description'],
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyMedium?.color,
                fontSize: 13,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEducationItem(Map<String, dynamic> data) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.blue.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.school, color: Colors.blue),
      ),
      title: Text(
        data['degree'] ?? '',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text("${data['school'] ?? ''} • ${data['year'] ?? ''}"),
    );
  }

  Widget _buildCertificationItem(Map<String, dynamic> data) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: const Icon(Icons.verified, color: Colors.orange),
      title: Text(
        data['name'] ?? '',
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text("${data['issuer'] ?? ''} • ${data['year'] ?? ''}"),
    );
  }

  Widget _buildProjectCard(Map<String, dynamic> data) {
    return Container(
      width: 250,
      margin: const EdgeInsets.only(right: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            data['title'] ?? '',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 8),
          Text(
            data['description'] ?? '',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(color: Colors.grey.shade600),
          ),
          const SizedBox(height: 12),
          if (data['link'] != null)
            Text(
              data['link'],
              style: const TextStyle(color: Colors.blue, fontSize: 12),
            ),
        ],
      ),
    );
  }

  Widget _buildSkillChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF2C2C3E)
            : const Color(0xFFF2F6F9),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: GoogleFonts.poppins(
          fontWeight: FontWeight.w500,
          fontSize: 12,
          color: Theme.of(context).brightness == Brightness.dark
              ? Colors.white
              : Colors.black87,
        ),
      ),
    );
  }
}
