class Voiture {
  final String id;
  final String name;
  final String model;
  final bool isExpired;

  Voiture({
    required this.id,
    required this.name,
    required this.model,
    required this.isExpired,
  });

  factory Voiture.fromJson(Map<String, dynamic> json) {
    return Voiture(
      id: json['id'] as String,
      name: json['name'] as String,
      model: json['model'] as String,
      isExpired: json['isExpired'] as bool,
    );
  }
}
