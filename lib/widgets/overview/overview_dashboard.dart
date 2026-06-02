import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:intl/intl.dart';

import '../../models/driver_behavior_summary.dart';
import '../../models/drowsiness_report.dart';
import '../../models/driver_health.dart';
import '../../models/vehicle.dart';
import '../../theme/app_theme.dart';
import '../map_section.dart';
import 'overview_kpi_card.dart';

class OverviewDashboard extends StatelessWidget {
  const OverviewDashboard({
    super.key,
    required this.mapController,
    required this.vehicles,
    required this.selectedVehicle,
    required this.driverAlerts,
    required this.alertLog,
    required this.driversHealth,
    required this.recentDrowsinessEvents,
    required this.currentDrowsinessReport,
    required this.driverBehaviorSummaries,
    required this.onVehicleSelected,
    required this.onClearSelection,
    required this.onFollowModeChanged,
    required this.onOpenMapFullscreen,
  });

  final MapController mapController;
  final List<Vehicle> vehicles;
  final Vehicle? selectedVehicle;
  final Map<int, Map<String, dynamic>> driverAlerts;
  final List<String> alertLog;
  final List<DriverHealth> driversHealth;
  final List<DrowsinessEvent> recentDrowsinessEvents;
  final DrowsinessReport? currentDrowsinessReport;
  final List<DriverBehaviorSummary> driverBehaviorSummaries;
  final ValueChanged<Vehicle> onVehicleSelected;
  final VoidCallback onClearSelection;
  final ValueChanged<bool> onFollowModeChanged;
  final VoidCallback onOpenMapFullscreen;

  static const List<String> _drowsyKpiTerms = [
    'drowsy',
    'drowsiness',
    'drowsiness_episode',
    'drowsy_score_on',
    'eyes_closed',
    'yawn',
  ];

  static const List<String> _drowsySnapshotTerms = [
    'drowsy',
    'drowsiness',
    'drowsiness_episode',
    'drowsy_score_on',
    'eyes_closed',
  ];

  static const List<String> _yawnTerms = [
    'yawn',
    'yawning',
  ];

  static const List<String> _distractionTerms = [
    'distraction',
    'one hand',
    'one_hand',
    'phone',
    'looking_down',
    'looking_aside',
  ];

  static const List<String> _distractionSnapshotTerms = [
    'distraction',
    'looking_down',
    'looking_aside',
    'phone',
  ];

  static const List<String> _oneHandTerms = [
    'one hand',
    'one_hand',
    'off wheel',
  ];

  static const List<String> _potholeTerms = [
    'pothole',
  ];

