unit Unit1;

{$Mode ObjFPC}
{$H+}
{$J-}
{$ModeSwitch AdvancedRecords}
{$Notes OFF}

interface

uses
  Classes, SysUtils, Forms, Controls,
  Graphics, Dialogs, StdCtrls,
  FGL, StrUtils;

type
  TFrequencyPair = record
    term: String[5];
    frequency: longword;

    class operator =(a, b: TFrequencyPair): boolean;
  end;

  { TForm1 }

  TForm1 = class(TForm)
    MisplacedEdit1:TEdit;
    MisplacedEdit2:TEdit;
    MisplacedEdit3:TEdit;
    MisplacedEdit4:TEdit;
    MisplacedEdit5:TEdit;
    FrequencyListCheckBox: TCheckBox;
    ClearAllButton: TButton;
    Label1: TLabel;
    GuideLabel: TLabel;
    Label2:TLabel;
    WarningLabel: TLabel;
    Label3: TLabel;
    Label4: TLabel;
    ResultCountLabel: TLabel;
    SearchButton: TButton;
    ExcludesEdit: TEdit;
    IncludesEdit: TEdit;
    GreenEdit: TEdit;
    ResultsMemo: TMemo;
    procedure ClearAllButtonClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure Label1Click(Sender: TObject);
    procedure Label3Click(Sender: TObject);
    procedure Label4Click(Sender: TObject);
    procedure SearchButtonClick(Sender: TObject);

  private
    wordList: TStringList;
    frequencyList: specialize TFPGList<TFrequencyPair>;

    procedure ShowWarning(const msg: string);
    procedure HideWarning;
    function ValidateNotEmpty: boolean;
    function ValidateGreenTerm: boolean;
    function ValidateLettersOnly(const term: string): boolean;

    function FindFrequency(const term: string): longword;
  public

  end;

var
  Form1: TForm1;

implementation

{$R *.lfm}

class operator TFrequencyPair.= (a, b: TFrequencyPair): boolean;
begin
  result := (a.term = b.term) and (a.frequency = b.frequency)
end;

{ TForm1 }

procedure TForm1.FormCreate(Sender: TObject);
begin

end;

procedure TForm1.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  FreeAndNil(wordList);
  FreeAndNil(frequencyList);
end;

procedure TForm1.ClearAllButtonClick(Sender: TObject);
begin
  GreenEdit.clear;
  IncludesEdit.clear;
  ExcludesEdit.clear;
  ResultsMemo.clear;

  HideWarning
end;

procedure TForm1.FormShow(Sender: TObject);
var
  f: text;
  freqpair: TFrequencyPair;
  line: string;
  parts: array of string;
