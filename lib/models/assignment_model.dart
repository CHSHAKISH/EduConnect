import 'package:cloud_firestore/cloud_firestore.dart';

class Assignment {
  final String id;
  final String title;
  final String description;
  final String subject;
  final DateTime dueDate;
  final Timestamp createdAt;

  Assignment({
    required this.id,
    required this.title,
    required this.description,
    required this.subject,
    required this.dueDate,
    required this.createdAt,
  });

  // Factory constructor to create an Assignment from a Firestore document
  factory Assignment.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Assignment(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      subject: data['subject'] ?? '',
      dueDate: (data['dueDate'] as Timestamp).toDate(),
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}
