import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

// A simple model to hold student data for the list
class StudentForAttendance {
  final String uid;
  final String name;
  String status; // 'present', 'absent'

  StudentForAttendance({
    required this.uid,
    required this.name,
    this.status = 'present', // Default to 'present'
  });
}

class TakeAttendanceScreen extends StatefulWidget {
  const TakeAttendanceScreen({Key? key}) : super(key: key);

  @override
  _TakeAttendanceScreenState createState() => _TakeAttendanceScreenState();
}

class _TakeAttendanceScreenState extends State<TakeAttendanceScreen> {
  DateTime _selectedDate = DateTime.now();
  String? _selectedSubject;
  List<StudentForAttendance> _students = [];
  bool _isLoading = false;
  bool _isSaving = false;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  @override
  void initState() {
    super.initState();
    _fetchStudents();
  }

  Future<void> _fetchStudents() async {
    setState(() {
      _isLoading = true;
    });
    try {
      final studentsSnapshot = await _firestore
          .collection('users')
          .where('role', isEqualTo: 'student')
          .get();

      final studentList = studentsSnapshot.docs.map((doc) {
        return StudentForAttendance(
          uid: doc.id,
          name: doc.data()['name'] ?? 'Unknown',
        );
      }).toList();

      setState(() {
        _students = studentList;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to fetch students: $e')),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2022),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  Future<void> _saveAttendance() async {
    if (_selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a subject.')),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final attendanceCollection = _firestore.collection('attendance');
      final batch = _firestore.batch();

      for (final student in _students) {
        final docRef = attendanceCollection.doc();
        batch.set(docRef, {
          'studentId': student.uid,
          'studentName': student.name,
          'subject': _selectedSubject,
          'date': Timestamp.fromDate(_selectedDate),
          'status': student.status,
        });
      }

      await batch.commit();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Attendance saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.of(context).pop();

    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to save attendance: $e')),
      );
    } finally {
      setState(() {
        _isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Take Attendance'),
        actions: [
          if (!_isSaving)
            IconButton(
              icon: const Icon(Icons.save),
              onPressed: _saveAttendance,
              tooltip: 'Save Attendance',
            ),
        ],
      ),
      body: _isSaving
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          _buildControls(),
          const Divider(),
          _isLoading
              ? const Expanded(child: Center(child: CircularProgressIndicator()))
              : Expanded(child: _buildStudentList()),
        ],
      ),
    );
  }

  Widget _buildControls() {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Date Selector
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Date', style: TextStyle(fontWeight: FontWeight.bold)),
              TextButton(
                onPressed: () => _selectDate(context),
                child: Text(DateFormat.yMMMd().format(_selectedDate)),
              ),
            ],
          ),
          // Subject Selector
          SizedBox(
            width: 180,
            child: _buildSubjectDropdown(),
          ),
        ],
      ),
    );
  }

  Widget _buildStudentList() {
    if (_students.isEmpty) {
      return const Center(child: Text('No students found.'));
    }
    return ListView.builder(
      itemCount: _students.length,
      itemBuilder: (context, index) {
        final student = _students[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(student.name, style: const TextStyle(fontSize: 16)),
                Row(
                  children: [
                    Radio<String>(
                      value: 'present',
                      groupValue: student.status,
                      onChanged: (value) {
                        setState(() {
                          student.status = value!;
                        });
                      },
                    ),
                    const Text('Present'),
                    Radio<String>(
                      value: 'absent',
                      groupValue: student.status,
                      onChanged: (value) {
                        setState(() {
                          student.status = value!;
                        });
                      },
                    ),
                    const Text('Absent'),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSubjectDropdown() {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore.collection('subjects').snapshots(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const SizedBox.shrink();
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
          validator: (value) => value == null ? 'Required' : null,
        );
      },
    );
  }
}
