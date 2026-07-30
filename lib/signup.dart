import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'login.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<SignupScreen> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneNumberController = TextEditingController();
  String _selectedGender = 'Male';

  FirebaseAuth auth = FirebaseAuth.instance;

  String _nameError = '';
  String _emailError = '';
  String _passwordError = '';
  String _addressError = '';
  String _phoneNumberError = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f3f7),

      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(25),
            margin: const EdgeInsets.symmetric(horizontal: 25, vertical: 40),

            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 15,
                  spreadRadius: 2,
                  offset: Offset(0, 5),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.person_add, color: Colors.green, size: 45),

                const SizedBox(height: 15),

                Text(
                  "Create Your Account",
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 5),

                Text(
                  "Register to get started",
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),

                const SizedBox(height: 25),

                // FULL NAME
                _buildInputField(
                  controller: _nameController,
                  icon: Icons.person_outline,
                  hint: "Full Name",
                  error: _nameError,
                ),

                const SizedBox(height: 15),

                // EMAIL
                _buildInputField(
                  controller: _emailController,
                  icon: Icons.email_outlined,
                  hint: "Email",
                  error: _emailError,
                ),

                const SizedBox(height: 15),

                // PASSWORD
                _buildInputField(
                  controller: _passwordController,
                  icon: Icons.lock_outline,
                  hint: "Password",
                  isPassword: true,
                  error: _passwordError,
                ),

                const SizedBox(height: 15),

                // ADDRESS
                _buildInputField(
                  controller: _addressController,
                  icon: Icons.location_on_outlined,
                  hint: "Address",
                  error: _addressError,
                ),

                const SizedBox(height: 15),

                // GENDER SELECTION
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Radio(
                      value: 'Male',
                      groupValue: _selectedGender,
                      activeColor: Colors.green,
                      onChanged: (value) {
                        setState(() => _selectedGender = value.toString());
                      },
                    ),
                    Text("Male"),

                    Radio(
                      value: 'Female',
                      groupValue: _selectedGender,
                      activeColor: Colors.green,
                      onChanged: (value) {
                        setState(() => _selectedGender = value.toString());
                      },
                    ),
                    Text("Female"),
                  ],
                ),

                const SizedBox(height: 15),

                // PHONE NUMBER
                _buildInputField(
                  controller: _phoneNumberController,
                  icon: Icons.phone_outlined,
                  hint: "Phone Number",
                  error: _phoneNumberError,
                  inputType: TextInputType.phone,
                ),

                const SizedBox(height: 25),

                // SIGN UP BUTTON
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: _registerUser,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      overlayColor: Colors.transparent, // no dim
                      shadowColor: Colors.transparent,  // clean modern look
                    ),
                    child: Text(
                      "Sign Up",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                ),

                SizedBox(height: 10),

                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                        context, MaterialPageRoute(builder: (context) => Login()));
                  },
                  child: Text("Already have an account? Login",
                      style: TextStyle(color: Colors.green)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ------------------------------------------
  // Input Field Builder (same style as login)
  // ------------------------------------------
  Widget _buildInputField({
    required TextEditingController controller,
    required IconData icon,
    required String hint,
    String? error,
    bool isPassword = false,
    TextInputType inputType = TextInputType.text,
  }) {
    return Column(
      children: [
        TextFormField(
          controller: controller,
          obscureText: isPassword,
          keyboardType: inputType,
          decoration: InputDecoration(
            prefixIcon: Icon(icon, color: Colors.green),
            hintText: hint,
            filled: true,
            fillColor: Colors.white,
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.green, width: 1.5),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: Colors.black12),
            ),
          ),
        ),
        if (error != null && error.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 5),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(error, style: TextStyle(color: Colors.red)),
            ),
          ),
      ],
    );
  }

  // ------------------------------------------
  // USER REGISTRATION LOGIC
  // (unchanged — only styling improved)
  // ------------------------------------------
  Future<void> _registerUser() async {
    setState(() {
      _nameError = '';
      _emailError = '';
      _passwordError = '';
      _addressError = '';
      _phoneNumberError = '';
    });

    if (_nameController.text.length < 6) {
      setState(() => _nameError = 'Name must be at least 6 characters');
    }
    if (!RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$')
        .hasMatch(_emailController.text)) {
      setState(() => _emailError = 'Enter a valid email address');
    }
    if (_passwordController.text.length < 8) {
      setState(() => _passwordError = 'Password must be at least 8 characters');
    }
    if (_addressController.text.isEmpty) {
      setState(() => _addressError = 'Address is required');
    }
    if (_phoneNumberController.text.length != 11) {
      setState(() => _phoneNumberError = 'Phone number must be 11 digits');
    }

    if (_nameError.isEmpty &&
        _emailError.isEmpty &&
        _passwordError.isEmpty &&
        _addressError.isEmpty &&
        _phoneNumberError.isEmpty) {
      try {
        UserCredential userCredential =
            await auth.createUserWithEmailAndPassword(
          email: _emailController.text,
          password: _passwordController.text,
        );

        await FirebaseFirestore.instance
            .collection("User")
            .doc(userCredential.user?.uid)
            .set({
          "UserName": _nameController.text,
          "UserEmail": _emailController.text,
          "UserAddress": _addressController.text,
          "UserGender": _selectedGender,
          "UserNumber": _phoneNumberController.text,
          "role": "user",
        });

        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Registration Successful!')));

        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (context) => Login()));

      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          setState(() => _emailError = 'Email already in use');
        } else if (e.code == 'weak-password') {
          setState(() => _passwordError = 'Weak password');
        }
      }
    }
  }
}
