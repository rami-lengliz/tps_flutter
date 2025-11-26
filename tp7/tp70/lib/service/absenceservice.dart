import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:tp70/entities/absence.dart';

const String baseUrl = 'http://localhost:8081';

Future<List<Absence>> getAllAbsences() async {
  final response = await http.get(Uri.parse('$baseUrl/absences'));
  
  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Absence.fromMap(json)).toList();
  } else {
    throw Exception('Failed to fetch absences');
  }
}

Future<List<Absence>> getAbsencesByStudent(int nce) async {
  final response = await http.get(Uri.parse('$baseUrl/absences/student/$nce'));
  
  if (response.statusCode == 200) {
    List<dynamic> data = jsonDecode(response.body);
    return data.map((json) => Absence.fromMap(json)).toList();
  } else {
    throw Exception('Failed to fetch absences for student');
  }
}

Future<Absence> createAbsence(Absence absence) async {
  final response = await http.post(
    Uri.parse('$baseUrl/absences'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode(absence.toMap()),
  );
  
  if (response.statusCode == 200) {
    return Absence.fromMap(jsonDecode(response.body));
  } else {
    throw Exception('Failed to create absence');
  }
}

Future<void> deleteAbsence(int id) async {
  final response = await http.delete(Uri.parse('$baseUrl/absences/$id'));
  
  if (response.statusCode != 200) {
    throw Exception('Failed to delete absence');
  }
}
