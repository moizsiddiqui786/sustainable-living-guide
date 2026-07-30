import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'home.dart';
import 'signup.dart';
import 'admindashboard.dart';

class Login extends StatefulWidget {
  const Login({Key? key}) : super(key: key);

  @override
  State<Login> createState() => _LoginPageState();
}

class _LoginPageState extends State<Login> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  FirebaseAuth auth = FirebaseAuth.instance;
  User? user;

  String _emailError = '';
  String _passwordError = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff2f3f7), // Light grey background
      body: Center(
        child: SingleChildScrollView(
          child: Container(
            padding: const EdgeInsets.all(25),
            margin: const EdgeInsets.symmetric(horizontal: 25),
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

                Icon(Icons.lock, color: Colors.green, size: 45),

                const SizedBox(height: 15),

                Text(
                  "Welcome Back",
                  style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 5),

                Text(
                  "Sign in to continue",
                  style: TextStyle(color: Colors.black54, fontSize: 14),
                ),

                const SizedBox(height: 25),

                // EMAIL INPUT
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.email_outlined, color: Colors.green),
                    hintText: "Email",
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
                    errorText: _emailError.isNotEmpty ? _emailError : null,
                  ),
                ),

                const SizedBox(height: 15),

                // PASSWORD INPUT
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: InputDecoration(
                    prefixIcon: Icon(Icons.lock_outline, color: Colors.green),
                    hintText: "Password",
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
                    errorText: _passwordError.isNotEmpty ? _passwordError : null,
                  ),
                ),

                const SizedBox(height: 25),

                // LOGIN BUTTON (Dim issue fixed)
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () async {
                      setState(() {
                        _emailError = '';
                        _passwordError = '';
                      });

                      if (_emailController.text.isEmpty) {
                        setState(() {
                          _emailError = 'Email required hai';
                        });
                      } else if (!RegExp(r'^[\w-]+(\.[\w-]+)*@([\w-]+\.)+[a-zA-Z]{2,7}$')
                          .hasMatch(_emailController.text)) {
                        setState(() {
                          _emailError = 'Sahi email likhen';
                        });
                      }

                      if (_passwordController.text.isEmpty) {
                        setState(() {
                          _passwordError = 'Password required hai';
                        });
                      } else if (_passwordController.text.length < 6) {
                        setState(() {
                          _passwordError = 'Password kam az kam 6 characters ka ho';
                        });
                      }

                      if (_emailError.isEmpty && _passwordError.isEmpty) {
                        try {
                          UserCredential userCredential =
                              await auth.signInWithEmailAndPassword(
                            email: _emailController.text,
                            password: _passwordController.text,
                          );

                          user = userCredential.user;

                          if (user != null) {
                            DocumentSnapshot userSnapshot =
                                await FirebaseFirestore.instance
                                    .collection('User')
                                    .doc(user!.uid)
                                    .get();

                            if (userSnapshot.exists) {
                              String role = userSnapshot['role'];

                              if (role == "admin") {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => AdminDashboard()),
                                );
                              } else {
                                Navigator.pushReplacement(
                                  context,
                                  MaterialPageRoute(builder: (context) => HomeScreen()),
                                );
                              }
                            } else {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("User data nahi mila")),
                              );
                            }
                          }
                        } on FirebaseAuthException catch (e) {
                          if (e.code == 'user-not-found') {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("User nahi mila")));
                          } else if (e.code == 'wrong-password') {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Galat password")));
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text("Error: ${e.message}")));
                          }
                        }
                      }
                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),

                      // 👉 FIX: No dim screen / no overlay
                      overlayColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                    ),

                    child: Text(
                      "Login",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Don't have an account? "),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (context) => SignupScreen()),
                        );
                      },
                      child: Text("Sign Up", style: TextStyle(color: Colors.green)),
                    ),
                  ],
                ),

              
              ],
            ),
          ),
        ),
      ),
    );
  }
}
