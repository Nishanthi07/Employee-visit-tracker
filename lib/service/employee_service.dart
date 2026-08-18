import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/employee.dart';

class VisitStorage {
  static const String visitsKey = 'employee_visits';


  static Future<void> saveVisits(List<Visit> visits) async {
    final prefs = await SharedPreferences.getInstance();

    final jsonList = visits
        .map((visit) => visit.toJson())
        .toList();

    await prefs.setString(
      visitsKey,
      jsonEncode(jsonList),
    );
  }


  static Future<List<Visit>> getVisits() async {
    final prefs = await SharedPreferences.getInstance();

    final savedData = prefs.getString(visitsKey);

    if (savedData == null || savedData.isEmpty) {
      return [];
    }

    try {
      final List<dynamic> decodedData =
      jsonDecode(savedData);

      return decodedData
          .map(
            (item) => Visit.fromJson(
          Map<String, dynamic>.from(item),
        ),
      )
          .toList();
    } catch (e) {
      return [];
    }
  }


  static Future<void> addVisit(Visit visit) async {
    final visits = await getVisits();

    visits.add(visit);

    await saveVisits(visits);
  }


  static Future<void> updateVisit(
      Visit updatedVisit,
      ) async {
    final visits = await getVisits();

    final index = visits.indexWhere(
          (visit) => visit.id == updatedVisit.id,
    );

    if (index != -1) {
      visits[index] = updatedVisit;

      await saveVisits(visits);
    }
  }


  static Future<void> deleteVisit(int id) async {
    final visits = await getVisits();

    visits.removeWhere(
          (visit) => visit.id == id,
    );

    await saveVisits(visits);
  }


  static Future<void> clearVisits() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(visitsKey);
  }
}