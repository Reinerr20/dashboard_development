import 'dart:math' as math;
import 'package:flutter/material.dart';

void main() {
  runApp(const FleetDashboardApp());
}

class FleetDashboardApp extends StatelessWidget {
  const FleetDashboardApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Fleet Dashboard',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.pageBg,
        fontFamily: 'Inter',
      ),
      home: const DrowsinessReportPage(),
    );
  }
}

class AppColors {
  static const Color pageBg = Color(0xFF171C27);
  static const Color sidebarBg = Color(0xFF20242F);
  static const Color topBarBg = Color(0xFF2A2E39);
  static const Color cardBg = Color(0xFF2A2E39);
  static const Color cardBg2 = Color(0xFF262B35);
  static const Color border = Color(0xFF363C48);
  static const Color textPrimary = Color(0xFFF4F5F7);
  static const Color textSecondary = Color(0xFFB9BEC9);
  static const Color textMuted = Color(0xFF8E95A4);
  static const Color blue = Color(0xFF0A84FF);
  static const Color green = Color(0xFF43C553);
  static const Color lime = Color(0xFF79D04C);
  static const Color yellow = Color(0xFFFFC64D);
  static const Color orange = Color(0xFFFF9C3D);
  static const Color red = Color(0xFFFF4D4F);
  static const Color purple = Color(0xFF8F6BFF);
}

