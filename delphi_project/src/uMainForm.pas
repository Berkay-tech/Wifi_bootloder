unit uMainForm;

interface

uses
  System.SysUtils, System.Types, System.UITypes, System.Classes, System.Variants,
  FMX.Types, FMX.Controls, FMX.Forms, FMX.Graphics, FMX.Dialogs, FMX.Layouts,
  FMX.Objects, FMX.Controls.Presentation, FMX.StdCtrls, uDataValues;

type
  TMainForm = class(TForm)
    VertScrollBox: TVertScrollBox;
    HeaderLayout: TLayout;
    HeaderRect: TRectangle;
    HeaderLabel: TLabel;
    HeroLayout: TLayout;
    HeroImageRect: TRectangle;
    HeroTextLabel: TLabel;
    MetricsHorzScroll: THorzScrollBox;
    LayoutSpeed: TLayout;
    RectSpeed: TRectangle;
    LabelSpeedTitle: TLabel;
    LabelSpeedValue: TLabel;
    LayoutArea: TLayout;
    RectArea: TRectangle;
    LabelAreaTitle: TLabel;
    LabelAreaValue: TLabel;
    LayoutVacuum: TLayout;
    RectVacuum: TRectangle;
    LabelVacuumTitle: TLabel;
    LabelVacuumValue: TLabel;
    AveragesLayout: TLayout;
    RectAverages: TRectangle;
    LabelAvgSpacing: TLabel;
    LabelAvgSeeds: TLabel;
    UnitsGridLayout: TGridLayout;
    BottomToolBar: TToolBar;
    BtnSettings: TButton;
    BtnReset: TButton;
    BtnStandby: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
  private
    FMockData: TDataValues;
    procedure PopulateMockData;
    procedure UpdateUI;
    procedure BuildUnitsGrid;
  public
  end;

var
  MainForm: TMainForm;

implementation

{$R *.fmx}

procedure TMainForm.FormCreate(Sender: TObject);
begin
  PopulateMockData;
  UpdateUI;
  BuildUnitsGrid;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  FMockData.Free;
end;

procedure TMainForm.PopulateMockData;
var
  I: Integer;
begin
  FMockData := TDataValues.Create;
  FMockData.Speed := 8.5;
  FMockData.PlantedArea := 12.4;
  FMockData.PlantedAreaUnit := 'Ha';
  FMockData.Vacuum := -45.0;
  FMockData.BatteryVoltage := 12.4;
  FMockData.AvgRowSpacing := 15.0;
  FMockData.AvgSeedsPerM2 := 25.0;

  for I := 0 to 11 do
  begin
    FMockData.UnitRowSpacings[I] := 15.0 + (I mod 2);
    if I = 3 then // Mock error on unit 4
      FMockData.UnitErrors[I] := 1
    else
      FMockData.UnitErrors[I] := 0;
  end;
end;

procedure TMainForm.UpdateUI;
begin
  LabelSpeedValue.Text := Format('%.1f Km/h', [FMockData.Speed]);
  LabelAreaValue.Text := Format('%.1f %s', [FMockData.PlantedArea, FMockData.PlantedAreaUnit]);
  LabelVacuumValue.Text := Format('%.1f mBar', [FMockData.Vacuum]);
  LabelAvgSpacing.Text := Format('Avg Spacing: %.1f cm', [FMockData.AvgRowSpacing]);
  LabelAvgSeeds.Text := Format('Avg Seeds: %.1f / m2', [FMockData.AvgSeedsPerM2]);
end;

procedure TMainForm.BuildUnitsGrid;
var
  I: Integer;
  UnitRect, WarningRect: TRectangle;
  UnitLabel, SpacingLabel: TLabel;
  HasError: Boolean;
begin
  // Set grid properties based on width (Responsive mockup)
  if ClientWidth > 600 then
    UnitsGridLayout.ItemWidth := (ClientWidth - 60) / 6
  else
    UnitsGridLayout.ItemWidth := (ClientWidth - 40) / 2;

  UnitsGridLayout.ItemHeight := UnitsGridLayout.ItemWidth * 1.2;

  for I := 0 to 11 do
  begin
    HasError := FMockData.UnitErrors[I] <> 0;

    UnitRect := TRectangle.Create(Self);
    UnitRect.Parent := UnitsGridLayout;
    UnitRect.Align := TAlignLayout.Client;
    UnitRect.Margins.Rect := TRectF.Create(4, 4, 4, 4);
    UnitRect.Fill.Color := TAlphaColorRec.White;
    UnitRect.XRadius := 10;
    UnitRect.YRadius := 10;

    if HasError then
    begin
      UnitRect.Stroke.Color := TAlphaColorRec.Red;
      UnitRect.Stroke.Thickness := 2;

      WarningRect := TRectangle.Create(Self);
      WarningRect.Parent := UnitRect;
      WarningRect.Align := TAlignLayout.Top;
      WarningRect.Height := UnitRect.Height * 0.6;
      WarningRect.Fill.Color := $40FF0000; // Semi transparent red
      WarningRect.Stroke.Kind := TBrushKind.None;
    end
    else
    begin
      UnitRect.Stroke.Color := TAlphaColorRec.Lightgray;
    end;

    UnitLabel := TLabel.Create(Self);
    UnitLabel.Parent := UnitRect;
    UnitLabel.Align := TAlignLayout.Bottom;
    UnitLabel.Height := 24;
    UnitLabel.Margins.Bottom := 24;
    UnitLabel.TextSettings.HorzAlign := TTextAlign.Center;
    UnitLabel.TextSettings.Font.Style := [TFontStyle.fsBold];
    UnitLabel.Text := Format('Unit %d', [I + 1]);
    if HasError then UnitLabel.TextSettings.FontColor := TAlphaColorRec.Red;

    SpacingLabel := TLabel.Create(Self);
    SpacingLabel.Parent := UnitRect;
    SpacingLabel.Align := TAlignLayout.Bottom;
    SpacingLabel.Height := 24;
    SpacingLabel.TextSettings.HorzAlign := TTextAlign.Center;
    SpacingLabel.Text := Format('%.1f cm', [FMockData.UnitRowSpacings[I]]);
    if HasError then SpacingLabel.TextSettings.FontColor := TAlphaColorRec.Red;
  end;
end;

end.