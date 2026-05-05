import 'operation.dart';
import 'vehicle_paper.dart';

class Vehicle {
  final String id;
  final String name;
  final String brand;
  final String model;
  final String? imageUrl;
  final DateTime? firstRegistrationDate;
  final DateTime? purchaseDate;
  final DateTime? customsDate;
  final List<VehiclePaper> papers;
  final List<Operation> operations;
  final int? mileage;
  final DateTime? lastMaintenanceDate;
  final String? fuelType;
  final double? fuelConsumption;
  final String? driverId;

  Vehicle({
    required this.id,
    required this.name,
    required this.brand,
    required this.model,
    this.imageUrl,
    this.firstRegistrationDate,
    this.purchaseDate,
    this.customsDate,
    List<VehiclePaper>? papers,
    List<Operation>? operations,
    this.mileage,
    this.lastMaintenanceDate,
    this.fuelType,
    this.fuelConsumption,
    this.driverId,
  })  : papers = papers ?? [],
        operations = operations ?? [];

  Vehicle copyWith({
    String? id,
    String? name,
    String? brand,
    String? model,
    String? imageUrl,
    DateTime? firstRegistrationDate,
    DateTime? purchaseDate,
    DateTime? customsDate,
    List<VehiclePaper>? papers,
    List<Operation>? operations,
    int? mileage,
    DateTime? lastMaintenanceDate,
    String? fuelType,
    double? fuelConsumption,
    String? driverId,
  }) {
    return Vehicle(
      id: id ?? this.id,
      name: name ?? this.name,
      brand: brand ?? this.brand,
      model: model ?? this.model,
      imageUrl: imageUrl ?? this.imageUrl,
      firstRegistrationDate:
          firstRegistrationDate ?? this.firstRegistrationDate,
      purchaseDate: purchaseDate ?? this.purchaseDate,
      customsDate: customsDate ?? this.customsDate,
      papers: papers ?? this.papers,
      operations: operations ?? this.operations,
      mileage: mileage ?? this.mileage,
      lastMaintenanceDate: lastMaintenanceDate ?? this.lastMaintenanceDate,
      fuelType: fuelType ?? this.fuelType,
      fuelConsumption: fuelConsumption ?? this.fuelConsumption,
      driverId: driverId ?? this.driverId,
    );
  }
}
