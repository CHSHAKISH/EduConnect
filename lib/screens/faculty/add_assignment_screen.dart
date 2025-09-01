import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AddAssignmentScreen extends StatefulWidget {
  const AddAssignmentScreen({Key? key}) : super(key: key);

  @override
  _AddAssignmentScreenState createState() => _AddAssignmentScreenState();
}

class _AddAssignmentScreenState extends State<AddAssignmentScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _dueDate;
  String? _selectedSubject;
  bool _isLoading = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _presentDatePicker() {
    showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    ).then((pickedDate) {
      if (pickedDate == null) {
        return;
      }
      setState(() {
        _dueDate = pickedDate;
      });
    });
  }

  Future<void> _submitAssignment() async {
    if (_formKey.currentState!.validate()) {
      if (_dueDate == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a due date.')),
        );
        return;
      }
      if (_selectedSubject == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select a subject.')),
        );
        return;
      }

      setState(() {
        _isLoading = true;
      });

      try {
        await _firestore.collection('assignments').add({
          'title': _titleController.text,
          'description': _descriptionController.text,
          'subject': _selectedSubject,
          'dueDate': Timestamp.fromDate(_dueDate!),
          'createdAt': Timestamp.now(),
        });

        Navigator.of(context).pop();
      } catch (error) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to add assignment: $error')),
        );
      } finally {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add New Assignment'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(labelText: 'Title'),
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter a title.' : null,
                ),
                const SizedBox(height: 12),
                // Dropdown to select a subject
                _buildSubjectDropdown(),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(labelText: 'Description'),
                  maxLines: 3,
                  validator: (value) =>
                  value!.isEmpty ? 'Please enter a description.' : null,
                ),
                const SizedBox(height: 20),
                // Due Date Picker
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _dueDate == null
                            ? 'No Due Date Chosen'
                            : 'Due Date: ${DateFormat.yMd().format(_dueDate!)}',
                      ),
                    ),
                    TextButton(
                      onPressed: _presentDatePicker,
                      child: const Text('Choose Date'),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                if (_isLoading)
                  const Center(child: CircularProgressIndicator())
                else
                  ElevatedButton(
                    onPressed: _submitAssignment,
                    child: const Text('Add Assignment'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSubjectDropdown() {
    // Fetch subjects from Firestore to populate the dropdown
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('subjects').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        var subjectDocs = snapshot.data!.docs;
        List<DropdownMenuItem<String>> dropdownItems = subjectDocs.map((doc) {
          return DropdownMenuItem<String>(
            value: doc['name'],
            child: Text(doc['name']),
          );
        }).toList();

        return DropdownButtonFormField<String>(
          value: _selectedSubject,
          hint: const Text('Select Subject'),
          items: dropdownItems,
          onChanged: (value) {
            setState(() {
              _selectedSubject = value;
            });
          },
          validator: (value) => value == null ? 'Please select a subject' : null,
        );
      },
    );
  }
}
