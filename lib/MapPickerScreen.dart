import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

class MapPickerScreen extends StatefulWidget {
  const MapPickerScreen({super.key});

  @override
  State<MapPickerScreen> createState() => _MapPickerScreenState();
}

class _MapPickerScreenState extends State<MapPickerScreen> {
  LatLng selected = LatLng(33.5651, 73.0169);

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        foregroundColor: Colors.white,
        backgroundColor: Theme.of(context).brightness == Brightness.dark
            ? const Color(0xFF1E293B)
            : const Color(0xFF0C7DAE),
        title: const Text(
          'Pick Location',
          style: TextStyle(color: Colors.white),
        ),
      ),
      backgroundColor: isDarkMode ? const Color(0xFF0F172A) : Colors.white,
      body: FlutterMap(
        options: MapOptions(
          initialCenter: selected,
          initialZoom: 12,
          onTap: (tapPos, latlng) {
            setState(() => selected = latlng);
          },
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            userAgentPackageName: 'com.smart.community',
          ),
          MarkerLayer(
            markers: [
              Marker(
                point: selected,
                width: 40,
                height: 40,
                child: const Icon(
                  Icons.location_on,
                  size: 38,
                  color: Color(0xFFE33131),
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0C7DAE),
        onPressed: () {
          Navigator.pop(context, selected);
        },
        label: const Text('Confirm',style: TextStyle(color:Colors.white),),
        icon: const Icon(Icons.check,color: Colors.white,),
      ),
    );
  }
}