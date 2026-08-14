unit uBleParser;

interface

uses
  System.SysUtils, System.Classes, System.StrUtils, uDataValues, uMachineConfig;

type
  TBleParser = class
  private
    class function ParseDouble(const Value: string; Default: Double = 0.0): Double;
    class function ParseInt(const Value: string; Default: Integer = 0): Integer;
  public
    /// Calculates the XOR checksum of a given NMEA-style string between '$' and '*'
    class function CalculateChecksum(const Payload: string): string;

    /// Verifies if a given string has a valid checksum
    class function VerifyChecksum(const Payload: string): Boolean;

    /// Parses the $DATA_ string into a TDataValues object.
    /// Caller is responsible for freeing the created object.
    class function ParseDataValues(const Payload: string): TDataValues;

    /// Parses the $SETTING_ string into a TMachineConfig object.
    /// Caller is responsible for freeing the created object.
    class function ParseMachineConfig(const Payload: string): TMachineConfig;

    /// Creates an outbound command string.
    class function FormatCommand(const CommandType, Key, Value: string): string;
  end;

implementation

{ TBleParser }

class function TBleParser.ParseDouble(const Value: string; Default: Double): Double;
var
  FS: TFormatSettings;
begin
  FS := TFormatSettings.Create('en-US'); // Ensure dot is decimal separator
  if not TryStrToFloat(Value, Result, FS) then
    Result := Default;
end;

class function TBleParser.ParseInt(const Value: string; Default: Integer): Integer;
begin
  if not TryStrToInt(Value, Result) then
    Result := Default;
end;

class function TBleParser.CalculateChecksum(const Payload: string): string;
var
  StartIdx, EndIdx, I: Integer;
  DataToHash: string;
  Checksum: Byte;
begin
  Checksum := 0;
  StartIdx := Pos('$', Payload);
  EndIdx := Pos('*', Payload);

  if StartIdx = 0 then
    StartIdx := 1
  else
    StartIdx := StartIdx + 1; // start after $

  if EndIdx = 0 then
    EndIdx := Length(Payload) + 1;

  DataToHash := Copy(Payload, StartIdx, EndIdx - StartIdx);

  for I := 1 to Length(DataToHash) do
  begin
    Checksum := Checksum xor Ord(DataToHash[I]);
  end;

  Result := IntToHex(Checksum, 2);
end;

class function TBleParser.VerifyChecksum(const Payload: string): Boolean;
var
  EndIdx: Integer;
  ProvidedChecksum, CalcChecksum: string;
begin
  Result := False;
  EndIdx := Pos('*', Payload);
  if (EndIdx = 0) or (EndIdx + 2 > Length(Payload)) then Exit;

  ProvidedChecksum := UpperCase(Copy(Payload, EndIdx + 1, 2));
  CalcChecksum := UpperCase(CalculateChecksum(Payload));

  Result := ProvidedChecksum = CalcChecksum;
end;

class function TBleParser.ParseDataValues(const Payload: string): TDataValues;
var
  CleanPayload: string;
  Parts: TArray<string>;
  AsteriskIdx: Integer;
  I: Integer;
begin
  Result := nil;
  if not StartsText('$DATA_', Payload) then Exit;

  CleanPayload := Trim(Payload);
  AsteriskIdx := Pos('*', CleanPayload);
  if AsteriskIdx > 0 then
    CleanPayload := Copy(CleanPayload, 1, AsteriskIdx - 1);

  Parts := CleanPayload.Split([',']);
  if Length(Parts) < 54 then Exit;

  Result := TDataValues.Create;
  try
    Result.Speed := ParseDouble(Parts[1]);
    Result.PlantedArea := ParseDouble(Parts[2]);
    Result.PlantedAreaUnit := Parts[3];
    Result.AvgRowSpacing := ParseDouble(Parts[4]);
    Result.AvgSeedsPerM2 := ParseDouble(Parts[5]);
    Result.TotalPlantedArea := ParseDouble(Parts[6]);

    Result.Parcel1 := ParseDouble(Parts[7]);
    Result.Parcel2 := ParseDouble(Parts[8]);
    Result.Parcel3 := ParseDouble(Parts[9]);
    Result.Parcel4 := ParseDouble(Parts[10]);
    Result.Parcel5 := ParseDouble(Parts[11]);

    Result.Vacuum := ParseDouble(Parts[12]);
    Result.FertilizerPerArea := ParseDouble(Parts[13]);

    for I := 0 to 11 do
      Result.UnitFlows[I] := ParseDouble(Parts[14 + I]);

    for I := 0 to 11 do
      Result.UnitRowSpacings[I] := ParseDouble(Parts[26 + I]);

    for I := 0 to 11 do
      Result.UnitErrors[I] := ParseInt(Parts[38 + I]);

    Result.SoundState := ParseInt(Parts[50]);
    Result.TotalDistance := ParseDouble(Parts[51]);
    Result.Distance := ParseDouble(Parts[52]);
    Result.TotalWorkTime := ParseDouble(Parts[53]);
    Result.WorkTime := ParseDouble(Parts[54]);
  except
    FreeAndNil(Result);
  end;
