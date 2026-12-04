program WordleAssist;

{$Mode ObjFPC}{$H+}

uses
  Interfaces, // this includes the LCL widgetset
  Forms, UMainForm
  { you can add units after this };

{$R *.res}

begin
  RequireDerivedFormResource:=True;
  Application.Title:='WordleAssist';
  Application.Scaled:=True;
  Application.Initialize;
  Application.CreateForm(TMainForm, MainForm);
  { Application.CreateForm(THowToForm, HowToForm); }
  Application.Run;
end.

