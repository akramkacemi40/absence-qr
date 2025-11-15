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

  Future<void> register() async {
    if (_formKey.currentState!.validate()) {
      try {
        var userCredential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
            email: emailController.text.trim(),
            password: passwordController.text.trim());

        String uid = userCredential.user!.uid;

        await FirebaseFirestore.instance.collection('users').doc(uid).set({
          'uid': uid,
          'name': nameController.text.trim(),
          'lastname': lastnameController.text.trim(),
          'phone': phoneController.text.trim(),
          'email': emailController.text.trim(),
          'role': role,
          'qr': uid, // QR code = UID (فريد ولا يتكرر)
          'created_at': FieldValue.serverTimestamp(),
        });

        Navigator.pushReplacement(
            context, MaterialPageRoute(builder: (_) => LoginPage()));
      } on FirebaseAuthException catch (e) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(e.message.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("إنشاء حساب")),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nameController,
                decoration: InputDecoration(labelText: "الاسم"),
                validator: (v) => v!.isEmpty ? "أدخل الاسم" : null,
              ),
              TextFormField(
                controller: lastnameController,
                decoration: InputDecoration(labelText: "اللقب"),
                validator: (v) => v!.isEmpty ? "أدخل اللقب" : null,
              ),
              TextFormField(
                controller: phoneController,
                decoration: InputDecoration(labelText: "رقم الهاتف"),
                validator: (v) => v!.length < 10 ? "رقم غير صالح" : null,
              ),
              TextFormField(
                controller: emailController,
                decoration: InputDecoration(labelText: "البريد الإلكتروني"),
                validator: (v) => !v!.contains("@") ? "بريد غير صالح" : null,
              ),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: InputDecoration(labelText: "كلمة السر"),
                validator: (v) => v!.length < 6 ? "قصيرة جداً" : null,
              ),

              SizedBox(height: 20),
              Text("نوع الحساب:", style: TextStyle(fontSize: 18)),

              RadioListTile(
                title: Text("طالب"),
                value: "student",
                groupValue: role,
                onChanged: (v) => setState(() => role = v.toString()),
              ),
              RadioListTile(
                title: Text("أستاذ"),
                value: "teacher",
                groupValue: role,
                onChanged: (v) => setState(() => role = v.toString()),
              ),

              SizedBox(height: 30),
              ElevatedButton(
                onPressed: register,
                child: Text("إنشاء حساب"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
