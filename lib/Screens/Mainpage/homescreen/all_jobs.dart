import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'job_listing_screen.dart';

class AllJobsScreen extends StatelessWidget {
  const AllJobsScreen({super.key});

  final List<Map<String, dynamic>> categories = const [
    {"name": "Engineering", "icon": Icons.settings, "industry": "engineering"},
    {"name": "Marketing", "icon": Icons.campaign, "industry": "marketing"},
    {"name": "Sales", "icon": Icons.attach_money, "industry": "sales"},
    {"name": "Design", "icon": Icons.brush, "industry": "design"},
    {"name": "Product", "icon": Icons.inventory_2, "industry": "product"},
    {
      "name": "Customer Support",
      "icon": Icons.support_agent,
      "industry": "customer-support",
    },
    {"name": "Data", "icon": Icons.analytics, "tag": "data"},
    {"name": "DevOps", "icon": Icons.cloud_sync, "tag": "devops"},
    {"name": "Finance", "icon": Icons.account_balance, "tag": "finance"},
    {"name": "HR", "icon": Icons.people, "tag": "hr"},
    {"name": "Writing", "icon": Icons.edit_note, "tag": "writing"},
    {"name": "Medical", "icon": Icons.medical_services, "tag": "medical"},
    {"name": "Teaching", "icon": Icons.school, "tag": "teaching"},
    {"name": "Legal", "icon": Icons.gavel, "tag": "legal"},
    {"name": "Management", "icon": Icons.manage_accounts, "tag": "management"},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text(
          "Browse Categories",
          style: GoogleFonts.poppins(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.1,
        ),
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          return _buildCategoryCard(context, category);
        },
      ),
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    Map<String, dynamic> category,
  ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => JobListingScreen(
              title: "${category['name']} Jobs",
              industry: category['industry'],
              tag: category['tag'],
            ),
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blueAccent.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(category['icon'], size: 32, color: Colors.blueAccent),
            ),
            const SizedBox(height: 12),
            Text(
              category['name'],
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: const Color(0xFF2D3142),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "View Jobs",
              style: GoogleFonts.poppins(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
