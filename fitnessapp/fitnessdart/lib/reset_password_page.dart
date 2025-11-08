import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class ResetPasswordPage extends StatefulWidget {
  final String uid;
  final String token;

  const ResetPasswordPage({super.key, required this.uid, required this.token});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final TextEditingController _passwordController = TextEditingController();
  String message = '';

  Future<void> resetPassword() async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8000/api/reset-password/${widget.uid}/${widget.token}/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'password': _passwordController.text}),
    );

    if (response.statusCode == 200) {
      setState(() {
        message = 'Password reset successful!';
      });
    } else {
      setState(() {
        message = 'Reset failed. Try again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Reset Password')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _passwordController,
              decoration: InputDecoration(labelText: 'New Password'),
              obscureText: true,
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: resetPassword,
              child: Text('Reset Password'),
            ),
            SizedBox(height: 20),
            Text(message),
          ],
        ),
      ),
    );
  }
}
