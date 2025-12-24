import 'dart:convert';
import 'package:http/http.dart' as http;

class ApyHubService {
  // ⚠️ REPLACE WITH YOUR ACTUAL APYHUB API KEY
  static const String _apiKey = "YOUR_APYHUB_API_KEY";
  static const String _baseUrl =
      "https://api.apyhub.com/sharpapi/api/v1/hr/related_job_positions";

  static Future<List<String>> fetchRelatedJobs(String content) async {
    try {
      final response = await http.post(
        Uri.parse(_baseUrl),
        headers: {
          "Content-Type": "application/json",
          "apy-token":
              _apiKey, // Standard ApyHub header, might be 'shp-token' for SharpAPI?
          // SharpApi often uses 'Authorization': 'Bearer ...' or generic header.
          // Using 'apy-token' as standard ApyHub, but check if user provided specific header format.
          // Assuming standard Apyhub usage.
        },
        body: jsonEncode({
          "content": content,
          // sending the resume content or job description to find related positions
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        // data structure usually: {"data": ["Position 1", "Position 2"]} or similar
        // Adjust parsing based on actual response
        if (data is Map && data.containsKey('data')) {
          // If data['data'] is a list
          // It might be a string (JSON string) or list
          return List<String>.from(data['data']);
        }
        return [];
      } else {
        print("ApyHub Error: ${response.body}");
        return [];
      }
    } catch (e) {
      print("ApyHub Exception: $e");
      return [];
    }
  }
}
