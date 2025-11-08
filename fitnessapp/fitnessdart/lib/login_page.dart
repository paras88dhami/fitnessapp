// import 'package:flutter/material.dart';
// import 'package:http/http.dart' as http;
// import 'dart:convert';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:google_sign_in/google_sign_in.dart';
// import 'package:logging/logging.dart';
// import 'home_page.dart';
// import 'register_page.dart';
// import 'forgot_password_page.dart';

// final log = Logger('LoginPage');

// class LoginPage extends StatefulWidget {
//   const LoginPage({super.key});

//   @override
//   State<LoginPage> createState() => _LoginPageState();
// }

// class _LoginPageState extends State<LoginPage> {
//   final TextEditingController _usernameController = TextEditingController();
//   final TextEditingController _passwordController = TextEditingController();
//   bool _obscurePassword = true;

//   Future<void> loginUser() async {
//     final response = await http.post(
//       Uri.parse('http://10.0.2.2:8000/api/token/'),
//       headers: {'Content-Type': 'application/json'},
//       body: jsonEncode({
//         'username': _usernameController.text,
//         'password': _passwordController.text
//       }),
//     );

//     if (response.statusCode == 200) {
//       final data = jsonDecode(response.body);
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setString('accessToken', data['access']);
//       if (mounted) {
//         Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) =>  HomePage()));
//       }
//     } else {
//       if (mounted) {
//         ScaffoldMessenger.of(context).showSnackBar(
//           const SnackBar(content: Text('Invalid credentials')),
//         );
//       }
//     }
//   }

//   Future<void> handleGoogleLogin() async {
//     final success = await AuthService.googleLogin();
//     if (mounted && success) {
//       Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
//     } else if (mounted) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text('Google Sign-In failed')),
//       );
//     }
//   }

