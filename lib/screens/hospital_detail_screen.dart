import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/hospital.dart';
import '../services/routing_service.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map/plugin_api.dart';

class HospitalDetailScreen extends StatefulWidget {
  final Hospital hospital;
  final LatLng userLocation;
  const HospitalDetailScreen({super.key, required this.hospital, required this.userLocation});

  @override
  State<HospitalDetailScreen> createState() => _HospitalDetailScreenState();
}

class _HospitalDetailScreenState extends State<HospitalDetailScreen> {
  List<LatLng> _routePoints = [];
  bool _loadingRoute = false;

  @override
  Widget build(BuildContext context) {
    final d = Distance();
    final dist = d.as(LengthUnit.Kilometer, widget.userLocation, widget.hospital.location).toStringAsFixed(2);
    return Scaffold(
      appBar: AppBar(title: Text(widget.hospital.name)),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(16.0), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(widget.hospital.name, style: const TextStyle(fontSize:20,fontWeight: FontWeight.bold)),
          Text('Phone: ${widget.hospital.phone}'),
          Text('Specialties: ${widget.hospital.specialties}'),
          Text('Opening: ${widget.hospital.openingHours}'),
          Text('Distance: $dist km'),
          const SizedBox(height:12),
          Row(children: [
            ElevatedButton.icon(onPressed: _openExternalDirections, icon: const Icon(Icons.directions), label: const Text('Open in Maps')),
            const SizedBox(width:12),
            ElevatedButton.icon(onPressed: _drawRoute, icon: const Icon(Icons.map), label: const Text('Show Route')),
          ]),
        ])),
        if (_loadingRoute) const CircularProgressIndicator(),
        if (_routePoints.isNotEmpty) Expanded(child: FlutterMap(options: MapOptions(center: widget.userLocation, zoom: 13), children: [
          TileLayer(urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', subdomains: const ['a','b','c']),
          PolylineLayer(polylines: [Polyline(points: _routePoints, strokeWidth: 4.0)]),
          MarkerLayer(markers: [
            Marker(point: widget.userLocation, width: 36, height: 36, builder: (ctx) => const Icon(Icons.my_location, color: Colors.blue)),
            Marker(point: widget.hospital.location, width: 36, height: 36, builder: (ctx) => const Icon(Icons.local_hospital, color: Colors.red)),
          ])
        ]))
      ]),
    );
  }

  Future<void> _openExternalDirections() async {
    final origin = '${widget.userLocation.latitude},${widget.userLocation.longitude}';
    final dest = '${widget.hospital.location.latitude},${widget.hospital.location.longitude}';
    final url = Uri.parse('https://www.google.com/maps/dir/?api=1&origin=$origin&destination=$dest&travelmode=driving');
    if (await canLaunchUrl(url)) await launchUrl(url);
  }

  Future<void> _drawRoute() async {
    setState(()=>_loadingRoute=true);
    try {
      final rs = RoutingService();
      final pts = await rs.getRoute(widget.userLocation, widget.hospital.location);
      setState(()=>_routePoints = pts);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Routing error: $e')));
    }
    setState(()=>_loadingRoute=false);
  }
}
