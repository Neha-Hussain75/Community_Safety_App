import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import 'package:flutter_map/flutter_map.dart';

class IncidentDetailsScreen extends StatelessWidget {
  final DocumentSnapshot doc;

  const IncidentDetailsScreen({super.key, required this.doc});

  Color _severityColor(String s) {
    if (s == 'High') return Colors.red;
    if (s == 'Medium') return Colors.orange;
    return Colors.green;
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    final String? imageBase64 = doc['image_base64'];

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF5F7FA),
      appBar: AppBar(
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : const Color(0xFF0C7DAE),
        foregroundColor: Colors.white,
        title: const Text('Incident Details'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Text(
              doc['title'],
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 10),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Category:',
                  style: TextStyle(
                    fontSize: 15,
                    color: isDarkMode ? Colors.grey[300] : Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                _chip(
                  doc['category'],
                  isDarkMode ? Colors.blue[900]! : Colors.blue.shade100,
                  textColor: isDarkMode ? Colors.blue[200]! : Colors.blue.shade800,
                ),
                const SizedBox(height: 18),
                Text(
                  'Severity:',
                  style: TextStyle(
                    fontSize: 15,
                    color: isDarkMode ? Colors.grey[300] : Colors.black54,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 6),
                _chip(
                  doc['severity'],
                  isDarkMode
                      ? _severityColor(doc['severity']).withOpacity(0.3)
                      : _severityColor(doc['severity']).withOpacity(0.15),
                  textColor: _severityColor(doc['severity']),
                ),
              ],
            ),

            const SizedBox(height: 16),

            Text(
              doc['description'],
              style: TextStyle(
                fontSize: 15,
                color: isDarkMode ? Colors.grey[200] : Colors.black87,
              ),
            ),

            const SizedBox(height: 16),

            if (imageBase64 != null)
              GestureDetector(
                onTap: () {
                  showDialog(
                    context: context,
                    barrierColor: Colors.black.withOpacity(0.9),
                    builder: (_) => Dialog(
                      backgroundColor: Colors.transparent,
                      insetPadding: EdgeInsets.zero,
                      child: Stack(
                        children: [
                          Center(
                            child: InteractiveViewer(
                              child: Image.memory(
                                base64Decode(imageBase64),
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 40,
                            right: 20,
                            child: IconButton(
                              icon: const Icon(Icons.close, color: Colors.white, size: 30),
                              onPressed: () => Navigator.pop(context),
                            ),
                          )
                        ],
                      ),
                    ),
                  );
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.memory(
                    base64Decode(imageBase64),
                    height: 180,
                    width: double.infinity,
                    fit: BoxFit.cover,
                  ),
                ),
              ),


            const SizedBox(height: 20),

            Text(
              'Location',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
            const SizedBox(height: 8),

            Container(
              height: 200,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
                  width: 1,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(15),
                child: FlutterMap(
                  options: MapOptions(
                    initialCenter: LatLng(
                      doc['latitude'],
                      doc['longitude'],
                    ),
                    initialZoom: 14,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                      'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.smart.community',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: LatLng(
                            doc['latitude'],
                            doc['longitude'],
                          ),
                          width: 40,
                          height: 40,
                          child: const Icon(
                            Icons.location_on,
                            size: 36,
                            color: Colors.red,
                          ),
                        )
                      ],
                    )
                  ],
                ),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Reported ${timeAgo(doc['time'])}',
              style: TextStyle(
                color: isDarkMode ? Colors.grey[400] : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String text, Color bgColor, {Color textColor = Colors.black}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }


  static String timeAgo(Timestamp timestamp) {
    final diff = DateTime.now().difference(timestamp.toDate());
    if (diff.inMinutes < 60) return '${diff.inMinutes} min ago';
    if (diff.inHours < 24) return '${diff.inHours} hours ago';
    return '${diff.inDays} days ago';
  }
}