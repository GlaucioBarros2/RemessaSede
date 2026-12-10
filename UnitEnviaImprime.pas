unit UnitEnviaImprime;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Grids, DBGrids, ExtCtrls, StdCtrls, Buttons, NFe_Util_2G_TLB,
  ComCtrls, RpRender, RpRenderPDF, RpDefine, RpBase, RpSystem, rpbars,
  RpCon, RpConDS, RpRave,
  shellapi, RPDevice, Mask, DBCtrls, Menus, ComObj;

type
  TFormEnviaImprime = class(TForm)
    DBGrid1: TDBGrid;
    ckbEnviar: TCheckBox;
    ckbEmProc: TCheckBox;
    ckbRejeitados: TCheckBox;
    ckbAutorizados: TCheckBox;
    btCertificado: TBitBtn;
    EdNome: TEdit;
    Label2: TLabel;
    Timer1: TTimer;
    ckbImprimindo: TCheckBox;
    ckbImpresso: TCheckBox;
    ckbNFECanceladas: TCheckBox;
    Label1: TLabel;
    Label3: TLabel;
    ckbProcessamento: TCheckBox;
    BitBtn1: TBitBtn;
    DBEdit1: TDBEdit;
    RvRenderPDF1: TRvRenderPDF;
    PopupMenu1: TPopupMenu;
    ReemiteNFe1: TMenuItem;
    Label4: TLabel;
    RvSystemDANFE: TRvSystem;
    procedure DBGrid1DrawColumnCell(Sender: TObject; const Rect: TRect;
      DataCol: Integer; Column: TColumn; State: TGridDrawState);
    procedure btCertificadoClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);
    procedure ckbEnviarClick(Sender: TObject);
    procedure ckbEmProcClick(Sender: TObject);
    procedure ckbRejeitadosClick(Sender: TObject);
    procedure ckbAutorizadosClick(Sender: TObject);
    procedure ckbImprimindoClick(Sender: TObject);
    procedure ckbImpressoClick(Sender: TObject);
    procedure edLicencaExit(Sender: TObject);
    procedure DBGrid1Enter(Sender: TObject);
    procedure DBGrid1ColExit(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormActivate(Sender: TObject);
    procedure RvSystemDanfeBeforePrint(Sender: TObject);
    procedure BitBtn1Click(Sender: TObject);
    procedure ckbProcessamentoClick(Sender: TObject);
    procedure RvSystemDANFEPrint(Sender: TObject);
    procedure ReemiteNFe1Click(Sender: TObject);
  private
    { Private declarations }
    function natureza(nNatope:Real):string;
    procedure PrintBarcode128(RVSystem:TRVSystem; Row, Column:Double; Value:String);
    function somaitens():integer;
    function formatacnpj(Cnpj:String):string;
    function formatainsc(insc,uf:String):string;
    function recebetotaisnota(mens:string):string;
    function recebemenspro(mens:string):string;

  public
    { Public declarations }
    matriz:array[1..10] of string;
    lSegundaVez:Boolean;
  end;

var
  FormEnviaImprime: TFormEnviaImprime;
  siglaWS, NFe, nomeCertificado,Versao, msgDados, msgRetWS,msgResultado,nroRecibo,dhRecbto,tMed, proxy, usuario, senha, licenca: Widestring;
  retWS,cabMsg,NFeAssinada,ProcNfe,nroProtocolo,dhProtocolo,cMsg,xMsg,siglaUF:Widestring;
  tipoAmbiente,cStat:integer;
  resultado:integer;
  cFiltro:String;
  lProcessando:Boolean;
  micmretido,moperfisc:string;
implementation

Uses UnitDM, DB;

{$R *.dfm}

{ ======================================================================== }
{ DANFE por codigo - A4 paisagem - NT 2026.010 (IBS / CBS / IS)            }
{ Todas as informacoes do DANFE vem do XML autorizado da nota (nfeProc).   }
{ Itens impressos na ordem dos elementos <det> do XML.                     }
{ ======================================================================== }

const
  kPrintXYBaseline = True;   // True: o Y do PrintXY e a linha de base do texto
  kX0      = 0.6;            // margem esquerda do corpo (cm)
  kX1      = 26.9;           // margem direita do corpo (cm)
  kYTop    = 0.5;            // topo da folha
  kYBottom = 20.5;           // fim util da folha
  kYAdic   = 17.2;           // topo de "Dados adicionais" (ultima folha)
  kRowH    = 0.55;           // altura de uma linha de campos
  kTitH    = 0.32;           // altura da barra de titulo
  kEmailEmit = 'Email: mercantil.medicamentos@outlook.com';
  // colunas da tabela de itens: descr | CST/CFOP | QTD | UNIT | TOTAL | BASES | ALIQ | VALORES | fim
  kCols: array[1..9] of Double = (0.6, 9.6, 11.0, 12.9, 14.6, 16.3, 19.3, 23.0, 26.9);

type
  TXN     = OleVariant;
  TXNList = OleVariant;

  TDnfCtx = record
    Arq: string;               // caminho do XML autorizado
    Xml: TXN;                  // documento
    InfNFe: TXN;               // no infNFe
    Dets: TXNList;             // lista de <det>, na ordem do XML
    NDet: Integer;
    Marca: array of string;    // marca (A),(B).. de cada item
    Matriz: array[1..10] of string;
    MsgPrinc: string;
    ChaveDB: string;
    ProtDB: string;
    NotaDB: string;
  end;

var
  gDry: Boolean;               // True = apenas mede (nao desenha)
  gSize: Integer;              // tamanho da fonte atual (pt)

{ ---------------- numeros / formatos ---------------- }

function DnfNum(const S: string): Double;
var
  i: Integer;
  v, esc: Double;
  neg, dot: Boolean;
begin
  v := 0;
  esc := 1;
  neg := False;
  dot := False;
  for i := 1 to Length(S) do
    begin
      if S[i] = '-' then
        neg := True
      else if S[i] = '.' then
        dot := True
      else if (S[i] >= '0') and (S[i] <= '9') then
        begin
          v := v * 10 + (Ord(S[i]) - 48);
          if dot then esc := esc * 10;
        end;
    end;
  Result := v / esc;
  if neg then Result := -Result;
end;

// formata numero do XML (ponto decimal) -> 1.234,56
function DnfFmt(const S: string; Casas: Integer; Milhar: Boolean): string;
var
  v: Double;
  m, c, ip, fp: Int64;
  k, n: Integer;
  si, sf: string;
  neg: Boolean;
begin
  Result := '';
  if Trim(S) = '' then Exit;
  v := DnfNum(S);
  neg := v < 0;
  if neg then v := -v;
  m := 1;
  for k := 1 to Casas do m := m * 10;
  c := Round(v * m);
  ip := c div m;
  fp := c mod m;
  si := IntToStr(ip);
  if Milhar then
    begin
      sf := '';
      n := 0;
      for k := Length(si) downto 1 do
        begin
          sf := si[k] + sf;
          Inc(n);
          if (n mod 3 = 0) and (k > 1) then sf := '.' + sf;
        end;
      si := sf;
    end;
  Result := si;
  if Casas > 0 then
    begin
      sf := IntToStr(fp);
      while Length(sf) < Casas do sf := '0' + sf;
      Result := Result + ',' + sf;
    end;
  if neg then Result := '-' + Result;
end;

// casas decimais variaveis (minimo MinC, maximo MaxC)
function DnfFmtV(const S: string; MinC, MaxC: Integer): string;
begin
  Result := DnfFmt(S, MaxC, True);
  if Result = '' then Exit;
  while (MaxC > MinC) and (Result[Length(Result)] = '0') do
    begin
      Delete(Result, Length(Result), 1);
      Dec(MaxC);
    end;
  if Result[Length(Result)] = ',' then
    Delete(Result, Length(Result), 1);
end;

function DnfPerc(const S: string): string;
begin
  if Trim(S) = '' then Result := '' else Result := DnfFmtV(S, 2, 4) + '%';
end;

function DnfData(const S: string): string;      // 2011-03-21T... -> 21/03/2011
begin
  if Length(S) >= 10 then
    Result := Copy(S, 9, 2) + '/' + Copy(S, 6, 2) + '/' + Copy(S, 1, 4)
  else
    Result := '';
end;

function DnfHora(const S: string): string;      // 2011-03-21T21:58:48 -> 21:58:48
begin
  if Length(S) >= 19 then Result := Copy(S, 12, 8) else Result := '';
end;

function DnfDoc(const S: string): string;       // CNPJ / CPF
begin
  if Length(S) = 14 then
    Result := Copy(S,1,2)+'.'+Copy(S,3,3)+'.'+Copy(S,6,3)+'/'+Copy(S,9,4)+'-'+Copy(S,13,2)
  else if Length(S) = 11 then
    Result := Copy(S,1,3)+'.'+Copy(S,4,3)+'.'+Copy(S,7,3)+'-'+Copy(S,10,2)
  else
    Result := S;
end;

function DnfCep(const S: string): string;
begin
  if Length(S) = 8 then Result := Copy(S,1,5)+'-'+Copy(S,6,3) else Result := S;
end;

function DnfFone(const S: string): string;
begin
  if Length(S) = 10 then
    Result := '('+Copy(S,1,2)+') '+Copy(S,3,4)+'-'+Copy(S,7,4)
  else if Length(S) = 11 then
    Result := '('+Copy(S,1,2)+') '+Copy(S,3,5)+'-'+Copy(S,8,4)
  else
    Result := S;
end;

function DnfIE(const S: string): string;         // IE de PE com 9 digitos: 9999999-99
begin
  if Length(S) = 9 then Result := Copy(S,1,7)+'-'+Copy(S,8,2) else Result := S;
end;

function DnfPad(const S: string; N: Integer): string;
begin
  Result := S;
  while Length(Result) < N do Result := '0' + Result;
end;

function DnfNumNF(const S: string): string;     // 000.000.001
var
  t: string;
begin
  t := DnfPad(S, 9);
  Result := Copy(t,1,3)+'.'+Copy(t,4,3)+'.'+Copy(t,7,3);
end;

function DnfChaveFmt(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to (Length(S) - 1) div 4 do
    begin
      if Result <> '' then Result := Result + ' ';
      Result := Result + Copy(S, i * 4 + 1, 4);
    end;
end;

function DnfCrt(const S: string): string;
begin
  if S = '1' then Result := '1 - SIMPLES NACIONAL'
  else if S = '2' then Result := '2 - SIMPLES NACIONAL - EXCESSO DE SUBLIMITE'
  else if S = '3' then Result := '3 - REGIME NORMAL'
  else if S = '4' then Result := '4 - MEI'
  else Result := S;
end;

function DnfFrete(const S: string): string;
begin
  if S = '0' then Result := '0 - Remetente (CIF)'
  else if S = '1' then Result := '1 - Destinatário (FOB)'
  else if S = '2' then Result := '2 - Terceiros'
  else if S = '3' then Result := '3 - Próprio Remetente'
  else if S = '4' then Result := '4 - Próprio Destinatário'
  else if S = '9' then Result := '9 - Sem Frete'
  else Result := S;
end;

{ ---------------- acesso ao XML ---------------- }

// converte 'a/b/c' em XPath ignorando namespace; '*' = qualquer elemento
function DnfLnPath(const P: string; Desc: Boolean): string;
var
  i: Integer;
  parte, s: string;
begin
  Result := '';
  parte := '';
  s := P + '/';
  for i := 1 to Length(s) do
    begin
      if s[i] = '/' then
        begin
          if parte <> '' then
            begin
              if Result <> '' then Result := Result + '/';
              if parte = '*' then
                Result := Result + '*'
              else
                Result := Result + '*[local-name()=' + QuotedStr(parte) + ']';
              parte := '';
            end;
        end
      else
        parte := parte + s[i];
    end;
  if Desc then Result := './/' + Result;
end;

function DnfNoNode: TXN;
begin
  Result := Unassigned;
end;

function DnfIsNode(const N: TXN): Boolean;
begin
  Result := False;
  if VarType(N) = varDispatch then
    Result := (IDispatch(N) <> nil);
end;

function DnfXN(Node: TXN; const P: string; Desc: Boolean): TXN;
begin
  Result := Unassigned;
  if DnfIsNode(Node) then
    Result := Node.selectSingleNode(DnfLnPath(P, Desc));
end;

function DnfXT(Node: TXN; const P: string; Desc: Boolean): string;
var
  n: TXN;
begin
  Result := '';
  n := DnfXN(Node, P, Desc);
  if DnfIsNode(n) then Result := Trim(VarToStr(n.text));
end;

function DnfXList(Node: TXN; const P: string; Desc: Boolean): TXNList;
begin
  Result := Unassigned;
  if DnfIsNode(Node) then
    Result := Node.selectNodes(DnfLnPath(P, Desc));
end;

function DnfXCount(const L: TXNList): Integer;
begin
  Result := 0;
  if DnfIsNode(L) then Result := L.length;
end;

function DnfXItem(const L: TXNList; I: Integer): TXN;
begin
  Result := L.item(I);
end;

function DnfXAttr(Node: TXN; const Nome: string): string;
begin
  Result := '';
  if DnfIsNode(Node) then Result := VarToStr(Node.getAttribute(Nome));
end;

function DnfLoad(const Arq: string; var Doc: TXN): Boolean;
var
  D: OleVariant;
  SL: TStringList;
  ok: Boolean;
begin
  Result := False;
  try
    try
      D := CreateOleObject('MSXML2.DOMDocument.6.0');
    except
      D := CreateOleObject('MSXML2.DOMDocument.3.0');
    end;
    D.async := False;
    ok := D.load(Arq);
    if not ok then
      begin
        // arquivo gravado em ANSI com declaracao UTF-8: carrega como texto
        SL := TStringList.Create;
        try
          SL.LoadFromFile(Arq);
          ok := D.loadXML(SL.Text);
        finally
          SL.Free;
        end;
      end;
    if ok then
      begin
        Doc := D;
        Result := True;
      end;
  except
    Result := False;
  end;
end;


function DnfCarregaXml(var C: TDnfCtx): Boolean;
begin
  Result := False;
  C.Xml := DnfNoNode;
  C.InfNFe := DnfNoNode;
  C.Dets := DnfXList(DnfNoNode, 'det', False);
  C.NDet := 0;
  SetLength(C.Marca, 0);
  if not FileExists(C.Arq) then Exit;
  if not DnfLoad(C.Arq, C.Xml) then Exit;
  C.InfNFe := DnfXN(C.Xml, 'infNFe', True);
  if not DnfIsNode(C.InfNFe) then Exit;
  C.Dets := DnfXList(C.InfNFe, 'det', False);
  C.NDet := DnfXCount(C.Dets);
  SetLength(C.Marca, C.NDet);
  Result := True;
end;

{ ---------------- primitivas de desenho ---------------- }

procedure DnfFnt(R: TBaseReport; Tam: Integer; Neg: Boolean);
begin
  gSize := Tam;
  R.SetFont('Arial', Tam);
  R.Bold := Neg;
end;

function DnfAsc: Double;
begin
  Result := gSize * 0.0353 * 0.8;      // ascendente aproximada (cm)
end;

// Y = topo do texto
procedure DnfTxt(R: TBaseReport; X, Y: Double; const S: string);
begin
  if gDry or (S = '') then Exit;
  if kPrintXYBaseline then
    R.PrintXY(X, Y + DnfAsc, S)
  else
    R.PrintXY(X, Y, S);
end;

procedure DnfTxtD(R: TBaseReport; X2, Y: Double; const S: string);
begin
  if S = '' then Exit;
  DnfTxt(R, X2 - R.TextWidth(S), Y, S);
end;

procedure DnfTxtC(R: TBaseReport; Xc, Y: Double; const S: string);
begin
  if S = '' then Exit;
  DnfTxt(R, Xc - R.TextWidth(S) / 2, Y, S);
end;

// texto na vertical (de baixo para cima); X = borda esquerda, Y = ponto inicial
procedure DnfTxtV(R: TBaseReport; X, Y: Double; const S: string);
begin
  if gDry or (S = '') then Exit;
  R.FontRotation := 90;
  if kPrintXYBaseline then
    R.PrintXY(X + DnfAsc, Y, S)
  else
    R.PrintXY(X, Y, S);
  R.FontRotation := 0;
end;

function DnfCorta(R: TBaseReport; S: string; Larg: Double): string;
begin
  while (S <> '') and (R.TextWidth(S) > Larg) do
    Delete(S, Length(S), 1);
  Result := S;
end;

procedure DnfPen(R: TBaseReport; Tracejado: Boolean);
begin
  if Tracejado then
    R.SetPen(clBlack, psDash, 1, pmCopy)
  else
    R.SetPen(clBlack, psSolid, 1, pmCopy);
end;

procedure DnfLin(R: TBaseReport; X1, Y1, X2, Y2: Double);
begin
  if gDry then Exit;
  R.MoveTo(X1, Y1);
  R.LineTo(X2, Y2);
end;

procedure DnfBox(R: TBaseReport; X1, Y1, X2, Y2: Double);
begin
  if gDry then Exit;
  DnfLin(R, X1, Y1, X2, Y1);
  DnfLin(R, X2, Y1, X2, Y2);
  DnfLin(R, X2, Y2, X1, Y2);
  DnfLin(R, X1, Y2, X1, Y1);
end;

// quebra o texto em linhas que cabem em Larg (fonte atual), ate MaxL linhas
procedure DnfQuebra(R: TBaseReport; const S: string; Larg: Double; MaxL: Integer; L: TStringList);
var
  Resto, Lin, Pal, Cand: string;
  p, n: Integer;
begin
  n := 0;
  Resto := Trim(S);
  while (Resto <> '') and (n < MaxL) do
    begin
      Lin := '';
      repeat
        p := Pos(' ', Resto);
        if p = 0 then
          begin
            Pal := Resto;
            Resto := '';
          end
        else
          begin
            Pal := Copy(Resto, 1, p - 1);
            Resto := TrimLeft(Copy(Resto, p + 1, Length(Resto)));
          end;
        if Lin = '' then Cand := Pal else Cand := Lin + ' ' + Pal;
        if (Lin <> '') and (R.TextWidth(Cand) > Larg) then
          begin
            Resto := Pal + ' ' + Resto;     // devolve a palavra para a proxima linha
            Break;
          end;
        Lin := Cand;
        if R.TextWidth(Lin) > Larg then
          Lin := DnfCorta(R, Lin, Larg);    // palavra maior que a coluna
      until Resto = '';
      if Lin <> '' then
        begin
          L.Add(Lin);
          Inc(n);
        end;
    end;
end;

// campo com rotulo (fonte 5) e valor (fonte 7 negrito)
procedure DnfCel(R: TBaseReport; X1, Y, X2: Double; const Rot, Val: string; Dir: Boolean);
begin
  DnfBox(R, X1, Y, X2, Y + kRowH);
  DnfFnt(R, 5, False);
  DnfTxt(R, X1 + 0.08, Y + 0.03, DnfCorta(R, Rot, X2 - X1 - 0.16));
  DnfFnt(R, 7, True);
  if Dir then
    DnfTxtD(R, X2 - 0.08, Y + 0.25, DnfCorta(R, Val, X2 - X1 - 0.16))
  else
    DnfTxt(R, X1 + 0.08, Y + 0.25, DnfCorta(R, Val, X2 - X1 - 0.16));
end;

// K-esimo campo de N campos de largura igual
procedure DnfEq(R: TBaseReport; Y: Double; N, K: Integer; const Rot, Val: string);
var
  w: Double;
begin
  w := (kX1 - kX0) / N;
  DnfCel(R, kX0 + K * w, Y, kX0 + (K + 1) * w, Rot, Val, True);
end;

procedure DnfTit(R: TBaseReport; Y: Double; const S: string);
begin
  DnfBox(R, kX0, Y, kX1, Y + kTitH);
  DnfFnt(R, 6, True);
  DnfTxt(R, kX0 + 0.08, Y + 0.05, S);
end;

// rotulo a esquerda e valor a direita dentro de [Xl, Xr]
procedure DnfLV(R: TBaseReport; Xl, Xr, Y: Double; const Rot, Val: string);
begin
  DnfTxt(R, Xl + 0.07, Y, Rot);
  DnfTxtD(R, Xr - 0.07, Y, Val);
end;

procedure DnfBarcode(RV: TRvSystem; Row, Col: Double; const Valor: string; Altura: Double);
begin
  if gDry then Exit;
  with TRPBarsCode128.Create(RV.BaseReport) do
    begin
      BarHeight := Altura;
      BarWidth := 0.03;
      Text := Valor;
      PrintReadable := False;
      PrintXY(Col, Row);
      Free;
    end;
end;

{ ---------------- cabecalho + blocos de totais ---------------- }

// Desenha o cabecalho (todas as folhas) e, na 1a folha, os blocos de destinatario
// a transportador. Retorna o Y onde comecam as linhas de itens.
function DnfTopo(R: TBaseReport; RV: TRvSystem; var C: TDnfCtx; Folha, Total: Integer; Primeira: Boolean): Double;
var
  Emit, EndE, Ide, Prot, Dest, EndD, Cobr, Tot, ICMSTot, IBSTot, ISTot, ISSQN: TXN;
  Transp, Transporta, Veic, Vol, Dup: TXN;
  Dups: TXNList;
  L: TStringList;
  Y, xc, slotW, x0: Double;
  s, cChave, cProt, dh: string;
  i, nDup, nShow, nRows, rr, cc, k: Integer;
begin
  DnfPen(R, False);
  Y := kYTop;
  Emit := DnfXN(C.InfNFe, 'emit', False);
  EndE := DnfXN(Emit, 'enderEmit', False);
  Ide  := DnfXN(C.InfNFe, 'ide', False);
  Prot := DnfXN(C.Xml, 'infProt', True);

  cChave := DnfXT(Prot, 'chNFe', False);
  if cChave = '' then
    begin
      cChave := DnfXAttr(C.InfNFe, 'Id');
      if Copy(cChave, 1, 3) = 'NFe' then Delete(cChave, 1, 3);
    end;
  if cChave = '' then cChave := C.ChaveDB;

  dh := DnfXT(Prot, 'dhRecbto', False);
  cProt := DnfXT(Prot, 'nProt', False);
  if cProt <> '' then
    cProt := cProt + ' - ' + DnfData(dh) + ' ' + DnfHora(dh)
  else
    cProt := C.ProtDB;

  // ---- linha 1: emitente | DANFE | chave de acesso
  DnfBox(R, kX0, Y, 8.8, Y + 2.8);
  DnfBox(R, 8.8, Y, 13.3, Y + 2.8);
  DnfBox(R, 13.3, Y, kX1, Y + 2.8);

  L := TStringList.Create;
  try
    xc := (kX0 + 8.8) / 2;
    DnfFnt(R, 9, True);
    DnfQuebra(R, DnfXT(Emit, 'xNome', False), 8.0, 2, L);
    x0 := Y + 0.12;
    for i := 0 to L.Count - 1 do
      begin
        DnfTxtC(R, xc, x0, L[i]);
        x0 := x0 + 0.38;
      end;
    DnfFnt(R, 7, False);
    x0 := x0 + 0.05;
    s := DnfXT(EndE, 'xLgr', False) + ', ' + DnfXT(EndE, 'nro', False);
    if DnfXT(EndE, 'xCpl', False) <> '' then s := s + ' ' + DnfXT(EndE, 'xCpl', False);
    DnfTxtC(R, xc, x0, DnfCorta(R, s, 8.0));
    x0 := x0 + 0.3;
    DnfTxtC(R, xc, x0, DnfCorta(R, DnfXT(EndE, 'xBairro', False), 8.0));
    x0 := x0 + 0.3;
    DnfTxtC(R, xc, x0, DnfCorta(R, DnfXT(EndE, 'xMun', False) + '/' + DnfXT(EndE, 'UF', False) +
                                   ' - CEP ' + DnfCep(DnfXT(EndE, 'CEP', False)), 8.0));
    x0 := x0 + 0.3;
    DnfTxtC(R, xc, x0, DnfCorta(R, 'Fone: ' + DnfFone(DnfXT(EndE, 'fone', False)), 8.0));
    x0 := x0 + 0.3;
    DnfTxtC(R, xc, x0, DnfCorta(R, kEmailEmit, 8.0));
  finally
    L.Free;
  end;

  // bloco DANFE
  xc := (8.8 + 13.3) / 2;
  DnfFnt(R, 11, True);
  DnfTxtC(R, xc, Y + 0.1, 'DANFE');
  DnfFnt(R, 5, False);
  DnfTxtC(R, xc, Y + 0.58, 'DOCUMENTO AUXILIAR DA');
  DnfTxtC(R, xc, Y + 0.76, 'NOTA FISCAL ELETRÔNICA');
  DnfBox(R, xc - 0.3, Y + 1.0, xc + 0.3, Y + 1.5);
  DnfFnt(R, 10, True);
  DnfTxtC(R, xc, Y + 1.05, DnfXT(Ide, 'tpNF', False));
  DnfFnt(R, 6, False);
  DnfTxtC(R, xc, Y + 1.62, '0 - ENTRADA   1 - SAÍDA');
  DnfFnt(R, 7, True);
  DnfTxtC(R, xc, Y + 1.95, 'Nº ' + DnfNumNF(DnfXT(Ide, 'nNF', False)));
  DnfTxtC(R, xc, Y + 2.3, 'SÉRIE ' + DnfPad(DnfXT(Ide, 'serie', False), 3) +
                          '   FOLHA ' + IntToStr(Folha) + '/' + IntToStr(Total));

  // bloco chave de acesso
  xc := (13.3 + kX1) / 2;
  DnfLin(R, 13.3, Y + 1.45, kX1, Y + 1.45);
  DnfLin(R, 13.3, Y + 2.3, kX1, Y + 2.3);
  DnfBarcode(RV, Y + 0.25, xc - 4.3, cChave, 1.0);
  DnfFnt(R, 5, False);
  DnfTxt(R, 13.38, Y + 1.5, 'CHAVE DE ACESSO');
  DnfFnt(R, 8, True);
  DnfTxtC(R, xc, Y + 1.82, DnfChaveFmt(cChave));
  DnfFnt(R, 5, False);
  DnfTxtC(R, xc, Y + 2.45, 'Consulta de autenticidade no portal nacional da NF-e www.nfe.fazenda.gov.br/portal ou no site da SEFAZ Autorizadora');
  Y := Y + 2.8;

  // ---- natureza / protocolo
  DnfCel(R, kX0, Y, 13.3, 'NATUREZA DA OPERAÇÃO', DnfXT(Ide, 'natOp', False), False);
  DnfCel(R, 13.3, Y, kX1, 'PROTOCOLO DE AUTORIZAÇÃO DE USO', cProt, True);
  Y := Y + kRowH;
  // ---- IE / IE ST / CNPJ
  DnfCel(R, kX0, Y, 8.8, 'INSCRIÇÃO ESTADUAL', DnfIE(DnfXT(Emit, 'IE', False)), False);
  DnfCel(R, 8.8, Y, 17.5, 'INSCRIÇÃO ESTADUAL DO SUBST. TRIBUTÁRIO', DnfXT(Emit, 'IEST', False), False);
  DnfCel(R, 17.5, Y, kX1, 'CNPJ / CPF', DnfDoc(DnfXT(Emit, 'CNPJ', False)), True);
  Y := Y + kRowH;
  // ---- CRT (NT 2026.010 item 4.2) / tipo de regime de apuracao IBS-CBS (reservado)
  DnfCel(R, kX0, Y, 13.3, 'CÓDIGO DO REGIME TRIBUTÁRIO', DnfCrt(DnfXT(Emit, 'CRT', False)), False);
  DnfCel(R, 13.3, Y, kX1, 'TIPO DE REGIME DE APURAÇÃO DO IBS E DA CBS', '', False);
  Y := Y + kRowH;

  if Primeira then
    begin
      // ---- destinatario / remetente
      Dest := DnfXN(C.InfNFe, 'dest', False);
      EndD := DnfXN(Dest, 'enderDest', False);
      DnfTit(R, Y, 'DESTINATÁRIO / REMETENTE');
      Y := Y + kTitH;
      s := DnfXT(Dest, 'CNPJ', False);
      if s = '' then s := DnfXT(Dest, 'CPF', False);
      if s = '' then s := DnfXT(Dest, 'idEstrangeiro', False);
      dh := DnfXT(Ide, 'dhEmi', False);
      if dh = '' then dh := DnfXT(Ide, 'dEmi', False);
      DnfCel(R, kX0, Y, 17.0, 'NOME / RAZÃO SOCIAL', DnfXT(Dest, 'xNome', False), False);
      DnfCel(R, 17.0, Y, 22.2, 'CNPJ / CPF', DnfDoc(s), True);
      DnfCel(R, 22.2, Y, kX1, 'DATA DA EMISSÃO', DnfData(dh), True);
      Y := Y + kRowH;
      s := DnfXT(EndD, 'xLgr', False) + ', ' + DnfXT(EndD, 'nro', False);
      if DnfXT(EndD, 'xCpl', False) <> '' then s := s + ' ' + DnfXT(EndD, 'xCpl', False);
      dh := DnfXT(Ide, 'dhSaiEnt', False);
      if dh = '' then dh := DnfXT(Ide, 'dSaiEnt', False);
      DnfCel(R, kX0, Y, 14.6, 'ENDEREÇO', s, False);
      DnfCel(R, 14.6, Y, 19.6, 'BAIRRO / DISTRITO', DnfXT(EndD, 'xBairro', False), False);
      DnfCel(R, 19.6, Y, 22.2, 'CEP', DnfCep(DnfXT(EndD, 'CEP', False)), True);
      DnfCel(R, 22.2, Y, kX1, 'DATA DA ENTRADA / SAÍDA', DnfData(dh), True);
      Y := Y + kRowH;
      DnfCel(R, kX0, Y, 10.0, 'MUNICÍPIO', DnfXT(EndD, 'xMun', False), False);
      DnfCel(R, 10.0, Y, 15.0, 'FONE / FAX', DnfFone(DnfXT(EndD, 'fone', False)), False);
      DnfCel(R, 15.0, Y, 16.6, 'UF', DnfXT(EndD, 'UF', False), False);
      DnfCel(R, 16.6, Y, 22.2, 'INSCRIÇÃO ESTADUAL', DnfXT(Dest, 'IE', False), False);
      DnfCel(R, 22.2, Y, kX1, 'HORA DA SAÍDA', DnfHora(dh), True);
      Y := Y + kRowH;

      // ---- fatura / duplicatas (facultativo)
      Cobr := DnfXN(C.InfNFe, 'cobr', False);
      Dups := DnfXList(Cobr, 'dup', False);
      nDup := DnfXCount(Dups);
      if nDup > 0 then
        begin
          nShow := nDup;
          if nShow > 12 then nShow := 12;
          nRows := (nShow + 2) div 3;
          DnfTit(R, Y, 'FATURA / DUPLICATAS');
          Y := Y + kTitH;
          slotW := (kX1 - kX0) / 3;
          for rr := 0 to nRows - 1 do
            begin
              for cc := 0 to 2 do
                begin
                  k := rr * 3 + cc;
                  x0 := kX0 + cc * slotW;
                  if k < nShow then
                    begin
                      Dup := DnfXItem(Dups, k);
                      DnfCel(R, x0, Y, x0 + 3.2, 'FATURA/DUPLICATA', DnfXT(Dup, 'nDup', False), False);
                      DnfCel(R, x0 + 3.2, Y, x0 + 5.9, 'VENCIMENTO', DnfData(DnfXT(Dup, 'dVenc', False)), True);
                      DnfCel(R, x0 + 5.9, Y, x0 + slotW, 'VALOR', DnfFmt(DnfXT(Dup, 'vDup', False), 2, True), True);
                    end
                  else
                    begin
                      DnfCel(R, x0, Y, x0 + 3.2, 'FATURA/DUPLICATA', '', False);
                      DnfCel(R, x0 + 3.2, Y, x0 + 5.9, 'VENCIMENTO', '', True);
                      DnfCel(R, x0 + 5.9, Y, x0 + slotW, 'VALOR', '', True);
                    end;
                end;
              Y := Y + kRowH;
            end;
        end;

      // ---- total dos produtos e total da nota
      Tot := DnfXN(C.InfNFe, 'total', False);
      ICMSTot := DnfXN(Tot, 'ICMSTot', False);
      DnfTit(R, Y, 'TOTAL DOS PRODUTOS E TOTAL DA NOTA');
      Y := Y + kTitH;
      DnfEq(R, Y, 6, 0, 'VALOR TOTAL DOS PRODUTOS', DnfFmt(DnfXT(ICMSTot, 'vProd', False), 2, True));
      DnfEq(R, Y, 6, 1, 'VALOR DO FRETE', DnfFmt(DnfXT(ICMSTot, 'vFrete', False), 2, True));
      DnfEq(R, Y, 6, 2, 'VALOR DO SEGURO', DnfFmt(DnfXT(ICMSTot, 'vSeg', False), 2, True));
      DnfEq(R, Y, 6, 3, 'DESCONTO', DnfFmt(DnfXT(ICMSTot, 'vDesc', False), 2, True));
      DnfEq(R, Y, 6, 4, 'OUTRAS DESPESAS ACESSÓRIAS', DnfFmt(DnfXT(ICMSTot, 'vOutro', False), 2, True));
      DnfEq(R, Y, 6, 5, 'VALOR TOTAL DA NOTA', DnfFmt(DnfXT(ICMSTot, 'vNF', False), 2, True));
      Y := Y + kRowH;

      // ---- total do ICMS / IPI
      DnfTit(R, Y, 'TOTAL DO ICMS / IPI');
      Y := Y + kTitH;
      DnfEq(R, Y, 5, 0, 'BASE DE CÁLCULO DO ICMS', DnfFmt(DnfXT(ICMSTot, 'vBC', False), 2, True));
      DnfEq(R, Y, 5, 1, 'VALOR DO ICMS', DnfFmt(DnfXT(ICMSTot, 'vICMS', False), 2, True));
      DnfEq(R, Y, 5, 2, 'BASE DE CÁLCULO DO ICMS ST', DnfFmt(DnfXT(ICMSTot, 'vBCST', False), 2, True));
      DnfEq(R, Y, 5, 3, 'VALOR DO ICMS ST', DnfFmt(DnfXT(ICMSTot, 'vST', False), 2, True));
      DnfEq(R, Y, 5, 4, 'VALOR DO IPI', DnfFmt(DnfXT(ICMSTot, 'vIPI', False), 2, True));
      Y := Y + kRowH;
      // facultativos: FCP / DIFAL (so se houver valor)
      if (DnfNum(DnfXT(ICMSTot, 'vFCP', False)) <> 0) or (DnfNum(DnfXT(ICMSTot, 'vFCPST', False)) <> 0) or
         (DnfNum(DnfXT(ICMSTot, 'vICMSUFDest', False)) <> 0) or (DnfNum(DnfXT(ICMSTot, 'vFCPUFDest', False)) <> 0) then
        begin
          DnfEq(R, Y, 4, 0, 'VALOR DO FCP', DnfFmt(DnfXT(ICMSTot, 'vFCP', False), 2, True));
          DnfEq(R, Y, 4, 1, 'VALOR DO FCP RETIDO POR ST', DnfFmt(DnfXT(ICMSTot, 'vFCPST', False), 2, True));
          DnfEq(R, Y, 4, 2, 'VALOR DO DIFAL NA UF DE DESTINO', DnfFmt(DnfXT(ICMSTot, 'vICMSUFDest', False), 2, True));
          DnfEq(R, Y, 4, 3, 'VALOR DO FCP NA UF DE DESTINO', DnfFmt(DnfXT(ICMSTot, 'vFCPUFDest', False), 2, True));
          Y := Y + kRowH;
        end;
      // facultativos: ICMS monofasico
      if (DnfNum(DnfXT(ICMSTot, 'qBCMono', False)) <> 0) or (DnfNum(DnfXT(ICMSTot, 'vICMSMono', False)) <> 0) or
         (DnfNum(DnfXT(ICMSTot, 'qBCMonoReten', False)) <> 0) or (DnfNum(DnfXT(ICMSTot, 'vICMSMonoReten', False)) <> 0) then
        begin
          DnfEq(R, Y, 4, 0, 'BC DO ICMS MONOFÁSICO', DnfFmtV(DnfXT(ICMSTot, 'qBCMono', False), 2, 4));
          DnfEq(R, Y, 4, 1, 'VALOR DO ICMS MONOFÁSICO', DnfFmt(DnfXT(ICMSTot, 'vICMSMono', False), 2, True));
          DnfEq(R, Y, 4, 2, 'BC DO ICMS MONOFÁSICO POR RETENÇÃO', DnfFmtV(DnfXT(ICMSTot, 'qBCMonoReten', False), 2, 4));
          DnfEq(R, Y, 4, 3, 'VALOR DO ICMS MONOFÁSICO POR RETENÇÃO', DnfFmt(DnfXT(ICMSTot, 'vICMSMonoReten', False), 2, True));
          Y := Y + kRowH;
        end;

      // ---- total do IBS / CBS / IS (NT 2026.010 item 4.1)
      IBSTot := DnfXN(Tot, 'IBSCBSTot', False);
      ISTot  := DnfXN(Tot, 'ISTot', False);
      DnfTit(R, Y, 'TOTAL DO IBS / CBS / IS');
      Y := Y + kTitH;
      DnfEq(R, Y, 4, 0, 'VALOR DA CBS', DnfFmt(DnfXT(IBSTot, 'vCBS', True), 2, True));
      DnfEq(R, Y, 4, 1, 'VALOR DO IBS UF', DnfFmt(DnfXT(IBSTot, 'vIBSUF', True), 2, True));
      DnfEq(R, Y, 4, 2, 'VALOR DO IBS MUNICÍPIO', DnfFmt(DnfXT(IBSTot, 'vIBSMun', True), 2, True));
      DnfEq(R, Y, 4, 3, 'VALOR DO IMPOSTO SELETIVO', DnfFmt(DnfXT(ISTot, 'vIS', True), 2, True));
      Y := Y + kRowH;
      if (DnfXT(IBSTot, 'vIBSMono', True) <> '') or (DnfXT(IBSTot, 'vCBSMono', True) <> '') or
         (DnfXT(IBSTot, 'vIBSMonoReten', True) <> '') or (DnfXT(IBSTot, 'vCBSMonoReten', True) <> '') then
        begin
          DnfEq(R, Y, 4, 0, 'VALOR DO IBS MONOFÁSICO', DnfFmt(DnfXT(IBSTot, 'vIBSMono', True), 2, True));
          DnfEq(R, Y, 4, 1, 'VALOR DA CBS MONOFÁSICA', DnfFmt(DnfXT(IBSTot, 'vCBSMono', True), 2, True));
          DnfEq(R, Y, 4, 2, 'VALOR DO IBS MONOFÁSICO POR RETENÇÃO', DnfFmt(DnfXT(IBSTot, 'vIBSMonoReten', True), 2, True));
          DnfEq(R, Y, 4, 3, 'VALOR DA CBS MONOFÁSICA POR RETENÇÃO', DnfFmt(DnfXT(IBSTot, 'vCBSMonoReten', True), 2, True));
          Y := Y + kRowH;
        end;

      // ---- calculo do ISSQN (facultativo)
      ISSQN := DnfXN(Tot, 'ISSQNtot', False);
      if DnfIsNode(ISSQN) then
        begin
          DnfTit(R, Y, 'CÁLCULO DO ISSQN');
          Y := Y + kTitH;
          DnfEq(R, Y, 4, 0, 'INSCRIÇÃO MUNICIPAL', DnfXT(Emit, 'IM', False));
          DnfEq(R, Y, 4, 1, 'VALOR TOTAL DOS SERVIÇOS', DnfFmt(DnfXT(ISSQN, 'vServ', False), 2, True));
          DnfEq(R, Y, 4, 2, 'BASE DE CÁLCULO DO ISSQN', DnfFmt(DnfXT(ISSQN, 'vBC', False), 2, True));
          DnfEq(R, Y, 4, 3, 'VALOR DO ISSQN', DnfFmt(DnfXT(ISSQN, 'vISS', False), 2, True));
          Y := Y + kRowH;
        end;

      // ---- transportador / volumes
      Transp := DnfXN(C.InfNFe, 'transp', False);
      Transporta := DnfXN(Transp, 'transporta', False);
      Veic := DnfXN(Transp, 'veicTransp', False);
      Vol := DnfXN(Transp, 'vol', False);
      DnfTit(R, Y, 'TRANSPORTADOR / VOLUMES TRANSPORTADOS');
      Y := Y + kTitH;
      s := DnfXT(Transporta, 'CNPJ', False);
      if s = '' then s := DnfXT(Transporta, 'CPF', False);
      DnfCel(R, kX0, Y, 9.6, 'RAZÃO SOCIAL', DnfXT(Transporta, 'xNome', False), False);
      DnfCel(R, 9.6, Y, 14.0, 'FRETE POR CONTA', DnfFrete(DnfXT(Transp, 'modFrete', False)), False);
      DnfCel(R, 14.0, Y, 17.5, 'CÓDIGO ANTT', DnfXT(Veic, 'RNTC', False), False);
      DnfCel(R, 17.5, Y, 20.5, 'PLACA DO VEÍCULO', DnfXT(Veic, 'placa', False), False);
      DnfCel(R, 20.5, Y, 22.0, 'UF', DnfXT(Veic, 'UF', False), False);
      DnfCel(R, 22.0, Y, kX1, 'CNPJ / CPF', DnfDoc(s), True);
      Y := Y + kRowH;
      if DnfIsNode(Transporta) or DnfIsNode(Veic) or DnfIsNode(Vol) then
        begin
          DnfCel(R, kX0, Y, 10.5, 'ENDEREÇO', DnfXT(Transporta, 'xEnder', False), False);
          DnfCel(R, 10.5, Y, 17.5, 'MUNICÍPIO', DnfXT(Transporta, 'xMun', False), False);
          DnfCel(R, 17.5, Y, 19.2, 'UF', DnfXT(Transporta, 'UF', False), False);
          DnfCel(R, 19.2, Y, kX1, 'INSCRIÇÃO ESTADUAL', DnfXT(Transporta, 'IE', False), False);
          Y := Y + kRowH;
          s := DnfXT(Vol, 'pesoB', False);
          if s <> '' then s := DnfFmtV(s, 3, 3) + ' kg';
          cProt := DnfXT(Vol, 'pesoL', False);
          if cProt <> '' then cProt := DnfFmtV(cProt, 3, 3) + ' kg';
          DnfCel(R, kX0, Y, 4.6, 'QUANTIDADE', DnfXT(Vol, 'qVol', False), False);
          DnfCel(R, 4.6, Y, 9.6, 'ESPÉCIE', DnfXT(Vol, 'esp', False), False);
          DnfCel(R, 9.6, Y, 14.0, 'MARCA', DnfXT(Vol, 'marca', False), False);
          DnfCel(R, 14.0, Y, 18.0, 'NUMERAÇÃO', DnfXT(Vol, 'nVol', False), False);
          DnfCel(R, 18.0, Y, 22.4, 'PESO BRUTO', s, True);
          DnfCel(R, 22.4, Y, kX1, 'PESO LÍQUIDO', cProt, True);
          Y := Y + kRowH;
        end;
    end;

  // ---- titulo e cabecalho da tabela de itens
  DnfTit(R, Y, 'DADOS DOS PRODUTOS / SERVIÇOS');
  Y := Y + kTitH;
  DnfBox(R, kCols[1], Y, kCols[9], Y + 0.4);
  for i := 2 to 8 do DnfLin(R, kCols[i], Y, kCols[i], Y + 0.4);
  DnfFnt(R, 5, True);
  DnfTxtC(R, (kCols[1] + kCols[2]) / 2, Y + 0.12, 'DESCRIÇÃO DO PRODUTO / SERVIÇO');
  DnfTxtC(R, (kCols[2] + kCols[3]) / 2, Y + 0.12, 'CST / CFOP');
  DnfTxtC(R, (kCols[3] + kCols[4]) / 2, Y + 0.12, 'QTD / UN');
  DnfTxtC(R, (kCols[4] + kCols[5]) / 2, Y + 0.12, 'VLR UNIT');
  DnfTxtC(R, (kCols[5] + kCols[6]) / 2, Y + 0.12, 'VLR TOTAL');
  DnfTxtC(R, (kCols[6] + kCols[7]) / 2, Y + 0.12, 'BASES DE CÁLCULO');
  DnfTxtC(R, (kCols[7] + kCols[8]) / 2, Y + 0.12, 'ALÍQUOTAS');
  DnfTxtC(R, (kCols[8] + kCols[9]) / 2, Y + 0.12, 'VALOR DOS TRIBUTOS');
  Y := Y + 0.4;
  Result := Y;
end;

{ ---------------- linha de item ---------------- }

// Imprime o n-esimo <det> do XML (I = 0..NDet-1) em Y e devolve a altura da linha.
// Com gDry = True apenas mede.
function DnfItem(R: TBaseReport; var C: TDnfCtx; I: Integer; Y: Double): Double;
var
  Det, ICMS, IBS, NUF, NMun, NCBS, IPI, ImpIS, Rast: TXN;
  Rastros: TXNList;
  L1, L2: TStringList;
  s, cst, bIcms, bIbs, bIs, bIpi, pIcms, pCbs, pUf, pMun, pIpi, pIs: string;
  vIcms, vCbs, vUf, vMun, vIpi, vIs: string;
  k, nR: Integer;
  h, hDesc, yy, xm: Double;
begin
  Det := DnfXItem(C.Dets, I);
  L1 := TStringList.Create;
  L2 := TStringList.Create;
  try
    // ---- descricao (codigo - descricao), rastro, inf. adicional, NCM / cClassTrib
    DnfFnt(R, 6, True);
    s := DnfXT(Det, 'prod/cProd', False) + ' - ' + DnfXT(Det, 'prod/xProd', False);
    if (I <= High(C.Marca)) and (C.Marca[I] <> '') then s := s + ' ' + C.Marca[I];
    DnfQuebra(R, s, kCols[2] - kCols[1] - 0.16, 2, L1);

    DnfFnt(R, 5, False);
    Rastros := DnfXList(Det, 'prod/rastro', False);
    nR := DnfXCount(Rastros);
    for k := 0 to nR - 1 do
      begin
        if k >= 2 then Break;
        Rast := DnfXItem(Rastros, k);
        s := 'Lote: ' + DnfXT(Rast, 'nLote', False);
        if DnfXT(Rast, 'dVal', False) <> '' then s := s + '  Val: ' + DnfData(DnfXT(Rast, 'dVal', False));
        if DnfXT(Rast, 'qLote', False) <> '' then s := s + '  Qtd: ' + DnfFmtV(DnfXT(Rast, 'qLote', False), 0, 3);
        L2.Add(s);
      end;
    s := DnfXT(Det, 'infAdProd', False);
    if s <> '' then DnfQuebra(R, '[' + s + ']', kCols[2] - kCols[1] - 0.16, 2, L2);
    IBS := DnfXN(Det, 'imposto/IBSCBS', False);
    s := '[NCM ' + DnfXT(Det, 'prod/NCM', False) + ']';
    if DnfXT(IBS, 'cClassTrib', False) <> '' then
      s := s + ' [cClassTrib ' + DnfXT(IBS, 'cClassTrib', False) + ']';
    L2.Add(s);

    hDesc := L1.Count * 0.27 + L2.Count * 0.21 + 0.14;
    h := 4 * 0.23 + 0.12;                  // 4 linhas da coluna de bases
    if hDesc > h then h := hDesc;
    Result := h;
    if gDry then Exit;

    // ---- bordas da linha
    DnfLin(R, kCols[1], Y + h, kCols[9], Y + h);
    for k := 1 to 9 do DnfLin(R, kCols[k], Y, kCols[k], Y + h);

    // ---- descricao
    DnfFnt(R, 6, True);
    yy := Y + 0.05;
    for k := 0 to L1.Count - 1 do
      begin
        DnfTxt(R, kCols[1] + 0.08, yy, L1[k]);
        yy := yy + 0.27;
      end;
    DnfFnt(R, 5, False);
    for k := 0 to L2.Count - 1 do
      begin
        DnfTxt(R, kCols[1] + 0.08, yy, L2[k]);
        yy := yy + 0.21;
      end;

    // ---- dados do item
    ICMS := DnfXN(Det, 'imposto/ICMS/*', False);
    cst := DnfXT(ICMS, 'CST', False);
    if cst = '' then cst := DnfXT(ICMS, 'CSOSN', False);
    cst := DnfXT(ICMS, 'orig', False) + cst;
    bIcms := DnfXT(ICMS, 'vBC', False);
    pIcms := DnfXT(ICMS, 'pICMS', False);
    vIcms := DnfXT(ICMS, 'vICMS', False);

    IPI := DnfXN(Det, 'imposto/IPI/IPITrib', False);
    bIpi := DnfXT(IPI, 'vBC', False);
    pIpi := DnfXT(IPI, 'pIPI', False);
    vIpi := DnfXT(IPI, 'vIPI', False);

    // IBS / CBS (grupo UB) - aliquota efetiva (pAliqEfet) quando houver reducao (gRed)
    bIbs := DnfXT(IBS, 'vBC', True);
    NUF  := DnfXN(IBS, 'gIBSUF', True);
    NMun := DnfXN(IBS, 'gIBSMun', True);
    NCBS := DnfXN(IBS, 'gCBS', True);
    pUf := DnfXT(NUF, 'gRed/pAliqEfet', False);
    if pUf = '' then pUf := DnfXT(NUF, 'pIBSUF', False);
    vUf := DnfXT(NUF, 'vIBSUF', False);
    pMun := DnfXT(NMun, 'gRed/pAliqEfet', False);
    if pMun = '' then pMun := DnfXT(NMun, 'pIBSMun', False);
    vMun := DnfXT(NMun, 'vIBSMun', False);
    pCbs := DnfXT(NCBS, 'gRed/pAliqEfet', False);
    if pCbs = '' then pCbs := DnfXT(NCBS, 'pCBS', False);
    vCbs := DnfXT(NCBS, 'vCBS', False);

    // Imposto Seletivo (UB05 / UB06 / UB11)
    ImpIS := DnfXN(Det, 'imposto/IS', False);
    bIs := DnfXT(ImpIS, 'vBCIS', False);
    pIs := DnfXT(ImpIS, 'pIS', False);
    vIs := DnfXT(ImpIS, 'vIS', False);

    // CST / CFOP
    DnfFnt(R, 6, False);
    xm := (kCols[2] + kCols[3]) / 2;
    DnfTxtC(R, xm, Y + 0.08, 'CST ' + cst);
    DnfTxtC(R, xm, Y + 0.34, 'CFOP ' + DnfXT(Det, 'prod/CFOP', False));
    // QTD / UN
    xm := (kCols[3] + kCols[4]) / 2;
    DnfTxtC(R, xm, Y + 0.08, DnfFmtV(DnfXT(Det, 'prod/qCom', False), 0, 4));
    DnfFnt(R, 5, False);
    DnfTxtC(R, xm, Y + 0.34, '[' + DnfXT(Det, 'prod/uCom', False) + ']');
    // VLR UNIT / VLR TOTAL
    DnfFnt(R, 6, False);
    DnfTxtD(R, kCols[5] - 0.08, Y + 0.08, DnfFmtV(DnfXT(Det, 'prod/vUnCom', False), 2, 4));
    DnfTxtD(R, kCols[6] - 0.08, Y + 0.08, DnfFmt(DnfXT(Det, 'prod/vProd', False), 2, True));

    // BASES DE CALCULO
    DnfFnt(R, 5, False);
    yy := Y + 0.06;
    DnfLV(R, kCols[6], kCols[7], yy, 'ICMS', DnfFmt(bIcms, 2, True));
    DnfLV(R, kCols[6], kCols[7], yy + 0.23, 'IBS / CBS', DnfFmt(bIbs, 2, True));
    DnfLV(R, kCols[6], kCols[7], yy + 0.46, 'IS', DnfFmt(bIs, 2, True));
    DnfLV(R, kCols[6], kCols[7], yy + 0.69, 'IPI', DnfFmt(bIpi, 2, True));

    // ALIQUOTAS
    xm := (kCols[7] + kCols[8]) / 2;
    DnfLV(R, kCols[7], xm, yy, 'ICMS', DnfPerc(pIcms));
    DnfLV(R, xm, kCols[8], yy, 'CBS', DnfPerc(pCbs));
    DnfLV(R, kCols[7], xm, yy + 0.23, 'IBS UF', DnfPerc(pUf));
    DnfLV(R, xm, kCols[8], yy + 0.23, 'IPI', DnfPerc(pIpi));
    DnfLV(R, kCols[7], xm, yy + 0.46, 'IBS MUN', DnfPerc(pMun));
    DnfLV(R, xm, kCols[8], yy + 0.46, 'IS', DnfPerc(pIs));

    // VALOR DOS TRIBUTOS
    xm := (kCols[8] + kCols[9]) / 2;
    DnfLV(R, kCols[8], xm, yy, 'ICMS', DnfFmt(vIcms, 2, True));
    DnfLV(R, xm, kCols[9], yy, 'CBS', DnfFmt(vCbs, 2, True));
    DnfLV(R, kCols[8], xm, yy + 0.23, 'IBS UF', DnfFmt(vUf, 2, True));
    DnfLV(R, xm, kCols[9], yy + 0.23, 'IPI', DnfFmt(vIpi, 2, True));
    DnfLV(R, kCols[8], xm, yy + 0.46, 'IBS MUN', DnfFmt(vMun, 2, True));
    DnfLV(R, xm, kCols[9], yy + 0.46, 'IS', DnfFmt(vIs, 2, True));
  finally
    L1.Free;
    L2.Free;
  end;
end;

{ ---------------- dados adicionais / canhoto ---------------- }

procedure DnfAdicionais(R: TBaseReport; var C: TDnfCtx);
var
  L, F: TStringList;
  Y, yy: Double;
  i: Integer;
  s: string;
begin
  Y := kYAdic;
  DnfTit(R, Y, 'DADOS ADICIONAIS');
  Y := Y + kTitH;
  DnfBox(R, kX0, Y, 18.6, kYBottom);
  DnfBox(R, 18.6, Y, kX1, kYBottom);
  DnfFnt(R, 5, False);
  DnfTxt(R, kX0 + 0.08, Y + 0.03, 'INFORMAÇÕES COMPLEMENTARES');
  DnfTxt(R, 18.68, Y + 0.03, 'RESERVADO AO FISCO');

  L := TStringList.Create;
  F := TStringList.Create;
  try
    DnfFnt(R, 6, False);
    if Trim(C.MsgPrinc) <> '' then DnfQuebra(R, C.MsgPrinc, 17.7, 4, L);
    for i := 1 to 10 do
      if Trim(C.Matriz[i]) <> '' then DnfQuebra(R, C.Matriz[i], 17.7, 2, L);
    if L.Count = 0 then
      DnfQuebra(R, DnfXT(C.InfNFe, 'infAdic/infCpl', False), 17.7, 12, L);
    yy := Y + 0.3;
    for i := 0 to L.Count - 1 do
      begin
        if yy + 0.25 > kYBottom then Break;
        DnfTxt(R, kX0 + 0.08, yy, L[i]);
        yy := yy + 0.25;
      end;

    s := DnfXT(C.InfNFe, 'infAdic/infAdFisco', False);
    if not DnfIsNode(DnfXN(C.Xml, 'protNFe', True)) then
      s := 'XML SEM PROTOCOLO DE AUTORIZACAO. ' + s;
    DnfQuebra(R, s, 8.0, 12, F);
    yy := Y + 0.3;
    for i := 0 to F.Count - 1 do
      begin
        if yy + 0.25 > kYBottom then Break;
        DnfTxt(R, 18.68, yy, F[i]);
        yy := yy + 0.25;
      end;
  finally
    L.Free;
    F.Free;
  end;
end;

procedure DnfCanhoto(R: TBaseReport; var C: TDnfCtx);
var
  Emit, Ide: TXN;
begin
  Emit := DnfXN(C.InfNFe, 'emit', False);
  Ide  := DnfXN(C.InfNFe, 'ide', False);
  DnfPen(R, True);
  DnfBox(R, 27.1, kYTop, 29.2, kYBottom);
  DnfLin(R, 27.75, kYTop, 27.75, kYBottom);
  DnfLin(R, 28.45, kYTop, 28.45, kYBottom);
  DnfLin(R, 27.75, 13.5, 28.45, 13.5);
  DnfLin(R, 28.45, 16.4, 29.2, 16.4);
  DnfPen(R, False);

  DnfFnt(R, 6, True);
  DnfTxtV(R, 27.15, kYBottom - 0.3,
          DnfCorta(R, 'RECEBEMOS DE ' + DnfXT(Emit, 'xNome', False) +
                      ' OS PRODUTOS/SERVIÇOS CONSTANTES DA NOTA FISCAL ELETRÔNICA INDICADA AO LADO', 19.4));
  DnfFnt(R, 5, False);
  DnfTxtV(R, 27.8, kYBottom - 0.3, 'DATA DE RECEBIMENTO');
  DnfTxtV(R, 27.8, 13.3, 'IDENTIFICAÇÃO E ASSINATURA DO RECEBEDOR');
  DnfFnt(R, 7, True);
  DnfTxtV(R, 28.48, kYBottom - 0.3, 'NF-e');
  DnfFnt(R, 6, True);
  DnfTxtV(R, 28.76, kYBottom - 0.3, 'Nº ' + DnfNumNF(DnfXT(Ide, 'nNF', False)));
  DnfTxtV(R, 28.98, kYBottom - 0.3, 'SÉRIE ' + DnfPad(DnfXT(Ide, 'serie', False), 3));
end;

{ ---------------- orquestracao de uma nota ---------------- }

procedure DnfAviso(R: TBaseReport; var C: TDnfCtx);
begin
  gDry := False;
  DnfPen(R, False);
  DnfFnt(R, 10, True);
  DnfTxt(R, 1, 1, 'DANFE NÃO IMPRESSO - XML AUTORIZADO NÃO ENCONTRADO OU INVÁLIDO');
  DnfFnt(R, 8, False);
  DnfTxt(R, 1, 1.8, 'Nota fiscal: ' + C.NotaDB);
  DnfTxt(R, 1, 2.4, 'Arquivo: ' + C.Arq);
end;

// XML ja carregado em C (DnfCarregaXml) e marcas dos itens preenchidas
procedure DnfDesenha(R: TBaseReport; RV: TRvSystem; var C: TDnfCtx);
var
  nPag, p, i, iFim: Integer;
  PIni: array of Integer;
  y, h, yI1, yIn: Double;
begin
  // 1a passada (so mede): paginacao
  gDry := True;
  try
    yI1 := DnfTopo(R, RV, C, 1, 1, True);
    yIn := DnfTopo(R, RV, C, 2, 2, False);
    nPag := 1;
    SetLength(PIni, 1);
    PIni[0] := 0;
    y := yI1;
    for i := 0 to C.NDet - 1 do
      begin
        h := DnfItem(R, C, i, 0);
        if (y + h > kYBottom) and (i > PIni[nPag - 1]) then
          begin
            Inc(nPag);
            SetLength(PIni, nPag);
            PIni[nPag - 1] := i;
            y := yIn;
          end;
        y := y + h;
      end;
    if y > kYAdic then      // sem espaco para "Dados adicionais": folha extra
      begin
        Inc(nPag);
        SetLength(PIni, nPag);
        PIni[nPag - 1] := C.NDet;
      end;
  finally
    gDry := False;
  end;

  // 2a passada: desenha
  for p := 1 to nPag do
    begin
      if p > 1 then R.NewPage;
      y := DnfTopo(R, RV, C, p, nPag, p = 1);
      if p < nPag then iFim := PIni[p] - 1 else iFim := C.NDet - 1;
      for i := PIni[p - 1] to iFim do
        y := y + DnfItem(R, C, i, y);
      DnfLin(R, kX0, y, kX1, y);
      if p = nPag then DnfAdicionais(R, C);
      DnfCanhoto(R, C);
    end;
end;

{ ---------------- ligacao com o banco de dados (mensagens / legendas) ---------------- }

var
  gLetras: string;       // letras de legenda (A..I) ja usadas na nota

// XML autorizado da nota atual: pasta XML (o app move o arquivo para la apos autorizar)
function DnfArquivoXml: string;
var
  cDir, cNome: string;
begin
  cDir := '';
  if DirectoryExists('c:\NFCe em Dephi xe5\') then cDir := 'c:\DATANET\';
  if DirectoryExists('f:\datanet') then cDir := 'f:\DATANET\';
  if DirectoryExists('g:\datanet') then cDir := 'g:\DATANET\';
  cNome := 'NF' + Copy(DM.ATCadPd1NOTAFISC.AsString, 4, 6);
  Result := cDir + 'XML\' + cNome + '.XML';
  if (cDir <> '') and (not FileExists(Result)) and FileExists(cDir + cNome + '.xml') then
    Result := cDir + cNome + '.xml';
end;

// posiciona ATCadPd2 (itens da nota) no produto cProd do XML
function DnfAchaPd2(const cProd: string): Boolean;
var
  cod: string;
begin
  Result := False;
  DM.ATCadPd2.GoTop;
  while not DM.ATCadPd2.Eof do
    begin
      cod := Trim(DM.ATCadPd2CODPRO.AsString);
      if (DM.ATCadPd2QUANTFAT.Value > 0) and (cod <> '') and (Copy(cProd, 1, Length(cod)) = cod) then
        begin
          Result := True;
          Exit;
        end;
      DM.ATCadPd2.Next;
    end;
end;

// marca (A),(B).. do item e registra a legenda para "Dados adicionais"
function DnfMensPro(const cProd: string): string;
begin
  Result := '';
  if not DnfAchaPd2(cProd) then Exit;
  DM.ATCadPro.SetOrder(1);
  DM.ATCadPro.Seek(DM.ATCadPd2CODPRO.AsString);

  if DM.ATCadProMENSPRO.AsString <> '' then
    Result := '(' + DM.ATCadProMENSPRO.AsString + ')';

  if (DM.ATCadCliDEC24891.AsString = 'S') and (DM.ATCadProDEC24891.AsString = 'S') and
     (DM.ATCadPd2DEC24891.AsString = 'S') and (Pos('H', gLetras) = 0) then
    begin
      gLetras := gLetras + 'H';
      Result := '(H)';
      FormEnviaImprime.recebemenspro('H');
    end
  else if (DM.ATCadCliDEC27541.AsString = 'S') and (DM.ATCadProDEC27541.AsString = 'S') and
          (DM.ATCadPd2DEC27541.AsString = 'S') and (Pos('I', gLetras) = 0) then
    begin
      gLetras := gLetras + 'I';
      Result := '(I)';
      FormEnviaImprime.recebemenspro('I');
    end
  else if (moperfisc = '1') and (DM.ATCadProMENSPRO.AsString = 'A') then
    begin
    end
  else if (DM.ATCadCliICMRETIDO.AsString = 'S') and (Pos(micmretido, '245') <> 0) then
    begin
    end
  else if (DM.ATCadProMENSPRO.AsString <> '') and (Pos(DM.ATCadProMENSPRO.AsString, gLetras) = 0) then
    begin
      gLetras := gLetras + DM.ATCadProMENSPRO.AsString;
      Result := '(' + DM.ATCadProMENSPRO.AsString + ')';
      FormEnviaImprime.recebemenspro(DM.ATCadProMENSPRO.AsString);
    end;
end;

procedure DnfMarcas(var C: TDnfCtx);
var
  i: Integer;
begin
  gLetras := '';
  for i := 0 to C.NDet - 1 do
    C.Marca[i] := DnfMensPro(DnfXT(DnfXItem(C.Dets, i), 'prod/cProd', False));
end;


procedure TFormEnviaImprime.DBGrid1DrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn;
  State: TGridDrawState);
begin
  if not ckbProcessamento.Checked then Exit;
  // alternating color

  if (ckbEnviar.Checked) and ( ((DM.ATCadPd1numrecibo.AsString = '')or(DM.ATCadPd1NUMPROTOC.AsString = '') ) and
      (DM.ATCadPd1flagnfe.AsString <> '') and
      ((DM.ATCadPd1contingenc.AsString = '1') or (DM.ATCadPd1contingenc.AsString = '7'))) then
    begin
      // Enviando
      DBGrid1.canvas.Brush.Color := clLime;   // verde
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if ( (ckbEmProc.Checked) and (Pos('103 ',DM.ATCadPd1RTSEFAZ.AsString)>0) or
       (Pos('104 ',DM.ATCadPd1RTSEFAZ.AsString)>0) or
       (Pos('105 ',DM.ATCadPd1RTSEFAZ.AsString)>0)) then
    begin
      // Em Processamento
      DBGrid1.canvas.Brush.Color := clYellow;   // amarelo
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if ((ckbImprimindo.Checked) and (DM.ATCadPd1NUMPROTOC.AsString <> '') and
      (DM.ATCadPd1IMPDANFE.AsString  = '') and
      (Pos('101 ',DM.ATCadPd1RTSEFAZ.AsString)=0) )  then
    begin
      // Imprimindo
      DBGrid1.canvas.Brush.Color := $000080FF;
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if ((ckbImpresso.Checked) and (DM.ATCadPd1NUMPROTOC.AsString <> '') and
      (DM.ATCadPd1IMPDANFE.AsString  = 'S')) then
    begin
      // Impresso
      DBGrid1.canvas.Brush.Color := $00DFDF9F;
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if ((ckbAutorizados.Checked) and (DM.ATCadPd1NUMPROTOC.AsString <> '') and
      (Pos('100 ',DM.ATCadPd1RTSEFAZ.AsString)>0) )  then
    begin
      // autorizado uso
      DBGrid1.canvas.Brush.Color := clSilver;
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if (ckbRejeitados.Checked) and (Pos('Rejeição',DM.ATCadPd1RTSEFAZ.AsString)>0)  then
    begin
      // Rejeitados
      DBGrid1.canvas.Brush.Color := clRed;
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if (ckbRejeitados.Checked) and (Pos('Erro',DM.ATCadPd1RTSEFAZ.AsString)>0)  then
    begin
      // Rejeitados
      DBGrid1.canvas.Brush.Color := clRed;
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if (ckbNFECanceladas.Checked) and (Pos('101 ',DM.ATCadPd1RTSEFAZ.AsString)>0) then
    begin
      // Canceladas
      DBGrid1.canvas.Brush.Color := clWhite;
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

end;

procedure TFormEnviaImprime.btCertificadoClick(Sender: TObject);
var

    ///  2. PegaNomeCertificado: Seleciona ou confirma a exitência de um certificado para o nome informado.
    ///
    ///     Entrada: Nome do titular
    ///                se não informado busca certificado do repositório;
    ///                se informado confirma a existência.
    ///
    ///    Retornos:
    ///
    ///        PegaNomeCertificado: código do resultado
    ///
    ///                             0-Selecinado um Certificado
    ///                             1-Existe um Certificado com o nome informado
    ///                             2-Nenhum Certificado Selecionado
    ///                             3-Nenhum certificado válido foi encontrado com o nome informado
    ///                             4-Erro Inesperado: "+ex.Message
    ///
    ///        Nome               : Nome do titular do Certificado
    ///
    ///        msgResultado       : Literal da mensagem do resultado
    ///

Util:NFe_Util_2g_Interface;
i:integer;

begin
  Timer1.Enabled     := False;

  Util := CoUtil.Create;
  nomeCertificado := edNome.Text;

  i:= Util.PegaNomeCertificado(nomeCertificado, msgResultado);
  if i > 5402 then
      MessageDlg( 'Ocorreu uma falha no acesso ao repositório de certificados digitais...'+#13+#13+msgResultado, mtInformation, [mbOk], 0)
  else
    begin
      edNome.Text := nomeCertificado;
      Timer1.Enabled := True;
      DBGrid1.SetFocus;
    end;

  Util:= nil;

  Timer1.Enabled     := True;
end;

procedure TFormEnviaImprime.Timer1Timer(Sender: TObject);
var
  Util:NFe_Util_2G_Interface;
  Fentrada:File;
  NumRead,i,ii,nposi,TPAMB:integer;
  buf: char;
  S,cChave,cTpAmb,cArquivo,cProtoc: string;

  xmldoc, ref, nome, xmlassinado, mensagem: Widestring;

  Status,Motivo,NomeArq:string;
  texto1,texto2,xverAplic,xchNFe,xdhRecbto,xnProt,xdigVal,xcStat,xxMotivo,ProtAutorizacao:string;
  PosInic,PosFin,Aux,Aux2,Aux3:integer;
  Fsaida: TextFile;
  cStatEnv: integer;
  msgOrig: string;
begin
  if not ckbProcessamento.Checked then exit;

  Timer1.Enabled := False;
  
  if (DM.ATCadPd1.Eof) then
    begin
      DM.ATCadPd1.GoTop;
      DBGrid1.Refresh;

      Timer1.Enabled := True;
      exit;
    end;

  if (Pos('Rejeição'      ,DM.ATCadPd1RTSEFAZ.AsString)>0)or
     (Pos('Erro'          ,DM.ATCadPd1RTSEFAZ.AsString)>0)or
     (Pos('denegada'      ,DM.ATCadPd1RTSEFAZ.AsString)>0)or
     (Pos('S'             ,DM.ATCadPd1IMPDANFE.AsString)>0)or
     (Pos('Não Habilitado',DM.ATCadPd1RTSEFAZ.AsString)>0) then
    begin
      DM.ATCadPd1.Next;
      if DM.ATCadPd1.Eof then
        begin
          DM.ATCadPd1.GoTop;
          DBGrid1.Refresh;
        end;

      Timer1.Enabled := True;
      exit;
    end;

  cArquivo := '';
  if DirectoryExists('c:\NFCe em Dephi xe5\') then
    cArquivo := 'c:\DATANET\NF'+Copy(DM.ATCadPd1NOTAFISC.AsString,4,6)+'.xml';
    //cArquivo := 'c:\DATANET\fontes\NF'+Copy(DM.ATCadPd1NOTAFISC.AsString,4,6)+'.xml';

  if DirectoryExists('f:\datanet') then
    cArquivo := 'f:\DATANET\NF'+Copy(DM.ATCadPd1NOTAFISC.AsString,4,6)+'.xml';

  if DirectoryExists('g:\datanet') then
    cArquivo := 'g:\DATANET\NF'+Copy(DM.ATCadPd1NOTAFISC.AsString,4,6)+'.xml';

  Timer1.Enabled := False;

    Versao  := '4.00';
    licenca := '';

    Ctpamb  := DM.ATCadPd1TIPOAMBXML.AsString;
    if (cTpAmb = '1') then    // producao
      begin
        if Pos('CM COMERCIO',DM.ATCadEmpNOMEMP.AsString) <> 0 then
          licenca :='c897eb4c554d7a27517256e8a910aac1c4181f5d2e565d0cc697b76226288c0271b8e27d1ad8716e1e35346dff88e8bdab5ba36ac865116f2d20e37f75627bb5'
        else if Pos('SOSUCESSO',DM.ATCadEmpNOMEMP.AsString) <> 0 then
          licenca :='f4767fbd58cee0ff2f875b03c3d01ff668704d1afa11e287856f163ed5389a2185a81c82c240a4ff1cab384993c1a32ab155f19f98eb895f192815629e612f3d';
      end;

    DM.ATCadCli.SetOrder(1);  // codcli
    DM.ATCadCli.Seek(DM.ATCadPd1CODCLI.Text);

    if ( (DM.ATCadPd1NUMRECIBO.AsString = '') and
          (DM.ATCadPd1FLAGNFE.AsString <> '') and
          ((DM.ATCadPd1CONTINGENC.AsString = '1') or (DM.ATCadPd1CONTINGENC.AsString = '7')) ) then
      begin
        // Enviando o XML para SEFAZ...

        if FileExists(cArquivo) then
          begin
            AssignFile(Fentrada,cArquivo);
            Reset(Fentrada,1);
            S:='';
            for i:= 1 to FileSize(Fentrada) do
              begin
                Blockread(Fentrada,buf,1,NumRead);
                S:=S+buf;
              end;

            CloseFile(Fentrada);
            NFe := S;

            // Emviando XML para SEFAZ...
            Util := CoUtil.Create;
            nomeCertificado := trim(edNome.Text);

            siglaWS := 'PE';
            if DM.ATCadPd1FLAGSCAN.AsString = 'S' then
              begin
                siglaWS := 'SVRS';    // ANTES ERA SCAN
              end;

            retWS         := '';
            cabMsg        := '';
            msgResultado  := '';
            tpamb := StrToInt(cTpAmb);

            Screen.Cursor := CrHourGlass;

          //NfeAssinada :=      Util.EnviaNfe2g(siglaWS,NFe,nomeCertificado,Versao,msgDados,msgRetWS,cStat,msgResultado,nroRecibo,dhRecbto,tMed, proxy, usuario, senha, licenca);
            cStat     := 0;
            nroRecibo := '';
            NfeAssinada := Util.EnviaNFSincrono(siglaWS,NFe,nomeCertificado,Versao,msgDados,msgRetWS,cStat,msgResultado,nroRecibo,dhRecbto,tMed, proxy, usuario, senha, licenca);

            // CORRECAO DUPLICIDADE: se o envio nao retornou 100 (204 duplicidade, timeout,
            // resposta perdida, etc.), a SEFAZ pode ja ter autorizado a nota.
            // Consulta pela chave antes de considerar como rejeitada / reenviar.
            if cStat <> 100 then
              begin
                cStatEnv := cStat;
                msgOrig  := msgResultado;
                cStat := Util.consultaNF2G(siglaWS, tpamb, nomeCertificado, Versao, msgDados, msgRetWS, msgResultado, DM.ATCadPd1CHAVEDANFE.AsString, proxy, usuario, senha);
                if cStat <> 100 then
                  begin
                    // nao esta autorizada: mantem o resultado original do envio
                    cStat        := cStatEnv;
                    msgResultado := msgOrig;
                  end;
              end;
            Screen.Cursor := CrDefault;

            // if cStat = 103 then     // lote recebido com sucesso
            if cStat = 100 then     // Autorizado
              begin
                // grava numero recibo no pd1
                // (no envio sincrono o recibo pode vir vazio: grava marcador para
                //  a nota nao cair novamente no ramo de envio)
                if Trim(nroRecibo) = '' then
                  nroRecibo := 'SINCRONO';
                DM.ATCadPd1.Edit;
                DM.ATCadPd1NUMRECIBO.AsString := nroRecibo;
                DM.ATCadPd1RTSEFAZ.AsString   := msgResultado;
                DM.ATCadPd1.Post;
              end
            else
              begin
                DM.ATCadPd1.Edit;
                DM.ATCadPd1RTSEFAZ.AsString   := msgResultado;
                DM.ATCadPd1.Post;
              end;
            Util := nil;
          end;
      end
    else
      if ((DM.ATCadPd1FLAGNFE.AsString <> '') and (DM.ATCadPd1NUMPROTOC.AsString = '') and
         ((DM.ATCadPd1CONTINGENC.AsString = '1') or (DM.ATCadPd1CONTINGENC.AsString = '7')) and
         FileExists(cArquivo) ) then
          // Pedindo autorizacao de uso...
        begin
          AssignFile(Fentrada,cArquivo);
          Reset(Fentrada,1);
          S:='';
          for ii:= 1 to FileSize(Fentrada) do
            begin
              Blockread(Fentrada,buf,1,NumRead);
              S:=S+buf;
            end;

          CloseFile(Fentrada);
          //RExml.Text := S;
          NFe := S;

          Util := CoUtil.Create;
          nomeCertificado := trim(edNome.Text);
          siglaUF := 'PE';    //cbUF.Text;
          if DM.ATCadPd1FLAGSCAN.AsString = 'S' then
            siglaWS := 'SVRS';    // ANTES ERA SCAN
          retWS :='';
          cabMsg :='';
          msgResultado :='';
          tpamb := DM.ATCadPd1TIPOAMBXML.AsInteger;
          nroRecibo := DM.ATCadPd1NUMRECIBO.AsString;
          xmlAssinado := '';
          mensagem := '';


          Util := CoUtil.Create;
          cStat := 0;
          msgRetWS     := '';     // evita aproveitar retorno/protocolo de outra nota
          nroProtocolo := '';
          dhProtocolo  := '';
          xmlAssinado := Util.Assinar(NFe, 'infNFe', nomeCertificado, resultado, msgResultado);
          NFeAssinada := xmlAssinado;   // evita usar XML residual de outra nota

         if resultado = 5300 then   // 5300 Assinatura realizada com sucesso.
            begin
              // faz a consulta se já autorizou o uso da nfe
              // Util.buscanfe2g(siglaWS, tpamb, xmlAssinado ,nroRecibo, nomeCertificado, Versao, msgDados,msgretWS,cStat, msgResultado,nroProtocolo,dhProtocolo,cMsg,xMsg,proxy, usuario, senha,licenca);
              // recibo vazio ou 'SINCRONO' (envio sincrono): nao ha lote para buscar,
              // vai direto para a consulta pela chave
              if (Trim(nroRecibo) <> '') and (nroRecibo <> 'SINCRONO') then
                Util.buscanfe2g(siglaWS, tpamb, xmlAssinado ,nroRecibo, nomeCertificado, Versao, msgDados,msgretWS,cStat, msgResultado,nroProtocolo,dhProtocolo,cMsg,xMsg,proxy, usuario, senha,licenca)
              else
                cStat := 204;
            end;

          if cStat = 204 then  // Rejeição: Duplicidade de NF-e.
            begin
              // se DUPLICIDADE, pega o protocolo de autorizacao
              cStat := Util.consultaNF2G(siglaWS, tpamb, nomeCertificado, Versao, msgDados, msgretWS, msgResultado,DM.ATCadPd1CHAVEDANFE.AsString , proxy, usuario, senha);
            end;
          

          if cStat = 100 then  // Autorizado uso nfe
            begin

    ///          nroRecibo: retorna o número do recibo do lote atribuído ao lote pela SEFAZ, este será utilizado para consultar o resultado do processamento do lote.
    ///           msgDados: XML com o lote de NF-e para transmissão ao WS
    ///            Versao: informar o versão da mensagem do WS - 1.10 (manual de integração versão 2.04 ou 3.00) ou 2.00 (manual de integração versão 4.0x) >>parâmetro novo!<<
    ///           msgRetWS: XML de resposta do WS
    ///        NFeAssinada: XML da NF-e assinada
    ///       msgResultado: literal do resultado da chamada do WS

              { acrescenta a tag <nfeProc> no INICIO do xml}
              texto1 := '"UTF-8"?>';
              texto2 := '"UTF-8"?><nfeProc xmlns="http://www.portalfiscal.inf.br/nfe" versao="2.00">';
              NFeAssinada := StringReplace(NFeAssinada, texto1, texto2,[rfReplaceAll]);

              { acrescenta as tags de autorizacao de uso no FINAL do xml}
              PosInic := Pos('<verAplic>',msgRetWS);
              PosFin  := Pos('</verAplic>',msgRetWS);
              xverAplic := Copy(msgRetWS,PosInic+10,(PosFin-(PosInic+10)));

              PosInic := Pos('<chNFe>',msgRetWS);
              PosFin  := Pos('</chNFe>',msgRetWS);
              xchNFe  := Copy(msgRetWS,PosInic+7,(PosFin-(PosInic+7)));

              PosInic := Pos('<dhRecbto>',msgRetWS);
              PosFin  := Pos('</dhRecbto>',msgRetWS);
              xdhRecbto  := Copy(msgRetWS,PosInic+10,(PosFin-(PosInic+10)));

              PosInic := Pos('<nProt>',msgRetWS);
              PosFin  := Pos('</nProt>',msgRetWS);
              xnProt  := Copy(msgRetWS,PosInic+7,(PosFin-(PosInic+7)));

              PosInic := Pos('<digVal>',msgRetWS);
              PosFin  := Pos('</digVal>',msgRetWS);
              xdigVal := Copy(msgRetWS,PosInic+8,(PosFin-(PosInic+8)));

              PosInic := Pos('<cStat>',msgRetWS);
              PosFin  := Pos('</cStat>',msgRetWS);
              xcStat := Copy(msgRetWS,PosInic+7,(PosFin-(PosInic+7)));

              PosInic := Pos('<xMotivo>',msgRetWS);
              PosFin  := Pos('</xMotivo>',msgRetWS);
              xxMotivo := Copy(msgRetWS,PosInic+9,(PosFin-(PosInic+9)));

              // fallback: dados devolvidos pelo buscanfe2g
              if Trim(xnProt) = '' then
                xnProt := Trim(nroProtocolo);
              if Trim(xdhRecbto) = '' then
                xdhRecbto := Trim(dhProtocolo);

              // autorizada mas sem numero de protocolo: nao grava nada,
              // a nota continua pendente e sera consultada novamente no proximo ciclo
              if Trim(xnProt) = '' then
                begin
                  Util := nil;
                  Timer1.Enabled := True;
                  Exit;
                end;

              ProtAutorizacao := '<protNFe versao="2.00" xmlns="http://www.portalfiscal.inf.br/nfe">'+
                                    '<infProt>'+
                                       '<tpAmb>'+cTpAmb+'</tpAmb>'+
                                       '<verAplic>'+xverAplic+'</verAplic>'+
                                       '<chNFe>'+xchNFe+'</chNFe>'+
                                       '<dhRecbto>'+xdhRecbto+'</dhRecbto>'+
                                       '<nProt>'+xnProt+'</nProt>'+
                                       '<digVal>'+xdigVal+'</digVal>'+
                                       '<cStat>'+IntToStr(cStat)+'</cStat>'+
                                       '<xMotivo>'+msgResultado+'</xMotivo>'+
                                   '</infProt>'+
                                 '</protNFe>'+
                                 '</nfeProc>';
              NFeAssinada := NFeAssinada+ProtAutorizacao;


              // protocolo + data/hora, a partir das tags ja extraidas (xnProt / xdhRecbto)
              // formato dhRecbto: 2011-03-21T21:58:48
              cProtoc := Trim(xnProt) + ' - '+copy(xdhRecbto,9,02)+'/'
                                            +copy(xdhRecbto,6,02)+'/'
                                            +copy(xdhRecbto,1,04)
                                      + ' - '+copy(xdhRecbto,12,08);

              DM.ATCadPd1.Edit;
              DM.ATCadPd1NUMPROTOC.AsString := cProtoc;
              //DM.ATCadPd1RTSEFAZ.AsString   := msgResultado;
              DM.ATCadPd1CONTAPAG.AsVariant := 0;
              DM.ATCadPd1.Post;

              AssignFile(Fsaida,cArquivo);
              Rewrite(Fsaida);
              Write(Fsaida, NFeAssinada);
              CloseFile(Fsaida);

              // MOVE O XML PARA PASTA XML
              nomearq := 'NF'+COPY(DM.ATCadPd1NOTAFISC.AsString,4,6)+'.XML';

              if DirectoryExists('c:\NFCe em Dephi xe5\') then
                moveFile(pchar('c:\DATANET\'+nomearq),pchar('c:\DATANET\XML\'+nomearq));

              if DirectoryExists('f:\datanet') then
                moveFile(pchar('f:\DATANET\'+nomearq),pchar('f:\DATANET\XML\'+nomearq));

              if DirectoryExists('g:\datanet') then
                moveFile(pchar('g:\DATANET\'+nomearq),pchar('g:\DATANET\XML\'+nomearq));
            end
          else
            begin
              DM.ATCadPd1.Edit;
              DM.ATCadPd1RTSEFAZ.AsString  := msgResultado;
              DM.ATCadPd1.Post;
            end;
          Util := nil;
        end
      else
        begin
{
As propriedades SystemOptions controlar a configuração do TRvSystem componente:
   soUseFiler - sempre enviará o relatório para um arquivo de relatório. Isso pode
                ser muito útil se o método macro foi usada no relatório
   soWaitForOK - determina se o usuário pressionar o botão OK
                uma vez que o relatório foi gerado para a saída
   soShowStatus - determina se ou não a tela de status é
                exibida quando o relatório está sendo gerado
   soAllowPrintFromPreview - determina se o usuário pode imprimir a partir de
                a tela de visualização
   soAllowSaveFromPreview - determina se o usuário pode gravar a partir de
                a tela de visualização
   soPreviewModal - determina se a tela de visualização será restrita
   soNoGenerate - fará com que o componente RvSystem para pular o
                fase de geração do relatório e siga em frente para a tela ou a
                impressora. Esta opção só deve ser usado com um StreamMode de smFile
                onde o arquivo de relatório foi gerado anteriormente e só precisa ser
                visualizado ou impresso
}

          // Imprimindo DANFE...
          if ((DM.ATCadPd1NUMRECIBO.AsString <> '') and
              (DM.ATCadPd1NUMPROTOC.AsString <> '') and
              (DM.ATCadPd1CONTINGENC.AsString <> '2') and
              (DM.ATCadPd1IMPDANFE.AsString  =  '')) then
            begin
              if True then    // chkPDF.Checked then
                begin
                  lSegundaVez := False;     // gera os boletos em pdf
                  RvSystemDANFE.DefaultDest    := rdFile;
                  RvSystemDANFE.SystemFiler.StatusFormat := 'Gerando PDF pag. %p';
                  RvSystemDANFE.DoNativeOutput := False;
                  RvSystemDANFE.RenderObject   := RvRenderPDF1;
                  RvSystemDANFE.SystemSetups   := RvSystemDANFE.SystemSetups - [ssAllowSetup];

                  RvSystemDANFE.Execute;
                end;
              lSegundaVez  := True;      // imprime os danfes
              RvSystemDANFE.DefaultDest    := rdPrinter;
              RvSystemDANFE.SystemOptions  := RvSystemDANFE.SystemOptions + [soShowStatus];
              RvSystemDANFE.DoNativeOutput := True;
              RvSystemDANFE.SystemSetups   := RvSystemDANFE.SystemSetups - [ssAllowSetup];
              RvSystemDANFE.SystemFiler.StatusFormat := 'Imprimindo pag. %p';
              RvSystemDANFE.Execute;

              DM.ATCadPd1.Edit;
              Dm.ATCadPd1IMPDANFE.AsString := 'S';  // para nao imprimir danfe novamente
              DM.ATCadCli.SetOrder(1);
              DM.ATCadCli.Seek(DM.ATCadPd1CODCLI.AsString);
              if (DM.ATCadCliEMAIL.AsString <> '') and (DM.ATCadPd1EMAIL.AsString = '') then
                DM.ATCadPd1EMAIL.AsString     := '1';
              DM.ATCadPd1.Post;

              Util := nil;
              DM.ATCadPd1.Next;
            end;
        end;

  if DM.ATCadPd1.Eof then
    DM.ATCadPd1.GoTop;

  Timer1.Enabled := True;
end;

procedure TFormEnviaImprime.ckbEnviarClick(Sender: TObject);
begin
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.ckbEmProcClick(Sender: TObject);
begin
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.ckbRejeitadosClick(Sender: TObject);
begin
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.ckbAutorizadosClick(Sender: TObject);
begin
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.ckbImprimindoClick(Sender: TObject);
begin
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.ckbImpressoClick(Sender: TObject);
begin
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.edLicencaExit(Sender: TObject);
begin
  lProcessando := False;
end;

procedure TFormEnviaImprime.DBGrid1Enter(Sender: TObject);
var
  cFiltroEnviar,cFiltroEmProc,cFiltroRejeitados,cFiltroAutorizados,
  cFiltroCanceladas,cFiltroImprimindo,cFiltroImpressos:string;
begin
  if not ckbProcessamento.Checked then Exit;

  Timer1.Enabled     := True;
  
  cFiltroEnviar      := 'False';
  cFiltroEmProc      := 'False';
  cFiltroCanceladas  := 'False';
  cFiltroRejeitados  := 'False';
  cFiltroAutorizados := 'False';
  cFiltroImpressos   := 'False';
  cFiltroImprimindo  := 'False';

  if ckbEnviar.Checked then
    cFiltroEnviar := '( ((numrecibo = "               ")or(numprotoc = "               ")) and '+
                      '(flagnfe <> " ") and (cart17 <> "C") and (flagsit <> "9") and '+
                      '((contingenc = "1") or (contingenc = "7")) )';

  if ckbEmProc.Checked then
    cFiltroEmProc  := '(((Pos("103",RTSEFAZ)>0)or'+
                        '(Pos("104",RTSEFAZ)>0)or'+
                        '(Pos("105",RTSEFAZ)>0)) and (cart17 <> "C"))';

  if ckbRejeitados.Checked then
    cFiltroRejeitados := '((Pos("Rejeição",RTSEFAZ)>0) and (cart17 <> "C"))';

  if ckbNFECanceladas.Checked then
    cFiltroCanceladas := '((Pos("101",RTSEFAZ)>0) and (cart17 <> "C"))';

  if ckbImprimindo.Checked then
    cFiltroImprimindo := '((numprotoc <> "               ") and (impdanfe = " ") and (cart17 <> "C") and (Pos("101",RTSEFAZ)=0))';

  if ckbImpresso.Checked then
    cFiltroImpressos := '((numprotoc <> "               ") and (cart17 <> "C") and (impdanfe = "S"))';

  if ckbAutorizados.Checked then
    cFiltroAutorizados := '((numprotoc <> "               ") and (cart17 <> "C")) ';

  DM.ATCadPd1.SetOrder(2);
  DM.ATCadPd1.Filter := '('+cFiltroEnviar+'or'+
                        cFiltroEmProc+'or'+
                        cFiltroRejeitados+'or'+
                        cFiltroAutorizados+'or'+
                        cFiltroImprimindo+'or'+
                        cFiltroImpressos+'or'+
                        cFiltroCanceladas+')';

  DM.ATCadPd1.GoTop;
  DBGrid1.Refresh;
end;

procedure TFormEnviaImprime.DBGrid1ColExit(Sender: TObject);
begin
  Timer1.Enabled := False;
end;

procedure TFormEnviaImprime.FormClose(Sender: TObject;
  var Action: TCloseAction);
begin
  Timer1.Enabled := False;
end;

procedure TFormEnviaImprime.FormActivate(Sender: TObject);
begin
  Timer1.Enabled := True;
  Label3.Caption := DM.ATCadEmpSIGLAEMP.AsString;

  if Pos('SUCESSO',dm.ATCadEmpNOMEMP.AsString) > 0 then
    EdNome.Text := 'CN=SOSUCESSO DE MEDICAMENTOS LTDA, OU=(EM BRANCO), OU=(EM BRANCO), OU=(EM BRANCO), OU=(EM BRANCO), OU=(EM BRANCO), OU=000001008664151, OU=(EM BRANCO), O=ICP-Brasil, C=BR';

  if Pos('CM COMERC',dm.ATCadEmpNOMEMP.AsString) > 0 then
    EdNome.Text := 'CN=CM COMERCIO DE MEDICAMENTOS E PERFUMARIAS LTDA:19454639000175, OU=videoconferencia, OU=06123758000101, OU=RFB e-CNPJ A1, OU=Secretaria da Receita Federal do Brasil - RFB, L=RECIFE, S=PE, O=ICP-Brasil, C=BR';

  DBGrid1.SetFocus;

end;                

procedure TFormEnviaImprime.RvSystemDanfeBeforePrint(Sender: TObject);
begin
with Sender as TBaseReport do
  begin
    SelectPaper('A4');
    SetPaperSize(0,29.7,21);
  end;
end;

procedure TFormEnviaImprime.BitBtn1Click(Sender: TObject);
begin
  if DM.ATCadPd1NUMPROTOC.AsString <> '' then
    begin
      ShowMessage('Limpesa Negada. Nota com Protocolo.');
      Exit;
    end;
  DM.ATCadPd1.Edit;
  DM.ATCadPd1NUMRECIBO.AsString := '';
  DM.ATCadPd1RTSEFAZ.AsString   := '';
  DM.ATCadPd1.Post;
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.ckbProcessamentoClick(Sender: TObject);
begin
  DBGrid1.SetFocus;
end;

procedure TFormEnviaImprime.RvSystemDANFEPrint(Sender: TObject);
var
  R: TBaseReport;
  C: TDnfCtx;
  cNotaIni,cNotaFin,cLinhaBas:string;
  nTotBas,y:integer;
  nfCorrecao:Boolean;
begin
  // DANFE desenhado por codigo (A4 paisagem), lendo o XML autorizado da nota.
  R := Sender as TBaseReport;
  cNotaFin := '';

  DM.ATCadPd1.SetOrder(2);    // notafisc
  DM.ATCadPd1.DisableControls;
  DM.ATCadPd1.GoTop;
  cNotaIni := copy(DM.ATCadPd1NOTAFISC.AsString,4,6);
  while not DM.ATCadPd1.Eof do
    begin
      for y := 1 to 10 do
        matriz[y] := '';
      C.MsgPrinc := '';

      nfCorrecao := (DM.ATCadPd1VALLIQFAT.Value = 0);   // nf de correcao

      if lSegundaVez then
        begin
          DM.ATCadPd1.Edit;
          Dm.ATCadPd1IMPDANFE.AsString := 'S';  // para nao imprimir danfe novamente
          DM.ATCadCli.SetOrder(1);
          DM.ATCadCli.Seek(DM.ATCadPd1CODCLI.AsString);
          if (DM.ATCadCliEMAIL.AsString <> '') and (DM.ATCadPd1EMAIL.AsString = '') then
            DM.ATCadPd1EMAIL.AsString     := '1';
          DM.ATCadPd1.Post;
        end;

      DM.ATCadCli.SetOrder(1);
      DM.ATCadCli.Seek(DM.ATCadPd1CODCLI.AsVariant);

      // filtra itens somente da prenota atual
      DM.ATCadPd2.DisableControls;
      DM.ATCadPd2.Scoped := False;
      if DM.ATCadEmpSEPARAPED.AsString = 'S' then
        begin
          DM.ATCadPd2.SetOrder(5);  // numped+descpro
          DM.ATCadPd2.ScopeBegin := DM.ATCadPd1NUMPED.AsString;
          DM.ATCadPd2.ScopeEnd   := DM.ATCadPd1NUMPED.AsString;
        end
      else
        begin
          DM.ATCadPd2.SetOrder(3);  // numprenot+descpro
          DM.ATCadPd2.ScopeBegin := DM.ATCadPd1NUMPRENOT.AsString;
          DM.ATCadPd2.ScopeEnd   := DM.ATCadPd1NUMPRENOT.AsString;
        end;
      DM.ATCadPd2.Scoped := True;

      // ---- mensagens de "Dados adicionais"
      if DM.ATCadPd1EMPENHO.AsString <> '' then
        begin
          C.MsgPrinc := DM.ATCadPd1MENSNOT1.AsString+' '+
                        DM.ATCadPd1MENSNOT2.AsString+' '+
                        DM.ATCadPd1MENSNOT3.AsString+' '+
                        '- SETOR: '+DM.ATCadPd1CODSET.AsString+
                        ' - ROTA: '+DM.ATCadPd1CODROT.AsString+
                        '  -- Num. Empenho: '+DM.ATCadPd1EMPENHO.AsString;
        end
      else
        if not nfCorrecao then
          begin
            C.MsgPrinc := DM.ATCadPd1MENSNOT1.AsString+' '+
                          DM.ATCadPd1MENSNOT2.AsString+' '+
                          DM.ATCadPd1MENSNOT3.AsString+' '+
                          '- SETOR: '+DM.ATCadPd1CODSET.AsString+
                          ' - ROTA: '+DM.ATCadPd1CODROT.AsString;
          end
        else
          begin
            // aqui os dados referentes a nf de correcao.
            C.MsgPrinc := DM.ATCadPd1MENSNOT1.AsString;
            recebetotaisnota(DM.ATCadPd1MENSNOT2.AsString);
            recebetotaisnota(DM.ATCadPd1MENSNOT3.AsString);
            recebetotaisnota(DM.ATCadPd1MENSNOT4.AsString);
            recebetotaisnota(DM.ATCadPd1MENSNOT5.AsString);
          end;

      if (DM.ATCadPd1TOTBRUREP.AsFloat > 0) then
        recebetotaisnota('REPASSE ICMS: '+DM.ATCadPd1VALREPASS.AsString);

      if (DM.ATCadPd1VALTOTCRED.AsFloat > 0) then
        recebetotaisnota('CRED.ICMS NAO LANCADO PELA ENTRADA: '+DM.ATCadPd1VALTOTCRED.AsString);

      nTotBas   := 0;
      cLinhaBas := '';
      if (DM.ATCadPd1VALBASICM1.AsFloat > 0) then
        begin
          nTotBas := nTotBas + 1;
          cLinhaBas := cLinhaBas +'BC 7% ==> '+DM.ATCadPd1VALBASICM1.AsString+
                                  '  ICMS ==> '+DM.ATCadPd1VALICMNOT1.AsString
        end;
      if (DM.ATCadPd1VALBASICM2.AsFloat > 0) then
        begin
          nTotBas := nTotBas + 1;
          cLinhaBas := cLinhaBas +'BC 12% ==> '+DM.ATCadPd1VALBASICM2.AsString+
                                  '  ICMS ==> '+DM.ATCadPd1VALICMNOT2.AsString
        end;
      if (DM.ATCadPd1VALBASICM3.AsFloat > 0) then
        begin
          nTotBas := nTotBas + 1;
          cLinhaBas := cLinhaBas +'BC 18% ==> '+DM.ATCadPd1VALBASICM3.AsString+
                                  '  ICMS ==> '+DM.ATCadPd1VALICMNOT3.AsString
        end;
      if (DM.ATCadPd1VALBASICM4.AsFloat > 0) then
        begin
          nTotBas := nTotBas + 1;
          cLinhaBas := cLinhaBas +'BC 25% ==> '+DM.ATCadPd1VALBASICM4.AsString+
                                  '  ICMS ==> '+DM.ATCadPd1VALICMNOT4.AsString
        end;
      if nTotBas > 1 then
        recebetotaisnota(cLinhaBas);

      if (DM.ATCadPd1VALRETICM.AsFloat > 0) then
        recebetotaisnota('RETORNO DO ICMS: '+DM.ATCadPd1VALRETICM.AsString);

      if (DM.ATCadPd1VALDESVAR.AsFloat > 0) and (DM.ATCadPd1DSCRODAPE.AsString = 'S') then
        recebetotaisnota('DESCONTO VAREJO: '+DM.ATCadPd1VALDESVAR.AsString);

      if (DM.ATCadPd1TOTDESPRO.AsFloat > 0) and (DM.ATCadPd1DSCRODAPE.AsString = 'S') then
        recebetotaisnota('DESC. PRODUTOS: '+DM.ATCadPd1TOTDESPRO.AsString);

      if (DM.ATCadPd1VALDESCOM.AsFloat > 0) and (DM.ATCadPd1DSCRODAPE.AsString = 'S') then
        begin
          if (DM.ATCadPd1DESCESP.AsFloat > 0) then
            recebetotaisnota('DESCONTO ESPECIAL: '+DM.ATCadPd1VALDESCOM.AsString)
          else
            recebetotaisnota('DESCONTO COMERCIAL: '+DM.ATCadPd1VALDESCOM.AsString);
        end;

      if (DM.ATCadPd1VALCONFIS.AsFloat > 0)  then
        recebetotaisnota('Isent.Pis/Cofins: '+DM.ATCadPd1VALCONFIS.AsString);

      if (DM.ATCadPd1DECR24891.AsFloat > 0)  then
        recebetotaisnota('DESCONTO DECRETO 28044: '+DM.ATCadPd1DECR24891.AsString);

      if (DM.ATCadPd1DECR27541.AsFloat > 0)  then
        recebetotaisnota('DESCONTO DECRETO 27541: '+DM.ATCadPd1DECR27541.AsString);

      // ---- XML autorizado -> DANFE
      C.Arq     := DnfArquivoXml;
      C.NotaDB  := DM.ATCadPd1NOTAFISC.AsString;
      C.ChaveDB := DM.ATCadPd1CHAVEDANFE.AsString;
      C.ProtDB  := DM.ATCadPd1NUMPROTOC.AsString;
      if DnfCarregaXml(C) then
        begin
          DnfMarcas(C);      // legendas (A)..(I) dos itens -> matriz[]
          for y := 1 to 10 do
            C.Matriz[y] := matriz[y];
          DnfDesenha(R, RvSystemDANFE, C);
        end
      else
        DnfAviso(R, C);

      for y := 1 to 10 do
        matriz[y] := '';

      cNotaFin := copy(DM.ATCadPd1NOTAFISC.AsString,4,6);
      DM.ATCadPd1.Next;
      if (not DM.ATCadPd1.Eof) then
        R.NewPage;
    end;

  if cNotaIni = cNotaFin then
    begin
      if DirectoryExists('c:\NFCe em Dephi xe5\') then
        RvSystemDANFE.OutputFileName := 'c:\DATANET\PDF\'+cNotaIni+'.PDF';

      if DirectoryExists('f:\datanet') then
        RvSystemDANFE.OutputFileName := 'f:\DATANET\PDF\'+cNotaIni+'.PDF';

      if DirectoryExists('g:\datanet') then
        RvSystemDANFE.OutputFileName := 'g:\DATANET\PDF\'+cNotaIni+'.PDF';
    end
  else
    begin
      if DirectoryExists('c:\NFCe em Dephi xe5\') then
        RvSystemDANFE.OutputFileName := 'c:\DATANET\PDF\'+cNotaIni+' A '+cNotaFin+'.PDF';

      if DirectoryExists('f:\datanet') then
        RvSystemDANFE.OutputFileName := 'f:\DATANET\PDF\'+cNotaIni+' A '+cNotaFin+'.PDF';

      if DirectoryExists('g:\datanet') then
        RvSystemDANFE.OutputFileName := 'g:\DATANET\PDF\'+cNotaIni+' A '+cNotaFin+'.PDF';
    end;

  DM.ATCadPd1.DisableControls;
  DM.ATCadPd2.DisableControls;
end;

function TFormEnviaImprime.natureza(nNatope: Real): string;
var
  natu,natu2:string;
begin
natu := FloatToStr(nNatope);
natu := copy(natu,1,1)+'.'+copy(natu,3,3);
if Pos(natu,'5.102,6.102,6.108,5.114,6.114,5.115,6.115') > 0 then
  natu2 := natu+' - VENDA DE MERCADORIA'
else if Pos(natu,'5.152,6.152') > 0 then
  natu2 := natu+' - TRANSFERENCIA'
else if Pos(natu,'5.929,6.929') > 0 then
  natu2 := natu+' - LNC.DEC.CUP.FIS'
else if Pos(natu,'1.202,2.202,5.202,6.202,1.411,2.411,5,411.6,411') > 0 then
  natu2 := natu+' - DEVOLUCAO'
else if Pos(natu,'1.102,2.102') > 0 then
  natu2 := natu+' - COMP.P/COMERCIALIZACAO'
else if Pos(natu,'1.551,2.551') > 0 then
  natu2 := natu+' - COMPR. ATIVO'
else if Pos(natu,'1.553,2.553') > 0 then
  natu2 := natu+' - DEVOL. ATIVO'
else if Pos(natu,'5.551,6.551') > 0 then
  natu2 := natu+' - VENDA ATIVO'
else if Pos(natu,'1.551,2.551') > 0 then
  natu2 := natu+' - COMP.ATIVO'
else if Pos(natu,'5.551,6.551') > 0 then
  natu2 := natu+' - VENDA ATIVO'
else if Pos(natu,'1.113,2.113') > 0 then
  natu2 := natu+' - COMP.P/COMERC.RECEBIDA EM CONSIGNACAO'
else if Pos(natu,'1.910,2.910') > 0 then
  natu2 := natu+' - ENTRADA BONIFICACAO, DOACAO OU BRINDE'
else if Pos(natu,'1.911,2.911') > 0 then
  natu2 := natu+' - ENTRADA AMOSTRA GRATIS'
else if Pos(natu,'1.912,2.912') > 0 then
  natu2 := natu+' - ENT.MER.REM.P/DEMOS'
else if Pos(natu,'1.913,2.913') > 0 then
  natu2 := natu+' - RET.MER.REM.P/DEMOS'
else if Pos(natu,'1.914,2.914') > 0 then
  natu2 := natu+' - RET.MER.REM.P/EXPOS'
else if Pos(natu,'1.915,2.915') > 0 then
  natu2 := natu+' - RET.MER.REM.P/CONSE'
else if Pos(natu,'1.917,2.917') > 0 then
  natu2 := natu+' - ENT.MER.REC.EM CONSIG'
else if Pos(natu,'1.918,2.918') > 0 then
  natu2 := natu+' - DEV.MER.REM.EM CONSIG'
else if Pos(natu,'1.926,2.926') > 0 then
  natu2 := natu+' - RECL.DE MERC/KIT/DES.'
else if Pos(natu,'1.949,2.949') > 0 then
  natu2 := natu+' - OUTRAS ENTRADAS'
else if Pos(natu,'5.102,6.102,6.108') > 0 then
  natu2 := natu+' - VENDA MERCADORIA'
else if Pos(natu,'5.114,6.114') > 0 then
  natu2 := natu+' - VDA.MERC.REM.ANT.EM CONS.'
else if Pos(natu,'5.115,6.115') > 0 then
  natu2 := natu+' - VDA.MERC.REC.ANT.EM CONS.'
else if Pos(natu,'5.152,6.152') > 0 then
  natu2 := natu+' - TRANSFERENCIA DE MERCADORIA'
else if Pos(natu,'5.415,6.415') > 0 then
  natu2 := natu+' - REM.MER.VEND.FORA ESTA'
else if Pos(natu,'5.403,6.403') > 0 then
  natu2 := natu+' - VDA.MERC.SUB.TRIB.'
else if Pos(natu,'5.556,6.556') > 0 then
  natu2 := natu+' - DEV.COM.P/COMER'
else if Pos(natu,'5.910,6.910') > 0 then
  natu2 := natu+' - REM.BON.DOAC/BRINDE'
else if Pos(natu,'5.911,6.911') > 0 then
  natu2 := natu+' - REM.AMOSTRA GRATIS'
else if Pos(natu,'5.912,6.912') > 0 then
  natu2 := natu+' - REM.P/DEMOSTR.'
else if Pos(natu,'5.914,6.914') > 0 then
  natu2 := natu+' - REM.P/EXPOS OU FEIRA'
else if Pos(natu,'5.915,6.915') > 0 then
  natu2 := natu+' - REM.P/CONSERTO'
else if Pos(natu,'5.917,6.917') > 0 then
  natu2 := natu+' - REM.EM CONSIG.MERC.'
else if Pos(natu,'5.918,6.918') > 0 then
  natu2 := natu+' - DEV.MER.REC.EM CONSIG.'
else if Pos(natu,'5.926,6.926') > 0 then
  natu2 := natu+' - RECL.DE MERC/KIT/DES.'
else if Pos(natu,'5.927,6.927') > 0 then
  natu2 := natu+' - PERDA/ROUBO OU DETER.'
else if Pos(natu,'5.554,6.554') > 0 then
  natu2 := natu+' - REM.BEM.AT.IMOB.F.E'
else if Pos(natu,'5.551,6.551') > 0 then
  natu2 := natu+' - VENDA ATIVO IMOBILIZ.'
else if Pos(natu,'5.949,6.949') > 0 then
  natu2 := natu+' - OUTRAS SAIDAS';

  natureza := natu2
end;

procedure TFormEnviaImprime.PrintBarcode128(RVSystem: TRVSystem; Row,
  Column: Double; Value: String);
begin
   With TRPBarsCode128.Create(RVSystem.BaseReport) do Begin
     BarHeight  := 2;
     BarWidth   := 0.03; //0.030;
     Text := Value;
     PrintReadable := False;
     PrintXY(Column,Row);
     Free;
   end;
end;

function TFormEnviaImprime.somaitens: integer;
var nTotPag,itens,TotItemPag:integer;
    aux:string;
begin
  itens := 0;
  TotItemPag := 10;     // a primeira pagina
  nTotPag := 1;
  DM.ATCadPd2.GoTop;
  while not DM.ATCadPd2.Eof do
    begin
      if (DM.ATCadPd2QUANTFAT.Value > 0) then
        begin
          itens := itens + 1;

          DM.ATCadLtp.SetOrder(2);
          DM.ATCadLtp.Seek(DM.ATCadPd1NUMPED.AsString+DM.ATCadPd2CODPRO.AsString);
          if DM.ATCadLtp.Found then
            begin
              while (DM.ATCadPd1NUMPED.AsString+DM.ATCadPd2CODPRO.AsString =
                     DM.ATCadLtpNUMPED.AsString+DM.ATCadLtpCODPRO.AsString) and
                     (not DM.ATCadLtp.Eof) do
                begin
                  itens := itens + 1;

                  aux := DM.ATCadLtpNUMPED.AsString+DM.ATCadLtpCODPRO.AsString+DM.ATCadLtpNUMLOTE.AsString;

                  // DEVIDO TER LOTES IGUAIS, DE NOTAS DE ENTRADA DIFERENTES.
                  // AS ETIQUETAS SAEM COM "CODSETETQ" DIFERENTES, MAIS COM O MESMO LT.
                  // SOMA TOTAL DE ITENS SOMENTE UMA VEZ

                  DM.ATCadLtp.Next;
                  WHILE (DM.ATCadLtpNUMPED.AsString+DM.ATCadLtpCODPRO.AsString+DM.ATCadLtpNUMLOTE.AsString = aux) and
                        (not DM.ATCadLtp.Eof) do
                    begin
                      DM.ATCadLtp.Next;
                    end;
                end;
                // subtrai devido o prim. lote sair na mesma linha
                itens := itens - 1;
            end;
        end;

      DM.ATCadPd2.Next;
      while (DM.ATCadPd2QUANTFAT.AsVariant = 0) and
            (not DM.ATCadPd2.Eof) do
        begin
          DM.ATCadPd2.Next;
        end;
      if (Itens >= TotItemPag) and (not DM.ATCadPd2.Eof) then
        begin
          Itens := 0;
          TotItemPag := 33;     // a partir da segunda pagina...
          nTotPag := nTotPag + 1;
        end;
    end;
    result := nTotPag;
end;

function TFormEnviaImprime.formatacnpj(Cnpj: String): string;
begin
  Result := Copy(Cnpj,1,2)+'.'+Copy(Cnpj,3,3)+'.'+Copy(Cnpj,6,3)+'/'+
  Copy(Cnpj,9,4)+'-'+Copy(Cnpj,13,2);
end;

function TFormEnviaImprime.formatainsc(insc, uf: String): string;
begin
 IF Pos(uf,'SP') > 0 then
  Result := Copy(insc,3,3)+'.'+Copy(insc,6,3)+'.'+Copy(insc,9,3)+'.'+
  Copy(insc,12,3)
  //999.999.999.999
 ELSE IF Pos(uf,'RJ,BA') > 0 then
  Result := Copy(insc,7,2)+'.'+Copy(insc,9,3)+'.'+Copy(insc,12,3)
  //99.999.999
 ELSE IF Pos(uf,'PE') > 0 then
  Result := Copy(insc,6,7)+'-'+Copy(insc,13,2)  
  //9999999-99
 ELSE IF Pos(uf,'RS') > 0 then
  Result := Copy(insc,4,3)+'/'+Copy(insc,8,7)
  //999/9999999
 ELSE IF Pos(uf,'PB,SE,RN,MA,AL,CE,PA,PI') > 0 then
  Result := Copy(insc,6,2)+'.'+Copy(insc,8,3)+'.'+Copy(insc,11,3)+'-'+Copy(insc,14,1)
  //99.999.999-9
 ELSE IF Pos(uf,'SC') > 0 then
  Result := Copy(insc,1,3)+'.'+Copy(insc,4,3)+'.'+Copy(insc,7,3)
  //999.999.999
 ELSE
  Result := Copy(insc,1,14);
  //99999999999999
end;

function TFormEnviaImprime.recebetotaisnota(mens: string): string;
var y:integer;
begin
 for y := 1 to 10 do
   begin
     if matriz[y] = '' then
       begin
         matriz[y] := mens;
         exit;
       end;
   end;
end;

function TFormEnviaImprime.recebemenspro(mens: string): string;
var y:integer;
begin
 for y := 1 to 10 do
   begin
     if matriz[y] = '' then
       begin
         IF mens = 'A' Then
           begin
             matriz[y] := '(A)-'+DM.ATCadEm2MENSPRO_A.AsString;
             exit;
           end;

         IF mens = 'B' Then
           begin
             matriz[y] := '(B)-'+DM.ATCadEm2MENSPRO_B.AsString;
             exit;
           end;

         IF mens = 'C' Then
           begin
             matriz[y] := '(C)-'+DM.ATCadEm2MENSPRO_C.AsString;
             exit;
           end;

         IF mens = 'D' Then
           begin
             matriz[y] := '(D)-'+DM.ATCadEm2MENSPRO_D.AsString;
             exit;
           end;

         IF mens = 'E' Then
           begin
             matriz[y] := '(E)-'+DM.ATCadEm2MENSPRO_E.AsString;
             exit;
           end;

         IF mens = 'F' Then
           begin
             matriz[y] := '(F)-'+DM.ATCadEm2MENSPRO_F.AsString;
             exit;
           end;

         IF mens = 'G' Then
           begin
             matriz[y] := '(G)-'+DM.ATCadEm2MENSPRO_G.AsString;
             exit;
           end;

         IF mens = 'H' Then
           begin
             matriz[y] := '(H)-'+DM.ATCadEm2MENSPRO_H.AsString;
             exit;
           end;

         IF mens = 'I' Then
           begin
             matriz[y] := '(I)-'+DM.ATCadEm2MENSPRO_I.AsString;
             exit;
           end;
       end
     else
        if mens = matriz[y] then
          exit;
   end;
end;

procedure TFormEnviaImprime.ReemiteNFe1Click(Sender: TObject);
begin
  if dm.ATCadPd1NUMPROTOC.AsString <> '' then
    begin
      dm.ATCadPd1.Edit;
      dm.ATCadPd1IMPDANFE.AsString := '';
      dm.ATCadPd1.Post;

      ckbAutorizados.Checked := False;
      ckbImpresso.Checked    := False;

      ckbProcessamento.Checked := true;
      DBGrid1Enter(Sender);  // filtra somentes a reemissoes
      DBGrid1.SetFocus;
    end;
end;

end.
