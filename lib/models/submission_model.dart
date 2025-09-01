import 'package:cloud_firestore/cloud_firestore.dart';

class Submission {
  final String studentId;
  final String studentName;
  final String submissionText;
  final Timestamp submittedAt;

  Submission({
    required this.studentId,
    required this.studentName,
    required this.submissionText,
    required this.submittedAt,
  });

  factory Submission.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    return Submission(
      studentId: data['studentId'] ?? '',
      studentName: data['studentName'] ?? 'Unknown Student',
      submissionText: data['submissionText'] ?? '',
      submittedAt: data['submittedAt'] ?? Timestamp.now(),
    );
  }
}
