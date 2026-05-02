import 'dart:math' as math;
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../theme/app_theme.dart';
import '../models/memory_item.dart';

enum TimeInterval { day, week, month, threeMonths, year }

class MemoryScoreCard extends StatefulWidget {
  final List<MemoryItem> items;

  const MemoryScoreCard({super.key, required this.items});

  @override
  State<MemoryScoreCard> createState() => _MemoryScoreCardState();
}

class _MemoryScoreCardState extends State<MemoryScoreCard>
    with SingleTickerProviderStateMixin {
  TimeInterval _selectedInterval = TimeInterval.week;
  int _touchedIndex = -1;
  late AnimationController _animController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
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

  double _calculateScore() {
    final items = widget.items;
    if (items.isEmpty) return 0;

    final totalScore = math.min(items.length / 50.0, 1.0) * 30;
    final categories = items.map((e) => e.category).toSet();
    final diversityScore = math.min(categories.length / 6.0, 1.0) * 30;

    final now = DateTime.now();
    final weekAgo = now.subtract(const Duration(days: 7));
    final thisWeek = items.where((i) => i.createdAt.isAfter(weekAgo)).length;
    final weeklyScore = math.min(thisWeek / 10.0, 1.0) * 20;

    final hasText = items.any((i) => i.url == null && i.imageUrl == null);
    final hasLink = items.any((i) => i.url != null);
    final hasImage = items.any((i) => i.imageUrl != null);
    final typeCount = (hasText ? 1 : 0) + (hasLink ? 1 : 0) + (hasImage ? 1 : 0);
    final varietyScore = (typeCount / 3.0) * 20;

    return (totalScore + diversityScore + weeklyScore + varietyScore).clamp(0, 100);
  }

  _RateData _getRateData() {
    final now = DateTime.now();
    DateTime currentPeriodStart;
    DateTime previousPeriodStart;
    String periodText = "";

    switch (_selectedInterval) {
      case TimeInterval.day:
        currentPeriodStart = now.subtract(const Duration(days: 1));
        previousPeriodStart = now.subtract(const Duration(days: 2));
        periodText = "vs yesterday";
        break;
      case TimeInterval.week:
        currentPeriodStart = now.subtract(const Duration(days: 7));
        previousPeriodStart = now.subtract(const Duration(days: 14));
        periodText = "vs last week";
        break;
      case TimeInterval.month:
        currentPeriodStart = DateTime(now.year, now.month - 1, now.day);
        previousPeriodStart = DateTime(now.year, now.month - 2, now.day);
        periodText = "vs last month";
        break;
      case TimeInterval.threeMonths:
        currentPeriodStart = DateTime(now.year, now.month - 3, now.day);
        previousPeriodStart = DateTime(now.year, now.month - 6, now.day);
        periodText = "vs prev 3 months";
        break;
      case TimeInterval.year:
        currentPeriodStart = DateTime(now.year - 1, now.month, now.day);
        previousPeriodStart = DateTime(now.year - 2, now.month, now.day);
        periodText = "vs last year";
        break;
    }

    final currentCount = widget.items.where((i) => i.createdAt.isAfter(currentPeriodStart)).length;
    final previousCount = widget.items
        .where((i) => i.createdAt.isAfter(previousPeriodStart) && i.createdAt.isBefore(currentPeriodStart))
        .length;

    int percent = 0;
    if (previousCount == 0 && currentCount > 0) {
      percent = 100;
    } else if (previousCount > 0) {
      percent = (((currentCount - previousCount) / previousCount) * 100).round();
    }

    return _RateData(percent, periodText);
  }

  List<_GraphData> _getGraphData() {
    final now = DateTime.now();
    final List<_GraphData> data = [];

    switch (_selectedInterval) {
      case TimeInterval.day:
        for (int i = 5; i >= 0; i--) {
          final start = now.subtract(Duration(hours: (i + 1) * 4));
          final end = now.subtract(Duration(hours: i * 4));
          final count = widget.items.where((item) => item.createdAt.isAfter(start) && (item.createdAt.isBefore(end) || item.createdAt.isAtSameMomentAs(end))).length;
          data.add(_GraphData(DateFormat('ha').format(end).toLowerCase(), count.toDouble()));
        }
        break;
      case TimeInterval.week:
        for (int i = 6; i >= 0; i--) {
          final day = now.subtract(Duration(days: i));
          final count = widget.items.where((item) =>
              item.createdAt.year == day.year &&
              item.createdAt.month == day.month &&
              item.createdAt.day == day.day).length;
          data.add(_GraphData(DateFormat('E').format(day), count.toDouble()));
        }
        break;
      case TimeInterval.month:
        for (int i = 5; i >= 0; i--) {
          final start = now.subtract(Duration(days: (i + 1) * 5));
          final end = now.subtract(Duration(days: i * 5));
          final count = widget.items.where((item) => item.createdAt.isAfter(start) && (item.createdAt.isBefore(end) || item.createdAt.isAtSameMomentAs(end))).length;
          data.add(_GraphData(DateFormat('d MMM').format(end), count.toDouble()));
        }
        break;
      case TimeInterval.threeMonths:
        for (int i = 11; i >= 0; i--) {
          final start = now.subtract(Duration(days: (i + 1) * 7));
          final end = now.subtract(Duration(days: i * 7));
          final count = widget.items.where((item) => item.createdAt.isAfter(start) && (item.createdAt.isBefore(end) || item.createdAt.isAtSameMomentAs(end))).length;
          data.add(_GraphData('W${12 - i}', count.toDouble()));
        }
        break;
      case TimeInterval.year:
        for (int i = 11; i >= 0; i--) {
          final month = DateTime(now.year, now.month - i, 1);
          final count = widget.items.where((item) =>
              item.createdAt.year == month.year &&
              item.createdAt.month == month.month).length;
          data.add(_GraphData(DateFormat('MMM').format(month), count.toDouble()));
        }
        break;
    }
    return data;
  }

  double _getMaxY(List<_GraphData> data) {
    final maxVal = data.fold<double>(0, (prev, d) => d.count > prev ? d.count : prev);
    return maxVal < 1 ? 5 : (maxVal * 1.3).ceilToDouble();
  }

  double _getIntervalY(List<_GraphData> data) {
    final maxY = _getMaxY(data);
    if (maxY <= 5) return 1;
    if (maxY <= 10) return 2;
    if (maxY <= 20) return 5;
    return (maxY / 4).ceilToDouble();
  }

  Widget _buildTimeButton(BuildContext context, String label, TimeInterval interval) {
    final isSelected = _selectedInterval == interval;
    final dark = AppTheme.isDarkMode(context);

    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        setState(() {
          _selectedInterval = interval;
          _touchedIndex = -1;
          _animController.forward(from: 0.0);
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? (dark ? Colors.white : Colors.black)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? (dark ? Colors.black : Colors.white)
                : AppTheme.ts(context),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final dark = AppTheme.isDarkMode(context);
    final score = _calculateScore();
    final rateData = _getRateData();
    final graphData = _getGraphData();

    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        final animatedScore = score * _animation.value;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ── Top Row: Score & Rate (Left), Total Memories (Right) ──
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Left Side
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Memory Score',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.ts(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${animatedScore.toInt()}',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.tp(context),
                          letterSpacing: -1.0,
                          height: 1.0,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(
                            rateData.percent >= 0
                                ? Icons.arrow_upward_rounded
                                : Icons.arrow_downward_rounded,
                            color: rateData.percent >= 0
                                ? AppTheme.neonGreen
                                : Colors.redAccent,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${rateData.percent.abs()}%',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: rateData.percent >= 0
                                  ? AppTheme.neonGreen
                                  : Colors.redAccent,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            rateData.text,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                              color: AppTheme.ts(context),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  // Right Side: Total memory count
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        'Total Memories',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.ts(context),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.items.length}',
                        style: TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.tp(context),
                          letterSpacing: -0.5,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 24),

                  // ── Graph ──
                  SizedBox(
                    height: 100,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: _getIntervalY(graphData),
                          getDrawingHorizontalLine: (value) {
                            return FlLine(
                              color: (dark ? Colors.white : Colors.black)
                                  .withOpacity(0.04),
                              strokeWidth: 1,
                            );
                          },
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 28,
                              interval: graphData.length > 7 ? 2 : 1,
                              getTitlesWidget: (value, meta) {
                                final idx = value.toInt();
                                if (idx < 0 || idx >= graphData.length) {
                                  return const SizedBox();
                                }
                                final label = graphData[idx].label;
                                final isLast = idx == graphData.length - 1;
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: Text(
                                    label,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: isLast
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      color: isLast
                                          ? AppTheme.tp(context)
                                          : AppTheme.ts(context),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(show: false),
                        minX: 0,
                        maxX: (graphData.length - 1).toDouble(),
                        minY: 0,
                        maxY: _getMaxY(graphData),
                        lineTouchData: LineTouchData(
                          handleBuiltInTouches: true,
                          touchCallback: (event, response) {
                            if (event is FlTapUpEvent ||
                                event is FlLongPressMoveUpdate) {
                              if (response?.lineBarSpots != null &&
                                  response!.lineBarSpots!.isNotEmpty) {
                                HapticFeedback.selectionClick();
                                setState(() {
                                  _touchedIndex =
                                      response.lineBarSpots!.first.spotIndex;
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
                                  const TextStyle(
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
                            spots: graphData
                                .asMap()
                                .entries
                                .map((e) => FlSpot(
                                    e.key.toDouble(), e.value.count))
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
                                  strokeColor:
                                      dark ? Colors.black : Colors.white,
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

                  const SizedBox(height: 16),

                  // ── Date Selection ──
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildTimeButton(context, "1D", TimeInterval.day),
                      _buildTimeButton(context, "1W", TimeInterval.week),
                      _buildTimeButton(context, "1M", TimeInterval.month),
                      _buildTimeButton(context, "3M", TimeInterval.threeMonths),
                      _buildTimeButton(context, "1Y", TimeInterval.year),
                    ],
                  ),
                ],
              ),
        );
      },
    );
  }
}

class _RateData {
  final int percent;
  final String text;
  _RateData(this.percent, this.text);
}

class _GraphData {
  final String label;
  final double count;
  _GraphData(this.label, this.count);
}
