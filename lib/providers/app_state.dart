import 'package:fixi/models/vehicle_paper.dart';
import 'package:flutter/material.dart';
import '../models/vehicle.dart';
import '../models/operation.dart';
import '../models/driver_paper.dart';
import '../models/appointment.dart';
import '../models/promotion.dart';
import '../models/notification.dart';
import 'package:intl/intl.dart';
import 'package:fixi/models/user.dart';

class AppState extends ChangeNotifier {
  final List<Vehicle> _vehicles = [];
  final List<Operation> _operations = [];
  final List<DriverPaper> _driverPapers = [];
  final List<Appointment> _appointments = [];
  final List<Promotion> _promotions = [];
  final List<AppNotification> _notifications = [];
  Vehicle? _selectedVehicle;
  final Map<String, List<VehiclePaper>> _papersByVehicle = {};
  final Map<String, List<Operation>> _operationsByVehicle = {};
  User? _user;

  AppState() {
    _initializePlaceholderData();
  }

  List<Vehicle> get vehicles => _vehicles;
  List<Operation> get operations => _operations;
  List<DriverPaper> get driverPapers => _driverPapers;
  List<Appointment> get appointments => _appointments;
  List<Promotion> get promotions => _promotions;
  List<AppNotification> get notifications => _notifications;
  Vehicle? get selectedVehicle => _selectedVehicle;
  User? get user => _user;

  void addVehicle(Vehicle vehicle) {
    _vehicles.add(vehicle);
    _papersByVehicle[vehicle.id] = [];
    _operationsByVehicle[vehicle.id] = [];
    notifyListeners();
  }

  void selectVehicle(Vehicle vehicle) {
    _selectedVehicle = vehicle;
    notifyListeners();
  }

  void addPaperToVehicle(String vehicleId, VehiclePaper paper) {
    if (!_papersByVehicle.containsKey(vehicleId)) {
      _papersByVehicle[vehicleId] = [];
    }
    _papersByVehicle[vehicleId]!.add(paper);
    notifyListeners();
  }

  void updateVehiclePaper(String vehicleId, VehiclePaper paper) {
    if (_papersByVehicle.containsKey(vehicleId)) {
      final index =
          _papersByVehicle[vehicleId]!.indexWhere((p) => p.id == paper.id);
      if (index != -1) {
        _papersByVehicle[vehicleId]![index] = paper;
        notifyListeners();
      }
    }
  }

  void deleteVehiclePaper(String vehicleId, String paperId) {
    if (_papersByVehicle.containsKey(vehicleId)) {
      _papersByVehicle[vehicleId]!.removeWhere((p) => p.id == paperId);
      notifyListeners();
    }
  }

  List<VehiclePaper> getPapersForVehicle(String vehicleId) {
    return _papersByVehicle[vehicleId] ?? [];
  }

  void addOperationToVehicle(String vehicleId, Operation operation) {
    if (!_operationsByVehicle.containsKey(vehicleId)) {
      _operationsByVehicle[vehicleId] = [];
    }
    _operationsByVehicle[vehicleId]!.add(operation);
    _operations.add(operation);
    notifyListeners();
  }

  void updateOperation(Operation operation) {
    final index = _operations.indexWhere((o) => o.id == operation.id);
    if (index != -1) {
      _operations[index] = operation;
      notifyListeners();
    }
  }

  void deleteOperation(String operationId) {
    _operations.removeWhere((o) => o.id == operationId);
    _operationsByVehicle.forEach((_, operations) {
      operations.removeWhere((o) => o.id == operationId);
    });
    notifyListeners();
  }

  List<Operation> getOperationsForVehicle(String vehicleId) {
    return _operationsByVehicle[vehicleId] ?? [];
  }

  String? get currentDriverId => _selectedVehicle?.driverId;

  void addDriverPaper(DriverPaper paper) {
    _driverPapers.add(paper);
    notifyListeners();
  }

