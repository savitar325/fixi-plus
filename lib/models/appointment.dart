import 'package:flutter/material.dart'; // Import for Color

enum AppointmentStatus { pending, inProgress, completed, cancelled }

class Appointment {
  final String id;
  final String garageName;
  final String garageRef;
  final String category;
  final DateTime date;
  final AppointmentStatus status;
  final String? notes;

  Appointment({
    required this.id,
    required this.garageName,
    required this.garageRef,
    required this.category,
    required this.date,
    required this.status,
    this.notes,
  });

  String get statusText {
    switch (status) {
      case AppointmentStatus.pending:
        return 'Planifié';
      case AppointmentStatus.inProgress:
        return 'En cours';
      case AppointmentStatus.completed:
        return 'Terminé';
      case AppointmentStatus.cancelled:
        return 'Annulé';
    }
  }

  Color get statusColor {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.blue.shade100;
      case AppointmentStatus.inProgress:
        return Colors.orange.shade100;
      case AppointmentStatus.completed:
        return Colors.green.shade100;
      case AppointmentStatus.cancelled:
        return Colors.red.shade100;
    }
  }

  Color get statusTextColor {
    switch (status) {
      case AppointmentStatus.pending:
        return Colors.blue.shade800;
      case AppointmentStatus.inProgress:
        return Colors.orange.shade800;
      case AppointmentStatus.completed:
        return Colors.green.shade800;
      case AppointmentStatus.cancelled:
        return Colors.red.shade800;
    }
  }
}
