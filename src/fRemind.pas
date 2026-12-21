unit fRemind;

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, FileUtil, LResources, Forms, Controls, Graphics, Dialogs,
  ExtCtrls, StdCtrls, maskedit, LCLtype;

type

  { TfrmReminder }

  TfrmReminder = class(TForm)
    btClose: TButton;
    pnlRemi: TPanel;
    pnlTop: TPanel;
    rbNone: TRadioButton;
    rbMin: TRadioButton;
    rbUTC: TRadioButton;
    RemindTimeSet: TEdit;
    RemindUThour: TEdit;
    lblRemi3: TLabel;
    RemiMemo: TMemo;
    tmrRemi: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormHide(Sender: TObject);
    procedure FormKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormShow(Sender: TObject);
    procedure rbMinClick(Sender: TObject);
    procedure rbNoneChange(Sender: TObject);
    procedure RemiMemoLimit(Sender: TObject; var Key: Char);
    procedure btCloseClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure RemindTimeSetEnter(Sender: TObject);
    procedure RemindTimeSetExit(Sender: TObject);
    procedure RemindUThourEnter(Sender: TObject);
    procedure RemindUThourExit(Sender: TObject);
    procedure tmrRemiTimer(Sender: TObject);
  private
    procedure ShowReminder;
    { private declarations }
  public
    procedure OpenReminder;
    { public declarations }
  end;

var
  frmReminder: TfrmReminder;
  date : TDateTime;
  TimerValue: string;

implementation
{$R *.lfm}

{ TfrmReminder }

uses dData,dUtils,uMyini,fNewQSO;

Procedure TfrmReminder.OpenReminder;

Begin //when not entering from timer
  tmrRemi.Enabled :=false;
  frmReminder.ShowOnTop;
  RemiMemo.SetFocus;
end;

procedure TfrmReminder.RemiMemoLimit(Sender: TObject; var Key: Char);
var
  MAX_LINES              : Integer;
  LINE_LENGTH            : Integer;