  @override
  Widget build(BuildContext context) {
    final overviewData = _buildOverviewData();
    final kpiCards = _buildKpiCards(overviewData);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final contentWidth = constraints.maxWidth;
          final isDesktop = contentWidth >= 1280;
          final useDesktopKpiRow = contentWidth >= 1200;

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 14),
              _OverviewHeader(
                lastUpdatedLabel: overviewData.lastUpdatedLabel,
                fleetStatus: overviewData.fleetStatus,
              ),
              const SizedBox(height: 14),
              if (useDesktopKpiRow)
                SizedBox(
                  height: 112,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < kpiCards.length; i++) ...[
                        Expanded(
                          child: SizedBox(
                            height: 112,
                            child: kpiCards[i],
                          ),
                        ),
                        if (i != kpiCards.length - 1) const SizedBox(width: 14),
                      ],
                    ],
                  ),
                )
              else
                Wrap(
                  spacing: 14,
                  runSpacing: 14,
                  children: kpiCards
                      .map(
                        (card) => SizedBox(
                          width: contentWidth >= 760
                              ? (contentWidth - 14) / 2
                              : contentWidth,
                          height: 112,
                          child: card,
                        ),
                      )
                      .toList(),
                ),
              const SizedBox(height: 14),
              if (isDesktop)
                SizedBox(
                  height: 318,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _OverviewMapCard(
                          map: _buildMapSection(),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 2,
                        child: _HighRiskDriverRankingPanel(
                          drivers: overviewData.highRiskDrivers,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                SizedBox(
                  height: 318,
                  child: _OverviewMapCard(
                    map: _buildMapSection(),
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 320,
                  child: _HighRiskDriverRankingPanel(
                    drivers: overviewData.highRiskDrivers,
                  ),
                ),
              ],
              const SizedBox(height: 14),
              if (isDesktop)
                SizedBox(
                  height: 286,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _SafetySnapshotPanel(
                          counts: overviewData.safetySnapshotCounts,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 2,
                        child: _RecentLogPanel(
                          events: overviewData.recentEvents,
                        ),
                      ),
                    ],
                  ),
                )
              else ...[
                SizedBox(
                  height: 286,
                  child: _SafetySnapshotPanel(
                    counts: overviewData.safetySnapshotCounts,
                  ),
                ),
                const SizedBox(height: 14),
                SizedBox(
                  height: 286,
                  child: _RecentLogPanel(
                    events: overviewData.recentEvents,
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildMapSection() {
    return MapSection(
      mapController: mapController,
      vehicles: vehicles,
      onVehicleSelected: onVehicleSelected,
      isFullScreen: false,
      onFullScreenToggle: onOpenMapFullscreen,
      showVehicleList: false,
      selectedVehicleId: selectedVehicle?.id,
      onClearSelection: onClearSelection,
      onFollowModeChanged: onFollowModeChanged,
    );
  }

  List<Widget> _buildKpiCards(_OverviewData data) {
    return [
      OverviewKpiCard(
        title: 'Online Vehicles',
        value: '${data.onlineVehicles} / ${data.totalVehicles}',
        subtitle: data.offlineVehicles == 0
            ? 'All active'
            : '${data.offlineVehicles} offline',
        trendText: '${data.onlineVehiclePercentage.toStringAsFixed(0)}%',
        trendColor: AppTheme.success,
        icon: Icons.local_shipping_rounded,
        accentColor: AppTheme.success,
      ),
      OverviewKpiCard(
        title: 'Drowsy Events Today',
        value: '${data.drowsyEventsToday}',
        subtitle: 'Today only',
        trendText: data.drowsyEventsToday == 0 ? 'Clear' : 'Attention',
        trendColor: AppTheme.warning,
        icon: Icons.nightlight_round,
        accentColor: const Color(0xFF8B5CF6),
      ),
      OverviewKpiCard(
        title: 'Distraction Today',
        value: '${data.distractionEventsToday}',
        subtitle: 'Today only',
        trendText: data.distractionEventsToday == 0 ? 'Clear' : 'Attention',
        trendColor: AppTheme.error,
        icon: Icons.visibility_off_rounded,
        accentColor: const Color(0xFFF59E0B),
      ),
      OverviewKpiCard(
        title: 'High-Risk Drivers',
        value: '${data.highRiskDriverCount}',
        subtitle: data.highRiskDriversSubtitle,
        trendText: data.highRiskDriversTrendLabel,
        trendColor: AppTheme.error,
        icon: Icons.groups_rounded,
        accentColor: const Color(0xFFEF4444),
      ),
    ];
  }

  _OverviewData _buildOverviewData() {
    final onlineVehicles =
        vehicles.where((vehicle) => vehicle.status == VehicleStatus.active).length;
    final warningVehicles =
        vehicles.where((vehicle) => vehicle.status == VehicleStatus.warning).length;
    final errorVehicles =
        vehicles.where((vehicle) => vehicle.status == VehicleStatus.error).length;

    final latestAlerts = _buildLatestAlerts();
    final recentEvents = _buildRecentEvents();
    final highRiskDrivers = _buildHighRiskDrivers();
    final realHighRiskDrivers = _buildRealHighRiskDrivers();
    final todayEvents = recentDrowsinessEvents.where(_isTodayEvent).toList();
    final drowsyEventsToday =
        todayEvents.where((event) => _matchesAny(event, _drowsyKpiTerms)).length;
    final distractionEventsToday =
        todayEvents.where((event) => _matchesAny(event, _distractionTerms)).length;
    final aggregateReport = currentDrowsinessReport;
    final reportSummary = aggregateReport?.summary;
    final highRiskEventCount = reportSummary?.highRiskEvents ?? 0;
    final realHighRiskDriverCount = driverBehaviorSummaries
        .where((summary) => summary.userId != null)
        .where((summary) => summary.riskLevel == 'High')
        .where((summary) => summary.totalEvents >= 20 || summary.priorityScore >= 50)
        .length;
    final displayHighRiskDrivers =
        realHighRiskDrivers.isNotEmpty ? realHighRiskDrivers : highRiskDrivers;
    final highRiskDriverCount = realHighRiskDrivers.isNotEmpty
        ? realHighRiskDriverCount
        : highRiskDrivers.where((driver) => (driver['riskScore'] as int) >= 55).length;
    final snapshotCounts = _buildSafetySnapshotCounts(todayEvents);
    final fleetStatus = _buildFleetStatus(
      highRiskDriverCount: highRiskDriverCount,
      highRiskEventCount: highRiskEventCount,
      todayEvents: todayEvents,
      highRiskDrivers: displayHighRiskDrivers,
      onlineVehicles: onlineVehicles,
      warningVehicles: warningVehicles,
      errorVehicles: errorVehicles,
    );

    return _OverviewData(
      totalVehicles: vehicles.length,
      onlineVehicles: onlineVehicles,
      offlineVehicles: vehicles.length - onlineVehicles,
      onlineVehiclePercentage: vehicles.isEmpty
          ? 0
          : (onlineVehicles / vehicles.length) * 100,
      drowsyEventsToday: drowsyEventsToday,
      distractionEventsToday: distractionEventsToday,
      highRiskDriverCount: highRiskDriverCount,
      highRiskDriversSubtitle: _highestRiskDriverSubtitle(displayHighRiskDrivers),
      highRiskDriversTrendLabel: realHighRiskDrivers.isNotEmpty
          ? 'Behavior score'
          : 'Live status',
      latestAlerts: latestAlerts,
      highRiskDrivers: displayHighRiskDrivers,
      recentEvents: recentEvents,
      safetySnapshotCounts: snapshotCounts,
      fleetStatus: fleetStatus,
      lastUpdatedLabel: _lastUpdatedLabel(latestAlerts),
    );
  }

  List<Map<String, dynamic>> _buildLatestAlerts() {
    final events = List<DrowsinessEvent>.from(recentDrowsinessEvents)
      ..sort((a, b) => b.time.compareTo(a.time));

    return events.where(_isTodayEvent).take(5).map(_mapEventForOverview).toList();
  }

  List<Map<String, dynamic>> _buildHighRiskDrivers() {
    final items = driversHealth.asMap().entries.map((entry) {
      final index = entry.key;
      final driver = entry.value;
      final vehicle = _vehicleForDriver(driver, null);
      final driverId = int.tryParse(driver.driverId);
      final hasActiveAlert = driverId != null && driverAlerts.containsKey(driverId);

      var riskScore = switch (driver.status) {
        HealthStatus.alert => 72,
        HealthStatus.warning => 58,
        HealthStatus.normal => 34,
      };

      if (hasActiveAlert) {
        riskScore += 18;
      }
      if (driver.heartRate > 95) {
        riskScore += 6;
      }
      if (driver.temperature >= 37.5) {
        riskScore += 4;
      }

      riskScore = riskScore.clamp(24, 96).toInt();

      return {
        'name': driver.name,
        'initials': _initials(driver.name),
        'vehicleLabel': vehicle?.plateNumber ?? _fallbackPlate(index),
        'riskScore': riskScore,
        'riskLevel': riskScore >= 70
            ? 'High'
            : riskScore >= 45
                ? 'Medium'
                : 'Low',
        'issueSummary': hasActiveAlert ? 'Active alert' : driver.getStatusText(),
        'statusText': hasActiveAlert ? 'Active alert' : driver.getStatusText(),
      };
    }).toList();

    items.sort(
      (a, b) => (b['riskScore'] as int).compareTo(a['riskScore'] as int),
    );

    return items.take(5).toList();
  }

  List<Map<String, dynamic>> _buildRealHighRiskDrivers() {
    final rankedDrivers = driverBehaviorSummaries
        .where((summary) => summary.userId != null)
        .where((summary) => summary.priorityScore > 0)
        .toList()
      ..sort((a, b) {
        final priorityCompare = b.priorityScore.compareTo(a.priorityScore);
        if (priorityCompare != 0) return priorityCompare;
        final scoreCompare = b.interventionScore.compareTo(a.interventionScore);
        if (scoreCompare != 0) return scoreCompare;
        return b.totalEvents.compareTo(a.totalEvents);
      });

    return rankedDrivers.take(3).map((summary) {
      final linkedDriver = _driverForBehavior(summary);
      final linkedVehicle = _vehicleForBehavior(summary);
      final score = summary.priorityScore;

      return {
        'name': linkedDriver?.name ?? summary.driverLabel,
        'initials': _initials(linkedDriver?.name ?? summary.driverLabel),
        'vehicleLabel': summary.vehicleId ??
            linkedVehicle?.plateNumber ??
            linkedVehicle?.apiVehicleId ??
            '-',
        'riskScore': score,
        'riskLevel': summary.riskLevel,
        'issueSummary': _issueSummaryForBehavior(summary),
        'statusText':
            '${summary.riskLevel} · ${summary.dominantBehavior} · ${summary.totalEvents} events',
      };
    }).toList();
  }

  List<Map<String, dynamic>> _buildRecentEvents() {
    final events = List<DrowsinessEvent>.from(recentDrowsinessEvents)
      ..sort((a, b) => b.time.compareTo(a.time));

    return events.where(_isTodayEvent).take(5).map(_mapEventForOverview).toList();
  }

  String _issueSummaryForBehavior(DriverBehaviorSummary summary) {
    final drowsyCount = summary.behaviors.drowsinessEpisode +
        summary.behaviors.drowsy +
        summary.behaviors.drowsyScoreOn;
    return 'Drowsy: $drowsyCount - Distract: ${summary.behaviors.distraction}';
  }

  String _highestRiskDriverSubtitle(List<Map<String, dynamic>> drivers) {
    if (drivers.isEmpty) {
      return 'No high-risk driver';
    }

    final topDriverName = drivers.first['name']?.toString() ?? '';
    final userMatch = RegExp(r'User #(\d+)').firstMatch(topDriverName);
    if (userMatch != null) {
      return 'User #${userMatch.group(1)} highest risk';
    }

    return '$topDriverName highest risk';
  }

  Map<String, int> _buildSafetySnapshotCounts(List<DrowsinessEvent> todayEvents) {
    return {
      'Drowsy': todayEvents
          .where((event) => _matchesAny(event, _drowsySnapshotTerms))
          .length,
      'Yawn': todayEvents.where((event) => _matchesAny(event, _yawnTerms)).length,
      'Distraction': todayEvents
          .where((event) => _matchesAny(event, _distractionSnapshotTerms))
          .length,
      'One Hand Off Wheel': todayEvents
          .where((event) => _matchesAny(event, _oneHandTerms))
          .length,
      'Pothole':
          todayEvents.where((event) => _matchesAny(event, _potholeTerms)).length,
    };
  }

  _FleetStatus _buildFleetStatus({
    required int highRiskDriverCount,
    required int highRiskEventCount,
    required List<DrowsinessEvent> todayEvents,
    required List<Map<String, dynamic>> highRiskDrivers,
    required int onlineVehicles,
    required int warningVehicles,
    required int errorVehicles,
  }) {
    final severeEvents = todayEvents
        .where((event) => _isHighOrCriticalRisk(event.riskLevel))
        .toList();
    final severeEventsByDriver = <int, int>{};
    for (final event in severeEvents) {
      severeEventsByDriver[event.userId] =
          (severeEventsByDriver[event.userId] ?? 0) + 1;
    }
    int? repeatedSevereDriver;
    for (final entry in severeEventsByDriver.entries) {
      if (entry.value >= 2 && entry.key > 0) {
        repeatedSevereDriver = entry.key;
        break;
      }
    }
    final hasWarningEvent = todayEvents.any(
      (event) =>
          _severityFromRisk(event.riskLevel) == 'Medium' ||
          _matchesAny(event, _drowsyKpiTerms) ||
          _matchesAny(event, _distractionTerms),
    );

    if ((highRiskDriverCount > 0 &&
            (highRiskEventCount > 0 || severeEvents.isNotEmpty)) ||
        repeatedSevereDriver != null) {
      return _FleetStatus(
        color: AppTheme.error,
        label: 'RED - CRITICAL ATTENTION',
        detail: repeatedSevereDriver != null
            ? 'User #$repeatedSevereDriver repeated severe events today'
            : _topRiskDetail(highRiskDrivers, 'High risk event today'),
      );
    }

    if (hasWarningEvent ||
        highRiskDriverCount > 0 ||
        warningVehicles > 0 ||
        errorVehicles > 0) {
      return _FleetStatus(
        color: AppTheme.warning,
        label: 'YELLOW - NEED ATTENTION',
        detail: _topRiskDetail(highRiskDrivers, 'Safety warning detected today'),
      );
    }

    final allOnline = vehicles.isNotEmpty && onlineVehicles == vehicles.length;
    return _FleetStatus(
      color: AppTheme.success,
      label: 'GREEN - FLEET HEALTHY',
      detail: allOnline
          ? 'No risk event today'
          : 'No risk event today - check offline units',
    );
  }

  String _topRiskDetail(
    List<Map<String, dynamic>> highRiskDrivers,
    String fallback,
  ) {
    if (highRiskDrivers.isEmpty) {
      return fallback;
    }

    final top = highRiskDrivers.first;
    final name = top['name']?.toString() ?? 'Top driver';
    final summary = top['issueSummary']?.toString() ?? top['statusText']?.toString();
    if (summary == null || summary.isEmpty) {
      return name;
    }
    return '$name $summary today';
  }

  bool _isHighOrCriticalRisk(String? riskLevel) {
    final lower = riskLevel?.toLowerCase().trim() ?? '';
    return lower == 'high' || lower == 'critical';
  }

  bool _matchesAny(DrowsinessEvent event, List<String> terms) {
    final haystack = '${event.status} ${event.behaviorType ?? ''}'
        .replaceAll('_', ' ')
        .toLowerCase();

    return terms.any((term) {
      final normalizedTerm = term.replaceAll('_', ' ').toLowerCase();
      return haystack.contains(normalizedTerm);
    });
  }

  Vehicle? _vehicleForDriver(DriverHealth? driver, String? vehicleId) {
    if (vehicleId != null && vehicleId.isNotEmpty) {
      for (final vehicle in vehicles) {
        if (vehicle.id == vehicleId ||
            vehicle.plateNumber == vehicleId ||
            vehicle.apiVehicleId == vehicleId) {
          return vehicle;
        }
      }
    }

    if (driver != null) {
      for (final vehicle in vehicles) {
        if (vehicle.driverName.toLowerCase() == driver.name.toLowerCase()) {
          return vehicle;
        }
      }
    }

    return vehicles.isEmpty ? null : vehicles.first;
  }

  String _formatEventType(String? rawType) {
    if (rawType == null || rawType.isEmpty) {
      return 'Drowsiness Detected';
    }

    final normalized = rawType.replaceAll('_', ' ').trim();
    final lower = normalized.toLowerCase();

    if (lower.contains('drows')) return 'Drowsiness Detected';
    if (lower.contains('speed')) return 'Overspeed';
    if (lower.contains('brake')) return 'Hard Braking';

    return normalized
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => '${part[0].toUpperCase()}${part.substring(1).toLowerCase()}')
        .join(' ');
  }

  String _severityFromRisk(String? riskLevel) {
    final lower = riskLevel?.toLowerCase().trim() ?? '';
    if (lower == 'high') return 'High';
    if (lower == 'medium') return 'Medium';
    if (lower == 'low') return 'Low';
    return 'Medium';
  }

  bool _isTodayEvent(DrowsinessEvent event) {
    final now = DateTime.now();
    return event.time.year == now.year &&
        event.time.month == now.month &&
        event.time.day == now.day;
  }

  Map<String, dynamic> _mapEventForOverview(DrowsinessEvent event) {
    final vehicle = _vehicleForEvent(event);
    final driver = _driverForEvent(event);

    return {
      'driverName': driver?.name ?? event.driverLabel,
      'vehicleLabel': event.vehicleId.isNotEmpty
          ? event.vehicleId
          : (vehicle?.plateNumber ?? '-'),
      'location': _eventLocationLabel(event, vehicle),
      'time': event.time,
      'eventType': _eventTitle(event),
      'severity': _severityFromRisk(event.riskLevel),
      'speedLabel': event.formattedSpeed,
    };
  }

  DriverHealth? _driverForEvent(DrowsinessEvent event) {
    for (final driver in driversHealth) {
      if (driver.driverId == event.userId.toString()) {
        return driver;
      }
    }
    return null;
  }

  DriverHealth? _driverForBehavior(DriverBehaviorSummary summary) {
    if (summary.userId == null) return null;

    for (final driver in driversHealth) {
      if (driver.driverId == summary.userId.toString()) {
        return driver;
      }
    }

    return null;
  }

  Vehicle? _vehicleForBehavior(DriverBehaviorSummary summary) {
    final vehicleId = summary.vehicleId?.trim();
    if (vehicleId == null || vehicleId.isEmpty) {
      return null;
    }

    for (final vehicle in vehicles) {
      if (vehicle.id == vehicleId ||
          vehicle.plateNumber == vehicleId ||
          vehicle.apiVehicleId == vehicleId) {
        return vehicle;
      }
    }

    return null;
  }

  Vehicle? _vehicleForEvent(DrowsinessEvent event) {
    for (final vehicle in vehicles) {
      if (vehicle.id == event.vehicleId ||
          vehicle.plateNumber == event.vehicleId ||
          vehicle.apiVehicleId == event.vehicleId) {
        return vehicle;
      }
    }
    return null;
  }

  String _eventTitle(DrowsinessEvent event) {
    if (event.status.trim().isNotEmpty) {
      return _formatEventType(event.status);
    }
    if ((event.behaviorType ?? '').trim().isNotEmpty) {
      return _formatEventType(event.behaviorType);
    }
    return 'Drowsiness Detected';
  }

  String _eventLocationLabel(DrowsinessEvent event, Vehicle? vehicle) {
    if (event.location != null && event.location!.trim().isNotEmpty) {
      return event.location!;
    }
    if (event.latitude != null && event.longitude != null) {
      return '${event.latitude!.toStringAsFixed(5)}, ${event.longitude!.toStringAsFixed(5)}';
    }
    return _locationForVehicle(vehicle, 'Unknown location');
  }

  String _locationForVehicle(Vehicle? vehicle, String fallback) {
    if (vehicle == null) return fallback;

    switch (vehicle.id) {
      case '1210':
        return 'Sunter, Jakarta Utara';
      case '999':
        return 'Cikarang, Bekasi';
      case '1234':
        return 'Karawang, Jawa Barat';
      default:
        return fallback;
    }
  }

  DateTime _normalizeDateTime(dynamic value) {
    if (value is DateTime) {
      return value;
    }
    if (value is String) {
      return DateTime.tryParse(value)?.toLocal() ?? DateTime.now();
    }
    return DateTime.now();
  }

  String _lastUpdatedLabel(List<Map<String, dynamic>> alerts) {
    final formatter = DateFormat('HH:mm');
    if (alerts.isEmpty) {
      return '${formatter.format(DateTime.now())} WIB';
    }
    return '${formatter.format(_normalizeDateTime(alerts.first['time']))} WIB';
  }

  String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _fallbackPlate(int index) {
    const plates = [
      'B 7041 UDB',
      'B 9999 XYZ',
      'B 1234 ABC',
      'B 1111 UOB',
      'B 5678 DEF',
    ];
    return plates[index % plates.length];
  }

}

class _OverviewHeader extends StatelessWidget {
  const _OverviewHeader({
    required this.lastUpdatedLabel,
    required this.fleetStatus,
  });

  final String lastUpdatedLabel;
  final _FleetStatus fleetStatus;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stack = constraints.maxWidth < 880;
        final titleBlock = const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Driver Safety & Telematics Overview',
              style: TextStyle(
                color: AppTheme.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 5),
            Text(
              'Today live monitoring for driver condition, vehicle position, and safety events.',
              style: TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 13,
              ),
            ),
          ],
        );

        final statusBlock = Column(
          crossAxisAlignment:
              stack ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              'Last updated: $lastUpdatedLabel',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            _FleetStatusCard(status: fleetStatus),
          ],
        );

        if (stack) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              titleBlock,
              const SizedBox(height: 12),
              statusBlock,
            ],
          );
        }

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: titleBlock),
            const SizedBox(width: 18),
            statusBlock,
          ],
        );
      },
    );
  }
}

