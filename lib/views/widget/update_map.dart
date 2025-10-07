import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

void showMapDialog(BuildContext context) {
  LatLng selectedLocation =
      const LatLng(-0.9471, 100.4172); // default pin (misal Padang)

  showDialog(
    context: context,
    builder: (context) {
      return Dialog(
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: SizedBox(
          height: 400,
          width: double.infinity,
          child: Column(
            children: [
              Expanded(
                child: FlutterMap(
                  options: MapOptions(
                    // ignore: deprecated_member_use
                    center: selectedLocation,
                    // ignore: deprecated_member_use
                    zoom: 15.0,
                    onTap: (tapPosition, point) {
                      // update lokasi yang dipilih
                      selectedLocation = point;
                    },
                  ),
                  children: [
                    TileLayer(
                      urlTemplate:
                          "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                      subdomains: const ['a', 'b', 'c'],
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          width: 60.0,
                          height: 60.0,
                          point: selectedLocation,
                          child: const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 40,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context, selectedLocation);
                    // di sini kamu bisa kirim selectedLocation ke BLoC / Controller
                  },
                  child: const Text('Pilih Lokasi Ini'),
                ),
              )
            ],
          ),
        ),
      );
    },
  );
}
