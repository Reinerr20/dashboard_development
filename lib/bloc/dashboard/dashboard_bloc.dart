import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import '../../models/vehicle.dart';
import '../../services/gps_socket_service.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final GpsSocketService _gpsSocketService = GpsSocketService();
  StreamSubscription? _gpsSubscription;

  Timer? _drowsinessTimer;
  int? _lastDrowsinessId;

  static const String monitoredVehicleId = '1210';

  DashboardBloc() : super(DashboardState.initial()) {
    on<DashboardInitialized>(_onDashboardInitialized);
    on<MenuItemSelected>(_onMenuItemSelected);
    on<VehicleSelected>(_onVehicleSelected);
    on<AlertCleared>(_onAlertCleared);
    on<GpsDataReceived>(_onGpsDataReceived);
    on<StreamImageReceived>(_onStreamImageReceived);
    on<DashboardDisposed>(_onDashboardDisposed);
    on<DrowsinessDataReceived>(_onDrowsinessDataReceived);
  }

  Future<void> _onDashboardInitialized(
    DashboardInitialized event,
    Emitter<DashboardState> emit,
  ) async {
    emit(state.copyWith(status: DashboardStatus.loading));

    // GPS realtime tetap jalan by vehicle
    _initRealtimeGps();

    // Temporary:
    // polling user-based dimatikan dulu karena kita lagi pindah ke vehicle-centric.
    // Nanti kalau backend sudah ada endpoint by vehicle, baru kita nyalakan lagi.
    //
    // _startDrowsinessPolling(
    //   userId: 1,
    //   token: 'YOUR_TOKEN_HERE',
    // );
  }

  /// Temporary helper only.
  /// Masih user-based, jadi untuk sekarang tidak dipakai dari init.
  void _startDrowsinessPolling({
    required int userId,
    required String token,
  }) {
    _drowsinessTimer?.cancel();
    _drowsinessTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
      try {
        final response = await http.get(
          Uri.parse('http://203.100.57.59:3000/api/v1/drowsiness/latest/$userId'),
          headers: {
            'Authorization': 'Bearer $token',
            'Content-Type': 'application/json',
          },
        );

        if (response.statusCode == 200) {
          final decoded = json.decode(response.body);
          if (decoded['status'] == 'success' && decoded['data'] != null) {
            add(DrowsinessDataReceived(
              Map<String, dynamic>.from(decoded['data']),
            ));
          }
        }
      } catch (e) {
        debugPrint('❌ Drowsiness Polling Error: $e');
      }
    });
  }

  void _onDrowsinessDataReceived(
    DrowsinessDataReceived event,
    Emitter<DashboardState> emit,
  ) {
    final data = event.data;
    final int currentId = data['drowsiness_id'] ?? 0;
    final String vehicleId =
        (data['vehicle_identification_number'] ?? monitoredVehicleId).toString();

    debugPrint('📥 Drowsiness Data Received: $data');
    debugPrint('📥 Current ID: $currentId, Last ID: $_lastDrowsinessId');

    if (_lastDrowsinessId != null && currentId <= _lastDrowsinessId!) {
      debugPrint('📥 Data drowsiness bukan data baru, diabaikan');
      return;
    }
    _lastDrowsinessId = currentId;

    final newAlertData = <String, dynamic>{
      'vehicle_id': vehicleId,
      'image': data['img_path'],
      'type': data['status'],
      'time': DateTime.tryParse((data['time'] ?? '').toString()) ?? DateTime.now(),
    };

    final updatedVehicleAlerts =
        Map<String, Map<String, dynamic>>.from(state.vehicleAlerts);
    updatedVehicleAlerts[vehicleId] = newAlertData;

    final newAlertLog = List<String>.from(state.alertLog);
    newAlertLog.insert(0, 'Alert: ${data['status']} - Unit $vehicleId');

    debugPrint('📥 Updated vehicleAlerts: $updatedVehicleAlerts');
    debugPrint('📥 Updated vehicleAlerts keys: ${updatedVehicleAlerts.keys.toList()}');

    emit(state.copyWith(
      currentAlert: newAlertData,
      vehicleAlerts: updatedVehicleAlerts,
      alertLog: newAlertLog.take(20).toList(),
    ));

    debugPrint('🔔 New Drowsiness for Vehicle $vehicleId: ID $currentId');
    debugPrint('📥 State emitted, vehicleAlerts: ${state.vehicleAlerts}');
  }

  void _initRealtimeGps() {
    _gpsSubscription = _gpsSocketService.connect(
      vehicleId: monitoredVehicleId,
      deviceType: 'DASHBOARD',
    ).listen(
      (message) => _handleIncomingWsData(message),
      onError: (err) {
        debugPrint('WS Error: $err');
        add(const DashboardDisposed());
      },
    );
  }

  void _handleIncomingWsData(dynamic message) {
    try {
      Map<String, dynamic> data;

      if (message is String) {
        data = json.decode(message) as Map<String, dynamic>;
      } else if (message is Map<String, dynamic>) {
        data = message;
      } else {
        return;
      }

      if (data['event'] == 'STREAM_IMAGE') {
        add(StreamImageReceived(data));
        return;
      }

      if (data.containsKey('gps_lat') && data.containsKey('gps_lng')) {
        add(GpsDataReceived(data));
      }
    } catch (e) {
      debugPrint('❌ Error parsing WS data: $e');
    }
  }

  void _onGpsDataReceived(
    GpsDataReceived event,
    Emitter<DashboardState> emit,
  ) {
    final data = event.data;
    final String vId =
        data['vehicle_id']?.toString() ?? data['id']?.toString() ?? monitoredVehicleId;
    final double lat = (data['gps_lat'] as num).toDouble();
    final double lng = (data['gps_lng'] as num).toDouble();
    final double speed = (data['gps_speed'] as num?)?.toDouble() ?? 0.0;
    final LatLng newPos = LatLng(lat, lng);

    final updatedVehicles = state.vehicles.map((vehicle) {
      if (vehicle.id.toString() == vId) {
        return vehicle.copyWith(
          position: newPos,
          speed: speed,
        );
      }
      return vehicle;
    }).toList();

    Vehicle? updatedSelected = state.selectedVehicle;
    if (state.selectedVehicle != null &&
        state.selectedVehicle!.id.toString() == vId) {
      updatedSelected = state.selectedVehicle!.copyWith(
        position: newPos,
        speed: speed,
      );
    }

    emit(state.copyWith(
      vehicles: updatedVehicles,
      selectedVehicle: updatedSelected,
      status: DashboardStatus.connected,
    ));

    debugPrint('🚗 Update ID: $vId | Lat: $lat | Lng: $lng | Speed: $speed');
  }

  void _onStreamImageReceived(
    StreamImageReceived event,
    Emitter<DashboardState> emit,
  ) {
    final data = event.data;
    final String vehicleId =
        (data['vehicle_id'] ?? monitoredVehicleId).toString();

    final newAlert = <String, dynamic>{
      'vehicle_id': vehicleId,
      'image': data['data']?['image'],
      'type': data['data']?['behavior_type'],
      'time': DateTime.now(),
    };

    final updatedVehicleAlerts =
        Map<String, Map<String, dynamic>>.from(state.vehicleAlerts);
    updatedVehicleAlerts[vehicleId] = newAlert;

    final newAlertLog = List<String>.from(state.alertLog);
    newAlertLog.insert(
      0,
      'WS Alert: ${data['data']?['behavior_type']} - Unit $vehicleId',
    );

    emit(state.copyWith(
      currentAlert: newAlert,
      vehicleAlerts: updatedVehicleAlerts,
      alertLog: newAlertLog.take(20).toList(),
    ));
  }

  void _onMenuItemSelected(
    MenuItemSelected event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(selectedMenuIndex: event.index));
  }

  void _onVehicleSelected(
    VehicleSelected event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(selectedVehicle: event.vehicle));
  }

  void _onAlertCleared(
    AlertCleared event,
    Emitter<DashboardState> emit,
  ) {
    emit(state.copyWith(clearCurrentAlert: true));
  }

  void _onDashboardDisposed(
    DashboardDisposed event,
    Emitter<DashboardState> emit,
  ) {
    _cleanup();
    emit(state.copyWith(status: DashboardStatus.disconnected));
  }

  @override
  Future<void> close() {
    _cleanup();
    return super.close();
  }

  void _cleanup() {
    _gpsSubscription?.cancel();
    _drowsinessTimer?.cancel();
    _gpsSocketService.disconnect();
  }
}