class _FleetStatusCard extends StatelessWidget {
  const _FleetStatusCard({
    required this.status,
  });

  final _FleetStatus status;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: status.color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: status.color.withOpacity(0.42)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: status.color,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: status.color.withOpacity(0.55),
                      blurRadius: 12,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  status.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: status.color,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            status.detail,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: AppTheme.textPrimary,
              fontSize: 12,
              height: 1.25,
            ),
          ),
        ],
      ),
    );
  }
}

class _OverviewMapCard extends StatelessWidget {
  const _OverviewMapCard({
    required this.map,
  });

  final Widget map;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.slateGrey,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox.expand(
                child: map,
              ),
            ),
          ),
          Positioned(
            left: 18,
            top: 16,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.24),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live Map',
                    style: TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  SizedBox(height: 2),
                  Text(
                    'Real-time vehicle locations',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 18,
            bottom: 18,
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.34),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.white.withOpacity(0.08)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _LegendRow(color: AppTheme.success, label: 'Moving'),
                  SizedBox(height: 8),
                  _LegendRow(color: AppTheme.warning, label: 'Warning'),
                  SizedBox(height: 8),
                  _LegendRow(color: AppTheme.error, label: 'Alert'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.label,
  });

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppTheme.textPrimary,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}

class _HighRiskDriverRankingPanel extends StatelessWidget {
  const _HighRiskDriverRankingPanel({
    required this.drivers,
  });

