import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/user_service.dart';

class SavedJobScreen extends StatelessWidget {
  const SavedJobScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      appBar: AppBar(title: const Text("Saved Jobs"), centerTitle: true),
      body: user == null
          ? const Center(child: Text("Please login to view saved jobs"))
          : StreamBuilder<DocumentSnapshot>(
              stream: UserService.getUserStream(user.uid),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (!snapshot.data!.exists) {
                  return const Center(child: Text("No saved jobs found"));
                }

                final userData = snapshot.data!.data() as Map<String, dynamic>;
                final savedJobs = userData['savedJobs'] as List<dynamic>? ?? [];

                if (savedJobs.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.bookmark_border,
                          size: 64,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          "No Saved Jobs Yet",
                          style: TextStyle(
                            fontSize: 18,
                            color: Colors.grey.shade600,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: savedJobs.length,
                  itemBuilder: (context, index) {
                    final job = savedJobs[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 2,
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(16),
                        leading: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            color: Colors.grey.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                            image:
                                (job['companyLogo'] != null &&
                                    job['companyLogo'].isNotEmpty)
                                ? DecorationImage(
                                    image: NetworkImage(job['companyLogo']),
                                    fit: BoxFit.cover,
                                  )
                                : null,
                          ),
                          child:
                              (job['companyLogo'] == null ||
                                  job['companyLogo'].isEmpty)
                              ? const Icon(Icons.work, color: Colors.blue)
                              : null,
                        ),
                        title: Text(
                          job['jobTitle'] ?? 'Job Title',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 4),
                            Text(job['companyName'] ?? 'Company'),
                            const SizedBox(height: 4),
                            Text(
                              job['jobGeo'] ?? 'Location',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.red,
                          ),
                          onPressed: () async {
                            await UserService.toggleSavedJob(user.uid, job);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("Job Removed")),
                            );
                          },
                        ),
                        onTap: () async {
                          if (job['url'] != null) {
                            final uri = Uri.parse(job['url']);
                            if (await canLaunchUrl(uri)) {
                              await launchUrl(uri);
                            }
                          }
                        },
                      ),
                    );
                  },
                );
              },
            ),
    );
  }
}