//    @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       body: Stack(
//         fit: StackFit.expand,
//         children: [
//           Image.asset(
//             'assets/background_nepal.jpg',
//             fit: BoxFit.cover,
//           ),
//           Center(
//             child: Padding(
//               padding: const EdgeInsets.only(top: 295.0),
//               child: Container(
//                 padding: const EdgeInsets.all(24),
//                 decoration: BoxDecoration(
//                   // ignore: deprecated_member_use
//                   color: const Color.fromARGB(255, 111, 110, 110).withOpacity(0.25),
//                   borderRadius: BorderRadius.circular(16),
//                 ),
//                 width: 350,
//                 child: Column(
//                   mainAxisSize: MainAxisSize.min,
//                   children: [
//                     const Text(
//                       'Login',
//                       style: TextStyle(fontSize: 28, color: Color.fromARGB(255, 210, 207, 207), fontWeight: FontWeight.bold),
//                     ),
//                     const SizedBox(height: 20),
//                     // 🆕 Updated hintText to clarify input can be email or username
//                     TextField(
//                       controller: _usernameController,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: InputDecoration(
//                         hintText: 'Username or Email', // <- updated
//                         hintStyle: const TextStyle(color: Colors.grey),
//                         prefixIcon: const Icon(Icons.person, color: Colors.white),
//                         filled: true,
//                         // ignore: deprecated_member_use
//                         fillColor: const Color.fromARGB(255, 103, 99, 99).withOpacity(0.15),
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     TextField(
//                       controller: _passwordController,
//                       obscureText: _obscurePassword,
//                       style: const TextStyle(color: Colors.white),
//                       decoration: InputDecoration(
//                         hintText: 'Password',
//                         hintStyle: const TextStyle(color: Colors.grey),
//                         prefixIcon: const Icon(Icons.lock, color: Colors.white),
//                         suffixIcon: IconButton(
//                           icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.white),
//                           onPressed: () {
//                             setState(() {
//                               _obscurePassword = !_obscurePassword;
//                             });
//                           },
//                         ),
//                         filled: true,
//                         // ignore: deprecated_member_use
//                         fillColor: const Color.fromARGB(255, 103, 99, 99).withOpacity(0.15),
//                         border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
//                       ),
//                     ),
//                     Align(
//                       alignment: Alignment.centerRight,
//                       child: TextButton(
//                         onPressed: () {
//                           Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
//                         },
//                         child: const Text('Forgot password?', style: TextStyle(color: Colors.white70)),
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     ElevatedButton(
//                       onPressed: loginUser,
//                       style: ElevatedButton.styleFrom(
//                         minimumSize: const Size.fromHeight(48),
//                         backgroundColor: Colors.blue,
//                       ),
//                       child: const Text('Log in'),
//                     ),
//                     const SizedBox(height: 12),
//                     const Text("or", style: TextStyle(color: Colors.white)),
//                     const SizedBox(height: 12),
//                     OutlinedButton.icon(
//                       onPressed: handleGoogleLogin,
//                       icon: const Icon(Icons.g_mobiledata, color: Colors.white),
//                       label: const Text('Sign in with Google'),
//                       style: OutlinedButton.styleFrom(
//                         foregroundColor: Colors.white,
//                         side: const BorderSide(color: Colors.white70),
//                         minimumSize: const Size.fromHeight(48),
//                       ),
//                     ),
//                     const SizedBox(height: 12),
//                     TextButton(
//                       onPressed: () => Navigator.push(
//                         context,
//                         MaterialPageRoute(builder: (_) => const RegisterPage()),
//                       ),
//                       child: const Text("Don't have an account? Register", style: TextStyle(color: Colors.white)),
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class AuthService {
//   static Future<bool> googleLogin() async {
//     try {
//       final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
//       if (googleUser == null) {
//         log.warning("Google sign-in was cancelled.");
//         return false;
//       }

//       final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
//       final idToken = googleAuth.idToken;

//       log.info("\u{1F4F1} Sending idToken: $idToken");

//       final response = await http.post(
//         Uri.parse('http://10.0.2.2:8000/api/google-login/'),
//         headers: {'Content-Type': 'application/json'},
//         body: jsonEncode({'id_token': idToken}),
//       );

//       log.info("\u{1F4E1} Response from backend: ${response.statusCode}");

//       if (response.statusCode == 200) {
//         final prefs = await SharedPreferences.getInstance();

//         // ✅ Fix: Extract access token from backend response
//         final backendToken = jsonDecode(response.body)['token'];
//         await prefs.setString('accessToken', backendToken); // ✅ Save correct token

//         return true;
//       } else {
//         log.severe("\u{274C} Backend rejected token: ${response.body}");
//         return false;
//       }
//     } catch (e) {
//       log.severe("\u{274C} Error during Google login: $e");
//       return false;
//     }
//   }
// }


import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:logging/logging.dart';
import 'home_page.dart';
import 'register_page.dart';
import 'forgot_password_page.dart';
 // For storing tokens locally


final log = Logger('LoginPage');

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _obscurePassword = true;

  Future<void> loginUser() async {
    final response = await http.post(
      Uri.parse('http://10.0.2.2:8000/api/token/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': _usernameController.text,
        'password': _passwordController.text
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('accessToken', data['access']);
      await prefs.setString('refreshToken', data['refresh']);

      if (mounted) {
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Invalid credentials')),
        );
      }
    }
  }

  Future<void> handleGoogleLogin() async {
    final success = await AuthService.googleLogin();
    if (mounted && success) {
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => HomePage()));
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Google Sign-In failed')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/background_nepal.jpg',
            fit: BoxFit.cover,
          ),
          Center(
            child: Padding(
              padding: const EdgeInsets.only(top: 295.0),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: const Color.fromARGB(255, 111, 110, 110).withOpacity(0.25),
                  borderRadius: BorderRadius.circular(16),
                ),
                width: 350,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Login',
                      style: TextStyle(fontSize: 28, color: Color.fromARGB(255, 210, 207, 207), fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _usernameController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Username or Email',
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.person, color: Colors.white),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 103, 99, 99).withOpacity(0.15),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _passwordController,
                      obscureText: _obscurePassword,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: const TextStyle(color: Colors.grey),
                        prefixIcon: const Icon(Icons.lock, color: Colors.white),
                        suffixIcon: IconButton(
                          icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.white),
                          onPressed: () {
                            setState(() {
                              _obscurePassword = !_obscurePassword;
                            });
                          },
                        ),
                        filled: true,
                        fillColor: const Color.fromARGB(255, 103, 99, 99).withOpacity(0.15),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) => const ForgotPasswordPage()));
                        },
                        child: const Text('Forgot password?', style: TextStyle(color: Colors.white70)),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ElevatedButton(
                      onPressed: loginUser,
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: Colors.blue,
                      ),
                      child: const Text('Log in'),
                    ),
                    const SizedBox(height: 12),
                    const Text("or", style: TextStyle(color: Colors.white)),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      onPressed: handleGoogleLogin,
                      icon: const Icon(Icons.g_mobiledata, color: Colors.white),
                      label: const Text('Sign in with Google'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.white,
                        side: const BorderSide(color: Colors.white70),
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextButton(
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RegisterPage()),
                      ),
                      child: const Text("Don't have an account? Register", style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthService {
  static Future<bool> googleLogin() async {
    try {
      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        log.warning("Google sign-in was cancelled.");
        return false;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;

      log.info("📱 Sending idToken: $idToken");

      final response = await http.post(
        Uri.parse('http://10.0.2.2:8000/api/google-login/'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'id_token': idToken}),
      );

      log.info("📡 Response from backend: ${response.statusCode}");

      if (response.statusCode == 200) {
        final prefs = await SharedPreferences.getInstance();

        final data = jsonDecode(response.body);
        await prefs.setString('accessToken', data['access']);     // ✅ Correct token
        await prefs.setString('refreshToken', data['refresh']);   // ✅ Optional but useful

        return true;
      } else {
        log.severe("❌ Backend rejected token: ${response.body}");
        return false;
      }
    } catch (e) {
      log.severe("❌ Error during Google login: $e");
      return false;
    }
  }
}

