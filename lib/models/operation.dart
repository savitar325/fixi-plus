// Added for DateTime, etc.

class Operation {
  final String id;
  final String vehicleId; // To link the operation to a vehicle
  final String category;
  final String? name; // Optional, might be derived from category or description
  final DateTime date;
  final int? mileage; // Optional
  final String? garage; // Optional
  final String? description; // Optional
  final double? cost; // Optional
  final String? imageUrl; // Optional

  Operation({
    required this.id,
    required this.vehicleId,
    required this.category,
    this.name,
    required this.date,
    this.mileage,
    this.garage,
    this.description,
    this.cost,
    this.imageUrl,
  });

  // Add copyWith method
  Operation copyWith({
    String? id,
    String? vehicleId,
    String? category,
    String? name,
    DateTime? date,
    int? mileage,
    String? garage,
    String? description,
    double? cost,
    String? imageUrl,
  }) {
    return Operation(
      id: id ?? this.id,
      vehicleId: vehicleId ?? this.vehicleId,
      category: category ?? this.category,
      name: name ?? this.name,
      date: date ?? this.date,
      mileage: mileage ?? this.mileage,
      garage: garage ?? this.garage,
      description: description ?? this.description,
      cost: cost ?? this.cost,
      imageUrl: imageUrl ?? this.imageUrl,
    );
  }
}
