import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';

class UserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static final FirebaseStorage _storage = FirebaseStorage.instance;
  static const String collectionName = "users";

  /// Saves user data to Firestore after Signup
  static Future<void> saveUserData({
    required String uid,
    required String name,
    required String email,
    required String mobile,
  }) async {
    try {
      await _firestore.collection(collectionName).doc(uid).set({
        'uid': uid,
        'name': name,
        'email': email,
        'mobile': mobile,
        'title': 'Job Seeker', // Default title
        'about': 'Passionate job seeker.', // Default about
        'createdAt': FieldValue.serverTimestamp(),
        'resumeUrl': null,
        'resumeName': null,
        'skills': [],
      });
    } catch (e) {
      debugPrint("Error saving user data: $e");
      rethrow;
    }
  }

  /// Returns a stream of the user's data for real-time updates
  static Stream<DocumentSnapshot<Map<String, dynamic>>> getUserStream(
    String uid,
  ) {
    return _firestore.collection(collectionName).doc(uid).snapshots();
  }

  /// Updates user profile fields
  static Future<void> updateUserProfile({
    required String uid,
    required String name,
    required String title,
    required String about,
    required String mobile,
  }) async {
    try {
      await _firestore.collection(collectionName).doc(uid).set({
        'name': name,
        'title': title,
        'about': about,
        'mobile': mobile,
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint("Error updating profile: $e");
      rethrow;
    }
  }

  /// Uploads resume to Storage and updates Firestore
  static Future<String> uploadResume({
    required String uid,
    File? file,
    Uint8List? bytes,
    required String fileName,
    required String extractedText,
  }) async {
    try {
      final storageRef = _storage.ref().child('resumes/${uid}_$fileName');

      if (kIsWeb) {
        if (bytes == null) throw "No resume bytes provided for web upload";
        await storageRef.putData(bytes);
      } else {
        if (file == null) throw "No resume file provided for mobile upload";
        await storageRef.putFile(file);
      }

      String downloadUrl = await storageRef.getDownloadURL();

      await _firestore.collection(collectionName).doc(uid).set({
        'resumeUrl': downloadUrl,
        'resumeName': fileName,
        'resumeText': extractedText, // searchable text
        'resumeUploadedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      return downloadUrl;
    } catch (e) {
      debugPrint("Error uploading resume: $e");
      if (kIsWeb && e.toString().contains('retry-limit-exceeded')) {
        throw "Upload failed (CORS). Please configure CORS on your Firebase Storage bucket via gsutil.";
      }
      rethrow;
    }
  }

  // --- Experience ---
  static Future<void> addExperience(
    String uid,
    Map<String, dynamic> experience,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'experience': FieldValue.arrayUnion([experience]),
    });
  }

  static Future<void> removeExperience(
    String uid,
    Map<String, dynamic> experience,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'experience': FieldValue.arrayRemove([experience]),
    });
  }

  // --- Education ---
  static Future<void> addEducation(
    String uid,
    Map<String, dynamic> education,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'education': FieldValue.arrayUnion([education]),
    });
  }

  static Future<void> removeEducation(
    String uid,
    Map<String, dynamic> education,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'education': FieldValue.arrayRemove([education]),
    });
  }

  // --- Skills ---
  static Future<void> updateSkills(String uid, List<String> skills) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'skills': skills,
    });
  }

  // --- Projects ---
  static Future<void> addProject(
    String uid,
    Map<String, dynamic> project,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'projects': FieldValue.arrayUnion([project]),
    });
  }

  static Future<void> removeProject(
    String uid,
    Map<String, dynamic> project,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'projects': FieldValue.arrayRemove([project]),
    });
  }

  // --- Certifications ---
  static Future<void> addCertification(
    String uid,
    Map<String, dynamic> certification,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'certifications': FieldValue.arrayUnion([certification]),
    });
  }

  static Future<void> removeCertification(
    String uid,
    Map<String, dynamic> certification,
  ) async {
    await _firestore.collection(collectionName).doc(uid).update({
      'certifications': FieldValue.arrayRemove([certification]),
    });
  }

  // --- Saved Jobs ---
  static Future<void> toggleSavedJob(
    String uid,
    Map<String, dynamic> jobData,
  ) async {
    final docRef = _firestore.collection(collectionName).doc(uid);

    try {
      final snapshot = await docRef.get();
      if (snapshot.exists) {
        List<dynamic> savedJobs = snapshot.data()?['savedJobs'] ?? [];
        String jobUrl = jobData['url'] ?? '';

        // Check if job with this URL exists
        int existingIndex = savedJobs.indexWhere((j) => j['url'] == jobUrl);

        if (existingIndex != -1) {
          // Exists -> Remove
          await docRef.update({
            'savedJobs': FieldValue.arrayRemove([savedJobs[existingIndex]]),
          });
        } else {
          // Doesn't exist -> Add
          Map<String, dynamic> jobToSave = {
            'jobTitle': jobData['jobTitle'],
            'companyName': jobData['companyName'],
            'jobGeo': jobData['jobGeo'],
            'url': jobData['url'],
            'companyLogo': jobData['companyLogo'] ?? '',
            'savedAt': DateTime.now().toIso8601String(),
          };
          await docRef.update({
            'savedJobs': FieldValue.arrayUnion([jobToSave]),
          });
        }
      }
    } catch (e) {
      debugPrint("Error toggling saved job: $e");
      rethrow;
    }
  }

  /// Uploads profile image to Storage and updates Firestore
  static Future<String> uploadProfileImage({
    required String uid,
    File? file,
    Uint8List? bytes,
    required String fileName,
  }) async {
    try {
      final storageRef = _storage.ref().child('avatars/${uid}_$fileName');

      if (kIsWeb) {
        if (bytes == null) throw "No image bytes provided for web upload";
        await storageRef.putData(bytes);
      } else {
        if (file == null) throw "No image file provided for mobile upload";
        await storageRef.putFile(file);
      }

      String downloadUrl = await storageRef.getDownloadURL();

      await _firestore.collection(collectionName).doc(uid).set({
        'photoUrl': downloadUrl,
      }, SetOptions(merge: true));

      return downloadUrl;
    } catch (e) {
      debugPrint("Error uploading profile image: $e");
      if (kIsWeb && e.toString().contains('retry-limit-exceeded')) {
        throw "Upload failed (CORS). Please configure CORS on your Firebase Storage bucket via gsutil.";
      }
      rethrow;
    }
  }
}
