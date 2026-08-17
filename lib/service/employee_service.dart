import 'dart:convert';
import '../employee_visit_tracker.dart';
import '../models/employee.dart';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'https://dummy-api.com/api';

  static Future<List<Visit>> getVisits() async {
    final response = await http.get(
      Uri.parse('$baseUrl/visits/'),
      headers: {
        'Content-Type': 'application/json',
      },
    );
    if (response.statusCode == 200) {
      final dynamic responseData = jsonDecode(response.body);

      if (responseData is List) {
        return responseData
            .map(
              (json) => Visit.fromJson(json),
            )
            .toList();
      }

      if (responseData is Map && responseData['results'] is List) {
        return (responseData['results'] as List)
            .map(
              (json) => Visit.fromJson(json),
            )
            .toList();
      }

      throw Exception(
        'Invalid API response',
      );
    }

    throw Exception(
      'Failed to load visits: ${response.statusCode}',
    );
  }

  static Future<Visit> createVisit(
    Visit visit,
  ) async {
    final response = await http.post(
      Uri.parse('$baseUrl/visits/'),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(
        visit.toJson(),
      ),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return Visit.fromJson(
        jsonDecode(response.body),
      );
    }

    throw Exception(
      'Failed to create visit: ${response.statusCode}',
    );
  }

  static Future<Visit> updateVisit(
    Visit visit,
  ) async {
    final response = await http.put(
      Uri.parse(
        '$baseUrl/visits/${visit.id}/',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
      body: jsonEncode(
        visit.toJson(),
      ),
    );

    if (response.statusCode == 200) {
      return Visit.fromJson(
        jsonDecode(response.body),
      );
    }

    throw Exception(
      'Failed to update visit: ${response.statusCode}',
    );
  }

  static Future<void> deleteVisit(
    int id,
  ) async {
    final response = await http.delete(
      Uri.parse(
        '$baseUrl/visits/$id/',
      ),
      headers: {
        'Content-Type': 'application/json',
      },
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Failed to delete visit: ${response.statusCode}',
      );
    }
  }

}
