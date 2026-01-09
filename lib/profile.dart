import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:hive/hive.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'settings_screen.dart';
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final picker = ImagePicker();
  final box = Hive.box('profileBox');
  final auth = FirebaseAuth.instance;
  final firestore = FirebaseFirestore.instance;

  final Color primaryBlue = const Color(0xFF0C7DAE);

  late User user;

  File? profileImage;

  String name = '';
  String email = '';
  String cnic = '';

  bool isVerified = false;
  bool canNormal = true;
  bool canSevere = false;

  int trustScore = 0;

  @override
  void initState() {
    super.initState();
    user = auth.currentUser!;
    email = user.email ?? '';
    loadProfile();
  }

  Future<void> loadProfile() async {
    final ref = firestore.collection('users').doc(user.uid);
    final doc = await ref.get();

    if (!doc.exists) {
      await ref.set({
        'name': 'User',
        'email': email,
        'verified': false,
        'cnic': '',
        'trustScore': 20,
        'permissions': {
          'normal': true,
          'severe': false,
        },
        'createdAt': FieldValue.serverTimestamp(),
      });
    }

    final data = (await ref.get()).data()!;

    setState(() {
      name = (data['name'] != null && data['name'].toString().isNotEmpty)
          ? data['name']
          : 'User';
      isVerified = data['verified'] ?? false;
      cnic = data['cnic'] ?? '';
      trustScore = data['trustScore'] ?? 0;
      canNormal = data['permissions']?['normal'] ?? true;
      canSevere = data['permissions']?['severe'] ?? false;
    });


    final imgPath = box.get('${user.uid}_profileImage');
    if (imgPath != null) {
      profileImage = File(imgPath);
    }
  }

  void showImagePickerOptions() {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      builder: (_) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Text(
              'Choose Profile Picture',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          ),
          ListTile(
            leading: Icon(Icons.camera_alt, color: primaryBlue),
            title: Text(
              'Camera',
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.camera);
            },
          ),
          ListTile(
            leading: Icon(Icons.photo, color: primaryBlue),
            title: Text(
              'Gallery',
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            onTap: () {
              Navigator.pop(context);
              pickImage(ImageSource.gallery);
            },
          ),
          SizedBox(height: 5,),
        ],
      ),
    );
  }

  Future<void> pickImage(ImageSource source) async {
    final image = await picker.pickImage(source: source);
    if (image == null) return;

    setState(() {
      profileImage = File(image.path);
    });

    box.put('${user.uid}_profileImage', image.path);
  }


  Future<void> submitCnic() async {
    if (cnic.length != 13) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Invalid CNIC')),
      );
      return;
    }

    int newTrust = trustScore + 10;
    bool autoVerified = newTrust >= 30;

    await firestore.collection('users').doc(user.uid).update({
      'cnic': cnic,
      'trustScore': newTrust,
      'verified': autoVerified,
      'permissions': {
        'normal': true,
        'severe': autoVerified,
      },
    });

    setState(() {
      trustScore = newTrust;
      isVerified = autoVerified;
      canSevere = autoVerified;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          autoVerified
              ? 'CNIC verified successfully'
              : 'CNIC saved. Build trust to unlock severe reports',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : const Color(0xFF0C7DAE),
        foregroundColor: Colors.white,
        title: const Text(
          'Profile',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            padding: EdgeInsets.only(right: 9),
            icon: const Icon(
              Icons.settings,
            ),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) =>SettingsScreen(),
                ),
              );
            },
          ),
        ],
      ),
      backgroundColor: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: showImagePickerOptions,
              child: Stack(
                children: [
                  CircleAvatar(
                    radius: 52,
                    backgroundColor: isDarkMode ? Colors.grey[700]! : Colors.grey.shade300,
                    backgroundImage:
                    profileImage != null ? FileImage(profileImage!) : null,
                    child: profileImage == null
                        ? const Icon(Icons.person, size: 40, color: Colors.white)
                        : null,
                  ),

                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: primaryBlue,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const Icon(
                        Icons.edit,
                        size: 16,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),


            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(name,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: isDarkMode ? Colors.white : Colors.black,
                    )),
              ],
            ),

            Text(
              email,
              style: TextStyle(
                color: isDarkMode ? Colors.grey[300] : Colors.grey[600],
              ),
            ),

            const SizedBox(height: 10),

            Chip(
              label: Text(
                isVerified ? 'Verified User' : 'Pending Verification',
                style: const TextStyle(color: Colors.white),
              ),
              backgroundColor:
              isVerified ? Colors.green : Colors.orange,
            ),

            const SizedBox(height: 10),

            Text(
              'Trust Score: $trustScore',
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),

            const SizedBox(height: 20),

            Card(
              color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
              child: Column(
                children: [
                  ListTile(
                    title: Text(
                      'Permissions:',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDarkMode ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  permissionRow('Normal Incidents', canNormal, isDarkMode),
                  permissionRow('Severe Incidents', canSevere, isDarkMode),
                ],
              ),
            ),

            const SizedBox(height: 20),

            if (!isVerified)
              Card(
                color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Identity Verification',
                        style: TextStyle(
                          color: isDarkMode ? Colors.white : Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        keyboardType: TextInputType.number,
                        inputFormatters: [CnicInputFormatter()],
                        style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
                        decoration: InputDecoration(
                          hintText: 'CNIC: 12345-1234567-1',
                          hintStyle: TextStyle(color: isDarkMode ? Colors.grey[400] : Colors.grey[600]),
                          border: OutlineInputBorder(
                            borderSide: BorderSide(color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(color: primaryBlue),
                          ),
                          fillColor: isDarkMode ? const Color(0xFF334155) : Colors.white,
                          filled: true,
                        ),
                        onChanged: (v) {
                          cnic = v.replaceAll(RegExp(r'\D'), '');
                        },
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: submitCnic,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryBlue,
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Submit for Verification'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget permissionRow(String title, bool allowed, bool isDarkMode) {
    return ListTile(
      title: Text(
        title,
        style: TextStyle(
          color: isDarkMode ? Colors.white : Colors.black,
        ),
      ),
      trailing: Icon(
        allowed ? Icons.check_circle : Icons.cancel,
        color: allowed ? Colors.green : Colors.red,
      ),
    );
  }
}

class CnicInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    String digits = newValue.text.replaceAll(RegExp(r'\D'), '');
    if (digits.length > 13) digits = digits.substring(0, 13);

    String formatted = '';
    for (int i = 0; i < digits.length; i++) {
      formatted += digits[i];
      if (i == 4 || i == 11) formatted += '-';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}