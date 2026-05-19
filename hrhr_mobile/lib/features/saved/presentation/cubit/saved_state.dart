import '../../../workshots/models/workshot_model.dart';

abstract class SavedState {}

class SavedLoaded extends SavedState {
  SavedLoaded({required this.items, this.isGrid = true});

  final List<WorkshotModel> items;
  final bool isGrid;

  SavedLoaded copyWith({List<WorkshotModel>? items, bool? isGrid}) =>
      SavedLoaded(
        items: items ?? this.items,
        isGrid: isGrid ?? this.isGrid,
      );
}
