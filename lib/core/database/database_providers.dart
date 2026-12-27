import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/checkin/data/checkin_repository.dart';
import '../../features/settings/data/settings_repository.dart';
import '../utils/date_utils.dart';
import 'app_database.dart';

final watchAllCheckInsProvider = StreamProvider<List<CheckIn>>((ref) {
  final repo = ref.watch(checkinRepositoryProvider);
  return repo.watchAllCheckIns();
});

final watchAllSettingsProvider = StreamProvider<Map<String, String>>((ref) {
  final repo = ref.watch(settingsRepositoryProvider);
  return repo.watchAllSettings();
});

final watchTodayCheckInProvider = StreamProvider<CheckIn?>((ref) {
  final repo = ref.watch(checkinRepositoryProvider);
  return repo.watchCheckInByDate(AppDateUtils.todayIso);
});
