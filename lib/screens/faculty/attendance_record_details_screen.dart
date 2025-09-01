import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../models/attendance_model.dart';

class AttendanceRecordDetailsScreen extends StatelessWidget {
  final DateTime date;
  final String subject;

  const AttendanceRecordDetailsScreen({
    Key? key,
    required this.date,
    required this.subject,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // To query for a specific day, we create a range from the start to the end of that day.
    final startOfDay = Timestamp.fromDate(DateTime(date.year, date.month, date.day));
    final endOfDay = Timestamp.fromDate(DateTime(date.year, date.month, date.day, 23, 59, 59));

    return Scaffold(
      appBar: AppBar(
        title: Text('${subject} - ${DateFormat.yMMMd().format(date)}'),
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('attendance')
            .where('subject', isEqualTo: subject)
            .where('date', isGreaterThanOrEqualTo: startOfDay)
            .where('date', isLessThanOrEqualTo: endOfDay)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text('No attendance records found for this session.'));
          }

          final records = snapshot.data!.docs.map((doc) => AttendanceRecord.fromFirestore(doc)).toList();

          return ListView.builder(
            itemCount: records.length,
            itemBuilder: (context, index) {
              final record = records[index];
              return ListTile(
                title: Text(record.studentName),
                trailing: Chip(
                  label: Text(
                    record.status.toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                  backgroundColor: record.status == 'present' ? Colors.green : Colors.redAccent,
                ),
              );
            },
          );
        },
      ),
    );
  }
}