end;

class function TBleParser.ParseMachineConfig(const Payload: string): TMachineConfig;
var
  CleanPayload: string;
  Parts: TArray<string>;
  AsteriskIdx: Integer;
  I: Integer;
begin
  Result := nil;
  if not StartsText('$SETTING_', Payload) then Exit;

  CleanPayload := Trim(Payload);
  AsteriskIdx := Pos('*', CleanPayload);
  if AsteriskIdx > 0 then
    CleanPayload := Copy(CleanPayload, 1, AsteriskIdx - 1);

  Parts := CleanPayload.Split([',']);
  if Length(Parts) < 46 then Exit;

  Result := TMachineConfig.Create;
  try
    Result.Period := ParseInt(Parts[1]);
    Result.HoleCount := ParseInt(Parts[2]);
    Result.RowSpacing := ParseDouble(Parts[3]);
    Result.FertilizerPerDecare := ParseDouble(Parts[4]);
    Result.UnitCount := ParseInt(Parts[5]);
    Result.PlantingRowWidth := ParseDouble(Parts[6]);
    Result.SoundAlert := ParseInt(Parts[7]);

    for I := 0 to 11 do
      Result.ActiveUnits[I] := ParseInt(Parts[8 + I]);

    Result.FertilizerMotorCount := ParseInt(Parts[20]);

    for I := 0 to 3 do
      Result.ActiveFertilizerUnits[I] := ParseInt(Parts[21 + I]);

    Result.UnitName := Parts[25];
    Result.WheelDiameter := ParseDouble(Parts[26]);
    Result.WheelPulseCount := ParseInt(Parts[27]);
    Result.Tolerance := ParseDouble(Parts[28]);

    Result.GreaterThan1 := ParseDouble(Parts[29]);
    Result.Step1 := ParseDouble(Parts[30]);
    Result.GreaterThan2 := ParseDouble(Parts[31]);
    Result.Step2 := ParseDouble(Parts[32]);
    Result.GreaterThan3 := ParseDouble(Parts[33]);
    Result.Step3 := ParseDouble(Parts[34]);

    Result.Ratio := ParseDouble(Parts[35]);
    Result.MotorPulseCount := ParseInt(Parts[36]);
    Result.UnitFertilizerWeight := ParseDouble(Parts[37]);

    Result.FertilizerStartPower := ParseDouble(Parts[38]);
    Result.FertilizerCalibrationPower := ParseDouble(Parts[39]);
    Result.FertilizerCalibrationTurns := ParseInt(Parts[40]);

    Result.UnitCalibrationPower := ParseDouble(Parts[41]);
    Result.UnitCalibrationTurns := ParseInt(Parts[42]);

    Result.Tolerance2 := ParseDouble(Parts[43]);
    Result.WaitTime := ParseDouble(Parts[44]);

    Result.ResetArea := ParseInt(Parts[45]);
    Result.ResetWorkTime := ParseInt(Parts[46]);
  except
    FreeAndNil(Result);
  end;
end;

class function TBleParser.FormatCommand(const CommandType, Key, Value: string): string;
var
  BaseString, Checksum: string;
begin
  BaseString := Format('$%s,%s,%s', [CommandType, Key, Value]);
  Checksum := CalculateChecksum(BaseString);
  Result := Format('%s*%s'#13#10, [BaseString, Checksum]);
end;

end.