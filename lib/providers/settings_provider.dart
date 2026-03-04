import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'dart:math' as math;
import 'package:intl/intl.dart';
import '../models/user_profile_model.dart';
import '../models/card_detail_model.dart';
import '../models/expense_model.dart';
import '../services/notification_service.dart';
import '../utils/theme.dart';

class SettingsProvider with ChangeNotifier {
  final Box _settingsBox = Hive.box('settings');
  final Box<UserProfile> _userBox = Hive.box<UserProfile>('userProfile');

  String get themeStyle =>
      _settingsBox.get('themeStyle', defaultValue: AppTheme.minimalLightKey);
  bool get isDarkMode => themeStyle == AppTheme.amoledBlackKey;
  bool get notificationsEnabled =>
      _settingsBox.get('notificationsEnabled', defaultValue: false);
  bool get appLockEnabled =>
      _settingsBox.get('appLockEnabled', defaultValue: false);
  bool get biometricEnabled =>
      _settingsBox.get('biometricEnabled', defaultValue: false);
  double get monthlyBudget =>
      (_settingsBox.get('monthlyBudget', defaultValue: 0.0) as num)
          .toDouble();
  double get savingsTarget =>
      (_settingsBox.get('savingsTarget', defaultValue: 0.0) as num).toDouble();
  double get savingsSoFar =>
      (_settingsBox.get('savingsSoFar', defaultValue: 0.0) as num).toDouble();
  double get savingsLeft => math.max(0, savingsTarget - savingsSoFar);
  String? get loginUsername => _settingsBox.get('loginUsername');
  String? get loginPassword => _settingsBox.get('loginPassword');
  bool get hasLoginCredentials =>
      (loginUsername?.isNotEmpty ?? false) && (loginPassword?.isNotEmpty ?? false);

  int get notificationHour =>
      _settingsBox.get('notificationHour', defaultValue: 20);
  int get notificationMinute =>
      _settingsBox.get('notificationMinute', defaultValue: 0);

  ThemeData get activeTheme => AppTheme.themeFromKey(themeStyle);
  List<String> get savingsLog {
    final raw = _settingsBox.get('savingsLog', defaultValue: <dynamic>[]);
    return List<String>.from(raw as List);
  }

  UserProfile? get userProfile {
    if (_userBox.isEmpty) {
      return null;
    }
    return _userBox.getAt(0);
  }

  void toggleTheme() {
    if (themeStyle == AppTheme.amoledBlackKey) {
      _settingsBox.put('themeStyle', AppTheme.minimalLightKey);
    } else {
      _settingsBox.put('themeStyle', AppTheme.amoledBlackKey);
    }
    notifyListeners();
  }

  Future<void> setThemeStyle(String key) async {
    await _settingsBox.put('themeStyle', key);
    notifyListeners();
  }

  Future<void> setMonthlyBudget(double value) async {
    await _settingsBox.put('monthlyBudget', value);
    notifyListeners();
  }

  Future<void> setSavingsTarget(double value) async {
    await _settingsBox.put('savingsTarget', value);
    await _appendSavingsLog('Target set to \u20B9${value.toStringAsFixed(2)}');
    notifyListeners();
  }

  Future<void> addToSavings(double value) async {
    if (value <= 0) return;
    await _settingsBox.put('savingsSoFar', savingsSoFar + value);
    await _appendSavingsLog('Manual add: +\u20B9${value.toStringAsFixed(2)}');
    notifyListeners();
  }

  Future<void> applyMonthlySavingsRollover(List<Expense> allExpenses) async {
    final now = DateTime.now();
    final currentKey = '${now.year}-${now.month.toString().padLeft(2, '0')}';
    final lastAppliedKey = _settingsBox.get('lastSavingsRolloverKey');

    if (lastAppliedKey == currentKey) return;
    if (lastAppliedKey == null) {
      await _settingsBox.put('lastSavingsRolloverKey', currentKey);
      return;
    }

    final previousMonthDate = DateTime(now.year, now.month - 1, 1);
    final previousMonthSpend = allExpenses
        .where(
          (e) =>
              e.date.year == previousMonthDate.year &&
              e.date.month == previousMonthDate.month,
        )
        .fold<double>(0, (sum, e) => sum + e.amount);

    final leftover = monthlyBudget - previousMonthSpend;
    if (leftover > 0) {
      await _settingsBox.put('savingsSoFar', savingsSoFar + leftover);
      await _appendSavingsLog(
        'Month-end rollover (${previousMonthDate.month}/${previousMonthDate.year}): +\u20B9${leftover.toStringAsFixed(2)}',
      );
    }

    await _settingsBox.put('lastSavingsRolloverKey', currentKey);
    notifyListeners();
  }

  Future<void> clearSavingsLog() async {
    await _settingsBox.put('savingsLog', <String>[]);
    notifyListeners();
  }

  Future<void> saveLoginCredentials({
    required String username,
    required String password,
  }) async {
    await _settingsBox.put('loginUsername', username);
    await _settingsBox.put('loginPassword', password);
    notifyListeners();
  }

  bool validateLogin({
    required String username,
    required String password,
  }) {
    return username == loginUsername && password == loginPassword;
  }

  bool validateSecretKey(String value) {
    final key = loginPassword ?? '';
    return value == key && key.isNotEmpty;
  }

  Future<void> _appendSavingsLog(String message) async {
    final now = DateFormat('dd MMM yyyy, hh:mm a').format(DateTime.now());
    final updated = [...savingsLog, '$now|$message'];
    await _settingsBox.put('savingsLog', updated);
  }

  Future<void> toggleAppLock(bool value) async {
    await _settingsBox.put('appLockEnabled', value);
    notifyListeners();
  }

  Future<void> toggleBiometric(bool value) async {
    await _settingsBox.put('biometricEnabled', value);
    notifyListeners();
  }

  void toggleNotifications(bool value) async {
    if (value) {
      final granted = await NotificationService.requestPermission();
      if (!granted) {
        notifyListeners();
        return;
      }
      await NotificationService.scheduleDailyReminder(
        notificationHour,
        notificationMinute,
      );
    } else {
      await NotificationService.cancelAll();
    }
    await _settingsBox.put('notificationsEnabled', value);
    notifyListeners();
  }

  Future<void> updateNotificationTime(int hour, int minute) async {
    await _settingsBox.put('notificationHour', hour);
    await _settingsBox.put('notificationMinute', minute);
    if (notificationsEnabled) {
      await NotificationService.scheduleDailyReminder(hour, minute);
    }
    notifyListeners();
  }

  Future<void> updateProfile({required String name, String? imagePath}) async {
    final profile = userProfile ?? UserProfile(name: name);
    profile.name = name;
    if (imagePath != null) {
      profile.profileImagePath = imagePath;
    }

    if (_userBox.isEmpty) {
      await _userBox.add(profile);
    } else {
      await profile.save();
    }
    notifyListeners();
  }

  Future<void> addCard(CardDetail card) async {
    final profile = userProfile;
    if (profile != null) {
      profile.cards.add(card);
      await profile.save();
      notifyListeners();
    }
  }

  Future<void> deleteCard(int index) async {
    final profile = userProfile;
    if (profile != null) {
      profile.cards.removeAt(index);
      await profile.save();
      notifyListeners();
    }
  }

  Future<void> resetData() async {
    await Hive.box<Expense>('expenses').clear();
    await _userBox.clear();
    await _settingsBox.clear();
    notifyListeners();
  }
}
