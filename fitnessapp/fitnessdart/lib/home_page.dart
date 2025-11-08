import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'login_page.dart'; // ✅ Needed for logout redirection
import 'package:shared_preferences/shared_preferences.dart';
import 'package:google_sign_in/google_sign_in.dart'; // ✅ For Google Sign-Out
import 'dart:developer' as developer; // ✅ Replaces print() with proper logger
import 'profile_page.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final String sampleImage = 'assets/Converted_Traveller_Image.jpg';

  final List<String> thumbnails = [
    'assets/Converted_Traveller_Image.jpg',
    'assets/Converted_Traveller_Image.jpg',
    'assets/Converted_Traveller_Image.jpg',
    'assets/Converted_Traveller_Image.jpg',
    'assets/Converted_Traveller_Image.jpg',
  ];  

void logout(BuildContext context) async {
  final prefs = await SharedPreferences.getInstance();
  final loginMethod = prefs.getString('loginMethod');

  try {
    // ✅ Only sign out from Google if login method was Google
    if (loginMethod == 'google') {
      final GoogleSignIn googleSignIn = GoogleSignIn();
      await googleSignIn.disconnect();
      await googleSignIn.signOut();
    }

    // ✅ Always remove both token and login method
    await prefs.remove('accessToken');
    await prefs.remove('loginMethod');

    // ✅ Safely navigate to LoginPage
    if (!context.mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  } catch (e) {
    developer.log('Logout error: $e', name: 'Logout');
  }
}



  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SahaYatri',
          style: TextStyle(fontFamily: 'Cursive', fontSize: 40, color: Colors.black),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        centerTitle: false,
       actions: [
  const Icon(Icons.search, color: Colors.black, size: 30),
  const SizedBox(width: 16),
  IconButton(
  icon: const Icon(Icons.person_outline, color: Colors.black, size: 30),
  onPressed: () async {
    // 👇 This waits for the ProfilePage to return before reloading (if needed)
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ProfilePage()),
    );
    // 🔁 You can call a method here to reload user state on HomePage, if needed
  },
),

  const SizedBox(width: 16),
],

      ),
      backgroundColor: Colors.white,
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("travel story", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: thumbnails.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) => ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.asset(
                    thumbnails[index],
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset(
                sampleImage,
                height: 400,
                fit: BoxFit.cover,
                width: double.infinity,
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: ElevatedButton.icon(
                onPressed: () => logout(context), // ✅ Calls updated logout method
                icon: const Icon(Icons.logout),
                label: const Text('Logout'),
                style: ElevatedButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home, size: 30), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.card_travel, size: 29),label: 'Services',),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline, size: 30), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none, size: 32), label: ''), 
          BottomNavigationBarItem(icon: Icon(FontAwesomeIcons.facebookMessenger, size: 26), label: ''),
        ],
      ),
    );
  }
}
