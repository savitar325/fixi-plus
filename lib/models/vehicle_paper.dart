// Import needed for DateTime
import 'package:intl/intl.dart';

class VehiclePaper {
  final String id;
  final String name; // Represents the type/name like 'Carte Grise'
  final DateTime? startDate;
  final DateTime expiryDate;
  final String? imageUrl;
  final String? notes;
  final bool isExpired;
  final String vehicleId;

  VehiclePaper({
    required this.id,
    required this.name,
    this.startDate,
    required this.expiryDate,
    this.imageUrl,
    this.notes,
    // Calculate isExpired if not provided, or default
    bool? isExpired,
    required this.vehicleId,
  }) : isExpired = isExpired ?? expiryDate.isBefore(DateTime.now());

  factory VehiclePaper.fromJson(Map<String, dynamic> json) {
    print('Creating VehiclePaper from JSON: $json');

    DateTime? parseDate(String? dateStr) {
      if (dateStr == null || dateStr.isEmpty) return null;
      try {
        // Try standard ISO format first
        return DateTime.parse(dateStr);
      } catch (e) {
        try {
          // Try French date format (dd/mm/yyyy)
          final DateFormat frFormat = DateFormat('dd/MM/yyyy');
          return frFormat.parse(dateStr);
        } catch (e) {
          try {
            // Try alternative date format (yyyy-mm-dd)
            final DateFormat altFormat = DateFormat('yyyy-MM-dd');
            return altFormat.parse(dateStr);
          } catch (e) {
            print('Error parsing date $dateStr: $e');
            return null;
          }
        }
      }
    }

    // Try different field names for each property
    final id = json['id']?.toString() ??
        json['paper_id']?.toString() ??
        json['papier_id']?.toString() ??
        '';

    final name = json['type']?.toString() ??
        json['name']?.toString() ??
        json['nom']?.toString() ??
        'Sans nom';

    final startDate = parseDate(json['date_debut']?.toString()) ??
        parseDate(json['start_date']?.toString()) ??
        parseDate(json['dateDebut']?.toString());

    final expiryDate = parseDate(json['date_fin']?.toString()) ??
        parseDate(json['end_date']?.toString()) ??
        parseDate(json['dateFin']?.toString()) ??
        DateTime.now().add(const Duration(days: 365));

    String? imageUrl = json['photo']?.toString() ??
        json['image']?.toString() ??
        json['url']?.toString();

    // If the image URL doesn't start with http or https, assume it's a relative path
    if (imageUrl != null &&
        imageUrl.isNotEmpty &&
        !imageUrl.startsWith('http')) {
      const String storageBaseUrl =
          'https://fixirec.com/fixiapp/storage/app/public';
      imageUrl = imageUrl.startsWith('/')
          ? '$storageBaseUrl${imageUrl}'
          : '$storageBaseUrl/$imageUrl';
    }

    final notes = json['note']?.toString() ??
        json['notes']?.toString() ??
        json['description']?.toString();

    final vehicleId =
        json['vehicle_id']?.toString() ?? json['vehicleId']?.toString() ?? '';

    print('Parsed paper - ID: $id, Name: $name, Image URL: $imageUrl');

    return VehiclePaper(
      id: id,
      name: name,
      startDate: startDate,
      expiryDate: expiryDate,
      imageUrl: imageUrl,
      notes: notes,
      isExpired: expiryDate.isBefore(DateTime.now()),
      vehicleId: vehicleId,
    );
  }

  Map<String, dynamic> toJson() {
    final DateFormat apiFormat = DateFormat('yyyy-MM-dd');
    return {
      'id': id,
      'type': name,
      'date_debut': startDate != null ? apiFormat.format(startDate!) : null,
      'date_fin': apiFormat.format(expiryDate),
      'photo': imageUrl,
      'note': notes,
      'vehicle_id': vehicleId,
    };
  }

  // Add copyWith method
  VehiclePaper copyWith({
    String? id,
    String? name,
    DateTime? startDate,
    DateTime? expiryDate,
    String? imageUrl,
    String? notes,
    bool? isExpired,
    String? vehicleId,
  }) {
    return VehiclePaper(
      id: id ?? this.id,
      name: name ?? this.name,
      startDate: startDate ?? this.startDate,
      expiryDate: expiryDate ?? this.expiryDate,
      imageUrl: imageUrl ?? this.imageUrl,
      notes: notes ?? this.notes,
      isExpired: isExpired ?? this.isExpired,
      vehicleId: vehicleId ?? this.vehicleId,
    );
  }

  @override
  String toString() {
    return 'VehiclePaper(id: $id, name: $name, startDate: $startDate, expiryDate: $expiryDate, isExpired: $isExpired)';
  }
}
