class DriverPaper {
  final String id;
  final String name;
  final DateTime? startDate;
  final DateTime expiryDate;
  final String? imageUrl;
  final String? notes;
  final bool isExpired;

  DriverPaper({
    required this.id,
    required this.name,
    this.startDate,
    required this.expiryDate,
    this.imageUrl,
    this.notes,
    required this.isExpired,
  });

  factory DriverPaper.fromJson(Map<String, dynamic> json) {
    DateTime? startDate;
    DateTime expiryDate;

    try {
      if (json['date_debut'] != null) {
        startDate = DateTime.parse(json['date_debut']);
      }
      expiryDate = DateTime.parse(json['date_fin'] ??
          DateTime.now().add(const Duration(days: 365)).toIso8601String());
    } catch (e) {
      print('Error parsing dates: $e');
      expiryDate = DateTime.now().add(const Duration(days: 365));
    }

    return DriverPaper(
      id: json['id']?.toString() ?? '',
      name: json['type'] ?? 'Document sans nom',
      startDate: startDate,
      expiryDate: expiryDate,
      imageUrl: json['document_url'],
      notes: json['notes'],
      isExpired: expiryDate.isBefore(DateTime.now()),
    );
  }

  // Add a copyWith method for easy cloning with modifications
  DriverPaper copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? expiryDate,
    String? imageUrl,
    String? notes,
    bool? isExpired,
  }) {
    return DriverPaper(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      imageUrl: imageUrl ?? this.imageUrl,
      notes: notes ?? this.notes,
      isExpired: isExpired ?? this.isExpired,
    );
  }
}
