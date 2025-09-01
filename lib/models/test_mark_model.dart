import 'package:cloud_firestore/cloud_firestore.dart';

class TestMark {
  final String id;
  final String studentId;
  final String studentName;
  final String subject;
  final String testName;
  final double marksObtained;
  final double totalMarks;
  final Timestamp createdAt;

  TestMark({
    required this.id,
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.testName,
    required this.marksObtained,
    required this.totalMarks,
    required this.createdAt,
  });

  factory TestMark.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return TestMark(
      id: doc.id,
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? 'Unknown',
      subject: data['subject'] ?? '',
      testName: data['testName'] ?? '',
      marksObtained: (data['marksObtained'] ?? 0.0).toDouble(),
      totalMarks: (data['totalMarks'] ?? 0.0).toDouble(),
      createdAt: data['createdAt'] ?? Timestamp.now(),
    );
  }
}
