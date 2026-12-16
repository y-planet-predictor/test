{*******************************************************}
{                                                       }
{            Delphi Visual Component Library            }
{                                                       }
{ Copyright(c) 1995-2026 Embarcadero Technologies, Inc. }
{              All rights reserved                      }
{                                                       }
{*******************************************************}

unit Vcl.TabView;

interface

uses
  Winapi.Windows, Winapi.Messages, System.Types, System.SysUtils, System.Classes, System.Math,
  Vcl.Themes, Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.Menus, Vcl.Buttons, Vcl.ExtCtrls, Vcl.ImgList, Vcl.ViewCtrlUtil,
  System.UITypes;

type
  TCustomTabView = class;
  TTabViewTabState = (tvtsNormal, tvtsHot, tvtsSelected);

  TTabViewTab = class(TCollectionItem)
  private
    FControl: TControl;
    FData: TCustomData;
    FTag: Integer;
    FImageIndex: TImageIndex;
    FCaption: string;
    FHint: String;
    FWidth: Integer;
    procedure SetCaption(const Value: string);
    procedure SetImageIndex(Value: TImageIndex);
    procedure SetWidth(Value: Integer);
  protected
    FBoundsRect: TRect;
    FState: TTabViewTabState;
    FCloseButtonMouseIn,
    FCloseButtonMouseDown: Boolean;
  public
    constructor Create(Collection: TCollection); override;
    destructor Destroy; override;
    procedure Assign(Source: TPersistent); override;
    property BoundsRect: TRect read FBoundsRect;
    property CloseButtonMouseIn: Boolean read FCloseButtonMouseIn;
    property CloseButtonMouseDown: Boolean read FCloseButtonMouseDown;
    property State: TTabViewTabState read FState;
    /// <summary>Some control which can be linked with tab.</summary>
    property Control: TControl read FControl write FControl;
    /// <summary>Some data which can be linked with tab.</summary>
    property Data: TCustomData read FData write FData;
  published
    /// <summary>Index of image in the tab.</summary>
    property ImageIndex: TImageIndex read FImageIndex write SetImageIndex default -1;
    /// <summary>Caption for the tab.</summary>
    property Caption: string read FCaption write SetCaption;
    /// <summary>Defines some integer value for the tab.</summary>
    property Tag: Integer read FTag write FTag default 0;
    /// <summary>Hint for tab.</summary>
    property Hint: string read FHint write FHint;
    /// <summary>Defines custom width for the tab.</summary>
    property Width: Integer read FWidth write SetWidth default 0;
  end;

  TTabViewTabs = class(TOwnedCollection)
  private
    function GetItem(Index: Integer): TTabViewTab;
    procedure SetItem(Index: Integer; Value: TTabViewTab);
    function GetTabView: TCustomTabView;
  protected
    procedure Update(Item: TCollectionItem); override;
  public
    property Items[Index: Integer]: TTabViewTab read GetItem write SetItem; default;
    property TabView: TCustomTabView read GetTabView;
  end;

  TTabViewTabOptions = class(TPersistent)
  private
    FTabView: TCustomTabView;
    FShowCloseButton: Boolean;
    FShowHints: Boolean;
    FDraggable: Boolean;
    FWordWrap: Boolean;
    procedure SetShowCloseButton(AValue: Boolean);
    procedure SetWordWrap(AValue: Boolean);
  public
    constructor Create(ATabView: TCustomTabView ); virtual;
    procedure Assign(Source: TPersistent); override;
  published
    /// <summary>Enables dragging for tabs to change order in control.</summary>
    property Draggable: Boolean read
      FDraggable write FDraggable default False;
    /// <summary>Enables showing close button in tabs.</summary>
    property ShowCloseButton: Boolean read FShowCloseButton write SetShowCloseButton default False;
    // <summary>Enables showing hint from the tabs.</summary>
    property ShowHints: Boolean read FShowHints write FShowHints default False;
    // <summary>Enables multi-line text in tabs.</summary>
    property WordWrap: Boolean read FWordWrap write SetWordWrap default True;
  end;

  TTabViewTabInitEvent = procedure(Sender: TObject; ATab: TTabViewTab) of object;
  TTabViewTabCloseEvent = procedure(Sender: TObject; ATab: TTabViewTab; var ACanClose: Boolean) of object;
  TTabViewTabDrawEvent = procedure(Sender: TObject; ATab: TTabViewTab; ACanvas: TCanvas) of object;
  TTabViewTabDrawContentEvent = procedure(Sender: TObject; ATab: TTabViewTab; ACanvas: TCanvas; ADrawRect: TRect; var ADrawDefault: Boolean) of object;

  TCustomTabView = class(TCustomControl)
  private
    FTabIndex: Integer;
    FTabWidth: Integer;
    FTabMinWidth: Integer;
    FTabMaxWidth: Integer;
    FTabs: TTabViewTabs;
    FTabOptions: TTabViewTabOptions;
    FTabHotIndex: Integer;
    FMouseCaptureTab: TTabViewTab;
    FFirstDrawIndex, FLastDrawIndex, FLastContainsIndex: Integer;
    FMouseWheelScroll: Boolean;
    FMouseDragTabIndex: Integer;
    FMouseDragTabX: Integer;
    FMouseDownX: Integer;
    FDragScrolling: Boolean;
    FTabsMenu: TPopupMenu;
    FTabHintWindow: THintWindow;
    FTabHintActivatingIndex, FTabHintActiveIndex: Integer;
    FFocusedTabIndex: Integer;
    FTransparent: Boolean;
    FShowBottomLine: Boolean;
    FShowTabsMenuButton: Boolean;
    FShowAddTabButton: Boolean;
    FBackgroundHitTestTransparent: Boolean;
    FLeftScrollButton, FRightScrollButton,
    FTabsMenuButton, FAddTabButton: TViewControlButton;
    FScrollPosition, FScrollMax: Integer;
    FStopScrolling: Boolean;
    FImages: TCustomImageList;
    FImageChangeLink: TChangeLink;
    FPrevTabIndex: Integer;
    FOnChangeTab, FOnChangingTab: TNotifyEvent;
    FOnInitTab: TTabViewTabInitEvent;
    FOnCloseTab: TTabViewTabCloseEvent;
    FOnDrawTab: TTabViewTabDrawEvent;
    FOnDrawTabContent: TTabViewTabDrawContentEvent;
    FForegroundColor: TColor;
    procedure SetForegroundColor(AValue: TColor);
    procedure SetImages(const AValue: TCustomImageList);
    procedure SetTabs(AValue: TTabViewTabs);
    procedure SetTabIndex(Value: Integer);
    procedure SetShowBottomLine(AValue: Boolean);
    procedure SetTransparent(AValue: Boolean);
    procedure SetShowTabsMenuButton(AValue: Boolean);
    procedure SetShowAddTabButton(AValue: Boolean);
    procedure SetTabWidth(AValue: Integer);
    procedure SetTabMinWidth(AValue: Integer);
    procedure SetTabMaxWidth(AValue: Integer);
    procedure SetTabOptions(AValue: TTabViewTabOptions);
    procedure CheckMouseLeave;
    procedure StartMouseTimer;
    procedure StopMouseTimer;
    procedure StartDragScrollTimer;
    procedure StopDragScrollTimer;
    procedure DragScroll;
    procedure DragScrollRTL;
    procedure AdjustButtons;
    procedure ShowScrollButtons;
    procedure HideScrollButtons;
    procedure ScrollButtonClick(Sender: TObject);
    procedure AddTabButtonClick(Sender: TObject);
    procedure MenuButtonClick(Sender: TObject);
    procedure GetButtonIconColor(Sender: TObject; AState: TButtonState; AMouseInControl: Boolean; var AColor: TColor);
    procedure ScrollToTab(AIndex: Integer);
    function GetActiveTabIndex: Integer;
    procedure OnTabsMenuItemClick(Sender: TObject);
    procedure CreateTabsMenuItems(AMenuItem: TMenuItem);
    procedure TrackTabsMenu;
    procedure ActivateTabHint;
    procedure ShowTabHint(AIndex: Integer);
    procedure HideTabHint;
    function GetBottomMargin: Integer;
    procedure ImageListChange(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure ResetTabIndex;
    procedure CheckScrollButtons(ARect: TRect);
    procedure CheckMenuButton;
    procedure CalcTabRects;
    procedure CalcTabRectsRTL;
    procedure CreateParams(var Params: TCreateParams); override;
    procedure ChangeScale(M, D: Integer; isDpiChange: Boolean); override;
    procedure Notification(AComponent: TComponent; Operation: TOperation); override;
    procedure CloseTab(ATab: TTabViewTab);
    function IsTabIndexAvailable(const AIndex: Integer): Boolean;
    function GetTabsRect: TRect; virtual;
    function GetTabsMenuButtonRect: TRect; virtual;
    function GetTabWidth(ATab: TTabViewTab): Integer; virtual;
    function GetCloseButtonRect(ARect: TRect): TRect; virtual;
    function GetActiveTab: TTabViewTab;
    function GetButtonClass: TViewControlButtonClass; virtual;
    procedure DrawTab(ACanvas: TCanvas; AIndex: Integer); virtual;
    procedure DrawCloseButton(ACanvas: TCanvas; ATab: TTabViewTab; ARect: TRect); virtual;
    procedure DrawTabs(ACanvas: TCanvas); virtual;
    procedure DrawBackground(ACanvas: TCanvas); virtual;
    procedure DrawTabsBar(ACanvas: TCanvas);
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseUp(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
    procedure MouseMove(Shift: TShiftState; X, Y: Integer); override;
    procedure KeyDown(var Key: Word; Shift: TShiftState); override;
    procedure KeyUp(var Key: Word; Shift: TShiftState); override;
    procedure WMNCHitTest(var Message: TCMHitTest); message WM_NCHITTEST;
    procedure WMTimer(var Message: TWMTimer); message WM_TIMER;
    procedure WMSize(var Message: TWMSIZE); message WM_SIZE;
    procedure WMSetFocus(var Message: TWMSetFocus); message WM_SETFOCUS;
    procedure WMKillFocus(var Message: TWMSetFocus); message WM_KILLFOCUS;
    procedure WMGetDlgCode(var Message: TWMGetDlgCode); message WM_GETDLGCODE;
    procedure CMMouseEnter(var Message: TMessage); message CM_MOUSEENTER;
    procedure CMMouseLeave(var Message: TMessage); message CM_MOUSELEAVE;
    procedure WMMouseWheel(var Message: TWMMouseWheel); message WM_MOUSEWHEEL;
    procedure WndProc(var Message: TMessage); override;
    procedure UpdateTab(AIndex: Integer);
    property Align;
    property Anchors;
    property BiDiMode;
    property Constraints;
    property Color default clBtnFace;
    property Ctl3D;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    /// <summary>Defines tabs collection.</summary>
    property Tabs: TTabViewTabs read FTabs write SetTabs;
    /// <summary>Enables hit test transparency for background.</summary>
    property BackgroundHitTestTransparent: Boolean read FBackgroundHitTestTransparent write FBackgroundHitTestTransparent default False;
    /// <summary>Enables using mouse wheel to scroll tabs.</summary>
    property MouseWheelScroll: Boolean read  FMouseWheelScroll write FMouseWheelScroll default True;
    /// <summary>Active tab index.</summary>
    property TabIndex: Integer read FTabIndex write SetTabIndex default -1;
    /// <summary>Defines different options for tabs.</summary>
    property TabOptions: TTabViewTabOptions read FTabOptions write SetTabOptions;
    ///<summary>Defines fixed width for tab if value more than 0.</summary>
    property TabWidth: Integer read FTabWidth write SetTabWidth default 0;
    ///<summary>Defines minimum width for tab if value more than 0.</summary>
    property TabMinWidth: Integer read FTabMinWidth write SetTabMinWidth default 0;
    /// <summary>Defines maximum width for tab if value more than 0.</summary>
    property TabMaxWidth: Integer read FTabMaxWidth write SetTabMaxWidth default 0;
    /// <summary>Defines transparency of background.</summary>
    property Transparent: Boolean read FTransparent write SetTransparent default False;
     /// <summary>Show bottom line on background</summary>
    property ShowBottomLine: Boolean read FShowBottomLine write SetShowBottomLine default True;
    /// <summary>Shows special button to call popup menu with tab captions to quickly activate form.</summary>
    property ShowTabsMenuButton: Boolean read FShowTabsMenuButton write SetShowTabsMenuButton default False;
    /// <summary>Shows special button to add new tab.</summary>
    property ShowAddTabButton: Boolean read FShowAddTabButton write SetShowAddTabButton default False;
    /// <summary>Defines images for tabs.</summary>
    property Images: TCustomImageList read FImages write SetImages;
    /// <summary>
    /// Defines foreground color for elements, which control draws on background (separator, icon in buttons).
    ///</summary>
    property ForegroundColor: TColor read FForegroundColor write SetForegroundColor default clBtnText;
    /// <summary>
    /// Event to do some actions before tab index is changed.
    /// </summary>
    property OnChangingTab: TNotifyEvent read FOnChangingTab write FOnChangingTab;
    /// <summary>
    /// Tab index change event.
    /// </summary>
    property OnChangeTab: TNotifyEvent read FOnChangeTab write FOnChangeTab;
    /// <summary>
    /// Event for tab properties initialization (link to some external control).
    /// </summary>
    property OnInitTab: TTabViewTabInitEvent read FOnInitTab write FOnInitTab;
    /// <summary>
    /// Event to process closing of the tab
    /// </summary>
    property OnCloseTab: TTabViewTabCloseEvent read FOnCloseTab write FOnCloseTab;
    /// <summary>
    /// Event to apply custom drawing for tab
    /// </summary>
    property OnDrawTab: TTabViewTabDrawEvent read FOnDrawTab write FOnDrawTab;
    /// <summary>
    /// Event to apply custom drawing for tab content only
    /// </summary>
    property OnDrawTabContent: TTabViewTabDrawContentEvent read FOnDrawTabContent write FOnDrawTabContent;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure Paint; override;
    procedure AddTab;
    procedure DeleteTab(AIndex: Integer);
    procedure InitTabs;
    function CanRequestDwmBufferedPaint: Boolean; override;
    function TabFromPoint(P: TPoint): TTabViewTab;
    function TabIndexFromPoint(P: TPoint): Integer;
    property ActiveTab: TTabViewTab read GetActiveTab;
    property PrevTabIndex: Integer read FPrevTabIndex;
  end;

  TTabView = class(TCustomTabView)
  published
    property Align;
    property Anchors;
    property BackgroundHitTestTransparent;
    property BiDiMode;
    property Constraints;
    property Ctl3D;
    property Color;
    property DragCursor;
    property DragKind;
    property DragMode;
    property Enabled;
    property Font;
    property Images;
    property MouseWheelScroll;
    property ParentBiDiMode;
    property ParentColor;
    property ParentCtl3D;
    property ParentDoubleBuffered;
    property ParentFont;
    property ParentShowHint;
    property PopupMenu;
    property ShowHint;
    property Tabs;
    property TabIndex;
    property TabOptions;
    property TabWidth;
    property TabMinWidth;
    property TabMaxWidth;
    property TabStop;
    property TabOrder;
    property Touch;
    property Transparent;
    property Visible;
    property ForegroundColor;
    property ShowAddTabButton;
    property ShowTabsMenuButton;
    property ShowBottomLine;
    property StyleElements;
    property StyleName;
    property OnClick;
    property OnContextPopup;
    property OnChangingTab;
    property OnChangeTab;
    property OnCloseTab;
    property OnDblClick;
    property OnDragDrop;
    property OnDragOver;
    property OnDrawTab;
    property OnDrawTabContent;
    property OnEndDock;
    property OnEndDrag;
    property OnEnter;
    property OnExit;
    property OnInitTab;
    property OnGesture;
    property OnKeyDown;
    property OnKeyPress;
    property OnKeyUp;
    property OnMouseActivate;
    property OnMouseDown;
    property OnMouseEnter;
    property OnMouseLeave;
    property OnMouseMove;
    property OnMouseUp;
    property OnMouseWheelDown;
    property OnMouseWheelUp;
    property OnStartDock;
    property OnStartDrag;
  end;

implementation

uses
  Vcl.Consts, Vcl.GraphUtil;

const
  cDefTabCaption = 'TabViewTab';
  cFrameColor = clBtnShadow;
  cTabFillColor = clBtnFace;
  cTabsLeftOffset = 2;
  cAddTabButtonSize = 18;
  cMinTabWidth = 80;
  cSeparatorMargins = 4;
  cTabContentMargin = 6;
  cHideHintTimerID = 96;
  cShowHintTimerID = 97;
  cCheckMouseLeaveTimerID = 98;
  cDragScrollTimerID = 99;
  cCloseButtonSize = 18;
  cCloseButtonMargin = 5;
  cCloseButtonIconSize = 7;
  cMinMenuItemCount = 10;
  cMenuButtonIconSize = 9;
  cSeparatorAlphaValue = 50;
  cSpaceImageText = 7;
  cFocusFrameMargin = 4;
  CM_ENABLESCROLLING = WM_USER + 100;


constructor TTabViewTab.Create(Collection: TCollection);
var
  LTabView: TCustomTabView;
begin
  inherited;
  FState := tvtsNormal;
  FImageIndex := -1;
  if Collection is TTabViewTabs then
    LTabView := TTabViewTabs(Collection).TabView
  else
    LTabView := nil;
  if (LTabView <> nil) and (csDesigning in LTabView.ComponentState) then
    FCaption := cDefTabCaption + IntToStr(Index + 1)
  else
    FCaption := '';
  FHint := '';
end;

destructor TTabViewTab.Destroy;
begin
  inherited;
end;

procedure TTabViewTab.Assign(Source: TPersistent);
begin
  if Source is TTabViewTab then
  begin
    FCaption := TTabViewTab(Source).Caption;
    FImageIndex := TTabViewTab(Source).ImageIndex;
    FTag := TTabViewTab(Source).Tag;
    FHint := TTabViewTab(Source).Hint;
    Changed(False);
  end
  else
    inherited Assign(Source);
end;

procedure TTabViewTab.SetCaption(const Value: string);
begin
  if FCaption <> Value then
  begin
    FCaption := Value;
    Changed(False);
  end;
end;

procedure TTabViewTab.SetImageIndex(Value: TImageIndex);
begin
  if FImageIndex <> Value then
  begin
    FImageIndex := Value;
    Changed(False);
  end;
end;

procedure TTabViewTab.SetWidth(Value: Integer);
begin
  if FWidth <> Value then
  begin
    FWidth := Value;
    Changed(False);
  end;
end;

function TTabViewTabs.GetTabView: TCustomTabView;
begin
  Result := TCustomTabView(Owner);
end;

procedure TTabViewTabs.Update(Item: TCollectionItem);
var
  LTab: TTabViewTab;
begin
  if Item = nil then
  begin
    TabView.Invalidate;
    Exit;
  end;
  LTab := TTabViewTab(Item);
  if (LTab.Index >= TabView.FFirstDrawIndex) and (LTab.Index <= TabView.FLastDrawIndex) then
    TabView.Invalidate;
end;

function TTabViewTabs.GetItem(Index: Integer): TTabViewTab;
begin
  Result := TTabViewTab(inherited GetItem(Index));
end;

procedure TTabViewTabs.SetItem(Index: Integer; Value: TTabViewTab);
begin
  inherited SetItem(Index, Value);
end;

constructor TTabViewTabOptions.Create(ATabView: TCustomTabView);
begin
  inherited Create;
  FTabView := ATabView;
  FWordWrap := True;
end;

procedure TTabViewTabOptions.SetShowCloseButton(AValue: Boolean);
begin
  if AValue <> FShowCloseButton then
  begin
    FShowCloseButton := AValue;
    FTabView.Invalidate;
  end;
end;

procedure TTabViewTabOptions.SetWordWrap(AValue: Boolean);
begin
  if AValue <> FWordWrap then
  begin
    FWordWrap := AValue;
    FTabView.Invalidate;
  end;
end;

procedure TTabViewTabOptions.Assign(Source: TPersistent);
begin
  if Source is TTabViewTabOptions then
  begin
    FShowCloseButton := TTabViewTabOptions(Source).ShowCloseButton;
    FShowHints := TTabViewTabOptions(Source).ShowHints;
    FDraggable := TTabViewTabOptions(Source).Draggable;
    FWordWrap := TTabViewTabOptions(Source).WordWrap;
    FTabView.Invalidate;
  end
  else
    inherited Assign(Source);
end;


constructor TCustomTabView.Create(AOwner: TComponent);
begin
  inherited;
  ControlStyle := [csClickEvents, csCaptureMouse,
    csOpaque, csDoubleClicks, csReplicatable, csPannable, csGestures, csOverrideStylePaint];
  Color := clBtnFace;
  FForegroundColor := clBtnText;
  DoubleBuffered := True;
  FTabs := TTabViewTabs.Create(Self, TTabViewTab);
  FTabOptions := TTabViewTabOptions.Create(Self);
  FImageChangeLink := TChangeLink.Create;
  FImageChangeLink.OnChange := ImageListChange;
  FTabIndex := -1;
  FPrevTabIndex := -1;
  FTabWidth := 0;
  FTabMinWidth := 0;
  FTabMaxWidth := 0;
  FMouseDragTabIndex := -1;
  FTabHintActivatingIndex := -1;
  FTabHintActiveIndex := -1;
  FMouseDownX := -1;
  FMouseWheelScroll := True;
  FTabHotIndex := -1;
  FFocusedTabIndex := -1;
  FShowBottomLine := True;
  Width := 300;
  Height := 30;
end;

destructor TCustomTabView.Destroy;
begin
  FreeAndNil(FTabs);
  FreeAndNil(FTabOptions);
  FreeAndNil(FTabsMenu);
  FreeAndNil(FTabHintWindow);
  FreeAndNil(FImageChangeLink);
  inherited;
end;

procedure TCustomTabView.InitTabs;
var
  I: Integer;
begin
  if Assigned(FOnInitTab) then
    for I := 0 to FTabs.Count - 1 do
      FOnInitTab(Self, FTabs[I]);
end;

procedure TCustomTabView.Loaded;
begin
  inherited;
  InitTabs;
  CalcTabRects;
  AdjustButtons;
  ScrollToTab(-1);
end;

procedure TCustomTabView.Notification(AComponent: TComponent;
  Operation: TOperation);
begin
  inherited Notification(AComponent, Operation);
  if (Operation = opRemove) and (AComponent = FImages) then
    FImages := nil;
end;

procedure TCustomTabView.SetImages(const AValue: TCustomImageList);
begin
  if AValue <> FImages then
  begin
    if FImages <> nil then
    begin
      FImages.RemoveFreeNotification(Self);
      FImages.UnRegisterChanges(FImageChangeLink);
    end;
    FImages := AValue;
    if FImages <> nil then
    begin
      FImages.RegisterChanges(FImageChangeLink);
      FImages.FreeNotification(Self);
    end;
    Invalidate;
  end;
end;

procedure TCustomTabView.ImageListChange(Sender: TObject);
begin
  Invalidate;
end;

procedure TCustomTabView.SetTabOptions(AValue: TTabViewTabOptions);
begin
  FTabOptions.Assign(AValue);
end;

procedure TCustomTabView.SetTabIndex;
begin
  if Value = -1 then
  begin
    FPrevTabIndex := FTabIndex;
    FTabIndex := Value;
    if not (csLoading in ComponentState) then
      Invalidate;
    Exit;
  end;

  if (FTabIndex <> Value) and (Value >= 0) and (Value < Tabs.Count) then
  begin
    FPrevTabIndex := FTabIndex;
    FTabIndex := Value;
    if not (csLoading in ComponentState) then
      if Assigned(FOnChangingTab) then FOnChangingTab(Self);
    ScrollToTab(FTabIndex);
    if not (csLoading in ComponentState) then
     if Assigned(FOnChangeTab) then FOnChangeTab(Self);
    Invalidate;
  end;
end;

procedure TCustomTabView.SetTabs(AValue: TTabViewTabs);
begin
  FTabs.Assign(AValue);
end;

procedure TCustomTabView.SetForegroundColor(AValue: TColor);
begin
  if FForegroundColor <> AValue then
  begin
    FForegroundColor := AValue;
    Invalidate;
  end;
end;

procedure TCustomTabView.SetTransparent(AValue: Boolean);
begin
  if FTransparent <> AValue then
  begin
    FTransparent := AValue;
    Invalidate;
  end;
end;

procedure TCustomTabView.SetShowBottomLine(AValue: Boolean);
begin
  if FShowBottomLine <> AValue then
  begin
    FShowBottomLine := AValue;
    Invalidate;
  end;
end;

procedure TCustomTabView.SetTabMinWidth(AValue: Integer);
begin
  if AValue >= 0 then
  begin
    FTabMinWidth := AValue;
    Invalidate;
  end;
end;

procedure TCustomTabView.SetTabMaxWidth(AValue: Integer);
begin
  if AValue >= 0 then
  begin
    FTabMaxWidth := AValue;
    Invalidate;
  end;
end;

procedure TCustomTabView.SetShowAddTabButton(AValue: Boolean);
begin
  if AValue <> FShowAddTabButton then
  begin
    FShowAddTabButton := AValue;
    if FShowAddTabButton then
    begin
      FAddTabButton := GetButtonClass.Create(Self);
      FAddTabButton.ButtonStyle := vcbsAdd;
      FAddTabButton.Visible := False;
      FAddTabButton.OnClick := AddTabButtonClick;
      FAddTabButton.OnGetIconColor := GetButtonIconColor;
      FAddTabButton.Parent := Self;
      Invalidate;
      AdjustButtons;
      FAddTabButton.Visible := True;
    end
    else
    begin
      FreeAndNil(FAddTabButton);
      Invalidate;
    end;
  end;
end;

procedure TCustomTabView.SetShowTabsMenuButton(AValue: Boolean);
begin
  if AValue <> FShowTabsMenuButton then
  begin
    FShowTabsMenuButton := AValue;
    if FShowTabsMenuButton then
    begin
      FTabsMenuButton := GetButtonClass.Create(Self);
      FTabsMenuButton.ButtonStyle := vcbsMenu;
      FTabsMenuButton.Visible := False;
      FTabsMenuButton.OnMenuTrack := MenuButtonClick;
      FTabsMenuButton.OnGetIconColor := GetButtonIconColor;
      FTabsMenuButton.Parent := Self;
      Invalidate;
      AdjustButtons;
      FTabsMenuButton.Visible := True;
    end
    else
    begin
      FreeAndNil(FTabsMenu);
      FreeAndNil(FTabsMenuButton);
      AdjustButtons;
      Invalidate;
    end;
  end;
end;

procedure TCustomTabView.SetTabWidth(AValue: Integer);
begin
  if AValue >= 0 then
  begin
    FTabWidth := AValue;
    Invalidate;
  end;
end;

procedure TCustomTabView.UpdateTab(AIndex: Integer);
begin
  if (AIndex >= FFirstDrawIndex) and (AIndex <= FLastDrawIndex) then
    Invalidate;
end;

procedure TCustomTabView.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

procedure TCustomTabView.DrawCloseButton(ACanvas: TCanvas; ATab: TTabViewTab; ARect: TRect);
var
  LStyle: TCustomStyleServices;
  LIconColor: TColor;
  LDetails: TThemedElementDetails;
begin
  if ARect.IsEmpty then
    Exit;

  LStyle := StyleServices(Self);
  LIconColor := LStyle.GetSystemColor(FForegroundColor);
  if LStyle.Enabled then
  begin
    if (ATab.CloseButtonMouseIn and ATab.CloseButtonMouseDown) or ATab.CloseButtonMouseIn then
    begin
      if ATab.CloseButtonMouseIn and ATab.CloseButtonMouseDown then
        LDetails := LStyle.GetElementDetails(ttbButtonPressed)
      else
        LDetails := LStyle.GetElementDetails(ttbButtonHot);
      LStyle.DrawElement(ACanvas.Handle, LDetails,
        ARect, nil, FCurrentPPI);
      LStyle.GetElementColor(LDetails, ecTextColor, LIconColor);
    end
    else
    if ATab.State in [tvtsSelected, tvtsHot] then
    begin
      if ATab.State =  tvtsSelected then
        LDetails := LStyle.GetElementDetails(ttTabItemSelected)
      else
      if LStyle.IsSystemStyle and TOSVersion.Check(10) then
        LDetails := LStyle.GetElementDetails(ttTabItemLeftEdgeHot)
      else
        LDetails := LStyle.GetElementDetails(ttTabItemHot);
      if not LStyle.GetElementColor(LDetails, ecTextColor, LIconColor) then
        LIconColor := clBtnText;
    end;
  end
  else
  begin
    if ATab.CloseButtonMouseIn and ATab.CloseButtonMouseDown then
      DrawFrameControl(ACanvas.Handle, ARect, DFC_BUTTON, DFCS_BUTTONPUSH or DFCS_PUSHED)
    else
    if ATab.CloseButtonMouseIn then
      DrawFrameControl(ACanvas.Handle, ARect, DFC_BUTTON, DFCS_BUTTONPUSH);
  end;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Brush.Color := ACanvas.Pixels[ARect.CenterPoint.X, ARect.CenterPoint.Y];
  DrawCloseIcon(ACanvas, ARect, LIconColor, cCloseButtonIconSize, FCurrentPPI);
end;

procedure TCustomTabView.DrawTab(ACanvas: TCanvas; AIndex: Integer);
var
  LStyle: TCustomStyleServices;
  LThemedTab: TThemedTab;
  LTab: TTabViewTab;
  LDetails:  TThemedElementDetails;
  R: TRect;
  LTextColor: TColor;
  LTextRect: TRect;
  LFlags: Longint;
  LDrawSeparator: Boolean;
  LDrawRect: TRect;
  LTabBGColor: TColor;
  LCaption: string;
  LSaveDC: Integer;
  LDrawDefaultContent: Boolean;
begin
  if Assigned(FOnDrawTab) then
  begin
    FOnDrawTab(Self, FTabs[AIndex], ACanvas);
    Exit;
  end;

  LTab := Tabs[AIndex];
  if FMouseDragTabIndex = -1 then
  begin
    if AIndex = FTabIndex then
      LTab.FState := tvtsSelected
    else
    if LTab.FState = tvtsSelected then
      LTab.FState := tvtsNormal;
  end
  else
  begin
    if AIndex = FMouseDragTabIndex then
      LTab.FState := tvtsSelected
    else
      LTab.FState := tvtsNormal;
  end;
  LDrawRect := LTab.BoundsRect;
  ACanvas.Brush.Style := bsSolid;
  LStyle := StyleServices(Self);
  LTextRect := LDrawRect;
  InflateRect(LTextRect, -ScaleValue(cTabContentMargin), -ScaleValue(cTabContentMargin));
  LDrawSeparator := True;
  if seFont in StyleElements then
    LTextColor := LStyle.GetSystemColor(FForegroundColor)
  else
    LTextColor := Font.Color;
  if (LTab.State in [tvtsSelected, tvtsHot]) then
  begin
    R := LDrawRect;
    if LTab.State = tvtsSelected then
      Inc(R.Bottom, 1 + GetBottomMargin);

    if LStyle.Enabled then
    begin
      if LTab.State = tvtsSelected then
        LThemedTab := ttTabItemSelected
      else
      begin
        if LStyle.IsSystemStyle and TOSVersion.Check(10) then
          LThemedTab := ttTabItemLeftEdgeHot
        else
          LThemedTab := ttTabItemHot;
      end;
      LDetails := LStyle.GetElementDetails(LThemedTab);
      LSaveDC := SaveDC(ACanvas.Handle);
      try
        LDrawSeparator := False;
        LStyle.DrawElement(ACanvas.Handle, LDetails, R);
      finally
        RestoreDC(ACanvas.Handle, LSaveDC);
      end;
      if seFont in StyleElements then
        if not LStyle.GetElementColor(LDetails, ecTextColor, LTextColor) then
           LTextColor := clBtnText;
    end
    else
    if LTab.State = tvtsSelected then
    begin
      LDrawSeparator := False;
      ACanvas.Brush.Style := bsSolid;
      ACanvas.Brush.Color := cTabFillColor;
      ACanvas.FillRect(R);
      ACanvas.Pen.Color := cFrameColor;
      ACanvas.MoveTo(R.Left, R.Bottom);
      ACanvas.LineTo(R.Left, R.Top);
      ACanvas.LineTo(R.Right, R.Top);
      ACanvas.LineTo(R.Right, R.Bottom);
    end;
  end;

  LTabBGColor := ACanvas.Pixels[LDrawRect.CenterPoint.X, LDrawRect.CenterPoint.Y];

  if FTabOptions.ShowCloseButton then
  begin
    R := GetCloseButtonRect(LDrawRect);
    LSaveDC := SaveDC(ACanvas.Handle);
    try
      DrawCloseButton(ACanvas, LTab, R);
    finally
      RestoreDC(ACanvas.Handle, LSaveDC);
    end;
    if UseRightToLeftAlignment then
      Inc(LTextRect.Left, R.Width + ScaleValue(cCloseButtonMargin))
    else
      Dec(LTextRect.Right, R.Width + ScaleValue(cCloseButtonMargin));
  end;

  ACanvas.Font.Color := LTextColor;
  LDrawDefaultContent := True;
  if Assigned(FOnDrawTabContent) then
    FOnDrawTabContent(Self, LTab, ACanvas, LTextRect, LDrawDefaultContent);

  if LDrawDefaultContent then
  begin
    if (FImages <> nil) and (LTab.ImageIndex >= 0) and (LTab.ImageIndex < FImages.Count) then
    begin
      if UseRightToLeftAlignment then
      begin
        FImages.Draw(ACanvas, LTextRect.Right - FImages.Width, LTextRect.CenterPoint.Y - FImages.Width div 2, LTab.ImageIndex, True);
        Dec(LTextRect.Right, FImages.Width + ScaleValue(cSpaceImageText));
      end
      else
      begin
        FImages.Draw(ACanvas, LTextRect.Left, LTextRect.CenterPoint.Y - FImages.Width div 2, LTab.ImageIndex, True);
        Inc(LTextRect.Left, FImages.Width + ScaleValue(cSpaceImageText));
      end;
    end;
    LCaption := LTab.Caption;
    ACanvas.Brush.Style := bsClear;
    LFlags := DT_LEFT or DT_VCENTER or DT_END_ELLIPSIS or DT_NOPREFIX;
    if not FTabOptions.WordWrap then
      LFlags := LFlags or DT_SINGLELINE;
    R := TRect.Create(0, 0, LTextRect.Width, LTextRect.Height);
    DrawText(ACanvas.Handle, LCaption, Length(LCaption), R, LFlags or DT_CALCRECT);
    LTextRect.Top := Max(LDrawRect.Top, LTextRect.CenterPoint.Y - R.Height div 2);
    LTextRect.Bottom := Min(LDrawRect.Bottom, LTextRect.Top + R.Height);
    DrawText(ACanvas.Handle, LCaption, Length(LCaption), LTextRect, DrawTextBiDiModeFlags(LFlags));
  end;

  if LDrawSeparator then
  begin
    R := LDrawRect;
    if UseRightToLeftAlignment then
      R.Left := R.Left - 1
    else
      R.Left := R.Right;
    R.Right := R.Left + 1;
    Inc(R.Top, ScaleValue(cSeparatorMargins));
    Dec(R.Bottom, ScaleValue(cSeparatorMargins));
    FillRectAlpha(ACanvas, R, LStyle.GetSystemColor(FForegroundColor), cSeparatorAlphaValue);
  end;

  if (FFocusedTabIndex = AIndex) and Focused then
  begin
    R := LDrawRect;
    InflateRect(R, -ScaleValue(cFocusFrameMargin), -ScaleValue(cFocusFrameMargin));
    ACanvas.Brush.Style := bsSolid;
    ACanvas.Brush.Color := LTabBGColor;
    ACanvas.DrawFocusRect(R);
  end;
end;

function TCustomTabView.GetButtonClass: TViewControlButtonClass;
begin
  Result := TViewControlButton;
end;

function TCustomTabView.GetTabWidth(ATab: TTabViewTab): Integer;
var
  R: TRect;
  W: Integer;
  LCaption: string;
  LFlags: Longint;
begin
  Result := ScaleValue(cMinTabWidth);
  if FTabWidth > Result then
    Exit(FTabWidth);

  if ATab.Width > 0 then
    Exit(Max(ATab.Width, ScaleValue(cMinTabWidth)));

  LCaption := ATab.Caption;
  LFlags := DT_NOPREFIX or DT_CALCRECT;
  if not FTabOptions.WordWrap then
    LFlags := LFlags or DT_SINGLELINE;

  DrawText(Canvas.Handle,
    PChar(LCaption), Length(LCaption), R, LFlags);
  W := R.Width + ScaleValue(cTabContentMargin) * 2;
  if FTabOptions.ShowCloseButton then
    Inc(W, ScaleValue(cCloseButtonSize + cCloseButtonMargin));

  if (FImages <> nil) and (ATab.ImageIndex >= 0) and (ATab.ImageIndex < FImages.Count) then
   Inc(W, FImages.Width + ScaleValue(cSpaceImageText));


  if (FTabMinWidth > 0) and (W < TabMinWidth) then
    W := FTabMinWidth
  else
  if (FTabMaxWidth > 0) and (W > FTabMaxWidth) then
    W := FTabMaxWidth;

  if W > Result then
    Result := W;
end;

function TCustomTabView.GetBottomMargin: Integer;
begin
  if FShowBottomLine then
    Result := 1
  else
    Result := 0;
end;

function TCustomTabView.GetActiveTab: TTabViewTab;
begin
  if (FTabIndex >= 0) and (FTabIndex < FTabs.Count) then
    Result := FTabs[FTabIndex]
  else
    Result := nil;
end;

function TCustomTabView.GetTabsRect: TRect;
var
  LLeftMargin, LRightMargin: Integer;
begin
  LLeftMargin := ScaleValue(cTabsLeftOffset);
  LRightMargin := GetTabsMenuButtonRect.Width;
  if FShowAddTabButton then
    Inc(LRightMargin, ScaleValue(cAddTabButtonSize + 10));
  if UseRightToLeftAlignment then
    Result := TRect.Create(LRightMargin, 0, Width - LLeftMargin, Height - GetBottomMargin)
  else
    Result := TRect.Create(LLeftMargin, 0, Width - LRightMargin, Height - GetBottomMargin);
end;

function TCustomTabView.GetTabsMenuButtonRect: TRect;
begin
  if FShowTabsMenuButton then
  begin
    if UseRightToLeftAlignment then
      Result := TRect.Create(1, 0, 1 + Min(Round(Height * 0.8) - 1, GetSystemMetrics(SM_CYVSCROLL) * 2) - 2, Height - GetBottomMargin)
    else
      Result := TRect.Create(Width - Min(Round(Height * 0.8) - 1, GetSystemMetrics(SM_CYVSCROLL) * 2) - 2, 0, Width - 1, Height - GetBottomMargin)
  end
  else
    Result := TRect.Empty;
end;

function TCustomTabView.GetCloseButtonRect(ARect: TRect): TRect;
var
  LButtonSize: Integer;
  LMargin: Integer;
begin
  if ARect.IsEmpty or not FTabOptions.ShowCloseButton then
    Result := TRect.Empty
  else
  begin
    LButtonSize := ScaleValue(cCloseButtonSize);
    LMargin := ScaleValue(cTabContentMargin);
    if UseRightToLeftAlignment then
    begin
      Result.Left := ARect.Left + LMargin;
      Result.Right := Result.Left + LButtonSize;
    end
    else
    begin
      Result.Left := ARect.Right - LButtonSize - LMargin;
      Result.Right := Result.Left + LButtonSize;
    end;
    Result.Top := ARect.CenterPoint.Y - LButtonSize div 2;
    Result.Bottom := Result.Top + LButtonSize;
  end;
end;

function TCustomTabView.GetActiveTabIndex: Integer;
var
  I: Integer;
begin
  for I := 0 to FTabs.Count - 1 do
    if FTabs[I].State = tvtsSelected then
      Exit(I);
  Result := -1;
end;

procedure TCustomTabView.ScrollToTab(AIndex: Integer);
var
  I, J, W: Integer;
  LTabsRect: TRect;
begin
  if FStopScrolling then
    Exit;

  if FLeftScrollButton = nil then
     Exit;

  if AIndex = -1 then
    AIndex := GetActiveTabIndex;

  if AIndex < FFirstDrawIndex then
  begin
    FFirstDrawIndex := AIndex;
    Invalidate;
  end
  else
  if AIndex > FLastContainsIndex then
  begin
    J := AIndex;
    LTabsRect := GetTabsRect;
    if UseRightToLeftAlignment then
    begin
      W := LTabsRect.Right - GetTabWidth(Tabs[J]) - FRightScrollButton.Width;
      for I := J - 1 downto 0 do
      begin
        W := W - GetTabWidth(Tabs[I]);
        if (W > LTabsRect.Left + FLeftScrollButton.Width) and (J > 0) then
          Dec(J)
        else
          Break;
      end;
    end
    else
    begin
      W := GetTabWidth(Tabs[J]) + LTabsRect.Left + FLeftScrollButton.Width;
      for I := J - 1 downto 0 do
      begin
        W := W + GetTabWidth(Tabs[I]);
        if (W < LTabsRect.Right - FRightScrollButton.Width) and (J > 0) then
          Dec(J)
        else
          Break;
      end;
    end;
    FFirstDrawIndex := J;
    Invalidate;
  end;

  FScrollPosition := FFirstDrawIndex;
end;

procedure TCustomTabView.CheckMenuButton;
begin
  if (FTabsMenuButton <> nil) then
    FTabsMenuButton.Enabled := FTabs.Count > 0;
end;

procedure TCustomTabView.CheckScrollButtons(ARect: TRect);
var
  I, X: Integer;
begin
  if FStopScrolling then
    Exit;

  X := ARect.Left;
  for I := 0 to Tabs.Count - 1 do
  begin
    X := X + GetTabWidth(Tabs[I]);
    if X > ARect.Right then
    begin
      if FLeftScrollButton = nil then
        ShowScrollButtons;
      Exit;
    end;
  end;
  if FLeftScrollButton <> nil then
    HideScrollButtons;

  CheckMenuButton;
end;

procedure TCustomTabView.CalcTabRectsRTL;
var
  I, J: Integer;
  X, Y, W: Integer;
  LTabsRect: TRect;
  LScrollWidth: Integer;
begin
  LTabsRect := GetTabsRect;
  CheckScrollButtons(LTabsRect);
  if FTabs.Count = 0 then
  begin
    if FShowAddTabButton and (FAddTabButton <> nil) then
    begin
      W := ScaleValue(cAddTabButtonSize);
      X := LTabsRect.Right - ScaleValue(5) - W;
      Y := LTabsRect.CenterPoint.Y - W div 2 + 1;
      if FShowBottomLine then
        Dec(Y);
      FAddTabButton.SetBounds(X, Y, W, W);
    end;
    Exit;
  end;
  Canvas.Font := Self.Font;
  if FLeftScrollButton <> nil then
    LScrollWidth := FLeftScrollButton.Width
  else
    LScrollWidth := 0;

  X := LTabsRect.Right - LScrollWidth;

  if FFirstDrawIndex > Tabs.Count - 1 then
    FFirstDrawIndex := Tabs.Count - 1;
  if FFirstDrawIndex < 0 then
    FFirstDrawIndex := 0;
  FLastDrawIndex := FFirstDrawIndex;
  FLastContainsIndex := FLastDrawIndex;

  for I := FFirstDrawIndex to Tabs.Count - 1 do
  begin
    W := GetTabWidth(Tabs[I]);
    Tabs[I].FBoundsRect := TRect.Create(X - W, LTabsRect.Top, X, LTabsRect.Bottom);
    if FTabs[I].FBoundsRect.Left >= LTabsRect.Left + LScrollWidth then
      FLastContainsIndex := I;
    if FTabs[I].FBoundsRect.Left >= LTabsRect.Left then
      FLastDrawIndex := I
    else
      Break;
    Dec(X, W);
  end;

   if LScrollWidth <> 0 then
    FScrollMax := FFirstDrawIndex + (Tabs.Count - FLastContainsIndex - 1);

  if (FFirstDrawIndex > 0) and (FLastContainsIndex = FTabs.Count - 1) and not FStopScrolling then
  begin
    J := FFirstDrawIndex;
    W := LScrollWidth;
    for I  := FFirstDrawIndex - 1 downto 0 do
    begin
      W := W + GetTabWidth(Tabs[I]);
      if (FTabs[FLastContainsIndex].BoundsRect.Left - W > LTabsRect.Left + LScrollWidth) and (J > 0) then
        Dec(J)
      else
        Break;
    end;
    if J <> FFirstDrawIndex then
    begin
      FFirstDrawIndex := J;
      CalcTabRects;
    end;
  end;
  
  if FShowAddTabButton and (FAddTabButton <> nil) then
  begin
    W := ScaleValue(cAddTabButtonSize);
    if LScrollWidth > 0 then
      X := LTabsRect.Left - ScaleValue(5) - W
    else
      X := FTabs[FLastDrawIndex].FBoundsRect.Left - ScaleValue(5) - W;
    Y := LTabsRect.CenterPoint.Y - W div 2 + 1;
    if FShowBottomLine then
      Dec(Y);
    FAddTabButton.SetBounds(X, Y, W, W);
  end;
end;

procedure TCustomTabView.CalcTabRects;
var
  I, J: Integer;
  X, Y, W: Integer;
  LTabsRect: TRect;
  LScrollWidth: Integer;
begin
  if UseRightToLeftAlignment then
  begin
    CalcTabRectsRTL;
    Exit;
  end;
  
  LTabsRect := GetTabsRect;
  CheckScrollButtons(LTabsRect);
  if FTabs.Count = 0 then
  begin
    if FShowAddTabButton and (FAddTabButton <> nil) then
    begin
      W := ScaleValue(cAddTabButtonSize);
      X := LTabsRect.Left + ScaleValue(5);
      Y := LTabsRect.CenterPoint.Y - W div 2 + 1;
      if FShowBottomLine then
        Dec(Y);
      FAddTabButton.SetBounds(X, Y, W, W);
    end;
    Exit;
  end;
  Canvas.Font := Self.Font;
  if FLeftScrollButton <> nil then
    LScrollWidth := FLeftScrollButton.Width
  else
    LScrollWidth := 0;

  X := LTabsRect.Left + LScrollWidth;

  if FFirstDrawIndex > Tabs.Count - 1 then
    FFirstDrawIndex := Tabs.Count - 1;
  if FFirstDrawIndex < 0 then
    FFirstDrawIndex := 0;
  FLastDrawIndex := FFirstDrawIndex;
  FLastContainsIndex := FLastDrawIndex;

  for I := FFirstDrawIndex to Tabs.Count - 1 do
  begin
    W := GetTabWidth(Tabs[I]);
    Tabs[I].FBoundsRect := TRect.Create(X, LTabsRect.Top, X + W, LTabsRect.Bottom);
    if FTabs[I].FBoundsRect.Right <= LTabsRect.Right - LScrollWidth then
      FLastContainsIndex := I;
    if FTabs[I].FBoundsRect.Left <= LTabsRect.Right then
      FLastDrawIndex := I
    else
      Break;
    Inc(X, W);
  end;

   if LScrollWidth <> 0 then
    FScrollMax := FFirstDrawIndex + (Tabs.Count - FLastContainsIndex - 1);

  if (FFirstDrawIndex > 0) and (FLastContainsIndex = FTabs.Count - 1) and not FStopScrolling then
  begin
    J := FFirstDrawIndex;
    W := LScrollWidth;
    for I  := FFirstDrawIndex - 1 downto 0 do
    begin
      W := W + GetTabWidth(Tabs[I]);
      if (FTabs[FLastContainsIndex].BoundsRect.Right + W < LTabsRect.Right - LScrollWidth) and (J > 0) then
        Dec(J)
      else
        Break;
    end;
    if J <> FFirstDrawIndex then
    begin
      FFirstDrawIndex := J;
      CalcTabRects;
    end;
  end; 
  
  if FShowAddTabButton and (FAddTabButton <> nil) then
  begin
    W := ScaleValue(cAddTabButtonSize);
    if LScrollWidth > 0 then
      X := LTabsRect.Right + ScaleValue(5)
    else
      X := FTabs[FLastDrawIndex].FBoundsRect.Right + ScaleValue(5);
    Y := LTabsRect.CenterPoint.Y - W div 2 + 1;
    if FShowBottomLine then
      Dec(Y);
    FAddTabButton.SetBounds(X, Y, W, W);
  end;
end;

procedure TCustomTabView.DrawTabs(ACanvas: TCanvas);
var
  I: Integer;
  LTabsRect: TRect;
  LTabRect: TRect;
  LSaveDC: Integer;
  LScrollOffset: Integer;
begin
  CalcTabRects;
  if FTabs.Count = 0 then
    Exit;
  if FLeftScrollButton = nil then
    LScrollOffset := 0
  else
    LScrollOffset := FLeftScrollButton.Width;
  ACanvas.Font.Assign(Font);
  LTabsRect := GetTabsRect;
  LSaveDC := SaveDC(ACanvas.Handle);
  try
    IntersectClipRect(ACanvas.Handle,
      LTabsRect.Left + LScrollOffset, LTabsRect.Top, LTabsRect.Right - LScrollOffset, LTabsRect.Bottom + GetBottomMargin);
    for I := FFirstDrawIndex to FLastDrawIndex do
      if I <> FMouseDragTabIndex then
        DrawTab(ACanvas, I);
    if IsTabIndexAvailable(FMouseDragTabIndex) then
    begin
      LTabRect := FTabs[FMouseDragTabIndex].BoundsRect;
      LSaveDC := SaveDC(ACanvas.Handle);
      if UseRightToLeftAlignment then
      begin
        if not ((FMouseDragTabIndex = 0) and (FMouseDragTabX + LTabRect.Width > LTabRect.Right)) and
           not ((FMouseDragTabIndex = FTabs.Count - 1) and (FMouseDragTabX < LTabRect.Left)) then
        begin
          FTabs[FMouseDragTabIndex].FBoundsRect :=
            TRect.Create(FMouseDragTabX, LTabRect.Top, FMouseDragTabX + LTabRect.Width, LTabRect.Bottom);
        end;
      end
      else
      begin
        if not ((FMouseDragTabIndex = 0) and (FMouseDragTabX < LTabRect.Left)) and
           not ((FMouseDragTabIndex = FTabs.Count - 1) and (FMouseDragTabX > LTabRect.Left)) then
        begin
          FTabs[FMouseDragTabIndex].FBoundsRect :=
            TRect.Create(FMouseDragTabX, LTabRect.Top, FMouseDragTabX + LTabRect.Width, LTabRect.Bottom);
        end;
      end;
      DrawTab(ACanvas, FMouseDragTabIndex);
      FTabs[FMouseDragTabIndex].FBoundsRect := LTabRect;
    end;
  finally
    RestoreDC(ACanvas.Handle, LSaveDC);
  end;
end;

procedure TCustomTabView.DrawBackground(ACanvas: TCanvas);
var
  LStyle: TCustomStyleServices;
  LDetails: TThemedElementDetails;
  R: TRect;
begin
  LStyle := StyleServices(Self);
  R := TRect.Create(0, 0, Width, Height);
  if FTransparent then
  begin
    if LStyle.Enabled then
      LStyle.DrawParentBackground(Handle, ACanvas.Handle, nil, False)
    else
      PerformEraseBackground(Self, ACanvas.Handle);
  end
  else
  begin
    if not LStyle.Enabled or LStyle.IsSystemStyle then
      ACanvas.Brush.Color := Color
    else
      ACanvas.Brush.Color := LStyle.GetSystemColor(Color);
    ACanvas.FillRect(R);
  end;

  if FShowBottomLine then
  begin
    if LStyle.Enabled then
    begin
      R.Top := R.Bottom - 1;
      Inc(R.Bottom, 10);
      Dec(R.Left, 2);
      Inc(R.Right, 2);
      LDetails := LStyle.GetElementDetails(ttPane);
      LStyle.DrawElement(ACanvas.Handle, LDetails, R);
    end
    else
    begin
      ACanvas.Pen.Color := cFrameColor;
      ACanvas.MoveTo(0, R.Bottom - 1);
      ACanvas.LineTo(R.Right, R.Bottom - 1);
    end;
  end;
end;

procedure TCustomTabView.DrawTabsBar(ACanvas: TCanvas);
begin
  DrawBackground(ACanvas);
  DrawTabs(ACanvas);
end;

procedure TCustomTabView.Paint;
var
  LBuffer: TBitmap;
begin
  if (Width = 0) or (Height = 0) then
    Exit;

  if DoubleBuffered or CanUseDwmBufferedPaint then
    DrawTabsBar(Canvas)
  else
  begin
    LBuffer := TBitmap.Create(Width, Height);
    try
      DrawTabsBar(LBuffer.Canvas);
      Canvas.Draw(0, 0, LBuffer);
    finally
      LBuffer.Free;
    end;
  end;
end;

function TCustomTabView.CanRequestDwmBufferedPaint: Boolean;
begin
  Result := DoubleBuffered and (Parent <> nil) and Parent.CanRequestDwmBufferedPaint;
end;

function TCustomTabView.IsTabIndexAvailable(const AIndex: Integer): Boolean;
begin
  Result := (AIndex >= 0) and (AIndex < FTabs.Count);
end;

function TCustomTabView.TabIndexFromPoint(P: TPoint): Integer;
var
  I: Integer;
begin
  Result := -1;
  if (FTabs.Count > 0) and (GetTabsRect.Contains(P)) then
  begin
    if FLastDrawIndex > Tabs.Count - 1 then
      FLastDrawIndex := Tabs.Count - 1;
    for I := FFirstDrawIndex to FLastDrawIndex do
      if FTabs[I].BoundsRect.Contains(P) then
        Exit(I);
  end;
end;

function TCustomTabView.TabFromPoint(P: TPoint): TTabViewTab;
var
  LIndex: Integer;
begin
  Result := nil;
  LIndex := TabIndexFromPoint(P);
  if LIndex <> -1 then
    Result := FTabs[LIndex];
end;

procedure TCustomTabView.DragScrollRTL;
var
  LTabsRect: TRect;
begin
  if (FLeftScrollButton <> nil) and IsTabIndexAvailable(FMouseDragTabIndex) then
  begin
    LTabsRect := GetTabsRect;
    if FMouseDragTabX < LTabsRect.Left then
    begin
      FScrollPosition := Min(FScrollPosition + 1, FScrollMax);
      if FFirstDrawIndex <> FScrollPosition then
      begin
        FFirstDrawIndex := FScrollPosition;
        CalcTabRects;
        FTabs[FMouseDragTabIndex].Index := FLastDrawIndex;
        FMouseDragTabIndex := FLastDrawIndex;
        Invalidate;
      end;
    end
    else
    if FMouseDragTabX + FTabs[FMouseDragTabIndex].BoundsRect.Width > LTabsRect.Right - FRightScrollButton.Width then
    begin
      FScrollPosition := Max(FScrollPosition - 1, 0);
      if FFirstDrawIndex <> FScrollPosition then
      begin
        FFirstDrawIndex := FScrollPosition;
        FTabs[FMouseDragTabIndex].Index := FFirstDrawIndex;
        FMouseDragTabIndex := FFirstDrawIndex;
        Invalidate;
      end;
    end
    else
      StopDragScrollTimer;
  end;
end;

procedure TCustomTabView.DragScroll;
var
  LTabsRect: TRect;
begin
  if UseRightToLeftAlignment then
  begin
    DragScrollRTL;
    Exit;
  end;
  if (FLeftScrollButton <> nil) and IsTabIndexAvailable(FMouseDragTabIndex) then
  begin
    LTabsRect := GetTabsRect;
    if FMouseDragTabX < LTabsRect.Left then
    begin
      FScrollPosition := Max(FScrollPosition - 1, 0);
      if FFirstDrawIndex <> FScrollPosition then
      begin
        FFirstDrawIndex := FScrollPosition;
        FTabs[FMouseDragTabIndex].Index := FFirstDrawIndex;
        FMouseDragTabIndex := FFirstDrawIndex;
        Invalidate;
      end;
    end
    else
    if FMouseDragTabX + FTabs[FMouseDragTabIndex].BoundsRect.Width > LTabsRect.Right - FRightScrollButton.Width then
    begin
      FScrollPosition := Min(FScrollPosition + 1, FScrollMax);
      if FFirstDrawIndex <> FScrollPosition then
      begin
        FFirstDrawIndex := FScrollPosition;
        CalcTabRects;
        FTabs[FMouseDragTabIndex].Index := FLastDrawIndex;
        FMouseDragTabIndex := FLastDrawIndex;
        Invalidate;
      end;
    end
    else
      StopDragScrollTimer;
  end;
end;

procedure TCustomTabView.StartDragScrollTimer;
begin
  if not FDragScrolling then
  begin
    FDragScrolling := True;
    SetTimer(Handle, cDragScrollTimerID, 100, nil);
  end;
end;

procedure TCustomTabView.StopDragScrollTimer;
begin
  if FDragScrolling then
  begin
    KillTimer(Handle, cDragScrollTimerID);
    FDragScrolling := False;
  end;
end;

procedure TCustomTabView.MouseMove(Shift: TShiftState; X, Y: Integer);
var
  LIndex: Integer;
  LNeedUpdate: Boolean;
  LOldTabHotIndex: Integer;
  LMouseInCloseButton: Boolean;
  LTabsRect: TRect;
begin
  inherited;
  LNeedUpdate := False;

  if FTabOptions.Draggable and (FMouseDownX >= 0) and (Abs(X - FMouseDownX) > ScaleValue(5)) and (FMouseDragTabIndex = -1) then
    FMouseDragTabIndex := TabIndexFromPoint(TPoint.Create(FMouseDownX, Height div 2));

  if FTabOptions.Draggable and IsTabIndexAvailable(FMouseDragTabIndex) then
  begin
    LIndex := TabIndexFromPoint(TPoint.Create(FMouseDragTabX + FTabs[FMouseDragTabIndex].BoundsRect.Width div 2, Height div 2));
    FMouseDragTabX := FMouseDragTabX - (FMouseDownX - X);
    if UseRightToLeftAlignment then
    begin
      if IsTabIndexAvailable(LIndex) and
         (((X < FMouseDownX) and (FMouseDragTabX < FTabs[LIndex].BoundsRect.CenterPoint.X) and (LIndex > FMouseDragTabIndex)) or
         ((X > FMouseDownX) and (FMouseDragTabX + FTabs[FMouseDragTabIndex].BoundsRect.Width > FTabs[LIndex].BoundsRect.CenterPoint.X) and (LIndex < FMouseDragTabIndex))) then
      begin
        FTabs[FMouseDragTabIndex].Index := LIndex;
        FMouseDragTabIndex := LIndex;
        FTabHotIndex := LIndex;
      end;
      FMouseDownX := X;
      Invalidate;
      LTabsRect := GetTabsRect;
      if FLeftScrollButton <> nil then
      begin
        if (FMouseDragTabX + FTabs[FMouseDragTabIndex].BoundsRect.Width > LTabsRect.Right - FRightScrollButton.Width) or
           (FMouseDragTabX < LTabsRect.Left + FLeftScrollButton.Width)
        then
          StartDragScrollTimer
        else
          StopDragScrollTimer;
      end;
    end
    else
    begin
      if IsTabIndexAvailable(LIndex) and
         (((X < FMouseDownX) and (FMouseDragTabX < FTabs[LIndex].BoundsRect.CenterPoint.X) and (LIndex < FMouseDragTabIndex)) or
         ((X > FMouseDownX) and (FMouseDragTabX + FTabs[FMouseDragTabIndex].BoundsRect.Width > FTabs[LIndex].BoundsRect.CenterPoint.X) and (LIndex > FMouseDragTabIndex))) then
      begin
        FTabs[FMouseDragTabIndex].Index := LIndex;
        FMouseDragTabIndex := LIndex;
        FTabHotIndex := LIndex;
      end;
      FMouseDownX := X;
      Invalidate;
      LTabsRect := GetTabsRect;
      if FLeftScrollButton <> nil then
      begin
        if (FMouseDragTabX < LTabsRect.Left + FLeftScrollButton.Width) or
           (FMouseDragTabX + FTabs[FMouseDragTabIndex].BoundsRect.Width > LTabsRect.Right - FRightScrollButton.Width)
        then
          StartDragScrollTimer
        else
          StopDragScrollTimer;
      end;
    end;
    Exit;
  end;

  LIndex := TabIndexFromPoint(TPoint.Create(X, Y));

  if FTabOptions.ShowHints then
  begin
    if (FTabHintActivatingIndex <> LIndex) and (FTabHintActivatingIndex <> -1) then
    begin
      FTabHintActiveIndex := -1;
      HideTabHint;
    end;
    if (LIndex <> -1) and (FTabs[LIndex].Hint <> '') and (LIndex <> FTabHotIndex) then
    begin
      FTabHintActiveIndex := LIndex;
      ShowTabHint(LIndex);
    end;
  end;

  LOldTabHotIndex := FTabHotIndex;
  if (LIndex <> -1) and (FTabs[LIndex].FState = tvtsNormal) then
  begin
    FTabs[LIndex].FState := tvtsHot;
    LNeedUpdate := True;
  end;
  if FTabHotIndex <> LIndex then
  begin
    if IsTabIndexAvailable(FTabHotIndex) and (FTabs[FTabHotIndex].FState <> tvtsSelected) then
    begin
      FTabs[FTabHotIndex].FState := tvtsNormal;
      LNeedUpdate := True;
    end;
    FTabHotIndex := LIndex;
  end;
  if FTabOptions.ShowCloseButton then
  begin
    if LIndex <> -1 then
    begin
      LMouseInCloseButton := GetCloseButtonRect(FTabs[LIndex].BoundsRect).Contains(TPoint.Create(X, Y));
      if LMouseInCloseButton and not FTabs[LIndex].FCloseButtonMouseIn then
      begin
        FTabs[LIndex].FCloseButtonMouseIn := True;
        LNeedUpdate := True;
      end
      else
      if not LMouseInCloseButton and FTabs[LIndex].FCloseButtonMouseIn then
      begin
        FTabs[LIndex].FCloseButtonMouseIn := False;
        LNeedUpdate := True;
      end;
    end;
    if (LOldTabHotIndex <> LIndex) and IsTabIndexAvailable(LOldTabHotIndex) and FTabs[LOldTabHotIndex].FCloseButtonMouseIn then
    begin
      FTabs[LOldTabHotIndex].FCloseButtonMouseIn := False;
      LNeedUpdate := True;
    end;
  end;

  if LNeedUpdate then
    Invalidate;
end;

procedure TCustomTabView.TrackTabsMenu;
var
  R: TRect;
  P: TPoint;
begin
  if FTabsMenu = nil then
  begin
    FTabsMenu := TPopupMenu.Create(Self);
    FTabsMenu.Alignment := paRight;
    FTabsMenu.AutoHotkeys := maManual;
  end;
  R := GetTabsMenuButtonRect;
  if UseRightToLeftAlignment then
    P := ClientToScreen(TPoint.Create(R.Left, R.Bottom))
  else
    P := ClientToScreen(TPoint.Create(R.Right, R.Bottom));
  CreateTabsMenuItems(FTabsMenu.Items);
  FTabsMenu.Popup(P.X, P.Y);
end;

procedure TCustomTabView.MouseDown(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
var
  LTab: TTabViewTab;
begin
  inherited;
  if Button <> mbLeft then
    Exit;

  HideTabHint;

  LTab := TabFromPoint(TPoint.Create(X, Y));
  if LTab <> nil then
  begin
    if not (FTabOptions.ShowCloseButton and LTab.CloseButtonMouseIn) then
    begin
      FMouseDownX := X;
      FMouseDragTabX := LTab.BoundsRect.Left;
      TabIndex := LTab.Index;
    end
    else
    if FTabOptions.ShowCloseButton and GetCloseButtonRect(LTab.BoundsRect).Contains(TPoint.Create(X, Y)) then
    begin
      LTab.FCloseButtonMouseDown := True;
      FMouseCaptureTab := LTab;
      Invalidate;
    end;
  end;
end;

procedure TCustomTabView.ResetTabIndex;
var
  LTabIndex: Integer;
begin
  LTabIndex := FTabIndex;
  FTabIndex := -1;
  TabIndex := LTabIndex;
end;

procedure TCustomTabView.CloseTab(ATab: TTabViewTab);
var
  LCanClose: Boolean;
begin
  LCanClose := True;
  if Assigned(FOnCloseTab) then
    FOnCloseTab(Self, ATab, LCanClose);
  if LCanClose then
  begin
    FTabs.BeginUpdate;
    try
      FTabs.Delete(ATab.Index);
      if FTabIndex > FTabs.Count - 1 then
        FTabIndex := FTabs.Count - 1;
    finally
      FTabs.EndUpdate;
    end;
    ResetTabIndex;
    Invalidate;
  end;
end;

procedure TCustomTabView.DeleteTab(AIndex: Integer);
begin
  if (AIndex >= 0) and (AIndex <= FTabs.Count - 1) then
    CloseTab(FTabs[AIndex]);
end;

procedure TCustomTabView.MouseUp(Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  inherited;

  if Button <> mbLeft then
    Exit;

  FMouseDownX := -1;
  if FMouseDragTabIndex <> -1 then
  begin
    StopDragScrollTimer;
    FMouseDragTabIndex := -1;
    FTabIndex := GetActiveTabIndex;
    Invalidate;
  end;

  if FTabOptions.ShowCloseButton and (FMouseCaptureTab <> nil) then
  begin
    FMouseCaptureTab.FCloseButtonMouseDown := False;
    if FMouseCaptureTab.CloseButtonMouseIn then
    begin
      Invalidate;
      CloseTab(FMouseCaptureTab);
      FMouseCaptureTab := nil;
    end
  end;
end;

procedure TCustomTabView.StartMouseTimer;
begin
  KillTimer(Handle, cCheckMouseLeaveTimerID);
  SetTimer(Handle, cCheckMouseLeaveTimerID, 500, nil);
end;

procedure TCustomTabView.StopMouseTimer;
var
  LNeedUpdate: Boolean;
begin
  KillTimer(Handle, cCheckMouseLeaveTimerID);
  HideTabHint;
  LNeedUpdate := False;
  if IsTabIndexAvailable(FTabHotIndex) then
  begin
    if FTabs[FTabHotIndex].FState <> tvtsSelected then
      FTabs[FTabHotIndex].FState := tvtsNormal;
    FTabs[FTabHotIndex].FCloseButtonMouseIn := False;
    FTabHotIndex := -1;
    LNeedUpdate := True;
  end;
  if LNeedUpdate then
    Invalidate;
end;

procedure TCustomTabView.CMMouseEnter(var Message: TMessage);
begin
  inherited;
  StartMouseTimer;
end;

procedure TCustomTabView.CMMouseLeave(var Message: TMessage);
begin
  inherited;
  StopMouseTimer;
end;

procedure TCustomTabView.CheckMouseLeave;
begin
  if WindowFromPoint(TPoint.Create(Mouse.CursorPos.X, Mouse.CursorPos.Y)) <> Handle then
    StopMouseTimer;
end;

procedure TCustomTabView.CreateParams(var Params: TCreateParams);
begin
  inherited CreateParams(Params);
  Params.Style := Params.Style or WS_CLIPCHILDREN;
end;

procedure TCustomTabView.WMSize(var Message: TWMSIZE);
begin
  inherited;
  CalcTabRects;
  AdjustButtons;
end;

procedure TCustomTabView.AdjustButtons;
var
  W: Integer;
  R: TRect;
begin
  if FLeftScrollButton <> nil then
  begin
    W := GetSystemMetrics(SM_CYVSCROLL);
    R := GetTabsRect;
    FLeftScrollButton.SetBounds(R.Left, 0, W, Height - GetBottomMargin);
    FRightScrollButton.SetBounds(R.Right - W, 0, W, Height - GetBottomMargin);
  end;
  if FTabsMenuButton <> nil then
  begin
    R := GetTabsMenuButtonRect;
    FTabsMenuButton.SetBounds(R.Left, R.Top, R.Width, R.Height);
  end;
end;

procedure TCustomTabView.ShowScrollButtons;
begin
  if FLeftScrollButton = nil then
  begin
    FLeftScrollButton := GetButtonClass.Create(Self);
    FLeftScrollButton.ButtonStyle := vcbsScrollLeft;
    FLeftScrollButton.OnClick := ScrollButtonClick;
    FLeftScrollButton.OnGetIconColor := GetButtonIconColor;
    FLeftScrollButton.Visible := False;
    FLeftScrollButton.Parent := Self;
    FRightScrollButton := GetButtonClass.Create(Self);
    FRightScrollButton.ButtonStyle := vcbsScrollRight;
    FRightScrollButton.OnClick := ScrollButtonClick;
    FRightScrollButton.OnGetIconColor := GetButtonIconColor;
    FRightScrollButton.Visible := False;
    FRightScrollButton.Parent := Self;
    AdjustButtons;
    FLeftScrollButton.Visible := True;
    FRightScrollButton.Visible := True;
    Invalidate;
  end;
end;

procedure TCustomTabView.HideScrollButtons;
begin
  FreeAndNil(FLeftScrollButton);
  FreeAndNil(FRightScrollButton);
  Invalidate;
end;

procedure TCustomTabView.AddTab;
var
  LTab: TTabViewTab;
begin
  FTabs.BeginUpdate;
  try
    LTab := TTabViewTab(FTabs.Add);
    if Assigned(FOnInitTab) then
      FOnInitTab(Self, LTab);
  finally
    FTabs.EndUpdate;
  end;
  CalcTabRects;
  TabIndex := LTab.Index;
end;

procedure TCustomTabView.AddTabButtonClick(Sender: TObject);
begin
  AddTab;
end;

procedure TCustomTabView.GetButtonIconColor(Sender: TObject; AState: TButtonState; AMouseInControl: Boolean; var AColor: TColor);
var
  LStyle: TCustomStyleServices;
begin
  LStyle := StyleServices(Self);
  if not (AState in [bsDown, bsExclusive]) and not AMouseInControl then
    AColor := LStyle.GetSystemColor(FForegroundColor);
end;

procedure TCustomTabView.MenuButtonClick(Sender: TObject);
begin
  TrackTabsMenu;
end;

procedure TCustomTabView.ScrollButtonClick(Sender: TObject);
var
  LIsDecPos: Boolean;
begin
  if UseRightToLeftAlignment then
    LIsDecPos := Sender = FRightScrollButton
  else
    LIsDecPos := Sender = FLeftScrollButton;

  if LIsDecPos then
    FScrollPosition := Max(FScrollPosition - 1, 0)
  else
    FScrollPosition := Min(FScrollPosition + 1, FScrollMax);
  if FFirstDrawIndex <> FScrollPosition then
  begin
    FFirstDrawIndex := FScrollPosition;
    Invalidate;
  end;
end;

procedure TCustomTabView.WMMouseWheel(var Message: TWMMouseWheel);
begin
  if FMouseWheelScroll and (FLeftScrollButton <> nil) then
  begin
    if Message.WheelDelta > 0 then
      ScrollButtonClick(FLeftScrollButton)
    else
      ScrollButtonClick(FRightScrollButton);
   if FFirstDrawIndex <> FScrollPosition then
   begin
     HideTabHint;
     FFirstDrawIndex := FScrollPosition;
     Invalidate;
   end;
  end
  else
    inherited;
end;

procedure TCustomTabView.WndProc(var Message: TMessage);
begin
  inherited;
  case Message.Msg of
    CM_ENABLESCROLLING:
      FStopScrolling := False;
  end;
end;

procedure TCustomTabView.ChangeScale(M, D: Integer; isDpiChange: Boolean);
begin
  if not (csLoading in ComponentState) then
    FStopScrolling := True;
  FTabWidth := MulDiv(FTabWidth, M, D);
  FTabMinWidth := MulDiv(FTabMinWidth, M, D);
  FTabMaxWidth := MulDiv(FTabMaxWidth, M, D);
  for var I := 0 to FTabs.Count - 1 do
    FTabs[I].FWidth := MulDiv(FTabs[I].FWidth, M, D);
  inherited;
  if not (csLoading in ComponentState) then
    PostMessage(Handle, CM_ENABLESCROLLING, 0, 0);
end;

procedure TCustomTabView.CreateTabsMenuItems(AMenuItem: TMenuItem);
const
  cItemHeightSpaceAllDPI = 6;
  cPopupMenuBorderSizeAllDPI = 6;
var
  I, J: Integer;
  LMenuItem: TMenuItem;
  LCurrentSubMenuItem: TMenuItem;
  LMaxMenuItemCount: Integer;
  LMonitor: TMonitor;
  P: TPoint;
  LCaption: string;
begin
  AMenuItem.Clear;
  J := 0;
  LCurrentSubMenuItem := AMenuItem;
  P := ClientToScreen(TPoint.Create(0, Height));
  LMonitor := Screen.MonitorFromWindow(Handle);
  I := GetSystemMetrics(SM_CYMENUCHECK) + cItemHeightSpaceAllDPI;
  LMaxMenuItemCount := Max((LMonitor.WorkareaRect.Bottom - P.Y - cPopupMenuBorderSizeAllDPI) div I - 1, cMinMenuItemCount);
  for I := 0 to FTabs.Count - 1 do
  begin
    Inc(J);
    if J > LMaxMenuItemCount - 2 then
    begin
      J := 0;
      LMenuItem := TMenuItem.Create(Self);
      LMenuItem.Caption := '...';
      LCurrentSubMenuItem.Add(LMenuItem);
      LCurrentSubMenuItem := LMenuItem;
    end;
    LMenuItem := TMenuItem.Create(Self);
    LMenuItem.RadioItem := True;
    LCaption := FTabs[I].Caption;
    LMenuItem.Caption := LCaption;
    LMenuItem.Tag := I;
    LMenuItem.OnClick := OnTabsMenuItemClick;
    if I = FTabIndex then
      LMenuItem.Checked := True;
    LCurrentSubMenuItem.Add(LMenuItem);
  end;
end;

procedure TCustomTabView.OnTabsMenuItemClick(Sender: TObject);
begin
  if IsTabIndexAvailable(TMenuItem(Sender).Tag) then
    TabIndex :=  TMenuItem(Sender).Tag;
end;

procedure TCustomTabView.HideTabHint;
begin
  if not IsTabIndexAvailable(FTabHintActivatingIndex) then
    Exit;
  FTabHintActivatingIndex := -1;
  if FTabHintWindow <> nil then
    ShowWindow(FTabHintWindow.Handle, SW_HIDE);
  KillTimer(Handle, cShowHintTimerID);
  KillTimer(Handle, cHideHintTimerID);
end;

procedure TCustomTabView.ShowTabHint(AIndex: Integer);
begin
  if FTabHintActivatingIndex = -1 then
  begin
    FTabHintActivatingIndex := AIndex;
    SetTimer(Handle, cShowHintTimerID, Application.HintPause, nil);
  end;
end;

procedure TCustomTabView.ActivateTabHint;
var
  LMonitor: TMonitor;
  R: TRect;
  P: TPoint;
begin
  if not IsTabIndexAvailable(FTabHintActivatingIndex) then
    Exit;

  KillTimer(Handle, cShowHintTimerID);

  if FTabHintActivatingIndex <> FTabHintActiveIndex then
    Exit;

  if FTabHintWindow = nil then
    FTabHintWindow := THintWindow.Create(Self);
  FTabHintWindow.Bidimode := BidiMode;
  LMonitor := Screen.MonitorFromWindow(Handle);
  R := FTabHintWindow.CalcHintRect(LMonitor.WorkareaRect.Width div 2, FTabs[FTabHintActivatingIndex].Hint, nil);
  if UseRightToLeftAlignment then
    P := ClientToScreen(TPoint.Create(FTabs[FTabHintActivatingIndex].BoundsRect.Right - R.Width, FTabs[FTabHintActivatingIndex].BoundsRect.Bottom))
  else
    P := ClientToScreen(TPoint.Create(FTabs[FTabHintActivatingIndex].BoundsRect.Left, FTabs[FTabHintActivatingIndex].BoundsRect.Bottom));
  FTabHintWindow.ActivateHint(TRect.Create(P.X, P.Y, P.X + R.Width, P.Y + R.Height), FTabs[FTabHintActivatingIndex].Hint);
  SetTimer(Handle, cHideHintTimerID, Application.HintHidePause, nil);
end;

procedure TCustomTabView.WMTimer(var Message: TWMTimer);
begin
  inherited;
  case Message.TimerID of
    cCheckMouseLeaveTimerID:
      CheckMouseLeave;
    cDragScrollTimerID:
      DragScroll;
    cShowHintTimerID:
      ActivateTabHint;
    cHideHintTimerID:
      HideTabHint;
  end;
end;

procedure TCustomTabView.WMSetFocus(var Message: TWMSetFocus);
begin
  inherited;
  if FTabs.Count > 0 then
  begin
    if (FFocusedTabIndex < FFirstDrawIndex) or (FFocusedTabIndex > FLastDrawIndex)  then
      FFocusedTabIndex := FFirstDrawIndex;
    Invalidate;
  end;
end;

procedure TCustomTabView.WMNCHitTest(var Message: TCMHitTest);
var
  P: TPoint;
begin
  inherited;
  if FBackgroundHitTestTransparent and not (csDesigning in ComponentState) then
  begin
    P.X := Message.XPos;
    P.Y := Message.YPos;
    P := ScreenToClient(P);
    if not (FShowTabsMenuButton and GetTabsMenuButtonRect.Contains(P)) and (TabIndexFromPoint(P) = -1) then
      Message.Result := HTTRANSPARENT;
  end;
end;

procedure TCustomTabView.WMKillFocus(var Message: TWMSetFocus);
begin
  inherited;
  if FTabs.Count > 0 then
    Invalidate;
end;

procedure TCustomTabView.WMGetDlgCode(var Message: TWMGetDlgCode);
begin
  Message.Result := DLGC_WANTARROWS;
end;

procedure TCustomTabView.KeyUp(var Key: Word; Shift: TShiftState);
begin
  inherited KeyUp(Key, Shift);
  case Key of
    VK_RETURN, VK_SPACE:
    begin
      if IsTabIndexAvailable(FFocusedTabIndex) and (FFocusedTabIndex <> FTabIndex) then
        TabIndex := FFocusedTabIndex;
    end;
  end;
end;

procedure TCustomTabView.KeyDown(var Key: Word; Shift: TShiftState);
var
  LIndex: Integer;
begin
  inherited KeyDown(Key, Shift);
  
  if FTabs.Count = 0 then
    Exit;

  case Key of
    VK_UP, VK_LEFT:
    begin
      LIndex := FFocusedTabIndex;
      if UseRightToLeftAlignment then
      begin
        Inc(LIndex);
        if LIndex > FLastContainsIndex then
        begin
          if FLeftScrollButton <> nil then
          begin
            ScrollButtonClick(FLeftScrollButton);
            if FFirstDrawIndex <> FScrollPosition then
            begin
              FFirstDrawIndex := FScrollPosition;
              CalcTabRects;
            end;
        end;
        LIndex := FLastDrawIndex;
      end;
      end
      else
      begin
        Dec(LIndex);
        if LIndex < FFirstDrawIndex then
        begin
          if FLeftScrollButton <> nil then
          begin
            ScrollButtonClick(FLeftScrollButton);
            FFirstDrawIndex := FScrollPosition;
          end;
          LIndex := FFirstDrawIndex;
        end;
      end;

      if LIndex <> FFocusedTabIndex then
      begin
        FFocusedTabIndex := LIndex;
        Invalidate;
      end;
    end;

    VK_DOWN, VK_RIGHT:
    begin
      LIndex := FFocusedTabIndex;
      if UseRightToLeftAlignment then
      begin
        Dec(LIndex);
        if LIndex < FFirstDrawIndex then
        begin
          if FRightScrollButton <> nil then
          begin
            ScrollButtonClick(FRightScrollButton);
            FFirstDrawIndex := FScrollPosition;
          end;
          LIndex := FFirstDrawIndex;
        end;
      end
      else
      begin
        Inc(LIndex);
        if LIndex > FLastContainsIndex then
        begin
          if FRightScrollButton <> nil then
          begin
            ScrollButtonClick(FRightScrollButton);
            if FFirstDrawIndex <> FScrollPosition then
            begin
              FFirstDrawIndex := FScrollPosition;
              CalcTabRects;
            end;
          end;
          LIndex := FLastDrawIndex;
        end;
      end;
      if LIndex <> FFocusedTabIndex then
      begin
        FFocusedTabIndex := LIndex;
        Invalidate;
      end;
    end;

    VK_HOME:
    begin
      if (FLeftScrollButton <> nil) and (FScrollPosition <> 0) then
      begin
        FFirstDrawIndex := 0;
        FFocusedTabIndex := FFirstDrawIndex;
        Invalidate;
      end
      else
      if FFocusedTabIndex <> FFirstDrawIndex then
      begin
        FFocusedTabIndex := FFirstDrawIndex;
        Invalidate;
      end;
    end;

    VK_END:
    begin
    if (FRightScrollButton <> nil) and (FScrollPosition <> FScrollMax) then
      begin
        FFirstDrawIndex := FScrollMax;
        CalcTabRects;
        FFocusedTabIndex := FLastDrawIndex;
        Invalidate;
      end
      else
      if FFocusedTabIndex <> FLastDrawIndex then
      begin
        FFocusedTabIndex := FLastDrawIndex;
        Invalidate;
      end;
    end;
  end;
end;

end.

