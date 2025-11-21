import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlong;
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'catatan_model.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(home: const MapScreen());
  }
}

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});
  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  final List<CatatanModel> _savedNotes = [];
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _loadData(); //ditambahkan untuk load data saat aplikasi dibuka
  }

  //ditambahkan simpan data
  Future<void> _saveData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();

    List<String> encoded = _savedNotes.map((n) {
      return jsonEncode({
        "lat": n.position.latitude,
        "lng": n.position.longitude,
        "note": n.note,
        "address": n.address,
      });
    }).toList();
    prefs.setStringList('Catatan', encoded);
  }

  Future<void> _loadData() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    List<String>? loaded = prefs.getStringList('Catatan');

    if (loaded == null) return;

    setState(() {
      _savedNotes.clear();
      for (String item in loaded) {
        Map<String, dynamic> data = jsonDecode(item);
        _savedNotes.add(
          CatatanModel(
            position: latlong.LatLng(data["lat"], data["lng"]),
            note: data["note"],
            address: data["address"],
          ),
        );
      }
    });
  }
  // Fungsi untuk mendapatkan lokasi saat ini
  Future<void> _findMyLocation() async {
    // Cek layanan dan ijin GPS 
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    // Ambil posisi 
    Position position = await Geolocator.getCurrentPosition();

    _mapController.move(
      latlong.LatLng(position.latitude, position.longitude), 
      15.0
    );
  }
  // Fungsi menangani long press pada peta
  void _handleLongPress(TapPosition _, latlong.LatLng point) async {
    // Reverse Geocoding (Koordinat -> alamat)
    List<Placemark> placemarks = await placemarkFromCoordinates(
      point.latitude, point.longitude
    );
    String address = placemarks.first.street ?? "Alamat tidak dikenal";

    String? kategori = await showDialog(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: Text("Pilih Kategori"),
          children: [
            SimpleDialogOption(
              child: Text("Rumah"),
              onPressed: () => Navigator.pop(context, "Rumah"),
            ),
            SimpleDialogOption(
              child: Text("Toko"),
              onPressed: () => Navigator.pop(context, "Toko"),
            ),
            SimpleDialogOption(
              child: Text("Kantor"),
              onPressed: () => Navigator.pop(context, "Kantor"),
            ),
          ]
        );
      }
    );
    if (kategori == null) return;

    setState((){
      _savedNotes.add(CatatanModel(
        position: point,
        note: kategori,
        address: address
      ));
    });
    _saveData(); // Simpan data setelah menambah catatan baru
  }

  //menentukan ikon berdasarkan kategori
  IconData _getIcon(String note) {
    if (note == "Rumah") return Icons.home;
    if (note == "Toko") return Icons.store; 
    if (note == "Kantor") return Icons.apartment;
    return Icons.location_on;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Geo-Catatan")),
      body: FlutterMap(
        mapController: _mapController,
        options: MapOptions(
          initialCenter: const latlong.LatLng(-6.2, 106.8),
          initialZoom: 13.0,
          onLongPress: _handleLongPress,
        ),
        children: [
          TileLayer(
            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          ),
          MarkerLayer(
            markers: _savedNotes.map((n) {
              return Marker(
                point: n.position,
                child: GestureDetector(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: Text("Hapus Marker?"),
                          content: Text("${n.address}\nKategori: ${n.note}"),
                          actions: [
                            TextButton(
                              child: Text("Hapus", style: TextStyle(color: Colors.red)),
                              onPressed: () {
                                setState(() {
                                  _savedNotes.remove(n);
                                });
                                _saveData(); // Simpan data setelah menghapus catatan
                                Navigator.pop(context);
                              },
                            ),
                          ],
                        );
                      },
                    );
                  },
                  child: Icon(
                    _getIcon(n.note),
                    color: Colors.deepPurple,
                    size: 35.0,
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _findMyLocation,
        child: const Icon(Icons.my_location),
      ),
    );
  }
}

