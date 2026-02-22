import 'package:latlong2/latlong.dart';

class Hospital {
  String id;
  String name;
  LatLng location;
  String phone;
  String doctor;
  String specialties;
  String openingHours;
  String osmType;

  Hospital({
    required this.id,
    required this.name,
    required this.location,
    this.phone = '',
    this.doctor = '',
    this.specialties = '',
    this.openingHours = '',
    this.osmType = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'lat': location.latitude,
    'lng': location.longitude,
    'phone': phone,
    'doctor': doctor,
    'specialties': specialties,
    'openingHours': openingHours,
    'osmType': osmType,
  };

  static Hospital fromJson(Map<String, dynamic> json) => Hospital(
    id: json['id'] ?? '',
    name: json['name'] ?? '',
    location: LatLng((json['lat'] ?? 0).toDouble(), (json['lng'] ?? 0).toDouble()),
    phone: json['phone'] ?? '',
    doctor: json['doctor'] ?? '',
    specialties: json['specialties'] ?? '',
    openingHours: json['openingHours'] ?? '',
    osmType: json['osmType'] ?? '',
  );
}
