import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'job_model.dart';

class AdzunaService {
  // 🔐 PUT YOUR REAL VALUES HERE
  static const String appId = "21cc073a";
  static const String apiKey = "00161aa835aabae13d09dd0a4c7cb1c2";

  static Future<List<AdzunaJob>> fetchJobs() async {
    // 🔹 Use real Adzuna API
    final url = Uri.parse(
      "https://api.adzuna.com/v1/api/jobs/gb/search/1?app_id=$appId&app_key=$apiKey&results_per_page=20&what=developer&where=london&content-type=application/json"
    );

    try {
      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final List results = data['results'];

        return results
            .map((job) => AdzunaJob.fromJson(job))
            .toList();
      } else {
        debugPrint("Adzuna API Error: ${response.statusCode} ${response.body}");
        return []; // Return empty list instead of throwing to prevent app crash
      }
    } catch (e) {
      debugPrint("Adzuna Exception: $e");
      return [];
    }
  }
}