  void updateDriverPaper(DriverPaper paper) {
    final index = _driverPapers.indexWhere((p) => p.id == paper.id);
    if (index != -1) {
      _driverPapers[index] = paper;
      notifyListeners();
    }
  }

  void deleteDriverPaper(String paperId) {
    _driverPapers.removeWhere((p) => p.id == paperId);
    notifyListeners();
  }

  void deleteVehicle(String vehicleId) {
    _vehicles.removeWhere((v) => v.id == vehicleId);
    _papersByVehicle.remove(vehicleId);
    _operationsByVehicle.remove(vehicleId);
    if (_selectedVehicle?.id == vehicleId) {
      _selectedVehicle = null;
    }
    notifyListeners();
  }

  void updateVehicle(Vehicle vehicle) {
    final index = _vehicles.indexWhere((v) => v.id == vehicle.id);
    if (index != -1) {
      _vehicles[index] = vehicle;
      if (_selectedVehicle?.id == vehicle.id) {
        _selectedVehicle = vehicle;
      }
      notifyListeners();
    }
  }

  void updateVehicles(List<Vehicle> vehicles) {
    _vehicles.clear();
    _vehicles.addAll(vehicles);
    notifyListeners();
  }

  void updateDriverPapers(List<DriverPaper> papers) {
    _driverPapers.clear();
    _driverPapers.addAll(papers);
    notifyListeners();
  }

  Future<void> logout() async {
    _vehicles.clear();
    _operations.clear();
    _driverPapers.clear();
    _appointments.clear();
    _promotions.clear();
    _notifications.clear();
    _selectedVehicle = null;
    _papersByVehicle.clear();
    _operationsByVehicle.clear();
    _user = null;
    notifyListeners();
  }

  void _initializePlaceholderData() {
    _appointments.addAll([
      Appointment(
        id: 'rdv1',
        garageName: 'Kech Polish',
        garageRef: 'GAR-00001',
        category: 'Services d\'un garage de lavage',
        date: DateFormat('dd/MM/yyyy HH:mm').parse('07/05/2025 10:00'),
        status: AppointmentStatus.inProgress,
      ),
      Appointment(
        id: 'rdv2',
        garageName: 'Kech Polish',
        garageRef: 'GAR-00001',
        category: 'Services d\'un garage de lavage',
        date: DateFormat('dd/MM/yyyy HH:mm').parse('26/03/2025 11:00'),
        status: AppointmentStatus.inProgress,
      ),
    ]);

    _promotions.addAll([
      Promotion(
        id: 'promo1',
        title: 'Lavage Premium -20%',
        description: 'Offre spéciale sur notre forfait lavage premium.',
        garageName: 'Kech Polish',
        imageUrl: 'assets/polish.jpg',
      ),
      Promotion(
        id: 'promo2',
        title: 'Vidange Express',
        description: 'Vidange rapide et efficace à prix réduit.',
        garageName: 'Auto Vroom',
        imageUrl: 'assets/vroom.jpg',
      ),
    ]);

    _notifications.addAll([
      AppNotification(
        id: 'notif1',
        message: 'Vous avouez ajouté le document Visite technique',
        timeAgo: 'Il y a 3 jours',
        type: NotificationType.success,
      ),
      AppNotification(
        id: 'notif2',
        message: 'Le document \'Visite technique\' a expiré il y a 3 jour(s).',
        timeAgo: 'Il y a 3 jours',
        type: NotificationType.warning,
      ),
    ]);
  }

  void removeVehiclePaper(String vehicleId, String paperId) {
    final vehicle = _vehicles.firstWhere((v) => v.id == vehicleId);
    final updatedPapers = vehicle.papers.where((p) => p.id != paperId).toList();

    final updatedVehicle = vehicle.copyWith(papers: updatedPapers);
    final vehicleIndex = _vehicles.indexWhere((v) => v.id == vehicleId);

    _vehicles[vehicleIndex] = updatedVehicle;
    notifyListeners();
  }
}
