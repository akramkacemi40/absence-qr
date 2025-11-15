import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'login_page.dart';

class SignUpPage extends StatefulWidget {
  @override
  _SignUpPageState createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final lastnameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  String role = "student";
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    lastnameController.dispose();
    phoneController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    if (_formKey.currentState!.validate()) {
      setState(() => isLoading = true);

      User? user;

      try {
        // Step 1: Create Firebase Auth user
        var userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim());

        user = userCredential.user;
        String uid = user!.uid;

        // Step 2: Create Firestore document
        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'uid': uid,
          'name': nameController.text.trim(),
          'lastname': lastnameController.text.trim(),
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
          'role': role,
          'qr_data': uid, // Data to be encoded in QR code
          'created_at': FieldValue.serverTimestamp(),
        });

        // Step 3: Navigate directly to dashboard (user is created successfully)
        if (mounted) {
          // Force navigation regardless of any UI errors
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => LoginPage()),
                (route) => false,
          );
        }
      } on FirebaseAuthException catch (e) {
        // Handle Authentication errors
        String message;
        switch (e.code) {
          case 'email-already-in-use':
            message = "البريد الإلكتروني مستخدم بالفعل";
            break;
          case 'weak-password':
            message = "كلمة السر ضعيفة جداً";
            break;
          case 'invalid-email':
            message = "البريد الإلكتروني غير صالح";
            break;
          default:
            message = "خطأ في التسجيل: ${e.message}";
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(message),
              backgroundColor: Colors.red,
            ),
          );
        }
      } catch (e) {
        // Handle Firestore or other errors
        // User is already created in Auth, so just redirect anyway
        print("Firestore error (but user created): $e");

        if (mounted) {
          // Redirect to login even if there's a Firestore error
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (_) => LoginPage()),
                (route) => false,
          );
        }
      } finally {
        if (mounted) {
          setState(() => isLoading = false);
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("إنشاء حساب"),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: "الاسم",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "أدخل الاسم";
                  return null;
                },
                enabled: !isLoading,
              ),
              SizedBox(height: 15),
              TextFormField(
                controller: lastnameController,
                decoration: InputDecoration(
                  labelText: "اللقب",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return "أدخل اللقب";
                  return null;
                },
                enabled: !isLoading,
              ),
              SizedBox(height: 15),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: "رقم الهاتف",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.phone),
                ),
                keyboardType: TextInputType.phone,
                validator: (v) {
                  if (v == null || v.length < 10) return "رقم غير صالح";
                  return null;
                },
                enabled: !isLoading,
              ),
              SizedBox(height: 15),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: "البريد الإلكتروني",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
                validator: (v) {
                  if (v == null || !v.contains("@")) return "بريد غير صالح";
                  return null;
                },
                enabled: !isLoading,
              ),
              SizedBox(height: 15),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(
                  labelText: "كلمة السر",
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.lock),
                ),
                validator: (v) =>
                v == null || v.length < 6 ? "قصيرة جداً (6 أحرف على الأقل)" : null,
                enabled: !isLoading,
              ),
              SizedBox(height: 20),
              Text(
                "نوع الحساب:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              RadioListTile(
                title: Text("طالب"),
                value: "student",
                groupValue: role,
                onChanged: isLoading
                    ? null
                    : (v) => setState(() => role = v.toString()),
              ),
              RadioListTile(
                title: Text("أستاذ"),
                value: "teacher",
                groupValue: role,
                onChanged: isLoading
                    ? null
                    : (v) => setState(() => role = v.toString()),
              ),
              SizedBox(height: 30),
              ElevatedButton(
                onPressed: isLoading ? null : register,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: isLoading
                    ? SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                )
                    : Text(
                  "إنشاء حساب",
                  style: TextStyle(fontSize: 18),
                ),
              ),
              SizedBox(height: 15),
              TextButton(
                onPressed: isLoading
                    ? null
                    : () {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => LoginPage()),
                  );
                },
                child: Text("لديك حساب بالفعل؟ تسجيل الدخول"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}