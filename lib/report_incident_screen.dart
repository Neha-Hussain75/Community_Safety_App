import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:latlong2/latlong.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image/image.dart' as img;
import 'package:hive/hive.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'MapPickerScreen.dart';

class ReportIncidentScreen extends StatefulWidget {
  const ReportIncidentScreen({super.key});

  @override
  State<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}

class _ReportIncidentScreenState extends State<ReportIncidentScreen> {
  String selectedCategory = '';
  String severity = 'Low';
  final TextEditingController descriptionController = TextEditingController();

  double latitude = 33.5651;
  double longitude = 73.0169;

  bool isSubmitting = false;
  bool canSevere = false;
  bool permissionsLoaded = false;

  File? incidentImage;

  late Box offlineBox;

  @override
  void initState() {
    super.initState();
    offlineBox = Hive.box(
      'offline_reports',
    );
    loadPermissions();
    syncOfflineReports();
  }
  Future<void> loadPermissions() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection('users')
        .doc(user.uid)
        .get();

    if (doc.exists) {
      setState(() {
        canSevere = doc.data()?['permissions']?['severe'] ?? false;
        permissionsLoaded = true;
      });
    }
  }
  Future<bool> hasInternet() async {
    final result = await Connectivity().checkConnectivity();
    return result != ConnectivityResult.none;
  }

  Future<void> syncOfflineReports() async {
    if (!await hasInternet()) return;

    final keys = offlineBox.keys.toList();
    for (final key in keys) {
      final data = offlineBox.get(key);
      try {
        await FirebaseFirestore.instance
            .collection('incidents')
            .add(Map<String, dynamic>.from(data));
        await offlineBox.delete(key);
      } catch (e) {

      }
    }
  }

  Future<void> openMap() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MapPickerScreen()),
    );

    if (result != null && result is LatLng) {
      setState(() {
        latitude = result.latitude;
        longitude = result.longitude;
      });
      print('Selected location: $latitude , $longitude');
    }
  }

  Future<void> pickImage() async {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final picker = ImagePicker();

    final pickedFile = await showModalBottomSheet<XFile?>(
      context: context,
      backgroundColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera, color: Color(0xFF0C7DAE)),
              title: Text(
                'Take Photo',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              onTap: () async {
                final file = await picker.pickImage(source: ImageSource.camera);
                Navigator.pop(context, file);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.photo_library,
                color: Color(0xFF0C7DAE),
              ),
              title: Text(
                'Choose from Gallery',
                style: TextStyle(
                  color: isDarkMode ? Colors.white : Colors.black,
                ),
              ),
              onTap: () async {
                final file = await picker.pickImage(
                  source: ImageSource.gallery,
                );
                Navigator.pop(context, file);
              },
            ),
          ],
        ),
      ),
    );

    if (pickedFile != null) {
      File compressed = await compressImage(File(pickedFile.path));
      setState(() => incidentImage = compressed);
    }
  }

  Future<File> compressImage(File file) async {
    final bytes = await file.readAsBytes();
    img.Image? image = img.decodeImage(bytes);
    if (image == null) return file;

    img.Image smaller = img.copyResize(image, width: 800);
    int quality = 70;

    List<int> jpgBytes = img.encodeJpg(smaller, quality: quality);

    while (base64Encode(jpgBytes).length > 1000000 && quality > 10) {
      quality -= 10;
      jpgBytes = img.encodeJpg(smaller, quality: quality);
    }

    final compressedFile = File(file.path)..writeAsBytesSync(jpgBytes);
    return compressedFile;
  }

  Future<void> submitReport() async {
    if (selectedCategory.isEmpty || descriptionController.text.trim().isEmpty) {
      snack('Please fill required fields');
      return;
    }

    if (latitude == 33.5651 && longitude == 73.0169) {
      snack('Please select location from map');
      return;
    }

    if (!canSevere && severity == 'High') {
      snack('High severity requires verified account');
      return;
    }

    setState(() => isSubmitting = true);

    String? base64Image;
    if (incidentImage != null) {
      final bytes = await incidentImage!.readAsBytes();
      base64Image = base64Encode(bytes);
    }

    final reportData = {
      'title': selectedCategory,
      'category': selectedCategory,
      'severity': severity,
      'description': descriptionController.text.trim(),
      'latitude': latitude,
      'longitude': longitude,
      'image_base64': base64Image,
      'time': Timestamp.now(),
    };

    if (await hasInternet()) {
      try {
        await FirebaseFirestore.instance
            .collection('incidents')
            .add(reportData);
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (dialogContext) {
            Future.delayed(const Duration(seconds: 1), () {
              if (Navigator.canPop(dialogContext)) {
                Navigator.of(dialogContext).pop(); // ONLY dialog close
              }
            });

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    height: 80,
                    width: 80,
                    decoration: BoxDecoration(
                      color: Colors.green.withOpacity(0.15),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.green,
                      size: 45,
                    ),
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Success',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Incident reported successfully',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.black54,
                    ),
                  ),
                ],
              ),
            );
          },
        );
      } catch (e) {
        await offlineBox.add(reportData);
        snack('Error online, saved offline');
      }
    } else {
      await offlineBox.add(reportData);
      snack('No internet. Report saved offline');
    }

    resetForm();
    syncOfflineReports();
  }

  void resetForm() {
    setState(() {
      isSubmitting = false;
      selectedCategory = '';
      severity = 'Low';
      descriptionController.clear();
      incidentImage = null;
      latitude = 33.5651;
      longitude = 73.0169;
    });
  }

  void snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }
  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode
          ? const Color(0xFF0F172A)
          : const Color(0xFFF5F7FA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: isDarkMode
            ? const Color(0xFF1E293B)
            : const Color(0xFF0C7DAE),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Report Incident',
          style: TextStyle(
            fontSize: 24,
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Select Category *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 12),
            Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _category('Theft', Icons.shopping_bag, isDarkMode),
                    _category('Accident', Icons.car_crash, isDarkMode),
                    _category('Fire', Icons.local_fire_department, isDarkMode),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _category('Harassment', Icons.people, isDarkMode),
                    _category('Emergency', Icons.warning, isDarkMode),
                    _category('Other', Icons.inventory, isDarkMode),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 25),
            Text(
              'Severity *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            Row(
              children: [
                Radio<String>(
                  value: 'Low',
                  groupValue: severity,
                  onChanged: (String? v) {
                    if (v == null) return;
                    setState(() => severity = v);
                  },
                ),
                Text(
                  'Low',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                Radio<String>(
                  value: 'Medium',
                  groupValue: severity,
                  onChanged: (String? v) {
                    if (v == null) return;
                    setState(() => severity = v);
                  },
                ),
                Text(
                  'Medium',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
                Radio<String>(
                  value: 'High',
                  groupValue: severity,
                  onChanged: canSevere
                      ? (String? v) {
                          if (v == null) return;
                          setState(() => severity = v);
                        }
                      : null,
                ),
                Text(
                  'High',
                  style: TextStyle(
                    color: isDarkMode ? Colors.white : Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Description *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: descriptionController,
              style: TextStyle(color: isDarkMode ? Colors.white : Colors.black),
              maxLines: 5,
              decoration: InputDecoration(
                hintText: 'What happened?',
                hintStyle: TextStyle(
                  color: isDarkMode ? Colors.grey[400] : Colors.grey[600],
                ),
                filled: true,
                fillColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Color(0xFF0C7DAE)),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              'Photo',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 10),
            incidentImage != null
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(16),
                    child: Image.file(
                      incidentImage!,
                      height: 150,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                  )
                : OutlinedButton.icon(
                    onPressed: pickImage,
                    icon: const Icon(
                      Icons.camera_alt,
                      color: Color(0xFF0C7DAE),
                    ),
                    label: const Text(
                      'Add Photo',
                      style: TextStyle(color: Color(0xFF0C7DAE)),
                    ),
                  ),
            const SizedBox(height: 20),
            Text(
              'Location *',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                ),
              ),
              child: Text(
                'Lat: $latitude , Lng: $longitude',
                style: TextStyle(
                  color: isDarkMode ? Colors.grey[300] : Colors.black,
                ),
              ),
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: openMap,
              icon: const Icon(Icons.map, color: Color(0xFF0C7DAE)),
              label: const Text(
                'Open Map',
                style: TextStyle(color: Color(0xFF0C7DAE)),
              ),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isSubmitting ? null : submitReport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0C7DAE),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: isSubmitting
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'SUBMIT REPORT',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _category(String title, IconData icon, bool isDarkMode) {
    bool selected = selectedCategory == title;

    return GestureDetector(
      onTap: () => setState(() => selectedCategory = title),
      child: Container(
        width: 100,
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: selected
              ? const Color(0xFF0C7DAE)
              : (isDarkMode ? const Color(0xFF1E293B) : Colors.white),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? const Color(0xFF0C7DAE)
                : const Color(0xFF0C7DAE).withOpacity(0.5),
          ),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: selected ? Colors.white : const Color(0xFF0C7DAE),
            ),
            const SizedBox(height: 6),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: selected ? Colors.white : const Color(0xFF0C7DAE),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
