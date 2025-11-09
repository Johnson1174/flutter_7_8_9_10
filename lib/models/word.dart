import 'package:cloud_firestore/cloud_firestore.dart';

class Lecture {
  final String id;
  final String subject;
  final String time;
  final DateTime timestamp;
  final String day;

  Lecture({
    required this.id,
    required this.subject,
    required this.time,
    required this.timestamp,
    required this.day,
  });

  factory Lecture.fromMap(Map<String, dynamic> map, String id) {
    return Lecture(
      id: id,
      subject: map['subject'] ?? '',
      time: map['time'] ?? '',
      timestamp: (map['timestamp'] as Timestamp).toDate(),
      day: map['day'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'subject': subject,
      'time': time,
      'timestamp': timestamp,
      'day': day,
    };
  }
}
