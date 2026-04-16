import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import '../theme/app_theme.dart';

enum VehicleStatus {
  active,
  warning,
  error,
}

class Vehicle {
  final String id;
  final String plateNumber;
  final String type;
  final String driverName;
  final String activityTime;
  final LatLng position;
  final VehicleStatus status;
  final double heading;
  final double speed;

  Vehicle({
    required this.id,
    required this.plateNumber,
    required this.type,
    required this.driverName,
    required this.activityTime,
    required this.position,
    required this.status,
    this.heading = 0.0,
    this.speed = 0.0,
  });

  Color getStatusColor() {
    switch (status) {
      case VehicleStatus.active:
        return AppTheme.success;
      case VehicleStatus.warning:
        return AppTheme.warning;
      case VehicleStatus.error:
        return AppTheme.error;
    }
  }

  Vehicle copyWith({
    String? id,
    String? plateNumber,
    String? type,
    String? driverName,
    String? activityTime,
    LatLng? position,
    VehicleStatus? status,
    double? heading,
    double? speed,
  }) {
    return Vehicle(
      id: id ?? this.id,
      plateNumber: plateNumber ?? this.plateNumber,
      type: type ?? this.type,
      driverName: driverName ?? this.driverName,
      activityTime: activityTime ?? this.activityTime,
      position: position ?? this.position,
      status: status ?? this.status,
      heading: heading ?? this.heading,
      speed: speed ?? this.speed,
    );
  }
}