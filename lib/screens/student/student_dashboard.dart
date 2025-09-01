import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../models/attendance_model.dart';
import '../../models/user_model.dart';
import '../../models/test_mark_model.dart';
import '../../services/auth_service.dart';
import 'student_assignment_details_screen.dart';
import '../profile/profile_screen.dart'; // Import the new profile screen

class StudentDashboard extends StatefulWidget {
  const StudentDashboard({Key? key}) : super(key: key);

  @override
  _StudentDashboardState createState() => _StudentDashboardState();
}

class _StudentDashboardState extends State<StudentDashboard> {
  int _selectedIndex = 0;

  static const List<Widget> _widgetOptions = <Widget>[
    StudentAssignmentsView(),
    StudentAttendanceView(),
    FacultyListView(),
    StudentTestMarksView(),
    ProfileScreen(), // Add Profile screen to the list
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userName = Provider.of<AuthService>(context).user?.name ?? 'Student';

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $userName'),
        // The logout button is now in the profile screen
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Assignments'),
          BottomNavigationBarItem(icon: Icon(Icons.checklist_rtl), label: 'Attendance'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Faculty'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'My Marks'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'), // Add Profile tab
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        onTap: _onItemTapped,
      ),
    );
  }
}

// --- Assignments View ---
class StudentAssignmentsView extends StatelessWidget {
  const StudentAssignmentsView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('assignments').orderBy('dueDate', descending: false).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No assignments available.', style: TextStyle(fontSize: 18, color: Colors.grey)));
        final assignmentDocs = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: assignmentDocs.length,
          itemBuilder: (context, index) {
            final assignment = Assignment.fromFirestore(assignmentDocs[index]);
            return Card(
              elevation: 4, margin: const EdgeInsets.symmetric(vertical: 8.0),
              child: ListTile(
                title: Text(assignment.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text('${assignment.subject}\nDue: ${DateFormat.yMMMd().format(assignment.dueDate)}'),
                isThreeLine: true,
                trailing: const Icon(Icons.arrow_forward_ios),
                onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => StudentAssignmentDetailsScreen(assignment: assignment))),
              ),
            );
          },
        );
      },
    );
  }
}

// --- Attendance View ---
class StudentAttendanceView extends StatelessWidget {
  const StudentAttendanceView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final studentId = Provider.of<AuthService>(context, listen: false).user!.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('attendance').where('studentId', isEqualTo: studentId).orderBy('subject').orderBy('date', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('You have no attendance records.', style: TextStyle(fontSize: 18, color: Colors.grey)));
        final Map<String, List<AttendanceRecord>> groupedBySubject = {};
        for (var doc in snapshot.data!.docs) {
          final record = AttendanceRecord.fromFirestore(doc);
          if (groupedBySubject[record.subject] == null) groupedBySubject[record.subject] = [];
          groupedBySubject[record.subject]!.add(record);
        }
        final subjects = groupedBySubject.keys.toList();
        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: subjects.length,
          itemBuilder: (context, index) {
            final subject = subjects[index];
            final records = groupedBySubject[subject]!;
            return Card(
              elevation: 2, margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: ExpansionTile(
                title: Text(subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                children: records.map((record) {
                  return ListTile(
                    title: Text(DateFormat.yMMMd().format(record.date)),
                    trailing: Chip(
                      label: Text(record.status.toUpperCase(), style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      backgroundColor: record.status == 'present' ? Colors.green : Colors.redAccent,
                    ),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }
}

// --- Faculty List View ---
class FacultyListView extends StatelessWidget {
  const FacultyListView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'faculty').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No faculty members found.', style: TextStyle(fontSize: 18, color: Colors.grey)));
        final facultyDocs = snapshot.data!.docs;
        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: facultyDocs.length,
          itemBuilder: (context, index) {
            final faculty = UserModel.fromFirestore(facultyDocs[index]);
            return Card(
              elevation: 2, margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
              child: ListTile(
                leading: CircleAvatar(child: Text(faculty.name.substring(0, 1))),
                title: Text(faculty.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(faculty.subject ?? 'No domain specified'),
              ),
            );
          },
        );
      },
    );
  }
}

// --- Student Test Marks View ---
class StudentTestMarksView extends StatelessWidget {
  const StudentTestMarksView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    final studentId = Provider.of<AuthService>(context, listen: false).user!.uid;
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance.collection('marks').where('studentId', isEqualTo: studentId).orderBy('subject').orderBy('createdAt', descending: true).snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
        if (snapshot.hasError) return Center(child: Text('Error: ${snapshot.error}'));
        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('You have no test marks yet.', style: TextStyle(fontSize: 18, color: Colors.grey)));
        final Map<String, List<TestMark>> groupedBySubject = {};
        for (var doc in snapshot.data!.docs) {
          final mark = TestMark.fromFirestore(doc);
          if (groupedBySubject[mark.subject] == null) groupedBySubject[mark.subject] = [];
          groupedBySubject[mark.subject]!.add(mark);
        }
        final subjects = groupedBySubject.keys.toList();
        return ListView.builder(
          padding: const EdgeInsets.all(8.0),
          itemCount: subjects.length,
          itemBuilder: (context, index) {
            final subject = subjects[index];
            final marks = groupedBySubject[subject]!;
            return Card(
              elevation: 2, margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
              child: ExpansionTile(
                title: Text(subject, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                children: marks.map((mark) {
                  final percentage = (mark.marksObtained / mark.totalMarks) * 100;
                  return ListTile(
                    title: Text(mark.testName),
                    trailing: Text('${mark.marksObtained} / ${mark.totalMarks} (${percentage.toStringAsFixed(1)}%)', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  );
                }).toList(),
              ),
            );
          },
        );
      },
    );
  }
}
