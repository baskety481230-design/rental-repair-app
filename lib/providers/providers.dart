import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/models.dart';
import '../data/repositories.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Override in main()');
});

final authRepositoryProvider = Provider<AuthRepository>((ref) => AuthRepository());
final repairRepositoryProvider = Provider<RepairRepository>((ref) => RepairRepository());
final chatRepositoryProvider = Provider<ChatRepository>((ref) => ChatRepository());
final notificationRepositoryProvider = Provider<NotificationRepository>((ref) => NotificationRepository());
final propertyRepositoryProvider = Provider<PropertyRepository>((ref) => PropertyRepository());
final contractRepositoryProvider = Provider<ContractRepository>((ref) => ContractRepository());
final invoiceRepositoryProvider = Provider<InvoiceRepository>((ref) => InvoiceRepository());
final inspectionRepositoryProvider = Provider<InspectionRepository>((ref) => InspectionRepository());

final authStateProvider = StreamProvider<AppUser?>((ref) {
  return ref.watch(authRepositoryProvider).watchUser();
});

final currentUserProvider = Provider<AppUser?>((ref) {
  return ref.watch(authStateProvider).value;
});

final repairsProvider = StreamProvider<List<RepairRequest>>((ref) {
  return ref.watch(repairRepositoryProvider).watchAll();
});

final ownerRepairsProvider = Provider<List<RepairRequest>>((ref) {
  final user = ref.watch(currentUserProvider);
  final repairs = ref.watch(repairsProvider).value ?? const [];
  if (user == null) return const [];
  return repairs.where((r) => r.ownerId == user.id).toList()
    ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
});

final repairByIdProvider = Provider.family<RepairRequest?, String>((ref, id) {
  final list = ref.watch(repairsProvider).value ?? const [];
  return list.where((r) => r.id == id).firstOrNull;
});

final chatThreadsProvider = StreamProvider<List<ChatThread>>((ref) {
  return ref.watch(chatRepositoryProvider).watchThreads();
});

final chatMessagesProvider = StreamProvider.family<List<ChatMessage>, String>((ref, threadId) {
  return ref.watch(chatRepositoryProvider).watchMessages(threadId);
});

final notificationsProvider = StreamProvider<List<AppNotification>>((ref) {
  return ref.watch(notificationRepositoryProvider).watchAll();
});

final unreadNotificationCountProvider = Provider<int>((ref) {
  final list = ref.watch(notificationsProvider).value ?? const [];
  return list.where((n) => !n.read).length;
});

const _themeKey = 'theme_mode';

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final prefs = ref.read(sharedPreferencesProvider);
    final saved = prefs.getString(_themeKey);
    return switch (saved) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
  }

  Future<void> set(ThemeMode mode) async {
    state = mode;
    final prefs = ref.read(sharedPreferencesProvider);
    await prefs.setString(_themeKey, mode.name);
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);
