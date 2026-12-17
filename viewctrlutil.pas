{*******************************************************}
{                                                       }
{            Delphi Visual Component Library            }
{                                                       }
{ Copyright(c) 1995-2026 Embarcadero Technologies, Inc. }
{              All rights reserved                      }
{                                                       }
{*******************************************************}

unit Vcl.ViewCtrlUtil;

interface

uses
  Winapi.Windows, Winapi.Messages, System.Types, System.SysUtils, System.Classes, System.Math,
  Vcl.Themes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, System.UITypes, Vcl.Menus, Vcl.Buttons, Vcl.ExtCtrls, Vcl.GraphUtil;

type
  TViewControlButtonStyle = (vcbsScrollLeft, vcbsScrollRight, vcbsScrollUp, vcbsScrollDown, vcbsMenu, vcbsAdd);
  TViewControlButtonOnGetIconColorEvent = procedure(Sender: TObject; AState: TButtonState; AMouseInControl: Boolean; var AColor: TColor) of object;

  TViewControlButton = class(TCustomSpeedButton)
  private const
    cInitRepeatPause = 400;
    cRepeatPause = 100;
  private
    FButtonStyle: TViewControlButtonStyle;
    FRepeatTimer: TTimer;
    FOnMenuTrack: TNotifyEvent;
    FOnGetIconColor: TViewControlButtonOnGetIconColorEvent;
    procedure TimerExpired(Sender: TObject);
  protected
    procedure CMDesignHitTest(var Message: TCMDesignHitTest); message CM_DESIGNHITTEST;
    procedure Paint; override;
    function CanRepeatClick: Boolean; virtual;
    function CanDesignHitTest: Boolean; virtual;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property ButtonStyle: TViewControlButtonStyle read FButtonStyle write FButtonStyle;
    property OnMenuTrack: TNotifyEvent read FOnMenuTrack write FOnMenuTrack;
    property OnGetIconColor: TViewControlButtonOnGetIconColorEvent read FOnGetIconColor write FOnGetIconColor;
    property OnClick;
  end;

  TViewControlButtonClass = class of TViewControlButton;

  procedure DrawAddIcon(ACanvas: TCanvas; ABounds: TRect; AColor: TColor; ASize: Integer; ADPI: Integer);
  procedure DrawModernArrow(ACanvas: TCanvas; ADirection: TScrollDirection; ARect: TRect; AColor: TColor; ASize: Integer; ADPI: Integer);
  procedure FillRoundedRect(ACanvas: TCanvas; ARect: TRect; AColor: TColor; AColorAlpha: Byte; ACornerRadius: Integer);

implementation

uses
  Winapi.GDIPAPI, Winapi.GDIPOBJ;


procedure DrawAddIcon(ACanvas: TCanvas; ABounds: TRect; AColor: TColor; ASize: Integer; ADPI: Integer);
var
  X, Y, H: Integer;
  LOldPen: HPEN;

procedure DrawHLine;
begin
  for var I := 1 to H do
  begin
    ACanvas.MoveTo(X, Y);
    ACanvas.LineTo(X + ASize, Y);
    Inc(Y);
  end;
end;

procedure DrawVLine;
begin
  for var I := 1 to H do
  begin
    ACanvas.MoveTo(X, Y);
    ACanvas.LineTo(X, Y + ASize);
    Inc(X);
  end;
end;

begin
  ADPI := Max(Screen.DefaultPixelsPerInch, ADPI);
  ASize := MulDiv(ASize, ADPI, Screen.DefaultPixelsPerInch);
  H := MulDiv(2, ADPI, Screen.DefaultPixelsPerInch);
  if not Odd(ASize) and Odd(H) then
    Inc(ASize);
  LOldPen := SelectObject(ACanvas.Handle, GetStockObject(DC_PEN));
  SetDCPenColor(ACanvas.Handle, AColor);
  X := ABounds.CenterPoint.X - ASize div 2;
  Y := ABounds.CenterPoint.Y - H div 2;
  DrawHLine;
  Y := ABounds.CenterPoint.Y - ASize div 2;
  X := ABounds.CenterPoint.X - H div 2;
  DrawVLine;
  SelectObject(ACanvas.Handle, LOldPen);
end;

procedure DrawModernArrow(ACanvas: TCanvas; ADirection: TScrollDirection; ARect: TRect; AColor: TColor; ASize: Integer; ADPI: Integer);
var
  I, J: Integer;
  X, Y: Integer;
  LOffset: Integer;
  LWidth: Integer;
  LOldPen: HPEN;