class DrowsinessReportPage extends StatelessWidget {
  const DrowsinessReportPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: const [
            FleetSidebar(),
            Expanded(
              child: Column(
                children: [
                  FleetTopBar(),
                  Expanded(
                    child: SingleChildScrollView(
                      padding: EdgeInsets.fromLTRB(18, 18, 18, 18),
                      child: DrowsinessContent(),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class FleetSidebar extends StatelessWidget {
  const FleetSidebar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 68,
      color: AppColors.sidebarBg,
      child: Column(
        children: const [
          SizedBox(height: 4),
          _SidebarLogo(),
          SizedBox(height: 4),
          _SidebarItem(icon: Icons.grid_view_rounded, label: 'Dashboard'),
          _SidebarItem(icon: Icons.local_shipping_rounded, label: 'Vehicles'),
          _SidebarItem(icon: Icons.person_rounded, label: 'Drivers'),
          _SidebarItem(icon: Icons.shield_outlined, label: 'Safety'),
          _SidebarItem(
            icon: Icons.bar_chart_rounded,
            label: 'Reports',
            selected: true,
          ),
          _SidebarItem(icon: Icons.settings_rounded, label: 'Settings'),
          Spacer(),
          Padding(
            padding: EdgeInsets.only(bottom: 10),
            child: Icon(Icons.help_outline_rounded, color: Color(0xFFC7CBD4), size: 20),
          ),
        ],
      ),
    );
  }
}

class _SidebarLogo extends StatelessWidget {
  const _SidebarLogo();

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 86,
      width: double.infinity,
      color: const Color(0xFF242935),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(Icons.local_shipping_rounded, color: AppColors.blue, size: 28),
          SizedBox(height: 6),
          Text(
            'fleet_dashboard',
            style: TextStyle(
              color: Color(0xFFE5E7EB),
              fontSize: 8.5,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _SidebarItem extends StatelessWidget {
  const _SidebarItem({
    required this.icon,
    required this.label,
    this.selected = false,
  });

  final IconData icon;
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: selected ? const Color(0xFF1E2230) : Colors.transparent,
      child: Stack(
        children: [
          if (selected)
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: Container(width: 3, color: AppColors.blue),
            ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Column(
              children: [
                Icon(
                  icon,
                  size: 22,
                  color: selected ? AppColors.blue : const Color(0xFFD7DAE0),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? AppColors.blue : const Color(0xFFD7DAE0),
                    fontSize: 10.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class FleetTopBar extends StatelessWidget {
  const FleetTopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 74,
      padding: const EdgeInsets.fromLTRB(26, 14, 18, 14),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.topBarBg,
          borderRadius: BorderRadius.circular(16),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Row(
          children: [
            const Text(
              'Fleet Management',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 22),
            Expanded(
              child: Container(
                height: 34,
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2230),
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: const [
                    Icon(Icons.search_rounded, size: 19, color: AppColors.textMuted),
                    SizedBox(width: 8),
                    Text(
                      'Search...',
                      style: TextStyle(
                        color: AppColors.textMuted,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 18),
            Stack(
              clipBehavior: Clip.none,
              children: [
                const Icon(Icons.notifications_none_rounded, color: Colors.white, size: 22),
                Positioned(
                  right: -2,
                  top: -1,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.red,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(width: 20),
            const Text(
              '10:09',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DrowsinessContent extends StatelessWidget {
  const DrowsinessContent({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: const [
        Text(
          'Drowsiness Report',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 16),
        ReportFilterBar(),
        SizedBox(height: 14),
        StatsRow(),
        SizedBox(height: 14),
        SizedBox(
          height: 330,
          child: Row(
            children: [
              Expanded(flex: 52, child: DrowsinessMapCard()),
              SizedBox(width: 14),
              Expanded(flex: 48, child: DrowsinessByHourCard()),
            ],
          ),
        ),
        SizedBox(height: 14),
        SizedBox(
          height: 310,
          child: RecentEventLogCard(),
        ),
      ],
    );
  }
}

class ReportFilterBar extends StatelessWidget {
  const ReportFilterBar({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            height: 40,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            decoration: BoxDecoration(
              color: const Color(0xFF202531),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: const [
                Icon(Icons.calendar_month_rounded, size: 18, color: AppColors.textSecondary),
                SizedBox(width: 10),
                Text(
                  'Last 7 Days (May 12 – May 18, 2025)',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: AppColors.textSecondary),
              ],
            ),
          ),
          const Spacer(),
          const _ToolbarButton(icon: Icons.picture_as_pdf_outlined, label: 'Export PDF'),
          const SizedBox(width: 10),
          const _ToolbarButton(icon: Icons.download_rounded, label: 'Export CSV'),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    required this.icon,
    required this.label,
  });

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF202531),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textPrimary),
          const SizedBox(width: 8),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textPrimary,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class StatsRow extends StatelessWidget {
  const StatsRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: const [
        Expanded(
          child: StatCard(
            title: 'Total Drowsy Events',
            value: '152',
            deltaText: '18% vs previous 7 days',
            deltaColor: AppColors.green,
            icon: Icons.nightlight_round,
            accentColor: AppColors.blue,
            sparkData: [8, 10, 9, 14, 18, 16, 11, 10, 12, 15, 13, 12],
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: StatCard(
            title: 'High-Severity Events',
            value: '28',
            deltaText: '27% vs previous 7 days',
            deltaColor: AppColors.red,
            icon: Icons.warning_amber_rounded,
            accentColor: AppColors.red,
            sparkData: [4, 3, 5, 6, 8, 6, 4, 3, 5, 6, 5, 4],
          ),
        ),
        SizedBox(width: 14),
        Expanded(
          child: StatCard(
            title: 'Drivers Affected',
            value: '34',
            deltaText: '12% vs previous 7 days',
            deltaColor: AppColors.green,
            icon: Icons.group_outlined,
            accentColor: AppColors.purple,
            sparkData: [5, 7, 8, 7, 9, 10, 8, 7, 8, 9, 8, 7],
          ),
        ),
      ],
    );
  }
}

class StatCard extends StatelessWidget {
  const StatCard({
    super.key,
    required this.title,
    required this.value,
    required this.deltaText,
    required this.deltaColor,
    required this.icon,
    required this.accentColor,
    required this.sparkData,
  });

  final String title;
  final String value;
  final String deltaText;
  final Color deltaColor;
  final IconData icon;
  final Color accentColor;
  final List<double> sparkData;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Row(
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: accentColor.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: accentColor, size: 28),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.textMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  deltaText,
                  style: TextStyle(
                    color: deltaColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(
            width: 86,
            height: 42,
            child: CustomPaint(
              painter: SparklinePainter(
                data: sparkData,
                lineColor: accentColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class SparklinePainter extends CustomPainter {
  SparklinePainter({
    required this.data,
    required this.lineColor,
  });

  final List<double> data;
  final Color lineColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (data.isEmpty) return;

    final minVal = data.reduce(math.min);
    final maxVal = data.reduce(math.max);
    final range = (maxVal - minVal) == 0 ? 1.0 : (maxVal - minVal);

    final path = Path();
    for (int i = 0; i < data.length; i++) {
      final x = i * size.width / (data.length - 1);
      final y = size.height - ((data[i] - minVal) / range) * (size.height - 4) - 2;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant SparklinePainter oldDelegate) {
    return oldDelegate.data != data || oldDelegate.lineColor != lineColor;
  }
}

class DrowsinessMapCard extends StatelessWidget {
  const DrowsinessMapCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: SimpleMapPainter(),
              ),
            ),
            Positioned(
              left: 16,
              top: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.25),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Text(
                  'Drowsiness Event Map',
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const Positioned(left: 38, top: 80, child: HeatMarker(count: '24', color: AppColors.red, size: 68)),
            const Positioned(left: 214, top: 148, child: HeatMarker(count: '15', color: AppColors.yellow, size: 54)),
            const Positioned(left: 460, top: 125, child: HeatMarker(count: '27', color: AppColors.red, size: 70)),
            const Positioned(left: 315, top: 52, child: HeatMarker(count: '18', color: AppColors.orange, size: 50)),
            const Positioned(left: 88, top: 220, child: HeatMarker(count: '12', color: AppColors.yellow, size: 46)),
            const Positioned(left: 450, top: 242, child: HeatMarker(count: '10', color: AppColors.yellow, size: 42)),
            Positioned(
              left: 16,
              bottom: 16,
              child: Container(
                width: 110,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xCC1E2230),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Event Density',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      height: 10,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        gradient: const LinearGradient(
                          colors: [AppColors.yellow, AppColors.orange, AppColors.red],
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Row(
                      children: [
                        Text('Low', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                        Spacer(),
                        Text('High', style: TextStyle(color: AppColors.textMuted, fontSize: 9)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HeatMarker extends StatelessWidget {
  const HeatMarker({
    super.key,
    required this.count,
    required this.color,
    this.size = 60,
  });

  final String count;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            color.withOpacity(0.55),
            color.withOpacity(0.16),
            Colors.transparent,
          ],
          stops: const [0.0, 0.45, 1.0],
        ),
      ),
      child: Center(
        child: Container(
          width: size * 0.38,
          height: size * 0.38,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: color.withOpacity(0.3),
            border: Border.all(color: color, width: 1.4),
          ),
          alignment: Alignment.center,
          child: Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            ),
          ),
        ),
      ),
    );
  }
}

class SimpleMapPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final bg = Paint()..color = const Color(0xFFDDDDD7);
    canvas.drawRect(Offset.zero & size, bg);

    final random = math.Random(1);

    final roadPaint = Paint()
      ..color = const Color(0xFFE36D8C)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;

    final roadPaint2 = Paint()
      ..color = const Color(0xFF9BC4E3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;

    for (int i = 0; i < 12; i++) {
      final path = Path();
      final yBase = random.nextDouble() * size.height;
      path.moveTo(0, yBase);
      for (double x = 0; x < size.width; x += 50) {
        path.lineTo(x, yBase + math.sin((x / 60) + i) * 20);
      }
      canvas.drawPath(path, i.isEven ? roadPaint : roadPaint2);
    }

    for (int i = 0; i < 10; i++) {
      final path = Path();
      final xBase = random.nextDouble() * size.width;
      path.moveTo(xBase, 0);
      for (double y = 0; y < size.height; y += 50) {
        path.lineTo(xBase + math.cos((y / 60) + i) * 18, y);
      }
      canvas.drawPath(path, i.isEven ? roadPaint2 : roadPaint);
    }

    final cityLabels = <MapEntry<String, Offset>>[
      MapEntry('Bekasi', Offset(size.width * 0.45, size.height * 0.30)),
      MapEntry('Tambun', Offset(size.width * 0.57, size.height * 0.36)),
      MapEntry('Cikarang', Offset(size.width * 0.72, size.height * 0.42)),
      MapEntry('Setu', Offset(size.width * 0.53, size.height * 0.62)),
      MapEntry('Karawang', Offset(size.width * 0.86, size.height * 0.46)),
      MapEntry('Rengasdengklok', Offset(size.width * 0.86, size.height * 0.10)),
      MapEntry('Purwakarta', Offset(size.width * 0.82, size.height * 0.80)),
    ];

    for (final entry in cityLabels) {
      final painter = TextPainter(
        text: TextSpan(
          text: entry.key,
          style: const TextStyle(
            color: Color(0xFF616772),
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      painter.paint(canvas, entry.value);
    }

    final vignette = Paint()
      ..shader = LinearGradient(
        colors: [
          Colors.white.withOpacity(0.0),
          Colors.black.withOpacity(0.12),
        ],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Offset.zero & size);

    canvas.drawRect(Offset.zero & size, vignette);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class DrowsinessByHourCard extends StatelessWidget {
  const DrowsinessByHourCard({super.key});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.green.withOpacity(0.16),
                ),
                child: const Icon(Icons.speed_rounded, color: AppColors.green, size: 18),
              ),
              const SizedBox(width: 10),
              const Text(
                'Drowsy Events by Hour',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Row(
                children: const [
                  Text('Low', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                  SizedBox(width: 8),
                  _LegendCell(color: Color(0xFF335F33)),
                  _LegendCell(color: Color(0xFF5D8A34)),
                  _LegendCell(color: Color(0xFF99BE32)),
                  _LegendCell(color: Color(0xFFF0C533)),
                  _LegendCell(color: Color(0xFFFF9C3D)),
                  SizedBox(width: 4),
                  Text('High', style: TextStyle(color: AppColors.textMuted, fontSize: 11)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Expanded(child: HourHeatmap()),
          const SizedBox(height: 10),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: 10),
          Row(
            children: const [
              Icon(Icons.schedule_rounded, size: 14, color: AppColors.textMuted),
              SizedBox(width: 6),
              Text(
                'All times shown in local time',
                style: TextStyle(
                  color: AppColors.textMuted,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LegendCell extends StatelessWidget {
  const _LegendCell({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 14,
      height: 14,
      margin: const EdgeInsets.only(right: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
    );
  }
}

class HourHeatmap extends StatelessWidget {
  const HourHeatmap({super.key});

  static const List<String> days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

  Color _cellColor(double value) {
    if (value > 0.85) return const Color(0xFFFF9C3D);
    if (value > 0.70) return const Color(0xFFF0C533);
    if (value > 0.55) return const Color(0xFF99BE32);
    if (value > 0.35) return const Color(0xFF5D8A34);
    return const Color(0xFF335F33);
    }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: Column(
            children: List.generate(days.length, (row) {
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 40,
                        child: Text(
                          days[row],
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Row(
                          children: List.generate(24, (hour) {
                            final noonPeak = math.exp(-math.pow((hour - 14) / 4.0, 2));
                            final morning = 0.35 * math.exp(-math.pow((hour - 9) / 3.0, 2));
                            final evening = 0.25 * math.exp(-math.pow((hour - 18) / 3.5, 2));
                            final dayFactor = [0.90, 0.82, 0.86, 0.78, 0.72][row];
                            final value = ((noonPeak + morning + evening) * dayFactor).clamp(0.0, 1.0);

                            return Expanded(
                              child: Container(
                                margin: const EdgeInsets.symmetric(horizontal: 2),
                                decoration: BoxDecoration(
                                  color: _cellColor(value),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            );
                          }),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            const SizedBox(width: 40),
            Expanded(
              child: Row(
                children: List.generate(24, (hour) {
                  return Expanded(
                    child: Center(
                      child: hour % 3 == 0
                          ? Text(
                              hour.toString().padLeft(2, '0'),
                              style: const TextStyle(
                                color: AppColors.textMuted,
                                fontSize: 10,
                              ),
                            )
                          : const SizedBox.shrink(),
                    ),
                  );
                }),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        const Text(
          'Hour of Day',
          style: TextStyle(
            color: AppColors.textMuted,
            fontSize: 11,
          ),
        ),
      ],
    );
  }
}

class RecentEventLogCard extends StatelessWidget {
  const RecentEventLogCard({super.key});

  static const List<DriverEvent> events = [
    DriverEvent(
      time: 'May 18, 2025 09:42 AM',
      driver: 'Bahrudin',
      vehicleId: 'B 7041 UDB',
      severity: 'High',
      location: 'Tol Jakarta–Cikampek KM 47, Cikarang',
      severityColor: AppColors.red,
    ),
    DriverEvent(
      time: 'May 18, 2025 09:15 AM',
      driver: 'Gito',
      vehicleId: 'B 9993 XYZ',
      severity: 'Medium',
      location: 'Tol Jakarta–Cikampek KM 34, Bekasi',
      severityColor: AppColors.orange,
    ),
    DriverEvent(
      time: 'May 18, 2025 08:03 AM',
      driver: 'Budi',
      vehicleId: 'B 1111 UOB',
      severity: 'High',
      location: 'Tol Jakarta–Cikampek KM 59, Karawang',
      severityColor: AppColors.red,
    ),
    DriverEvent(
      time: 'May 18, 2025 07:22 AM',
      driver: 'Agus',
      vehicleId: 'B 1234 ABC',
      severity: 'Low',
      location: 'Jl. Raya Cikarang–Cibarusah, Cibarusah',
      severityColor: AppColors.yellow,
    ),
    DriverEvent(
      time: 'May 18, 2025 06:55 AM',
      driver: 'Slamet',
      vehicleId: 'B 5678 DEF',
      severity: 'Medium',
      location: 'Tol Jakarta–Cikampek KM 19, Tambun',
      severityColor: AppColors.orange,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Row(
            children: [
              const Text(
                'Recent Event Log',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const Spacer(),
              Container(
                height: 36,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFF202531),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: const [
                    Text(
                      'View All Events',
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(width: 6),
                    Icon(Icons.chevron_right_rounded, size: 18),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _EventHeader(),
          const Divider(color: AppColors.border, height: 18),
          Expanded(
            child: Column(
              children: events
                  .map((event) => Expanded(child: EventRow(event: event)))
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class DriverEvent {
  const DriverEvent({
    required this.time,
    required this.driver,
    required this.vehicleId,
    required this.severity,
    required this.location,
    required this.severityColor,
  });

  final String time;
  final String driver;
  final String vehicleId;
  final String severity;
  final String location;
  final Color severityColor;
}

class _EventHeader extends StatelessWidget {
  const _EventHeader();

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(
      color: AppColors.textMuted,
      fontSize: 12,
      fontWeight: FontWeight.w600,
    );

    return const Row(
      children: [
        Expanded(flex: 22, child: Text('Time', style: style)),
        Expanded(flex: 16, child: Text('Driver', style: style)),
        Expanded(flex: 14, child: Text('Vehicle ID', style: style)),
        Expanded(flex: 14, child: Text('Severity', style: style)),
        Expanded(flex: 30, child: Text('Location', style: style)),
        SizedBox(width: 24),
      ],
    );
  }
}

class EventRow extends StatelessWidget {
  const EventRow({super.key, required this.event});

  final DriverEvent event;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          flex: 22,
          child: Text(
            event.time,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
        Expanded(
          flex: 16,
          child: Row(
            children: [
              DriverAvatar(name: event.driver),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  event.driver,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 14,
          child: Text(
            event.vehicleId,
            style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
          ),
        ),
        Expanded(
          flex: 14,
          child: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: event.severityColor,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  event.severity,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: event.severityColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          flex: 30,
          child: Row(
            children: [
              const Icon(Icons.location_on_outlined, size: 15, color: AppColors.textMuted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  event.location,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.textSecondary, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(
          width: 24,
          child: Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class DriverAvatar extends StatelessWidget {
  const DriverAvatar({super.key, required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final bg = [
      const Color(0xFF3385FF),
      const Color(0xFF4A5A70),
      const Color(0xFF218C74),
      const Color(0xFF7F8FA6),
    ][name.length % 4];

    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
      ),
      alignment: Alignment.center,
      child: Text(
        name.substring(0, 1),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: AppColors.cardBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border.withOpacity(0.65)),
      ),
      child: child,
    );
  }
}