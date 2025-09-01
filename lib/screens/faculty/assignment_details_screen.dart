import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../models/assignment_model.dart';
import '../../models/submission_model.dart'; // Import new model
import 'submission_view_screen.dart'; // Import new screen

class AssignmentDetailsScreen extends StatelessWidget {
  final Assignment assignment;

  const AssignmentDetailsScreen({Key? key, required this.assignment}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(assignment.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Subject: ${assignment.subject}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Due Date: ${DateFormat.yMMMd().add_jm().format(assignment.dueDate)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Divider(height: 30),
            Text(
              'Submissions',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            // This is the updated part to show submissions
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: FirebaseFirestore.instance
                    .collection('assignments')
                    .doc(assignment.id)
                    .collection('submissions')
                    .orderBy('submittedAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text(
                        'No submissions yet.',
                        style: TextStyle(color: Colors.grey, fontSize: 16),
                      ),
                    );
                  }

                  final submissionDocs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: submissionDocs.length,
                    itemBuilder: (context, index) {
                      final submission = Submission.fromFirestore(submissionDocs[index]);
                      return Card(
                        child: ListTile(
                          title: Text(submission.studentName),
                          subtitle: Text(
                              'Submitted on: ${DateFormat.yMd().add_jm().format(submission.submittedAt.toDate())}'),
                          trailing: const Icon(Icons.arrow_forward_ios),
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (ctx) => SubmissionViewScreen(submission: submission),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
