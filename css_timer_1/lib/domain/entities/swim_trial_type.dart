enum SwimTrialType {
  long,
  short;

  String get displayName => this == SwimTrialType.long ? 'Long Swim' : 'Short Swim';
}
