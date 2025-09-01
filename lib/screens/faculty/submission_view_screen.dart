import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../models/submission_model.dart';

class SubmissionViewScreen extends StatelessWidget {
  final Submission submission;

  const SubmissionViewScreen({Key? key, required this.submission}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Submission by ${submission.studentName}"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            Text(
              'Submitted On: ${DateFormat.yMMMd().add_jm().format(submission.submittedAt.toDate())}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const Divider(height: 30),
            Text(
              'Submitted Answer:',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12.0),
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Text(
                submission.submissionText,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
