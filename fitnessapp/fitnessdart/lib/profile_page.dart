import 'dart:io';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:image_picker/image_picker.dart';
import '../services/profile_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final profileService = ProfileService();
  final ImagePicker _picker = ImagePicker();
  XFile? pickedImage;

  String name = "Loading...";
  String username = "";
  String bio = "";
  String? imageUrl;

  final List<String> posts = List.generate(12, (index) => 'assets/Converted_Traveller_Image.jpg');

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    final data = await profileService.getProfile();
    if (data != null) {
      setState(() {
        name = data['name'] ?? "";
        username = data['username'] ?? "";
        bio = data['bio'] ?? "";
        imageUrl = data['profile_picture'];
      });
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Failed to load profile")),
        );
      }
    }
  }

  Future<void> pickImage() async {
    final image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        pickedImage = image;
      });
      await profileService.updateProfile(
        name: name,
        username: username,
        bio: bio,
        imageFile: pickedImage,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile picture updated")),
        );
      }
      loadProfile();
    }
  }

  Future<void> deleteImage() async {
    final success = await profileService.deleteProfilePicture();
    if (success) {
      setState(() {
        pickedImage = null;
        imageUrl = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Profile picture removed")),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final imageProvider = pickedImage != null
        ? FileImage(File(pickedImage!.path))
        : imageUrl != null
            ? NetworkImage(imageUrl!)
            : const AssetImage('assets/Converted_Traveller_Image.jpg') as ImageProvider;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'SahaYatri',
          style: TextStyle(fontFamily: 'Cursive', fontSize: 30, color: Colors.black),
        ),
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      backgroundColor: Colors.white,
      body: name == "Loading..."
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                const SizedBox(height: 16),
                CircleAvatar(radius: 50, backgroundImage: imageProvider),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(onPressed: pickImage, child: const Text("Change Picture")),
                    TextButton(onPressed: deleteImage, child: const Text("Remove")),
                  ],
                ),
                Text(name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                Text('@$username', style: const TextStyle(fontSize: 14, color: Colors.grey)),
                Text(bio, style: const TextStyle(fontSize: 14, color: Colors.grey)),
                const SizedBox(height: 16),
                const Divider(),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 5,
                      mainAxisSpacing: 5,
                    ),
                    itemCount: posts.length,
                    itemBuilder: (context, index) {
                      return Image.asset(posts[index], fit: BoxFit.cover);
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: BottomNavigationBar(
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        showSelectedLabels: false,
        showUnselectedLabels: false,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home, size: 30), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.card_travel, size: 29), label: 'Services'),
          BottomNavigationBarItem(icon: Icon(Icons.add_circle_outline, size: 30), label: ''),
          BottomNavigationBarItem(icon: Icon(Icons.notifications_none, size: 32), label: ''),
          BottomNavigationBarItem(icon: Icon(FontAwesomeIcons.facebookMessenger, size: 26), label: ''),
        ],
      ),
    );
  }
}
