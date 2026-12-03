import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../models/list_details.dart';

/// Frame 08: Donut chart summarizing Pending, Done, and Scheduled calls.
class ListStatsChart extends StatelessWidget {
  final ListDetails details;

  const ListStatsChart({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    final total = details.totalCalls;
    if (total == 0) {
      return SizedBox(
        height: 220,
        child: Center(
          child: Container(
            width: 160,
            height: 160,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.donutInnerCircle,
              border: Border.all(color: AppColors.cardBorder, width: 24),
            ),
            alignment: Alignment.center,
            child: const Text(
              '0 Calls',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 230,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 108,
            height: 108,
            decoration: const BoxDecoration(
              color: AppColors.donutInnerCircle,
              shape: BoxShape.circle,
            ),
          ),
          PieChart(
            PieChartData(
              centerSpaceRadius: 56,
              sectionsSpace: 6,
              startDegreeOffset: -90,
              sections: [
                PieChartSectionData(
                  value: details.called.toDouble(),
                  color: AppColors.doneChart,
                  radius: 36,
                  showTitle: false,
                ),
                PieChartSectionData(
                  value: details.rescheduled.toDouble(),
                  color: AppColors.scheduleChart,
                  radius: 32,
                  showTitle: false,
                ),
                PieChartSectionData(
                  value: details.pending.toDouble(),
                  color: AppColors.pendingChart,
                  radius: 32,
                  showTitle: false,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
