/// Distance measurement units
enum DistanceUnit {
  km,
  mi,
  meters; // Base unit for database storage

  String get displayName {
    switch (this) {
      case DistanceUnit.km:
        return 'km';
      case DistanceUnit.mi:
        return 'mi';
      case DistanceUnit.meters:
        return 'm';
    }
  }

  String get fullName {
    switch (this) {
      case DistanceUnit.km:
        return 'Kilometers';
      case DistanceUnit.mi:
        return 'Miles';
      case DistanceUnit.meters:
        return 'Meters';
    }
  }
}
