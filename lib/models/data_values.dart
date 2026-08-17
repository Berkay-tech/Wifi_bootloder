import 'package:flutter_riverpod/flutter_riverpod.dart';

class DataValues {
  final double speed;
  final double plantedArea;
  final String plantedAreaUnit;
  final double avgRowSpacing;
  final double avgSeedsPerM2;
  final double totalPlantedArea;
  final int parcel1;
  final int parcel2;
  final int parcel3;
  final int parcel4;
  final int parcel5;
  final double vacuum;
  final double fertilizerPerArea;
  final List<int> unitFlows;
  final List<double> unitRowSpacings;
  final List<int> unitErrors;
  final int soundState;
  final double totalDistance;
  final double distance;
  final double totalWorkTime;
  final double workTime;
  final double batteryVoltage;

  DataValues({
    this.speed = 0.0,
    this.plantedArea = 0.0,
    this.plantedAreaUnit = "Ha",
    this.avgRowSpacing = 0.0,
    this.avgSeedsPerM2 = 0.0,
    this.totalPlantedArea = 0.0,
    this.parcel1 = 0,
    this.parcel2 = 0,
    this.parcel3 = 0,
    this.parcel4 = 0,
    this.parcel5 = 0,
    this.vacuum = 0.0,
    this.fertilizerPerArea = 0.0,
    this.unitFlows = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.unitRowSpacings = const [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
    this.unitErrors = const [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0],
    this.soundState = 0,
    this.totalDistance = 0.0,
    this.distance = 0.0,
    this.totalWorkTime = 0.0,
    this.workTime = 0.0,
    this.batteryVoltage = 12.0,
  });
}

class DataValuesNotifier extends StateNotifier<DataValues> {
  DataValuesNotifier() : super(DataValues());

  void updateData(DataValues newData) {
    state = newData;
  }
}
