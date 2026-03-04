import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';

class SavingsTab extends StatelessWidget {
  const SavingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);
    final targetController = TextEditingController(
      text: settings.savingsTarget > 0
          ? settings.savingsTarget.toStringAsFixed(0)
          : '',
    );
    final addController = TextEditingController();
    final log = settings.savingsLog.reversed.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Savings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _metricCard('Total Aim', settings.savingsTarget),
          const SizedBox(height: 12),
          _metricCard('Saved So Far', settings.savingsSoFar),
          const SizedBox(height: 12),
          _metricCard('Amount Left', settings.savingsLeft),
          const SizedBox(height: 20),
          const Text(
            'Set Savings Goal',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: targetController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Target amount',
              prefixText: '\u20B9',
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final value = double.tryParse(targetController.text);
                if (value == null || value < 0) return;
                await settings.setSavingsTarget(value);
              },
              child: const Text('Save Target'),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Add Saved Amount Manually',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: addController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Amount saved now',
              prefixText: '\u20B9',
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final value = double.tryParse(addController.text);
                if (value == null || value <= 0) return;
                await settings.addToSavings(value);
                addController.clear();
              },
              child: const Text('Add To Savings'),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              const Text(
                'Transaction Log',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const Spacer(),
              if (log.isNotEmpty)
                TextButton(
                  onPressed: () => settings.clearSavingsLog(),
                  child: const Text('Clear'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (log.isEmpty)
            const Text('No savings transactions yet.')
          else
            ...log.map((entry) {
              final parts = entry.split('|');
              final time = parts.isNotEmpty ? parts.first : '';
              final message = parts.length > 1 ? parts.sublist(1).join('|') : entry;
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.06),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      message,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      time,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
    );
  }

  Widget _metricCard(String label, double value) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 14)),
          const SizedBox(height: 6),
          Text(
            '\u20B9${value.toStringAsFixed(2)}',
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
