/// Unit used to show and enter fish weights.
enum WeightUnit {
  kg('kg'),
  lb('lb');

  const WeightUnit(this.symbol);

  final String symbol;

  static const double _kgPerLb = 0.45359237;

  /// Converts a weight in kilograms to this unit.
  double fromKg(double kg) => this == WeightUnit.kg ? kg : kg / _kgPerLb;

  /// Converts a weight in this unit to kilograms.
  double toKg(double value) => this == WeightUnit.kg ? value : value * _kgPerLb;
}

/// Unit used to show and enter fish lengths.
enum LengthUnit {
  cm('cm'),
  inch('in');

  const LengthUnit(this.symbol);

  final String symbol;

  static const double _cmPerInch = 2.54;

  /// Converts a length in centimetres to this unit.
  double fromCm(double cm) => this == LengthUnit.cm ? cm : cm / _cmPerInch;

  /// Converts a length in this unit to centimetres.
  double toCm(double value) =>
      this == LengthUnit.cm ? value : value * _cmPerInch;
}

/// Unit used to show wind speeds.
enum WindUnit {
  kmh('km/h'),
  knots('kn');

  const WindUnit(this.symbol);

  final String symbol;

  static const double _kmhPerKnot = 1.852;

  /// Converts a speed in km/h to this unit.
  double fromKmh(double kmh) => this == WindUnit.kmh ? kmh : kmh / _kmhPerKnot;
}
