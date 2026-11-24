/// Fishing technique used to land a catch.
enum FishingTechnique {
  surfcasting('Surfcasting'),
  spinning('Spinning'),
  float('Float fishing'),
  bottom('Bottom fishing'),
  other('Other');

  const FishingTechnique(this.label);

  final String label;
}
