import '../entities/swimmer_state.dart';

class ReorderSwimmers {
  const ReorderSwimmers();

  /// Reorders a list of swimmers based on drag indices.
  /// Returns a new, structurally immutable list.
  List<SwimmerState> execute(List<SwimmerState> currentList, int oldIndex, int newIndex) {
    final updatedList = List<SwimmerState>.from(currentList);
    
    // Flutter's ReorderableListView adjustment quirk: 
    // If moving an item down the list, the newIndex is reported relative to the list before removal.
    int adjustedNewIndex = newIndex;
    if (oldIndex < adjustedNewIndex) {
      adjustedNewIndex -= 1;
    }

    final SwimmerState movedSwimmer = updatedList.removeAt(oldIndex);
    updatedList.insert(adjustedNewIndex, movedSwimmer);
    
    return updatedList;
  }
}
