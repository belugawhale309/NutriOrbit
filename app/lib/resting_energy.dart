enum RestingEnergyEquation {
  female('Female', -161),
  male('Male', 5);

  const RestingEnergyEquation(this.label, this.constant);
  final String label;
  final int constant;
}

bool isRestingEnergyAgeSupported(int? age) =>
    age != null && age >= 19 && age <= 78;

bool isRestingEnergyMassSupported(double? kg) =>
    kg != null && kg.isFinite && kg >= 30 && kg <= 300;

bool isRestingEnergyHeightSupported(double? cm) =>
    cm != null && cm.isFinite && cm >= 120 && cm <= 230;

/// Mifflin–St Jeor resting energy, in kcal/day, using the rounded coefficients.
/// Source: https://pubmed.ncbi.nlm.nih.gov/2305711/
int? estimateRestingEnergy({
  required int? age,
  required double? kg,
  required double? cm,
  required RestingEnergyEquation equation,
}) {
  if (!isRestingEnergyAgeSupported(age) ||
      !isRestingEnergyMassSupported(kg) ||
      !isRestingEnergyHeightSupported(cm)) {
    return null;
  }
  return (10 * kg! + 6.25 * cm! - 5 * age! + equation.constant).round();
}
