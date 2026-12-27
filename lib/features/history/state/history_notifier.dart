import 'package:riverpod_annotation/riverpod_annotation.dart';
import '../../../../core/database/app_database.dart';
import '../../../../core/database/database_providers.dart';
import '../../checkin/data/checkin_repository.dart';

part 'history_notifier.g.dart';

class HistoryState {
  final List<CheckIn> checkIns;

  const HistoryState({required this.checkIns});
}

@riverpod
class HistoryNotifier extends _$HistoryNotifier {
  @override
  Future<HistoryState> build() async {
    final list = await ref.watch(watchAllCheckInsProvider.future);
    return HistoryState(checkIns: list);
  }

  Future<void> deleteCheckInByDate(String isoDate) async {
    final repo = ref.read(checkinRepositoryProvider);
    await repo.deleteCheckInByDate(isoDate);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}
