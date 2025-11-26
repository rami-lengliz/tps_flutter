import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:tp70/entities/absence.dart';
import 'package:tp70/service/absenceservice.dart';

class AbsenceScreen extends StatefulWidget {
  @override
  _AbsenceScreenState createState() => _AbsenceScreenState();
}

class _AbsenceScreenState extends State<AbsenceScreen> {
  final TextEditingController subjectController = TextEditingController();
  final TextEditingController dateController = TextEditingController();
  final TextEditingController hoursController = TextEditingController();

  List<dynamic> students = [];
  dynamic selectedStudent;
  List<Absence> absences = [];

  @override
  void initState() {
    super.initState();
    loadStudents();
    loadAbsences();
  }

  Future<void> loadStudents() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:8081/etudiant/all'));
      print('Response status: ${response.statusCode}');
      print('Response body: ${response.body}');
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        print('Students loaded: $data');
        setState(() {
          students = data is List ? data : [];
        });
      } else {
        print('Error: ${response.statusCode}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading students: ${response.statusCode}')),
        );
      }
    } catch (e) {
      print('Error loading students: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void loadAbsences() async {
    try {
      final data = await getAllAbsences();
      setState(() {
        absences = data;
      });
    } catch (e) {
      print('Error: $e');
    }
  }

  void addAbsence() {
    if (selectedStudent == null ||
        subjectController.text.isEmpty ||
        dateController.text.isEmpty ||
        hoursController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    try {
      // Parse the date - accept multiple formats
      DateTime parsedDate;
      try {
        parsedDate = DateTime.parse(dateController.text);
      } catch (e) {
        // Try manual parsing for formats like "2025-10-6"
        final parts = dateController.text.split('-');
        if (parts.length == 3) {
          parsedDate = DateTime(
            int.parse(parts[0]),
            int.parse(parts[1]),
            int.parse(parts[2]),
          );
        } else {
          throw Exception('Invalid date format. Use YYYY-MM-DD');
        }
      }

      final absence = Absence(
        codMat: subjectController.text,
        nce: selectedStudent['id'] ?? selectedStudent['nce'] ?? 1,
        dateA: parsedDate,
        nha: double.parse(hoursController.text),
      );

      createAbsence(absence).then((_) {
        loadAbsences();
        clearForm();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Absence added successfully')),
        );
      }).catchError((e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error parsing date or hours: $e')),
      );
    }
  }

  void removeAbsence(int id) {
    deleteAbsence(id).then((_) {
      loadAbsences();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Absence deleted')),
      );
    }).catchError((e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    });
  }

  void clearForm() {
    subjectController.clear();
    dateController.clear();
    hoursController.clear();
    setState(() {
      selectedStudent = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Form Section
          Card(
            elevation: 4,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Record Absence',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  // Student Selection Dropdown
                  DropdownButtonFormField<dynamic>(
                    value: selectedStudent,
                    hint: const Text('Select Student'),
                    decoration: const InputDecoration(
                      labelText: 'Student',
                      border: OutlineInputBorder(),
                    ),
                    items: students.map((student) {
                      String className = 'N/A';
                      if (student['classe'] != null && student['classe'] is Map) {
                        className = student['classe']['nomClass'] ?? 'N/A';
                      } else if (student['classe'] != null) {
                        className = student['classe'].toString();
                      }
                      return DropdownMenuItem(
                        value: student,
                        child: Text('${student['nom']} ${student['prenom']} - $className'),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedStudent = value;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  // Absence Info Fields
                  TextField(
                    controller: subjectController,
                    decoration: const InputDecoration(
                      labelText: 'Subject Code',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Date Picker Field
                  TextField(
                    controller: dateController,
                    readOnly: true,
                    decoration: InputDecoration(
                      labelText: 'Date',
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        icon: const Icon(Icons.calendar_today),
                        onPressed: () async {
                          final DateTime? picked = await showDatePicker(
                            context: context,
                            initialDate: DateTime.now(),
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2030),
                          );
                          if (picked != null) {
                            setState(() {
                              dateController.text =
                                  picked.toIso8601String().split('T')[0];
                            });
                          }
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: hoursController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Hours of Absence',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // Buttons Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        onPressed: addAbsence,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        ),
                        child: const Text('Insert', style: TextStyle(color: Colors.white)),
                      ),
                      ElevatedButton(
                        onPressed: clearForm,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        ),
                        child: const Text('Cancel', style: TextStyle(color: Colors.white)),
                      ),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 12),
                        ),
                        child: const Text('Exit', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          // Absences List Section - Table Format
          const Text(
            'List of Absences',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: absences.isEmpty
                ? const Center(child: Text('No absences recorded'))
                : SingleChildScrollView(
                    scrollDirection: Axis.vertical,
                    child: DataTable(
                      columns: const [
                        DataColumn(label: Text('Date')),
                        DataColumn(label: Text('Code in')),
                        DataColumn(label: Text('NHA')),
                        DataColumn(label: Text('Action')),
                      ],
                      rows: absences.map((absence) {
                        return DataRow(
                          cells: [
                            DataCell(Text(absence.dateA.toString().split(' ')[0])),
                            DataCell(Text(absence.codMat)),
                            DataCell(Text(absence.nha.toString())),
                            DataCell(
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  if (absence.id != null) {
                                    removeAbsence(absence.id!);
                                  }
                                },
                              ),
                            ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    subjectController.dispose();
    dateController.dispose();
    hoursController.dispose();
    super.dispose();
  }
}
