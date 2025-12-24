import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

class CourseApi {
  static const String _host = "jsearch.p.rapidapi.com";
  static const String _apiKey = "bbd554faaemshb9ee0b87bcd47a3p10e3a4jsn154894b08329";

  static Future<List<dynamic>> fetchJobs(String query) async {
    try {
      final uri = Uri.https(_host, "/search", {
        "query": query,
        "page": "1",
        "num_pages": "1",
        "country": "IN",
      });

      final response = await http.get(
        uri,
        headers: {
          "X-RapidAPI-Key": _apiKey,
          "X-RapidAPI-Host": _host,
        },
      );

      if (response.statusCode != 200) {
        debugPrint("API ERROR: ${response.body}");
        return [];
      }

      final decoded = jsonDecode(response.body);
      return decoded["data"] ?? [];
    } catch (e) {
      debugPrint("API EXCEPTION: $e");
      return [];
    }
  }
}