begin
  ADPI := Max(Screen.DefaultPixelsPerInch, ADPI);
  LOldPen := SelectObject(ACanvas.Handle, GetStockObject(DC_PEN));
  SetDCPenColor(ACanvas.Handle, AColor);
  LWidth := MulDiv(2, ADPI, Screen.DefaultPixelsPerInch);
  ASize := MulDiv(ASize, ADPI, Screen.DefaultPixelsPerInch);
  J := 1;
  LOffset := ASize div 2;
  case ADirection of
    sdLeft:
      begin
        Y := ARect.Top + ARect.Height div 2;
        X := ARect.Left + (ARect.Width + LWidth - LOffset) div 2;
        for I := 1 to LWidth do
        begin
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X + LOffset - J, Y - LOffset + J);
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X + LOffset - J, Y + LOffset - J);
          Dec(X);
          J := 0;
        end;
      end;
    sdRight:
      begin
        Y := ARect.Top + ARect.Height div 2;
        X := ARect.Width - (ARect.Width + LWidth - LOffset) div 2 - 1;
        for I := 1 to LWidth do
        begin
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X - LOffset + J, Y - LOffset + J);
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X - LOffset + J, Y + LOffset - J);
          Inc(X);
          J := 0;
        end;
     end;
    sdDown:
      begin
        X := ARect.Left + ARect.Width div 2;
        Y := ARect.Bottom - (ARect.Height + LWidth - LOffset) div 2 - 1;
        for I := 1 to LWidth do
        begin
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X - LOffset + J, Y - LOffset + J);
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X + LOffset - J, Y - LOffset + J);
          Inc(Y);
          J := 0;
        end;
     end;
    sdUp:
      begin
        X := ARect.Left + ARect.Width div 2;
        Y := ARect.Top + (ARect.Height + LWidth - LOffset) div 2;
        for I := 1 to LWidth do
        begin
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X - LOffset + J, Y + LOffset - J);
          ACanvas.MoveTo(X, Y);
          ACanvas.LineTo(X + LOffset - J, Y + LOffset - J);
          Dec(Y);
          J := 0;
        end;
      end;
  end;
  SelectObject(ACanvas.Handle, LOldPen);
end;

constructor TViewControlButton.Create(AOwner: TComponent);
begin
  inherited;
  Flat := True;
end;

destructor TViewControlButton.Destroy;
begin
  FreeAndNil(FRepeatTimer);
  inherited;
end;

procedure TViewControlButton.CMDesignHitTest(var Message: TCMDesignHitTest);
begin
  if CanDesignHitTest then
    Message.Result := 1
  else
    Message.Result := 0;
end;

function TViewControlButton.CanRepeatClick: Boolean;
begin
  Result := False;
  case FButtonStyle of
    vcbsScrollLeft,
    vcbsScrollRight,
    vcbsScrollUp,
    vcbsScrollDown:
      Result := True;
  end;
end;

procedure TViewControlButton.TimerExpired(Sender: TObject);
begin
  FRepeatTimer.Interval := cRepeatPause;
  if (FState = bsDown) and MouseCapture then
  begin
    try
      Click;
    except
      FRepeatTimer.Enabled := False;
      raise;
    end;
  end;
end;

procedure TViewControlButton.MouseMove(Shift: TShiftState; X, Y: Integer);
begin
  if not (csDesigning in ComponentState) and not ClientRect.Contains(TPoint.Create(X, Y)) then
  begin
    FState := bsUp;
    Perform(CM_MOUSELEAVE, 0, 0);
    Exit;
  end;
  inherited;
end;

procedure TViewControlButton.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
begin
  inherited;
  if CanRepeatClick then
  begin
    if FRepeatTimer = nil then
      FRepeatTimer := TTimer.Create(Self);
    FRepeatTimer.OnTimer := TimerExpired;
    FRepeatTimer.Interval := cInitRepeatPause;
    FRepeatTimer.Enabled  := True;
  end;
  if (ButtonStyle = vcbsMenu) and Assigned(FOnMenuTrack) then
  begin
    FOnMenuTrack(Self);
    MouseUp(Button, Shift, X, Y);
    Perform(CM_MOUSELEAVE, 0, 0);
  end;
end;

procedure TViewControlButton.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  if FRepeatTimer <> nil then
    FRepeatTimer.Enabled  := False;

  if not (csDesigning in ComponentState) and ClientRect.Contains(TPoint.Create(X, Y)) then
  begin
    LocalDragging := False;
    FState := bsUp;
    Perform(CM_MOUSEENTER, 0, 0);
    Click;
    Exit;
  end;
  inherited;
end;

function TViewControlButton.CanDesignHitTest: Boolean;
begin
  Result := (FButtonStyle <> vcbsMenu) and (FButtonStyle <> vcbsAdd);
end;

