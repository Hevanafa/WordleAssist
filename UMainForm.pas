unit UMainForm;

{$Mode ObjFPC}
{$H+}{$J-}
{Notes OFF}

interface

uses
  Classes, SysUtils, FGL, StrUtils,
  Forms, Controls, Graphics, Dialogs, StdCtrls,
  UHowToForm;

const
  WordListFilename = 'words_5letters.txt';
  FrequencyListFilename = 'freqlist_5letters.txt';

type

  { TFrequencyPair }

  TFrequencyPair = class
    term: String[5];
    frequency: longword;

    constructor Create(const aTerm: string; const aFrequency: longword);
  end;

  TFrequencyPairList = specialize TFPGObjectList<TFrequencyPair>;

  { TMainForm }

  TMainForm = class(TForm)
    Button1:TButton;
    Label3:TLabel;
    MisplacedEdit1:TEdit;
    MisplacedEdit2:TEdit;
    MisplacedEdit3:TEdit;
    MisplacedEdit4:TEdit;
    MisplacedEdit5:TEdit;
    FrequencyListCheck: TCheckBox;
    ClearAllButton: TButton;
    Label1: TLabel;
    Label2:TLabel;
    WarningLabel: TLabel;
    Label4: TLabel;
    ResultCountLabel: TLabel;
    SearchButton: TButton;
    ExcludesEdit: TEdit;
    GreenEdit: TEdit;
    ResultsMemo: TMemo;
    procedure Button1Click(Sender:TObject);
    procedure ClearAllButtonClick(Sender: TObject);
    procedure Label1Click(Sender: TObject);
    procedure Label2Click(Sender:TObject);
    procedure Label4Click(Sender: TObject);
    procedure SearchButtonClick(Sender: TObject);

    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
    procedure FormShow(Sender: TObject);

  private
    wordList: TStringList;
    frequencyList: TFrequencyPairList;

    HowToForm: THowToForm;

    function ExeRelative(const filename: string): string;

    procedure ShowWarning(const msg: string);
    procedure HideWarning;

    procedure LoadWordList(const path: string);
    procedure LoadFrequencyList;

    function ValidateNotEmpty: boolean;
    function ValidateGreenTerm: boolean;
    function ValidateLettersOnly(const edit: TEdit): boolean;
    procedure AssertLettersOnly(const edit: TEdit);
    function FindFrequency(const term: string): longword;
  public

  end;

var
  MainForm: TMainForm;

implementation

{$R *.lfm}

constructor TFrequencyPair.Create(const aTerm: string; const aFrequency: longword);
begin
  self.term := aTerm;
  self.frequency := aFrequency;
end;

{ TMainForm }

procedure TMainForm.ClearAllButtonClick(Sender: TObject);
begin
  GreenEdit.clear;
  ExcludesEdit.clear;
  ResultsMemo.clear;

  MisplacedEdit1.clear;
  MisplacedEdit2.clear;
  MisplacedEdit3.clear;
  MisplacedEdit4.clear;
  MisplacedEdit5.clear;

  HideWarning
end;

procedure TMainForm.Button1Click(Sender:TObject);
begin
  HowToForm.Show;
end;

procedure TMainForm.Label1Click(Sender: TObject);
begin
  GreenEdit.SetFocus;
end;

procedure TMainForm.Label2Click(Sender:TObject);
begin
  MisplacedEdit1.SetFocus;
end;

procedure TMainForm.Label4Click(Sender: TObject);
begin
  ExcludesEdit.SetFocus;
end;

function TMainForm.ValidateNotEmpty: boolean;
begin
  ValidateNotEmpty :=
    (GreenEdit.text <> '')
    or (MisplacedEdit1.text <> '')
    or (MisplacedEdit2.text <> '')
    or (MisplacedEdit3.text <> '')
    or (MisplacedEdit4.text <> '')
    or (MisplacedEdit5.text <> '')
end;

function TMainForm.ValidateGreenTerm: boolean;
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

function TMainForm.ValidateLettersOnly(const edit: TEdit): boolean;
var
  c: char;
begin
  ValidateLettersOnly := true;

  for c in LowerCase(edit.text) do
    if not (c in ['a'..'z']) then begin
      ValidateLettersOnly := false;
      exit
    end;
end;

procedure TMainForm.AssertLettersOnly(const edit: TEdit);
begin
  if not ValidateLettersOnly(edit) then begin
    ShowMessage('Only letters are allowed');
    edit.SetFocus
  end;
end;

