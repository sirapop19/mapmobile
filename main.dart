import 'package:geolocator/geolocator.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

void main() {
  runApp(const MyApp());
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  @override
  void initState() {
    super.initState();
    _startRealtimeLocation();
  }

  void _startRealtimeLocation() async {
    await _getCurrentLocation();
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 3));
      await _getCurrentLocation(realtime: true);
      return mounted;
    });
  }

  LatLng? _currentLocation = const LatLng(16.2462386, 103.249818);
  Future<void> _getCurrentLocation({bool realtime = false}) async {
    // ใช้ค่าคงที่เป็นตำแหน่งตัวเอง
    setState(() {
      _currentLocation = const LatLng(16.2462386, 103.249818);
      _markers.removeWhere((m) => m.markerId.value == 'current');
      _markers.add(
        Marker(
          markerId: const MarkerId('current'),
          position: _currentLocation!,
          infoWindow: const InfoWindow(title: 'ตำแหน่งของคุณ'),
          icon: BitmapDescriptor.defaultMarkerWithHue(
            BitmapDescriptor.hueAzure,
          ),
        ),
      );
    });
    if (!realtime) {
      mapController.animateCamera(CameraUpdate.newLatLng(_currentLocation!));
    }
  }

  late GoogleMapController mapController;

  final TextEditingController _latController = TextEditingController();
  final TextEditingController _lngController = TextEditingController();

  final Set<Marker> _markers = {};

  void _searchLatLng() {
    final lat = double.tryParse(_latController.text);
    final lng = double.tryParse(_lngController.text);
    if (lat != null && lng != null) {
      final LatLng position = LatLng(lat, lng);
      setState(() {
        // ลบเฉพาะ marker 'searched' เดิม
        _markers.removeWhere((m) => m.markerId.value == 'searched');
        _markers.add(
          Marker(
            markerId: const MarkerId('searched'),
            position: position,
            infoWindow: InfoWindow(
              title: 'Searched Location',
              snippet: 'Lat: ${position.latitude}, Lng: ${position.longitude}',
            ),
          ),
        );
      });
      mapController.animateCamera(CameraUpdate.newLatLng(position));
    }
  }

  void _onMapCreated(GoogleMapController controller) {
    mapController = controller;
    if (_currentLocation != null) {
      mapController.animateCamera(CameraUpdate.newLatLng(_currentLocation!));
    }
  }

  void _onTap(LatLng position) {
    setState(() {
      _markers.removeWhere((m) => m.markerId.value == 'tap');
      _markers.add(
        Marker(
          markerId: const MarkerId('tap'),
          position: position,
          infoWindow: InfoWindow(
            title: 'Marked by Tap',
            snippet: 'Lat: ${position.latitude}, Lng: ${position.longitude}',
          ),
        ),
      );
      _latController.text = position.latitude.toString();
      _lngController.text = position.longitude.toString();
    });
    mapController.animateCamera(CameraUpdate.newLatLng(position));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('GooGoo Map'), centerTitle: true),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _latController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Lat',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: _lngController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: 'Lng',
                          isDense: true,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.all(Radius.circular(8)),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            minimumSize: const Size(0, 38),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: _searchLatLng,
                          child: const Text(
                            'ค้นหา',
                            style: TextStyle(fontSize: 15),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            minimumSize: const Size(0, 38),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          onPressed: () async {
                            await _getCurrentLocation();
                            if (_currentLocation != null) {
                              mapController.animateCamera(
                                CameraUpdate.newLatLng(_currentLocation!),
                              );
                              setState(() {
                                _markers.removeWhere(
                                  (m) => m.markerId.value == 'current',
                                );
                                _markers.add(
                                  Marker(
                                    markerId: const MarkerId('current'),
                                    position: _currentLocation!,
                                    infoWindow: const InfoWindow(
                                      title: 'ตำแหน่งของคุณ',
                                    ),
                                    icon: BitmapDescriptor.defaultMarkerWithHue(
                                      BitmapDescriptor.hueAzure,
                                    ),
                                  ),
                                );
                              });
                            }
                          },
                          child: const Icon(Icons.my_location, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SizedBox(
                        height: 38,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(horizontal: 0),
                            minimumSize: const Size(0, 38),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            backgroundColor: Colors.redAccent,
                          ),
                          onPressed: () {
                            setState(() {
                              _markers.clear();
                              _latController.clear();
                              _lngController.clear();
                            });
                          },
                          child: const Icon(Icons.clear, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 8,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: GoogleMap(
                onMapCreated: _onMapCreated,
                initialCameraPosition: CameraPosition(
                  target: _currentLocation ?? const LatLng(13.7563, 100.5018),
                  zoom: 15.0,
                ),
                markers: _markers,
                onTap: _onTap,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MapMobile',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: const Color(0xFFF5F6FA),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4B3EFF),
          elevation: 4,
          titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        inputDecorationTheme: const InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
        ),
        elevatedButtonTheme: const ElevatedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: WidgetStatePropertyAll(Color(0xFF3F2DA5)),
            foregroundColor: WidgetStatePropertyAll(Color(0xFFE0D7FF)),
            padding: WidgetStatePropertyAll(
              EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            ),
            shape: WidgetStatePropertyAll(
              RoundedRectangleBorder(
                borderRadius: BorderRadius.all(Radius.circular(12)),
              ),
            ),
            elevation: WidgetStatePropertyAll(3),
          ),
        ),
      ),
      home: const MapScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}
