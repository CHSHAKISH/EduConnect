import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/user_model.dart';

class AddTestMarkScreen extends StatefulWidget {
  const AddTestMarkScreen({Key? key}) : super(key: key);

  @override
  _AddTestMarkScreenState createState() => _AddTestMarkScreenState();
}

class _AddTestMarkScreenState extends State<AddTestMarkScreen> {
  final _formKey = GlobalKey<FormState>();
  final _testNameController = TextEditingController();
  final _marksObtainedController = TextEditingController();
  final _totalMarksController = TextEditingController();

  UserModel? _selectedStudent;
  String? _selectedSubject;
  bool _isSaving = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> _saveMarks() async {
    if (_formKey.currentState!.validate()) {
      if (_selectedStudent == null || _selectedSubject == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a student and subject.')),
        );
        return;
      }

      setState(() { _isSaving = true; });

      try {
        await _firestore.collection('marks').add({
          'studentId': _selectedStudent!.uid,
          'studentName': _selectedStudent!.name,
          'subject': _selectedSubject,
          'testName': _testNameController.text,
          'marksObtained': double.tryParse(_marksObtainedController.text) ?? 0.0,
          'totalMarks': double.tryParse(_totalMarksController.text) ?? 0.0,
          'createdAt': Timestamp.now(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Marks saved successfully!'), backgroundColor: Colors.green),
        );
        Navigator.of(context).pop();

      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save marks: $e')),
        );
      } finally {
        setState(() { _isSaving = false; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Test Marks')),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildStudentDropdown(),
              const SizedBox(height: 16),
              _buildSubjectDropdown(),
              const SizedBox(height: 16),
              TextFormField(
                controller: _testNameController,
                decoration: const InputDecoration(labelText: 'Test Name (e.g., Mid-Term 1)'),
                validator: (value) => value!.isEmpty ? 'Please enter a test name.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _marksObtainedController,
                decoration: const InputDecoration(labelText: 'Marks Obtained'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Please enter marks.' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _totalMarksController,
                decoration: const InputDecoration(labelText: 'Total Marks'),
                keyboardType: TextInputType.number,
                validator: (value) => value!.isEmpty ? 'Please enter total marks.' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _saveMarks,
                child: const Text('Save Marks'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStudentDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('users').where('role', isEqualTo: 'student').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final studentDocs = snapshot.data!.docs;
        return DropdownButtonFormField<UserModel>(
          value: _selectedStudent,
          hint: const Text('Select Student'),
          items: studentDocs.map((doc) {
            final student = UserModel.fromFirestore(doc);
            return DropdownMenuItem<UserModel>(value: student, child: Text(student.name));
          }).toList(),
          onChanged: (value) => setState(() => _selectedStudent = value),
          validator: (value) => value == null ? 'Please select a student.' : null,
        );
      },
    );
  }

  Widget _buildSubjectDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('subjects').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) return const SizedBox.shrink();
        final subjectDocs = snapshot.data!.docs;
        return DropdownButtonFormField<String>(
          value: _selectedSubject,
          hint: const Text('Select Subject'),
          items: subjectDocs.map((doc) {
            return DropdownMenuItem<String>(value: doc['name'], child: Text(doc['name']));
          }).toList(),
          onChanged: (value) => setState(() => _selectedSubject = value),
          validator: (value) => value == null ? 'Please select a subject.' : null,
        );
      },
    );
  }
}
