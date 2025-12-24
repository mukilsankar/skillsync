// import 'package:flutter/material.dart';
// import 'package:url_launcher/url_launcher.dart';
// import '../Screens/menudrawer/menudrawer.dart';
// import 'job_model.dart';
// import 'job_service.dart';
//
// class JobsScreen extends StatefulWidget {
//   const JobsScreen({super.key});
//
//   @override
//   State<JobsScreen> createState() => _JobsScreenState();
// }
//
// class _JobsScreenState extends State<JobsScreen> {
//   late Future<List<AdzunaJob>> jobsFuture;
//
//   @override
//   void initState() {
//     super.initState();
//     jobsFuture = AdzunaService.fetchJobs();
//   }
//
//   // 🔗 APPLY (REDIRECT)
//   Future<void> _applyJob(String url) async {
//     final uri = Uri.parse(url);
//     if (await canLaunchUrl(uri)) {
//       await launchUrl(uri, mode: LaunchMode.externalApplication);
//     } else {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Could not open job link")),
//       );
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       drawer: const AppDrawer(),
//
//       body: Stack(
//         children: [
//           // 🌄 BACKGROUND IMAGE (SAME AS HOME)
//           // Positioned.fill(
//           //   child: Image.asset(
//           //     "assets/img.png",
//           //     fit: BoxFit.cover,
//           //   ),
//           // ),
//
//           // 🌫 CLOUD OVERLAY
//           Positioned.fill(
//             child: Container(color: Colors.white.withOpacity(0.50)),
//           ),
//
//           SafeArea(
//             child: Column(
//               children: [
//                 // 🔝 HEADER (LIKE HOME)
//                 Padding(
//                   padding: const EdgeInsets.all(20),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Row(
//                         children: [
//                           Builder(
//                             builder: (context) => IconButton(
//                               icon: const Icon(Icons.menu),
//                               onPressed: () =>
//                                   Scaffold.of(context).openDrawer(),
//                             ),
//                           ),
//                           const SizedBox(width: 8),
//                           const Text(
//                             "Jobs",
//                             style: TextStyle(
//                                 fontSize: 22,
//                                 fontWeight: FontWeight.bold),
//                           ),
//                         ],
//                       ),
//                       const CircleAvatar(
//                         radius: 20,
//                         backgroundColor: Colors.white,
//                         child: Icon(Icons.work),
//                       ),
//                     ],
//                   ),
//                 ),
//
//                 // 📋 JOB LIST
//                 Expanded(
//                   child: FutureBuilder<List<AdzunaJob>>(
//                     future: jobsFuture,
//                     builder: (context, snapshot) {
//                       if (snapshot.connectionState ==
//                           ConnectionState.waiting) {
//                         return const Center(
//                             child: CircularProgressIndicator());
//                       }
//
//                       if (snapshot.hasError) {
//                         return const Center(
//                             child: Text("Error loading jobs"));
//                       }
//
//                       final jobs = snapshot.data!;
//
//                       return ListView.builder(
//                         padding: const EdgeInsets.symmetric(
//                             horizontal: 20),
//                         itemCount: jobs.length,
//                         itemBuilder: (context, index) {
//                           return _jobCard(jobs[index]);
//                         },
//                       );
//                     },
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // 🧾 JOB CARD (MATCH HOME STYLE)
//   Widget _jobCard(AdzunaJob job) {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 14),
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: Colors.white.withOpacity(0.9),
//         borderRadius: BorderRadius.circular(22),
//         boxShadow: const [
//           BoxShadow(color: Colors.black12, blurRadius: 8),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             job.title,
//             style: const TextStyle(
//                 fontSize: 16, fontWeight: FontWeight.bold),
//           ),
//           const SizedBox(height: 6),
//           Text(job.company,
//               style: const TextStyle(color: Colors.grey)),
//           const SizedBox(height: 4),
//           Text(job.location,
//               style: const TextStyle(color: Colors.grey)),
//           const SizedBox(height: 12),
//
//           Align(
//             alignment: Alignment.centerRight,
//             child: ElevatedButton.icon(
//               icon: const Icon(Icons.open_in_new),
//               label: const Text("Apply on Company Site"),
//               onPressed: () => _applyJob(job.redirectUrl),
//             ),
//           )
//         ],
//       ),
//     );
//   }
// }
