import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import '../models/hospital.dart';
import '../models/user_profile.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> saveUserProfile(UserProfile profile) async {
    await _db.collection('users').doc(profile.uid).set(profile.toJson());
  }

  Future<UserProfile?> getUserProfile(String uid) async {
    final snap = await _db.collection('users').doc(uid).get();
    if (!snap.exists) return null;
    return UserProfile.fromJson(snap.data()!);
  }

  Future<void> saveSearchHistory(String uid, Map<String, dynamic> entry) async {
    await _db.collection('users').doc(uid).collection('searchHistory').add(entry);
  }

  Future<List<Hospital>> getAllHospitals() async {
    final snap = await _db.collection('hospitals').get();
    return snap.docs.map((d) => Hospital.fromJson(d.data())).toList();
  }

  Future<List<Hospital>> getHospitalsNear(LatLng center, double radiusKm) async {
    final all = await getAllHospitals();
    final d = Distance();
    return all.where((h) => d.as(LengthUnit.Kilometer, center, h.location) <= radiusKm).toList();
  }
}
