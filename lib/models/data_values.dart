class DataValues {
  final double speed; // Hiz
  final double plantedArea; // EkilenAlan
  final String plantedAreaUnit; // EkilenAlanBirim
  final double avgRowSpacing; // OrtalamaSiraUstuMesafe
  final double avgSeedsPerM2; // OrtalamaM2Tohum
  final double totalPlantedArea; // ToplamEkilenAlan

  // Parcels
  final double parcel1;
  final double parcel2;
  final double parcel3;
  final double parcel4;
  final double parcel5;

  final double vacuum; // Vakum
  final double fertilizerPerArea; // BirimAlanaDusenGubre

  // 12 Units Flow
  final List<double> unitFlows; // Unite1_Akis to Unite12_Akis

  // 12 Units Row Spacing
  final List<double> unitRowSpacings; // SiraUstu1 to SiraUstu12

  // 12 Units Error States
  final List<int> unitErrors; // Unite1_Hata to Unite12_Hata

  final int soundState; // SesDurumu
  final double totalDistance; // ToplamGidilenMesafe
  final double distance; // Mesafe
  final double totalWorkTime; // CalismaToplamSure
  final double workTime; // CalismaSuresi

  // Note: Added mock battery voltage for UI display since it is not in the data format
  final double batteryVoltage;

  DataValues({
    required this.speed,
    required this.plantedArea,
    required this.plantedAreaUnit,
    required this.avgRowSpacing,
    required this.avgSeedsPerM2,
    required this.totalPlantedArea,
    required this.parcel1,
    required this.parcel2,
    required this.parcel3,
    required this.parcel4,
    required this.parcel5,
    required this.vacuum,
    required this.fertilizerPerArea,
    required this.unitFlows,
    required this.unitRowSpacings,
    required this.unitErrors,
    required this.soundState,
    required this.totalDistance,
    required this.distance,
    required this.totalWorkTime,
    required this.workTime,
    this.batteryVoltage = 12.4, // Default mock value
  });
}
