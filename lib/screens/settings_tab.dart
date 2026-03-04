import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/card_detail_model.dart';
import '../providers/settings_provider.dart';
import '../utils/theme.dart';

class SettingsTab extends StatelessWidget {
  const SettingsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = Provider.of<SettingsProvider>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 120),
        children: [
          _sectionCard(
            context,
            title: 'Profile',
            child: _buildProfileSection(context, settings),
          ),
          const SizedBox(height: 14),
          _sectionCard(
            context,
            title: 'Appearance',
            child: Column(
              children: [
                _themeTile(
                  context,
                  settings,
                  label: 'Minimal Light',
                  value: AppTheme.minimalLightKey,
                ),
                _themeTile(
                  context,
                  settings,
                  label: 'AMOLED Black',
                  value: AppTheme.amoledBlackKey,
                ),
                _themeTile(
                  context,
                  settings,
                  label: 'Soft Finance',
                  value: AppTheme.softFinanceKey,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionCard(
            context,
            title: 'Notifications',
            child: Column(
              children: [
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Daily Reminders'),
                  subtitle: const Text('Get notified to track your expenses'),
                  value: settings.notificationsEnabled,
                  onChanged: settings.toggleNotifications,
                ),
                if (settings.notificationsEnabled)
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Reminder Time'),
                    subtitle: Text(
                      '${settings.notificationHour.toString().padLeft(2, '0')}:${settings.notificationMinute.toString().padLeft(2, '0')}',
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => _showTimePicker(context, settings),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionCard(
            context,
            title: 'Data',
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.credit_card_rounded),
                  title: const Text('Cards'),
                  subtitle: const Text('Protected information'),
                  onTap: () async {
                    final ok = await _askSecretKey(context, settings);
                    if (!ok) return;
                    if (!context.mounted) return;
                    _showCardsDialog(context, settings);
                  },
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.account_balance_wallet_outlined),
                  title: const Text('Edit Monthly Amount'),
                  subtitle: Text(
                    settings.monthlyBudget > 0
                        ? '\u20B9${settings.monthlyBudget.toStringAsFixed(2)}'
                        : 'Not set',
                  ),
                  onTap: () => _showBudgetDialog(context, settings),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text(
                    'Reset History',
                    style: TextStyle(color: Colors.red, fontWeight: FontWeight.w700),
                  ),
                  onTap: () async {
                    final ok = await _askSecretKey(context, settings);
                    if (!ok) return;
                    if (!context.mounted) return;
                    _showResetConfirmation(context, settings);
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _themeTile(
    BuildContext context,
    SettingsProvider settings, {
    required String label,
    required String value,
  }) {
    final selected = settings.themeStyle == value;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      trailing: selected
          ? const Icon(Icons.check_circle, color: AppTheme.primaryColor)
          : const Icon(Icons.radio_button_unchecked),
      onTap: () => settings.setThemeStyle(value),
    );
  }

  Widget _buildProfileSection(BuildContext context, SettingsProvider settings) {
    final user = settings.userProfile;
    final picker = ImagePicker();

    return Column(
      children: [
        GestureDetector(
          onTap: () async {
            final pickedFile = await picker.pickImage(source: ImageSource.gallery);
            if (pickedFile != null) {
              settings.updateProfile(
                name: user?.name ?? 'User',
                imagePath: pickedFile.path,
              );
            }
          },
          child: CircleAvatar(
            radius: 42,
            backgroundColor: Colors.grey.withValues(alpha: 0.18),
            backgroundImage: (user?.profileImagePath != null)
                ? FileImage(File(user!.profileImagePath!))
                : null,
            child: (user?.profileImagePath == null)
                ? const Icon(Icons.camera_alt, size: 30)
                : null,
          ),
        ),
        const SizedBox(height: 12),
        InkWell(
          onTap: () => _showEditNameDialog(context, settings),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                user?.name ?? 'Set Name',
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.edit, size: 18),
            ],
          ),
        ),
      ],
    );
  }

  Future<bool> _askSecretKey(
    BuildContext context,
    SettingsProvider settings,
  ) async {
    final keyController = TextEditingController();
    bool isValid = false;

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Secret Key Required'),
        content: TextField(
          controller: keyController,
          obscureText: true,
          decoration: const InputDecoration(
            hintText: 'Please the enter the secret key before you access the information',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              isValid = settings.validateSecretKey(keyController.text.trim());
              Navigator.pop(ctx);
            },
            child: const Text('Verify'),
          ),
        ],
      ),
    );

    if (!isValid && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect secret key.')),
      );
    }
    return isValid;
  }

  void _showCardsDialog(BuildContext context, SettingsProvider settings) {
    final user = settings.userProfile;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Saved Cards'),
        content: SizedBox(
          width: 420,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (user == null || user.cards.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: Text('No cards saved.'),
                  )
                else
                  ...user.cards.asMap().entries.map((entry) {
                    return ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(entry.value.cardName),
                      subtitle: Text(
                        'Number: ${entry.value.cardNumber}\nExpiry: ${entry.value.expiryDate}   CVV: ${entry.value.cvv}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline, color: Colors.red),
                        onPressed: () {
                          settings.deleteCard(entry.key);
                          Navigator.pop(ctx);
                          _showCardsDialog(context, settings);
                        },
                      ),
                    );
                  }),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      _showAddCardDialog(context, settings);
                    },
                    child: const Text('Add New Card'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showEditNameDialog(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController(text: settings.userProfile?.name);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Name'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: 'Your name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                settings.updateProfile(name: controller.text.trim());
                Navigator.pop(context);
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showAddCardDialog(BuildContext context, SettingsProvider settings) {
    final nameController = TextEditingController();
    final numberController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Card'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Card Name'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: numberController,
                decoration: const InputDecoration(labelText: 'Card Number (12 digits)'),
                keyboardType: TextInputType.number,
                maxLength: 12,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: expiryController,
                decoration: const InputDecoration(labelText: 'Expiry (MM/YY)'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: cvvController,
                decoration: const InputDecoration(labelText: 'CVV'),
                keyboardType: TextInputType.number,
                maxLength: 3,
                obscureText: true,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final number = numberController.text.trim();
              final cvv = cvvController.text.trim();
              if (nameController.text.trim().isNotEmpty &&
                  number.length == 12 &&
                  expiryController.text.trim().isNotEmpty &&
                  cvv.length == 3) {
                settings.addCard(
                  CardDetail(
                    cardName: nameController.text.trim(),
                    cardNumber: number,
                    expiryDate: expiryController.text.trim(),
                    cvv: cvv,
                  ),
                );
                Navigator.pop(context);
              }
            },
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showResetConfirmation(BuildContext context, SettingsProvider settings) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset History?'),
        content: const Text('This will delete expenses, profile, and settings.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              settings.resetData();
              Navigator.pop(context);
            },
            child: const Text('Reset', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showBudgetDialog(BuildContext context, SettingsProvider settings) {
    final controller = TextEditingController(
      text: settings.monthlyBudget > 0
          ? settings.monthlyBudget.toStringAsFixed(0)
          : '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Monthly Amount'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            prefixText: '\u20B9',
            hintText: 'Enter amount',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              final value = double.tryParse(controller.text);
              if (value == null || value <= 0) return;
              await settings.setMonthlyBudget(value);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showTimePicker(BuildContext context, SettingsProvider settings) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: settings.notificationHour,
        minute: settings.notificationMinute,
      ),
    );
    if (picked != null) {
      settings.updateNotificationTime(picked.hour, picked.minute);
    }
  }
}
