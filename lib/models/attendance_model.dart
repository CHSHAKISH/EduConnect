import 'package:cloud_firestore/cloud_firestore.dart';

class AttendanceRecord {
  final String studentId;
  final String studentName;
  final String subject;
  final DateTime date;
  final String status;

  AttendanceRecord({
    required this.studentId,
    required this.studentName,
    required this.subject,
    required this.date,
    required this.status,
  });

  factory AttendanceRecord.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return AttendanceRecord(
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? 'Unknown',
      subject: data['subject'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      status: data['status'] ?? 'absent',
    );
  }
}
