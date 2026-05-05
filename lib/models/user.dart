class User {
  final int? id;
  final String? name;
  final String? email;
  final String? telephone;
  final String? ville;
  final String? quartier;
  final String? provider;
  final String? providerId;
  final String? providerToken;
  final bool status;
  final bool? createdByMechanic;
  final int? mechanicId;

  User({
    required this.id,
    this.name,
    this.email,
    this.telephone,
    this.ville,
    this.quartier,
    this.provider,
    this.providerId,
    this.providerToken,
    required this.status,
    this.createdByMechanic,
    this.mechanicId,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'] as int?,
      name: json['name'] as String?,
      email: json['email'] as String?,
      telephone: json['telephone'] as String?,
      ville: json['ville'] as String?,
      quartier: json['quartier'],
      provider: json['provider'],
      providerId: json['provider_id'],
      providerToken: json['provider_token'],
      status: json['status'] is bool ? json['status'] : json['status'] == 1,
      createdByMechanic: json['created_by_mechanic'] is bool
          ? json['created_by_mechanic']
          : json['created_by_mechanic'] == 1,
      mechanicId: json['mechanic_id'],
    );
  }
}
