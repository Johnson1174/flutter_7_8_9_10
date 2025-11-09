import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/word.dart';
import '../models/user.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Collection references
  CollectionReference get _lecturesCollection => _firestore.collection('lectures');
  CollectionReference get _usersCollection => _firestore.collection('users');

  // Add a new lecture
  Future<void> addLecture(String subject, String time) async {
    await _lecturesCollection.add({
      'subject': subject,
      'time': time,
      'timestamp': FieldValue.serverTimestamp(),
      'day': 'Monday',
    });
  }

  // Get all lectures as stream
  Stream<List<Lecture>> getLectures() {
    return _lecturesCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) => Lecture.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
    });
  }

  // Search lectures by query
  Stream<List<Lecture>> searchLectures(String query) {
    if (query.isEmpty) {
      return getLectures();
    }
    return _lecturesCollection
        .where('subject', isGreaterThanOrEqualTo: query)
        .where('subject', isLessThan: query + 'z')
        .snapshots()
        .map((snapshot) {
          return snapshot.docs.map((doc) => Lecture.fromMap(doc.data() as Map<String, dynamic>, doc.id)).toList();
        });
  }

  // Update lecture time
  Future<void> updateLecture(String id, String newTime) async {
    await _lecturesCollection.doc(id).update({'time': newTime});
  }

  // Get user by email and password
  Future<User?> getUser(String email, String password) async {
    final querySnapshot = await _usersCollection
        .where('email', isEqualTo: email)
        .where('password', isEqualTo: password)
        .limit(1)
        .get();
    if (querySnapshot.docs.isNotEmpty) {
      final doc = querySnapshot.docs.first;
      return User.fromMap(doc.data() as Map<String, dynamic>, doc.id);
    }
    return null;
  }
}
