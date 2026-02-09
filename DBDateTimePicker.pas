unit DBDateTimePicker;

interface

uses
  Messages, Classes, Controls, ComCtrls, Db, DbCtrls;

type
  TDBDateTimePicker = class(TDateTimePicker)
  private
    FDataLink: TFieldDataLink;
    FUpdating: Boolean;
    procedure DataChange(Sender: TObject);
    function GetDataField: string;
    function GetDataSource: TDataSource;
    function GetReadOnly: Boolean;
    procedure SetDataField(const Value: string);
    procedure SetDataSource(const Value: TDataSource);
    procedure SetReadOnly(const Value: Boolean);
    procedure UpdateData(Sender: TObject);
  protected
    procedure Loaded; override;
    procedure Change; override;
  public
    constructor Create(Owner: TComponent); override;
    destructor Destroy; override;
  published
    property DataField: string read GetDataField write SetDataField;
    property DataSource: TDataSource read GetDataSource write SetDataSource;
    property ReadOnly: Boolean read GetReadOnly write SetReadOnly default True;
  end;

procedure Register;

implementation

uses SysUtils, CommCtrl;

{ TDBDateTimePicker }

constructor TDBDateTimePicker.Create(Owner: TComponent);
begin
  inherited;
  FDataLink := TFieldDataLink.Create;
  FDataLink.Control := Self;
  FDataLink.OnDataChange := DataChange;
  FDataLink.OnUpdateData := UpdateData;
end;

destructor TDBDateTimePicker.Destroy;
begin
  FreeAndNil(FDataLink);
  inherited;
end;

procedure TDBDateTimePicker.DataChange(Sender: TObject);
var
  dt: TDateTime;
begin
  if FUpdating then
    Exit;
  if FDataLink.Field <> nil then
    dt := FDataLink.Field.AsDateTime
  else
    dt := Now;
  case Kind of
    dtkDate: Date := dt;
    dtkTime: Time := dt;
    else {dtkDateTime} DateTime := dt;
  end;
end;

function TDBDateTimePicker.GetDataField: string;
begin
  Result := FDataLink.FieldName;
end;

procedure TDBDateTimePicker.SetDataField(const Value: string);
begin
  FDataLink.FieldName := Value;
end;

function TDBDateTimePicker.GetDataSource: TDataSource;
begin
  Result := FDataLink.DataSource;
end;

procedure TDBDateTimePicker.SetDataSource(const Value: TDataSource);
begin
  if not (FDataLink.DataSourceFixed and (csLoading in ComponentState)) then
    FDataLink.DataSource := Value;
  if Value <> nil then
    Value.FreeNotification(Self);
end;

function TDBDateTimePicker.GetReadOnly: Boolean;
begin
  Result := FDataLink.ReadOnly;
end;

procedure TDBDateTimePicker.SetReadOnly(const Value: Boolean);
begin
  FDataLink.ReadOnly := Value;
end;

procedure TDBDateTimePicker.UpdateData(Sender: TObject);
begin
  if FUpdating then
    Exit;
  FUpdating := True;
  try
    FDataLink.DataSet.Edit;
    FDataLink.Field.AsDateTime := DateTime;
  finally
    FUpdating := False;
  end;
end;

procedure TDBDateTimePicker.Loaded;
begin
  inherited;
  if csDesigning in ComponentState then
    DataChange(Self);
end;

procedure TDBDateTimePicker.Change;
begin
  UpdateData(Self);
  inherited;
end;

procedure Register;
begin
  RegisterComponents('Data Controls', [TDBDateTimePicker]);
end;

end.

