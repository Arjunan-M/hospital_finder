import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class RoutingService {
  final String osrmUrl = 'https://router.project-osrm.org/route/v1/driving';

  Future<List<LatLng>> getRoute(LatLng from, LatLng to) async {
    final coordStr = '${from.longitude},${from.latitude};${to.longitude},${to.latitude}';
    final url = Uri.parse('$osrmUrl/$coordStr?overview=full&geometries=geojson');
    final resp = await http.get(url);
    if (resp.statusCode != 200) throw Exception('OSRM error: ${resp.statusCode}');
    final json = jsonDecode(resp.body) as Map<String,dynamic>;
    if ((json['routes'] as List).isEmpty) return [];
    final geom = (json['routes'][0]['geometry'] as Map<String,dynamic>);
    final coords = (geom['coordinates'] as List<dynamic>);
    final points = coords.map((c) {
      final list = c as List<dynamic>;
      return LatLng((list[1] as num).toDouble(), (list[0] as num).toDouble());
    }).toList();
    return points;
  }
}
