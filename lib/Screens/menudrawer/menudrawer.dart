import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/user_service.dart';
import '../../services/theme_service.dart'; // [NEW]
import 'package:job/Screens/Auth_screens/Login_screens.dart';
import '../saved_jobs/saved_job_screen.dart'; // [NEW]

import '../Mainpage/main_navigation.dart';
import '../../services/api_service.dart';

import '../Mainpage/homescreen/job_listing_screen.dart';

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    var isDark = Theme.of(context).brightness == Brightness.dark;
    return Drawer(
      backgroundColor:
          Colors.transparent, // Transparent to show container decoration
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isDark
                ? [
                    const Color(0xFF1E1E2C), // Dark Surface
                    const Color(0xFF2D2D44), // Slightly lighter dark
                  ]
                : [
                    const Color(0xFFE8EAF6), // Light grayish blue
                    const Color(0xFFF3E5F5), // Light purple hint
                  ],
          ),
        ),
        child: Column(
          children: [
            const SizedBox(height: 60), // Top padding
            _header(isDark),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _item(
                    Icons.home,
                    "Home",
                    () => _navigateToTab(0),
                    isDark: isDark,
                  ),
                  _item(
                    Icons.work,
                    "Jobs",
                    () => _navigateToTab(1),
                    isDark: isDark,
                  ),
                  _item(Icons.bookmark, "Saved Jobs", () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SavedJobScreen()),
                    );
                  }, isDark: isDark), // [NEW] Saved Jobs
                  _item(
                    Icons.school,
                    "Upskill",
                    () => _navigateToTab(2),
                    isDark: isDark,
                  ),
                  _item(
                    Icons.person,
                    "Profile",
                    () => _navigateToTab(3),
                    isDark: isDark,
                  ),
                  _sectorDropdown(isDark),

                  // Dark Mode Toggle
                  ValueListenableBuilder<ThemeMode>(
                    valueListenable: ThemeService.themeMode,
                    builder: (context, mode, _) {
                      bool isDarkMode = mode == ThemeMode.dark;
                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 24,
                        ),
                        leading: Icon(
                          isDarkMode ? Icons.dark_mode : Icons.light_mode,
                          color: isDark ? Colors.white70 : Colors.black54,
                        ),
                        title: Text(
                          "Dark Mode",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                        trailing: Switch(
                          value: isDarkMode,
                          activeColor: Colors.deepPurple,
                          onChanged: (val) => ThemeService.toggleTheme(val),
                        ),
                      );
                    },
                  ),

                  _item(
                    Icons.logout,
                    "Logout",
                    _logout,
                    color: isDark ? Colors.white70 : Colors.black54,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _header(bool isDark) {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return const SizedBox.shrink();

    return StreamBuilder<DocumentSnapshot>(
      stream: UserService.getUserStream(user.uid),
      builder: (context, snapshot) {
        String name = user.displayName ?? "User";
        String email = user.email ?? "";

        if (snapshot.hasData && snapshot.data!.exists) {
          final data = snapshot.data!.data() as Map<String, dynamic>;
          name = data['name'] ?? name;
          email = data['email'] ?? email;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Row(
            children: [
              CircleAvatar(
                radius: 35,
                backgroundColor: isDark
                    ? Colors.deepPurple.shade200
                    : const Color(0xFFE1BEE7),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : "U",
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: isDark
                        ? Colors.deepPurple.shade900
                        : const Color(0xFF4A148C),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      email,
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark ? Colors.white70 : Colors.black45,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _sectorDropdown(bool isDark) {
    return Theme(
      data: Theme.of(context).copyWith(
        dividerColor: Colors.transparent,
        iconTheme: IconThemeData(
          color: isDark ? Colors.white70 : Colors.black54,
        ),
        textTheme: TextTheme(
          titleMedium: TextStyle(color: isDark ? Colors.white : Colors.black87),
        ),
      ),
      child: ExpansionTile(
        tilePadding: const EdgeInsets.symmetric(horizontal: 24),
        leading: Icon(
          Icons.category_outlined,
          color: isDark ? Colors.white70 : Colors.black54,
        ),
        title: Text(
          "Sectors",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: isDark ? Colors.white : Colors.black87,
          ),
        ),
        trailing: Icon(
          Icons.keyboard_arrow_down,
          color: isDark ? Colors.white70 : Colors.black54,
        ),
        children: [
          _sectorItem(
            Icons.computer,
            "IT & Software",
            industry: "engineering",
            isDark: isDark,
          ),
          _sectorItem(
            Icons.design_services,
            "Design",
            industry: "design",
            isDark: isDark,
          ),
          _sectorItem(
            Icons.campaign,
            "Marketing",
            industry: "marketing",
            isDark: isDark,
          ),
          _sectorItem(
            Icons.local_hospital,
            "Medical",
            tag: "medical",
            isDark: isDark,
          ),
          _sectorItem(
            Icons.school,
            "Teaching",
            tag: "teaching",
            isDark: isDark,
          ),
          _sectorItem(Icons.edit, "Editor", tag: "writing", isDark: isDark),
        ],
      ),
    );
  }

  Widget _sectorItem(
    IconData icon,
    String title, {
    String? industry,
    String? tag,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context); // Close drawer
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobListingScreen(
              title: "$title Jobs",
              industry: industry,
              tag: tag,
            ),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.only(left: 72, top: 8, bottom: 8),
        child: Row(
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                color: isDark ? Colors.white70 : Colors.black54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _item(
    IconData icon,
    String title,
    VoidCallback onTap, {
    Color? color,
    bool isDark = false,
  }) {
    Color itemColor = color ?? (isDark ? Colors.white : Colors.black87);
    Color iconColor = color ?? (isDark ? Colors.white70 : Colors.black54);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 24),
      leading: Icon(icon, color: iconColor),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w500,
          color: itemColor,
        ),
      ),
      onTap: onTap,
    );
  }

  void _navigateToTab(int index) {
    Navigator.pop(context);
    MainNavigation.navKey.currentState?.changeTab(index);
  }

  Future<void> _logout() async {
    Navigator.pop(context);
    await ApiService.logout();

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreens()),
        (route) => false,
      );
    }
  }
}
