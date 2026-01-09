import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:geolocator/geolocator.dart';
import 'incidentsdetail.dart';

class SafetyMapScreen extends StatefulWidget {
  const SafetyMapScreen({super.key});

  @override
  State<SafetyMapScreen> createState() => _SafetyMapScreenState();
}

class _SafetyMapScreenState extends State<SafetyMapScreen> {
  final Color primaryBlue = const Color(0xFF0C7DAE);

  String category = 'Category';
  String severity = 'All';

  LatLng center = const LatLng(33.5651, 73.0169);
  final MapController mapController = MapController();

  @override
  void initState() {
    super.initState();
    _getCurrentLocation();
  }

  Future<void> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location service is off')),
        );
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Location permission denied')),
        );
        return;
      }

      if (permission == LocationPermission.deniedForever) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Enable location permission from settings'),
          ),
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      final newCenter = LatLng(position.latitude, position.longitude);

      setState(() {
        center = newCenter;
      });

      mapController.move(newCenter, 14);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to get current location')),
      );
    }
  }


  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDarkMode ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : const Color(0xFF0C7DAE),
        foregroundColor: Colors.white,
        title: const Text(
          'Safety Map',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              setState(() {
              });
              _getCurrentLocation();
            },
          ),
        ],
      ),
      body: Column(
        children: [
          SizedBox(height: 10,),
          _filters(isDarkMode),
          Expanded(child: _map()),
          _legend(isDarkMode),
        ],
      ),
    );
  }

  Widget _filters(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: [
          Expanded(
            child: _dropdown(
              category,
              ['Category', 'Theft', 'Accident', 'Fire', 'Other'],
                  (v) => setState(() => category = v),
              isDarkMode,
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _dropdown(
              severity,
              ['All', 'Low', 'Medium', 'High'],
                  (v) => setState(() => severity = v),
              isDarkMode,
            ),
          ),
        ],
      ),
    );
  }

  Widget _dropdown(String value, List<String> items, Function(String) onChanged, bool isDarkMode) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: isDarkMode ? const Color(0xFF334155) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDarkMode ? Colors.grey[700]! : Colors.grey[300]!,
        ),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          dropdownColor: isDarkMode ? const Color(0xFF1E293B) : Colors.white,
          icon: Icon(Icons.arrow_drop_down, color: isDarkMode ? Colors.white : Colors.black),
          items: items
              .map((e) => DropdownMenuItem(
            value: e,
            child: Text(
              e,
              style: TextStyle(
                color: isDarkMode ? Colors.white : Colors.black,
              ),
            ),
          ))
              .toList(),
          onChanged: (v) {
            if (v != null) onChanged(v);
          },
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _map() {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance.collection('incidents').snapshots(),
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            final filteredDocs = snapshot.data!.docs.where((doc) {
              if (category != 'Category' && doc['category'] != category) {
                return false;
              }
              if (severity != 'All' && doc['severity'] != severity) {
                return false;
              }
              return true;
            }).toList();

            final markers = filteredDocs.map((doc) {
              return Marker(
                point: LatLng(doc['latitude'], doc['longitude']),
                width: 44,
                height: 44,
                child: GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => IncidentDetailsScreen(doc: doc),
                      ),
                    );
                  },
                  child: Icon(
                    Icons.location_on,
                    size: 36,
                    color: _markerColor(doc['severity']),
                  ),
                ),
              );
            }).toList();

            if (filteredDocs.isNotEmpty) {
              final bounds = LatLngBounds.fromPoints(
                filteredDocs
                    .map((doc) => LatLng(doc['latitude'], doc['longitude']))
                    .toList(),
              );

              WidgetsBinding.instance.addPostFrameCallback((_) {
                mapController.fitBounds(
                  bounds,
                  options: FitBoundsOptions(padding: const EdgeInsets.all(50)),
                );
              });
            }

            return Stack(
              children: [
                FlutterMap(
                  mapController: mapController,
                  options: MapOptions(
                    center: center,
                    zoom: 13,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    ),
                    MarkerLayer(markers: markers),
                  ],
                ),
                Positioned(
                  top: 12,
                  right: 12,
                  child: _countBadge(filteredDocs.length),
                ),
              ],
            );
          },
        ),
      ),
    );
  }


  Widget _countBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: primaryBlue,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        '$count incidents',
        style: const TextStyle(color: Colors.white),
      ),
    );
  }

  Widget _legend(bool isDarkMode) {
    return Padding(
      padding: const EdgeInsets.all(8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _legendItem('Low', Colors.green, isDarkMode),
          _legendItem('Medium', Colors.orange, isDarkMode),
          _legendItem('High', Colors.red, isDarkMode),
        ],
      ),
    );
  }

  Widget _legendItem(String text, Color color, bool isDarkMode) {
    return Row(
      children: [
        Icon(Icons.location_on, color: color),
        const SizedBox(width: 4),
        Text(
          text,
          style: TextStyle(
            color: isDarkMode ? Colors.white : Colors.black,
          ),
        ),
      ],
    );
  }

  Color _markerColor(String severity) {
    if (severity == 'High') return Colors.red;
    if (severity == 'Medium') return Colors.orange;
    return Colors.green;
  }
}