import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../workshots/mock/mock_data.dart';
import 'saved_state.dart';

class SavedCubit extends Cubit<SavedState> {
  SavedCubit()
      : super(SavedLoaded(items: MockWorkshotsData.workshots));

  void toggleLayout() {
    if (state is SavedLoaded) {
      final s = state as SavedLoaded;
      emit(s.copyWith(isGrid: !s.isGrid));
    }
  }

  void unsave(String id) {
    if (state is SavedLoaded) {
      final s = state as SavedLoaded;
      emit(s.copyWith(items: s.items.where((w) => w.id != id).toList()));
    }
  }
}
