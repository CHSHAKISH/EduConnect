import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../models/assignment_model.dart';
import '../../models/user_model.dart';
import '../../services/auth_service.dart';
import '../profile/profile_screen.dart';
import 'add_assignment_screen.dart';
import 'assignment_details_screen.dart';
import 'take_attendance_screen.dart';
import 'attendance_record_details_screen.dart';
import 'add_test_mark_screen.dart';
import 'student_marks_screen.dart';

class FacultyDashboard extends StatefulWidget {
  const FacultyDashboard({Key? key}) : super(key: key);

  @override
  _FacultyDashboardState createState() => _FacultyDashboardState();
}

class _FacultyDashboardState extends State<FacultyDashboard> {
  int _selectedIndex = 0;

  // Swapped the order of StudentsListView and TestMarksView
  static final List<Widget> _widgetOptions = <Widget>[
    const AssignmentsView(),
    const AttendanceView(),
    const StudentsListView(),
    const TestMarksView(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final userName = Provider.of<AuthService>(context).user?.name ?? 'Faculty';

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $userName'),
      ),
      body: Center(
        child: _widgetOptions.elementAt(_selectedIndex),
      ),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        // Swapped the order of the BottomNavigationBarItems
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(icon: Icon(Icons.assignment), label: 'Assignments'),
          BottomNavigationBarItem(icon: Icon(Icons.checklist), label: 'Attendance'),
          BottomNavigationBarItem(icon: Icon(Icons.school), label: 'Students'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'Test Marks'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).primaryColor,
        onTap: _onItemTapped,
      ),
    );
  }
}

// --- Assignments View ---
class AssignmentsView extends StatelessWidget {
  const AssignmentsView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('assignments').orderBy('createdAt', descending: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No assignments found. Add one!'));
          final assignmentDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: assignmentDocs.length,
            itemBuilder: (context, index) {
              final assignment = Assignment.fromFirestore(assignmentDocs[index]);
              return Card(
                child: ListTile(
                  title: Text(assignment.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${assignment.subject}\nDue: ${DateFormat.yMMMd().format(assignment.dueDate)}'),
                  isThreeLine: true,
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => AssignmentDetailsScreen(assignment: assignment))),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const AddAssignmentScreen())),
        child: const Icon(Icons.add), tooltip: 'Add Assignment',
      ),
    );
  }
}


// --- Attendance View (Updated with Grouping) ---
class AttendanceView extends StatelessWidget {
  const AttendanceView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance
            .collection('attendance')
            .orderBy('subject')
            .orderBy('date', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}\n\nThis likely requires a new Firestore index. Please check the debug console for a link to create it.'));
          }
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Text('No past attendance records found.'),
            );
          }

          // Group records by subject, and then by date within each subject
          final Map<String, Map<String, dynamic>> groupedRecords = {};
          for (var doc in snapshot.data!.docs) {
            final data = doc.data() as Map<String, dynamic>;
            final subject = data['subject'] as String;
            final date = (data['date'] as Timestamp).toDate();
            final dateKey = DateFormat('yyyy-MM-dd').format(date);

            if (groupedRecords[subject] == null) {
              groupedRecords[subject] = {};
            }
            // Store the date object itself to pass to the details screen
            if (groupedRecords[subject]![dateKey] == null) {
              groupedRecords[subject]![dateKey] = date;
            }
          }

          final subjects = groupedRecords.keys.toList();

          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: subjects.length,
            itemBuilder: (context, index) {
              final subject = subjects[index];
              final dateEntries = groupedRecords[subject]!.values.toList();

              return Card(
                child: ExpansionTile(
                  title: Text(
                    subject,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  children: dateEntries.map((date) {
                    return ListTile(
                      title: Text(DateFormat.yMMMd().format(date)),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        Navigator.of(context).push(MaterialPageRoute(
                          builder: (ctx) => AttendanceRecordDetailsScreen(
                            date: date,
                            subject: subject,
                          ),
                        ));
                      },
                    );
                  }).toList(),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const TakeAttendanceScreen()));
        },
        child: const Icon(Icons.add_task),
        tooltip: 'Take Attendance',
      ),
    );
  }
}


// --- Test Marks View ---
class TestMarksView extends StatelessWidget {
  const TestMarksView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No students found.'));
          final studentDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: studentDocs.length,
            itemBuilder: (context, index) {
              final student = UserModel.fromFirestore(studentDocs[index]);
              return Card(
                child: ListTile(
                  title: Text(student.name),
                  trailing: const Icon(Icons.arrow_forward_ios),
                  onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => StudentMarksScreen(student: student))),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.of(context).push(MaterialPageRoute(builder: (ctx) => const AddTestMarkScreen())),
        child: const Icon(Icons.add), tooltip: 'Add Test Marks',
      ),
    );
  }
}

// --- Students List View (Updated with a safety check) ---
class StudentsListView extends StatelessWidget {
  const StudentsListView({Key? key}) : super(key: key);
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('users').where('role', isEqualTo: 'student').snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) return const Center(child: CircularProgressIndicator());
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) return const Center(child: Text('No students found.'));
          final studentDocs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(8.0),
            itemCount: studentDocs.length,
            itemBuilder: (context, index) {
              final student = UserModel.fromFirestore(studentDocs[index]);
              return Card(
                child: ListTile(
                  leading: CircleAvatar(
                    // This check prevents an error if the student's name is empty
                    child: Text(student.name.isNotEmpty ? student.name.substring(0, 1) : '?'),
                  ),
                  title: Text(student.name),
                  subtitle: Text(student.email),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
