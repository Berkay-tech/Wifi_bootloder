unit uMachineConfig;

interface

uses
  System.SysUtils;

type
  TMachineConfig = class
  public
    Period: Integer; // Period
    HoleCount: Integer; // DelikSayisi
    RowSpacing: Double; // SiraUstuMesafe
    FertilizerPerDecare: Double; // DonumeAtilanGubre_gr
    UnitCount: Integer; // UniteSayisi
    PlantingRowWidth: Double; // EkimSiraGen
    SoundAlert: Integer; // SesUyarisi

    ActiveUnits: TArray<Integer>; // AktifUnite1 to AktifUnite12 (12 items)
    FertilizerMotorCount: Integer; // GubreMotorSayisi
    ActiveFertilizerUnits: TArray<Integer>; // GubreAktifUnite1 to GubreAktifUnite4 (4 items)

    UnitName: string; // Birim
    WheelDiameter: Double; // TekerCapi
    WheelPulseCount: Integer; // TekerPulseCount
    Tolerance: Double; // Tolerans

    GreaterThan1: Double; // Buyuktur1
    Step1: Double; // Adim1
    GreaterThan2: Double; // Buyuktur2
    Step2: Double; // Adim2
    GreaterThan3: Double; // Buyuktur3
    Step3: Double; // Adim3

    Ratio: Double; // TahvilOrani
    MotorPulseCount: Integer; // MotorPulseCount
    UnitFertilizerWeight: Double; // BirimGubreAgirlik

    FertilizerStartPower: Double; // GubreBaslagicGucu
    FertilizerCalibrationPower: Double; // GubreKalibrasyonGucu
    FertilizerCalibrationTurns: Integer; // GubreKalibrasyonTurSayisi

    UnitCalibrationPower: Double; // UniteKalibrasyonGucu
    UnitCalibrationTurns: Integer; // UniteKalibrasyonTurSayisi

    Tolerance2: Double; // Tolerans2
    WaitTime: Double; // Bekleme

    ResetArea: Integer; // AlanSifirlama
    ResetWorkTime: Integer; // CalismaZamaniSifirlama

    constructor Create;
  end;

implementation

{ TMachineConfig }

constructor TMachineConfig.Create;
begin
  SetLength(ActiveUnits, 12);
  SetLength(ActiveFertilizerUnits, 4);
end;

end.