procedure TMainForm.ShowWarning(const msg: string);
begin
  WarningLabel.caption := msg;
  WarningLabel.visible := true;

  {
  WarningLabel.Top := ResultsMemo.Top;
  WarningLabel.Left := ResultsMemo.Left;
  WarningLabel.Width := ResultsMemo.Width;
  WarningLabel.Height := 60;
  }
end;

procedure TMainForm.HideWarning;
begin
  WarningLabel.visible := false;
end;

procedure TMainForm.LoadWordList(const path: string);
var
  a: longint;
begin
  if not FileExists(path) then begin
    MessageDlg(
      'Fatal Error',
      'Couldn''t find the file: ' + path,
      TMsgDlgType.mtError,
      [TMsgDlgBtn.mbAbort],
      '');

    Halt(1)
  end;

  if assigned(wordlist) then
    wordList.Free;

  wordList := TStringList.create;
  wordList.LoadFromFile(path);

  { Normalise entries }

  if wordList.Count > 0 then
    for a := wordList.Count - 1 downto 0 do begin
      wordList[a] := uppercase(trim(wordList[a]));

      if length(wordList[a]) = 0 then
        wordList.Delete(a);
    end;
end;

procedure TMainForm.LoadFrequencyList;
var
  path: string;
  f: text;
  freqpair: TFrequencyPair;
  line: string;
  pair: array of string;
