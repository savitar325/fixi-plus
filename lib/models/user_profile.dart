class UserProfile {
  final String name;
  final String email;
  final String telephone;
  final String ville;
  final String quartier;

  UserProfile({
    required this.name,
    required this.email,
    required this.telephone,
    required this.ville,
    required this.quartier,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name'] as String,
      email: json['email'] as String,
      telephone: json['telephone'] as String,
      ville: json['ville'] as String,
      quartier: json['quartier'] as String,
    );
  }
}