  final List<Map<String, dynamic>> drivers;

  @override
  Widget build(BuildContext context) {
    final visibleDrivers = drivers.take(3).toList();

    return _OverviewPanel(
      title: 'High-Risk Driver Ranking Today',
      child: visibleDrivers.isEmpty
          ? const Center(
              child: Text(
                'No high-risk driver today',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            )
          : Column(
              children: [
                const _RankingHeaderRow(),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: visibleDrivers.length,
                    separatorBuilder: (_, __) => Divider(
                      color: Colors.white.withOpacity(0.06),
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final driver = visibleDrivers[index];
                      final riskLevel = driver['riskLevel']?.toString() ??
                          _riskLevelFromScore(driver['riskScore'] as int? ?? 0);
                      final riskColor = _riskColor(riskLevel);

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 24,
                              child: Text(
                                '${index + 1}',
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                driver['name']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                driver['vehicleLabel']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 76,
                              child: _RiskBadge(
                                label: riskLevel,
                                color: riskColor,
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                driver['issueSummary']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  static String _riskLevelFromScore(int score) {
    if (score >= 70) return 'High';
    if (score >= 40) return 'Medium';
    return 'Low';
  }
}

class _RankingHeaderRow extends StatelessWidget {
  const _RankingHeaderRow();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppTheme.textSecondary,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    );

    return const Row(
      children: [
        SizedBox(width: 24, child: Text('#', style: style)),
        Expanded(flex: 3, child: Text('Driver', style: style)),
        Expanded(flex: 2, child: Text('Vehicle', style: style)),
        SizedBox(width: 76, child: Text('Risk', style: style)),
        Expanded(flex: 3, child: Text('Issue Summary', style: style)),
      ],
    );
  }
}

class _SafetySnapshotPanel extends StatelessWidget {
  const _SafetySnapshotPanel({
    required this.counts,
  });

  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final maxValue = counts.values.fold<int>(0, (max, value) => value > max ? value : max);

    return _OverviewPanel(
      title: "Today's Safety Snapshot",
      footer: 'Data shown for today only',
      child: Column(
        children: counts.entries.map((entry) {
          final value = entry.value;
          final fraction = maxValue == 0 ? 0.0 : value / maxValue;

          return Padding(
            padding: const EdgeInsets.only(bottom: 13),
            child: Row(
              children: [
                SizedBox(
                  width: 142,
                  child: Text(
                    entry.key,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(999),
                    child: Stack(
                      children: [
                        Container(
                          height: 10,
                          color: Colors.white.withOpacity(0.08),
                        ),
                        FractionallySizedBox(
                          widthFactor: fraction.clamp(0.0, 1.0).toDouble(),
                          child: Container(
                            height: 10,
                            color: _snapshotColor(entry.key),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 28,
                  child: Text(
                    '$value',
                    textAlign: TextAlign.right,
                    style: const TextStyle(
                      color: AppTheme.textPrimary,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }
}

class _RecentLogPanel extends StatelessWidget {
  const _RecentLogPanel({
    required this.events,
  });

  final List<Map<String, dynamic>> events;

  @override
  Widget build(BuildContext context) {
    return _OverviewPanel(
      title: 'Recent Log',
      actionLabel: 'View all ->',
      child: events.isEmpty
          ? const Center(
              child: Text(
                'No safety events today',
                style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
              ),
            )
          : Column(
              children: [
                const _RecentLogHeaderRow(),
                const SizedBox(height: 8),
                Expanded(
                  child: ListView.separated(
                    padding: EdgeInsets.zero,
                    itemCount: events.length,
                    separatorBuilder: (_, __) => Divider(
                      color: Colors.white.withOpacity(0.06),
                      height: 1,
                    ),
                    itemBuilder: (context, index) {
                      final event = events[index];
                      final severity = event['severity']?.toString() ?? 'Low';

                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Row(
                          children: [
                            SizedBox(
                              width: 50,
                              child: Text(
                                _formatLogTime(event['time']),
                                style: TextStyle(
                                  color: _riskColor(severity),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: Text(
                                event['eventType']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textPrimary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                event['driverName']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Text(
                                event['vehicleLabel']?.toString() ?? '-',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: AppTheme.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _RecentLogHeaderRow extends StatelessWidget {
  const _RecentLogHeaderRow();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppTheme.textSecondary,
      fontSize: 11,
      fontWeight: FontWeight.w700,
    );

    return const Row(
      children: [
        SizedBox(width: 50, child: Text('Time', style: style)),
        Expanded(flex: 3, child: Text('Event', style: style)),
        Expanded(flex: 2, child: Text('Driver', style: style)),
        Expanded(flex: 2, child: Text('Vehicle', style: style)),
      ],
    );
  }
}

class _OverviewPanel extends StatelessWidget {
  const _OverviewPanel({
    required this.title,
    required this.child,
    this.footer,
    this.actionLabel,
  });

  final String title;
  final Widget child;
  final String? footer;
  final String? actionLabel;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 12),
      decoration: BoxDecoration(
        color: AppTheme.slateGrey,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.06)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppTheme.textPrimary,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (actionLabel != null)
                Text(
                  actionLabel!,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Expanded(child: child),
          if (footer != null) ...[
            const SizedBox(height: 8),
            Text(
              footer!,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RiskBadge extends StatelessWidget {
  const _RiskBadge({
    required this.label,
    required this.color,
  });

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.35)),
      ),
      child: Text(
        label,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

class _FleetStatus {
  const _FleetStatus({
    required this.color,
    required this.label,
    required this.detail,
  });

  final Color color;
  final String label;
  final String detail;
}

Color _riskColor(String riskLevel) {
  switch (riskLevel.toLowerCase()) {
    case 'high':
    case 'critical':
      return AppTheme.error;
    case 'medium':
      return AppTheme.warning;
    default:
      return AppTheme.success;
  }
}

Color _snapshotColor(String category) {
  switch (category) {
    case 'Drowsy':
      return const Color(0xFF8B5CF6);
    case 'Yawn':
      return AppTheme.warning;
    case 'Distraction':
      return AppTheme.error;
    case 'One Hand Off Wheel':
      return const Color(0xFFF59E0B);
    default:
      return AppTheme.accentBlue;
  }
}

String _formatLogTime(dynamic value) {
  final time = value is DateTime
      ? value
      : DateTime.tryParse(value?.toString() ?? '')?.toLocal();

  if (time == null) {
    return '--:--';
  }

  return DateFormat('HH:mm').format(time);
}

class _OverviewData {
  const _OverviewData({
    required this.totalVehicles,
    required this.onlineVehicles,
    required this.offlineVehicles,
    required this.onlineVehiclePercentage,
    required this.drowsyEventsToday,
    required this.distractionEventsToday,
    required this.highRiskDriverCount,
    required this.highRiskDriversSubtitle,
    required this.highRiskDriversTrendLabel,
    required this.latestAlerts,
    required this.highRiskDrivers,
    required this.recentEvents,
    required this.safetySnapshotCounts,
    required this.fleetStatus,
    required this.lastUpdatedLabel,
  });

  final int totalVehicles;
  final int onlineVehicles;
  final int offlineVehicles;
  final double onlineVehiclePercentage;
  final int drowsyEventsToday;
  final int distractionEventsToday;
  final int highRiskDriverCount;
  final String highRiskDriversSubtitle;
  final String highRiskDriversTrendLabel;
  final List<Map<String, dynamic>> latestAlerts;
  final List<Map<String, dynamic>> highRiskDrivers;
  final List<Map<String, dynamic>> recentEvents;
  final Map<String, int> safetySnapshotCounts;
  final _FleetStatus fleetStatus;
  final String lastUpdatedLabel;
}
