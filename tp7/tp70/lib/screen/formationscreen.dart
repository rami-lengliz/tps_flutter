import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FormationScreen extends StatefulWidget {
  @override
  _FormationScreenState createState() => _FormationScreenState();
}

class _FormationScreenState extends State<FormationScreen> {
  List<dynamic> formations = [];
  bool isLoading = true;
  
  final nomController = TextEditingController();
  final dureeController = TextEditingController();

  @override
  void initState() {
    super.initState();
    loadFormations();
  }

  Future<void> loadFormations() async {
    try {
      final response = await http.get(Uri.parse('http://localhost:8081/formation/all'));
      if (response.statusCode == 200) {
        setState(() {
          formations = jsonDecode(response.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print('Error: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> addFormation() async {
    if (nomController.text.isEmpty || dureeController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please fill all fields')),
      );
      return;
    }

    try {
      final response = await http.post(
        Uri.parse('http://localhost:8081/formation/add'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'nom': nomController.text,
          'duree': dureeController.text,
        }),
      );

      if (response.statusCode == 200) {
        nomController.clear();
        dureeController.clear();
        loadFormations();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Formation added successfully')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<void> deleteFormation(int id) async {
    try {
      await http.delete(
        Uri.parse('http://localhost:8081/formation/delete?id=$id'),
      );
      loadFormations();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Formation deleted')),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  void showAddDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Formation'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nomController,
                decoration: const InputDecoration(labelText: 'Formation Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: dureeController,
                decoration: const InputDecoration(labelText: 'Duration'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                addFormation();
                Navigator.pop(context);
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Manage Formations',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
              ElevatedButton.icon(
                onPressed: showAddDialog,
                icon: const Icon(Icons.add),
                label: const Text('Add'),
                style: ElevatedButton.styleFrom(backgroundColor: Colors.green),
              ),
            ],
          ),
          const SizedBox(height: 16),
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : formations.isEmpty
                  ? const Center(child: Text('No formations found'))
                  : Expanded(
                      child: ListView.builder(
                        itemCount: formations.length,
                        itemBuilder: (context, index) {
                          final formation = formations[index];
                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: const Icon(Icons.school, color: Colors.blue),
                              title: Text(formation['nom'] ?? 'N/A'),
                              subtitle: Text('Duration: ${formation['duree'] ?? "N/A"}'),
                              trailing: IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () {
                                  deleteFormation(formation['id']);
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    nomController.dispose();
    dureeController.dispose();
    super.dispose();
  }
}

