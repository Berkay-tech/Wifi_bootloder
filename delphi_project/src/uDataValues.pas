unit uDataValues;

interface

uses
  System.SysUtils, System.Generics.Collections;

type
  TDataValues = class
  public
    Speed: Double; // Hiz
    PlantedArea: Double; // EkilenAlan
    PlantedAreaUnit: string; // EkilenAlanBirim
    AvgRowSpacing: Double; // OrtalamaSiraUstuMesafe
    AvgSeedsPerM2: Double; // OrtalamaM2Tohum
    TotalPlantedArea: Double; // ToplamEkilenAlan

    // Parcels
    Parcel1: Double;
    Parcel2: Double;
    Parcel3: Double;
    Parcel4: Double;
    Parcel5: Double;

    Vacuum: Double; // Vakum
    FertilizerPerArea: Double; // BirimAlanaDusenGubre

    // 12 Units
    UnitFlows: TArray<Double>; // Unite1_Akis to Unite12_Akis
    UnitRowSpacings: TArray<Double>; // SiraUstu1 to SiraUstu12
    UnitErrors: TArray<Integer>; // Unite1_Hata to Unite12_Hata

    SoundState: Integer; // SesDurumu
    TotalDistance: Double; // ToplamGidilenMesafe
    Distance: Double; // Mesafe
    TotalWorkTime: Double; // CalismaToplamSure
    WorkTime: Double; // CalismaSuresi
    BatteryVoltage: Double;

    constructor Create;
  end;

implementation

{ TDataValues }

constructor TDataValues.Create;
begin
  SetLength(UnitFlows, 12);
  SetLength(UnitRowSpacings, 12);
  SetLength(UnitErrors, 12);
  BatteryVoltage := 12.4; // Default mock value
end;

end.