unit ImpCreDeb;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants, System.Classes, Vcl.Graphics,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.ComCtrls, Vcl.Buttons, Data.FMTBcd,
  Vcl.StdCtrls, RpRender, RpRenderPDF, RpDefine, RpBase, RpSystem,
  Datasnap.Provider, Datasnap.DBClient, Data.SqlExpr, ACBrDFe, ACBrNFe,
  ACBrBase, ACBrDFeReport, ACBrDFeDANFeReport, ACBrNFeDANFEClass,
  ACBrNFeDANFeRLClass, Data.DB, ApoDSet, apoEnv, apWin, ApConn, Data.DBXFirebird,
  Vcl.CheckLst, Vcl.Menus,   MidasLib, Vcl.Samples.Spin;

type
  TForm1 = class(TForm)
    edtDataInicial: TDateTimePicker;
    edtDataFinal: TDateTimePicker;
    SpeedButton1: TSpeedButton;
    ProgressBar1: TProgressBar;
    ApolloConnection1: TApolloConnection;
    ApolloEnv1: TApolloEnv;
    ATCadPd1: TApolloTable;
    ATCadPd2: TApolloTable;
    ATCadPro: TApolloTable;
    ATCadEmp: TApolloTable;
    ATCadFor: TApolloTable;
    ATcadSet: TApolloTable;
    ATCadCli: TApolloTable;
    ATCadMes: TApolloTable;
    ATCadEnt: TApolloTable;
    ACBrNFeDANFeRL1: TACBrNFeDANFeRL;
    ACBrNFe1: TACBrNFe;
    SDS_Consultas: TSQLDataSet;
    CDS_Consultas: TClientDataSet;
    DSP_Consultas: TDataSetProvider;
    MemoNaoProcessadas: TMemo;
    SQLConnection: TSQLConnection;
    MemoCreditoDebito: TMemo;
    ChkBox_ListaXmlEntrada: TCheckListBox;
    PopupMenu1: TPopupMenu;
    Imprimir1: TMenuItem;
    Label1: TLabel;
    Label2: TLabel;
    Label3: TLabel;
    SpinEditQtdeVias: TSpinEdit;
    MemoListaDosProdComCredito: TMemo;
    procedure FormCreate(Sender: TObject);
    procedure SpeedButton1Click(Sender: TObject);
    procedure Imprimir1Click(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
  private
    { Private declarations }
    function ExisteNoBanco(cComando:string):Boolean;
    function TemAtributo(Attr, Val: Integer): Boolean;
    function padL(const AString : AnsiString; const nLen : Integer; const Caracter : AnsiChar) : AnsiString ;

    procedure ListarArquivos(Diretorio: string; Sub:Boolean);
  public
    { Public declarations }
  end;

//  function iCFImprimir_NFCe_Daruma(StrPathXMLVenda:AnsiString; StrPathRetornoWS:AnsiString; StrLinkQrCode:AnsiString; iNumColunas:Integer; iTipoNF:Integer): Integer; StdCall; External 'DarumaFrameWork.dll';
//  function eBuscarPortaVelocidade_DUAL_DarumaFramework(): Integer; StdCall; External 'DarumaFrameWork.dll';
//  function regRetornaValorChave_DarumaFramework(pszProduto:AnsiString;pszChave:AnsiString;pszValor:AnsiString):Integer;StdCall; External 'DarumaFrameWork.dll';
//  function regAlterarValor_Daruma(StrPathChave:AnsiString; StrValor:AnsiString):Integer; StdCall; External 'DarumaFrameWork.dll';
  function iImprimirTexto_DUAL_DarumaFramework(stTexto: AnsiString; iTam: Integer ): Integer; StdCall; External 'DarumaFramework.dll';

var
  Form1: TForm1;
  cDrive: string;
implementation

uses
  System.DateUtils,ACBrUtil,pcnConversao;

//  datamodule.conexao, nfe.cancelar, nfe.carta.correcao, datamodule.buscas, ACBrDFeUtil,
//  ACBrValidador, datamodule.nota.eletronica, nfe.mensagem.status, pcnConversao,
//  nfe.enviar.email, ACBrUtil, nfe.imprime.diario, Winapi.ShellAPI, Xml.XMLDoc,
//  Xml.XMLIntf, System.DateUtils;


{$R *.dfm}

function TForm1.ExisteNoBanco(cComando: string): Boolean;
var
  nTotRec:integer;
begin
  SDS_Consultas.CommandText := cComando;
  CDS_Consultas.Active := False;
  CDS_Consultas.Active := True;

  Result := False;
  if CDS_Consultas.RecordCount > 0 then
    Result := True;
end;


procedure TForm1.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  ATCadEmp.Active := False;

  ATCadPd1.Active := False;
  ATCadPd2.Active := False;

  ATCadMes.Active := False;
  ATCadEnt.Active := False;
  ATCadCli.Active := False;
  ATcadSet.Active := False;
  ATCadPro.Active := False;
  ATCadFor.Active := False;

  ApolloConnection1.Active := False;

end;

procedure TForm1.FormCreate(Sender: TObject);
begin
  If (DirectoryExists('f:\datanet\'))   then
    begin
      SQLConnection.ConnectionName :=  'tef';
      cDrive := 'F';
      edtDataInicial.Date := Date;
      edtDataFinal.Date   := Date;
    end;

  If (DirectoryExists('g:\datanet\'))   then
    begin
      SQLConnection.ConnectionName :=  'tef';
      cDrive := 'G';

      edtDataInicial.Date := Date;
      edtDataFinal.Date   := Date;
    end;

  If (DirectoryExists('c:\NFCe em Dephi xe5\'))   then
    begin
      SQLConnection.ConnectionName :=  'tef local';
      cDrive := 'C';
      edtDataInicial.Date := Date;
      edtDataFinal.Date   := Date;
    end;

  ApolloConnection1.Active := True;

  ATCadEmp.Active := True;

  ATCadPd1.Active := True;
  ATCadPd2.Active := True;

  ATCadMes.Active := True;
  ATCadEnt.Active := True;
  ATCadCli.Active := True;
  ATcadSet.Active := True;
  ATCadPro.Active := True;
  ATCadFor.Active := True;

end;

procedure TForm1.Imprimir1Click(Sender: TObject);
var
  iRetorno: Integer;
  I: Integer;
  StrPortaIP: string;
  StrVelocidade: string;
  StrPorta: string;
begin
  inherited;
  MemoCreditoDebito.Clear;

  for I := 0 to MemoNaoProcessadas.Lines.Count -1 do
    begin
      MemoCreditoDebito.Lines.Add('<n>'+MemoNaoProcessadas.Lines[i]+'</n>');
    end;

  MemoCreditoDebito.Lines.Add('<sl>5</sl><gui></gui>>');

  for I := 1 to SpinEditQtdeVias.Value do
    begin
      iRetorno := iImprimirTexto_DUAL_DarumaFramework(MemoCreditoDebito.Text, 0);
    end;

  ATCadEmp.Active := False;

  ATCadPd1.Active := False;
  ATCadPd2.Active := False;

  ATCadMes.Active := False;
  ATCadEnt.Active := False;
  ATCadCli.Active := False;
  ATcadSet.Active := False;
  ATCadPro.Active := False;
  ATCadFor.Active := False;

  ApolloConnection1.Active := False;

  Application.Terminate;
end;

procedure TForm1.ListarArquivos(Diretorio: string; Sub: Boolean);
var
  F: TSearchRec;
  Ret: Integer;
  TempNome,cArquivo: string;

begin
  Screen.Cursor := crHourGlass; // cursor AMPULHETA
  // Carrega no CheckBox os arquivos que serao processados
  // Ret := FindFirst(Diretorio+'\*.xml', faAnyFile, F);
  Ret := FindFirst(Diretorio, faAnyFile, F);
  try
    while Ret = 0 do
      begin
        if TemAtributo(F.Attr, faDirectory) then
          begin
            if (F.Name <> '.') And (F.Name <> '..') then
              if Sub = True then
                begin
                  if (Length(F.Name) = 48) then
                    begin
                      TempNome := Diretorio+'\' + F.Name;
                      ListarArquivos(TempNome, True);
                    end;
                end;
          end
        else
          begin
            if (Length(F.Name) = 48) then
              begin
                if cDrive = 'C' then
                  ChkBox_ListaXmlEntrada.Items.Add(cDrive+':\datanet\XmlEntrada\'+F.Name)
                else
                  ChkBox_ListaXmlEntrada.Items.Add(cDrive+':\datanet\XmlEntradasProcessados\'+F.Name);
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


function TForm1.padL(const AString: AnsiString; const nLen: Integer;
  const Caracter: AnsiChar): AnsiString;
var
  Tam: Integer;
begin
  Tam := Length(AString);
  if Tam < nLen then
    Result := AString + StringOfChar(Caracter, (nLen - Tam))
  else
    Result := copy(AString,1,nLen) ;
end ;

procedure TForm1.SpeedButton1Click(Sender: TObject);
var
  Tot_NFCe: Real;
  Tot_NFe: Real;
  Tot_NFe_Entr: Real;
  cDtIni: string;
  cDtFin: string;
  I: Integer;
  QtdeDias: Integer;
  cSaldo: string;
  Tot_NFe_A: Real;
  Tot_NFCe_A: Real;
  Tot_NFe_Entr_A: Real;
  Tot_NFe_Entr_aux: Real;
  Tot_NFe_aux: Real;
  cDia: string;
  cCNPJ: string;
  cArquivos: string;
  cAno: string;
  cMes: string;
  cSer: string;
  cXML: string;
  x: Integer;
  cCST: string;
  nValIcms: Real;
  nValIcmsXML: Real;
  nValIcmsDatanet: Real;
  cEanXml: string;  // EAN do XML ja conciliado com o codbarra do cadastro
begin
  inherited;

  MemoListaDosProdComCredito.Clear;
  MemoListaDosProdComCredito.Lines.Add('Oper. Nota_Fisc.  data        EAN13          Descricao                                  NCM       Sub  cst  cst2       Icms');
  MemoListaDosProdComCredito.Lines.Add('');

  MemoCreditoDebito.Clear;
  MemoCreditoDebito.Lines.Add('');
  MemoCreditoDebito.Lines.Add('=============================================');
  MemoCreditoDebito.Lines.Add('Notas sem XML - Valores capturados do Datanet');
  MemoCreditoDebito.Lines.Add('---------------------------------------------');
  MemoCreditoDebito.Lines.Add('Nota       - Dt emissão - Dt Entrada');
  MemoCreditoDebito.Lines.Add('---------------------------------------------');

  MemoNaoProcessadas.Clear;
  MemoNaoProcessadas.Lines.Add('Emitido em: '+DateToStr(Now)+' - '+TimeToStr(time));
  MemoNaoProcessadas.Lines.Add('XMLs ('+cDrive+':\datanet\XmlArquivosProcessados)');
  MemoNaoProcessadas.Lines.Add('---------------------------------------------');
  MemoNaoProcessadas.Lines.Add('***** Periodo: '+DateToStr(edtDataInicial.Date)+' a '+DateToStr(edtDataFinal.Date)+' ******');
  MemoNaoProcessadas.Lines.Add('---------------------------------------------');
  MemoNaoProcessadas.Lines.Add('Data          Credito     Debito      Saldo');
  MemoNaoProcessadas.Lines.Add('---------------------------------------------');

  QtdeDias := DaysBetween(edtDataInicial.DateTime,edtDataFinal.DateTime);

  Tot_NFe  := 0.00;
  Tot_NFCe := 0.00;
  Tot_NFe_Entr := 0.00;

  // guarda valores (A)nteriores para não repetir no relatório
  Tot_NFe_A := 0.00;
  Tot_NFCe_A := 0.00;
  Tot_NFe_Entr_A := 0.00;

  ProgressBar1.Visible := True;
  ProgressBar1.Max      := QtdeDias;
  ProgressBar1.Position := 0;
  ProgressBar1.Step     := 1;


  for I := 0 to QtdeDias do
    begin
          // Notas de saída NFCe
        cDtIni := DateToStr(edtDataInicial.DateTime+I);
        cDtIni := StringReplace(cDtIni, '/', '.',[rfReplaceAll, rfIgnoreCase]);

        cDtFin := DateToStr(edtDataInicial.DateTime+I);
        cDtFin := StringReplace(cDtFin, '/', '.',[rfReplaceAll, rfIgnoreCase]);

        ExisteNoBanco('select SUM(nfce.vl_icms) as Total_NFCe '+
                      'FROM tb_nfe nfce '+
                      'where (nfce.dt_emissao >= '+quotedstr(cDtIni)+' and '+
                             'nfce.dt_emissao <= '+quotedstr(cDtFin)+') and '+
                             '(nfce.situacao = '+quotedstr('E')+' or nfce.situacao = '+quotedstr('O')+')');

        Tot_NFCe := Tot_NFCe + CDS_Consultas.FieldByName('Total_NFCe').AsFloat;

        // Notas de saída NFe
        ATCadMes.Filtered := False;
        // ATCadMes.Filter := '(Pos('+QuotedStr('1945463900017555')+',chavedanfe) > 0) and ';
        ATCadMes.Filter := '(codusu = "   ") and (flagcan <> "S" and flagnf = "F") and '+
                           '(emissaonf = ctod('+QuotedStr(DateToStr(edtDataInicial.DateTime+I))+'))';
        ATCadMes.Filtered := True;
        ATCadMes.GoTop;

        while not ATCadMes.Eof do
          begin
            Tot_NFe := Tot_NFe + ATCadMes.FieldByName('valicmnot').AsFloat;
            ATCadMes.Next;
          end;

        // Notas de entrada NFe
        ATCadEnt.Filtered := False;
        ATCadEnt.Filter := '(TIPOEMI = "F" or TIPOEMI = "C") and '+
                           '(dtmov = ctod('+QuotedStr(DateToStr(edtDataInicial.DateTime+I))+'))';
        ATCadEnt.Filtered := True;
        ATCadEnt.SetOrder(2);      // DTOS(DTMOV) + NUMDOC + SERIE
        ATCadEnt.GoTop;
        while not ATCadEnt.Eof do
          begin
            try
              // Carrega os xmls emitidos pelo fornecedor no mes atual e no mes anterior.
              // depois ler o xml correspondente a nota para pegar o valor do icms
              ATCadFor.SetOrder(1);    // codfor
              ATCadFor.Seek(ATCadEnt.FieldByName('CODEMI').AsString);
              cCNPJ := ATCadFor.FieldByName('CGCFOR').AsString;

              cAno := Copy(ATCadEnt.FieldByName('DTEMISS').AsString,9,2);
              cMes := Copy(ATCadEnt.FieldByName('DTEMISS').AsString,4,2);
              cSer := IntToStrZero(ATCadEnt.FieldByName('SERIE').AsInteger,3);
              // Carrega no CheckBox os arquivos que serao processados
              if cDrive = 'C' then
                cXML := cDrive+':\datanet\XmlEntrada\'+
                           '??'+
                           cAno+   // ano
                           cMes+   // Mes
                           cCNPJ+
                           '??'+   // Modelo
                           cSer+   // Série
                           Copy(ATCadEnt.FieldByName('NUMDOC').AsString,2,9)+
                           '??????????.xml'    // Outros
              else
                cXML := cDrive+':\datanet\XmlEntradasProcessados\'+
                           '??'+
                           cAno+   // ano
                           cMes+   // Mes
                           cCNPJ+
                           '??'+   // Modelo
                           cSer+   // Série
                           Copy(ATCadEnt.FieldByName('NUMDOC').AsString,2,9)+
                           '??????????.xml'; // Outros


              ChkBox_ListaXmlEntrada.Items.Clear;
              ListarArquivos(cXML, False);   // Carrega ChkBox_ListaDeArquiosEmContingencia

              if (ChkBox_ListaXmlEntrada.Items.Count > 0) and FileExists(ChkBox_ListaXmlEntrada.Items[0]) then
                begin
                  ACBrNFe1.NotasFiscais.Clear;

                    ACBrNFe1.NotasFiscais.LoadFromFile(ChkBox_ListaXmlEntrada.Items[0]);

                    nValIcmsXML     := 0.00;
                    nValIcmsDatanet := ATCadEnt.FieldByName('valicms').AsFloat+
                                       ATCadEnt.FieldByName('valicms2').AsFloat+
                                       ATCadEnt.FieldByName('valicms3').AsFloat+
                                       ATCadEnt.FieldByName('valicms4').AsFloat;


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


                          cCST  := CSTICMSToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.CST);

      //                  if (cEanXml <> '') and
      //                     (Pos('SEM GTIN',cEanXml) = 0) then
      //                    begin
                            ATCadPro.SetOrder(14);       // codbarra
                            ATCadPro.Seek(cEanXml);
      //                    end;

                        if ( (ATCadPro.FieldByName('codbarra').AsString = cEanXml) and
                             (Pos(cEanXml,'SEM GTIN') = 0) and
                             (((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                              ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0))) )

                            or

                              ( (Pos(cEanXml,'SEM GTIN') = 0) and
                                (ATCadPro.FieldByName('codbarra').AsString = cEanXml) and
                                (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) ) then
                          begin
                            nValIcmsXML := nValIcmsXML + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                            // Oper. Nota_Fisc.  data        EAN13          Descricao                                  NCM       Sub  cst       Icms
                            // Cred. 0000371435  01/03/2023  7899898601771  *OSTEOFIX 1500MG+200UI C/60 CPRS - CARBON  21069030  006  00  111.117,70
                            MemoListaDosProdComCredito.Lines.Add('Cred. '+
                                                                  ATCadEnt.FieldByName('numdoc').AsString+'  '+
                                                                  ATCadEnt.FieldByName('dtmov').AsString+'  '+
                                                                  ATCadPro.FieldByName('CODBARRA').AsString+'  '+
                                                                  padL(ATCadPro.FieldByName('DESCPRO').AsString,41,' ')+'  '+
                                                                  ATCadPro.FieldByName('CLASSFISC').AsString+'  '+
                                                                  ATCadPro.FieldByName('CODSUB').AsString+'  '+
                                                                  cCST+'  '+
                                                                  ATCadPro.FieldByName('sittrib01').AsString+'   '+
                                                                  Format('%10.2f',[ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS]));

                          end
                        else
                        if ( (ATCadPro.FieldByName('codbarra').AsString = cEanXml) and
                             (Pos(cEanXml,'SEM GTIN') = 0) and
                             (Pos(ATCadEnt.FieldByName('NATOPER').AsString,'1,910') > 0) and
                             (((Pos(ATCadPro.FieldByName('codgru').AsString,'002') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'004') > 0)) or
                              ((Pos(ATCadPro.FieldByName('codgru').AsString,'007') > 0) and (Pos(ATCadPro.FieldByName('codsub').AsString,'011') > 0))) )

                            or

                              ( (Pos(cEanXml,'SEM GTIN') = 0) and
                                (ATCadPro.FieldByName('codbarra').AsString = cEanXml) and
                                (cCST = '00') and (Pos(ATCadPro.FieldByName('sittrib01').AsString,'000,060') > 0) ) then
                          begin
                            nValIcmsXML := nValIcmsXML + ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS;
                            MemoListaDosProdComCredito.Lines.Add('Cred. '+
                                                                  ATCadEnt.FieldByName('numdoc').AsString+'  '+
                                                                  ATCadEnt.FieldByName('dtmov').AsString+'  '+
                                                                  ATCadPro.FieldByName('CODBARRA').AsString+'  '+
                                                                  padL(ATCadPro.FieldByName('DESCPRO').AsString,41,' ')+'  '+
                                                                  ATCadPro.FieldByName('CLASSFISC').AsString+'  '+
                                                                  ATCadPro.FieldByName('CODSUB').AsString+'  '+
                                                                  cCST+'  '+
                                                                  ATCadPro.FieldByName('sittrib01').AsString+'   '+
                                                                  Format('%10.2f',[ACBrNFe1.NotasFiscais.Items[0].NFe.Det.Items[x].Imposto.ICMS.vICMS]));
                          end;

                      end;

                  if False then //   (nValIcmsXML <> nValIcmsDatanet) then
                    begin
                      ShowMessage('Nota:'+ATCadEnt.FieldByName('NUMDOC').AsString+'  Icms:'+FloatToStr(nValIcmsDatanet)+chr(13)+chr(13)+
                                  'XML:'+IntToStr(ACBrNFe1.NotasFiscais.Items[0].NFe.Ide.nNF)+'   Icms:'+FloatToStr(nValIcmsXML));
                    end;

                  Tot_NFe_Entr := Tot_NFe_Entr + nValIcmsXML;

                  // pega a chave da nota para ser usada no sped fiscal
                  ATCadEnt.Edit;
                  ATCadEnt.FieldByName('obs').AsString := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.ID,4,44);
                  ATCadEnt.Post;
                end
              else
                begin

                  Tot_NFe_Entr := Tot_NFe_Entr + (ATCadEnt.FieldByName('valicms').AsFloat+
                                                  ATCadEnt.FieldByName('valicms2').AsFloat+
                                                  ATCadEnt.FieldByName('valicms3').AsFloat+
                                                  ATCadEnt.FieldByName('valicms4').AsFloat);
                  //  xml não encontrado
                  MemoCreditoDebito.Lines.Add(ATCadEnt.FieldByName('NUMDOC').AsString+' - '+ATCadEnt.FieldByName('dtemiss').AsString+' - '+ATCadEnt.FieldByName('dtmov').AsString);
                end;
            except
              // colocar um showmessage para mostrar o erro
            end;

            ATCadEnt.Next;
          end;

        cSaldo := '';
        if (Tot_NFe+Tot_NFCe > Tot_NFe_Entr) then
          cSaldo := Format('%10.2f',[(Tot_NFe+Tot_NFCe) - Tot_NFe_Entr])+' D';

        if (Tot_NFe+Tot_NFCe < Tot_NFe_Entr) then
          cSaldo := Format('%10.2f',[(Tot_NFe_Entr - (Tot_NFe+Tot_NFCe))])+' C';

        if (Tot_NFe+Tot_NFCe = Tot_NFe_Entr) then
          cSaldo := Format('%10.2f',[(0.00)]);

        // guarda entrada anterior
        Tot_NFe_Entr_aux := Tot_NFe_Entr;
        if Tot_NFe_Entr = Tot_NFe_Entr_A then
          Tot_NFe_Entr_aux := 0.00;

        // guarda saída anterior
        Tot_NFe_aux := Tot_NFe+Tot_NFCe;
        if (Tot_NFe+Tot_NFCe) = (Tot_NFe_A+Tot_NFCe_A) then
          Tot_NFe_aux := 0.00;

        if dayofweek(edtDataInicial.DateTime+I)=1 then
          cDia := Copy(cDtIni,1,3)+'(Dom)'
        else if dayofweek(edtDataInicial.DateTime+I)=2 then
          cDia := Copy(cDtIni,1,3)+'(Seg)'
        else if dayofweek(edtDataInicial.DateTime+I)=3 then
          cDia := Copy(cDtIni,1,3)+'(Ter)'
        else if dayofweek(edtDataInicial.DateTime+I)=4 then
          cDia := Copy(cDtIni,1,3)+'(Qua)'
        else if dayofweek(edtDataInicial.DateTime+I)=5 then
          cDia := Copy(cDtIni,1,3)+'(Qui)'
        else if dayofweek(edtDataInicial.DateTime+I)=6 then
          cDia := Copy(cDtIni,1,3)+'(Sex)'
        else if dayofweek(edtDataInicial.DateTime+I)=7 then
          cDia := Copy(cDtIni,1,3)+'(Sab)';

        MemoNaoProcessadas.Lines.Add(cDia + '   ' + Format('%10.2f',[Tot_NFe_Entr_aux]) + ' ' + Format('%10.2f',[Tot_NFe_aux]) + ' ' + cSaldo);

        Tot_NFe_A      := Tot_NFe;
        Tot_NFCe_A     := Tot_NFCe;
        Tot_NFe_Entr_A := Tot_NFe_Entr;

        ProgressBar1.Position := ProgressBar1.Position + 1;
    end;


  // loop para sair as notas de entrada sem xml
  if (MemoCreditoDebito.Lines.Count > 6) then
    begin
      for I := 0 to MemoCreditoDebito.Lines.Count -1 do
        MemoNaoProcessadas.Lines.Add(MemoCreditoDebito.Lines[I]);
    end;

  if cDrive = 'F' then
    MemoListaDosProdComCredito.Lines.SaveToFile('F:\DATANET\CREDITO-DEBITO DAS NOTAS.TXT');

  if cDrive = 'G' then
    MemoListaDosProdComCredito.Lines.SaveToFile('G:\DATANET\CREDITO-DEBITO DAS NOTAS.TXT');

  if cDrive = 'C' then
    MemoListaDosProdComCredito.Lines.SaveToFile('C:\DATANET\CREDITO-DEBITO DAS NOTAS.TXT');

  ProgressBar1.Visible := False;

  MemoNaoProcessadas.Visible := True;
  MemoNaoProcessadas.SetFocus;
end;

function TForm1.TemAtributo(Attr, Val: Integer): Boolean;
begin
  Result := Attr and Val = Val;
end;

end.
