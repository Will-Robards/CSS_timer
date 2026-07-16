class AthleteSquad {
  final List<String> swimmerNames;

  const AthleteSquad({required this.swimmerNames});

  /// Invariant Rule: A lane trial must have at least 1 swimmer,
  /// cannot exceed standard lane capacity (e.g., 10 swimmers),
  /// and cannot contain blank or empty names.
  bool get isValid {
    if (swimmerNames.isEmpty || swimmerNames.length > 10) return false;
    
    for (final name in swimmerNames) {
      if (name.trim().isEmpty) return false;
    }
    
    return true;
  }

  /// Extracts clean, trimmed names, filtering out extraneous whitespace padding
  List<String> get cleanNames {
    return swimmerNames.map((name) => name.trim()).toList();
  }
}