procedure TViewControlButton.Paint;
const
  cMenuIconSize = 8;
  cAddIconSize = 10;
  cArrowIconSize = 10;
var
  LIconColor: TColor;
  LStyle: TCustomStyleServices;
  LDrawStyle: TThemedButton;
  LFlatDrawStyle: TThemedToolBar;
  LDetails: TThemedElementDetails;
begin
  inherited;
  LStyle := StyleServices(Self);
  if not LStyle.Enabled then
  begin
    if Enabled then
      LIconColor := ColorToRGB(clBtnText)
    else
      LIconColor := ColorToRGB(clGrayText);
  end
  else
  begin
    if Flat then
    begin
      if not Enabled then
        LFlatDrawStyle := ttbButtonDisabled
      else
      if FState in [bsDown, bsExclusive] then
        LFlatDrawStyle:= ttbButtonPressed
      else
      if MouseInControl then
        LFlatDrawStyle := ttbButtonHot
      else
        LFlatDrawStyle := ttbButtonNormal;
      LDetails := LStyle.GetElementDetails(LFlatDrawStyle)
    end
    else
    begin
      if not Enabled then
        LDrawStyle := tbPushButtonDisabled
      else
      if FState in [bsDown, bsExclusive] then
        LDrawStyle := tbPushButtonPressed
      else
      if MouseInControl then
        LDrawStyle := tbPushButtonHot
      else
        LDrawStyle := tbPushButtonNormal;
      LDetails := LStyle.GetElementDetails(LDrawStyle);
    end;

    if not LStyle.GetElementColor(LDetails, ecTextColor, LIconColor) then
     if Enabled then
       LIconColor := LStyle.GetSystemColor(clBtnText)
     else
       LIconColor := LStyle.GetSystemColor(clGrayText);
  end;

  if Assigned(FOnGetIconColor) then
    FOnGetIconColor(Self, FState, MouseInControl, LIconColor);

  case FButtonStyle of
    vcbsScrollLeft:
      DrawModernArrow(Canvas, sdLeft, ClientRect, LIconColor, cArrowIconSize, CurrentPPI);
    vcbsScrollRight:
      DrawModernArrow(Canvas, sdRight, ClientRect, LIconColor, cArrowIconSize, CurrentPPI);
   vcbsScrollUp:
      DrawModernArrow(Canvas, sdUp, ClientRect, LIconColor, cArrowIconSize, CurrentPPI);
    vcbsScrollDown:
      DrawModernArrow(Canvas, sdDown, ClientRect, LIconColor, cArrowIconSize, CurrentPPI);
    vcbsMenu:
      DrawMenuIcon(Canvas, ClientRect, LIconColor, cMenuIconSize, CurrentPPI);
    vcbsAdd:
      DrawAddIcon(Canvas, ClientRect, LIconColor, cAddIconSize, CurrentPPI);
  end;
end;

procedure FillRoundedRect(ACanvas: TCanvas; ARect: TRect; AColor: TColor; AColorAlpha: Byte; ACornerRadius: Integer);
var
  LGraphics: TGPGraphics;
  LBrush: TGPBrush;
  LPath: TGPGraphicsPath;
  LColor: Cardinal;

  procedure CreateRoundedRectPath;
  var
    l, t, w, h, d: Single;
    R: TGPRectF;
  begin
    R.x := ARect.Left;
    R.y := ARect.Top;
    R.Width := ARect.Width;
    R.Height := ARect.Height;
    l := R.x;
    t := R.y;
    w := R.Width;
    h := R.Height;
    d := ACornerRadius * 2;
    LPath.StartFigure;
    LPath.AddArc(l, t, d, d, 180, 90);
    LPath.AddArc(l + w - d, t, d, d, 270, 90);
    LPath.AddArc(l + w - d, t + h - d, d, d, 0, 90);
    LPath.AddArc(l, t + h - d, d, d, 90, 90);
    LPath.CloseFigure;
  end;

begin
  LGraphics := TGPGraphics.Create(ACanvas.Handle);
  try
    LGraphics.SetSmoothingMode(SmoothingModeHighQuality);
    LGraphics.SetInterpolationMode(InterpolationModeHighQuality);
    LGraphics.SetPixelOffsetMode(PixelOffsetModeHighQuality);
    LColor := MakeColor(AColorAlpha, GetRValue(AColor), GetGValue(AColor), GetBValue(AColor));
    LPath := TGPGraphicsPath.Create;
    try
      CreateRoundedRectPath;
      LBrush := TGPSolidBrush.Create(LColor);
      try
        LGraphics.FillPath(LBrush, LPath);
      finally
        LBrush.Free;
      end;
    finally
      LPath.Free;
    end;
  finally
    LGraphics.Free;
  end;
end;

end.

