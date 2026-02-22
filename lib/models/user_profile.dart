class UserProfile {
  String uid;
  String name;
  DateTime dob;
  int age;
  double bp;
  double sugar;
  List<String> conditions;

  UserProfile({
    required this.uid,
    required this.name,
    required this.dob,
    required this.age,
    required this.bp,
    required this.sugar,
    required this.conditions,
  });

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'name': name,
    'dob': dob.toIso8601String(),
    'age': age,
    'bp': bp,
    'sugar': sugar,
    'conditions': conditions,
  };

  static UserProfile fromJson(Map<String, dynamic> json) => UserProfile(
    uid: json['uid'],
    name: json['name'],
    dob: DateTime.parse(json['dob']),
    age: json['age'],
    bp: (json['bp'] ?? 0).toDouble(),
    sugar: (json['sugar'] ?? 0).toDouble(),
    conditions: List<String>.from(json['conditions'] ?? []),
  );
}
