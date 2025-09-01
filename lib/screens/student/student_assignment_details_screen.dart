import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../services/auth_service.dart';

class StudentAssignmentDetailsScreen extends StatefulWidget {
  final Assignment assignment;

  const StudentAssignmentDetailsScreen({Key? key, required this.assignment}) : super(key: key);

  @override
  _StudentAssignmentDetailsScreenState createState() => _StudentAssignmentDetailsScreenState();
}

class _StudentAssignmentDetailsScreenState extends State<StudentAssignmentDetailsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _submissionController = TextEditingController();
  bool _isSubmitting = false;

  Future<void> _submitAssignment(String studentId) async {
    if (!_formKey.currentState!.validate()) {
      return; // If form is not valid, do not submit
    }

    setState(() {
      _isSubmitting = true;
    });

    try {
      final submissionRef = FirebaseFirestore.instance
          .collection('assignments')
          .doc(widget.assignment.id)
          .collection('submissions')
          .doc(studentId);

      await submissionRef.set({
        'studentId': studentId,
        'submittedAt': Timestamp.now(),
        'studentName': Provider.of<AuthService>(context, listen: false).user?.name ?? 'Unknown',
        'submissionText': _submissionController.text, // Save the assignment text
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Assignment submitted successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isSubmitting = false;
      });
    }
  }

  @override
  void dispose() {
    _submissionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final studentId = Provider.of<AuthService>(context, listen: false).user!.uid;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.assignment.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: StreamBuilder<DocumentSnapshot>(
          stream: FirebaseFirestore.instance
              .collection('assignments')
              .doc(widget.assignment.id)
              .collection('submissions')
              .doc(studentId)
              .snapshots(),
          builder: (context, snapshot) {
            bool hasSubmitted = snapshot.hasData && snapshot.data!.exists;
            String submissionText = '';
            if (hasSubmitted) {
              submissionText = (snapshot.data!.data() as Map<String, dynamic>)['submissionText'] ?? '';
            }

            return Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Subject: ${widget.assignment.subject}', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text('Due Date: ${DateFormat.yMMMd().add_jm().format(widget.assignment.dueDate)}', style: Theme.of(context).textTheme.titleMedium),
                  const Divider(height: 30),
                  Text('Description:', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12.0),
                    decoration: BoxDecoration(color: Colors.grey[200], borderRadius: BorderRadius.circular(8.0)),
                    child: Text(widget.assignment.description, style: Theme.of(context).textTheme.bodyLarge),
                  ),
                  const SizedBox(height: 20),
                  Text('Your Submission:', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Expanded(
                    child: TextFormField(
                      controller: _submissionController..text = submissionText,
                      readOnly: hasSubmitted, // Make field read-only if submitted
                      maxLines: null, // Allows the field to expand
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      decoration: InputDecoration(
                        hintText: 'Type your assignment here...',
                        border: const OutlineInputBorder(),
                        filled: hasSubmitted,
                        fillColor: Colors.grey[100],
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter your submission.';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(height: 20),
                  if (!hasSubmitted)
                    SizedBox(
                      width: double.infinity,
                      child: _isSubmitting
                          ? const Center(child: CircularProgressIndicator())
                          : ElevatedButton(
                        onPressed: () => _submitAssignment(studentId),
                        child: const Text('Mark as Done & Submit'),
                      ),
                    )
                  else
                    const Center(
                      child: Chip(
                        label: Text('Submitted'),
                        backgroundColor: Colors.green,
                        labelStyle: TextStyle(color: Colors.white),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