begin
  path := ExeRelative(FrequencyListFilename);

  if not FileExists(path) then begin
    FrequencyListCheck.Checked := false;
    FrequencyListCheck.Enabled := false;

    exit
  end;

  frequencyList := TFrequencyPairList.create(true);

  AssignFile(f, path);
  {$I-} reset(f); {$I+}

  while not eof(f) do begin
    readln(f, line);

    pair := line.Split(#9);

    freqpair := TFrequencyPair.Create(
      UpperCase(pair[0]),
      StrToInt(pair[1]));

    frequencyList.Add(freqpair)
  end;

  CloseFile(f);

  { MessageDlg(
    '',
    format('Loaded %d frequency pairs', [frequencyList.count]) + LineEnding +
    '2nd item: ' + frequencyList[1].term + ' - ' + inttostr(frequencyList[1].frequency),
    TMsgDlgType.mtInformation,
    [TMsgDlgBtn.mbOK],
    ''); }
end;

function TMainForm.FindFrequency(const term: string): longword;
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

procedure TMainForm.SearchButtonClick(Sender: TObject);
var
  correctLetters,
  includedLetters,
  excludedLetters,
  conflictingLetters: string;

  misplacedLetterGroup: TStringArray;

  wordListIdx, groupIdx, charIdx: word;
  found, skip: boolean;
  c: char;
  entry: string;
  currentWordList: TStringList;

  useFrequencyList: boolean;
  tempFreqPair: TFrequencyPair;
  sortedFrequencyList: TFrequencyPairList;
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

  AssertLettersOnly(MisplacedEdit1);
  AssertLettersOnly(MisplacedEdit2);
  AssertLettersOnly(MisplacedEdit3);
  AssertLettersOnly(MisplacedEdit4);
  AssertLettersOnly(MisplacedEdit5);
  AssertLettersOnly(ExcludesEdit);

  correctLetters := UpperCase(GreenEdit.text);
  excludedLetters := UpperCase(ExcludesEdit.text);

  useFrequencyList := FrequencyListCheck.Checked;

  { Build the included letters list }

  includedLetters := '';

  SetLength(misplacedLetterGroup, 5);

  misplacedLetterGroup[0] := UpperCase(MisplacedEdit1.text);
  misplacedLetterGroup[1] := UpperCase(MisplacedEdit2.text);
  misplacedLetterGroup[2] := UpperCase(MisplacedEdit3.text);
  misplacedLetterGroup[3] := UpperCase(MisplacedEdit4.text);
  misplacedLetterGroup[4] := UpperCase(MisplacedEdit5.text);

  for groupIdx := 0 to high(misplacedLetterGroup) do begin
    for c in misplacedLetterGroup[groupIdx] do begin
      if pos(c, includedLetters) = 0 then
        includedLetters := includedLetters + c;
    end;
  end;

  { MessageDlg('Included letters', includedLetters, TMsgDlgType.mtInformation, [TMsgDlgBtn.mbYes], ''); }

  { Validate conflicting letters }

  conflictingLetters := '';

  for c in excludedLetters do begin
    if pos(c, correctLetters) > 0 then
      conflictingLetters := conflictingLetters + c;

    if (pos(c, includedLetters) > 0) and
      (pos(c, conflictingLetters) = 0) then
      conflictingLetters := conflictingLetters + c;
  end;

  if conflictingLetters <> '' then
    ShowWarning(
      'Warning: Letters ' + conflictingLetters + ' are both excluded ' +
      'and included.  Results may be unexpected.');

  { Begin list processing }

  currentWordList := TStringList.create;
  currentWordList.assign(wordList);

  ResultsMemo.lines.clear;

  { Correct letters }

  for wordListIdx := currentWordList.Count - 1 downto 0 do begin
    entry := currentWordList[wordListIdx];
    skip := false;
    
    for charIdx := 1 to length(correctLetters) do
      if correctLetters[charIdx] in ['A'..'Z'] then
        if entry[charIdx] <> correctLetters[charIdx] then begin
          skip := true;
          break
        end;

    if skip then
      currentWordList.Delete(wordListIdx);
  end;

  { Included letters }

  if currentWordList.count > 0 then begin
    for wordListIdx := currentWordList.count - 1 downto 0 do begin
      for c in includedLetters do begin
        if pos(c, currentWordList[wordListIdx]) = 0 then begin
          currentWordList.Delete(wordListIdx);
          break
        end;
      end;
    end;
  end;

  { Excluded letters }

  if currentWordList.count > 0 then begin
    for wordListIdx := currentWordList.Count - 1 downto 0 do begin
      for c in excludedLetters do begin
        if pos(c, currentWordList[wordListIdx]) > 0 then begin
          currentWordList.Delete(wordListIdx);
          break
        end;
      end;
    end;
  end;

  { Misplaced letters }

  if currentWordList.Count > 0 then begin
    for wordListIdx := currentWordList.count - 1 downto 0 do begin
      found := false;

      for c in UpperCase(MisplacedEdit1.text) do begin
        if currentWordList[wordListIdx][1] = c then begin
          currentWordList.Delete(wordListIdx);
          found := true;
          break
        end;
      end;

      if found then continue;

      for c in UpperCase(MisplacedEdit2.text) do begin
        if currentWordList[wordListIdx][2] = c then begin
          currentWordList.Delete(wordListIdx);
          found := true;
          break
        end;
      end;

      if found then continue;

      for c in UpperCase(MisplacedEdit3.text) do begin
        if currentWordList[wordListIdx][3] = c then begin
          currentWordList.Delete(wordListIdx);
          found := true;
          break
        end;
      end;

      if found then continue;

      for c in UpperCase(MisplacedEdit4.text) do begin
        if currentWordList[wordListIdx][4] = c then begin
          currentWordList.Delete(wordListIdx);
          found := true;
          break
        end;
      end;

      if found then continue;

      for c in UpperCase(MisplacedEdit5.text) do
        if currentWordList[wordListIdx][5] = c then
          currentWordList.Delete(wordListIdx);
    end;
  end;

  { Apply the frequency list }

  if useFrequencyList and (currentWordList.Count > 0) then begin
    sortedFrequencyList := TFrequencyPairList.create(true);

    for wordListIdx := 0 to currentWordList.count-1 do begin
      tempFreqPair := TFrequencyPair.create(
        currentWordList[wordListIdx],
        FindFrequency(currentWordList[wordListIdx])
      );

      sortedFrequencyList.Add(tempFreqPair)
    end;

    sortedFrequencyList.Sort(@CompareFrequencyPair);

    for wordListIdx := 0 to sortedFrequencyList.count-1 do begin
      { if sortedFrequencyList[wordListIdx].frequency > 0 then }
        currentWordList[wordListIdx] := format(
          '%s  (%d)', [
            sortedFrequencyList[wordListIdx].term,
            sortedFrequencyList[wordListIdx].frequency
          ]);
    end;

    FreeAndNil(sortedFrequencyList)
  end;

  { Result }

  ResultCountLabel.caption := 'Found ' + IntToStr(currentWordList.count) + ' words';
  ResultsMemo.lines.AddStrings(currentWordList);

  FreeAndNil(currentWordList);
end;

function TMainForm.ExeRelative(const filename: string): string;
begin
  ExeRelative := ConcatPaths([
    ExtractFilePath(Application.ExeName),
    filename
  ])
end;

procedure TMainForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
begin
  FreeAndNil(wordList);
  FreeAndNil(frequencyList);
end;

procedure TMainForm.FormShow(Sender: TObject);
begin
  HowToForm := THowToForm.create(self);
  WarningLabel.visible := false;

  LoadWordList(ExeRelative(WordListFilename));
  LoadFrequencyList;
end;

end.