begin
  MAX_LINES         := 1;
  LINE_LENGTH       := 255;
  if (RemiMemo.Lines.Count = MAX_LINES) then
    if(Key = #13) or (length(RemiMemo.Lines[MAX_LINES-1]) >= LINE_LENGTH ) then
      begin
        if not((Key = #08) or (Key = #127)) then Key := #0;        //del & BS ok
        Exit;
      end;
  if (RemiMemo.Lines.Count > MAX_LINES) and (Key = #13) then  //no new lines
    begin
      Key := #0;
      Exit;
    end;
end;

procedure TfrmReminder.FormCreate(Sender: TObject);
begin
  tmrRemi.Enabled:=False;
  //---this is needed for backward compatibility
  if cqrini.ReadBool('Reminder','chRemi',False) then
                                                rbMin.Checked:= True
   else
    if  cqrini.ReadBool('Reminder','chUTRemi',False) then
                                                     rbUTC.Checked:=True
     else
      rbNone.Checked:=True;
  //---
  RemindTimeSet.Text  := cqrini.ReadString('Reminder','RemindTimeSet','');
  RemindUThour.Text   := cqrini.ReadString('Reminder','RemindUThour','');
  RemiMemo.Lines.Clear;
  RemiMemo.Lines.Text := cqrini.ReadString('Reminder','RemiMemo','');

  if not dmUtils.IsTimeOK(RemindUThour.Text) then
       begin
        if  rbmin.Checked then
           ShowMessage ('Reminder active: '+LineEnding+ 'Please enter correct UTC time hh:mm!');
        RemindUThour.Text := '00:00';
        rbUTC.Checked  := false;
       end;

end;

procedure TfrmReminder.FormShow(Sender: TObject);
begin
  dmUtils.LoadWindowPos(Self);
  //reset some font settings
  pnlTop.Font.Size  := 18;
  pnlTop.Font.Style := [fsBold,fsItalic];
  pnlRemi.Font.Size  := 12;
  pnlRemi.Font.Style := [fsBold];
  pnlTop.Repaint;
  pnlTop.Refresh;
  pnlRemi.Repaint;
  pnlRemi.Refresh;
  Application.ProcessMessages;

end;

procedure TfrmReminder.rbMinClick(Sender: TObject);
begin
    if (RemindTimeSet.Text = '') or (RemindTimeSet.Text = '000') then
                           rbNone.Checked := True
end;

procedure TfrmReminder.rbNoneChange(Sender: TObject);
begin
     if rbNone.Checked then
                       tmrRemi.Enabled:=False;
end;

procedure TfrmReminder.FormHide(Sender: TObject);
begin
  
   cqrini.WriteBool('Reminder','chRemi',rbMin.Checked);
   cqrini.WriteBool('Reminder','chUTRemi',rbUTC.Checked);
   cqrini.WriteString('Reminder','RemindTimeSet',RemindTimeSet.Text);
   cqrini.WriteString('Reminder','RemindUThour',RemindUThour.Text);
   cqrini.WriteString('Reminder','RemiMemo',RemiMemo.Lines.Text);
   dmUtils.SaveWindowPos(Self);

end;

procedure TfrmReminder.FormKeyUp(Sender : TObject; var Key : Word;
  Shift : TShiftState);
begin
  if (key= VK_ESCAPE) then
  begin
    btCloseClick(nil);
    frmNewQSO.ReturnToNewQSO;
    key := 0
  end
end;
Procedure TfrmReminder.ShowReminder;

var s,i:string;

Begin

   if  rbMin.Checked then
    begin
     TimerValue := IntToStr(tmrRemi.Interval div 60000);
     if dmData.DebugLevel >=1 then
                          writeln('Timer reminder:', TimerValue );
     tmrRemi.Enabled := False;
     frmReminder.ShowOnTop;
     exit;
    end;

    if rbUTC.checked then
     Begin
       date := dmUtils.GetDateTime(0);
       i:= FormatDateTime('hh:mm',date);
       s:= RemindUThour.Text;
       if dmData.DebugLevel >=1 then
            writeln('UTC reminder: *',s,'* UTC is nw: *',i,'*');
       if i = s  then
        Begin
         tmrRemi.Enabled := False;
         frmReminder.ShowOnTop;
        end;
     end;

end;

procedure TfrmReminder.FormClose(Sender: TObject; var CloseAction: TCloseAction
  );
begin
  tmrRemi.Enabled:=False;
  Self.Hide;
end;

procedure TfrmReminder.RemindTimeSetEnter(Sender: TObject);
begin
      RemindTimeSet.SelectAll;
end;

procedure TfrmReminder.RemindTimeSetExit(Sender: TObject);
begin
  if (RemindTimeSet.Text='') then
                        RemindTimeSet.Text := '000';

  while length(RemindTimeSet.Text)<3 do
               RemindTimeSet.Text:='0'+RemindTimeSet.Text;

  if ((RemindTimeSet.Text = '000') and rbMin.Checked) then
                          rbMin.Checked :=False;
end;

procedure TfrmReminder.RemindUThourEnter(Sender: TObject);
begin
  RemindUThour.SelectAll;
end;

procedure TfrmReminder.RemindUThourExit(Sender: TObject);
Begin
     if not dmUtils.IsTimeOK(RemindUThour.Text) then
       ShowMessage ('Please enter correct time hh:mm!');
end;

procedure TfrmReminder.btCloseClick(Sender: TObject);
var
   TimerSetting : integer;

begin
  if rbMin.Checked = true then
     Begin
       if TryStrToINt(RemindTimeSet.Text,TimerSetting) then
        TimerSetting := TimerSetting * 60000 //to milliseconds
       else
        begin
           RemindTimeSet.Text :='001';
           TimerSetting := 60000; // on error defaults to minute
        end;
       tmrRemi.Interval:= TimerSetting;
       tmrRemi.Enabled := True;
       if dmData.DebugLevel >=1 then
                                Writeln('Remind timer set to :',tmrRemi.Interval,'ms');
     end;

  if rbUTC.Checked = true then
     Begin
       TimerSetting := 2000; // 2sec  for UTC check
       tmrRemi.Interval:= TimerSetting;
       tmrRemi.Enabled := True;
       if dmData.DebugLevel >=1 then
                                Writeln('UTC Remind check timer set to :',tmrRemi.Interval,'ms');
     end;

   if (not  rbUTC.Checked) and (not rbMin.Checked ) then tmrRemi.Enabled := False;

   frmReminder.hide;
end;

procedure TfrmReminder.tmrRemiTimer(Sender: TObject);
begin
  ShowReminder;
end;

initialization

end.

