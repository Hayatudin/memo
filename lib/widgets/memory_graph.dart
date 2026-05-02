import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/memory_item.dart';

class MemoryGraph extends StatefulWidget {
  final List<MemoryItem> items;

  const MemoryGraph({super.key, required this.items});

  @override
  State<MemoryGraph> createState() => _MemoryGraphState();
}

class _MemoryGraphState extends State<MemoryGraph>
    with SingleTickerProviderStateMixin {
  int _touchedIndex = -1;
  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _animation = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutCubic,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  /// Build 7-day data from the items list
  List<_DayData> _buildWeekData() {
    final now = DateTime.now();
    final List<_DayData> data = [];

    for (int i = 6; i >= 0; i--) {
      final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: i));
      final dayLabel = DateFormat('E').format(day); // Mon, Tue, ...
      final count = widget.items.where((item) {
        final d = item.createdAt;
        return d.year == day.year && d.month == day.month && d.day == day.day;
      }).length;
      data.add(_DayData(dayLabel, count.toDouble(), day));
    }

    return data;
  }

  /// Build category breakdown
  Map<String, int> _buildCategoryData() {
    final map = <String, int>{};
    for (final item in widget.items) {
      map[item.category] = (map[item.category] ?? 0) + 1;
    }
    // Sort descending by count
    final sorted = Map.fromEntries(
      map.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );
    return sorted;
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDarkMode(context);
    final weekData = _buildWeekData();
    final categoryData = _buildCategoryData();
    final totalMemories = widget.items.length;
    final thisWeekCount = weekData.fold<int>(0, (sum, d) => sum + d.count.toInt());

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Opacity(
          opacity: _animation.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - _animation.value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF141418) : Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppTheme.border(context)),
          boxShadow: dark
              ? null
              : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.06),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Header Row ──
            Row(
              children: [
                // Icon
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.neonGreen.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.insights_rounded,
                    color: AppTheme.neonGreen,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                // Stats
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$totalMemories',
                        style: TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.tp(context),
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        'Total Memories',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: AppTheme.ts(context),
                        ),
                      ),
                    ],
                  ),
                ),
                // Badge
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: dark
                        ? const Color(0xFF1E1E22)
                        : Colors.black.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppTheme.border(context)),
                  ),
                  child: Text(
                    'Last 7 days',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.tt(context),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 24),

            // ── Smooth Line Chart ──
            SizedBox(
              height: 180,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    horizontalInterval: _getInterval(weekData),
                    getDrawingHorizontalLine: (value) {
                      return FlLine(
                        color: (dark ? Colors.white : Colors.black).withOpacity(0.06),
                        strokeWidth: 1,
                      );
                    },
                  ),
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 32,
                        interval: _getInterval(weekData),
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: TextStyle(
                              fontSize: 11,
                              color: AppTheme.ts(context),
                              fontWeight: FontWeight.w500,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final idx = value.toInt();
                          if (idx < 0 || idx >= weekData.length) return const SizedBox();
                          final isToday = idx == weekData.length - 1;
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              weekData[idx].label,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
                                color: isToday
                                    ? AppTheme.tp(context)
                                    : AppTheme.ts(context),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: 6,
                  minY: 0,
                  maxY: _getMaxY(weekData),
                  lineTouchData: LineTouchData(
                    handleBuiltInTouches: true,
                    touchCallback: (event, response) {
                      if (event is FlTapUpEvent || event is FlLongPressMoveUpdate) {
                        if (response?.lineBarSpots != null &&
                            response!.lineBarSpots!.isNotEmpty) {
                          HapticFeedback.selectionClick();
                          setState(() {
                            _touchedIndex = response.lineBarSpots!.first.spotIndex;
                          });
                        }
                      }
                    },
                    touchTooltipData: LineTouchTooltipData(
                      getTooltipColor: (_) => dark
                          ? const Color(0xFF2A2A30)
                          : Colors.white,
                      tooltipRoundedRadius: 12,
                      tooltipPadding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 8),
                      getTooltipItems: (spots) {
                        return spots.map((spot) {
                          return LineTooltipItem(
                            '${spot.y.toInt()}',
                            TextStyle(
                              color: AppTheme.neonGreen,
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          );
                        }).toList();
                      },
                    ),
                  ),
                  lineBarsData: [
                    LineChartBarData(
                      spots: weekData
                          .asMap()
                          .entries
                          .map((e) => FlSpot(e.key.toDouble(), e.value.count))
                          .toList(),
                      isCurved: true,
                      curveSmoothness: 0.35,
                      preventCurveOverShooting: true,
                      color: AppTheme.neonGreen,
                      barWidth: 3,
                      isStrokeCapRound: true,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) {
                          final isTouched = index == _touchedIndex;
                          return FlDotCirclePainter(
                            radius: isTouched ? 6 : 3,
                            color: isTouched
                                ? AppTheme.neonGreen
                                : AppTheme.neonGreen.withOpacity(0.8),
                            strokeWidth: isTouched ? 2 : 0,
                            strokeColor: dark ? Colors.black : Colors.white,
                          );
                        },
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AppTheme.neonGreen.withOpacity(0.25),
                            AppTheme.neonGreen.withOpacity(0.0),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                duration: const Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              ),
            ),

            const SizedBox(height: 24),

            // ── Category Breakdown ──
            Text(
              'By Category',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppTheme.tp(context),
                letterSpacing: -0.2,
              ),
            ),
            const SizedBox(height: 14),
            ...categoryData.entries.take(5).map((entry) {
              final percent = totalMemories > 0
                  ? entry.value / totalMemories
                  : 0.0;
              return _buildCategoryBar(
                context,
                entry.key,
                entry.value,
                percent,
                dark,
              );
            }),
          ],
        ),
      ),
    );
  }

  Widget _buildCategoryBar(
    BuildContext context,
    String name,
    int count,
    double percent,
    bool dark,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                name,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppTheme.tt(context),
                ),
              ),
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.tp(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: percent,
              minHeight: 6,
              backgroundColor: (dark ? Colors.white : Colors.black).withOpacity(0.06),
              valueColor: AlwaysStoppedAnimation<Color>(
                AppTheme.neonGreen.withOpacity(0.8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  double _getMaxY(List<_DayData> data) {
    final maxVal = data.fold<double>(0, (prev, d) => d.count > prev ? d.count : prev);
    return maxVal < 1 ? 5 : (maxVal * 1.3).ceilToDouble();
  }

  double _getInterval(List<_DayData> data) {
    final maxY = _getMaxY(data);
    if (maxY <= 5) return 1;
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    return (maxY / 4).ceilToDouble();
  }
}

class _DayData {
  final String label;
  final double count;
  final DateTime date;

  _DayData(this.label, this.count, this.date);
}
