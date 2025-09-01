import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../services/auth_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _isLogin = true;
  String _userRole = 'student';
  String? _selectedSubject;
  String _email = '', _password = '', _name = '';
  String? _errorMessage;

  void _trySubmit() async {
    final isValid = _formKey.currentState!.validate();
    FocusScope.of(context).unfocus();

    if (isValid) {
      if (!_isLogin && _userRole == 'faculty' && _selectedSubject == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please select your subject domain.')),
        );
        return;
      }

      _formKey.currentState!.save();
      setState(() { _errorMessage = null; });

      String? result;
      final authService = Provider.of<AuthService>(context, listen: false);

      if (_isLogin) {
        result = await authService.signIn(email: _email, password: _password);
      } else {
        result = await authService.signUp(
          name: _name,
          email: _email,
          password: _password,
          role: _userRole,
          subject: _userRole == 'faculty' ? _selectedSubject : null,
        );
      }

      if (result != null) {
        setState(() { _errorMessage = result; });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // App Logo and Title
                // const Icon(
                //   Icons.school_rounded,
                //   size: 100,
                //   color: Color(0xFF2F357F), // Dark blue
                // ),
                Image.asset("assets/NewSplashLogo.png", height: 150,),
                const SizedBox(height: 16),
                // const Text(
                //   'EduConnect',
                //   style: TextStyle(
                //     fontSize: 32,
                //     fontWeight: FontWeight.bold,
                //     color: Color(0xFF2F357F),
                //   ),
                // ),
                // const SizedBox(height: 8),
                Text(
                  _isLogin ? 'Welcome back, please login' : 'Create your new account',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 40),

                // Form
                Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (!_isLogin) _buildNameField(),
                      if (!_isLogin) const SizedBox(height: 16),
                      _buildEmailField(),
                      const SizedBox(height: 16),
                      _buildPasswordField(),
                      const SizedBox(height: 16),
                      if (!_isLogin) _buildRoleSelector(),
                      if (!_isLogin && _userRole == 'faculty') _buildSubjectDropdown(),
                      if (_errorMessage != null) _buildErrorMessage(),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _trySubmit,
                          child: Text(_isLogin ? 'Login' : 'Sign Up'),
                        ),
                      ),
                    ],
                  ),
                ),

                // Switch between login/signup
                TextButton(
                  onPressed: () {
                    setState(() {
                      _isLogin = !_isLogin;
                      _errorMessage = null;
                    });
                  },
                  child: Text(
                    _isLogin ? 'Create new account' : 'I already have an account',
                    style: const TextStyle(color: Color(0xFF5E71D9)), // Lighter blue
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNameField() => TextFormField(key: const ValueKey('name'), autocorrect: false, textCapitalization: TextCapitalization.words, validator: (v) => v!.isEmpty ? 'Please enter your name.' : null, onSaved: (v) => _name = v!, decoration: const InputDecoration(labelText: 'Full Name', prefixIcon: Icon(Icons.person_outline)));
  Widget _buildEmailField() => TextFormField(key: const ValueKey('email'), keyboardType: TextInputType.emailAddress, validator: (v) => v!.isEmpty || !v.contains('@') ? 'Please enter a valid email.' : null, onSaved: (v) => _email = v!, decoration: const InputDecoration(labelText: 'Email Address', prefixIcon: Icon(Icons.email_outlined)));
  Widget _buildPasswordField() => TextFormField(key: const ValueKey('password'), obscureText: true, validator: (v) => v!.length < 7 ? 'Password must be at least 7 characters.' : null, onSaved: (v) => _password = v!, decoration: const InputDecoration(labelText: 'Password', prefixIcon: Icon(Icons.lock_outline)));

  Widget _buildRoleSelector() {
    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[400]!)
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 12.0, top: 8.0),
            child: Text(
              'I am a:',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 4.0),
            child: DropdownButtonFormField<String>(
              value: _userRole,
              items: const [
                DropdownMenuItem(value: 'student', child: Text('Student')),
                DropdownMenuItem(value: 'faculty', child: Text('Faculty')),
              ],
              onChanged: (value) {
                setState(() {
                  _userRole = value!;
                });
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8.0)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 14.0),
              ),
              icon: const Icon(Icons.arrow_drop_down),
              dropdownColor: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubjectDropdown() {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0),
      child: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('subjects').snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          return DropdownButtonFormField<String>(
            decoration: const InputDecoration(
              labelText: 'Select Your Subject Domain',
              prefixIcon: Icon(Icons.book_outlined),
            ),
            value: _selectedSubject,
            items: snapshot.data!.docs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              return DropdownMenuItem<String>(value: data['name'], child: Text(data['name']));
            }).toList(),
            onChanged: (value) => setState(() => _selectedSubject = value),
            validator: (value) => value == null ? 'Please select your subject.' : null,
          );
        },
      ),
    );
  }

  Widget _buildErrorMessage() => Padding(padding: const EdgeInsets.only(top: 16.0), child: Text(_errorMessage!, style: const TextStyle(color: Colors.red), textAlign: TextAlign.center));
}
