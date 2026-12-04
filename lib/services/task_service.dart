import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/task.dart';

class TaskService {
  final String baseUrl = 'http://localhost:8081';

  final Map<String, String> headers = {
    'Content-Type': 'application/json',
    'Authorization': 'Bearer taskflow-secret-2026',
  };

  Future<List<Task>> getTasks() async {
    final response = await http.get(Uri.parse('$baseUrl/taches'));

    if (response.statusCode == 200) {
      List data = jsonDecode(response.body);
      return data.map((item) => Task.fromJson(item)).toList();
    } else {
      throw Exception('Erreur chargement des tâches');
    }
  }

  Future<Task> addTask(Task task) async {
    final response = await http.post(
      Uri.parse('$baseUrl/taches'),
      headers: headers,
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 201) {
      return Task.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Erreur ajout tâche: ${response.statusCode}');
    }
  }

  Future<void> updateTask(Task task) async {
    final response = await http.put(
      Uri.parse('$baseUrl/taches/${task.id}'),
      headers: headers,
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur modification: ${response.statusCode}');
    }
  }

  Future<void> deleteTask(int id) async {
    final response = await http.delete(
      Uri.parse('$baseUrl/taches/$id'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur suppression: ${response.statusCode}');
    }
  }

  Future<void> completeTask(int id) async {
    final response = await http.patch(
      Uri.parse('$baseUrl/taches/$id'),
      headers: headers,
    );

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('Erreur changement statut: ${response.statusCode}');
    }
  }
}
