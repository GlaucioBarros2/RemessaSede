unit Frm_SPEDFiscal;

{$IFDEF FPC}
{$mode objfpc}{$H+}
{$ENDIF}

interface

uses
{$IFNDEF FPC}
  Windows, Messages,
{$ENDIF}
  SysUtils, Variants, Classes, Graphics, Controls, Forms, ACBrEFDBlocos,
  StrUtils, Dialogs, StdCtrls, ACBrSpedFiscal, ExtCtrls, ComCtrls,
  ACBrUtil, ACBrTXTClass, DateUtils, ACBrBase, Data.DB, ApoDSet, apoEnv, apWin,
  ApConn, ACBrDFeReport, ACBrDFeDANFeReport, ACBrNFeDANFEClass,
  ACBrNFeDANFeRLClass, ACBrDFe, ACBrNFe, Datasnap.DBClient, Midaslib, Vcl.CheckLst;
type

  { TFrmSPEDFiscal }

  TFrmSPEDFiscal = class(TForm)
    btnB_0: TButton;
    btnB_1: TButton;
    btnB_C: TButton;
    btnB_D: TButton;
    btnB_E: TButton;
    btnB_H: TButton;
    btnError: TButton;
    btnTXT: TButton;
    btnB_9: TButton;
    cbConcomitante: TCheckBox;
    edBufNotas: TEdit;
    edNotas: TEdit;
    edBufLinhas: TEdit;
    Label6: TLabel;
    Label7: TLabel;
    Label8: TLabel;
    memoError: TMemo;
    edtFile: TEdit;
    Label1: TLabel;
    Label2: TLabel;
    memoTXT: TMemo;
    Label3: TLabel;
    Label4: TLabel;
    Label5: TLabel;
    Panel1: TPanel;
    Panel2: TPanel;
    ProgressBar1: TProgressBar;
    ACBrSPEDFiscal1: TACBrSPEDFiscal;
    btnB_G: TButton;
    btnB_Completo: TButton;
    btnCancelaGeracao: TButton;
    btnB_K: TButton;
    Label9: TLabel;
    DtRef: TDateTimePicker;
    btnB_B: TButton;
    cbEstado: TComboBox;
    Label10: TLabel;
    ApolloConnection1: TApolloConnection;
    ApolloEnv1: TApolloEnv;
    ATCadEmp: TApolloTable;
    ATCadCli: TApolloTable;
    ATCadMes: TApolloTable;
    ATCadMov: TApolloTable;
    ATCadEnt: TApolloTable;
    ATCadFor: TApolloTable;
    DtInicial: TDateTimePicker;
    DtFinal: TDateTimePicker;
    Label11: TLabel;
    Label12: TLabel;
    ATCadPro: TApolloTable;
    ATCadcfop: TApolloTable;
    ATCadEm2: TApolloTable;
    ACBrNFeOud: TACBrNFe;
    ACBrNFeDANFeRL1: TACBrNFeDANFeRL;
    CDS_Reg190: TClientDataSet;
    CDS_Reg190CST_ICMS: TStringField;
    CDS_Reg190CFOP: TStringField;
    CDS_Reg190ALIQ_ICMS: TStringField;
    CDS_Reg190VL_OPR: TCurrencyField;
    CDS_Reg190VL_BC_ICMS: TCurrencyField;
    CDS_Reg190VL_ICMS: TCurrencyField;
    CDS_Reg190VL_ICMS_ST: TCurrencyField;
    CDS_Reg190VL_RED_BC: TCurrencyField;
    CDS_Reg190VL_IPI: TCurrencyField;
    CDS_Reg190COD_OBS: TStringField;
    CDS_Reg190VL_BC_ICMS_ST: TCurrencyField;
    CheckBoxInventario: TCheckBox;
    ATCadApr: TApolloTable;
    CheckBoxSoST: TCheckBox;
    CB_XmlNormal_UsarChave: TCheckBox;
    CB_Datanet_Xml_UsarChave: TCheckBox;
    CB_XmlEntrada_UsarChave: TCheckBox;
    ChkBox_ListaXmlEntrada: TCheckListBox;
    CDS_AuxCodPro: TClientDataSet;
    CDS_AuxCodProCodPro: TIntegerField;
    CDS_AuxCodProCodproDoXml: TStringField;
    CDS_RegE200: TClientDataSet;
    CDS_RegE200UF: TStringField;
    CDS_RegE200VALOR_ST_SAIDA: TCurrencyField;
    ApolloConnection2: TApolloConnection;
    ApolloEnv2: TApolloEnv;
    ATCadpro2: TApolloTable;
    btVerifXML: TButton;
    ACBrNFe1: TACBrNFe;
    procedure ACBrSPEDFiscal1Error(const MsnError: string);
    procedure btnB_KClick(Sender: TObject);
    procedure btnB_0Click(Sender: TObject);
    procedure btnB_9Click(Sender: TObject);
    procedure btnTXTClick(Sender: TObject);
    procedure btnB_1Click(Sender: TObject);
    procedure btnB_BClick(Sender: TObject);
    procedure btnB_CClick(Sender: TObject);
    procedure btnB_DClick(Sender: TObject);
    procedure btnB_EClick(Sender: TObject);
    procedure btnB_HClick(Sender: TObject);
    procedure btnErrorClick(Sender: TObject);
    procedure edtFileChange(Sender: TObject);
    procedure cbConcomitanteClick(Sender: TObject);
    procedure btnB_CompletoClick(Sender: TObject);
    procedure btnB_GClick(Sender: TObject);
    procedure btnCancelaGeracaoClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure btVerifXMLClick(Sender: TObject);
  private
    procedure LoadToMemo;
    procedure ListarArquivos(Diretorio: string; Sub:Boolean);

    function StrZero(Value: String; Tam: Integer=6): String; overload;
    function StrZero(Value: Integer;Tam: Integer=6): String; overload;
    function AnoToVersao: TACBrCodVer;
    function RetornaMunic(cUF:string):integer;
    function valuni(cTipoNota:string):Real;
    function TemAtributo(Attr, Val: Integer): Boolean;
    { Private declarations }
  public
    { Public declarations }
  end;

var
  FrmSPEDFiscal: TFrmSPEDFiscal;
  cDrive: string = 'F';
  nTotDebSai,nTotCreEnt,nValDoc,nValBasIcms,nValIcms,nValIcmsARecolhe,nValRedBc: real;
  nValOutCreSt,nValOutDebSt: real;

implementation

uses ACBrEFDBloco_K_Class, ACBrEFDBloco_K, ACBrEFDBloco_0, ACBrEFDBloco_0_Class,
  pcnConversao,ClipBrd;

{$IFDEF FPC}
{$R *.lfm}
{$ELSE}
{$R *.dfm}
{$ENDIF}

const
  strUNID: array [0 .. 4] of string = ('PC', 'UN', 'LT', 'PC', 'MT');
  FCod_Item = '000001';

procedure TFrmSPEDFiscal.ACBrSPEDFiscal1Error(const MsnError: string);
begin
  memoError.Lines.Add(MsnError);
end;

function TFrmSPEDFiscal.AnoToVersao: TACBrCodVer;
var
  xVer: string;
begin
  if (DtRef.DateTime >= StrToDate('01/01/2009')) and (DtRef.DateTime <= StrToDate('31/12/2009')) then
    xVer := '002'
  else if (DtRef.DateTime >= StrToDate('01/01/2010')) and (DtRef.DateTime <= StrToDate('31/12/2010')) then
    xVer := '003'
  else if (DtRef.DateTime >= StrToDate('01/01/2011')) and (DtRef.DateTime <= StrToDate('31/12/2011')) then
    xVer := '004'
  else if (DtRef.DateTime >= StrToDate('01/01/2012')) and (DtRef.DateTime <= StrToDate('30/06/2012')) then
    xVer := '005'
  else if (DtRef.DateTime >= StrToDate('01/07/2012')) and (DtRef.DateTime <= StrToDate('31/12/2012')) then
    xVer := '006'
  else if (DtRef.DateTime >= StrToDate('01/01/2013')) and (DtRef.DateTime <= StrToDate('31/12/2013')) then
    xVer := '007'
  else if (DtRef.DateTime >= StrToDate('01/01/2014')) and (DtRef.DateTime <= StrToDate('31/12/2014')) then
    xVer := '008'
  else if (DtRef.DateTime >= StrToDate('01/01/2015')) and (DtRef.DateTime <= StrToDate('31/12/2015')) then
    xVer := '009'
  else if (DtRef.DateTime >= StrToDate('01/01/2016')) and (DtRef.DateTime <= StrToDate('31/12/2016')) then
    xVer := '010'
  else if (DtRef.DateTime >= StrToDate('01/01/2017')) and (DtRef.DateTime <= StrToDate('31/12/2017')) then
    xVer := '011'
  else if (DtRef.DateTime >= StrToDate('01/01/2018')) and (DtRef.DateTime <= StrToDate('31/12/2018')) then
    xVer := '012'
  else if (DtRef.DateTime >= StrToDate('01/01/2019')) and (DtRef.DateTime <= StrToDate('31/12/2019')) then
    xVer := '013'
  else if (DtRef.DateTime >= StrToDate('01/01/2020')) and (DtRef.DateTime <= StrToDate('31/12/2020')) then
    xVer := '014'
  else if (DtRef.DateTime >= StrToDate('01/01/2021')) and (DtRef.DateTime <= StrToDate('31/12/2021')) then
    xVer := '015'
  else if (DtRef.DateTime >= StrToDate('01/01/2022')) and (DtRef.DateTime <= StrToDate('29/12/2022')) then
    xVer := '016'
  else if (DtRef.DateTime >= StrToDate('01/01/2023')) and (DtRef.DateTime <= StrToDate('31/12/2023')) then
    xVer := '017'
  else if (DtRef.DateTime >= StrToDate('01/01/2024')) and (DtRef.DateTime <= StrToDate('31/12/2024')) then
    xVer := '017'
  else if (DtRef.DateTime >= StrToDate('01/01/2025')) and (DtRef.DateTime <= StrToDate('31/12/2025')) then
    xVer := '018'
  else if (DtRef.DateTime >= StrToDate('01/01/2026')) and (DtRef.DateTime <= StrToDate('31/12/2026')) then
    xVer := '020'
  else
    xVer := '030';
  Result := StrToCodVer(xVer);
end;

procedure TFrmSPEDFiscal.btnB_0Click(Sender: TObject);

var
  int0150: integer;
//  int0175: integer;
  int0300: integer;
  int0190: integer;
  int0500: Integer;
  int0600: Integer;
  int0200: Integer;

  Descricao,unidade,cCodEmi,cNumDoc,cCodCliJaProcessados,nNatope: string;
  cCfopAux,cCfopJaProcessados,cCodProJaProcessados: string;
  cNumNota,cXML,cCNPJ,cCNPJ2,cRazao,cUF,cEnder,cOrigem,cCST:string;
  i,x,IItens,ntotnot:integer;

  cMes,cOrig,cCFOP,cAliq: string;
  cNatOper,cCodEan: string;
  cEanXml: string;  // EAN do XML ja conciliado com o codbarra do cadastro
  nValitem,nValInv,nprecusto,vValRed: Real;
  nCodProAux,nCodProAux2: integer;
  lNotasSemXML: Boolean;

begin
  // verifica se todos os xml de entrada estao na pasta
  ATCadEnt.filtered := False;
  ATCadEnt.filter := '((TIPOEMI = "F") or (TIPOEMI = "C")) and (obs = "                                                            ")';
  ATCadEnt.filtered := True;

  ChkBox_ListaXmlEntrada.Items.Clear;
  ListarArquivos(cDrive+':\datanet\XmlEntrada', False);   // Carrega ChkBox_ListaDeArquiosEmContingencia

  ProgressBar1.Max := ChkBox_ListaXmlEntrada.Items.Count;
  ProgressBar1.Position := 0;

  try
  if ChkBox_ListaXmlEntrada.Items.Count > 0 then
    begin
      for I := 0 to ChkBox_ListaXmlEntrada.Items.Count-1 do
        begin
          cXML := ChkBox_ListaXmlEntrada.Items[i];
          ACBrNFe1.NotasFiscais.Clear;
          if not ACBrNFe1.NotasFiscais.LoadFromFile(cXML) then    // OBS. se for ler o xml do banco usar loadfromstring
            begin
              // Não foi possível carregar o XML
              Clipboard.AsText := cXML;
              ShowMessage('Erro ao carregar o xml: '+cXML);
            end
          else
            begin
              ntotnot := 0;

              ATCadEnt.First;
              while (not ATCadEnt.Eof) and (ntotnot < ATCadEnt.Count) do
                begin
                  if (ATCadEnt.FieldByName('NUMDOC').AsInteger = ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF) then //and
                     // (ATCadEnt.FieldByName('DTEMISS').AsDateTime = ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.dEmi) then
                    begin
                      if(ATCadEnt.FieldByName('obs').AsString = '') then
                        begin
                          ATCadEnt.Edit;
                          ATCadEnt.FieldByName('obs').AsString := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,4,44);
                          ATCadEnt.Post;
                        end;
                      Break;
                    end;
                  ntotnot := ntotnot + 1;
                  ATCadEnt.Next;
                end;

//              if (ATCadEnt.FieldByName('NUMDOC').AsInteger <> ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF) then //and
//                begin
//                  ShowMessage('Nota não encontrada: '+cXML);
//                end;
            end;
          ProgressBar1.Position := ProgressBar1.Position + 1;
        end;

        lNotasSemXML := False;

        ATCadEnt.filtered := False;
        ATCadEnt.filter := '((TIPOEMI = "F") or (TIPOEMI = "C")) and (obs = "                                                            ")';