begin
  WarningLabel.visible := false;

  wordList := TStringList.create;

  try
    wordList.loadFromFile('words_5letters.txt');
  except
    on e: Exception do
      showMessage('Error loading file: ' + e.message);
  end;

  { Load the word frequency list }

  frequencyList := specialize TFPGList<TFrequencyPair>.create;
  AssignFile(f, 'freqlist_5letters.txt');
  {$I-} reset(f); {$I+}

  while not eof(f) do begin
    readln(f, line);
    parts := line.Split(#9);

    freqpair.term := upcase(parts[0]);
    freqpair.frequency := StrToInt(parts[1]);

    frequencyList.Add(freqpair)
  end;

  CloseFile(f);
end;

procedure TForm1.Label1Click(Sender: TObject);
begin
  GreenEdit.SetFocus;
end;

procedure TForm1.Label3Click(Sender: TObject);
begin
  IncludesEdit.SetFocus;
end;

procedure TForm1.Label4Click(Sender: TObject);
begin
  ExcludesEdit.SetFocus;
end;

function TForm1.ValidateNotEmpty: boolean;
begin
  ValidateNotEmpty := (length(GreenEdit.text) > 0) or (length(IncludesEdit.text) > 0)
end;

function TForm1.ValidateGreenTerm: boolean;
var
  c: char;
begin
  ValidateGreenTerm := true;

  for c in GreenEdit.text do
    if not (c in ['A'..'Z', 'a'..'z', '_']) then begin
      ValidateGreenTerm := false;
      exit
    end;
end;

function TForm1.ValidateLettersOnly(const term: string): boolean;
var
  c: char;
begin
  ValidateLettersOnly := true;

  for c in lowerCase(term) do
    if not (c in ['a'..'z']) then begin
      ValidateLettersOnly := false;
      exit
    end;
end;

procedure TForm1.ShowWarning(const msg: string);
begin
  WarningLabel.caption := msg;
  WarningLabel.visible := true;

  WarningLabel.top := GuideLabel.top;
  WarningLabel.left := GuideLabel.left;
  WarningLabel.width := GuideLabel.width;
  WarningLabel.height := GuideLabel.height
end;

procedure TForm1.HideWarning;
begin
  WarningLabel.visible := false;
end;

function TForm1.FindFrequency(const term: string): longword;
var
  item: TFrequencyPair;
begin
  result := 0;

  for item in frequencyList do
    if item.term = term then begin
      result := item.frequency;
      exit
    end;
end;

function CompareFrequencyPair(const a, b: TFrequencyPair): longint;
begin
  if a.frequency < b.frequency then
    result := 1
  else if a.frequency > b.frequency then
    result := -1
  else
    result := 0;
end;

procedure TForm1.SearchButtonClick(Sender: TObject);
var
  greenTerm, includeTerm, excludeTerm: string;
  conflictingLetters: string;
  a: word;
  found, skip: boolean;
  c: char;
  entry: string;
  currentWordList, nextWordList: TStringList;

  useFrequencyList: boolean;
  freqpair: TFrequencyPair;
  sortedFrequencyList: specialize TFPGList<TFrequencyPair>;
begin
  HideWarning;
  { ShowWarning('Test warning'); }

  { Handle validation }
  if not ValidateNotEmpty then begin
    showMessage('At least 1 input box must be filled');
    GreenEdit.setFocus;
    exit
  end;

  if not ValidateGreenTerm then begin
    showMessage('Only letters & underscores are allowed');
    GreenEdit.setFocus;
    exit
  end;

  if not ValidateLettersOnly(IncludesEdit.text) then begin
    showMessage('Only letters are allowed');
    IncludesEdit.setFocus;
    exit
  end;

  if not ValidateLettersOnly(ExcludesEdit.text) then begin
    showMessage('Only letters are allowed');
    ExcludesEdit.setFocus;
    exit
  end;

  { Check excluded }
  greenTerm := UpperCase(GreenEdit.text);
  includeTerm := UpperCase(IncludesEdit.text);
  excludeTerm := UpperCase(ExcludesEdit.text);

  useFrequencyList := FrequencyListCheckBox.Checked;

  conflictingLetters := '';

  for c in excludeTerm do begin
    if pos(c, greenTerm) > 0 then
      conflictingLetters := conflictingLetters + c;

    if (pos(c, includeTerm) > 0) and
      (pos(c, conflictingLetters) = 0) then
      conflictingLetters := conflictingLetters + c;
  end;

  if conflictingLetters <> '' then
    ShowWarning(
      'Warning: Letters ' + conflictingLetters + ' are both excluded ' +
      'and included. Results may be unexpected.');

  currentWordList := TStringList.create;
  currentWordList.assign(wordList);
  nextWordList := TStringList.create;

  ResultsMemo.lines.clear;

  { Correct letters }

  for entry in currentWordList do begin
    skip := false;
    
    for a:=1 to length(greenTerm) do
      if greenTerm[a] in ['A'..'Z'] then
        if entry[a] <> greenTerm[a] then begin
          skip := true;
          break
        end;

    if skip then continue;

    nextWordList.add(entry)
  end;

  currentWordList.clear;
  currentWordList.assign(nextWordList);
  nextWordList.clear;

  { Included letters }

  for c in includeTerm do begin
    nextWordList.clear;

    for entry in currentWordList do
      if pos(c, entry) > 0 then
        nextWordList.add(entry);

    currentWordList.clear;
    currentWordList.assign(nextWordList);
  end;

  { Excluded letters }

  nextWordList.clear;

  for entry in currentWordList do begin
    skip := false;

    for c in excludeTerm do
      if pos(c, entry) > 0 then begin
        skip := true;
        break
      end;

    if not skip then
      nextWordList.add(entry);
  end;

  currentWordList.clear;
  currentWordList.assign(nextWordList);

  { Misplaced letters }

  for a:=currentWordList.count - 1 downto 0 do begin
    found := false;

    for c in UpperCase(MisplacedEdit1.text) do begin
      if currentWordList[a][1] = c then begin
        currentWordList.Delete(a);
        found := true;
        break
      end;
    end;

    if found then continue;

    for c in UpperCase(MisplacedEdit2.text) do begin
      if currentWordList[a][2] = c then begin
        currentWordList.Delete(a);
        found := true;
        break
      end;
    end;

    if found then continue;

    for c in UpperCase(MisplacedEdit3.text) do begin
      if currentWordList[a][3] = c then begin
        currentWordList.Delete(a);
        found := true;
        break
      end;
    end;

    if found then continue;

    for c in UpperCase(MisplacedEdit4.text) do begin
      if currentWordList[a][4] = c then begin
        currentWordList.Delete(a);
        found := true;
        break
      end;
    end;

    if found then continue;

    for c in UpperCase(MisplacedEdit5.text) do
      if currentWordList[a][5] = c then
        currentWordList.Delete(a);
  end;

  { Apply the frequency list }

  if useFrequencyList and (currentWordList.Count > 0) then begin
    sortedFrequencyList := specialize TFPGList<TFrequencyPair>.create;

    for a:=0 to currentWordList.count-1 do begin
      freqpair.term := currentWordList[a];
      freqpair.frequency := FindFrequency(currentWordList[a]);
      sortedFrequencyList.Add(freqpair)
    end;

    sortedFrequencyList.Sort(@CompareFrequencyPair);

    for a:=0 to sortedFrequencyList.count-1 do
      currentWordList[a] := format('%s  (%d)', [sortedFrequencyList[a].term, sortedFrequencyList[a].frequency]);

    FreeAndNil(sortedFrequencyList)
  end;

  { Result }

  ResultCountLabel.caption := 'Found ' + intToStr(currentWordList.count) + ' words';
  ResultsMemo.lines.addStrings(currentWordList);

  FreeAndNil(nextWordList);
  FreeAndNil(currentWordList);
end;

end.

