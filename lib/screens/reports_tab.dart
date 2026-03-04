import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:screenshot/screenshot.dart';
import '../models/category_model.dart';
import '../models/expense_model.dart';
import '../providers/expense_provider.dart';
import '../services/report_service.dart';

class ReportsTab extends StatefulWidget {
  const ReportsTab({super.key});

  @override
  State<ReportsTab> createState() => _ReportsTabState();
}

class _ReportsTabState extends State<ReportsTab> {
  final ScreenshotController _screenshotController = ScreenshotController();

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<ExpenseProvider>(context);
    final totals = provider.categoryTotals;
    final total = provider.totalExpense;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports'),
        actions: [
          IconButton(
            icon: const Icon(Icons.download_outlined),
            onPressed: () => _downloadReport(
              context,
              provider.filteredExpenses,
              total,
              provider.currentFilter.name,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildFilterPills(provider),
            const SizedBox(height: 16),
            _buildSectionTitle('Spending Trend'),
            const SizedBox(height: 12),
            Screenshot(
              controller: _screenshotController,
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: _buildBarChart(totals),
              ),
            ),
            const SizedBox(height: 18),
            _buildSectionTitle('Category Breakdown'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: _buildPieChart(totals),
            ),
            const SizedBox(height: 18),
            _buildInsightCard(totals, total),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPills(ExpenseProvider provider) {
    return Wrap(
      spacing: 10,
      children: FilterType.values.map((filter) {
        final selected = provider.currentFilter == filter;
        return ChoiceChip(
          label: Text(filter.name[0].toUpperCase() + filter.name.substring(1)),
          selected: selected,
          onSelected: (_) async {
            if (filter == FilterType.custom) {
              final range = await showDateRangePicker(
                context: context,
                firstDate: DateTime(2000),
                lastDate: DateTime.now(),
              );
              if (range != null) {
                provider.setFilter(FilterType.custom, range: range);
              }
            } else {
              provider.setFilter(filter);
            }
          },
        );
      }).toList(),
    );
  }

  Widget _buildBarChart(Map<Category, double> totals) {
    if (totals.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('No data for selected period')),
      );
    }

    final entries = totals.entries.toList();
    final maxVal = entries
        .map((e) => e.value)
        .fold<double>(0, (m, v) => v > m ? v : m);

    return SizedBox(
      height: 260,
      child: BarChart(
        BarChartData(
          maxY: maxVal * 1.2,
          alignment: BarChartAlignment.spaceAround,
          barTouchData: BarTouchData(enabled: true),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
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
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= entries.length) return const SizedBox();
                  return Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(entries[i].key.name.substring(0, 3)),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(entries.length, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: entries[i].value,
                  color: _categoryColor(entries[i].key),
                  borderRadius: BorderRadius.circular(6),
                  width: 18,
                ),
              ],
            );
          }),
        ),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
      ),
    );
  }

  Widget _buildPieChart(Map<Category, double> totals) {
    if (totals.isEmpty) {
      return const SizedBox(
        height: 220,
        child: Center(child: Text('No data for selected period')),
      );
    }

    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final total = entries.fold<double>(0, (sum, e) => sum + e.value);

    return Column(
      children: [
        SizedBox(
          height: 220,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 52,
              sections: entries.map((entry) {
                final pct = total == 0 ? 0 : (entry.value / total) * 100;
                return PieChartSectionData(
                  value: entry.value,
                  color: _categoryColor(entry.key),
                  title: '${pct.toStringAsFixed(0)}%',
                  radius: 62,
                  titleStyle: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                );
              }).toList(),
            ),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: entries.map((entry) {
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _categoryColor(entry.key),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 6),
                Text(entry.key.name),
              ],
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildInsightCard(Map<Category, double> totals, double total) {
    if (totals.isEmpty) {
      return _premiumCard(
        child: const Text('Start adding expenses to generate smart insights.'),
      );
    }

    final top = totals.entries.reduce((a, b) => a.value > b.value ? a : b);
    final pct = total == 0 ? 0 : (top.value / total) * 100;

    return _premiumCard(
      child: Row(
        children: [
          const Icon(Icons.auto_graph_rounded),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'You spend most on ${top.key.name} this period (${pct.toStringAsFixed(0)}%).',
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _premiumCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: child,
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
    );
  }

  Future<void> _downloadReport(
    BuildContext context,
    List<dynamic> expenses,
    double total,
    String filterName,
  ) async {
    final image = await _screenshotController.capture();
    if (context.mounted) {
      await ReportService.generateAndShareReport(
        title: 'Expense Report - $filterName',
        expenses: expenses.cast<Expense>(),
        total: total,
        chartImage: image,
      );
    }
  }

  Color _categoryColor(Category category) {
    switch (category) {
      case Category.food:
        return const Color(0xFFEF4444);
      case Category.travel:
        return const Color(0xFF3B82F6);
      case Category.bills:
        return const Color(0xFFF59E0B);
      case Category.shopping:
        return const Color(0xFF8B5CF6);
      case Category.entertainment:
        return const Color(0xFF06B6D4);
      case Category.health:
        return const Color(0xFF10B981);
      case Category.others:
        return const Color(0xFF64748B);
    }
  }
}
