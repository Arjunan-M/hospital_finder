import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/hospital.dart';

class OSMService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String overpassUrl = 'https://overpass-api.de/api/interpreter';

  Future<List<Hospital>> fetchHospitalsFromOSM(double lat, double lng, {int radiusInMeters = 5000, bool fetchPharmacies = false}) async {
    final amenities = ['hospital'];
    if (fetchPharmacies) amenities.add('pharmacy');

    final clauses = amenities.map((a) =>
    'node[amenity=\"${a}\"](around:$radiusInMeters,$lat,$lng);way[amenity=\"${a}\"](around:$radiusInMeters,$lat,$lng);relation[amenity=\"${a}\"](around:$radiusInMeters,$lat,$lng);'
    ).join('\\n');

    final q = '[out:json][timeout:25];(\\n$clauses\\n);out center;out body;';

    final resp = await http.post(Uri.parse(overpassUrl), body: {'data': q});
    if (resp.statusCode != 200) throw Exception('Overpass error: ${resp.statusCode}');
    final jsonBody = jsonDecode(resp.body) as Map<String, dynamic>;
    final elements = (jsonBody['elements'] as List<dynamic>?) ?? [];
    final List<Hospital> hospitals = [];

    for (final el in elements) {
      final Map<String,dynamic> e = Map<String,dynamic>.from(el);
      final tags = Map<String,dynamic>.from(e['tags'] ?? {});
      final name = (tags['name'] ?? 'Unnamed') as String;
      double latEl;
      double lonEl;
      if (e.containsKey('lat') && e.containsKey('lon')) {
        latEl = (e['lat'] as num).toDouble();
        lonEl = (e['lon'] as num).toDouble();
      } else if (e.containsKey('center')) {
        final center = Map<String,dynamic>.from(e['center']);
        latEl = (center['lat'] as num).toDouble();
        lonEl = (center['lon'] as num).toDouble();
      } else continue;

      final phone = tags['phone'] ?? tags['contact:phone'] ?? '';
      final specialties = tags['speciality'] ?? tags['specialties'] ?? '';
      final opening = tags['opening_hours'] ?? '';
      final id = '${e['type']}/${e['id']}';
      final hosp = Hospital(
        id: id,
        name: name,
        location: LatLng(latEl, lonEl),
        phone: phone,
        specialties: specialties,
        openingHours: opening,
        osmType: e['type'] ?? '',
      );
      hospitals.add(hosp);
    }
    return hospitals;
  }

  Future<void> populateFirestore(List<Hospital> hospitals) async {
    final batch = _db.batch();
    for (final h in hospitals) {
      final ref = _db.collection('hospitals').doc(h.id);
      batch.set(ref, h.toJson(), SetOptions(merge: true));
    }
    await batch.commit();
  }

  Future<int> fetchAndPopulate(double lat, double lng, {int radiusInMeters = 5000, bool fetchPharmacies = false}) async {
    final list = await fetchHospitalsFromOSM(lat, lng, radiusInMeters: radiusInMeters, fetchPharmacies: fetchPharmacies);
    if (list.isNotEmpty) await populateFirestore(list);
    return list.length;
  }
}
