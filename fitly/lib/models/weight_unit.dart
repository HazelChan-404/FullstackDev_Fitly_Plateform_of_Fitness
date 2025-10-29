/// Weight measurement units
enum WeightUnit {
  kg,
  lb;

  String get displayName {
    switch (this) {
      case WeightUnit.kg:
        return 'kg';
      case WeightUnit.lb:
        return 'lb';
    }
  }

  String get fullName {
    switch (this) {
      case WeightUnit.kg:
        return 'Kilograms';
      case WeightUnit.lb:
        return 'Pounds';
    }
  }
}
