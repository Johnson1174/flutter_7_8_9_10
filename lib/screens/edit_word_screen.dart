import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/word.dart';

class EditLectureScreen extends StatefulWidget {
  const EditLectureScreen({super.key});

  @override
  State<EditLectureScreen> createState() => _EditLectureScreenState();
}

class _EditLectureScreenState extends State<EditLectureScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Lectures'),
        backgroundColor: const Color(0xFF2196F3),
      ),
      body: StreamBuilder<List<Lecture>>(
        stream: _firestoreService.getLectures(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }
          final lectures = snapshot.data ?? [];
          if (lectures.isEmpty) {
            return const Center(child: Text('No lectures to edit'));
          }
          return ListView.builder(
            itemCount: lectures.length,
            itemBuilder: (context, index) {
              final lecture = lectures[index];
              return ListTile(
                leading: const Icon(Icons.school, color: Colors.blueAccent),
                title: Text(lecture.subject),
                subtitle: Text('Time: ${lecture.time}'),
                onTap: () => _showEditDialog(lecture),
              );
            },
          );
        },
      ),
    );
  }

  void _showEditDialog(Lecture lecture) {
    final TextEditingController _timeController = TextEditingController(text: lecture.time);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Edit Time for "${lecture.subject}"'),
        content: TextField(
          controller: _timeController,
          decoration: const InputDecoration(labelText: 'New Time'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              try {
                await _firestoreService.updateLecture(lecture.id, _timeController.text);
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Lecture updated successfully!')),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Error updating lecture: $e')),
                );
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }
}
