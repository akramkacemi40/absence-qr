import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'student_home.dart';
import 'teacher_home.dart';
import 'signup_page.dart';

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  Future<void> login() async {
    try {
      var cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: emailController.text.trim(),
          password: passwordController.text.trim());

      String uid = cred.user!.uid;

      var snap = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      String role = snap['role'];

      if (role == "student") {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => StudentHome()));
      } else {
        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => TeacherHome()));
      }
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text("خطأ في تسجيل الدخول")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("تسجيل الدخول")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: emailController,
              decoration: InputDecoration(labelText: "البريد الإلكتروني"),
            ),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: "كلمة السر"),
            ),
            SizedBox(height: 30),
            ElevatedButton(
              onPressed: login,
              child: Text("دخول"),
            ),
            TextButton(
              onPressed: () {
                Navigator.push(context,
                    MaterialPageRoute(builder: (_) => SignUpPage()));
              },
              child: Text("إنشاء حساب"),
            )
          ],
        ),
      ),
    );
  }
}