//        ATCadEnt.filter   := '(obs = "                                                            ")';
        ATCadEnt.filtered := True;
        ATCadEnt.First;
        if not ATCadEnt.Eof then
          lNotasSemXML := True;

        //ATCadEnt.filtered := False;
        //ATCadEnt.filter := '((TIPOEMI = "F") or (TIPOEMI = "C")) and (obs = "                                                            ")';
        //ATCadEnt.filtered := True;

        if lNotasSemXML then
          begin
            ShowMessage('Existem notas de entrada sem XMLs');
            Exit;
          end;
    end;
  except
    Clipboard.AsText := cXML;
    raise Exception.Create('Erro ao carregar o xml: '+cXML);
  end;

  // Alimenta o componente com informações para gerar todos os registros do
  // Bloco 0.
  cbConcomitante.Enabled := False;
  btnB_0.Enabled := False;
  btnB_B.Enabled := True;

  ACBrSPEDFiscal1.DT_INI := DtInicial.Date;
  ACBrSPEDFiscal1.DT_FIN := DtFinal.Date;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.LinhasBuffer := StrToIntDef(edBufLinhas.Text, 0);
    ACBrSPEDFiscal1.IniciaGeracao;
    LoadToMemo;
  end;

  with ACBrSPEDFiscal1.Bloco_0 do
  begin
    // Dados da Empresa
    with Registro0000New do
    begin
      if ((Pos('CM COMERCIO',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('MERCANTIL',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
      begin
        COD_VER     := AnoToVersao;
        COD_FIN     := raOriginal;
        NOME        := 'CM COMERCIO DE MEDICAMENTOS E PERFUMARIAS EIRELI';
        CNPJ        := '19454639000175';
        CPF         := '';
        UF          := cbEstado.Text;
        IE          := '055939481';
        COD_MUN     := 2611606;
        IM          := '';
        SUFRAMA     := '';
        IND_PERFIL  := pfPerfilA;
        IND_ATIV    := atOutros;
      end;

      if ((Pos('SOSUCESSO',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('SOSUCESSO',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
      begin
        COD_VER     := AnoToVersao;
        COD_FIN     := raOriginal;
        NOME        := 'SOSUCESSO DE MEDICAMENDOS LTDA';
        CNPJ        := '07228979000107';
        CPF         := '';
        UF          := cbEstado.Text;
        IE          := '032234422';
        COD_MUN     := 2611606;
        IM          := '';
        SUFRAMA     := '';
        IND_PERFIL  := pfPerfilB;
        IND_ATIV    := atOutros;
      end;

      if ((Pos('SEDE DAS',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('SEDE DAS',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
      begin
        COD_VER     := AnoToVersao;
        COD_FIN     := raOriginal;
        NOME        := 'SEDE DAS MIUDEZAS ATACADO LTDA';
        CNPJ        := '40868234000170';
        CPF         := '';
        UF          := cbEstado.Text;
        IE          := '017926440';
        COD_MUN     := 2611606;
        IM          := '';
        SUFRAMA     := '';
        IND_PERFIL  := pfPerfilA;   // a=detalhada.    b=agrupamento dos itens dos documentos.
        IND_ATIV    := atOutros;
      end;
    end;

    with Registro0001New do
    begin
      IND_MOV := imComDados;

      // FILHO - Dados complementares da Empresa
      with Registro0005New do
      begin
        if ((Pos('SOSUCESSO',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('SOSUCESSO',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
          begin
            FANTASIA  := 'SOSUCESSO DE MEDICAMENDOS LTDA';
            CEP       := '50020400';
            ENDERECO  := 'RUA CORACAO DE MARIA';
            NUM       := '119';
            COMPL     := '';
            BAIRRO    := 'SAO JOSE';
            FONE      := '8132241366';
            FAX       := '';
            EMAIL     := 'sosucessomedicamentos@hotmail.com';
          end;
        if ((Pos('CM COMERCIO',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('MERCANTIL',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
          begin
            FANTASIA  := 'MERCANTIL DE MEDICAM';
            CEP       := '50020400';
            ENDERECO  := 'RUA CORACAO DE MARIA';
            NUM       := '141';
            COMPL     := '';
            BAIRRO    := 'SAO JOSE';
            FONE      := '8133123500';
            FAX       := '';
            EMAIL     := 'solange.cunha.2011@hotmail.com';
          end;
        if ((Pos('SEDE DAS',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('SEDE DAS',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
          begin
            FANTASIA  := 'SEDE DAS MIUDEZAS ATACADO LTDA';
            CEP       := '51160140';
            ENDERECO  := 'RUA GUARABIRA';
            NUM       := '192';
            COMPL     := '';
            BAIRRO    := 'IMBIRIBEIRA';
            FONE      := '8134711306';
            FAX       := '';
            EMAIL     := 'sededasmiudezas@hotmail.com';
          end;
      end;
//
//      with Registro0015New do
//      begin
//        UF_ST := 'SC';
//        IE_ST := '254504230';
//      end;
//
      // FILHO - Dados do contador.
      with Registro0100New do
      begin
        if ((Pos('SOSUCESSO',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('SOSUCESSO',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
        begin
          NOME      := 'LUCAS HENRIQUE DOS SANTOS';
          CPF       := '07278383420'; // Deve ser uma informação valida
          CRC       := 'PE029169O8';
          CNPJ      := '31368583000131';
          CEP       := '52020000';
          ENDERECO  := 'AV. AGAMENON MAGALHAES';
          NUM       := '2936';
          COMPL     := 'SALA 102';
          BAIRRO    := 'ESPINHEIRO';
          FONE      := '8131321512';
          FAX       := '';
          EMAIL     := 'contato@recicontabil.com';
          COD_MUN   := 2611606;
        end;
        if ((Pos('CM COMERCIO',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('MERCANTIL',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
        begin
          NOME      := 'MARIA DE FATIMA XAVIER DE ANDRADE';
          CPF       := '24725617415'; // Deve ser uma informação valida
          CRC       := '1-PE-015665/O-4';
          CNPJ      := '';
          CEP       := '53510510';
          ENDERECO  := 'Avenida PROFESSOR ANDRADE BEZERRA';
          NUM       := '1519';
          COMPL     := '';
          BAIRRO    := 'SALGADINHO';
          FONE      := '8121256400';
          FAX       := '8121256400';
          EMAIL     := 'FISCAL@DATACONT.COM.BR';
          COD_MUN   := 2609600;
        end;
        if ((Pos('SEDE DAS',ATCadEmp.FieldByName('NOMEMP').AsString) > 0) or (Pos('SEDE DAS',ATCadEmp.FieldByName('SIGLAEMP').AsString) > 0)) then
        begin
          NOME      := 'ALBA ROSA NUNES ANANIAS';
          CPF       := '18469230425';
          CRC       := 'PE002878O6';
          CNPJ      := '';
          CEP       := '';
          ENDERECO  := '';
          NUM       := '';
          COMPL     := '';
          BAIRRO    := '';
          FONE      := '';
          FAX       := '';
          EMAIL     := 'sededasmiudezas@hotmail.com';
          COD_MUN   := 2611606;
        end;
      end;
      cCodCliJaProcessados := '';
      cCodProJaProcessados := '';

      ATCadMes.filtered := False;
      ATCadMes.filter := '(FLAGNF = "F") and '+
                         '(flagcan <> "S") and '+
                         '(NATOPE > 4) and '+
                         '(Pos(" ",chavedanfe) = 0) and '+
                         '(numprotoc <> "               ")';
      ATCadMes.filtered := True;

      ProgressBar1.Visible := True;
      ProgressBar1.Max := ATCadMes.Count;
      ProgressBar1.Position := 0;

      nTotDebSai   := 0.00;
      nTotCreEnt   := 0.00;
      nValOutCreSt := 0.00;
      nValDoc      := 0.00;

      CDS_RegE200.EmptyDataSet;
      CDS_RegE200.IndexFieldNames := 'UF';

      try

      ATCadMes.SetOrder(1);   // NOTAFISC+FLAGNF+STR(NATOPE,5,3)
      ATCadMes.GoTop;
      while (not ATCadMes.Eof) and (ProgressBar1.Position < ProgressBar1.Max) do
        begin
          if ((ATCadMes.FieldByName('EMISSAONF').AsDateTime >= DtInicial.Date) and
              (ATCadMes.FieldByName('EMISSAONF').AsDateTime <= DtFinal.Date)) then
            begin
             // Atencao.
             // Os dados da NFCe devem ser informados nos registros C100 e C190 do SPED EFD-ICMS/IPI
             // https://arquivei.com.br/blog/entrega-nfce-sped-efd/
             //
             // Os dados da NFe (modelo 55) devem ser informados nos registros 0150: TABELA DE CADASTRO DO PARTICIPANTE
             //                                                                0190: IDENTIFICAÇÃO DAS UNIDADES DE MEDIDA
             //                                                                0200: TABELA DE IDENTIFICAÇÃO DO ITEM (PRODUTO E SERVIÇOS)
             //                                                                0400: TABELA DE NATUREZA DA OPERAÇÃO/PRESTAÇÃO
             //                                                                0990: ENCERRAMENTO DO BLOCO 0.    (criado automaticamente pelo acbr)

              // carrega o xml
              if ATCadMes.FieldByName('chavedanfe').AsString = '' then  // NFCe
                begin
                  cNumNota := ATCadMes.FieldByName('notafisc').AsString;
                  cXML := cDrive+':\datanet\XmlNFCeNormal\NF'+cNumNota+'.xml';
                end
    //          else if (Copy(ATCadMes.FieldByName('chavedanfe').AsString,21,2) = '65') then  // NFCe
              else if (Copy(ATCadMes.FieldByName('chavedanfe').AsString,21,2) = '65') then  // NFCe
                begin
                  if CB_XmlNormal_UsarChave.Checked then
                    begin
                      cNumNota := ATCadMes.FieldByName('chavedanfe').AsString;
                      cXML := cDrive+':\datanet\XmlNFCeNormal\'+cNumNota+'.xml';
                    end
                  else
                    begin
                      cNumNota := ATCadMes.FieldByName('notafisc').AsString;

                      if Copy(ATCadMes.FieldByName('chavedanfe').AsString,23,3) = '002' then     // serie
                        cNumNota := ATCadMes.FieldByName('notafisc').AsString + '-002'
                      else if Copy(ATCadMes.FieldByName('chavedanfe').AsString,23,3) = '003' then     // serie
                        cNumNota := ATCadMes.FieldByName('notafisc').AsString + '-003'
                      else if Copy(ATCadMes.FieldByName('chavedanfe').AsString,23,3) = '004' then     // serie
                        cNumNota := ATCadMes.FieldByName('notafisc').AsString + '-004'
                      else if Copy(ATCadMes.FieldByName('chavedanfe').AsString,23,3) = '005' then     // serie
                        cNumNota := ATCadMes.FieldByName('notafisc').AsString + '-005'
                      else if Copy(ATCadMes.FieldByName('chavedanfe').AsString,23,3) = '006' then     // serie
                        cNumNota := ATCadMes.FieldByName('notafisc').AsString + '-006';

                      cXML := cDrive+':\datanet\XmlNFCeNormal\nf'+cNumNota+'.xml';
                    end;
                end
              else if (Copy(ATCadMes.FieldByName('chavedanfe').AsString,21,2) = '55') then                                                                    // NFe
                begin
                  if CB_Datanet_Xml_UsarChave.Checked then
                    begin
                      cNumNota := ATCadMes.FieldByName('chavedanfe').AsString;
                      cXML := cDrive+':\datanet\Xml\'+cNumNota+'.xml';
                    end
                  else
                    begin
                      cNumNota := Copy(ATCadMes.FieldByName('notafisc').AsString,4,6);
                      cXML := cDrive+':\datanet\Xml\nf'+cNumNota+'.xml';
                    end;
                end;

              if not FileExists(cXML) then
                begin
                  memoError.Lines.Add('xml NFCe Inexistente: '+cXML);
                  ATCadMes.Next;
                  Continue ;    // o mesmo que llop
                  //ShowMessage('xml de saida inexistente: '+cXML);
                end;

              // memoError.Lines.Add(cXML);
              //cXML := 'C:\datanet\XmlEntrada\26260830061628000168550010003416471501976890.xml';

              ACBrNFe1.NotasFiscais.Clear;
              ACBrNFe1.NotasFiscais.LoadFromFile(cXML);     // OBS. se for ler o xml do banco usar loadfromstring

              ATCadCli.SetOrder(1);       // cnpj
              ATCadCli.Seek(ATCadMes.FieldByName('codcli').AsString);

              if (ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.modelo <> 65) and   // NFCe(65) so gerar registro C100 e C190
                 (ATCadMes.FieldByName('codcli').AsString = ATCadCli.FieldByName('codcli').AsString) and
                 ((ATCadMes.FieldByName('EMISSAONF').AsDateTime >= DtInicial.Date) and
                  (ATCadMes.FieldByName('EMISSAONF').AsDateTime <= DtFinal.Date)) then
                begin
                  if (Pos(ATCadCli.FieldByName('cgccli').AsString,cCodCliJaProcessados) = 0) and
                     (Pos(ATCadCli.FieldByName('cpfcli').AsString,cCodCliJaProcessados) = 0) then
                    begin
                      with Registro0150New do    // 0150: TABELA DE CADASTRO DO PARTICIPANTE
                        begin
                          if (ATCadCli.FieldByName('cgccli').AsString <> '') then
                            begin
                              COD_PART  := ATCadCli.FieldByName('cgccli').AsString;
                              CNPJ      := ATCadCli.FieldByName('cgccli').AsString;
                              cCodCliJaProcessados := cCodCliJaProcessados + ATCadCli.FieldByName('cgccli').AsString+',';
                            end
                          else if (ATCadCli.FieldByName('cpfcli').AsString <> '') then
                            begin
                              COD_PART  := ATCadCli.FieldByName('cpfcli').AsString;
                              CPF       := ATCadCli.FieldByName('cpfcli').AsString;
                              cCodCliJaProcessados := cCodCliJaProcessados + ATCadCli.FieldByName('cpfcli').AsString+',';
                            end;

                          NOME      := ATCadCli.FieldByName('RAZSOCCLI').AsString;
                          COD_PAIS  := '1058';

                          IE        := '';
                          COD_MUN   := RetornaMunic(ATCadCli.FieldByName('estcli').AsString);
                          SUFRAMA   := '';
                          ENDERECO  := ATCadCli.FieldByName('endcli').AsString;
                          NUM       := '';
                          COMPL     := '';
                          BAIRRO    := '';
                        end;
                    end;
                end;

              // gera registro c
              with ACBrSPEDFiscal1.Bloco_C do
              begin
                with RegistroC001New do
                begin
                  //if (not CheckBoxInventario.Checked) then
                    IND_MOV := imComDados;
                  //else
                  //  IND_MOV := imSemDados;
                  //

                    begin
                      ATCadCli.SetOrder(1);       // codcli
                      ATCadCli.Seek(ATCadMes.FieldByName('codcli').AsString);

                      // Atencao.
                      // Os dados da NFCe devem ser informados nos registros C100 e C190 do SPED EFD-ICMS/IPI
                      // https://arquivei.com.br/blog/entrega-nfce-sped-efd/
                      //
                      // Os dados da NFe e NFCe (modelo 55 e 65) devem ser informados nos registros abaixo.
                      //
                      // C100: NOTA FISCAL (CÓDIGO 01), NOTA FISCAL AVULSA (CÓDIGO 1B),
                      //       NOTA FISCAL DE PRODUTOR (CÓDIGO 04), NF-e (CÓDIGO 55) e NFC-e (CÓDIGO 65).
                      // C190: REGISTRO ANALÍTICO DO DOCUMENTO (CÓDIGO 01, 1B, 04, 55 e 65)
                      //
                      if (ATCadMes.FieldByName('codcli').AsString = ATCadCli.FieldByName('codcli').AsString) and
                         ((ATCadMes.FieldByName('EMISSAONF').AsDateTime >= DtInicial.Date) and
                          (ATCadMes.FieldByName('EMISSAONF').AsDateTime <= DtFinal.Date)) then
                        begin
                          // REGISTRO C190: REGISTRO ANALÍTICO DO DOCUMENTO (CÓDIGO 01, 1B, 04, 55 e 65)
                          nValDoc     := 0.00;
                          nValBasIcms := 0.00;
                          nValIcms    := 0.00;
                          nValRedBc   := 0.00;

                          CDS_Reg190.EmptyDataSet;
                          CDS_Reg190.IndexFieldNames  := 'CST_ICMS;CFOP;ALIQ_ICMS';

                          for x := 0 to ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Count-1  do
                            begin
                              cOrig := OrigToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.orig);
                              cCST  := CSTICMSToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.CST);
                              cCFOP := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP;
                              cAliq := FloatToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS);
                              nValDoc := nValDoc +(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                                  ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                                  ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                                  ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                                  ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                                  ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                              if (ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.modelo <> 65) then
                                begin
                                  CDS_RegE200.Locate('UF',VarArrayOf([ACBrNFe1.NotasFiscais.Items[0].NFe.Dest.EnderDest.UF]),[]);
                                  if (CDS_RegE200.FieldByName('UF').AsString <> ACBrNFe1.NotasFiscais.Items[0].NFe.Dest.EnderDest.UF) then
                                    begin
                                      CDS_RegE200.Append;
                                      CDS_RegE200.FieldByName('UF' ).AsString := ACBrNFe1.NotasFiscais.Items[0].NFe.Dest.EnderDest.UF;
                                      CDS_RegE200.FieldByName('VALOR_ST_SAIDA' ).AsFloat := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
                                      CDS_RegE200.Post;
                                    end
                                  else
                                    begin
                                      CDS_RegE200.Edit;
                                      CDS_RegE200.FieldByName('VALOR_ST_SAIDA' ).AsFloat := CDS_RegE200.FieldByName('VALOR_ST_SAIDA' ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
                                      CDS_RegE200.Post;
                                    end;
                                end;

                              // saida
                              CDS_Reg190.Locate('CST_ICMS;CFOP;ALIQ_ICMS',VarArrayOf([cOrig+cCST,cCFOP,cAliq]),[]);
                              if (CDS_Reg190.FieldByName('CST_ICMS').AsString  <> cOrig+cCST) or
                                 (CDS_Reg190.FieldByName('CFOP').AsString      <> cCFOP) or
                                 (CDS_Reg190.FieldByName('ALIQ_ICMS').AsString <> cAliq) then
                                begin
                                  CDS_Reg190.Append;
                                  CDS_Reg190.FieldByName('CST_ICMS' ).AsString := cOrig+cCST;
                                  CDS_Reg190.FieldByName('CFOP'     ).AsString := cCFOP;
                                  CDS_Reg190.FieldByName('ALIQ_ICMS').AsString := cAliq;
                                  CDS_Reg190.FieldByName('VL_OPR'   ).AsFloat  := (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                                                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                                                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                                                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                                                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                                                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                                  CDS_Reg190.FieldByName('VL_BC_ICMS').AsFloat  :=  ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                                  CDS_Reg190.FieldByName('VL_ICMS'   ).AsFloat  :=  ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;

                                  if (Pos(cCST,'00,20,70,90') > 0) then
                                    begin
                                      nValBasIcms := nValBasIcms + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                                      nValIcms    := nValIcms    + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                                      if (Pos(cCST,'20,70') > 0) then
                                        begin
                                          vValRed := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd  / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pRedBC;
                                          vValRed := (vValRed / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS);
                                          CDS_Reg190.FieldByName('VL_RED_BC').AsFloat := vValRed;
                                        end;
                                    end;

                                  if (Pos(cCST,'10,30,70') > 0) and (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST > 0) then
                                    begin
                                      CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST;
                                      CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
                                    end;

                                  CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.IPI.vIPI;
                                  CDS_Reg190.FieldByName('COD_OBS'      ).AsString := '';
                                  CDS_Reg190.Post;
                                end
                              else
                                begin
                                  CDS_Reg190.Edit;
                                  CDS_Reg190.FieldByName('VL_OPR').AsFloat  := CDS_Reg190.FieldByName('VL_OPR'       ).AsFloat +
                                                                                (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                                                                 ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                                                                 ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                                                                 ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                                                                 ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                                                                 ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                                  CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat  := CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                                  CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat  := CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;

                                  if (Pos(cCST,'00,20,70,90') > 0) then       // gera crédito
                                    begin
                                      nValBasIcms := nValBasIcms + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                                      nValIcms    := nValIcms    + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                                      if (Pos(cCST,'20,70') > 0) then
                                        begin
                                          vValRed := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd  / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pRedBC;
                                          vValRed := (vValRed / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS);
                                          CDS_Reg190.FieldByName('VL_RED_BC').AsFloat := CDS_Reg190.FieldByName('VL_RED_BC').AsFloat + vValRed;
                                        end;
                                    end;

                                  if (Pos(cCST,'10,30,70') > 0) and (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST > 0) then
                                    begin
                                      CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat  := CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat  + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST;
                                      CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat  := CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat  + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
                                    end;

                                  CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat  := CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat +
                                     ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.IPI.vIPI;
                                  CDS_Reg190.Post;
                                end;
                            end;

                          with RegistroC100New do
                          begin
                            IND_OPER := tpSaidaPrestacao;  // (0=SAIDA, 1=ENTRADA) Baseado no registro 0150
                            //Só pra variar a emissão entre própria e de terceiros
                            if True then IND_EMIT := edEmissaoPropria
                            else IND_EMIT := edTerceiros;

                            COD_PART      := '' ;

                            if ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.modelo = 65 then   // NFCe
                              COD_PART  := ''
                            else
                              if (ATCadCli.FieldByName('cgccli').AsString <> '') then
                                COD_PART  := ATCadCli.FieldByName('cgccli').AsString
                              else if (ATCadCli.FieldByName('cpfcli').AsString <> '') then
                                COD_PART  := ATCadCli.FieldByName('cpfcli').AsString;

                            COD_MOD       := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.modelo);  // MODELO
                            COD_SIT       := sdRegular;
                            SER           := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.serie);
                            NUM_DOC       := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF);
                            CHV_NFE       := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,4,44);
                            DT_DOC        := ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.dEmi;
            //                DT_DOC        := StrToInt(Copy(ATCadMes.FieldByName('EMISSAONF').AsString,1,2)+
            //                                          Copy(ATCadMes.FieldByName('EMISSAONF').AsString,4,2)+
            //                                          Copy(ATCadMes.FieldByName('EMISSAONF').AsString,7,4));
                            DT_E_S        := 0;

                            VL_DOC        := nValDoc;     // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vNF;
                            if (Copy(CHV_NFE,21,2) = '65') then  // NFCe
                              IND_PGTO      := tpVista
                            else
                              IND_PGTO      := tpPrazo;
                            VL_DESC       := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vDesc;
                            VL_ABAT_NT    := 0;
                            VL_MERC       := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vProd;
                            IND_FRT       := tfSemCobrancaFrete;  // modFreteToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Transp.modFrete);  // ;
                            VL_SEG        := 0;
                            VL_OUT_DA     := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vOutro;

                            VL_BC_ICMS    := nValBasIcms;
                            VL_ICMS       := nValIcms;

                            nTotDebSai    := nTotDebSai + nValIcms;

                            if ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vBCST > 0 then
                              VL_BC_ICMS_ST := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vBCST;

                            if ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vST > 0 then
                              VL_ICMS_ST    := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vST;
    //
    //                        if ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vIPI > 0 then
    //                          VL_IPI        := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vIPI;

                            VL_PIS        := 0; // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vPIS;;
                            VL_COFINS     := 0; // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vCOFINS;;
                            VL_PIS_ST     := 0;
                            VL_COFINS_ST  := 0;
                          end;

                          CDS_Reg190.First;
                          while not CDS_Reg190.Eof do     // saida
                            begin
                              with RegistroC190New do
                              begin
                                CST_ICMS      := CDS_Reg190.FieldByName('CST_ICMS'     ).AsString;
                                CFOP          := CDS_Reg190.FieldByName('CFOP'         ).AsString;
                                ALIQ_ICMS     := StrToFloat(CDS_Reg190.FieldByName('ALIQ_ICMS').AsString);
                                VL_OPR        := CDS_Reg190.FieldByName('VL_OPR').AsFloat;

                                if (Pos(copy(CDS_Reg190.FieldByName('CST_ICMS').AsString,2,3),'00,20,70,90')) > 0  then
                                  begin
                                    VL_BC_ICMS    := CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat;
                                    VL_ICMS       := CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat;
                                    VL_RED_BC     := CDS_Reg190.FieldByName('VL_RED_BC'    ).AsFloat;
                                  end;

                                if (Pos(copy(CDS_Reg190.FieldByName('CST_ICMS').AsString,2,3),'10,30,70,60')) > 0  then
                                  begin
                                    VL_BC_ICMS_ST    := CDS_Reg190.FieldByName('VL_BC_ICMS_ST'   ).AsFloat;
                                    VL_ICMS_ST       := CDS_Reg190.FieldByName('VL_ICMS_ST'      ).AsFloat;
                                    // ALIQ_ICMS     := 0;     na cm funcionou com 0.
                                    nValOutCreSt  := nValOutCreSt + CDS_Reg190.FieldByName('VL_ICMS_ST'      ).AsFloat;
                                  end;

                                VL_IPI        := CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat;
                                COD_OBS       := CDS_Reg190.FieldByName('COD_OBS'      ).AsString;
                                // REGISTRO C191: INFORMAÇÕES DO FUNDO DE COMBATE À POBREZA – FCP – NA NF-e (CÓDIGO 55) E NA NFC-E (CÓDIGO 65)
              //                    with RegistroC191New do
              //                    begin
              //                      VL_FCP_OP  :=  0.34;
              //                      VL_FCP_ST  :=  0;
              //                      VL_FCP_RET := 0;
              //                    end; // Fim dos Itens;
                              end; // Fim dos Itens;
                              CDS_Reg190.Next;
                            end;
                        end;
                      // ATCadMes.Next;
                    end;

                end;
              end;
              ProgressBar1.Position := ProgressBar1.Position + 1;
              ATCadMes.Next;
            end
          else
            begin
              ProgressBar1.Position := ProgressBar1.Position + 1;
              ATCadMes.Next;
            end;
        end;

      except
        raise Exception.Create('Chave: '+ATCadMes.FieldByName('chavedanfe').AsString);
      end;

        if (CheckBoxInventario.Checked) then
          begin
            ATCadPro2.SetOrder(1);   // descpro
            ATCadPro2.filtered := False;
            if CheckBoxSoST.Checked then
              ATCadPro2.filter := '(saldestoq > 0) and (MENSPRO = '+QuotedStr('F')+')'
            else
              ATCadPro2.filter := '(saldestoq > 0) and (custocom > 0)';
            ATCadPro2.filtered := True;

            ProgressBar1.Max := ATCadPro2.Count;
            ProgressBar1.Position := 0;

            cCodProJaProcessados := '';
            ATCadPro2.First;
            while (not ATCadPro2.eof) and (ProgressBar1.Position < ProgressBar1.Max) do
              begin
                if (Pos(ATCadPro2.FieldByName('codpro').AsString,cCodProJaProcessados) = 0) then
                  begin
                    cCodProJaProcessados := cCodProJaProcessados + ATCadPro2.FieldByName('codpro').AsString+',';

                    unidade    := UpperCase(trim(ATCadPro2.FieldByName('unidpro').AsString));
                    Descricao  := unidade;

                    if (unidade = '') or (unidade = 'CX') or (Length(unidade)<2) then
                      begin
                        unidade    := 'CX';
                        Descricao  := 'CX';
                      end;

                    if not Registro0190.LocalizaRegistro(unidade) then   // 0190: IDENTIFICAÇÃO DAS UNIDADES DE MEDIDA
                    begin
                      with Registro0190New do
                      begin
                        UNID  := unidade;
                        DESCR := Descricao;
                      end;
                    end;

                    with Registro0200New do      // 0200: TABELA DE IDENTIFICAÇÃO DO ITEM (PRODUTO E SERVIÇOS)
                    begin
                      COD_ITEM    := ATCadPro2.FieldByName('codpro').AsString;
                      DESCR_ITEM  := Trim(ATCadPro2.FieldByName('descpro').AsString);

                      COD_BARRA   := ATCadPro2.FieldByName('codbarra').AsString;

                      if (Length(trim(ATCadPro2.FieldByName('unidpro').AsString))<2) then
                        UNID_INV    := 'CX'
                      else
                        UNID_INV    := ATCadPro2.FieldByName('unidpro').AsString;

                      TIPO_ITEM   := tiMercadoriaRevenda;
                      COD_NCM     := ATCadPro2.FieldByName('CLASSFISC').AsString;
                      COD_GEN     := '';   // 30-Produtos farmacêuticos
                      ALIQ_ICMS   := ATCadPro2.FieldByName('ICMNORMAL').AsFloat;
                      if (ATCadPro2.FieldByName('CEST').AsString <> '0000000') and (ATCadPro2.FieldByName('CEST').AsString <> '') then
                        CEST        := ATCadPro2.FieldByName('CEST').AsString;
                    end;
                  end;

                ProgressBar1.Position := ProgressBar1.Position + 1;
                ATCadPro2.Next;
              end;

            // Bloco H.
            with ACBrSPEDFiscal1.Bloco_H do
            begin
              with RegistroH001New do
              begin
                IND_MOV := imComDados;
                //
                with RegistroH005New do
                begin
                  DT_INV := DT_FIN; //o valor informado no campo deve ser menor ou igual ao valor no campo DT_FIN do registro 0000
                  nValInv := 0.00;
                  cCodProJaProcessados := '';
                  // FILHO
                  ATCadPro2.SetOrder(1);   // descpro
                  ATCadPro2.filtered := False;
                  if CheckBoxSoST.Checked then
                    ATCadPro2.filter := '(saldestoq > 0) and (MENSPRO = '+QuotedStr('F')+')'
                  else
                    ATCadPro2.filter := '(saldestoq > 0) and (custocom > 0)';
                  ATCadPro2.filtered := True;

                  ProgressBar1.Visible := True;
                  ProgressBar1.Max := ATCadPro2.Count;
                  ProgressBar1.Position := 0;

                  ATCadPro2.First;
                  while (not ATCadPro2.Eof) and (ProgressBar1.Position < ProgressBar1.Max) do
                  begin
                    if (Pos(ATCadPro2.FieldByName('codpro').AsString,cCodProJaProcessados) = 0) then
                      begin
                        cCodProJaProcessados := cCodProJaProcessados + ATCadPro2.FieldByName('codpro').AsString+',';
                        with RegistroH010New do
                        begin
                          COD_ITEM  := ATCadPro2.FieldByName('codpro').AsString;
                          if (Length(trim(ATCadPro2.FieldByName('unidpro').AsString))<2) then
                            UNID    := 'CX'
                          else
                            UNID    := ATCadPro2.FieldByName('unidpro').AsString;

                          QTD       := ATCadPro2.FieldByName('saldestoq').AsInteger;
                          nprecusto := ATCadPro2.FieldByName('custocom').AsFloat;
                          {
                          if (ATCadPro2.FieldByName('custo_atc').AsString = 'S') and (ATCadPro2.FieldByName('codapr').AsString <> '999') then
                            begin
                              ATCadApr.setorder(1);
                              ATCadApr.Seek(ATCadPro2.FieldByName('codatc').AsString);
                              nprecusto := RoundABNT((ATCadPro2.FieldByName('custocom').AsFloat / ATCadApr.FieldByName('qtde').AsInteger),2);
                            end
                          else if (ATCadPro2.FieldByName('custo_atc').AsString = 'S') and (ATCadPro2.FieldByName('codapr').AsString = '999') then
                            begin
                              ATCadApr.setorder(1);
                              ATCadApr.Seek(ATCadPro2.FieldByName('codatc').AsString);
                              nprecusto := ATCadPro2.FieldByName('custocom').AsFloat;
                            end
                          else if (ATCadPro2.FieldByName('custo_atc').AsString = 'N') and (ATCadPro2.FieldByName('codapr').AsString = '999') then
                            begin
                              nprecusto := ATCadPro2.FieldByName('custocom').AsFloat;
                            end
                          else if (ATCadPro2.FieldByName('custo_atc').AsString = 'N') and (ATCadPro2.FieldByName('codapr').AsString <> '999') then
                            begin
                              nprecusto := ATCadPro2.FieldByName('custocom').AsFloat;
                            end
                          else
                            begin
                              if ATCadPro2.FieldByName('custocom').AsFloat <= 0 then
                                nprecusto := ATCadPro2.FieldByName('prevenda').AsFloat / 2
                              else
                                nprecusto := ATCadPro2.FieldByName('custocom').AsFloat;
                            end;
                          }
                          VL_UNIT   := nprecusto;
                          VL_ITEM   := nprecusto * QTD;
                          nValInv := nValInv + VL_ITEM;

                          IND_PROP  := piInformante;
                          COD_PART  := '';
                          TXT_COMPL := '';
                          COD_CTA   := '1';

              //            with RegistroH020New do
              //            begin
              //              CST_ICMS := '010';
              //              BC_ICMS  := 1;
              //              VL_ICMS  := 2;
              //            end;

                        end;
                      end;
                    ProgressBar1.Position := ProgressBar1.Position + 1;
                    ATCadPro2.Next;
                  end;
                  ProgressBar1.Position := 0;
                  VL_INV := nValInv;
                  //ShowMessage('fim do inventario H010');

                end;
              end;
            end;

          end;

        ProgressBar1.Position := 0;
        // para as notas de devoluco. ex: chave da nota referenciada
//      with Registro0450New do
//      begin
//        COD_INF := '000001';
//        TXT     := 'INFORMAÇÃO COMPLEMENTAR DO DOCUMENTO FISCAL';
//      end;

      // entradas

      ATCadEnt.filtered := False;
      ATCadEnt.filter := '((TIPOEMI = "F") or (TIPOEMI = "C")) and (obs = "                                                            ")';
      ATCadEnt.filtered := True;

      //ChkBox_ListaXmlEntrada.Items.Clear;
      //ListarArquivos(cDrive+':\datanet\XmlEntrada', False);   // Carrega ChkBox_ListaDeArquiosEmContingencia

      ProgressBar1.Max := ChkBox_ListaXmlEntrada.Items.Count;
      ProgressBar1.Position := 0;

      if ChkBox_ListaXmlEntrada.Items.Count > 0 then
        begin
          for I := 0 to ChkBox_ListaXmlEntrada.Items.Count-1 do
            begin
              cXML := ChkBox_ListaXmlEntrada.Items[i];
              ACBrNFe1.NotasFiscais.Clear;
              if not ACBrNFe1.NotasFiscais.LoadFromFile(cXML) then    // OBS. se for ler o xml do banco usar loadfromstring
                begin
                  // Não foi possível carregar o XML
                   Clipboard.AsText := cXML;
                   ShowMessage('Erro ao carregar o xml: '+cXML);
                end
              else
                begin
                  ntotnot := 0;

                  ATCadEnt.First;
                  while (not ATCadEnt.Eof) and (ntotnot < ATCadEnt.Count) do
                    begin
                      if (ATCadEnt.FieldByName('obs').AsString = '') and
                         (ATCadEnt.FieldByName('NUMDOC').AsInteger   = ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF) then //and
                         // (ATCadEnt.FieldByName('DTEMISS').AsDateTime = ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.dEmi) then
                        begin
                          ATCadEnt.Edit;
                          ATCadEnt.FieldByName('obs').AsString := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,4,44);
                          ATCadEnt.Post;
                        end;
                      ntotnot := ntotnot + 1;
                      ATCadEnt.Next;
                    end;
                end;
              ProgressBar1.Position := ProgressBar1.Position + 1;
            end;
        end;

      ATCadEnt.filtered := False;
      ATCadEnt.filter := '(obs <> "                                                            ")';
      ATCadEnt.filtered := True;

      ProgressBar1.Visible := True;
      ProgressBar1.Max := ATCadEnt.Count;
      ProgressBar1.Position := 0;

      nCodProAux  := 0;
      nCodProAux2 := 0;
      CDS_AuxCodPro.IndexFieldNames := 'CodproDoXml';

      try

      ATCadEnt.GoTop;
      while (not ATCadEnt.Eof) and (ProgressBar1.Position < ProgressBar1.Max) do
        begin
         // Atencao.
         // Os dados da NFCe devem ser informados nos registros C100 e C190 do SPED EFD-ICMS/IPI
         // https://arquivei.com.br/blog/entrega-nfce-sped-efd/
         //
         // Os dados da NFe (modelo 55) devem ser informados nos registros 0150: TABELA DE CADASTRO DO PARTICIPANTE
         //                                                                0190: IDENTIFICAÇÃO DAS UNIDADES DE MEDIDA
         //                                                                0200: TABELA DE IDENTIFICAÇÃO DO ITEM (PRODUTO E SERVIÇOS)
         //                                                                0400: TABELA DE NATUREZA DA OPERAÇÃO/PRESTAÇÃO
         //                                                                0990: ENCERRAMENTO DO BLOCO 0.    (criado automaticamente pelo acbr)

          // carrega o xml
          cXML := ATCadEnt.FieldByName('NUMDOC').AsString;
          if (Copy(ATCadEnt.FieldByName('obs').AsString,21,2) = '55') then                                                                    // NFe
            begin
              cNumNota := ATCadEnt.FieldByName('obs').AsString;
              cXML := cDrive+':\datanet\XmlEntrada\'+cNumNota+'.xml';
            end;

          if not FileExists(cXML) then
            ShowMessage('Xml de entrada inexistente: '+cXML);

          ACBrNFe1.NotasFiscais.Clear;
          ACBrNFe1.NotasFiscais.LoadFromFile(cXML);     // OBS. se for ler o xml do banco usar loadfromstring

          cCodEmi  := '';
          cCNPJ    := '';
          cCNPJ2   := '';

          if (ATCadEnt.FieldByName('tipoemi').AsString = 'C') then
            begin
              ATCadCli.SetOrder(4);       // cgccli
              ATCadCli.Seek(ACBrNFe1.NotasFiscais.Items[0].NFe.Dest.CNPJCPF);   // devido devolucao emitida pela cm

              cCodEmi  := ATCadCli.FieldByName('codcli').AsString;
              cCNPJ    := ATCadCli.FieldByName('cgccli').AsString;
              cCNPJ2   := ATCadCli.FieldByName('cgccli').AsString;
              cRazao   := ATCadCli.FieldByName('RAZSOCCLI').AsString;
              cUF      := ATCadCli.FieldByName('ESTCLI').AsString;
              cEnder   := ATCadCli.FieldByName('endcli').AsString;
            end
          else
            begin
              ATCadFor.SetOrder(5);       // cgcfor
              ATCadFor.Seek(ACBrNFe1.NotasFiscais.Items[0].NFe.Emit.CNPJCPF);

              cCodEmi  := ATCadFor.FieldByName('codfor').AsString;
              cCNPJ    := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,10,14); // ATCadFor.FieldByName('cgcfor').AsString;
              cCNPJ2   := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,10,14); // ATCadFor.FieldByName('cgcfor').AsString;
              cRazao   := ATCadFor.FieldByName('RAZSOCFOR').AsString;
              cUF      := ATCadFor.FieldByName('ESTFOR').AsString;
              cEnder   := ATCadFor.FieldByName('endfor').AsString;
            end;

          // if (ATCadEnt.FieldByName('codemi').AsString = cCodEmi) and
          if ((ATCadEnt.FieldByName('DTMOV').AsDateTime >= DtInicial.Date) and
              (ATCadEnt.FieldByName('DTMOV').AsDateTime <= DtFinal.Date)) then
            begin
              if (Pos(cCNPJ,cCodCliJaProcessados) = 0) then
                begin
                  cCodCliJaProcessados := cCodCliJaProcessados + cCNPJ+',';
                  with Registro0150New do    // 0150: TABELA DE CADASTRO DO PARTICIPANTE
                    begin
                      COD_PART  := cCNPJ;
                      CNPJ      := cCNPJ2;
                      NOME      := cRazao;
                      COD_PAIS  := '1058';

                      IE        := '';
                      COD_MUN   := RetornaMunic(cUF);
                      SUFRAMA   := '';
                      ENDERECO  := cEnder;
                      NUM       := '';
                      COMPL     := '';
                      BAIRRO    := '';
                    end;
                end;

              // registro 0190,0200,0400 das entradas
              for x := 0 to ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Count-1  do
                begin
                  // concilia o EAN do XML com o codbarra do cadastro: alguns leitores nao leem o zero inicial,
                  // entao o cadastro pode ter 12 digitos enquanto o XML traz 13 (ex.: 0042882512271 x 042882512271)
                  cEanXml := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.cEAN;
                  ATCadPro.SetOrder(14);       // codbarra
                  ATCadPro.Seek(cEanXml);
                  if (Length(cEanXml) = 13) and (cEanXml[1] = '0') and
                     (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                    begin
                      ATCadPro.Seek(Copy(cEanXml,2,12));
                      if ATCadPro.FieldByName('codbarra').AsString = Copy(cEanXml,2,12) then
                        cEanXml := Copy(cEanXml,2,12);
                    end;

                  ATCadPro.SetOrder(14);       // codbarra
                  ATCadPro.Seek(cEanXml);

                  if (cEanXml = '') or
                     (Pos('SEM GTIN',cEanXml) > 0) or
                     (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                    begin
                      // usado nos registros 0200
                      nCodProAux := nCodProAux + 1;
                      CDS_AuxCodPro.Append;
                      CDS_AuxCodPro.FieldByName('CodPro'     ).AsInteger := nCodProAux;
                      CDS_AuxCodPro.FieldByName('CodProDoXml').AsString  := ATCadEnt.FieldByName('NUMDOC').AsString+inttostr(x); // x corresponde ao item[x] do xml
                      CDS_AuxCodPro.Post;
                      cCodEan := 'PROV'+CDS_AuxCodPro.FieldByName('CodPro').AsString;

                      unidade    := UpperCase(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.uCom);
                      Descricao  := UpperCase(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.uCom);
                    end
                  else
                    begin
                      cCodEan := cEanXml;

                      // pega sempre a unidade que vende. isso devido a vera sempre transformar para unidade na entrada
                      unidade    := ATCadPro.FieldByName('unidpro').AsString;
                      Descricao  := ATCadPro.FieldByName('descpro').AsString;
                    end;

                  if (Pos(cCodEan,cCodProJaProcessados) = 0) then
                    begin
                      cCodProJaProcessados := cCodProJaProcessados + 'AAA'+cCodEan+',';

                      if (unidade = '') or (Length(unidade)<2) then
                        begin
                          unidade    := 'CX';
                          Descricao  := 'CX';
                        end;

                      if not Registro0190.LocalizaRegistro(unidade) then   // 0190: IDENTIFICAÇÃO DAS UNIDADES DE MEDIDA
                      begin
                        with Registro0190New do
                        begin
                          UNID  := unidade;
                          DESCR := Descricao;
                        end;
                      end;

                      with Registro0200New do      // 0200: TABELA DE IDENTIFICAÇÃO DO ITEM (PRODUTO E SERVIÇOS) das entradas.
                      begin
                        if (cEanXml = '') or
                           (Pos('SEM GTIN',cEanXml) > 0) or
                           (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                          begin
                            COD_ITEM    := cCodEan;
                            DESCR_ITEM  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.xProd;
                            COD_BARRA   := cCodEan;
                          end
                        else
                          begin
                            COD_ITEM    := cEanXml;
                            DESCR_ITEM  := ATCadPro.FieldByName('descpro').AsString;
                            COD_BARRA   := cEanXml;
                          end;
                        UNID_INV    := unidade;
                        TIPO_ITEM   := tiMercadoriaRevenda;
                        COD_NCM     := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.NCM;
                        COD_GEN     := '';   // 30-Produtos farmacêuticos
                        ALIQ_ICMS   := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS;


                        if (cEanXml <> '') and
                           (Pos('SEM GTIN',cEanXml) = 0) then
                          begin
                            ATCadPro.SetOrder(14);       // codbarra
                            ATCadPro.Seek(cEanXml);

                            CEST        := ATCadPro.FieldByName('CEST').AsString;
                          end;
                      end;


                      cCST := CSTICMSToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.CST);

                      if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '5' then
                        begin
                          if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                 (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                 ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                              or

                                ( (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                 (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                              or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                            begin
                              cCFOP := '1102';        // Gera crédito
                              cCST  := '00';
                            end
                          else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                            begin
                              cCFOP := '1102';        // Pago antecipado
                              cCST  := '40';
                            end
                          else
                            begin
                              cCFOP := '1403';        // Pago antecipado
                              cCST  := '60';
                            end;

                          if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,555') > 0) then
                            begin
                              cCFOP := '1555';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,910') > 0) then
                            begin
                              cCFOP := '1910';

                              if (Pos(cEanXml,'SEM GTIN') > 0 ) then
                                cCST  := '40'
                              else if cCST = '10' then
                                cCST  := '40';

                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,551') > 0) then
                            begin
                              cCFOP := '1551';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,556') > 0) then
                            begin
                              cCFOP := '1556';
                              cCST  := '40';
                            end;
                        end
                      else if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '6' then
                        begin
                          if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                 (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                 ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                              or

                                ( (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                 (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                              or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                          //if (Pos(Copy(ATCadPro.FieldByName('SITTRIB01').AsString,2,2),'00,20,70,90') > 0) then
                            begin
                              cCFOP := '2102';        // Gera crédito
                              cCST  := '00';
                            end
                          else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                            begin
                              cCFOP := '1102';        // Pago antecipado
                              cCST  := '40';
                            end
                          else
                            begin
                              cCFOP := '2403';        // Pago antecipado
                              cCST  := '60';
                            end;

                          if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,555') > 0) then
                            begin
                              cCFOP := '2555';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,910') > 0) then
                            begin
                              cCFOP := '2910';

                              if (Pos(cEanXml,'SEM GTIN') > 0 ) then
                                cCST  := '40'
                              else if cCST = '10' then
                                cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,551') > 0) then
                            begin
                              cCFOP := '2551';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,556') > 0) then
                            begin
                              cCFOP := '2556';
                              cCST  := '40';
                            end;

                        end
                      else if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '7' then
                        begin
                          if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                 (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                 ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                              or

                                ( (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                 (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                              or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                          //if (Pos(Copy(ATCadPro.FieldByName('SITTRIB01').AsString,2,2),'00,20,70,90') > 0) then
                            begin
                              cCFOP := '3102';        // Gera crédito
                              cCST  := '00';
                            end
                          else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                            begin
                              cCFOP := '1102';        // Pago antecipado
                              cCST  := '40';
                            end
                          else
                            begin
                              cCFOP := '3403';        // Pago antecipado
                              cCST  := '60';
                            end;

                        end;

                      if (Pos(cCFOP,cCfopJaProcessados) = 0) then
                        begin
                          with Registro0400New do   // 0400: TABELA DE NATUREZA DA OPERAÇÃO/PRESTAÇÃO
                          begin
                            cCfopAux := Copy(cCFOP,1,1)+'.'+Copy(cCFOP,2,3);

                            ATCadcfop.filtered := False;
                            ATCadcfop.filter := '(Pos('+QuotedStr(cCfopAux)+',CFOP) > 0)';
                            ATCadcfop.filtered := True;
                            ATCadcfop.GoTop;

                            COD_NAT   := cCFOP;
                            DESCR_NAT := Copy(ATCadcfop.FieldByName('cfop').AsString,9,999);

                            cCfopJaProcessados := cCfopJaProcessados + cCFOP+',';
                          end;
                        end;
                    end;
                end;

              with ACBrSPEDFiscal1.Bloco_C do
                begin
                  with RegistroC001New do
                  begin
                    //if (not CheckBoxInventario.Checked) then
                      IND_MOV := imComDados;
                    //else
                    //  IND_MOV := imSemDados;
                  end;

                  // REGISTRO C190: REGISTRO ANALÍTICO DO DOCUMENTO (CÓDIGO 01, 1B, 04, 55 e 65)
                  nValDoc     := 0.00;
                  nValBasIcms := 0.00;
                  nValIcms    := 0.00;

                  // notas de entrada
                  CDS_Reg190.EmptyDataSet;
                  CDS_Reg190.IndexFieldNames := 'CST_ICMS;CFOP;ALIQ_ICMS';
                  for x := 0 to ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Count-1  do
                    begin
                      // concilia o EAN do XML com o codbarra do cadastro: alguns leitores nao leem o zero inicial,
                      // entao o cadastro pode ter 12 digitos enquanto o XML traz 13 (ex.: 0042882512271 x 042882512271)
                      cEanXml := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.cEAN;
                      ATCadPro.SetOrder(14);       // codbarra
                      ATCadPro.Seek(cEanXml);
                      if (Length(cEanXml) = 13) and (cEanXml[1] = '0') and
                         (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                        begin
                          ATCadPro.Seek(Copy(cEanXml,2,12));
                          if ATCadPro.FieldByName('codbarra').AsString = Copy(cEanXml,2,12) then
                            cEanXml := Copy(cEanXml,2,12);
                        end;

                      cOrig := OrigToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.orig);
                      cCST  := CSTICMSToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.CST);

                      // pega sempre a unidade que vende. isso devido a vera sempre transformar para unidade na entrada
                      ATCadPro.SetOrder(14);       // codbarra
                      ATCadPro.Seek(cEanXml);

                      if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '5' then
                        begin
                          if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                 (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                 ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                              or

                                ( (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                 (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                              or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                          //if (Pos(Copy(ATCadPro.FieldByName('SITTRIB01').AsString,2,2),'00,20,70,90') > 0) then
                            begin
                              cCFOP := '1102';        // Gera crédito
                              cCST  := '00';
                            end
                          else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                            begin
                              cCFOP := '1102';        // Pago antecipado
                              cCST  := '40';
                            end
                          else
                            begin
                              cCFOP := '1403';        // Pago antecipado
                              cCST  := '60';
                            end;

                          if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,555') > 0) then
                            begin
                              cCFOP := '1555';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,910') > 0) then
                            begin
                              cCFOP := '1910';

                              if (Pos(cEanXml,'SEM GTIN') > 0 ) then
                                cCST  := '40'
                              else if cCST = '10' then
                                cCST  := '40';

                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,551') > 0) then
                            begin
                              cCFOP := '1551';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,556') > 0) then
                            begin
                              cCFOP := '1556';
                              cCST  := '40';
                            end;

                        end
                      else if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '6' then
                        begin
                          if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                 (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                 ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                              or

                                ( (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                 (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                              or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                          //if (Pos(Copy(ATCadPro.FieldByName('SITTRIB01').AsString,2,2),'00,20,70,90') > 0) then
                            begin
                              cCFOP := '2102';        // Gera crédito
                              cCST  := '00';
                            end
                          else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                            begin
                              cCFOP := '1102';        // Pago antecipado
                              cCST  := '40';
                            end
                          else
                            begin
                              cCFOP := '2403';        // Pago antecipado
                              cCST  := '60';
                            end;

                          if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,555') > 0) then
                            begin
                              cCFOP := '2555';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,910') > 0) then
                            begin
                              cCFOP := '2910';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,551') > 0) then
                            begin
                              cCFOP := '2551';
                              cCST  := '40';
                            end
                          else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'2,556') > 0) then
                            begin
                              cCFOP := '2556';
                              cCST  := '40';
                            end;

                        end
                      else if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '7' then
                        begin
                          if ( Pos(cEanXml,'SEM GTIN') = 0 ) and
                             (((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                              ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0))) then
                          //if (Pos(Copy(ATCadPro.FieldByName('SITTRIB01').AsString,2,2),'00,20,70,90') > 0) then
                            begin
                              cCFOP := '3102';        // Gera crédito
                              cCST  := '00';
                            end
                          else
                            begin
                              cCFOP := '3403';        // Pago antecipado
                              cCST  := '10';
                            end;

                        end;

                      cAliq := '0';

                      if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                             (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                             (Pos(cEanXml,'SEM GTIN') = 0) and
                           ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                             ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                          or

                            ( (Pos(cEanXml,'SEM GTIN') = 0) and
                           ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                             (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                             (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                          or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                        cAliq := FloatToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS);

                      nValDoc := nValDoc + (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                            ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                            ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                            ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                            ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                            ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                      if (Pos(cCFOP,'1555,1551,1556,2555,2551,2556')>0) then
                        cCST  := '40';

                      // entrada
                      CDS_Reg190.Locate('CST_ICMS;CFOP;ALIQ_ICMS',VarArrayOf([cOrig+cCST,cCFOP,cAliq]),[]);
                      if (CDS_Reg190.FieldByName('CST_ICMS').AsString  <> cOrig+cCST) or
                         (CDS_Reg190.FieldByName('CFOP').AsString      <> cCFOP) or
                         (CDS_Reg190.FieldByName('ALIQ_ICMS').AsString <> cAliq) then
                        begin
                          CDS_Reg190.Append;

                          CDS_Reg190.FieldByName('CST_ICMS'     ).AsString := cOrig+cCST;
                          CDS_Reg190.FieldByName('CFOP'         ).AsString := cCFOP;
                          CDS_Reg190.FieldByName('ALIQ_ICMS'    ).AsString := cAliq;
                          CDS_Reg190.FieldByName('VL_OPR'       ).AsFloat  := (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                          if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                 (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                 ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                              or

                                ( (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                 (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                              or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                            begin
                              CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                              CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                              nValBasIcms := nValBasIcms + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                              nValIcms    := nValIcms    + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;

                              if (Pos(Copy(ATCadPro.FieldByName('SITTRIB01').AsString,2,2),'20,70') > 0) then
                              if (Pos(cCST,'20,70') > 0) then
                                begin
                                  vValRed := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd  / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pRedBC;
                                  vValRed := (vValRed / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS);
                                  CDS_Reg190.FieldByName('VL_RED_BC').AsFloat  := vValRed;
                                end;
                            end;

                          CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.IPI.vIPI;
                          CDS_Reg190.FieldByName('COD_OBS'      ).AsString := '';
                          CDS_Reg190.Post;
                        end
                      else
                        begin
                          CDS_Reg190.Edit;
                          CDS_Reg190.FieldByName('VL_OPR'       ).AsFloat  := CDS_Reg190.FieldByName('VL_OPR'       ).AsFloat +
                                                                             (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                                                              ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                          if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                 (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                 ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                              or

                                ( (Pos(cEanXml,'SEM GTIN') = 0) and
                               ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                 (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                 (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                              or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                            begin
                              CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat  := CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                              CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat  := CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                              nValBasIcms := nValBasIcms + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                              nValIcms    := nValIcms    + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;

                              if (Pos(Copy(ATCadPro.FieldByName('SITTRIB01').AsString,2,2),'20,70') > 0) then
                              // if (Pos(cCST,'20,70') > 0) then
                                begin
                                  vValRed := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd  / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pRedBC;
                                  vValRed := (vValRed / 100 * ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS);
                                  CDS_Reg190.FieldByName('VL_RED_BC').AsFloat := CDS_Reg190.FieldByName('VL_RED_BC').AsFloat + vValRed;
                                end;
                            end;

                            // Na entrda nao precisa informar os st
//                          if (Pos(cCST,'10,30,70') > 0) then
//                            begin
//                              CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat  := CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST;
//                              CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat  := CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
//                            end;
                          CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat  := CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.IPI.vIPI;
                          CDS_Reg190.Post;
                        end;
                    end;

                  // para ser usado no geristro c100
                  nValitem := 0.00;
                  for x := 0 to ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Count-1  do
                    begin
                      // concilia o EAN do XML com o codbarra do cadastro: alguns leitores nao leem o zero inicial,
                      // entao o cadastro pode ter 12 digitos enquanto o XML traz 13 (ex.: 0042882512271 x 042882512271)
                      cEanXml := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.cEAN;
                      ATCadPro.SetOrder(14);       // codbarra
                      ATCadPro.Seek(cEanXml);
                      if (Length(cEanXml) = 13) and (cEanXml[1] = '0') and
                         (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                        begin
                          ATCadPro.Seek(Copy(cEanXml,2,12));
                          if ATCadPro.FieldByName('codbarra').AsString = Copy(cEanXml,2,12) then
                            cEanXml := Copy(cEanXml,2,12);
                        end;

                      ATCadPro.SetOrder(14);       // codbarra
                      ATCadPro.Seek(cEanXml);

                      if ATCadPro.FieldByName('codbarra').AsString = cEanXml then
                        begin
                          ATCadMov.Filtered := False;
                          ATCadMov.filter := '(NATUMOV = '+QuotedStr(cNatOper)+') and '+
                                             '(NUMDOC = '+QuotedStr(ATCadEnt.FieldByName('numdoc').AsString)+') and '+
                                             '(codpro = '+QuotedStr(ATCadPro.FieldByName('codpro').AsString)+') and '+
                                             '(codemi = '+QuotedStr(ATCadEnt.FieldByName('codemi').AsString)+')';
                          ATCadMov.Filtered := true;
                          ATCadMov.First;
                        end;

//                      if (ATCadMov.FieldByName('quantmov').AsFloat <> 0) then
//                        nValitem := nValitem +  ((ATCadMov.FieldByName('precusto2').AsFloat * ATCadMov.FieldByName('quantmov').AsFloat) +
//                                                ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST)
//                      else
                        nValitem := nValitem + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;;
                    end;

                  with RegistroC100New do
                  begin
                    IND_OPER := tpEntradaAquisicao;  // (0=SAIDA, 1=ENTRADA) Baseado no registro 0150
                    //Só pra variar a emissão entre própria e de terceiros
                    IND_EMIT := edTerceiros;

                    COD_PART      := cCNPJ;
                    COD_MOD       := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.modelo);  // MODELO
                    COD_SIT       := sdRegular;
                    SER           := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.serie);
                    NUM_DOC       := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF);
                    CHV_NFE       := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,4,44);
                    DT_DOC        := ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.dEmi;
                    DT_E_S        := ATCadEnt.FieldByName('DTMOV').AsDateTime;

                    VL_DOC        := nValDoc;     // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vNF;
;
                    IND_PGTO      := tpPrazo;
                    VL_DESC       := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vDesc;
                    VL_ABAT_NT    := 0;
                    VL_MERC       := nValitem;
                    IND_FRT       := tfSemCobrancaFrete;
                    VL_SEG        := 0;
                    VL_OUT_DA     := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vOutro;

                    VL_BC_ICMS    := nValBasIcms;
                    VL_ICMS       := nValIcms;

                    nTotCreEnt := nTotCreEnt + nValIcms;

                    if ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vIPI > 0 then
                      VL_IPI        := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vIPI;

                    VL_PIS        := 0; // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vPIS;;
                    VL_COFINS     := 0; // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vCOFINS;;
                    VL_PIS_ST     := 0;
                    VL_COFINS_ST  := 0;
                    VL_OUT_DA     := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vOutro;
                  end;

                  // REGISTRO C170: ITENS DO DOCUMENTO (CÓDIGO 01, 1B, 04 e 55).
                  // Não há obrigatoriedade, pois o Registro C170 não é gerado para Notas Fiscais Eletrônicas de emissão própria.
                  IItens := 0;
                  for x := 0 to ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Count-1  do
                    begin
                      // concilia o EAN do XML com o codbarra do cadastro: alguns leitores nao leem o zero inicial,
                      // entao o cadastro pode ter 12 digitos enquanto o XML traz 13 (ex.: 0042882512271 x 042882512271)
                      cEanXml := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.cEAN;
                      ATCadPro.SetOrder(14);       // codbarra
                      ATCadPro.Seek(cEanXml);
                      if (Length(cEanXml) = 13) and (cEanXml[1] = '0') and
                         (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                        begin
                          ATCadPro.Seek(Copy(cEanXml,2,12));
                          if ATCadPro.FieldByName('codbarra').AsString = Copy(cEanXml,2,12) then
                            cEanXml := Copy(cEanXml,2,12);
                        end;

                      cOrig := OrigToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.orig);
                      cCST  := CSTICMSToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.CST);

                      // so nas entradas
                      with RegistroC170New do       // C170: ITENS DO DOCUMENTO (CÓDIGO 01, 1B, 04 e 55).
                      begin
                        IItens := IItens + 1;

                        NUM_ITEM          := FormatFloat('000', IItens);

                        // pega sempre a unidade que vende. isso devido a vera sempre transformar para unidade na entrada
                        ATCadPro.SetOrder(14);       // codbarra
                        ATCadPro.Seek(cEanXml);

                        if (cEanXml = '') or
                           (Pos('SEM GTIN',cEanXml) > 0) or
                           (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                          begin
                            CDS_AuxCodPro.Locate('CodproDoXml',VarArrayOf([ATCadEnt.FieldByName('NUMDOC').AsString+inttostr(x)]),[]);  // x corresponde ao item[x] do xml
                            COD_ITEM := 'PROV'+CDS_AuxCodPro.FieldByName('CodPro').AsString;   // código sequencial

                            unidade       := UpperCase(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.uCom);
                          end
                        else
                          begin
                            COD_ITEM   := cEanXml;

                            unidade    := ATCadPro.FieldByName('unidpro').AsString;
                          end;

                        DESCR_COMPL   := '';
                        if (Length(trim(unidade)) < 2) then
                          begin
                            unidade    := 'CX';
                          end;

                        if not Registro0190.LocalizaRegistro(unidade) then   // 0190: IDENTIFICAÇÃO DAS UNIDADES DE MEDIDA
                        begin
                          with Registro0190New do
                          begin
                            UNID  := unidade;
                            DESCR := unidade;
                          end;
                        end;

                        QTD     := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.qCom;
                        UNID    := unidade;    //  UpperCase(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.uCom);
                        VL_ITEM := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd +
                                   ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;

                        VL_DESC           := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc;
                        IND_MOV           := mfSim;       // 0

                        if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,555 1,551 1,556 2,555 2,551 2,556') = 0) then
                          begin
                           // if devido ter EAN e não ser possível verificar na tabela sacadpro.dbf
                            if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                   (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                   ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                                or

                                  ( (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                   (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                                or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                              begin
                                VL_BC_ICMS  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                                ALIQ_ICMS   := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS;
                                VL_ICMS     := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                              end
                          end
                        else
                          begin
                            ALIQ_ICMS   := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS;
                          end;

                        if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '5' then
                          begin
                            if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                   (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                   ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                                or

                                  ( (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                   (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                                or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                              begin
                                cCFOP := '1102';        // Gera crédito
                                cCST  := '00';
                              end
                            else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                              begin
                                cCFOP := '1102';        // Pago antecipado
                                cCST  := '40';
                              end
                            else
                              begin
                                cCFOP := '1403';        // Pago antecipado
                                cCST  := '60';
                              end;

                            if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,555') > 0) then
                              begin
                                cCFOP := '1555';
                                cCST  := '40';
                              end
                            else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,910') > 0) then
                              begin
                                cCFOP := '1910';

                                if (Pos(cEanXml,'SEM GTIN') > 0 ) then
                                  cCST  := '40'
                                else if cCST = '10' then
                                  cCST  := '40';

                              end
                            else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,551') > 0) then
                              begin
                                cCFOP := '1551';
                                cCST  := '40';
                              end
                            else if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,556') > 0) then
                              begin
                                cCFOP := '1556';
                                cCST  := '40';
                              end;

                          end
                        else if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '6' then
                          begin
                            if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                   (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                   ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                                or

                                  ( (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                   (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                                or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                              begin
                                cCFOP := '2102';        // Gera crédito
                                cCST  := '00';
                              end
                            else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                              begin
                                cCFOP := '1102';        // Pago antecipado
                                cCST  := '40';
                              end
                            else
                              begin
                                cCFOP := '2403';        // Pago antecipado
                                cCST  := '10';
                              end;

                            if (ATCadEnt.FieldByName('NATOPER').AsString = '2,555') then
                              cCFOP := '2555'
                            else if (ATCadEnt.FieldByName('NATOPER').AsString = '2,551') then
                              cCFOP := '2551'
                            else if (ATCadEnt.FieldByName('NATOPER').AsString = '2,556') then
                              cCFOP := '2556';

                          end
                        else if Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP,1,1) = '7' then
                          begin
                            if   ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) ) and
                                   (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( ((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                                   ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0)) )

                                or

                                  ( (Pos(cEanXml,'SEM GTIN') = 0) and
                                 ( (    ATCadPro.FieldByName('codbarra').AsString = cEanXml) OR
                                   (Pos(ATCadPro.FieldByName('codbarra').AsString,cEanXml) > 0 ) )  and
                                   (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) )

                                or (ATCadEnt.FieldByName('numdoc').AsString = '0000412198') then
                              begin
                                cCFOP := '3102';        // Gera crédito
                                cCST  := '00';
                              end
                            else if (ATCadPro.FieldByName('codbarra').AsString <> cEanXml) then
                              begin
                                cCFOP := '1102';        // Pago antecipado
                                cCST  := '40';
                              end
                            else
                              begin
                                cCFOP := '3403';        // Pago antecipado
                                cCST  := '60';
                              end;

                          end;

                        if (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,555-1,551-1,556-2,555-2,551-2,556') = 0) then
                          CST_ICMS := cOrig+cCST
                        else
                          CST_ICMS := cOrig+'40';

                        CFOP              := cCFOP;
                        COD_NAT           := cCFOP;          // TRIM(ATCadMov.FieldByName('CFOP').AsString); //0400
                        //IND_APUR          := '';    // iaMensal;
                        CST_IPI           := '00';   // CstIpiToStr(stipiSaidaIsenta);
                        COD_ENQ           := '';
                        VL_BC_IPI         := 0;
                        ALIQ_IPI          := 0;
                        VL_IPI            := 0;
                        //CST_PIS           := '08';  // 08 - Operação Sem Incidência da Contribuição.    CstPisToStr(stpisOutrasOperacoes);
                        VL_BC_PIS         := 0;
                        ALIQ_PIS_PERC     := 0;
                        QUANT_BC_PIS      := 0;
                        ALIQ_PIS_R        := 0;
                        VL_PIS            := 0;
                        //CST_COFINS        := '08';  // 08 - Operação Sem Incidência da Contribuição.   // CstCofinsToStr(stcofinsOutrasOperacoes);
                        VL_BC_COFINS      := 0;
                        ALIQ_COFINS_PERC  := 0;
                        QUANT_BC_COFINS   := 0;
                        ALIQ_COFINS_R     := 0;
                        VL_COFINS         := 0;
                        COD_CTA           := '';
                        VL_ABAT_NT        := 0;
                      end; // Fim dos Itens;
                    end;

                  CDS_Reg190.First;
                  while not CDS_Reg190.Eof do
                    begin
                      with RegistroC190New do       // entrada
                      begin
                        CST_ICMS      := CDS_Reg190.FieldByName('CST_ICMS'     ).AsString;
                        CFOP          := CDS_Reg190.FieldByName('CFOP'         ).AsString;
                        ALIQ_ICMS     := StrToFloat(CDS_Reg190.FieldByName('ALIQ_ICMS'    ).AsString);
                        VL_OPR        := CDS_Reg190.FieldByName('VL_OPR').AsFloat;

                        if (Pos(copy(CDS_Reg190.FieldByName('CST_ICMS').AsString,2,3),'00,20,70,90')) > 0  then
                          begin
                            VL_BC_ICMS    := CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat;
                            VL_ICMS       := CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat;
                            VL_RED_BC     := CDS_Reg190.FieldByName('VL_RED_BC'    ).AsFloat;
                          end;

                        if (Pos(copy(CDS_Reg190.FieldByName('CST_ICMS').AsString,2,3),'10,30,70,60')) > 0  then
                          begin
                            ALIQ_ICMS     := 0;
                            VL_BC_ICMS_ST := CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat;
                            VL_ICMS_ST    := CDS_Reg190.FieldByName('VL_ICMS_ST').AsFloat;
                            nValOutCreSt  := nValOutCreSt + CDS_Reg190.FieldByName('VL_ICMS_ST').AsFloat;
                          end;

                        VL_RED_BC     := CDS_Reg190.FieldByName('VL_RED_BC'    ).AsFloat;
                        VL_IPI        := CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat;
                        COD_OBS       := CDS_Reg190.FieldByName('COD_OBS'      ).AsString;

                        // REGISTRO C191: INFORMAÇÕES DO FUNDO DE COMBATE À POBREZA – FCP – NA NF-e (CÓDIGO 55) E NA NFC-E (CÓDIGO 65)
      //                    with RegistroC191New do
      //                    begin
      //                      VL_FCP_OP  :=  0.34;
      //                      VL_FCP_ST  :=  0;
      //                      VL_FCP_RET := 0;
      //                    end; // Fim dos Itens;
                      end; // Fim dos Itens;
                      CDS_Reg190.Next;
                    end;
                end;
            end;
          ProgressBar1.Position := ProgressBar1.Position + 1;
          ATCadEnt.Next;
        end;
      except
        raise Exception.Create('Chave: '+ATCadEnt.FieldByName('NUMDOC').AsString);
      end;

      // bloco E001
      with ACBrSPEDFiscal1.Bloco_E do
      begin
        with RegistroE001New do
        begin
    //      if (not CheckBoxInventario.Checked) then
            IND_MOV := imComDados;
    //      else
    //        IND_MOV := imSemDados;

          with RegistroE100New do                        // E100: PERÍODO DA APURAÇÃO DO ICMS
          begin
            DT_INI := ACBrSPEDFiscal1.DT_INI;
            DT_FIN := ACBrSPEDFiscal1.DT_FIN;

            with RegistroE110New do                     // E110: APURAÇÃO DO ICMS – OPERAÇÕES PRÓPRIAS
            begin
              VL_TOT_DEBITOS            := nTotDebSai;
              VL_AJ_DEBITOS             := 0.00;
              VL_TOT_AJ_DEBITOS         := 0.00;
              VL_ESTORNOS_CRED          := 0;
              VL_TOT_CREDITOS           := nTotCreEnt;
              VL_AJ_CREDITOS            := 0;
              VL_TOT_AJ_CREDITOS        := 0;
              VL_ESTORNOS_DEB           := 0;
              VL_SLD_CREDOR_ANT         := 0;
              VL_SLD_APURADO            := 0;

              if (VL_TOT_DEBITOS - VL_TOT_CREDITOS) >= 0 then
                begin
                  VL_SLD_APURADO            := (VL_TOT_DEBITOS - VL_TOT_CREDITOS);
                  VL_SLD_CREDOR_TRANSPORTAR := 0.00;
                end
              else
                begin
                  VL_SLD_APURADO            := 0;
                  VL_SLD_CREDOR_TRANSPORTAR := Abs(VL_TOT_DEBITOS - VL_TOT_CREDITOS);
                end;

              VL_TOT_DED                := 0.00;
              if ((VL_SLD_APURADO - VL_TOT_DED) < 0) then
                VL_ICMS_RECOLHER          := 0
              else
                VL_ICMS_RECOLHER          := VL_SLD_APURADO - VL_TOT_DED;

              nValIcmsARecolhe := nValIcmsARecolhe + VL_ICMS_RECOLHER;

              DEB_ESP                   := 0;

              // with RegistroE111New do begin
              // COD_AJ_APUR    := 'RS009999';
              // DESCR_COMPL_AJ := '';
              // VL_AJ_APUR     := 1.00;
              //
              // with RegistroE112New do begin
              // NUM_DA    := '123';
              // NUM_PROC  := '123';
              // IND_PROC  := opOutros;
              // PROC      := 'DESCRIÇÃO RESUMIDA';
              // TXT_COMPL := 'COMPLEMENTO';
              // end;
              //
              // with RegistroE113New do begin
              // COD_PART := '000001';
              // COD_MOD  := '01';
              // SER      := 'SERI';
              // SUB      := '';
              // NUM_DOC  := '123456789';
              // DT_DOC   := Now;
              // COD_ITEM := '000001';
              // VL_AJ_ITEM := 0;
              // end;
              // end;

              { Rio Grande do Sul não possui as tabelas do registro E115, então este não precisa ser gerado }
              // with RegistroE115New do begin
              // COD_INF_ADIC   := 'RS000001';
              // VL_INF_ADIC    := 0;
              // DESCR_COMPL_AJ := '';
              // end;

              with RegistroE116New do
              begin
                COD_OR    := '000';                      // 000 - ICMS a recolher
                VL_OR     := nValIcmsARecolhe;
                DT_VCTO   := DtRef.Date;  // StrToDate('31/01/' + IntToStr(YearOf(DtRef.Date)));  // Now;
                COD_REC   := '0051';      // 0051-ICMS NORMAL
                NUM_PROC  := '10';
                IND_PROC  := opSefaz;
                PROC      := 'DESCRICAO DO PROCESSO';
                TXT_COMPL := '';
                cMes := Copy(DateToStr(DtRef.Date),4,2);
                MES_REF   := cMes + IntToStr(YearOf(DtRef.Date));
              end;
            end;
          end;

          { Gera um registro E200 e filhos para cada estado onde o contribuinte possui inscrição estadual }
          CDS_RegE200.First;
          while not CDS_RegE200.eof do
            begin
              with RegistroE200New do
              begin
                DT_INI := ACBrSPEDFiscal1.DT_INI;
                DT_FIN := ACBrSPEDFiscal1.DT_FIN;
                UF := CDS_RegE200.FieldByName('UF').AsString;

                with RegistroE210New do
                begin
                  IND_MOV_ST                  := mstComOperacaoST;
                  VL_SLD_CRED_ANT_ST          := 0;
                  VL_DEVOL_ST                 := 0;
                  VL_RESSARC_ST               := 0;
                  VL_OUT_CRED_ST              := 0;
                  VL_AJ_CREDITOS_ST           := 0;
                  VL_RETENCAO_ST              := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;
                  VL_DEDUCOES_ST              := 0;
                  VL_ICMS_RECOL_ST            := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;
                  VL_OUT_DEB_ST               := 0;
                  VL_SLD_CRED_ST_TRANSPORTAR  := 0;
                  VL_SLD_DEV_ANT_ST           := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;

    //              if ((VL_SLD_CRED_ANT_ST+VL_DEVOL_ST+VL_RESSARC_ST+VL_OUT_CRED_ST+VL_AJ_CREDITOS_ST+VL_DEDUCOES_ST)-(VL_RETENCAO_ST+VL_OUT_DEB_ST+VL_AJ_DEBITOS_ST)) < 0 then
    //                VL_SLD_CRED_ST_TRANSPORTAR  := abs((VL_SLD_CRED_ANT_ST+VL_DEVOL_ST+VL_RESSARC_ST+VL_OUT_CRED_ST+VL_AJ_CREDITOS_ST+VL_DEDUCOES_ST)-(VL_RETENCAO_ST+VL_OUT_DEB_ST+VL_AJ_DEBITOS_ST))
    //              else
    //                VL_SLD_CRED_ST_TRANSPORTAR  :=     (VL_SLD_CRED_ANT_ST+VL_DEVOL_ST+VL_RESSARC_ST+VL_OUT_CRED_ST+VL_AJ_CREDITOS_ST+VL_DEDUCOES_ST)-(VL_RETENCAO_ST+VL_OUT_DEB_ST+VL_AJ_DEBITOS_ST);
                  DEB_ESP_ST                  := 0;

                  //with RegistroE220New do
                  //begin
                  //  COD_AJ_APUR    := 'RS109999';
                  //  DESCR_COMPL_AJ := '';
                  //  VL_AJ_APUR     := 0.00;

                    // with RegistroE230New do begin
                    // NUM_DA    := '123';
                    // NUM_PROC  := '123';
                    // IND_PROC  := opOutros;
                    // PROC      := 'DESCRIÇÃO RESUMIDA';
                    // TXT_COMPL := 'COMPLEMENTO';
                    // end;
                    //
                    // with RegistroE240New do begin
                    // COD_PART   := '000001';
                    // COD_MOD    := '01';
                    // SER        := 'SERI';
                    // SUB        := '';
                    // NUM_DOC    := '123456789';
                    // DT_DOC     := Now;
                    // COD_ITEM   := '000001';
                    // VL_AJ_ITEM := 0;
                    // end;
                  // end;

                  with RegistroE250New do
                  begin
                    COD_OR    := '001';
                    VL_OR     := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;
                    DT_VCTO   := Now;
                    if CDS_RegE200.FieldByName('UF').AsString = 'PE' then
                      COD_REC   := '0116'   // VER TABELA NO PROPRIO VALIDADOR. CLICANDO NO ERRO
                    else if CDS_RegE200.FieldByName('UF').AsString = 'BA' then
                      COD_REC   := '100099'   // VER TABELA NO PROPRIO VALIDADOR. CLICANDO NO ERRO
                    else if CDS_RegE200.FieldByName('UF').AsString = 'AL' then
                      COD_REC   := '13501'   // VER TABELA NO PROPRIO VALIDADOR. CLICANDO NO ERRO
                    else if CDS_RegE200.FieldByName('UF').AsString = 'PB' then
                      COD_REC   := '1107';   // VER TABELA NO PROPRIO VALIDADOR. CLICANDO NO ERRO

                    // NUM_PROC  := '';
                    // IND_PROC  := '';    // opOutros;
                    // PROC      := '';
                    // TXT_COMPL := '';
                    cMes := Copy(DateToStr(DtRef.Date),4,2);
                    MES_REF   := cMes + IntToStr(YearOf(DtRef.Date));
                  end;
                end;
                CDS_RegE200.Next;
              end;
            end;

          //Só deve gerar o bloco E em caso de atividades Industriais
//          if ACBrSPEDFiscal1.Bloco_0.Registro0000.IND_ATIV = atIndustrial then
//          begin
//            with RegistroE500New do
//            begin
//              IND_APUR := iaMensal;
//              DT_INI := ACBrSPEDFiscal1.DT_INI;
//              DT_FIN := ACBrSPEDFiscal1.DT_FIN;
//
//              with RegistroE510New do
//              begin
//                CFOP        := '5120';
//                CST_IPI     := '50';
//                VL_CONT_IPI := 0;
//                VL_BC_IPI   := 0;
//                VL_IPI      := 0;
//              end;
//
//              with RegistroE520New do
//              begin
//                VL_SD_ANT_IPI := 0;
//                VL_DEB_IPI    := 0;
//                VL_CRED_IPI   := 0;
//                VL_OD_IPI     := 10.00;
//                VL_OC_IPI     := 0;
//                VL_SC_IPI     := 0;
//                VL_SD_IPI     := 10.00;
//
//                with RegistroE530New do
//                begin
//                  IND_AJ    := ajDebito;
//                  VL_AJ     := 10;
//                  COD_AJ    := '001';
//                  IND_DOC   := odOutros;
//                  NUM_DOC   := '123';
//                  DESCR_AJ  := 'DESCRIÇÃO DETALHADA';
//                end;
//              end;
//              { fim registro E500 }
//            end;
//          end;
        end;
      end;

      with ACBrSPEDFiscal1.Bloco_1 do
      begin
        with Registro1001New do
        begin
          IND_MOV := imComDados;

          with Registro1010New do
          begin
            IND_EXP   := 'N'; // Reg. 1100 - Ocorreu averbação (conclusão) de exportação no período:
            IND_CCRF  := 'N'; // Reg. 1200 – Existem informações acerca de créditos de ICMS a serem controlados, definidos pela Sefaz:
            IND_COMB  := 'N'; // Reg. 1300 – É comercio varejista de combustíveis:
            IND_USINA := 'N'; // Reg. 1390 – Usinas de açúcar e/álcool – O estabelecimento é produtor de açúcar e/ou álcool carburante:
            IND_VA    := 'N'; // Reg. 1400 – Existem informações a serem prestadas neste registro e o registro é obrigatório em sua Unidade da Federação:
            IND_EE    := 'N'; // Reg. 1500 - A empresa é distribuidora de energia e ocorreu fornecimento de energia elétrica para consumidores de outra UF:
            IND_CART  := 'N'; // Reg. 1600 - Realizou vendas com Cartão de Crédito ou de débito:
            IND_FORM  := 'N'; // Reg. 1700 - É obrigatório em sua unidade da federação o controle de utilização de documentos  fiscais em papel:
            IND_AER   := 'N'; // Reg. 1800 – A empresa prestou serviços de transporte aéreo de cargas e de passageiros:
            IND_GIAF1 := 'N'; // ifthen(cbEstado.Text = 'PE', 'S', 'N');
            IND_GIAF3 := 'N'; // ifthen(cbEstado.Text = 'PE', 'S', 'N');
            IND_GIAF4 := 'N';
            IND_REST_RESSARC_COMPL_ICMS := 'N'; // Reg. 1250 – Possui informações consolidadas de saldos de restituição, ressarcimento e complementação do ICMS?
          end;


        end;
      end;

    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_0;
    LoadToMemo;
  end;
end;

procedure TFrmSPEDFiscal.btnB_9Click(Sender: TObject);
begin
  btnB_9.Enabled := False;
  ACBrSPEDFiscal1.WriteBloco_9;
  LoadToMemo;

  // Habilita os botões
  btnB_0.Enabled := True;
  btnB_1.Enabled := True;
  btnB_B.Enabled := True;
  btnB_C.Enabled := True;
  btnB_D.Enabled := True;
  btnB_E.Enabled := True;
  btnB_G.Enabled := True;
  btnB_H.Enabled := True;
  btnB_K.Enabled := True;

  cbConcomitante.Enabled := True;
end;

procedure TFrmSPEDFiscal.btnB_BClick(Sender: TObject);
begin
  // Alimenta o componente com informações para gerar todos os registros do
  // Bloco C.
  btnB_B.Enabled := False;
  btnB_C.Enabled := True;

//  with ACBrSPEDFiscal1.Bloco_B do
//  begin
//    with RegistroB001New do
//    begin
//      IND_MOV := imComDados;
//      with RegistroB020New do
//      begin
//        IND_OPER           := tpEntradaAquisicao;
//        IND_EMIT           := edTerceiros;
//        COD_PART           := '1';
//        COD_MOD            := '8';
//        COD_SIT            := sdRegular;
//        SER                := '1';
//        NUM_DOC            := '123456';
//        CHV_NFE            := '';
//        VL_CONT            := 50.00;
//        VL_ISS             := 2.5;
//        with RegistroB025New do
//        begin
//          COD_SERV := '7.12';
//          ALIQ_ISS := 5;
//          VL_ISS_P := 2.5;
//        end;
//      end;
//    end;
//  end;
//  if cbConcomitante.Checked then
//  begin
//    ACBrSPEDFiscal1.WriteBloco_B;
//    LoadToMemo;
//  end;
end;

procedure TFrmSPEDFiscal.btnTXTClick(Sender: TObject);
begin
  btnTXT.Enabled := False;

  ACBrSPEDFiscal1.LinhasBuffer := StrToIntDef(edBufLinhas.Text, 0);

  // Limpa a lista de erros.
  memoError.Lines.Clear;
  // Informa o pata onde será salvo o arquivo TXT.
  // ACBrSpedFiscal1.Path := '.\Arquivo Sped TXT\';

  // Método que gera o arquivo TXT.
  ACBrSPEDFiscal1.SaveFileTXT;

  // Carrega o arquivo TXT no memo.
  LoadToMemo;

  // Habilita os botões
  btnB_0.Enabled := True;
  btnTXT.Enabled := True;
  cbConcomitante.Enabled := True;
end;

procedure TFrmSPEDFiscal.btVerifXMLClick(Sender: TObject);
var
  cXML: string;
  i,ntotnot: Integer;
  lNotasSemXML: Boolean;
begin
  ATCadMes.filtered := False;
  ATCadMes.filter := '(FLAGNF = "F") and '+
                     '(flagcan <> "S") and '+
                     '(NATOPE > 4) and '+
                     '(Pos(" ",notafisc) = 0)';
                    // and ';
                    //  '(Pos(" ",chavedanfe) = 0) and '+
                    //  '(numprotoc <> "               ")';
  ATCadMes.filtered := True;

  ProgressBar1.Visible := True;
  ProgressBar1.Max := ATCadMes.Count;
  ProgressBar1.Position := 0;

  memoError.Clear;

  ATCadMes.SetOrder(1);
  ATCadMes.GoTop;
  while not ATCadMes.Eof do
    begin
      ProgressBar1.Position := ProgressBar1.Position + 1;
      if ( (ATCadMes.FieldByName('chavedanfe').AsString = '') or
           (Copy(ATCadMes.FieldByName('numprotoc').AsString,1,1) = ' ')) then  //  testar se o estPropInformanteTerceiros TC_OP_CHARACTER é ' '
        begin
          if (ATCadMes.FieldByName('CONTINGENC').AsString = '') then        // NFCe
            begin
             cXML := cdrive+':\datanet\XmlNFCeNormal\NF'+ATCadMes.FieldByName('notafisc').AsString+'.xml';
             if (not FileExists(cXML)) then
                memoError.Lines.Add('NFCe sem XML: '+ATCadMes.FieldByName('notafisc').AsString+
                                    ' - Chave: '+ATCadMes.FieldByName('chavedanfe').AsString+
                                    ' - Protocolo: '+ATCadMes.FieldByName('numprotoc').AsString)
             else
               begin
                 // pegar o protocolo e a chave no xml
                  ACBrNFe1.NotasFiscais.Clear;
                  if not ACBrNFe1.NotasFiscais.LoadFromFile(cXML) then    // OBS. se for ler o xml do banco usar loadfromstring
                    memoError.Lines.Add('Erro ao carregar '+cXML)
                  else
                    begin
                      ATCadMes.Edit;
                      ATCadMes.FieldByName('chavedanfe').AsString := ACBrNFe1.NotasFiscais.Items[0].NFe.procNFe.chNFe;
                      ATCadMes.FieldByName('numprotoc').AsString := ACBrNFe1.NotasFiscais.Items[0].NFe.procNFe.nProt + ' ' +
                                                                    datetimetostr(ACBrNFe1.NotasFiscais.Items[0].NFe.procNFe.dhRecbto);
                      ATCadMes.Post;
                      memoError.Lines.Add('Protocolo e a chave corrigido no xml NFCe: '+ATCadMes.FieldByName('notafisc').AsString)
                    end;
                  // memoError.Lines.Add('pegar o protocolo e a chave no xml NFCe: '+ATCadMes.FieldByName('notafisc').AsString)
               end;
            end
          else         // NFe
            begin
             cXML := cdrive+':\datanet\Xml\NF'+Copy(ATCadMes.FieldByName('notafisc').AsString,4,6)+'.xml';
             if (not FileExists(cXML)) then
                memoError.Lines.Add('NFe sem XML: '+ATCadMes.FieldByName('notafisc').AsString+
                                    ' - Chave: '+ATCadMes.FieldByName('chavedanfe').AsString+
                                    ' - Protocolo: '+ATCadMes.FieldByName('numprotoc').AsString)
             else
               begin
                 // pegar o protocolo e a chave no xml
                  ACBrNFe1.NotasFiscais.Clear;
                  if not ACBrNFe1.NotasFiscais.LoadFromFile(cXML) then    // OBS. se for ler o xml do banco usar loadfromstring
                    memoError.Lines.Add('Erro ao carregar '+cXML)
                  else
                    begin
                      ATCadMes.Edit;
                      ATCadMes.FieldByName('chavedanfe').AsString := ACBrNFe1.NotasFiscais.Items[0].NFe.procNFe.chNFe;
                      ATCadMes.FieldByName('numprotoc').AsString := ACBrNFe1.NotasFiscais.Items[0].NFe.procNFe.nProt + ' ' +
                                                                    datetimetostr(ACBrNFe1.NotasFiscais.Items[0].NFe.procNFe.dhRecbto);
                      ATCadMes.Post;
                      memoError.Lines.Add('Protocolo e a chave corrigido no xml NFe: '+ATCadMes.FieldByName('notafisc').AsString)
                    end;
                  // memoError.Lines.Add('pegar o protocolo e a chave no xml NFCe: '+ATCadMes.FieldByName('notafisc').AsString)
               end;
            end
        end;

      ATCadMes.Next;
    end;

  ProgressBar1.Position := 0;

  // verifica se todos os xml de entrada estao na pasta
  ATCadEnt.filtered := False;
  ATCadEnt.filter := '((TIPOEMI = "F") or (TIPOEMI = "C")) and (obs = "                                                            ")';
  ATCadEnt.filtered := True;

  ChkBox_ListaXmlEntrada.Items.Clear;
  ListarArquivos(cDrive+':\datanet\XmlEntrada', False);   // Carrega ChkBox_ListaDeArquiosEmContingencia

  ProgressBar1.Max := ChkBox_ListaXmlEntrada.Items.Count;
  ProgressBar1.Position := 0;

  try
  if ChkBox_ListaXmlEntrada.Items.Count > 0 then
    begin
      for I := 0 to ChkBox_ListaXmlEntrada.Items.Count-1 do
        begin
          cXML := ChkBox_ListaXmlEntrada.Items[i];
          ACBrNFe1.NotasFiscais.Clear;
          if not ACBrNFe1.NotasFiscais.LoadFromFile(cXML) then    // OBS. se for ler o xml do banco usar loadfromstring
            begin
              // Não foi possível carregar o XML
              Clipboard.AsText := cXML;
              // ShowMessage('Erro ao carregar o xml: '+cXML);

              memoError.Lines.Add('Erro ao carregar o xml: '+cXML)
            end
          else
            begin
              ntotnot := 0;

              ATCadEnt.First;
              while (not ATCadEnt.Eof) and (ntotnot < ATCadEnt.Count) do
                begin
                  if (ATCadEnt.FieldByName('NUMDOC').AsInteger = ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF) then //and
                     // (ATCadEnt.FieldByName('DTEMISS').AsDateTime = ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.dEmi) then
                    begin
                      if(ATCadEnt.FieldByName('obs').AsString = '') then
                        begin
                          ATCadEnt.Edit;
                          ATCadEnt.FieldByName('obs').AsString := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,4,44);
                          ATCadEnt.Post;
                        end;
                      Break;
                    end;
                  ntotnot := ntotnot + 1;
                  ATCadEnt.Next;
                end;

//              if (ATCadEnt.FieldByName('NUMDOC').AsInteger <> ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF) then //and
//                begin
//                  ShowMessage('Nota não encontrada: '+cXML);
//                end;
            end;
          ProgressBar1.Position := ProgressBar1.Position + 1;
        end;

        lNotasSemXML := False;

        ATCadEnt.filtered := False;
        ATCadEnt.filter   := '(obs = "                                                            ")';
        ATCadEnt.filtered := True;
        ATCadEnt.First;
        if not ATCadEnt.Eof then
          lNotasSemXML := True;

        ATCadEnt.filtered := False;
        ATCadEnt.filter := '((TIPOEMI = "F") or (TIPOEMI = "C")) and (obs = "                                                            ")';
        ATCadEnt.filtered := True;

        memoError.Clear;
        if lNotasSemXML then
          begin
            memoError.Lines.Add('=========================');
            memoError.Lines.Add('Notas de entrada sem XMLs');
            memoError.Lines.Add('=========================');

            ATCadEnt.First;
            while not ATCadEnt.Eof do
              begin
                memoError.Lines.Add('Nota: '+ATCadEnt.FieldByName('numdoc').AsString+' - Emissão: '+ATCadEnt.FieldByName('dtemiss').AsString);
                ATCadEnt.Next;
              end;
          end;
    end;
  except
    Clipboard.AsText := cXML;
    raise Exception.Create('Erro ao carregar o xml: '+cXML);
  end;

  if memoError.Lines.Count > 3 then
    begin
      memoError.Lines.SaveToFile(cdrive+':\datanet\NotasParaCorrigir.txt');
      ShowMessage('Arquivo gerado: '+cdrive+':\datanet\NotasParaCorrigir.txt');
      memoError.Lines.Clear;
    end;

  ProgressBar1.Position := 0;

end;

procedure TFrmSPEDFiscal.btnCancelaGeracaoClick(Sender: TObject);
var nTot:Integer;
begin
  memoError.Lines.LoadFromFile('C:\datanet\nov20\Sped Fiscal - Novembro 2020.txt');

  ATCadMes.filtered := False;
  {
  ATCadMes.filter := '(FLAGNF = "F") and '+
                     '(flagcan <> "S") and '+
                     '(NATOPE > 4) and '+
                     '(Pos(" ",chavedanfe) = 0) and '+
                     '(numprotoc <> "               ")';
  }
  ATCadMes.filter := '(FLAGNF = "F")';
  ATCadMes.filtered := True;
  ATCadMes.First;

  ProgressBar1.Max := ATCadMes.RecordCount;

  ProgressBar1.Position := 0;
  nTot := 0;
  while not ATCadMes.Eof do
    begin
      if Pos(ATCadMes.FieldByName('notafisc').AsString,memoError.Text) = 0  then
        ShowMessage('nota: '+ATCadMes.FieldByName('notafisc').AsString);

      ATCadMes.Next;
      nTot := nTot + 1;

      ProgressBar1.Position := ProgressBar1.Position + 1;
    end;

  ShowMessage('tot: '+IntToStr(nTot));
  // ACBrSPEDFiscal1.CancelaGeracao;
end;

procedure TFrmSPEDFiscal.btnErrorClick(Sender: TObject);
begin
  // Limpa a lista de erros.
  memoError.Lines.Clear;

  // Método que gera o arquivo TXT.
  ACBrSPEDFiscal1.SaveFileTXT;

  // Habilita os botões
  btnB_0.Enabled := True;
  btnB_1.Enabled := True;
  btnB_C.Enabled := True;
  btnB_D.Enabled := True;
  btnB_E.Enabled := True;
  btnB_H.Enabled := True;
  btnB_K.Enabled := True;
end;

procedure TFrmSPEDFiscal.btnB_1Click(Sender: TObject);
begin
  btnB_1.Enabled := False;
  btnB_9.Enabled := cbConcomitante.Checked;

  // Alimenta o componente com informações para gerar todos os registros do Bloco 1.
  with ACBrSPEDFiscal1.Bloco_1 do
  begin
    with Registro1001New do
    begin
      IND_MOV := imComDados;

      with Registro1010New do
      begin
        IND_EXP   := 'N'; // Reg. 1100 - Ocorreu averbação (conclusão) de exportação no período:
        IND_CCRF  := 'N'; // Reg. 1200 – Existem informações acerca de créditos de ICMS a serem controlados, definidos pela Sefaz:
        IND_COMB  := 'N'; // Reg. 1300 – É comercio varejista de combustíveis:
        IND_USINA := 'N'; // Reg. 1390 – Usinas de açúcar e/álcool – O estabelecimento é produtor de açúcar e/ou álcool carburante:
        IND_VA    := 'N'; // Reg. 1400 – Existem informações a serem prestadas neste registro e o registro é obrigatório em sua Unidade da Federação:
        IND_EE    := 'N'; // Reg. 1500 - A empresa é distribuidora de energia e ocorreu fornecimento de energia elétrica para consumidores de outra UF:
        IND_CART  := 'N'; // Reg. 1600 - Realizou vendas com Cartão de Crédito ou de débito:
        IND_FORM  := 'N'; // Reg. 1700 - É obrigatório em sua unidade da federação o controle de utilização de documentos  fiscais em papel:
        IND_AER   := 'N'; // Reg. 1800 – A empresa prestou serviços de transporte aéreo de cargas e de passageiros:
        IND_GIAF1 := 'N'; // ifthen(cbEstado.Text = 'PE', 'S', 'N');
        IND_GIAF3 := 'N'; // ifthen(cbEstado.Text = 'PE', 'S', 'N');
        IND_GIAF4 := 'N';
        IND_REST_RESSARC_COMPL_ICMS := 'N'; // Reg. 1250 – Possui informações consolidadas de saldos de restituição, ressarcimento e complementação do ICMS?
      end;

//      with Registro1960New do
//      begin
//        IND_AP := '1';
//        G1_01  := 0.15;
//        G1_02  := 5;
//        G1_03  := 0.6;
//        G1_04  := 0;
//        G1_05  := 0;
//        G1_06  := 0;
//        G1_07  := 0;
//        G1_08  := 0;
//        G1_09  := 0;
//        G1_10  := 0;
//        G1_11  := 0;
//      end;
//
//      with Registro1970New do
//      begin
//        IND_AP := '12';
//        G3_01  := 1.15;
//        G3_02  := 25;
//        G3_03  := 0.6;
//        G3_04  := 0;
//        G3_05  := 0;
//        G3_06  := 3;
//        G3_07  := 0;
//        G3_T   := 0;
//        G3_08  := 0;
//        G3_09  := 0;
//        with Registro1975new do
//        begin
//          ALIQ_IMP_BASE := 3.5;
//          G3_10         := 0.15;
//          G3_11         := 6;
//          G3_12         := 2;
//        end;
//        with Registro1975new do
//        begin
//          ALIQ_IMP_BASE := 10;
//          G3_10         := 19;
//          G3_11         := 0;
//          G3_12         := 3;
//        end;
//      end;
//      with Registro1970New do
//      begin
//        IND_AP := '10';
//        G3_01  := 25;
//        G3_02  := 125;
//        G3_03  := 3.6;
//        G3_04  := 0;
//        G3_05  := 0;
//        G3_06  := 3;
//        G3_07  := 0;
//        G3_T   := 0;
//        G3_08  := 0;
//        G3_09  := 0;
//        with Registro1975new do
//        begin
//          ALIQ_IMP_BASE := 3.5;
//          G3_10         := 125;
//          G3_11         := 25;
//          G3_12         := 3.6;
//        end;
//      end;


    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_1;
    LoadToMemo;
  end;
end;

procedure TFrmSPEDFiscal.btnB_CClick(Sender: TObject);
var
  INotas: integer;
  IItens: integer;
  NNotas: integer;
  BNotas: integer;

  cNumNota,cXML,cNumDoc,cCodEmi,unidade: string;
  x:integer;
  cOrig,cCST,cCFOP: string;
  cAliq: string;

begin
  // Alimenta o componente com informações para gerar todos os registros do
  // Bloco C.

  btnB_C.Enabled := False;
  btnB_D.Enabled := True;

  NNotas := StrToInt64Def(edNotas.Text, 1);
  BNotas := StrToInt64Def(edBufNotas.Text, 1);

  ProgressBar1.Visible := cbConcomitante.Checked;
  ProgressBar1.Max := NNotas;
  ProgressBar1.Position := 0;

  with ACBrSPEDFiscal1.Bloco_C do
  begin
    with RegistroC001New do
    begin
      //if (not CheckBoxInventario.Checked) then
        IND_MOV := imComDados;
      //else
      //  IND_MOV := imSemDados;
      //

      // While das notas
      ATCadMes.filtered := False;
      ATCadMes.filter := '(FLAGNF = "F") and '+
                         '(flagcan <> "S") and '+
                         '(NATOPE > 4) and '+
                         '(Pos(" ",chavedanfe) = 0) and '+
                         '(numprotoc <> "               ")';
      ATCadMes.filtered := True;

      ProgressBar1.Visible := True;
      ProgressBar1.Max := ATCadMes.Count;
      ProgressBar1.Position := 0;

      nTotDebSai   := 0.00;
      nTotCreEnt   := 0.00;
      nValOutCreSt := 0.00;
      nValOutCreSt := 0.00;
      nValDoc      := 0.00;

      ATCadMes.SetOrder(1);     // NOTAFISC+FLAGNF+STR(NATOPE,5,3)
      ATCadMes.GoTop;
      while (not ATCadMes.Eof) and (ProgressBar1.Position < ProgressBar1.Max) do
        begin
          ATCadCli.SetOrder(1);       // codcli
          ATCadCli.Seek(ATCadMes.FieldByName('codcli').AsString);

          // carrega o xml
          if ATCadMes.FieldByName('chavedanfe').AsString = '' then  // NFCe
            begin
              cNumNota := ATCadMes.FieldByName('notafisc').AsString;
              cXML := cDrive+':\datanet\XmlNFCeNormal\NF'+cNumNota+'.xml';
            end
          else if (Copy(ATCadMes.FieldByName('chavedanfe').AsString,21,2) = '65') then  // NFCe
            begin
              if CB_XmlNormal_UsarChave.Checked then
                begin
                  cNumNota := ATCadMes.FieldByName('chavedanfe').AsString;
                  cXML := cDrive+':\datanet\XmlNFCeNormal\'+cNumNota+'.xml';
                end
              else
                begin
                  cNumNota := ATCadMes.FieldByName('notafisc').AsString;
                  if Copy(ATCadMes.FieldByName('chavedanfe').AsString,23,3) = '002' then     // serie
                    cNumNota := ATCadMes.FieldByName('notafisc').AsString + '-002';

                  cXML := cDrive+':\datanet\XmlNFCeNormal\NF'+cNumNota+'.xml';
                end;
            end
          else                                                                     // NFe
            begin
              if CB_Datanet_Xml_UsarChave.Checked then
                begin
                  cNumNota := ATCadMes.FieldByName('chavedanfe').AsString;
                  cXML := cDrive+':\datanet\Xml\'+cNumNota+'.xml';
                end
              else
                begin
                  cNumNota := ATCadMes.FieldByName('notafisc').AsString;
                  cXML := cDrive+':\datanet\Xml\NF'+cNumNota+'.xml';
                end;
            end;

          if not FileExists(cXML) then
            ShowMessage('Arquivo inexistente: '+cXML);

          ACBrNFe1.NotasFiscais.Clear;
          ACBrNFe1.NotasFiscais.LoadFromFile(cXML);     // OBS. se for ler o xml do banco usar loadfromstring

          // Atencao.
          // Os dados da NFCe devem ser informados nos registros C100 e C190 do SPED EFD-ICMS/IPI
          // https://arquivei.com.br/blog/entrega-nfce-sped-efd/
          //
          // Os dados da NFe e NFCe (modelo 55 e 65) devem ser informados nos registros abaixo.
          //
          // C100: NOTA FISCAL (CÓDIGO 01), NOTA FISCAL AVULSA (CÓDIGO 1B),
          //       NOTA FISCAL DE PRODUTOR (CÓDIGO 04), NF-e (CÓDIGO 55) e NFC-e (CÓDIGO 65).
          // C190: REGISTRO ANALÍTICO DO DOCUMENTO (CÓDIGO 01, 1B, 04, 55 e 65)
          //
          if (ATCadMes.FieldByName('codcli').AsString = ATCadCli.FieldByName('codcli').AsString) and
             ((ATCadMes.FieldByName('EMISSAONF').AsDateTime >= DtInicial.Date) and
              (ATCadMes.FieldByName('EMISSAONF').AsDateTime <= DtFinal.Date)) then
            begin
              // REGISTRO C190: REGISTRO ANALÍTICO DO DOCUMENTO (CÓDIGO 01, 1B, 04, 55 e 65)
              nValDoc     := 0.00;
              nValBasIcms := 0.00;
              nValIcms    := 0.00;

              CDS_Reg190.EmptyDataSet;
              CDS_Reg190.IndexFieldNames  := 'CST_ICMS;CFOP;ALIQ_ICMS';

              CDS_RegE200.EmptyDataSet;
              CDS_RegE200.IndexFieldNames := 'UF';

              for x := 0 to ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Count-1  do
                begin
                  cOrig := OrigToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.orig);
                  cCST  := CSTICMSToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.CST);
                  cCFOP := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.CFOP;
                  cAliq := FloatToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.pICMS);
                  nValDoc := nValDoc +(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                      ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                  CDS_RegE200.Locate('UF',VarArrayOf([ACBrNFe1.NotasFiscais.Items[0].NFe.Dest.EnderDest.UF]),[]);
                  if (CDS_RegE200.FieldByName('UF').AsString <> ACBrNFe1.NotasFiscais.Items[0].NFe.Dest.EnderDest.UF) then
                    begin
                      CDS_RegE200.Append;
                      CDS_RegE200.FieldByName('UF' ).AsString := ACBrNFe1.NotasFiscais.Items[0].NFe.Dest.EnderDest.UF;
                      CDS_RegE200.FieldByName('VALOR_ST_SAIDA' ).AsFloat := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
                      CDS_RegE200.Post;
                    end
                  else
                    begin
                      CDS_RegE200.Edit;
                      CDS_RegE200.FieldByName('VALOR_ST_SAIDA' ).AsFloat := CDS_RegE200.FieldByName('VALOR_ST_SAIDA' ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
                      CDS_RegE200.Post;
                    end;

                  CDS_Reg190.Locate('CST_ICMS;CFOP;ALIQ_ICMS',VarArrayOf([cOrig+cCST,cCFOP,cAliq]),[]);
                  if (CDS_Reg190.FieldByName('CST_ICMS').AsString  <> cOrig+cCST) or
                     (CDS_Reg190.FieldByName('CFOP').AsString      <> cCFOP) or
                     (CDS_Reg190.FieldByName('ALIQ_ICMS').AsString <> cAliq) then
                    begin
                      CDS_Reg190.Append;
                      CDS_Reg190.FieldByName('CST_ICMS'     ).AsString := cOrig+cCST;
                      CDS_Reg190.FieldByName('CFOP'         ).AsString := cCFOP;
                      CDS_Reg190.FieldByName('ALIQ_ICMS'    ).AsString := cAliq;
                      CDS_Reg190.FieldByName('VL_OPR'       ).AsFloat  := (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                      if (Pos(cCST,'00,20,70,90') > 0) and (Pos(cCFOP,'1555,1551,1556,2555,2551,2556')=0) then
                        begin
                          CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                          CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                          nValBasIcms := nValBasIcms + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                          nValIcms    := nValIcms    + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                        end;

                      // Na entrda nao precisa informar os st
                      if (Pos(cCST,'10,30,70') > 0) and (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST > 0) then
                        begin
                          CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST;
                          CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
                        end;

                      CDS_Reg190.FieldByName('VL_RED_BC'    ).AsFloat  := 0;
                      CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat  := ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.IPI.vIPI;
                      CDS_Reg190.FieldByName('COD_OBS'      ).AsString := '';
                      CDS_Reg190.Post;
                    end
                  else
                    begin
                      CDS_Reg190.Edit;
                      CDS_Reg190.FieldByName('VL_OPR'       ).AsFloat  := CDS_Reg190.FieldByName('VL_OPR'       ).AsFloat +
                                                                         (ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vProd -
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vDesc +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vFrete +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vSeg +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Prod.vOutro +
                                                                          ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST);

                      if (Pos(cCST,'00,20,70,90') > 0) then
                        begin
                          CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat  := CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                          CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat  := CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                          nValBasIcms := nValBasIcms + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBC;
                          nValIcms    := nValIcms    + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                        end;

                        // Na entrda nao precisa informar os st
//                          if (Pos(cCST,'10,30,70') > 0) then
//                            begin
//                              CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat  := CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vBCST;
//                              CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat  := CDS_Reg190.FieldByName('VL_ICMS_ST'   ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMSST;
//                            end;
                      CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat  := CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.IPI.vIPI;
                      CDS_Reg190.Post;
                    end;
                end;

              with RegistroC100New do
              begin
                IND_OPER := tpSaidaPrestacao;  // (0=SAIDA, 1=ENTRADA) Baseado no registro 0150
                //Só pra variar a emissão entre própria e de terceiros
                if True then IND_EMIT := edEmissaoPropria
                else IND_EMIT := edTerceiros;

                COD_PART      := '' ;

                if ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.modelo = 65 then   // NFCe
                  COD_PART  := ''
                else
                  if (ATCadCli.FieldByName('cgccli').AsString <> '') then
                    COD_PART  := ATCadFor.FieldByName('cgccli').AsString
                  else if (ATCadCli.FieldByName('cpfcli').AsString <> '') then
                    COD_PART  := ATCadCli.FieldByName('cpfcli').AsString;

                COD_MOD       := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.modelo);  // MODELO
                COD_SIT       := sdRegular;
                SER           := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.serie);
                NUM_DOC       := IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF);
                CHV_NFE       := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,4,44);
                DT_DOC        := ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.dEmi;
//                DT_DOC        := StrToInt(Copy(ATCadMes.FieldByName('EMISSAONF').AsString,1,2)+
//                                          Copy(ATCadMes.FieldByName('EMISSAONF').AsString,4,2)+
//                                          Copy(ATCadMes.FieldByName('EMISSAONF').AsString,7,4));
                DT_E_S        := 0;

                VL_DOC        := nValDoc;     // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vNF;
                if (Copy(CHV_NFE,21,2) = '65') then  // NFCe
                  IND_PGTO      := tpVista
                else
                  IND_PGTO      := tpPrazo;
                VL_DESC       := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vDesc;
                VL_ABAT_NT    := 0;
                VL_MERC       := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vProd;
                IND_FRT       := tfSemCobrancaFrete;
                VL_SEG        := 0;
                VL_OUT_DA     := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vOutro;

                VL_BC_ICMS    := nValBasIcms;
                VL_ICMS       := nValIcms;

                if nValIcms > 0 then
                  begin
                    nTotDebSai := nTotDebSai + nValIcms;
                  end;

//                if ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vBCST > 0 then
//                  VL_BC_ICMS_ST := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vBCST;
//
//                if ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vST > 0 then
//                  VL_ICMS_ST    := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vST;
//
//                if ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vIPI > 0 then
//                  VL_IPI        := ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vIPI;

                VL_PIS        := 0; // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vPIS;;
                VL_COFINS     := 0; // ACBrNFe1.NotasFiscais.Items[0].NFe.Total.ICMSTot.vCOFINS;;
                VL_PIS_ST     := 0;
                VL_COFINS_ST  := 0;
              end;

              CDS_Reg190.First;
              while not CDS_Reg190.Eof do
                begin
                  with RegistroC190New do
                  begin
                    CST_ICMS      := CDS_Reg190.FieldByName('CST_ICMS'     ).AsString;
                    CFOP          := CDS_Reg190.FieldByName('CFOP'         ).AsString;
                    ALIQ_ICMS     := StrToFloat(CDS_Reg190.FieldByName('ALIQ_ICMS'    ).AsString);
                    VL_OPR        := CDS_Reg190.FieldByName('VL_OPR').AsFloat;

                    if (Pos(copy(CDS_Reg190.FieldByName('CST_ICMS').AsString,2,3),'00,20,70,90')) > 0  then
                      begin
                        VL_BC_ICMS    := CDS_Reg190.FieldByName('VL_BC_ICMS'   ).AsFloat;
                        VL_ICMS       := CDS_Reg190.FieldByName('VL_ICMS'      ).AsFloat;
                        VL_RED_BC     := CDS_Reg190.FieldByName('VL_RED_BC'    ).AsFloat;
                      end;

                    if (Pos(copy(CDS_Reg190.FieldByName('CST_ICMS').AsString,2,3),'10,30,70,60')) > 0  then
                      begin
                        ALIQ_ICMS     := 0;
                        VL_BC_ICMS_ST := CDS_Reg190.FieldByName('VL_BC_ICMS_ST').AsFloat;
                        VL_ICMS_ST    := CDS_Reg190.FieldByName('VL_ICMS_ST').AsFloat;
                        nValOutCreSt  := nValOutCreSt + CDS_Reg190.FieldByName('VL_ICMS_ST').AsFloat;
                      end;
                    VL_RED_BC     := CDS_Reg190.FieldByName('VL_RED_BC'    ).AsFloat;
                    VL_IPI        := CDS_Reg190.FieldByName('VL_IPI'       ).AsFloat;
                    COD_OBS       := CDS_Reg190.FieldByName('COD_OBS'      ).AsString;
                    // REGISTRO C191: INFORMAÇÕES DO FUNDO DE COMBATE À POBREZA – FCP – NA NF-e (CÓDIGO 55) E NA NFC-E (CÓDIGO 65)
  //                    with RegistroC191New do
  //                    begin
  //                      VL_FCP_OP  :=  0.34;
  //                      VL_FCP_ST  :=  0;
  //                      VL_FCP_RET := 0;
  //                    end; // Fim dos Itens;
                  end; // Fim dos Itens;
                  CDS_Reg190.Next;
                end;

              if cbConcomitante.Checked then
              begin
                if (INotas mod BNotas) = 0 then // Gravar a cada N notas
                begin
                  // Grava registros na memoria para o TXT, e limpa memoria
                  ACBrSPEDFiscal1.WriteBloco_C(False); // False, NAO fecha o Bloco
                  ProgressBar1.Position := INotas;
                  Application.ProcessMessages;
                end;
              end;
            end;
          ProgressBar1.Position := ProgressBar1.Position + 1;
          ATCadMes.Next;
        end;

    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_C(True); // True, fecha o Bloco
    LoadToMemo;
  end;

  ProgressBar1.Visible := False;

end;

procedure TFrmSPEDFiscal.btnB_CompletoClick(Sender: TObject);
begin
  If (MessageDlg('Deseja Verificar XMLs Faltantes ?',mtConfirmation,[mbYes,mbNo], 0) = mrYes) then
    btVerifXMLClick(Sender); // atualiza no sacadmes.dbf as informções de chave e protocolo faltantes.

  If (MessageDlg('Deseja Gerar SPED ?',mtConfirmation,[mbYes,mbNo], 0) = mrYes) then
    btnB_0Click(Self);   // Gera sped completo

//  btnB_BClick(Self);
//  btnB_CClick(Self);
//  btnB_DClick(Self);
//  btnB_EClick(Self);
//  btnB_GClick(Self);
//  btnB_HClick(Self);
//  btnB_KClick(Self);
//  btnB_1Click(Self);
end;

procedure TFrmSPEDFiscal.btnB_DClick(Sender: TObject);
begin
  btnB_D.Enabled := False;
  btnB_E.Enabled := True;

  // Alimenta o componente com informações para gerar todos os registros do Bloco D.
  with ACBrSPEDFiscal1.Bloco_D do
  begin
    with RegistroD001New do
    begin
      IND_MOV := imSemDados;

//      with RegistroD100New do
//      begin
//        IND_OPER   := tpEntradaAquisicao;
//        IND_EMIT   := edTerceiros;
//        COD_PART   := '3';
//        COD_MOD    := '08';
//        COD_SIT    := sdRegular;
//        SER        := '1';
//        NUM_DOC    := '012345';
//        CHV_CTE    := '';
//        DT_DOC     := DT_FIN - 1;
//        DT_A_P     := DT_FIN - 1;
//        TP_CT_e    := '1';
//        VL_DOC     := 100.00;
//        VL_DESC    := 0.00;
//        IND_FRT    := tfPorContaEmitente;
//        VL_SERV    := 100.00;
//        VL_BC_ICMS := 100.00;
//        VL_ICMS    := 17.00;
//        VL_NT      := 10.10;
//        COD_INF    := '000001';
//        COD_CTA    := '111';
//      end;

//      with RegistroD190New do
//      begin
//        CST_ICMS   := '000';
//        CFOP       := '1252';
//        ALIQ_ICMS  := 17.00;
//        VL_OPR     := 100.00;
//        VL_BC_ICMS := 100.00;
//        VL_ICMS    := 17.00;
//        VL_RED_BC  := 0.00;
//        COD_OBS    := '000001';
//      end;
    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_D;
    LoadToMemo;
  end;
end;

procedure TFrmSPEDFiscal.btnB_EClick(Sender: TObject);
const
  ESTADOS: array [0 .. 0] of String = ('PE');  // array [0 .. 1] of String = ('PE', 'RN');
var
  I: Integer;
  cMes:string;
begin
  // Alimenta o componente com informações para gerar todos os registros do Bloco E.
  btnB_E.Enabled := False;
  btnB_G.Enabled := True;

  with ACBrSPEDFiscal1.Bloco_E do
  begin
    with RegistroE001New do
    begin
//      if (not CheckBoxInventario.Checked) then
        IND_MOV := imComDados;
//      else
//        IND_MOV := imSemDados;

      with RegistroE100New do                        // E100: PERÍODO DA APURAÇÃO DO ICMS
      begin
        DT_INI := ACBrSPEDFiscal1.DT_INI;
        DT_FIN := ACBrSPEDFiscal1.DT_FIN;

        with RegistroE110New do                     // E110: APURAÇÃO DO ICMS – OPERAÇÕES PRÓPRIAS
        begin
          VL_TOT_DEBITOS            := nTotDebSai;
          VL_AJ_DEBITOS             := 0.00;
          VL_TOT_AJ_DEBITOS         := 0.00;
          VL_ESTORNOS_CRED          := 0;
          VL_TOT_CREDITOS           := nTotCreEnt;
          VL_AJ_CREDITOS            := 0;
          VL_TOT_AJ_CREDITOS        := 0;
          VL_ESTORNOS_DEB           := 0;
          VL_SLD_CREDOR_ANT         := 0;
          VL_SLD_APURADO            := 0;

          if (VL_TOT_DEBITOS - VL_TOT_CREDITOS) >= 0 then
            begin
              VL_SLD_APURADO            := (VL_TOT_DEBITOS - VL_TOT_CREDITOS);
              VL_SLD_CREDOR_TRANSPORTAR := 0.00;
            end
          else
            begin
              VL_SLD_APURADO            := 0;
              VL_SLD_CREDOR_TRANSPORTAR := Abs(VL_TOT_DEBITOS - VL_TOT_CREDITOS);
            end;

          VL_TOT_DED                := 0.00;
          if ((VL_SLD_APURADO - VL_TOT_DED) < 0) then
            VL_ICMS_RECOLHER          := 0
          else
            VL_ICMS_RECOLHER          := VL_SLD_APURADO - VL_TOT_DED;

          nValIcmsARecolhe := nValIcmsARecolhe + VL_ICMS_RECOLHER;

          DEB_ESP                   := 0;

          // with RegistroE111New do begin
          // COD_AJ_APUR    := 'RS009999';
          // DESCR_COMPL_AJ := '';
          // VL_AJ_APUR     := 1.00;
          //
          // with RegistroE112New do begin
          // NUM_DA    := '123';
          // NUM_PROC  := '123';
          // IND_PROC  := opOutros;
          // PROC      := 'DESCRIÇÃO RESUMIDA';
          // TXT_COMPL := 'COMPLEMENTO';
          // end;
          //
          // with RegistroE113New do begin
          // COD_PART := '000001';
          // COD_MOD  := '01';
          // SER      := 'SERI';
          // SUB      := '';
          // NUM_DOC  := '123456789';
          // DT_DOC   := Now;
          // COD_ITEM := '000001';
          // VL_AJ_ITEM := 0;
          // end;
          // end;

          { Rio Grande do Sul não possui as tabelas do registro E115, então este não precisa ser gerado }
          // with RegistroE115New do begin
          // COD_INF_ADIC   := 'RS000001';
          // VL_INF_ADIC    := 0;
          // DESCR_COMPL_AJ := '';
          // end;

          with RegistroE116New do
          begin
            COD_OR    := '000';                      // 000 - ICMS a recolher
            VL_OR     := nValIcmsARecolhe;
            DT_VCTO   := DtRef.Date;  // StrToDate('31/01/' + IntToStr(YearOf(DtRef.Date)));  // Now;
            COD_REC   := '0051';      // 0051-ICMS NORMAL
            NUM_PROC  := '10';
            IND_PROC  := opSefaz;
            PROC      := 'DESCRIÇÃO DO PROCESSO';
            TXT_COMPL := '';
            cMes := Copy(DateToStr(DtRef.Date),4,2);
            MES_REF   := cMes + IntToStr(YearOf(DtRef.Date));
          end;
        end;
      end;

      { Gera um registro E200 e filhos para cada estado onde o contribuinte possui inscrição estadual }
      CDS_RegE200.First;
      while not CDS_RegE200.eof do
        begin
          with RegistroE200New do
          begin
            DT_INI := ACBrSPEDFiscal1.DT_INI;
            DT_FIN := ACBrSPEDFiscal1.DT_FIN;
            UF := CDS_RegE200.FieldByName('UF').AsString;

            with RegistroE210New do
            begin
              IND_MOV_ST                  := mstComOperacaoST;
              VL_SLD_CRED_ANT_ST          := 0;
              VL_DEVOL_ST                 := 0;
              VL_RESSARC_ST               := 0;
              VL_OUT_CRED_ST              := 0;
              VL_AJ_CREDITOS_ST           := 0;
              VL_RETENCAO_ST              := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;
              VL_DEDUCOES_ST              := 0;
              VL_ICMS_RECOL_ST            := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;
              VL_OUT_DEB_ST               := 0;
              VL_SLD_CRED_ST_TRANSPORTAR  := 0;
              VL_SLD_DEV_ANT_ST           := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;

//              if ((VL_SLD_CRED_ANT_ST+VL_DEVOL_ST+VL_RESSARC_ST+VL_OUT_CRED_ST+VL_AJ_CREDITOS_ST+VL_DEDUCOES_ST)-(VL_RETENCAO_ST+VL_OUT_DEB_ST+VL_AJ_DEBITOS_ST)) < 0 then
//                VL_SLD_CRED_ST_TRANSPORTAR  := abs((VL_SLD_CRED_ANT_ST+VL_DEVOL_ST+VL_RESSARC_ST+VL_OUT_CRED_ST+VL_AJ_CREDITOS_ST+VL_DEDUCOES_ST)-(VL_RETENCAO_ST+VL_OUT_DEB_ST+VL_AJ_DEBITOS_ST))
//              else
//                VL_SLD_CRED_ST_TRANSPORTAR  :=     (VL_SLD_CRED_ANT_ST+VL_DEVOL_ST+VL_RESSARC_ST+VL_OUT_CRED_ST+VL_AJ_CREDITOS_ST+VL_DEDUCOES_ST)-(VL_RETENCAO_ST+VL_OUT_DEB_ST+VL_AJ_DEBITOS_ST);
              DEB_ESP_ST                  := 0;

              //with RegistroE220New do
              //begin
              //  COD_AJ_APUR    := 'RS109999';
              //  DESCR_COMPL_AJ := '';
              //  VL_AJ_APUR     := 0.00;

                // with RegistroE230New do begin
                // NUM_DA    := '123';
                // NUM_PROC  := '123';
                // IND_PROC  := opOutros;
                // PROC      := 'DESCRIÇÃO RESUMIDA';
                // TXT_COMPL := 'COMPLEMENTO';
                // end;
                //
                // with RegistroE240New do begin
                // COD_PART   := '000001';
                // COD_MOD    := '01';
                // SER        := 'SERI';
                // SUB        := '';
                // NUM_DOC    := '123456789';
                // DT_DOC     := Now;
                // COD_ITEM   := '000001';
                // VL_AJ_ITEM := 0;
                // end;
              // end;

              with RegistroE250New do
              begin
                COD_OR    := '001';
                VL_OR     := CDS_RegE200.FieldByName('VALOR_ST_SAIDA').AsFloat;
                DT_VCTO   := Now;
                COD_REC   := '0116';   // VER TABELA NO PROPRIO VALIDADOR. CLICANDO NO ERRO
                // NUM_PROC  := '';
                // IND_PROC  := '';    // opOutros;
                // PROC      := '';
                // TXT_COMPL := '';
                cMes := Copy(DateToStr(DtRef.Date),4,2);
                MES_REF   := cMes + IntToStr(YearOf(DtRef.Date));
              end;
            end;
            CDS_RegE200.Next;
          end;
        end;

      //Só deve gerar o bloco E em caso de atividades Industriais
      if ACBrSPEDFiscal1.Bloco_0.Registro0000.IND_ATIV = atIndustrial then
      begin
        with RegistroE500New do
        begin
          IND_APUR := iaMensal;
          DT_INI := ACBrSPEDFiscal1.DT_INI;
          DT_FIN := ACBrSPEDFiscal1.DT_FIN;

          with RegistroE510New do
          begin
            CFOP        := '5120';
            CST_IPI     := '50';
            VL_CONT_IPI := 0;
            VL_BC_IPI   := 0;
            VL_IPI      := 0;
          end;

          with RegistroE520New do
          begin
            VL_SD_ANT_IPI := 0;
            VL_DEB_IPI    := 0;
            VL_CRED_IPI   := 0;
            VL_OD_IPI     := 10.00;
            VL_OC_IPI     := 0;
            VL_SC_IPI     := 0;
            VL_SD_IPI     := 10.00;

            with RegistroE530New do
            begin
              IND_AJ    := ajDebito;
              VL_AJ     := 10;
              COD_AJ    := '001';
              IND_DOC   := odOutros;
              NUM_DOC   := '123';
              DESCR_AJ  := 'DESCRIÇÃO DETALHADA';
            end;
          end;
          { fim registro E500 }
        end;
      end;
    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_E;
    LoadToMemo;
  end;
end;

procedure TFrmSPEDFiscal.btnB_GClick(Sender: TObject);
begin
  btnB_G.Enabled := False;
  btnB_H.Enabled := True;

  // Alimenta o componente com informações para gerar todos os registros do Bloco G.
  with ACBrSPEDFiscal1.Bloco_G do
  begin
    with RegistroG001New do
    begin
      IND_MOV := imSemDados;

//      With RegistroG110New do
//      begin
//        DT_INI        := ACBrSPEDFiscal1.DT_INI;
//        DT_FIN        := ACBrSPEDFiscal1.DT_FIN;
//        SALDO_IN_ICMS := 0;
//        SOM_PARC      := 0;
//        VL_TRIB_EXP   := 0;
//        VL_TOTAL      := 0;
//        IND_PER_SAI   := 0;
//        ICMS_APROP    := 0;
//        SOM_ICMS_OC   := 0;
//
//        With RegistroG125New do
//        begin
//          COD_IND_BEM       := '000001';
//          DT_MOV            := ACBrSPEDFiscal1.DT_INI;
//          TIPO_MOV          := mbcSI;
//          VL_IMOB_ICMS_OP   := 10.999;
//          VL_IMOB_ICMS_ST   := 10.999;
//          VL_IMOB_ICMS_FRT  := 10.999;
//          VL_IMOB_ICMS_DIF  := 10.999;
//          NUM_PARC          := 10;
//          VL_PARC_PASS      := 4.40;
//
//          With RegistroG126New do
//          begin
//            DT_INI        := StrToDate('01/10/' + IntToStr(YearOf(DtRef.Date)));;
//            DT_FIN        := StrToDate('30/10/' + IntToStr(YearOf(DtRef.Date)));;
//            NUM_PARC      := 1234;
//            VL_PARC_PASS  := 10.999;
//            VL_TRIB_OC    := 10.999;
//            VL_TOTAL      := 10.999;
//            IND_PER_SAI   := 1.00;
//            VL_PARC_APROP := 10.999;
//          end;
//
//          With RegistroG130New do
//          begin
//            IND_EMIT    := edEmissaoPropria;
//            COD_PART    := '4';
//            COD_MOD     := '55';
//            SERIE       := '1';
//            NUM_DOC     := '000068849';
//            CHV_NFE_CTE := '35100260318797000100550010000688490882775007';
//            DT_DOC      := DT_INI;
//
//            With RegistroG140New do
//            begin
//              NUM_ITEM := '9999';
//              COD_ITEM := FCod_Item;
//            end;
//          end;
//        end;
//      end;
    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_G;
    LoadToMemo;
  end;

end;

procedure TFrmSPEDFiscal.btnB_HClick(Sender: TObject);
var
  IInvent: integer;
  nprecusto,nValInv: real;
  cCodProJaProcessados: string;
begin
  btnB_H.Enabled := False;
  btnB_K.Enabled := True;

  // Alimenta o componente com informações para gerar todos os registros do
  // Bloco H.
  with ACBrSPEDFiscal1.Bloco_H do
  begin
    with RegistroH001New do
    begin
      IND_MOV := imComDados;
      //
      with RegistroH005New do
      begin
        DT_INV := DT_FIN; //o valor informado no campo deve ser menor ou igual ao valor no campo DT_FIN do registro 0000
        nValInv := 0.00;
        cCodProJaProcessados := '';
        // FILHO
        ATCadPro.SetOrder(1);   // descpro
        ATCadPro.filtered := False;
        if CheckBoxSoST.Checked then
          ATCadPro.filter := '(saldestoq > 0) and (MENSPRO = '+QuotedStr('F')+')'
        else
          ATCadPro.filter := '(saldestoq > 0) and (custocom > 0)';
        ATCadPro.filtered := True;

        ProgressBar1.Visible := True;
        ProgressBar1.Max := ATCadPro.Count;
        ProgressBar1.Position := 0;

        ATCadPro.First;
        while (not ATCadPro.Eof) and (ProgressBar1.Position < ProgressBar1.Max) do
        begin
          if (Pos(ATCadPro.FieldByName('codpro').AsString,cCodProJaProcessados) = 0) then
            begin
              cCodProJaProcessados := cCodProJaProcessados + ATCadPro.FieldByName('codpro').AsString+',';
              with RegistroH010New do
              begin
                COD_ITEM  := ATCadPro.FieldByName('codpro').AsString;
                if (Length(trim(ATCadPro.FieldByName('unidpro').AsString))<2) then
                  UNID    := 'CX'
                else
                  UNID    := ATCadPro.FieldByName('unidpro').AsString;
                QTD       := ATCadPro.FieldByName('saldestoq').AsInteger;
                nprecusto := ATCadPro.FieldByName('custocom').AsFloat;

                {
                if (ATCadPro.FieldByName('custo_atc').AsString = 'S') and (ATCadPro.FieldByName('codapr').AsString <> '999') then
                  begin
                    ATCadApr.setorder(1);
                    ATCadApr.Seek(ATCadPro.FieldByName('codatc').AsString);
                    nprecusto := RoundABNT((ATCadPro.FieldByName('custocom').AsFloat / ATCadApr.FieldByName('qtde').AsInteger),2);
                  end
                else if (ATCadPro.FieldByName('custo_atc').AsString = 'S') and (ATCadPro.FieldByName('codapr').AsString = '999') then
                  begin
                    ATCadApr.setorder(1);
                    ATCadApr.Seek(ATCadPro.FieldByName('codatc').AsString);
                    nprecusto := ATCadPro.FieldByName('custocom').AsFloat;
                  end
                else if (ATCadPro.FieldByName('custo_atc').AsString = 'N') and (ATCadPro.FieldByName('codapr').AsString = '999') then
                  begin
                    nprecusto := ATCadPro.FieldByName('custocom').AsFloat;
                  end
                else if (ATCadPro.FieldByName('custo_atc').AsString = 'N') and (ATCadPro.FieldByName('codapr').AsString <> '999') then
                  begin
                    nprecusto := ATCadPro.FieldByName('custocom').AsFloat;
                  end
                else
                    nprecusto := ATCadPro.FieldByName('custocom').AsFloat;
                }
                VL_UNIT   := nprecusto;
                VL_ITEM   := nprecusto * QTD;
                nValInv := nValInv + VL_ITEM;

                IND_PROP  := piInformante;
                COD_PART  := '';
                TXT_COMPL := '';
                COD_CTA   := '1';

    //            with RegistroH020New do
    //            begin
    //              CST_ICMS := '010';
    //              BC_ICMS  := 1;
    //              VL_ICMS  := 2;
    //            end;

              end;
            end;
          ProgressBar1.Position := ProgressBar1.Position + 1;
          ATCadPro.Next;
        end;
        ProgressBar1.Position := 0;
        VL_INV := nValInv;
        //ShowMessage('fim do inventario H010');

      end;
    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_H;
    LoadToMemo;
  end;
end;

procedure TFrmSPEDFiscal.btnB_KClick(Sender: TObject);
begin
  btnB_K.Enabled := False;
  btnB_1.Enabled := True;


  // Alimenta o componente com informações para gerar todos os registros do
  // Bloco K.
  with ACBrSPEDFiscal1.Bloco_K do
  begin
    with RegistroK001New do
    begin
      IND_MOV := imSemDados;

//      with RegistroK100New do
//      begin
//        DT_INI := ACBrSPEDFiscal1.DT_INI;
//        DT_FIN := ACBrSPEDFiscal1.DT_FIN;
//
//        with RegistroK200New do
//        begin
//          COD_ITEM  := FCod_Item;
//          QTD       := 1;
//          IND_EST   := estPropInformantePoder;
//          COD_PART  := '';
//          DT_EST    := ACBrSPEDFiscal1.DT_FIN;
//
//          with RegistroK220New do
//          begin
//            DT_MOV        := ACBrSPEDFiscal1.DT_INI;
//            COD_ITEM_ORI  := '000008';
//            COD_ITEM_DEST := '000010';
//            QTD           := 1;
//            QTD_DEST      := 1;
//          end;
//          with RegistroK260New do
//          begin
//            COD_OP_OS := '00035';
//            COD_ITEM  := '00006';
//            DT_SAIDA  :=  ACBrSPEDFiscal1.DT_INI;
//            QTD_SAIDA :=  1;
//            DT_RET    := ACBrSPEDFiscal1.DT_INI;
//            QTD_RET   :=  1;
//            with RegistroK265New do
//            begin
//              COD_ITEM := '000008';
//              QTD_CONS := 1;
//              QTD_RET  := 1;
//            end;
//          end;
//        end;
//      end;
    end;
  end;

  if cbConcomitante.Checked then
  begin
    ACBrSPEDFiscal1.WriteBloco_K;
    LoadToMemo;
  end;
end;

procedure TFrmSPEDFiscal.edtFileChange(Sender: TObject);
begin
  ACBrSPEDFiscal1.Arquivo := edtFile.Text;
end;

procedure TFrmSPEDFiscal.FormShow(Sender: TObject);
begin
  If (DirectoryExists('c:\NFCe em Dephi xe5\'))   then
    begin
      cDrive   := 'C';
    end;

end;

procedure TFrmSPEDFiscal.ListarArquivos(Diretorio: string; Sub: Boolean);
var
  F: TSearchRec;
  Ret: Integer;
  TempNome,cArquivo: string;

begin
  Screen.Cursor := crHourGlass; // cursor AMPULHETA
  // Carrega no CheckBox os arquivos que serao processados
  Ret := FindFirst(Diretorio+'\*.xml', faAnyFile, F);
  try
    while Ret = 0 do
      begin
        if TemAtributo(F.Attr, faDirectory) then
          begin
            if (F.Name <> '.') And (F.Name <> '..') then
              if Sub = True then
                begin
                  if (CB_XmlEntrada_UsarChave.Checked) and (Length(F.Name) = 48) then
                    begin
                      TempNome := Diretorio+'\' + F.Name;
                      ListarArquivos(TempNome, True);
                    end;
                end;
          end
        else
          begin
            if (CB_XmlEntrada_UsarChave.Checked) and (Length(F.Name) = 48) then
              begin
                ChkBox_ListaXmlEntrada.Items.Add(Diretorio+'\'+F.Name);
              end;
          end;
        Ret := FindNext(F);
      end;
  finally
    begin
      FindClose(F);
    end;
  end;
  Screen.Cursor := crDefault; // cursor AMPULHETA
end;

procedure TFrmSPEDFiscal.LoadToMemo;
begin
  memoTXT.Lines.Clear;
  if FileExists(ACBrSPEDFiscal1.Path + ACBrSPEDFiscal1.Arquivo) then
    memoTXT.Lines.LoadFromFile(ACBrSPEDFiscal1.Path + ACBrSPEDFiscal1.Arquivo);
end;

function TFrmSPEDFiscal.RetornaMunic(cUF: string): integer;
begin
   if      cUF = 'RO' then Result := 1100205
   else if cUF = 'AC' then Result := 1200401
   else if cUF = 'AM' then Result := 1302603
   else if cUF = 'RR' then Result := 1400100
   else if cUF = 'PA' then Result := 1501402
   else if cUF = 'AP' then Result := 1600303
   else if cUF = 'TO' then Result := 1721000
   else if cUF = 'MA' then Result := 2111300
   else if cUF = 'PI' then Result := 2211001
   else if cUF = 'CE' then Result := 2304400
   else if cUF = 'RN' then Result := 2408102
   else if cUF = 'PB' then Result := 2507507
   else if cUF = 'PE' then Result := 2611606
   else if cUF = 'AL' then Result := 2704302
   else if cUF = 'SE' then Result := 2800308
   else if cUF = 'BA' then Result := 2927408
   else if cUF = 'MG' then Result := 3106200
   else if cUF = 'ES' then Result := 3205309
   else if cUF = 'RJ' then Result := 3304557
   else if cUF = 'SP' then Result := 3550308
   else if cUF = 'PR' then Result := 4106902
   else if cUF = 'SC' then Result := 4205407
   else if cUF = 'RS' then Result := 4314902
   else if cUF = 'MS' then Result := 5002704
   else if cUF = 'MT' then Result := 5103403
   else if cUF = 'GO' then Result := 5208707
   else if cUF = 'DF' then Result := 5300108
   else Result := 9999999;
end;

function TFrmSPEDFiscal.StrZero(Value, Tam: Integer): String;
begin
  Result := Copy(  IntToStr( Value + Round( Exp( Tam * ln(10))) ) ,2,Tam);
end;

function TFrmSPEDFiscal.StrZero(Value: String; Tam: Integer): String;
begin
  Result := StrZero(StrToIntDef(Value,0),Tam);
end;

function TFrmSPEDFiscal.TemAtributo(Attr, Val: Integer): Boolean;
begin
  Result := Attr and Val = Val;
end;

function TFrmSPEDFiscal.valuni(cTipoNota: string): real;
var
  mdesc0,mdesc1,mdesc2,mdesc3,mdesc4,mdesc5,mdescesp,nValLiq: real;
begin
  if cTipoNota = 'S' then    // saida
    begin
      mdesc0  := (100 - ATCadMes.FieldByName('DESCCOM').AsFloat)   / 100;
      mdesc1  := (100 - ATCadMov.FieldByName('descitem').AsFloat)  / 100;
      mdesc2  := (100 - ATCadMov.FieldByName('desc1').AsFloat)     / 100;
      mdesc3  := (100 - ATCadMov.FieldByName('desc2').AsFloat)     / 100;
      mdesc4  := (100 - ATCadMov.FieldByName('desc3').AsFloat)     / 100;
      mdesc5  := (100 - ATCadMov.FieldByName('desc4').AsFloat)     / 100;
      mdescesp:= (100 - ATCadMes.FieldByName('perdesesp').AsFloat) / 100;
      nValLiq := (ATCadMov.FieldByName('precusto').AsFloat * mdesc0 * mdesc1 * mdesc2 * mdesc3 * mdesc4 * mdesc5 * mdescesp);
    end
  else
    begin
      mdesc0  := (100 - ATCadEnt.FieldByName('DESCNOTA').AsFloat)  / 100;
      mdesc1  := (100 - ATCadMov.FieldByName('descitem').AsFloat)  / 100;
      mdesc2  := (100 - ATCadMov.FieldByName('desc1').AsFloat)     / 100;
      mdesc3  := (100 - ATCadMov.FieldByName('desc2').AsFloat)     / 100;
      mdesc4  := (100 - ATCadMov.FieldByName('desc3').AsFloat)     / 100;
      mdesc5  := (100 - ATCadMov.FieldByName('desc4').AsFloat)     / 100;
      mdescesp:= (100 - ATCadEnt.FieldByName('DESCREP').AsFloat)   / 100;
     // precusto  = custo de compra calculado
     // precusto2 = valor unitario da nota de entrada
      nValLiq := (ATCadMov.FieldByName('precusto2').AsFloat * mdesc0 * mdesc1 * mdesc2 * mdesc3 * mdesc4 * mdesc5 * mdescesp);
    end;

  ATCadEm2.Edit;
  ATCadEm2.FieldByName('VALOR').AsFloat := (nValLiq * ATCadMov.FieldByName('QUANTMOV2').AsFloat);
  ATCadEm2.Post;
  result := ATCadEm2.FieldByName('VALOR').AsFloat;
end;

procedure TFrmSPEDFiscal.cbConcomitanteClick(Sender: TObject);
begin
  btnTXT.Enabled := not cbConcomitante.Checked;
  btnError.Enabled := btnTXT.Enabled;

  edBufNotas.Enabled := cbConcomitante.Checked;

  if not cbConcomitante.Checked then
  begin
    btnB_0.Enabled := True;
    btnB_C.Enabled := False;
    btnB_D.Enabled := False;
    btnB_E.Enabled := False;
    btnB_H.Enabled := False;
    btnB_K.Enabled := False;
    btnB_1.Enabled := False;
    btnB_9.Enabled := False;
  end;
end;

end.
