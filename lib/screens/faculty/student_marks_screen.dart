import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/test_mark_model.dart';
import '../../models/user_model.dart';

class StudentMarksScreen extends StatelessWidget {
  final UserModel student;

  const StudentMarksScreen({Key? key, required this.student}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${student.name}'s Marks"),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('marks')
            .where('studentId', isEqualTo: student.uid)
            .orderBy('createdAt', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text(
                'No marks entered for this student yet.',
                style: TextStyle(fontSize: 16, color: Colors.grey),
              ),
            );
          }

          final markDocs = snapshot.data!.docs;

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: markDocs.length,
            itemBuilder: (context, index) {
              final mark = TestMark.fromFirestore(markDocs[index]);
              final percentage = (mark.marksObtained / mark.totalMarks) * 100;

              return Card(
                elevation: 3,
                margin: const EdgeInsets.symmetric(vertical: 6.0),
                child: ListTile(
                  title: Text(
                    mark.testName,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(mark.subject),
                  trailing: Text(
                    '${mark.marksObtained} / ${mark.totalMarks} (${percentage.toStringAsFixed(1)}%)',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
