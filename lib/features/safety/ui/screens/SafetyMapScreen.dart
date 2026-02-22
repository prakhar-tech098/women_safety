import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart'; //
import 'package:cloud_firestore/cloud_firestore.dart'; //

class SafetyMapScreen extends StatefulWidget {
  @override
  _SafetyMapScreenState createState() => _SafetyMapScreenState();
}

class _SafetyMapScreenState extends State<SafetyMapScreen> {
  GoogleMapController? _mapController;
  String _selectedCity = "Delhi"; //
  Set<Heatmap> _heatmaps = {};

  final Map<String, LatLng> _cityLocations = {
    "Delhi": LatLng(28.6139, 77.2090),
    "Noida": LatLng(28.5355, 77.3910),
    "Ghaziabad": LatLng(28.6692, 77.4538),
    "Greater Noida": LatLng(28.4744, 77.5040),
    "Faridabad": LatLng(28.4089, 77.3178),
  };

  @override
  void initState() {
    super.initState();
    _loadHeatmapData();
  }

  Future<void> _loadHeatmapData() async {

    QuerySnapshot snapshot = await FirebaseFirestore.instance
        .collection('safety_data')
        .get();

    List<WeightedLatLng> points = [];
    for (var doc in snapshot.docs) {
      String cityInDoc = doc['city'].toString().toLowerCase();

      if (cityInDoc.contains(_selectedCity.toLowerCase())) {
        GeoPoint pos = doc['location'];


        points.add(WeightedLatLng(
          LatLng(pos.latitude, pos.longitude), // No 'point:' label
          weight: (doc['weight'] ?? 1.0).toDouble(), // weight name instead of intensity
        ));
      }
    }

    setState(() {
      _heatmaps = {
        Heatmap(
          heatmapId: HeatmapId("safety_layer_${_selectedCity}"),
          data: points, //
          radius: HeatmapRadius.fromPixels(40), //

          gradient: HeatmapGradient(
            [
              HeatmapGradientColor(Colors.green, 0.2),  // Safe
              HeatmapGradientColor(Colors.yellow, 0.5), // Medium
              HeatmapGradientColor(Colors.red, 0.8),    // Danger
            ], // No 'colors:' label
          ),
        )
      };
    });
  }

  void _onCitySelect(String city) {
    setState(() => _selectedCity = city);
    _loadHeatmapData();
    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_cityLocations[city]!, 12), //
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("LiveShield - $_selectedCity Safety")),
      body: Stack(
        children: [
          GoogleMap(
            initialCameraPosition: CameraPosition(target: _cityLocations["Delhi"]!, zoom: 11),
            heatmaps: _heatmaps,
            onMapCreated: (c) => _mapController = c,
          ),
          Positioned(
            top: 20,
            left: 10,
            right: 10,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _cityLocations.keys.map((city) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: ChoiceChip(
                      label: Text(city),
                      selected: _selectedCity == city,
                      onSelected: (val) => _onCitySelect(city),
                      selectedColor: Colors.redAccent,
                      labelStyle: TextStyle(color: _selectedCity == city ? Colors.white : Colors.black),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}