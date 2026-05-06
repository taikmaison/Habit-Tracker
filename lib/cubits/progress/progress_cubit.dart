import 'package:flutter_bloc/flutter_bloc.dart';
import '../../repositories/habit_repository.dart';
import 'progress_state.dart';

class ProgressCubit extends Cubit<ProgressState> {
  final HabitRepository _repo;

  ProgressCubit(this._repo) : super(ProgressInitial());

  Future<void> loadMonth(DateTime month) async {
    emit(ProgressLoading());
    try {
      final logs = await _repo.fetchLogsForMonth(month);
      emit(ProgressLoaded(logs: logs, month: month));
    } catch (e) {
      emit(ProgressError(e.toString()));
    }
  }
}
