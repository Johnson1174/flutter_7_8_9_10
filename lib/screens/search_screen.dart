import 'package:flutter/material.dart';
import '../services/firestore_service.dart';
import '../models/word.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final FirestoreService _firestoreService = FirestoreService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Lectures'),
        backgroundColor: const Color(0xFF2196F3),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              decoration: const InputDecoration(
                labelText: 'Search for a lecture',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
              ),
              onChanged: (value) {
                setState(() {});
              },
            ),
          ),
          Expanded(
            child: StreamBuilder<List<Lecture>>(
              stream: _firestoreService.searchLectures(_searchController.text),
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Error: ${snapshot.error}'));
                }
                final lectures = snapshot.data ?? [];
                if (lectures.isEmpty) {
                  return const Center(child: Text('No lectures found'));
                }
                return ListView.builder(
                  itemCount: lectures.length,
                  itemBuilder: (context, index) {
                    final lecture = lectures[index];
                    return ListTile(
                      leading: const Icon(Icons.school, color: Colors.blueAccent),
                      title: Text(lecture.subject),
                      subtitle: Text('Time: ${lecture.time}'),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
