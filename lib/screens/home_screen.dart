import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';
import '../services/location_service.dart';
import '../services/firestore_service.dart';
import '../services/osm_service.dart';
import '../models/hospital.dart';
import 'hospital_detail_screen.dart';
import '../widgets/hospital_card.dart';
import 'package:firebase_auth/firebase_auth.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  LatLng? _currentLatLng;
  List<Hospital> _hospitals = [];
  bool _loading = false;
  String _searchText = '';
  double _filterDistanceKm = 10.0;
  String _filterSpecialty = '';
  bool _filterPharmacy = false;

  final _searchController = TextEditingController();

  @override
  void initState(){
    super.initState();
    _initLocationAndFetch();
  }

  Future<void> _initLocationAndFetch() async {
    setState(()=>_loading=true);
    try {
      final locSvc = Provider.of<LocationService>(context, listen:false);
      final pos = await locSvc.getCurrentPosition();
      _currentLatLng = LatLng(pos.latitude, pos.longitude);
      final osm = Provider.of<OSMService>(context, listen:false);
      // ask server to fetch & populate Firestore via Cloud Function or local OSM service
      await osm.fetchAndPopulate(_currentLatLng!.latitude, _currentLatLng!.longitude, radiusInMeters: 5000, fetchPharmacies: _filterPharmacy);
      final fs = Provider.of<FirestoreService>(context, listen:false);
      final list = await fs.getHospitalsNear(_currentLatLng!, _filterDistanceKm);
      setState(()=>_hospitals=list);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
    }
    setState(()=>_loading=false);
  }

  Future<void> _applyFilters() async {
    setState(()=>_loading=true);
    final fs = Provider.of<FirestoreService>(context, listen:false);
    final list = await fs.getHospitalsNear(_currentLatLng ?? LatLng(0,0), _filterDistanceKm);
    var filtered = list;
    if (_filterSpecialty.isNotEmpty) {
      filtered = filtered.where((h) => h.specialties.toLowerCase().contains(_filterSpecialty.toLowerCase())).toList();
    }
    if (_searchText.isNotEmpty) {
      filtered = filtered.where((h) => h.name.toLowerCase().contains(_searchText.toLowerCase())).toList();
    }
    setState(()=>_hospitals=filtered);
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      final fsSvc = Provider.of<FirestoreService>(context, listen:false);
      await fsSvc.saveSearchHistory(uid, {
        'query': _searchText,
        'filterSpecialty': _filterSpecialty,
        'distanceKm': _filterDistanceKm,
        'isPharmacy': _filterPharmacy,
        'timestamp': FieldValue.serverTimestamp(),
      });
    }
    setState(()=>_loading=false);
  }

  void _openFilterSheet() {
    showModalBottomSheet(context: context, builder: (_) {
      double tempDist = _filterDistanceKm;
      final specCtl = TextEditingController(text: _filterSpecialty);
      bool tempPharm = _filterPharmacy;
      return StatefulBuilder(builder: (context, setState) {
        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text('Filters', style: TextStyle(fontSize:18,fontWeight: FontWeight.bold)),
            Row(children: [
              const Text('Distance (km): '),
              Expanded(child: Slider(value: tempDist, min:1, max:50, divisions:49, onChanged: (v)=>setState(()=>tempDist=v))),
              Text(tempDist.toStringAsFixed(0))
            ]),
            TextField(controller: specCtl, decoration: const InputDecoration(labelText:'Specialty (cardiology)')),
            Row(children: [const Text('Pharmacy'), Switch(value: tempPharm, onChanged: (v)=>setState(()=>tempPharm=v))]),
            ElevatedButton(onPressed: (){
              _filterDistanceKm = tempDist;
              _filterSpecialty = specCtl.text.trim();
              _filterPharmacy = tempPharm;
              Navigator.pop(context);
              _applyFilters();
            }, child: const Text('Apply'))
          ]),
        );
      });
    });
  }

  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(title: const Text('Hospital Finder'), actions: [
        IconButton(icon: const Icon(Icons.refresh), onPressed: _initLocationAndFetch),
      ]),
      body: Column(children: [
        Padding(padding: const EdgeInsets.all(8.0), child: Row(children: [
          Expanded(child: TextField(controller: _searchController, decoration: const InputDecoration(prefixIcon: Icon(Icons.search), hintText: 'Search name'), onChanged: (v)=>_searchText=v, onSubmitted: (v)=>_applyFilters())),
          IconButton(icon: const Icon(Icons.filter_list), onPressed: _openFilterSheet),
        ])),
        Expanded(child: Stack(children: [
          if (_currentLatLng != null)
            FlutterMap(options: MapOptions(center: _currentLatLng!, zoom: 13), children: [
              TileLayer(urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', subdomains: const ['a','b','c']),
              MarkerLayer(markers: [
                Marker(point: _currentLatLng!, width: 40, height: 40, builder: (ctx)=> const Icon(Icons.my_location, color: Colors.blue)),
                ..._hospitals.map((h)=> Marker(point: h.location, width: 36, height: 36, builder: (ctx)=> GestureDetector(onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> HospitalDetailScreen(hospital: h, userLocation: _currentLatLng!))), child: const Icon(Icons.local_hospital, color: Colors.red))))
              ])
            ])
          else
            const Center(child: Text('Getting location...')),
          if (_loading) const Align(alignment: Alignment.center, child: CircularProgressIndicator()),
        ])),
        SizedBox(height: 160, child: ListView.builder(scrollDirection: Axis.horizontal, itemCount: _hospitals.length, itemBuilder: (_, i){
          final h = _hospitals[i];
          return SizedBox(width: 240, child: HospitalCard(hospital: h, onTap: ()=> Navigator.push(context, MaterialPageRoute(builder: (_)=> HospitalDetailScreen(hospital: h, userLocation: _currentLatLng!)))));
        }))
      ]),
    );
  }
}
