import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../../../services/user_service.dart';
import 'package:google_fonts/google_fonts.dart';

class JobListingScreen extends StatefulWidget {
  final String title;
  final String? industry;
  final String? tag;
  final String? geo;

  const JobListingScreen({
    super.key,
    required this.title,
    this.industry,
    this.tag,
    this.geo,
  });

  @override
  State<JobListingScreen> createState() => _JobListingScreenState();
}

class _JobListingScreenState extends State<JobListingScreen> {
  late Future<List<dynamic>> _jobsFuture;

  @override
  void initState() {
    super.initState();
    _jobsFuture = ApiService.fetchJobs(
      industry: widget.industry,
      tag: widget.tag,
      geo: widget.geo,
      count: 50,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: const Color(0xFFF8F9FD),
      appBar: AppBar(
        title: Text(
          widget.title,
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
      body: FutureBuilder<List<dynamic>>(
        future: _jobsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return Center(
              child: Text(
                "No jobs found for ${widget.title}",
                style: GoogleFonts.poppins(color: Colors.grey),
              ),
            );
          }

          final jobs = snapshot.data!;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: jobs.length,
            itemBuilder: (context, index) {
              final job = jobs[index];
              return _buildJobCard(job);
            },
          );
        },
      ),
    );
  }

  Widget _buildJobCard(dynamic job) {
    var theme = Theme.of(context);

    String safeString(dynamic val, String defaultVal) {
      if (val == null) return defaultVal;
      if (val is List) return val.join(', ');
      return val.toString();
    }

    String jobTitle = safeString(job['jobTitle'], 'No Title');
    String companyName = safeString(job['companyName'], 'No Company');
    String companyLogo = safeString(job['companyLogo'], '');
    String jobGeo = safeString(job['jobGeo'], 'Remote');
    String jobType = safeString(job['jobType'], '');
    String url = safeString(job['url'], '');

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white,
                  border: Border.all(color: Colors.grey.shade200),
                  image: companyLogo.isNotEmpty
                      ? DecorationImage(
                          image: NetworkImage(companyLogo),
                          fit: BoxFit.contain,
                        )
                      : null,
                ),
                child: companyLogo.isEmpty
                    ? Icon(Icons.work, color: Colors.grey.shade400)
                    : null,
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      jobTitle,
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "$companyName • $jobGeo",
                      style: GoogleFonts.poppins(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              // SAVE BUTTON
              IconButton(
                icon: const Icon(Icons.favorite_border, color: Colors.grey),
                onPressed: () async {
                  final user = FirebaseAuth.instance.currentUser;
                  if (user != null) {
                    await UserService.toggleSavedJob(user.uid, {
                      'jobTitle': jobTitle,
                      'companyName': companyName,
                      'jobGeo': jobGeo,
                      'url': url,
                      'companyLogo': companyLogo,
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Job Saved/Unsaved!")),
                    );
                  } else {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("Please Login to Save")),
                    );
                  }
                },
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (jobType.isNotEmpty)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: theme.primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                jobType,
                style: TextStyle(
                  color: theme.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                if (url.isNotEmpty) {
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
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: const Text("Apply Now"),
            ),
          ),
        ],
      ),
    );
  }
}
