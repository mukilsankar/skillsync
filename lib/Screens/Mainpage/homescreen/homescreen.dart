import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/api_service.dart';
import '../../menudrawer/menudrawer.dart';
import 'package:firebase_auth/firebase_auth.dart'; // [NEW]
import 'package:cloud_firestore/cloud_firestore.dart'; // [NEW]
import '../../../services/user_service.dart'; // [NEW]

import '../main_navigation.dart';
import '../resume.dart';
import '../../../chatbot/career_chatbot.dart';
import 'package:google_fonts/google_fonts.dart';
import 'job_listing_screen.dart';
import 'all_jobs.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<List<dynamic>> _jobsFuture;

  @override
  void initState() {
    super.initState();
    _jobsFuture = ApiService.fetchRemoteJobs();
  }

  @override
  Widget build(BuildContext context) {
    var theme = Theme.of(context);
    return Scaffold(
      // backgroundColor: const Color(0xFFF8F9FD), // Removed for Dark Mode
      drawer: const AppDrawer(),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.sort, color: Colors.blueAccent, size: 30),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1E1E1E)
                  : Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Icon(Icons.mail_outline, color: Colors.blueAccent),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),

            // 🔹 SEARCH BAR
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).brightness == Brightness.dark
                    ? const Color(0xFF1E1E1E)
                    : Colors.white,
                borderRadius: BorderRadius.circular(30),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return Autocomplete<String>(
                    optionsBuilder: (TextEditingValue textEditingValue) {
                      if (textEditingValue.text.isEmpty) {
                        return const Iterable<String>.empty();
                      }
                      const List<String> kOptions = [
                        'Android',
                        'Angular',
                        'Backend',
                        'Copywriter',
                        'Customer Support',
                        'Data Scientist',
                        'Design',
                        'DevOps',
                        'Education',
                        'Electrical',
                        'Engineer',
                        'Engineering',
                        'English',
                        'Entry Level',
                        'Executive',
                        'Finance',
                        'Flutter',
                        'Frontend',
                        'Full Stack',
                        'Golang',
                        'HR',
                        'iOS',
                        'Java',
                        'Javascript',
                        'Junior',
                        'Legal',
                        'Management',
                        'Manager',
                        'Marketing',
                        'Medical',
                        'Mobile Developer',
                        'Node.js',
                        'PHP',
                        'Product Manager',
                        'Python',
                        'React',
                        'Remote',
                        'Ruby',
                        'Sales',
                        'Senior',
                        'Software Engineer',
                        'Support',
                        'Swift',
                        'System Administrator',
                        'Teaching',
                        'UI/UX',
                        'Video Editor',
                        'Web Developer',
                        'Writing',
                      ];
                      return kOptions.where((String option) {
                        return option.toLowerCase().contains(
                          textEditingValue.text.toLowerCase(),
                        );
                      });
                    },
                    onSelected: (String selection) {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => JobListingScreen(
                            title: "Search: $selection",
                            tag: selection,
                          ),
                        ),
                      );
                    },
                    fieldViewBuilder:
                        (
                          BuildContext context,
                          TextEditingController textEditingController,
                          FocusNode focusNode,
                          VoidCallback onFieldSubmitted,
                        ) {
                          return TextField(
                            controller: textEditingController,
                            focusNode: focusNode,
                            textInputAction: TextInputAction.search,
                            onSubmitted: (value) {
                              if (value.trim().isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => JobListingScreen(
                                      title: "Search: $value",
                                      tag: value.trim(),
                                    ),
                                  ),
                                );
                              }
                            },
                            decoration: const InputDecoration(
                              hintText: "Search (e.g. Eng...)",
                              prefixIcon: Icon(
                                Icons.search,
                                color: Colors.grey,
                              ),
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                vertical: 15,
                              ),
                            ),
                          );
                        },
                    optionsViewBuilder:
                        (
                          BuildContext context,
                          AutocompleteOnSelected<String> onSelected,
                          Iterable<String> options,
                        ) {
                          return Align(
                            alignment: Alignment.topLeft,
                            child: Material(
                              elevation: 4,
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white,
                              child: Container(
                                width: constraints.maxWidth,
                                constraints: const BoxConstraints(
                                  maxHeight: 200,
                                ),
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  shrinkWrap: true,
                                  itemCount: options.length,
                                  itemBuilder:
                                      (BuildContext context, int index) {
                                        final String option = options.elementAt(
                                          index,
                                        );
                                        return ListTile(
                                          title: Text(option),
                                          onTap: () => onSelected(option),
                                        );
                                      },
                                ),
                              ),
                            ),
                          );
                        },
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // 🔹 SHORTCUTS
            Text(
              "Shortcuts",
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: theme.brightness == Brightness.dark
                    ? Colors.white
                    : const Color(0xFF1E1E2C),
              ),
            ),
            const SizedBox(height: 16),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildShortcut(
                  const Color(0xFFFFA726), // Orange
                  Icons.search,
                  "Explore Jobs",
                  () => MainNavigation.navKey.currentState?.changeTab(1),
                ),
                _buildShortcut(
                  const Color(0xFF66BB6A), // Green
                  Icons.smart_toy,
                  "Career Assistant",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const CareerChatbot()),
                  ),
                ),
                _buildShortcut(
                  const Color(0xFFAB47BC), // Purple
                  Icons.book,
                  "Resume",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ResumeScreen()),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 30),

            // 🔹 BROWSE BY CATEGORIES
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "BROWSE BY CATEGORIES",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodyMedium?.color,
                    letterSpacing: 1,
                  ),
                ),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const AllJobsScreen()),
                    );
                  },
                  child: const Text("SEE ALL"),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildHexCategory(
                  Icons.settings,
                  "Engineering",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const JobListingScreen(
                        title: "Engineering Jobs",
                        industry: "engineering",
                      ),
                    ),
                  ),
                ),
                _buildHexCategory(
                  Icons.school,
                  "Fresher",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const JobListingScreen(
                        title: "Fresher Jobs",
                        tag: "entry level",
                      ),
                    ),
                  ),
                ),
                _buildHexCategory(
                  Icons.local_hospital,
                  "Medical",
                  () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const JobListingScreen(
                        title: "Medical Jobs",
                        tag: "medical",
                      ),
                    ),
                  ),
                ),
                _buildHexCategory(Icons.person, "HR Jobs", () {}),
              ],
            ),

            const SizedBox(height: 30),

            // 🔹 RECRUITERS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "TOP RECRUITERS",
                  style: GoogleFonts.poppins(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: theme.textTheme.bodyMedium?.color,
                    letterSpacing: 1,
                  ),
                ),
                TextButton(onPressed: () {}, child: const Text("SEE ALL")),
              ],
            ),
            const SizedBox(height: 16),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildRecruiterCard(
                    "Facebook",
                    "Singapore",
                    Icons.facebook,
                    Colors.blue,
                  ),
                  const SizedBox(width: 16),
                  _buildRecruiterCard(
                    "AT&T",
                    "New York",
                    Icons.cell_tower,
                    Colors.blueAccent,
                  ),
                  const SizedBox(width: 16),
                  _buildRecruiterCard(
                    "Airbnb",
                    "San Francisco",
                    Icons.house,
                    Colors.redAccent,
                  ),
                  const SizedBox(width: 16),
                  _buildRecruiterCard(
                    "Google",
                    "Mountain View",
                    Icons.search,
                    Colors.green,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // 🔹 RECENTLY POSTED JOBS
            Text(
              "RECENTLY POSTED",
              style: GoogleFonts.poppins(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: theme.textTheme.bodyMedium?.color,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<List<dynamic>>(
              future: _jobsFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                } else if (snapshot.hasError) {
                  return Center(child: Text("Error: ${snapshot.error}"));
                } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                  return const Center(child: Text("No jobs found"));
                }

                final jobs = snapshot.data!;
                return StreamBuilder<DocumentSnapshot>(
                  stream: FirebaseAuth.instance.currentUser != null
                      ? UserService.getUserStream(
                          FirebaseAuth.instance.currentUser!.uid,
                        )
                      : null,
                  builder: (context, userSnapshot) {
                    List<dynamic> savedJobs = [];
                    if (userSnapshot.hasData && userSnapshot.data!.exists) {
                      savedJobs =
                          userSnapshot.data!.get('savedJobs')
                              as List<dynamic>? ??
                          [];
                    }

                    return ListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: jobs.length,
                      itemBuilder: (context, index) {
                        final job = jobs[index];
                        final jobUrl = job['url'];
                        bool isSaved = savedJobs.any(
                          (saved) => saved['url'] == jobUrl,
                        ); // Check if exists

                        return Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? const Color(0xFF1E1E1E)
                                : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.04),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    height: 48,
                                    width: 48,
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withValues(alpha: 0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      Icons.work,
                                      color: theme.primaryColor,
                                    ), // You could use jobLogo here if available
                                  ),
                                  const SizedBox(width: 16),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          (job["jobTitle"] is List)
                                              ? (job["jobTitle"] as List).join(
                                                  ', ',
                                                )
                                              : (job["jobTitle"]?.toString() ??
                                                    "Job Title"),
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color:
                                                Theme.of(context).brightness ==
                                                    Brightness.dark
                                                ? Colors.white
                                                : Colors.black87,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "${(job["companyName"] is List) ? (job["companyName"] as List).join(', ') : (job["companyName"]?.toString() ?? "Company")} • ${(job["jobGeo"] is List) ? (job["jobGeo"] as List).join(', ') : (job["jobGeo"]?.toString() ?? "Remote")}",
                                          style: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  // SAVE BUTTON
                                  IconButton(
                                    icon: Icon(
                                      isSaved
                                          ? Icons.bookmark
                                          : Icons.bookmark_border,
                                      color: isSaved
                                          ? theme.primaryColor
                                          : Colors.grey,
                                    ),
                                    onPressed: () async {
                                      final user =
                                          FirebaseAuth.instance.currentUser;
                                      if (user != null) {
                                        /* Synthesize job data carefully from dynamic map */
                                        String safeString(dynamic val) {
                                          if (val is List)
                                            return val.join(', ');
                                          return val?.toString() ?? '';
                                        }

                                        await UserService.toggleSavedJob(
                                          user.uid,
                                          {
                                            'jobTitle': safeString(
                                              job['jobTitle'],
                                            ),
                                            'companyName': safeString(
                                              job['companyName'],
                                            ),
                                            'jobGeo': safeString(job['jobGeo']),
                                            'url': safeString(job['url']),
                                            'companyLogo': safeString(
                                              job['companyLogo'],
                                            ),
                                          },
                                        );
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              isSaved
                                                  ? "Job Removed from Saved"
                                                  : "Job Saved!",
                                            ),
                                            duration: const Duration(
                                              seconds: 1,
                                            ),
                                          ),
                                        );
                                      } else {
                                        ScaffoldMessenger.of(
                                          context,
                                        ).showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                              "Please Login to Save",
                                            ),
                                          ),
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              SizedBox(
                                width: double.infinity,
                                child: ElevatedButton(
                                  onPressed: () async {
                                    final url = job["url"];
                                    if (url != null) {
                                      final uri = Uri.parse(url);
                                      if (await canLaunchUrl(uri)) {
                                        await launchUrl(uri);
                                      }
                                    }
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blueAccent,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                  child: const Text("Apply Now"),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),

            const SizedBox(height: 80), // Bottom padding for navbar
          ],
        ),
      ),
    );
  }

  Widget _buildShortcut(
    Color color,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: MediaQuery.of(context).size.width * 0.28,
        height: 110,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHexCategory(IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              color: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF1E1E1E)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16), // Rounded square
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(icon, color: Colors.green, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.white70
                  : Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecruiterCard(
    String name,
    String loc,
    IconData icon,
    Color color,
  ) {
    return Container(
      width: 120,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E1E1E)
            : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(icon, size: 40, color: color),
          const SizedBox(height: 12),
          Text(
            name,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
          ),
          const SizedBox(height: 4),
          Text(loc, style: const TextStyle(color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}
