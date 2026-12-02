unit UnitEnviaImprime;

interface

uses
  Windows, Messages, SysUtils, Variants, Classes, Graphics, Controls, Forms,
  Dialogs, Grids, DBGrids, ExtCtrls, StdCtrls, Buttons, NFe_Util_2G_TLB,
  ComCtrls, RpRender, RpRenderPDF, RpDefine, RpBase, RpSystem, rpbars,
  RpCon, RpConDS, RpRave,
  shellapi, RPDevice, Menus, Mask, DBCtrls, ComObj;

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
    BitBtn2: TBitBtn;
    ProgressBar1: TProgressBar;
    RvSystemDanfe: TRvSystem;
    RvRenderPDF1: TRvRenderPDF;
    PopupMenu1: TPopupMenu;
    ReemiteNFe1: TMenuItem;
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
    procedure RvSystemDanfePrint(Sender: TObject);
    procedure PrintBarcode128(RVSystem:TRVSystem; Row, Column:Double; Value:String);
    procedure BitBtn1Click(Sender: TObject);
    procedure ckbProcessamentoClick(Sender: TObject);
    procedure RvSystemDanfeNewPage(Sender: TObject);
    procedure BitBtn2Click(Sender: TObject);
    procedure ReemiteNFe1Click(Sender: TObject);
  private
    function Right(cTexto:string; Tam:integer):string;
    function Par(Cod:Integer):Boolean;
    function CalculaDigEAN13(Cod:String):String;
    { Private declarations }
  public
    { Public declarations }
    cDir:string;
    matriz:array[1..10] of string;
    lSegundaVez:Boolean;
    function natureza(nNatope:Real):string;
    function somaitens():integer;
    function formatacnpj(Cnpj:String):string;
    function formatainsc(insc,uf:String):string;
    procedure recebeicms();
    function recebemenspro(mens:string):string;
    function recebetotaisnota(mens:string):string;
    // --- IBS/CBS/IS (NT 2026.010 - DANFE Reforma Tributaria) ---
    function  ArquivoXMLNota:string;
    procedure CarregaIBSCBS;
    function  LinhasPorItem:Integer;
    function  ItensPorPagina(lPrimeira:Boolean):Integer;
    function  LinhaItemIBS(nSeq:Integer):string;
    function  ProdItemXML(nSeq:Integer):string;
    procedure ColunasItens(R:TBaseReport; yIni,yFim:Double);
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
  lContaPag:Integer;
  // --- IBS/CBS/IS (NT 2026.010) - preenchidos por CarregaIBSCBS a partir do XML da NF-e
  gXMLChave:string;
  gTemIBS,gTemMono:Boolean;
  gDesl:Double;     // altura extra (cm) do bloco 'TOTAL DO IBS / CBS / IS' (0 = XML sem IBS/CBS)
  gCRT,gvCBS,gvIBSUF,gvIBSMun,gvIS:string;
  gvIBSMono,gvCBSMono,gvIBSMonoRet,gvCBSMonoRet:string;
  gItensIBS,gItensProd:TStringList;
implementation

Uses DB, UnitDM;

{$R *.dfm}

// ============================ IBS / CBS / IS (NT 2026.010) ============================
function NumXML(const S: string): Double;
var T: string; i: Integer;
begin
  T := Trim(S);
  for i := 1 to Length(T) do
    if (T[i] = '.') or (T[i] = ',') then
      T[i] := DecimalSeparator;
  Result := StrToFloatDef(T, 0);
end;

function Moeda(const S: string): string;
begin
  Result := Format('%.2f', [NumXML(S)]);
end;

function Aliq(const S: string): string;
begin
  Result := Format('%.2f', [NumXML(S)]) + '%';
end;

function NomeCRT(const S: string): string;
begin
  if S = '1' then Result := '1 - SIMPLES NAC.'
  else if S = '2' then Result := '2 - SIMPLES EXC.'
  else if S = '3' then Result := '3 - REGIME NORMAL'
  else if S = '4' then Result := '4 - MEI'
  else Result := S;
end;

function ExisteNo(No: OleVariant; const XPath: string): Boolean;
var R: OleVariant;
begin
  R := No.selectSingleNode(XPath);
  Result := (VarType(R) = varDispatch) and (TVarData(R).VDispatch <> nil);
end;

function TextoNo(No: OleVariant; const XPath: string): string;
var R: OleVariant;
begin
  Result := '';
  R := No.selectSingleNode(XPath);
  if (VarType(R) = varDispatch) and (TVarData(R).VDispatch <> nil) then
    Result := Trim(VarToStr(R.text));
end;

// normaliza codigo de produto para comparacao (sem pontos/espacos, maiusculo)
function SoCodigo(const S: string): string;
var i: Integer;
begin
  Result := '';
  for i := 1 to Length(S) do
    if not (S[i] in ['.',' ','-']) then
      Result := Result + UpCase(S[i]);
end;

procedure TFormEnviaImprime.DBGrid1DrawColumnCell(Sender: TObject;
  const Rect: TRect; DataCol: Integer; Column: TColumn;
  State: TGridDrawState);
begin

  if not ckbProcessamento.Checked then Exit;
  // alternating color

  if (ckbEnviar.Checked) and ( ((DM.ATCadPd1numrecibo.AsString = '') or (DM.ATCadPd1NUMPROTOC.AsString = '') ) and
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
      DBGrid1.canvas.Brush.Color := clRed;     // vermelho
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if (ckbRejeitados.Checked) and (Pos('Erro',DM.ATCadPd1RTSEFAZ.AsString)>0)  then
    begin
      // Rejeitados
      DBGrid1.canvas.Brush.Color := clRed;     // vermelho
      DBGrid1.Canvas.FillRect(Rect);
      DBGrid1.DefaultDrawDataCell(rect,Column.Field,State);
    end;

  if (ckbRejeitados.Checked) and (Pos('Não Habilitado',DM.ATCadPd1RTSEFAZ.AsString)>0)  then
    begin
      // Rejeitados
      DBGrid1.canvas.Brush.Color := clRed;     // vermelho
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

Util:NFe_Util_2G_Interface;
i:integer;

begin
  Timer1.Enabled     := False;

//  Util := CoUtil.Create;
  Util := CoUtil.Create;
  nomeCertificado := '';

  // CN=SEDE DAS MIUDEZAS ATACADO LTDA:40868234000170, OU=AC Instituto Fenacon RFB, OU=PRESENCIAL, OU=06123758000101, OU=Secretaria da Receita Federal do Brasil - RFB, OU=RFB e-CNPJ A1, L=RECIFE, S=PE, O=ICP-Brasil, C=BR
  if EdNome.Text = '' then
    begin
      i:= Util.PegaNomeCertificado(nomeCertificado, msgResultado);

      if i > 5402 then
          MessageDlg( 'Ocorreu uma falha no acesso ao repositório de certificados digitais...'+#13+#13+msgResultado, mtInformation, [mbOk], 0)
      else
          begin
          edNome.Text := nomeCertificado;
          Timer1.Enabled := True;
          DBGrid1.SetFocus;
        end;
      Util := nil;
    end
  else
    begin
      Timer1.Enabled := True;
      DBGrid1.SetFocus;
    end;
  Timer1.Enabled     := True;
end;

procedure TFormEnviaImprime.Timer1Timer(Sender: TObject);
var
  Util:NFe_Util_2G_Interface;

  Fentrada:File;
  NumRead,i,ii,nposi,TPAMB:integer;
  buf: char;
  S,cChave,cTpAmb,cArquivo,cProtoc: string;

  xmldoc, ref, nome, xmlassinado, mensagem,dhProtocolo: Widestring;

  Status,Motivo,NomeArq:string;
  texto1,texto2,xverAplic:string;
  xchNFe,xdhRecbto,xnProt,xdigVal,xcStat,xxMotivo,ProtAutorizacao:string;
  Aux,Aux2,Aux3,PosInic,PosFin:integer;
  Fsaida: TextFile;
begin
  if not ckbProcessamento.Checked then
    exit;

  if (Pos('Rejeição'      ,DM.ATCadPd1RTSEFAZ.AsString)>0)or
     (Pos('Erro'          ,DM.ATCadPd1RTSEFAZ.AsString)>0)or
     (Pos('Não Habilitado',DM.ATCadPd1RTSEFAZ.AsString)>0) then
     begin
       DM.ATCadPd1.Next;
       exit;
     end;

  // recebe o caminho de onde esta executando o aplicativo
  // cDir := extractFilepath(application.exename);
  cDir := 'c:\DATANET\FONTES';
  //cDir := 'f:\DATANET';

  cArquivo := '';
  if Pos('SEDE DAS',DM.ATCadEmpNOMEMP.AsString) <> 0 then
    if (Pos('Fontes',cDir) <> 0) or (Pos('fontes',cDir) <> 0) or (Pos('FONTES',cDir) <> 0) then
      cArquivo := 'c:\datanet\fontes\NF'+Copy(DM.ATCadPd1NOTAFISC.AsString,4,6)+'.xml'
    else
      cArquivo := 'f:\datanet\NF'+Copy(DM.ATCadPd1NOTAFISC.AsString,4,6)+'.xml'
  else
    exit;

  Timer1.Enabled := False;

    Versao  := '4.00';       
    licenca := '';

    Ctpamb  := DM.ATCadPd1TIPOAMBXML.AsString;
    if (cTpAmb = '1') then    // producao
       begin
        if Pos('SEDE DAS',DM.ATCadEmpNOMEMP.AsString) <> 0 then
          licenca := '4044269873d1c60e47d897285d53263a7a3e62779a2f5a4ac73e5c30c76f71d92005111047bd4c6b44e62a557b80212b9c853a259340ba489c624200d90fc2b0';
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

            // NfeAssinada := Util.EnviaNfe2g(siglaWS,NFe,nomeCertificado,Versao,msgDados,msgRetWS,cStat,msgResultado,nroRecibo,dhRecbto,tMed, proxy, usuario, senha, licenca);
            NfeAssinada := Util.EnviaNFSincrono(siglaWS,NFe,nomeCertificado,Versao,msgDados,msgRetWS,cStat,msgResultado,nroRecibo,dhRecbto,tMed, proxy, usuario, senha, licenca);

            Screen.Cursor := CrDefault;

            // if cStat = 103 then     // lote recebido com sucesso
            if cStat = 100 then     // lote recebido com sucesso
              begin
                // grava numero recibo no pd1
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
          
          {
          Util := CoUtil.Create;
          xmlAssinado := Util.Assinar(NFe, 'infNFe', nomeCertificado, resultado, msgResultado);

         if resultado = 5300 then   // 5300 Assinatura realizada com sucesso.
            begin
              // faz a consulta se já autorizou o uso da nfe
              Util.buscanfe2g(siglaWS, tpamb, xmlAssinado ,nroRecibo, nomeCertificado, Versao, msgDados,msgretWS,cStat, msgResultado,nroProtocolo,dhProtocolo,cMsg,xMsg,proxy, usuario, senha,licenca);
            end;

          if cStat = 204 then  // Rejeição: Duplicidade de NF-e.
            begin
              // se DUPLICIDADE, pega o protocolo de autorizacao
              cStat := Util.consultaNF2G(siglaWS, tpamb, nomeCertificado, Versao, msgDados, msgretWS, msgResultado,DM.ATCadPd1CHAVEDANFE.AsString , proxy, usuario, senha);
            end;
          }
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


              nPosi := Pos('nProt',msgRetWS);
              cProtoc := copy(msgRetWS,nPosi+6,15);

              nPosi := Pos('dhRecbto',msgRetWS);
              cProtoc := cProtoc + ' - '+copy(msgRetWS,nPosi+17,02)+'/'     // data  2011-03-21T21:58:48
                                        +copy(msgRetWS,nPosi+14,02)+'/'     // data
                                        +copy(msgRetWS,nPosi+09,04);        // data

              cProtoc := cProtoc + ' - '+copy(msgRetWS,nPosi+20,08);        // hora 11-03-21T21:58:48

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
              if Pos('SEDE',DM.ATCadEmpNOMEMP.AsString) <> 0 then
                if (Pos('Fontes',cDir) <> 0) or (Pos('fontes',cDir) <> 0) or (Pos('FONTES',cDir) <> 0) then
                  moveFile(pchar('c:\DATANET\FONTES\'+nomearq),pchar('c:\DATANET\FONTES\XML\'+nomearq))
                else
                  moveFile(pchar('f:\DATANET\'+nomearq),pchar('f:\DATANET\XML\'+nomearq));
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
        // Imprimindo DANFE...
        begin
          if ((DM.ATCadPd1NUMRECIBO.AsString <> '') and
              (DM.ATCadPd1NUMPROTOC.AsString <> '') and
              (DM.ATCadPd1CONTINGENC.AsString <> '2') and
              (DM.ATCadPd1IMPDANFE.AsString  =  '')) then
            begin
              lSegundaVez := True;     // gera os DANFEs em pdf
              RvSystemDANFE.DoNativeOutput := False;
              RvSystemDANFE.DefaultDest    := rdFile;
              RvSystemDANFE.SystemOptions  := RvSystemDANFE.SystemOptions - [soShowStatus];
              RvSystemDANFE.SystemFiler.StatusFormat := 'Gerando PDF pag. %p';
              RvSystemDANFE.RenderObject   := RvRenderPDF1;
              RvSystemDANFE.SystemSetups   := RvSystemDANFE.SystemSetups - [ssAllowSetup];
              RvSystemDANFE.Execute;

              ShellExecute(Application.handle, 'print',PChar(RvSystemDANFE.OutputFileName), nil,nil,SW_HIDE);   // SW_HIDE
              ///ShellExecute(Application.handle, 'open',PChar(RvSystemDANFE.OutputFileName), nil,nil,SW_NORMAL);     // SW_HIDE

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
                      '(flagnfe <> " ") and (flagnf = "F") and '+
                      '((contingenc = "1") or (contingenc = "7"))  )';

  if ckbEmProc.Checked then
    cFiltroEmProc  := '((Pos("103",RTSEFAZ)>0)or'+
                       '(Pos("104",RTSEFAZ)>0)or'+
                       '(Pos("105",RTSEFAZ)>0) )';

  if ckbRejeitados.Checked then
    cFiltroRejeitados := '(Pos("Rejeição",RTSEFAZ)>0 )';

  if ckbNFECanceladas.Checked then
    cFiltroCanceladas := '(Pos("101",RTSEFAZ)>0  )';

  if ckbImprimindo.Checked then
    cFiltroImprimindo := '((numprotoc <> "               ") and (impdanfe = " ") and (Pos("101",RTSEFAZ)=0) )';

  if ckbImpresso.Checked then
    cFiltroImpressos := '((numprotoc <> "               ") and (impdanfe = "S") )';

  if ckbAutorizados.Checked then
    cFiltroAutorizados := '( (numprotoc <> "               ") and (Pos("100",RTSEFAZ)>0)  )';

  DM.ATCadPd1.Active := False;
  DM.ATCadPd1.Active := True;
  DM.ATCadPd1.Filter := '('+cFiltroEnviar+'or'+
                        cFiltroEmProc+'or'+
                        cFiltroRejeitados+'or'+
                        cFiltroAutorizados+'or'+
                        cFiltroImprimindo+'or'+
                        cFiltroImpressos+'or'+
                        cFiltroCanceladas+')AND(flagsit<>"9")and(cart17 <> "C")';
  DM.ATCadPd1.Filtered := False;
  DM.ATCadPd1.Filtered := True;

  DM.ATCadPd1.SetOrder(12);  // STR(CAMINHAO,2)+NOTAFISC
  DM.ATCadPd1.GoTop;
  if ckbProcessamento.Checked then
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
end;

procedure TFormEnviaImprime.RvSystemDanfeBeforePrint(Sender: TObject);
begin
with Sender as TBaseReport do
  begin
    SelectPaper('A4');
  end;
end;

procedure TFormEnviaImprime.RvSystemDanfePrint(Sender: TObject);
var
  cTipo,cNatu,cCNPJ,cInsc,cDspCliente,cCep:string;
  cLot1,aux,micmretido,moperfisc,cCampoAux:string;
  nTotItens,nTotPagNot,TotItemPag,nPagAtuNot,nAliquo:Real;
  nTotIteNot,nFator,nLinha:real;
  nResultado,nPreVenda:Real;
  nSeqItem:Integer;
  lAvisoOrdem:Boolean;
  y,nTotBas,TamCam,LtQtdeFat:integer;
  Bitmap:TBitmap;
  cNotaIni,cNotaFin,menspro,letras,cChave,cLinhaBas:string;
begin
  with Sender as TBaseReport do
    begin
      cNotaIni := copy(DM.ATCadPd1NOTAFISC.AsString,4,6);
      while true do
        begin
          nPagAtuNot := 1;
          CarregaIBSCBS;    // dados de IBS/CBS/IS lidos do XML (NT 2026.010)
          TotItemPag := ItensPorPagina(True); // deixar sempre 2 linhas para mensagens. Obs: mudar tb no if...

          // filtra tens somente da prenota atual devido somaitens()
          DM.ATCadPd2.DisableControls;
          DM.ATCadPd2.Scoped := False;
          DM.ATCadPd2.SetOrder(9);
          DM.ATCadPd2.ScopeBegin := DM.ATCadPd1NUMPRENOT.AsString;
          DM.ATCadPd2.ScopeEnd   := DM.ATCadPd1NUMPRENOT.AsString;
          DM.ATCadPd2.Scoped := True;

          SetFont('Arial',10);
          nLinha := 3.1;
          nTotPagNot := somaitens();   // retorna o total de paginas...
          PrintXY(9.3,nLinha,'Pag: 1/ '+FloatToStr(nTotPagNot));
          DM.ATCadPd1.Edit;
          DM.ATCadPd1CONTAPAG.AsVariant := 0;   // usado na propriedade OnNewPage do RvSystemDanfe
          DM.ATCadPd1.Post;                     // o valor 0, desenha a pagina completa, ou seja, com os dados do destinatário
                                                // o valor maior que 0, desenha página aumentando o número deitens impressos

          aux := FloatToStr(DM.ATCadPd1NATOPE.AsVariant);
          aux := copy(aux,1,1);
///          if Dm.ATCadPd1FLAGSCAN.AsString = 'S' then
//            PrintXY(8.2,3.5,'900')   // serie da nota
//          else
            if (aux = '5') OR (aux = '6') OR (aux = '7') then
              PrintXY(8.2,3.5,'3')   // serie da nota
            else
              PrintXY(8.2,3.5,'4');  // serie da nota

          SetFont('Arial',7);
          cNatu := natureza(DM.ATCadPd1NATOPE.AsVariant); // pega descricao do CFOP
          nLinha := 4.95;
          PrintXY(1.2,nLinha,cNatu);                   // cfop + descricao do cfop

          cChave := copy(DM.ATCadPd1CHAVEDANFE.AsString,01,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,05,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,09,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,13,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,17,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,21,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,25,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,29,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,33,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,37,4)+' '+
                    copy(DM.ATCadPd1CHAVEDANFE.AsString,41,4);
          PrintXY(10.7,4.95,cChave);

          if DM.ATCadPd1FLAGSCAN.AsString = 'S' then
            recebetotaisnota('EMITIDA EM CONTIGENCIA (SVC-RS), DEVIDO AMBIENTE DE PRODUCAO INDISPONIVEL');

          recebetotaisnota('Protocolo de Autorização: '+DM.ATCadPd1NUMPROTOC.AsString);

          nLinha := 5.5;
          PrintXY(1.2,nLinha,'0179264-40');
          PrintXY(13.5,nLinha,'40.868.234/0001-70');
          PrintXY(7.1,nLinha,DM.ATCadPd1INSCSUBST.AsString);                     //
          if gCRT <> '' then
            PrintXY(10.9,nLinha,NomeCRT(gCRT));    // codigo do regime tributario (NT 4.2)

          if lSegundaVez then     // primeira vez está gerando os boletos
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

          nLinha := 6.5;
          if DM.ATCadCliCODCLI.AsString = DM.ATCadEmpCODCLIBAL.AsString then
            PrintXY(1.2,nLinha,DM.ATCadPd1NOMCLIPED.AsVariant+' - '+DM.ATCadCliCODCLI.AsString)
          else
            PrintXY(1.2,nLinha,DM.ATCadCliRAZSOCCLI.AsVariant+' - '+DM.ATCadCliCODCLI.AsString);

          if DM.ATCadCliPESFISJUR.AsString = 'J' then
            cCNPJ := formatacnpj(DM.ATCadCliCGCCLI.AsString)
          else
            cCNPJ := DM.ATCadCliCPFCLI.AsString;

          PrintXY(12.3,nLinha,cCNPJ);
          PrintXY(17.3,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTEMIS.AsVariant));                     //

          nLinha := 7.05;
          PrintXY(1.2,nLinha,DM.ATCadCliENDCLI.AsString);
          PrintXY(10.3,nLinha,DM.ATCadCliBAIRCLI.AsString);

          ccep := copy(DM.ATCadCliCEPCLI.AsString,1,5)+'-'+copy(DM.ATCadCliCEPCLI.AsString,6,3);
          PrintXY(14.8,nLinha,ccep);

          if DM.ATCadPd1DTSAIDA.Value = 0 then
            PrintXY(17.3,nLinha,'')
          else
            PrintXY(17.3,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTSAIDA.AsVariant));

          nLinha := 7.55;
          PrintXY(1.2,nLinha,DM.ATCadCliCIDCLI.AsString);
          cCampoAux := Copy(DM.ATCadCliTELCLI.AsString,1,8)+'-'+Copy(DM.ATCadCliTELCLI.AsString,9,8);
          PrintXY(7.3,nLinha,cCampoAux);
          PrintXY(11.2,nLinha,DM.ATCadCliESTCLI.AsString);

          if (DM.ATCadCliINSCESCLI.AsString <> '') and (DM.ATCadCliINSCESCLI.AsString <> '00000         ') then
            cInsc := formatainsc(DM.ATCadCliINSCESCLI.AsString,DM.ATCadCliESTCLI.AsString)
          else
            cInsc := 'ISENTO';

          PrintXY(12.3,nLinha,cInsc);
          PrintXY(17.3,nLinha,'');

          if Pos(cnatu,'1.102,1.202,5.908,5.910,5.910,6.901,'+
                       '5.152,6.152,1.441,2.441,'+
                       '5.911,5.912,5.913,5.914,'+
                       '5.556,6.556,'+
                       '5.917,5.918,6.920,5.927,5.949,'+
                       '2.102,2.202,6.908,6.910,'+
                       '6.911,6.912,6.913,6.914,'+
                       '6.917,6.918,6.927,6.949,') = 0 then
            begin
              nLinha := 8.25;
              if DM.ATCadPd1PRAZOLIM1.Value = 0 then begin
                  PrintXY(1.2,nLinha,DM.ATCadPd1NOTAFISC.AsString+'-1/'+DM.ATCadPd1NUMDUPLIC.AsString);
                  PrintXY(3,nLinha,'A Vista');
                  PrintXY(4.5,nLinha,Format('%10.2f',[DM.ATCadPd1VALFATPZ1.AsFloat]));
              end else if DM.ATCadPd1PRAZOLIM1.Value > 0 then begin
                  PrintXY(1.2,nLinha,DM.ATCadPd1NOTAFISC.AsString+'-1/'+DM.ATCadPd1NUMDUPLIC.AsString);
                  PrintXY(3.2,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTSAIDA.AsVariant+DM.ATCadPd1PRAZOLIM1.AsVariant));
                  PrintXY(4.7,nLinha,Format('%10.2f',[DM.ATCadPd1VALFATPZ1.AsFloat]));
              end;

              if DM.ATCadPd1PRAZOLIM2.Value > 0 then
                begin
                  PrintXY(8,nLinha,DM.ATCadPd1NOTAFISC.AsString+'-2/'+DM.ATCadPd1NUMDUPLIC.AsString);
                  PrintXY(10,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTSAIDA.AsVariant+DM.ATCadPd1PRAZOLIM2.AsVariant));
                  PrintXY(12,nLinha,Format('%10.2f',[DM.ATCadPd1VALFATPZ2.AsFloat]));
                end;

              if DM.ATCadPd1PRAZOLIM3.Value > 0 then
                begin
                  PrintXY(15,nLinha,DM.ATCadPd1NOTAFISC.AsString+'-3/'+DM.ATCadPd1NUMDUPLIC.AsString);
                  PrintXY(17,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTSAIDA.AsVariant+DM.ATCadPd1PRAZOLIM3.AsVariant));
                  PrintXY(19,nLinha,Format('%10.2f',[DM.ATCadPd1VALFATPZ3.AsFloat]));
                end;

              nLinha := 8.5;
              if DM.ATCadPd1PRAZOLIM4.Value > 0 then
                begin
                  PrintXY(1.2,nLinha,DM.ATCadPd1NOTAFISC.AsString+'-4/'+DM.ATCadPd1NUMDUPLIC.AsString);
                  PrintXY(3.2,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTSAIDA.AsVariant+DM.ATCadPd1PRAZOLIM4.AsVariant));
                  PrintXY(4.7,nLinha,Format('%10.2f',[DM.ATCadPd1VALFATPZ4.AsFloat]));
                end;

              if DM.ATCadPd1PRAZOLIM5.Value > 0 then
                begin
                  PrintXY(8,nLinha,DM.ATCadPd1NOTAFISC.AsString+'-5/'+DM.ATCadPd1NUMDUPLIC.AsString);
                  PrintXY(10,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTSAIDA.AsVariant+DM.ATCadPd1PRAZOLIM5.AsVariant));
                  PrintXY(12,nLinha,Format('%10.2f',[DM.ATCadPd1VALFATPZ5.AsFloat]));
                end;

              if DM.ATCadPd1PRAZOLIM6.Value > 0 then
                begin
                  PrintXY(15,nLinha,DM.ATCadPd1NOTAFISC.AsString+'-6/'+DM.ATCadPd1NUMDUPLIC.AsString);
                  PrintXY(17,nLinha,FormatDateTime('dd/mm/yyyy',DM.ATCadPd1DTSAIDA.AsVariant+DM.ATCadPd1PRAZOLIM6.AsVariant));
                  PrintXY(19,nLinha,Format('%10.2f',[DM.ATCadPd1VALFATPZ6.AsFloat]));
                end;
            end;

          cnatu := FloatToStr(DM.ATCadPd1NATOPE.AsVariant);
          cnatu := copy(cnatu,1,1)+'.'+copy(cnatu,3,3);

          SetFont('Arial',8);

          nLinha := 9.5;
          if  DM.ATCadCliESTCLI.AsString <> 'PE' then
            begin
              PrintXY(3.2,nLinha,Format('%10.2f',[DM.ATCadPd1VALBASICM.AsFloat]));
              PrintXY(7,nLinha,Format('%10.2f',[DM.ATCadPd1VALICMNOT.AsFloat]));
            end
          else
            begin
              PrintXY(3.2,nLinha,Format('%10.2f',[DM.ATCadPd1VALBASICM.AsFloat]));
              PrintXY(7,nLinha,Format('%10.2f',[DM.ATCadPd1VALICMNOT.AsFloat]));
            end;

          PrintXY(11.0,nLinha,Format('%10.2f',[DM.ATCadPd1VALBASRET.AsFloat]));
          PrintXY(15.0,nLinha,Format('%10.2f',[DM.ATCadPd1VALICMRET.AsFloat]));

          IF (DM.ATCadPd1TOTBRUDANF.AsFloat = 0) then
            nPreVenda := DM.ATCadPd1TOTFATBRU.AsFloat
          else
            nPreVenda := DM.ATCadPd1TOTBRUDANF.AsFloat;

          PrintXY(19.0,nLinha,Format('%10.2f',[nPreVenda]));

          nLinha := 10.0;
          PrintXY(3.35,nLinha,Format('%10.2f',[DM.ATCadPd1VALFRETE.AsFloat]));
          PrintXY(7,nLinha,Format('%10.2f',[DM.ATCadPd1TOTDESPRO.AsFloat + DM.ATCadPd1VALDESCOM.AsFloat]));
          PrintXY(11.2,nLinha,Format('%10.2f',[0.00]));
          PrintXY(15.0,nLinha,Format('%10.2f',[DM.ATCadPd1VALIPINOT.AsFloat]));
          PrintXY(19.0,nLinha,Format('%10.2f',[DM.ATCadPd1VALLIQFAT.AsFloat+
                                             DM.ATCadPd1VALICMRET.AsFloat+
                                             DM.ATCadPd1VALRETICM.AsFloat+
                                             DM.ATCadPd1VALFRETE.AsFloat+
                                             DM.ATCadPd1VALIPINOT.AsFloat+
                                             DM.ATCadPd1VALREPASS.AsFloat]));

          if gTemIBS then
            begin
              // bloco 'TOTAL DO IBS / CBS / IS' (NT 4.1) - logo apos o total do ICMS/IPI
              PrintXY( 1.2,11.0,Moeda(gvCBS));
              PrintXY( 5.7,11.0,Moeda(gvIBSUF));
              PrintXY(10.2,11.0,Moeda(gvIBSMun));
              PrintXY(15.2,11.0,Moeda(gvIS));
              if gTemMono then
                begin
                  if gvIBSMono <> '' then PrintXY( 1.2,11.5,Moeda(gvIBSMono));
                  if gvCBSMono <> '' then PrintXY( 5.7,11.5,Moeda(gvCBSMono));
                  if gvIBSMonoRet <> '' then PrintXY(10.2,11.5,Moeda(gvIBSMonoRet));
                  if gvCBSMonoRet <> '' then PrintXY(15.2,11.5,Moeda(gvCBSMonoRet));
                end;
            end;

          if DM.ATCadPd1CODTRA.AsString <> '' then
            begin
              nLinha := 11.2+gDesl;
              DM.ATCadTra.SetOrder(1);
              DM.ATCadTra.Seek(DM.ATCadPd1CODTRA.AsString);
              PrintXY(1.2,nLinha,DM.ATCadTraNOMTRA.AsVariant);
              PrintXY(11.8,11+gDesl,'1');
              PrintXY(14.0,nLinha,DM.ATCadTraPLACAVEI.AsVariant);
              PrintXY(16.2,nLinha,DM.ATCadTraESTTRA.AsVariant);
              cCNPJ := formatacnpj(DM.ATCadTraCGCTRA.AsString);
              PrintXY(17.0,nLinha,cCNPJ);
              nLinha := 11.8+gDesl;
              PrintXY(1.2,nLinha,DM.ATCadTraENDTRA.AsString+' - '+DM.ATCadTraBAIRTRA.AsString);
              PrintXY(9.7,nLinha,DM.ATCadTraCIDTRA.AsVariant);
              PrintXY(16.2,nLinha,DM.ATCadTraESTTRA.AsVariant);
              PrintXY(17.6,nLinha,DM.ATCadTraINSCTRA.AsVariant);
            end;

          nLinha := 12.4+gDesl;
          PrintXY(2.0,nLinha,DM.ATCadPd1VOLUMES.AsVariant);
          PrintXY(4.2,nLinha,'CAIXA(S)');
          PrintXY(16,nLinha,DM.ATCadPd1PESOBRU.AsString+' KG');
          PrintXY(19.5,nLinha,DM.ATCadPd1PESO.AsString+' KG');
          PrintXY(10.7,nLinha,DM.ATCadPd1CONTROLE.AsString);

          SetFont('Courier new',7);
          Bold := False;

          DM.ATCadSet.SetOrder(1);  // codset
          DM.ATCadSet.Seek(DM.ATCadPd1CODSET.AsString);

          PrintXY(2.6,22.7,trim(DM.ATCadPd1MENSNOT1.AsString+' '+
                                DM.ATCadPd1MENSNOT2.AsString+' '+
                                DM.ATCadPd1MENSNOT3.AsString+' '+
                                DM.ATCadPd1MENSNOT4.AsString+' '+
                                DM.ATCadPd1MENSNOT5.AsString)+' '+
                                '- SETOR: '+DM.ATCadPd1CODSET.AsString+' - '+DM.ATCadSetNOMSET.AsString+
                                '  - Pedido: '+copy(DM.ATCadPd1NUMPED.AsString,1,7)+
                                '  - Caminhao: '+DM.ATCadPd1CAMINHAO.AsString);

          if (DM.ATCadPd1TOTBRUREP.AsFloat > 0) then
            begin
              //recebetotaisnota('* TOT. PROD. S/ REPASSE: '+DM.ATCadPd1TOTBRUREP.AsFloat);
              recebetotaisnota('REPASSE ICMS: '+DM.ATCadPd1VALREPASS.AsString);
            end;

          if (DM.ATCadPd1VALTOTCRED.AsFloat > 0) then
            recebetotaisnota('CRED.ICMS NAO LANCADO PELA ENTRADA: '+DM.ATCadPd1VALTOTCRED.AsString);

          nTotBas   := 0;
          cLinhaBas := '';
{
          if (DM.ATCadPd1VALBASICM1.AsFloat > 0) then
            begin
              nTotBas := nTotBas + 1;

              nAliquo := (DM.ATCadPd1VALICMNOT1.Value / DM.ATCadPd1VALBASICM1.Value) * 100;
              cLinhaBas := cLinhaBas +'BC '+FloatToStr(nAliquo)+'% ==> '+DM.ATCadPd1VALBASICM1.AsString+
                                      '  ICMS ==> '+DM.ATCadPd1VALICMNOT1.AsString
            end;
          if (DM.ATCadPd1VALBASICM2.AsFloat > 0)  then
            begin
              nTotBas := nTotBas + 1;
              cLinhaBas := cLinhaBas +'  BC 12% ==> '+DM.ATCadPd1VALBASICM2.AsString+
                                      '  ICMS ==> '+DM.ATCadPd1VALICMNOT2.AsString;
              if (DM.ATCadPd1VALBASRE2.AsFloat > 0) and (DM.ATCadCliESTCLI.AsString <> 'PE') then
                begin
                  recebetotaisnota('  BC ANTEC. ==> '+DM.ATCadPd1VALBASRE2.AsString+
                                   '  ICMS ==> '+Format('%8.2f',[(DM.ATCadPd1VALBASRE2.AsFloat/100*DM.ATCadCliICMCRECLI.AsFloat)]));
                  nTotBas := nTotBas + 1;
                end
            end;
          if (DM.ATCadPd1VALBASICM3.AsFloat > 0) then
            begin
              nTotBas := nTotBas + 1;
              cLinhaBas := cLinhaBas +'  BC 17% ==> '+DM.ATCadPd1VALBASICM3.AsString+
                                      '  ICMS ==> '+DM.ATCadPd1VALICMNOT3.AsString
            end;
          if (DM.ATCadPd1VALBASICM4.AsFloat > 0) then
            begin
              nTotBas := nTotBas + 1;
              cLinhaBas := cLinhaBas +'  BC 25% ==> '+DM.ATCadPd1VALBASICM4.AsString+
                                      '  ICMS ==> '+DM.ATCadPd1VALICMNOT4.AsString
            end;
}
          if nTotBas > 1 then
            recebetotaisnota(cLinhaBas);

          //IF DM.ATCadCliNOMCLI.AsString <> '' then
          // recebetotaisnota(DM.ATCadCliNOMCLI.AsString);

          if DM.ATCadPd1CODMEN.AsString = '10' then
            begin
              recebetotaisnota('>> '+DM.ATCadEmpMENSPED10.AsString+' <<');
            end;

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

          nTotItens := 0;
          nSeqItem  := 0;
          lAvisoOrdem := False;
          nFator    := 0.8;     // usado para pular linha a cada 0.3 milimetros

          letras  := '';
          menspro := '';
          DM.ATCadPd2.GoTop;
          while not DM.ATCadPd2.Eof do
            begin
              if (DM.ATCadPd2QUANTFAT.Value > 0) then
                begin
                  DM.ATCadPro.SetOrder(1);
                  DM.ATCadPro.Seek(DM.ATCadPd2CODPRO.AsString);

                  // o uso de fontes mono-espaçadas nos relatórios (aquelas em que qualquer
                  // caracter possui o mesmo tamanho), por exemplo a Courier new.
                  // Essa não é uma boa técnica, porém não é regra.
                  // Eu, particularmente, prefiro as fontes TrueType Verdana ou Tahoma.
                  //SetFont('Courier new',5);
                  SetFont('Courier new',7);
                  Bold := True;

                  if nPagAtuNot = 1 then
                    nLinha := nfator+12.8+gDesl    // 13.6 corresponde a linha na primeira pagina
                  else
                    nLinha := nfator+6.5;    // 6.5 corresponde a linha nas paginas maiores que 1

                  if (DM.ATCadProCLASFISC.AsString = 'S') and (Pos(DM.ATCadProOPCAO.AsString,'P,N')>0) then
                    PrintXY(1.2,nLinha,DM.ATCadPd2CODPRO.AsVariant+DM.ATCadProOPCAO.AsVariant+'.')
                  else
                    PrintXY(1.2,nLinha,DM.ATCadPd2CODPRO.AsVariant+DM.ATCadProOPCAO.AsVariant);

                  //if (DM.ATCadProREPASSE.AsString = '*') and (DM.ATCadPd1VALREPASS.AsFloat > 0) then
                  //  PrintXY(4.5,nLinha,'*');

                  menspro := '';
                  if DM.ATCadProMENSPRO.AsString <> '' then
                    menspro := '('+DM.ATCadProMENSPRO.AsString+')';

                  IF (DM.ATCadCliDEC24891.AsString = 'S') AND (DM.ATCadProDEC24891.AsString = 'S') AND
                     (DM.ATCadPd2DEC24891.AsString = 'S') AND (Pos('H',letras) = 0) then
                    begin
                      letras := letras + 'H';
                      menspro := '(H)';
                      recebemenspro('H');  // QUARDA NA MATRIZ PARA MOSTRAR NOS DADOS ADCIONAIS
                    end
                  ELSE IF (DM.ATCadCliDEC27541.AsString = 'S') and (DM.ATCadProDEC27541.AsString = 'S') AND
                      (DM.ATCadPd2DEC27541.AsString = 'S') AND (Pos('I',letras) = 0) then
                    begin
                      letras   := letras + 'I';
                      menspro := '(I)';
                      recebemenspro('I');  // QUARDA NA MATRIZ PARA MOSTRAR NOS DADOS ADCIONAIS
                    end
                  ELSE IF (moperfisc = '1') AND (DM.ATCadProMENSPRO.AsString = 'A') then
                      letras   := letras + ''
                  ELSE IF (DM.ATCadCliICMRETIDO.AsString = 'S') AND (Pos(micmretido,'245') <> 0) then
                      letras   := letras + ''
                  ELSE IF (DM.ATCadProMENSPRO.AsString <> '') AND (Pos(DM.ATCadProMENSPRO.AsString,letras) = 0) then
                    begin
                      letras  := letras + DM.ATCadProMENSPRO.AsString;
                      menspro := '('+DM.ATCadProMENSPRO.AsString+')';
                      recebemenspro(DM.ATCadProMENSPRO.AsString); // QUARDA NA MATRIZ PARA MOSTRAR NOS DADOS ADCIONAIS
                    end;

                  PrintXY(2.6,nLinha,DM.ATCadPd2DESCPRO.AsString);
                  PrintXY(8.4,nLinha,menspro);
                  PrintXY(8.9,nLinha,DM.ATCadProCLASSFISC.AsString);

                  IF DM.ATCadPd2CODAPR.AsString = '999'  then
                    PrintXY(10.4,nLinha,DM.ATCadProUNIDPRO.AsString)
                  ELSE
                    begin
                      DM.ATCadApr.SetOrder(1);
                      DM.ATCadapr.Seek(DM.ATCadPd2CODAPR.AsString);
                      PrintXY(10.4,nLinha,DM.ATCadAprUNID.AsString);
                    end;

                  PrintXY(11,nLinha,DM.ATCadPd2SITTRIB.AsString);
                  PrintXY(11.6,nLinha,DM.ATCadPd2CFOP.AsString);

                  TamCam := Length(DM.ATCadPd2QUANTFAT.AsString);
                  aux := Copy('      '+DM.ATCadPd2QUANTFAT.AsString,1+TamCam,6);
                  PrintXY(12.5,nLinha,aux);    // alinhado a direita
                  //PrintXY(13.0,nLinha,DM.ATCadPd2QUANTFAT.AsString);

                  IF (DM.ATCadPd2PREVENDANF.AsFloat = 0) then
                    nPreVenda := DM.ATCadPd2PREVENDA.AsFloat
                  else
                    nPreVenda := DM.ATCadPd2PREVENDANF.AsFloat;

                  PrintXY(13.5,nLinha,Format('%10.2f',[nPreVenda]));
                  PrintXY(14.9,nLinha,Format('%10.2f',[nPreVenda*DM.ATCadPd2QUANTFAT.AsFloat]));

                  if DM.ATCadPd2ALIQUOTA.Value > 0 then
                    begin
                      PrintXY(15.9,nLinha,Format('%10.2f', [nPreVenda*DM.ATCadPd2QUANTFAT.AsFloat]));
                      PrintXY(17.2,nLinha,Format('%10.2f',[(nPreVenda*DM.ATCadPd2QUANTFAT.AsFloat)/100*DM.ATCadPd2ALIQUOTA.Value]));
                    end;

                  //PrintXY(20.0,nLinha,Format('%2.0f',[(DM.ATCadCliICMCRECLI.AsVariant]));
                  TamCam := Length(DM.ATCadPd2ALIQUOTA.AsString);
                  aux := Copy('  '+DM.ATCadPd2ALIQUOTA.AsString,1+TamCam,2);
                  // PrintXY(20,nLinha,aux);
                  // PrintXY(20,nLinha,aux);
                  PrintXY(19.96,nLinha,Format('%5.2f', [DM.ATCadPd2ALIQUOTA.AsFloat]));

                  if DM.ATCadPd2ICMSSUBST.Value > 0 then
                     PrintXY(18.95,nLinha,Format('%5.2f',[DM.ATCadPd2ICMSSUBST.AsFloat]));

                  // colunas da linha principal do item + 2a linha com IBS/CBS/IS (NT 4.3)
                  nSeqItem := nSeqItem + 1;
                  // confere a ordem: o item impresso deve ser o n-esimo <det> do XML (compara cProd)
                  if gTemIBS and (not lAvisoOrdem) and (ProdItemXML(nSeqItem) <> '') and
                     (SoCodigo(ProdItemXML(nSeqItem)) <> SoCodigo(DM.ATCadPd2CODPRO.AsString)) then
                    begin
                      lAvisoOrdem := True;
                      recebetotaisnota('ATENCAO: IBS/CBS do item '+IntToStr(nSeqItem)+' pode nao corresponder ao XML (cProd '+
                                       ProdItemXML(nSeqItem)+' x '+DM.ATCadPd2CODPRO.AsString+')');
                    end;
                  ColunasItens(TBaseReport(Sender),nLinha-0.27,nLinha+0.03);
                  if gTemIBS then
                    begin
                      SetFont('Arial',5);
                      Bold := False;
                      PrintXY(2.6,nLinha+0.3,LinhaItemIBS(nSeqItem));
                    end;

                  nFator := nFator + 0.3*LinhasPorItem;

                  nTotItens := nTotItens + 1;
                  DM.ATCadPd2.Next;

                  while (DM.ATCadPd2QUANTFAT.AsVariant = 0) and
                        (not DM.ATCadPd2.Eof) do
                    begin
                      DM.ATCadPd2.Next;
                    end;

                  Bold := False;

                  SetFont('Arial',7);
                  if (nTotItens >= TotItemPag) and (not DM.ATCadPd2.Eof) then
                    Begin
                      ColunasItens(TBaseReport(Sender),nLinha+0.3*LinhasPorItem-0.27,23.0);
                      SetFont('Courier new',5);
                      Bold := False;
                      PrintXY(1.2,24.00,matriz[1]);
                      PrintXY(1.2,24.20,matriz[2]);
                      PrintXY(1.2,24.40,matriz[3]);
                      PrintXY(1.2,24.60,matriz[4]);
                      PrintXY(1.2,24.80,matriz[5]);
                      PrintXY(1.2,25.00,matriz[6]);
                      PrintXY(1.2,25.20,matriz[7]);
                      PrintXY(1.2,25.40,matriz[8]);
                      PrintXY(1.2,25.60,matriz[9]);
                      PrintXY(1.2,25.80,matriz[10]);
                      for y := 1 to 10 do
                        begin
                          matriz[y] := '';
                        end;
                      letras  := '';
                      menspro := '';
                      nTotItens := 0;
                      nFator    := 0.3;    // usado para pular linha a cada 0.3 milimetros
                      TotItemPag := ItensPorPagina(False);     // a partir da segunda pagina...
                      nPagAtuNot := nPagAtuNot + 1;

                      lContaPag := 1;
                      {
                      DM.ATCadPd1.Edit;
                      DM.ATCadPd1CONTAPAG.AsInteger := 1;   // usado na propriedade OnNewPage  do RvSystemDanfe
                      DM.ATCadPd1.Post;
                      DM.ATCadPd1.Commit;
                      }                                   // o valor maior que 0, desenha página aumentando o número deitens impressos
                      NewPage;

                      SetFont('Arial',7);
                      nLinha := 3.1;
                      PrintXY(9.3,nLinha,'Pag: '+FloatToStr(nPagAtuNot)+'/'+FloatToStr(nTotPagNot));

                      aux := FloatToStr(DM.ATCadPd1NATOPE.AsVariant);
                      aux := copy(aux,1,1);
                      if (aux = '5') OR (aux = '6') OR (aux = '7') then
                        PrintXY(8.2,3.5,'3')   // serie da nota
                      else
                        PrintXY(8.2,3.5,'4');  // serie da nota

                      nLinha := 4.95;
                      cNatu := natureza(DM.ATCadPd1NATOPE.AsVariant); // pega descricao do CFOP
                      PrintXY(1.2,nLinha,cNatu);                      // cfop + descricao do cfop

                      if DM.ATCadPd1FLAGSCAN.AsString = 'S' then
                         recebetotaisnota('EMITIDA EM CONTIGENCIA (SVC-RS), DEVIDO AMBIENTE DE PRODUCAO INDISPONIVEL');
                         
                      recebetotaisnota('Protocolo de Autorização: '+DM.ATCadPd1NUMPROTOC.AsString);

                      nLinha := 5.5;
                      PrintXY(1.2,nLinha,'0179264-40');
                      PrintXY(13.5,nLinha,'40.868.234/0001-70');
                      PrintXY(7.1,nLinha,DM.ATCadPd1INSCSUBST.AsString);                     //
                      if gCRT <> '' then
                        PrintXY(10.9,nLinha,NomeCRT(gCRT));    // codigo do regime tributario (NT 4.2)

                      PrintXY(10.7,4.95,cChave);

                      nTotItens := 0;
                      nFator    := 0.3;     // usado para pular linha a cada 0.3 milimetros

                      letras  := '';
                      menspro := '';
                    end
                  else if DM.ATCadPd2.Eof then
                    begin
                      ColunasItens(TBaseReport(Sender),nLinha+0.3*LinhasPorItem-0.27,23.0);
                      SetFont('Courier new',5);
                      Bold := False;
                      PrintXY(1.2,24.00,matriz[1]);
                      PrintXY(1.2,24.20,matriz[2]);
                      PrintXY(1.2,24.40,matriz[3]);
                      PrintXY(1.2,24.60,matriz[4]);
                      PrintXY(1.2,24.80,matriz[5]);
                      PrintXY(1.2,25.00,matriz[6]);
                      PrintXY(1.2,25.20,matriz[7]);
                      PrintXY(1.2,25.40,matriz[8]);
                      PrintXY(1.2,25.60,matriz[9]);
                      PrintXY(1.2,25.80,matriz[10]);
                      for y := 1 to 10 do
                        begin
                          matriz[y] := '';
                        end;
                    end;
                end
              else
                DM.ATCadPd2.Next;
            end;
            lContaPag := 0;
            DM.ATCadPd1.Edit;
            DM.ATCadPd1CONTAPAG.AsVariant := 0;   // usado na propriedade OnNewPage  do RvSystemDanfe
            DM.ATCadPd1.Post;                     // o valor 0, desenha a pagina completa, ou seja, com os dados do destinatário
            nPagAtuNot := 1;

            cNotaFin := copy(DM.ATCadPd1NOTAFISC.AsString,4,6);

            if (Pos('Fontes',cDir) <> 0) or (Pos('fontes',cDir) <> 0) or (Pos('FONTES',cDir) <> 0) then
              begin
                if cNotaIni = cNotaFin then
                  RvSystemDANFE.OutputFileName := 'c:\DATANET\fontes\PDF\'+cNotaIni+'.PDF'
                else
                  RvSystemDANFE.OutputFileName := 'c:\DATANET\fontes\PDF\'+cNotaIni+' A '+cNotaFin+'.PDF'
              end
            else
              begin
                if cNotaIni = cNotaFin then
                  RvSystemDANFE.OutputFileName := 'f:\DATANET\PDF\'+cNotaIni+'.PDF'
                else
                  RvSystemDANFE.OutputFileName := 'f:\DATANET\PDF\'+cNotaIni+' A '+cNotaFin+'.PDF';
              end;

            exit;    // força a saída para que gere um pdf para cada nota fiscal

        end;
    end;
end;

// Localiza o XML autorizado da nota (apos a autorizacao ele e movido para a pasta XML)
function TFormEnviaImprime.ArquivoXMLNota: string;
var cNome, cBase: string;
begin
  cNome := 'NF'+Copy(DM.ATCadPd1NOTAFISC.AsString,4,6);
  if Pos('fontes',LowerCase(cDir)) <> 0 then
    cBase := 'c:\datanet\fontes\'
  else
    cBase := 'f:\datanet\';
  Result := '';
  if FileExists(cBase+'XML\'+cNome+'.XML') then
    Result := cBase+'XML\'+cNome+'.XML'
  else if FileExists(cBase+cNome+'.xml') then
    Result := cBase+cNome+'.xml';
end;

// Le do XML da NF-e os dados de IBS/CBS/IS exigidos pela NT 2026.010.
// A NT proibe inferir/calcular valores: tudo vem do XML. Sem IBS/CBS no XML o DANFE sai no layout antigo.
procedure TFormEnviaImprime.CarregaIBSCBS;
var
  Doc, Lista, Det: OleVariant;
  cArq, cChaveCache, cL, cClass, cAUF, cAMun, cACBS, cBase: string;
  i: Integer;
  bOk: Boolean;
begin
  cChaveCache := DM.ATCadPd1CHAVEDANFE.AsString+'|'+DM.ATCadPd1NOTAFISC.AsString;
  if gXMLChave = cChaveCache then
    exit;

  if gItensIBS = nil then
    gItensIBS := TStringList.Create;
  if gItensProd = nil then
    gItensProd := TStringList.Create;
  gItensIBS.Clear;
  gItensProd.Clear;
  gTemIBS := False;  gTemMono := False;  gDesl := 0;
  gCRT := '';  gvCBS := '';  gvIBSUF := '';  gvIBSMun := '';  gvIS := '';
  gvIBSMono := '';  gvCBSMono := '';  gvIBSMonoRet := '';  gvCBSMonoRet := '';

  cArq := ArquivoXMLNota;
  if cArq = '' then
    exit;   // sem XML: nao grava cache, tenta de novo na proxima pagina

  try
    Doc := CreateOleObject('MSXML2.DOMDocument');
    Doc.async := False;
    Doc.setProperty('SelectionLanguage','XPath');
    Doc.setProperty('SelectionNamespaces','xmlns:n="http://www.portalfiscal.inf.br/nfe"');
    bOk := Doc.load(cArq);
    if not bOk then
      exit;

    gCRT := TextoNo(Doc,'//n:infNFe/n:emit/n:CRT');

    // ---- totais (NT item 4.1): vCBS W56, vIBSUF W41, vIBSMun W46, vIS W33, mono W58/W59/W59a/W59b
    gvCBS        := TextoNo(Doc,'//n:infNFe/n:total//n:vCBS');
    gvIBSUF      := TextoNo(Doc,'//n:infNFe/n:total//n:vIBSUF');
    gvIBSMun     := TextoNo(Doc,'//n:infNFe/n:total//n:vIBSMun');
    gvIS         := TextoNo(Doc,'//n:infNFe/n:total//n:vIS');
    gvIBSMono    := TextoNo(Doc,'//n:infNFe/n:total//n:vIBSMono');
    gvCBSMono    := TextoNo(Doc,'//n:infNFe/n:total//n:vCBSMono');
    gvIBSMonoRet := TextoNo(Doc,'//n:infNFe/n:total//n:vIBSMonoReten');
    gvCBSMonoRet := TextoNo(Doc,'//n:infNFe/n:total//n:vCBSMonoReten');

    gTemIBS  := ExisteNo(Doc,'//n:infNFe/n:total/n:IBSCBSTot') or
                ExisteNo(Doc,'//n:infNFe/n:det/n:imposto/n:IBSCBS');
    gTemMono := (gvIBSMono <> '') or (gvCBSMono <> '') or
                (gvIBSMonoRet <> '') or (gvCBSMonoRet <> '');

    // ---- itens (NT item 4.3): uma linha de texto por <det>, na ordem do XML
    Lista := Doc.selectNodes('//n:infNFe/n:det');
    for i := 0 to Lista.length - 1 do
      begin
        Det := Lista.item(i);
        cL := '';
        cBase := 'n:imposto/n:IBSCBS';
        cClass := TextoNo(Det,cBase+'/n:cClassTrib');
        if cClass <> '' then
          begin
            // com reducao de aliquota (gRed) mostra a aliquota efetiva, senao a vigente
            cAUF := TextoNo(Det,cBase+'//n:gIBSUF//n:pAliqEfet');
            if cAUF = '' then cAUF := TextoNo(Det,cBase+'//n:gIBSUF/n:pIBSUF');
            cAMun := TextoNo(Det,cBase+'//n:gIBSMun//n:pAliqEfet');
            if cAMun = '' then cAMun := TextoNo(Det,cBase+'//n:gIBSMun/n:pIBSMun');
            cACBS := TextoNo(Det,cBase+'//n:gCBS//n:pAliqEfet');
            if cACBS = '' then cACBS := TextoNo(Det,cBase+'//n:gCBS/n:pCBS');

            cL := 'IBS/CBS  cClassTrib '+cClass+
                  '  BC '+Moeda(TextoNo(Det,cBase+'//n:vBC'))+
                  '  |  IBS UF '+Aliq(cAUF)+' '+Moeda(TextoNo(Det,cBase+'//n:vIBSUF'))+
                  '  |  IBS MUN '+Aliq(cAMun)+' '+Moeda(TextoNo(Det,cBase+'//n:vIBSMun'))+
                  '  |  CBS '+Aliq(cACBS)+' '+Moeda(TextoNo(Det,cBase+'//n:vCBS'));
          end;
        if ExisteNo(Det,'n:imposto/n:IS') then
          cL := cL + '  |  IS BC '+Moeda(TextoNo(Det,'n:imposto/n:IS/n:vBCIS'))+
                     ' '+Aliq(TextoNo(Det,'n:imposto/n:IS/n:pIS'))+
                     ' '+Moeda(TextoNo(Det,'n:imposto/n:IS/n:vIS'));
        gItensIBS.Add(cL);
        gItensProd.Add(TextoNo(Det,'n:prod/n:cProd'));
      end;

    if gTemIBS then
      begin
        gDesl := 1.0;               // titulo (0.4) + 1 linha de campos (0.6)
        if gTemMono then
          gDesl := 1.5;             // + linha facultativa de monofasia (0.5)
      end;
    gXMLChave := cChaveCache;
  except
    gTemIBS := False;  gTemMono := False;  gDesl := 0;
    gItensIBS.Clear;
    gItensProd.Clear;
  end;
end;

// cada item ocupa 2 linhas quando o XML tem IBS/CBS (linha 2 = tributos da reforma)
function TFormEnviaImprime.LinhasPorItem: Integer;
begin
  if gTemIBS then Result := 2 else Result := 1;
end;

// Capacidade de itens por pagina. Sem IBS/CBS reproduz as constantes antigas (29 e 54).
function TFormEnviaImprime.ItensPorPagina(lPrimeira: Boolean): Integer;
begin
  if lPrimeira then
    Result := Trunc((22.2-(13.6+gDesl))/(0.3*LinhasPorItem))+1
  else
    Result := Trunc((22.8-6.8)/(0.3*LinhasPorItem))+1;
end;

function TFormEnviaImprime.ProdItemXML(nSeq: Integer): string;
begin
  Result := '';
  if (gItensProd <> nil) and (nSeq >= 1) and (nSeq <= gItensProd.Count) then
    Result := gItensProd[nSeq-1];
end;

function TFormEnviaImprime.LinhaItemIBS(nSeq: Integer): string;
begin
  Result := '';
  if (gItensIBS <> nil) and (nSeq >= 1) and (nSeq <= gItensIBS.Count) then
    Result := gItensIBS[nSeq-1];
end;

// separadores verticais da area de itens (a area nao tem mais linhas de altura total,
// pois a 2a linha de cada item atravessa as colunas)
procedure TFormEnviaImprime.ColunasItens(R: TBaseReport; yIni, yFim: Double);
const
  Cols: array[0..11] of Double = (2.4,8.8,10.2,10.9,11.5,12.3,13.6,15,16.4,17.5,18.8,19.7);
var i: Integer;
begin
  for i := 0 to 11 do
    begin
      R.MoveTo(Cols[i],yIni);
      R.LineTo(Cols[i],yFim);
    end;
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
 ELSE IF Pos(uf,'RJ') > 0 then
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
 ELSE IF Pos(uf,'SC,BA') > 0 then
  Result := Copy(insc,1,3)+'.'+Copy(insc,4,3)+'.'+Copy(insc,7,3)
  //999.999.999
 ELSE
  Result := Copy(insc,1,14);
  //99999999999999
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
else if Pos(natu,'1.202,2.202,5.202,6.202,5.411,6.411,5.553,6.553') > 0 then
  natu2 := natu+' - DEVOLUCAO'
else if Pos(natu,'1.102,2.102') > 0 then
  natu2 := natu+' - COMP.P/COMERCIALIZACAO'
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
else if Pos(natu,'5.901,6.901') > 0 then
  natu2 := natu+' - REM.P/IND.POR ENCOM'
else if Pos(natu,'5.911,6.911') > 0 then
  natu2 := natu+' - REM.AMOSTRA GRATIS'
else if Pos(natu,'5.912,6.912') > 0 then
  natu2 := natu+' - REM.P/DEMOSTR.'
else if Pos(natu,'5.914,6.914') > 0 then
  natu2 := natu+' - REM.P/EXPOS OU FEIRA'
else if Pos(natu,'5.915,6.915') > 0 then
  natu2 := natu+' - REM.P/CONSERTO'
else if Pos(natu,'5.920,6.920') > 0 then
  natu2 := natu+' - REM.VAS/SACARIA'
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

procedure TFormEnviaImprime.recebeicms;
begin
  micmretido := '1';
  moperfisc  := '1';
  IF DM.ATCadProUFICMRT01.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET01.AsString;
      moperfisc  := DM.ATCadProOPERFIS01.AsString;
    end
  else if DM.ATCadProUFICMRT02.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET02.AsString;
      moperfisc  := DM.ATCadProOPERFIS02.AsString;
    end
  else if DM.ATCadProUFICMRT03.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET03.AsString;
      moperfisc  := DM.ATCadProOPERFIS03.AsString;
    end
  else if DM.ATCadProUFICMRT04.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET04.AsString;
      moperfisc  := DM.ATCadProOPERFIS04.AsString;
    end
  else if DM.ATCadProUFICMRT05.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET05.AsString;
      moperfisc  := DM.ATCadProOPERFIS05.AsString;
    end
  else if DM.ATCadProUFICMRT06.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET06.AsString;
      moperfisc  := DM.ATCadProOPERFIS06.AsString;
    end
  else if DM.ATCadProUFICMRT07.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET07.AsString;
      moperfisc  := DM.ATCadProOPERFIS07.AsString;
    end
  else if DM.ATCadProUFICMRT08.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET08.AsString;
      moperfisc  := DM.ATCadProOPERFIS08.AsString;
    end
  else if DM.ATCadProUFICMRT09.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET09.AsString;
      moperfisc  := DM.ATCadProOPERFIS09.AsString;
    end
  else if DM.ATCadProUFICMRT10.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET10.AsString;
      moperfisc  := DM.ATCadProOPERFIS10.AsString;
    end
  else if DM.ATCadProUFICMRT11.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET11.AsString;
      moperfisc  := DM.ATCadProOPERFIS11.AsString;
    end
  else if DM.ATCadProUFICMRT12.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET12.AsString;
      moperfisc  := DM.ATCadProOPERFIS12.AsString;
    end
  else if DM.ATCadProUFICMRT13.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET13.AsString;
      moperfisc  := DM.ATCadProOPERFIS13.AsString;
    end
  else if DM.ATCadProUFICMRT14.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET14.AsString;
      moperfisc  := DM.ATCadProOPERFIS14.AsString;
    end
  else if DM.ATCadProUFICMRT15.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET15.AsString;
      moperfisc  := DM.ATCadProOPERFIS15.AsString;
    end
  else if DM.ATCadProUFICMRT16.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET16.AsString;
      moperfisc  := DM.ATCadProOPERFIS16.AsString;
    end
  else if DM.ATCadProUFICMRT17.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET17.AsString;
      moperfisc  := DM.ATCadProOPERFIS17.AsString;
    end
  else if DM.ATCadProUFICMRT18.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET18.AsString;
      moperfisc  := DM.ATCadProOPERFIS18.AsString;
    end
  else if DM.ATCadProUFICMRT19.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET19.AsString;
      moperfisc  := DM.ATCadProOPERFIS19.AsString;
    end
  else if DM.ATCadProUFICMRT20.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET20.AsString;
      moperfisc  := DM.ATCadProOPERFIS20.AsString;
    end
  else if DM.ATCadProUFICMRT21.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET21.AsString;
      moperfisc  := DM.ATCadProOPERFIS21.AsString;
    end
  else if DM.ATCadProUFICMRT22.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET22.AsString;
      moperfisc  := DM.ATCadProOPERFIS22.AsString;
    end
  else if DM.ATCadProUFICMRT23.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET23.AsString;
      moperfisc  := DM.ATCadProOPERFIS23.AsString;
    end
  else if DM.ATCadProUFICMRT24.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET24.AsString;
      moperfisc  := DM.ATCadProOPERFIS24.AsString;
    end
  else if DM.ATCadProUFICMRT25.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET25.AsString;
      moperfisc  := DM.ATCadProOPERFIS25.AsString;
    end
  else if DM.ATCadProUFICMRT26.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET26.AsString;
      moperfisc  := DM.ATCadProOPERFIS26.AsString;
    end
  else if DM.ATCadProUFICMRT27.AsString = DM.ATCadCliESTCLI.AsString then
    begin
      micmretido := DM.ATCadProICMSRET27.AsString;
      moperfisc  := DM.ATCadProOPERFIS27.AsString;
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

function TFormEnviaImprime.somaitens: integer;
var nTotPag,itens,TotItemPag:integer;
    aux:string;
begin
  CarregaIBSCBS;
  itens := 0;
  TotItemPag := ItensPorPagina(True);     // a primeira pagina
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
          TotItemPag := ItensPorPagina(False);     // a partir da segunda pagina...
          nTotPag := nTotPag + 1;
        end;
    end;
    result := nTotPag;
end;

procedure TFormEnviaImprime.PrintBarcode128(RVSystem: TRVSystem; Row,
  Column: Double; Value: String);
begin
   With TRPBarsCode128.Create(RVSystem.BaseReport) do Begin
     BarHeight  := 1.5;
     BarWidth   := 0.03; //0.030;
     Text := Value;
     PrintReadable := False;
     PrintXY(Column,Row);
     Free;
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

procedure TFormEnviaImprime.RvSystemDanfeNewPage(Sender: TObject);
var
  linha ,colini,colfin:real;
  coluna,linini,linfin:real;
  a,cTipo:string;
  Bitmap:TBitmap;
begin
  // esta procedure(newpage) é executada antes da onPrint, ou seja,
  // o campo Pd1CONTAPAG vai sempre estar com 0 inicialmente....

  // Faz o Desenho do DANFE
  CarregaIBSCBS;   // define gDesl (deslocamento do bloco IBS/CBS/IS) antes de desenhar
  
  with Sender as TBaseReport do
    begin
      SetFont('Arial',5);
      Bold := false;

      Bitmap := TBitmap.Create;
      try
        Bitmap.LoadFromFile('c:\logo sede.bmp');
        PrintBitmapRect(1,0.8,6.6,3.0,Bitmap);  // imprime imagem bmp do LOGO REMED
      finally
        FreeAndNil(Bitmap);
      end;

      SetFont('Arial',7);
      Bold := True;
      Bold := False;

      SetFont('Arial',6);
      PrintXY(2.3,3.6,'Miudezas - Perfumaria e Papelaria em Geral');
      PrintXY(1.3,3.9,'Rua Guarabira, 192 - Imbiribeira - Recife - PE - CEP: 51160-140');
      PrintXY(1.3,4.1,'  Fone: (81)3471.1306  Fax: (81)3339.1006  CNAE: 4646-0/02');

      SetFont('Arial',12);
      PrintXY(8.0,1.3,'DANFE');
      SetFont('Arial',10);
      PrintXY(7.0,1.7,'Documento Auxiliar da');
      PrintXY(7.0,2.0,'Nota Fiscal Eletrônica');
      SetFont('Arial',6);
      PrintXY(7.0,2.3,'1 - ENTRADA');
      PrintXY(7.0,2.6,'2 - SAÍDA');
      SetFont('Arial',7);
      PrintXY(7.0,3.1,'Nº');
      PrintXY(7.0,3.5,'SÉRIE:');

      SetFont('Arial',8);
      cTipo := '2';  // nota de saida
      if DM.ATCadPd1NATOPE.Value < 4 then
        cTipo := '1';   // nota de entrada
      PrintXY(9.5,2.55,cTipo);

      SetFont('Arial',10);
      PrintXY(7.4,3.1 ,DM.ATCadPd1NOTAFISC.AsString);

      SetFont('Arial',5);
      PrintXY(6.2,27.45,'RECEBEMOS DA SEDE DAS MIUDEZAS ATACADO LTDA, O(S) PRODUTO(S) CONSTANTE(S) DESTA NOTA FISCAL INDICADA AO LADO');

      SetFont('Arial',10);
      PrintXY(2.5,28.2,DM.ATCadPd1NOTAFISC.AsString);

      SetFont('Arial',6);
      Rectangle(9.3,2.2,9.8,2.7);    // PrintXY(9.5,2.6,cTipo);
      Rectangle(11,1,20.4,4);        // box do código de barras...
      MoveTo(11,3);                  // linha do box do código de barras
      LineTo(20.4,3);                // linha do box do código de barras

      SetFont('Arial',8);
      //Bold := True;
      PrintXY(11.2,3.3,'Consulta de autenticidade no portal nacional da Nf-e');
      PrintXY(11.2,3.6,'www.nfe.fazenda.gov.br ou no site da Sefaz Autorizada');
      SetFont('Arial',5);
      //Bold := false;

      PrintBarCode128(RvSystemDANFE,1.2,11.5,DM.ATCadPd1CHAVEDANFE.AsString);

      // desenho das linhas gerais
      colini := 1;
      colfin := 20.5;
      linha  := 4.5;
      MoveTo(colini,linha);
      LineTo(colfin,linha);
      PrintXY(1.2,linha+0.2,'NATUREZA DE OPERAÇÃO');
      PrintXY(10.7,linha+0.2,'CHAVE DE ACESSO');

      linha := 5.0;
      MoveTo(colini,linha);
      LineTo(colfin,linha);
      PrintXY(1.2,linha+0.2,'INSCRIÇÃO ESTADUAL');
      PrintXY(07.1,linha+0.2,'INSCRIÇÃO ESTADUAL DO SUBST. TRIBUT');
      PrintXY(13.5,linha+0.2,'C.N.P.J');
      if gCRT <> '' then
        begin
          MoveTo(10.8,linha);
          LineTo(10.8,linha+0.6);
          PrintXY(10.9,linha+0.2,'CÓD. REGIME TRIBUTÁRIO');
        end;

      linha := 5.6;
      MoveTo(colini,linha);
      LineTo(colfin,linha);

      linha := 23.0;
      MoveTo(colini,linha);
      LineTo(colfin,linha);
      SetFont('Arial',6);
      Bold := True;
      PrintXY(1.2,linha+0.3,'DADOS ADICIONAIS');
      SetFont('Arial',5);
      Bold := false;

      linha := 23.5;
      MoveTo(colini,linha);
      LineTo(colfin,linha);
      PrintXY( 1.2,linha+0.2,'INFORMAÇÕES COMPLEMENTARES');

      SetFont('Arial',6);
      Bold := True;
      PrintXY( 9.3,linha+0.2,'RESERVADO AO FISCO');
      SetFont('Arial',5);
      Bold := False;

      linha := 26.7;
      MoveTo(colini,linha);
      LineTo(colfin,linha);
      linha := 27.2;
      MoveTo(colini,linha);
      LineTo(colfin,linha);

      SetFont('Arial',7);
      Bold := True;
      PrintXY( 2.8,linha+0.5,'NF-e');
      PrintXY( 1.5,linha+1.0,'Num:');
      SetFont('Arial',5);
      Bold := False;

      linha := 28.6;
      MoveTo(colini,linha);
      LineTo(colfin,linha);

      colini := 6;
      colfin := 20.5;
      linha  := 27.6;
      MoveTo(colini,linha);
      LineTo(colfin,linha);
      PrintXY( 6.2,linha+0.2,'DATA DO RECEBIMENTO');
      PrintXY(10.2,linha+0.2,'IDENTIFICAÇÃO E ASSINATURA DO RECEBEDOR');

      linini := 4.5;
      linfin := 5.0;
      coluna := 10.5;
      MoveTo(coluna,linini);
      LineTo(coluna,linfin);

      linini := 5.0;
      linfin := 5.6;
      coluna := 6.9;
      MoveTo(coluna,linini);
      LineTo(coluna,linfin);

      coluna := 13.3;
      MoveTo(coluna,linini);
      LineTo(coluna,linfin);

      colini := 1;
      colfin := 20.5;

      if lContaPag = 0 then
      //if DM.ATCadPd1CONTAPAG.AsVariant = 0 then
        // usado na propriedade OnNewPage  do RvSystemDanfe
        // o valor 0, desenha a pagina completa, ou seja, com os dados do destinatário etc
        // o valor maior que 0, desenha página almentando o número de itens impressos
        begin
          Rectangle(11.65,10.7+gDesl,12.05,11.1+gDesl);  // quadrado do 1-emitente 2-destinatario

          linha := 5.6;
          SetFont('Arial',6);
          Bold := True;
          PrintXY(1.2,linha+0.3,'DESTINATÁRIO / REMETENTE');
          SetFont('Arial',5);
          Bold := false;

          linha := 6.0;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY(1.2,linha+0.2,'NOME / RAZÃO SOCIAL');
          PrintXY(12.3,linha+0.2,'C.N.P.J / C.P.F');
          PrintXY(17.3,linha+0.2,'DATA DE EMISSÃO');

          linha := 6.6;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY(1.2,linha+0.2,'ENDEREÇO');
          PrintXY(10.3,linha+0.2,'BAIRRO / DISTRITO');
          PrintXY(14.8,linha+0.2,'CEP');
          PrintXY(17.3,linha+0.2,'DATA DA SAÍDA / ENTRADA');

          linha  := 7.1;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY( 1.2,linha+0.2,'MUNICÍPIO');
          PrintXY( 7.3,linha+0.2,'FONE / FAX');
          PrintXY(11.2,linha+0.2,'UF');
          PrintXY(12.3,linha+0.2,'INSCRIÇÃO ESTADUAL');
          PrintXY(17.3,linha+0.2,'HORA DA SAÍDA');

          linha := 7.6;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          SetFont('Arial',6);
          Bold := True;
          PrintXY(1.2,linha+0.3,'FATURA');
          SetFont('Arial',5);
          Bold := false;

          linha := 8.0;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          linha  := 8.6;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          SetFont('Arial',6);
          Bold := True;
          PrintXY(1.2,linha+0.3,'CÁLCULO DO IMPOSTO');
          SetFont('Arial',5);
          Bold := false;

          linha := 9.0;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY( 1.2,linha+0.2,'BASE DE CÁLCULO ICMS');
          PrintXY( 5.0,linha+0.2,'VALOR DO ICMS');
          PrintXY( 8.7,linha+0.2,'BASE DE CÁLCULO ICMS SUBSTITUIÇÃO');
          PrintXY(12.7,linha+0.2,'VALOR DO ICMS SUBST.');
          PrintXY(16.7,linha+0.2,'VALOR TOTAL DOS PRODUTOS');

          linha := 9.6;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY( 1.2,linha+0.2,'VALOR DO FRETE');
          PrintXY( 5.0,linha+0.2,'DESCONTOS');
          PrintXY( 8.7,linha+0.2,'OUTRAS DESPESAS ACESSÓRIAS');
          PrintXY(12.7,linha+0.2,'VALOR TOTAL DO IPI');
          PrintXY(16.7,linha+0.2,'VALOR TOTAL DA NOTA');

          if gTemIBS then
            begin
              // ---- novo bloco 'TOTAL DO IBS / CBS / IS' (NT 2026.010, item 4.1) ----
              linha := 10.1;
              MoveTo(colini,linha);
              LineTo(colfin,linha);
              SetFont('Arial',6);
              Bold := True;
              PrintXY(1.2,linha+0.3,'TOTAL DO IBS / CBS / IS');
              SetFont('Arial',5);
              Bold := false;

              linha := 10.5;
              MoveTo(colini,linha);
              LineTo(colfin,linha);
              PrintXY( 1.2,linha+0.2,'VALOR DA CBS');
              PrintXY( 5.7,linha+0.2,'VALOR DO IBS UF');
              PrintXY(10.2,linha+0.2,'VALOR DO IBS MUNICÍPIO');
              PrintXY(15.2,linha+0.2,'VALOR DO IMPOSTO SELETIVO');

              linha := 11.1;
              MoveTo(colini,linha);
              LineTo(colfin,linha);
              MoveTo( 5.5,10.5); LineTo( 5.5,11.1);
              MoveTo(10.0,10.5); LineTo(10.0,11.1);
              MoveTo(15.0,10.5); LineTo(15.0,11.1);

              if gTemMono then
                begin
                  // linha facultativa: so existe quando o XML traz o grupo de monofasia
                  PrintXY( 1.2,linha+0.2,'VALOR DO IBS MONOFÁSICO');
                  PrintXY( 5.7,linha+0.2,'VALOR DA CBS MONOFÁSICA');
                  PrintXY(10.2,linha+0.2,'IBS MONOFÁSICO POR RETENÇÃO');
                  PrintXY(15.2,linha+0.2,'CBS MONOFÁSICA POR RETENÇÃO');
                  linha := 11.6;
                  MoveTo(colini,linha);
                  LineTo(colfin,linha);
                  MoveTo( 5.5,11.1); LineTo( 5.5,11.6);
                  MoveTo(10.0,11.1); LineTo(10.0,11.6);
                  MoveTo(15.0,11.1); LineTo(15.0,11.6);
                end;
            end
          else
            begin
              linha := 10.1;
              MoveTo(colini,linha);
              LineTo(colfin,linha);
            end;

          linha := 10.1+gDesl;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          SetFont('Arial',6);
          Bold := True;
          PrintXY(1.2,linha+0.3,'TRANSPORTADOR / VOLUMES TRANSPORTADOS');
          SetFont('Arial',5);
          Bold := false;

          linha  := 10.5+gDesl;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY( 1.2,linha+0.2,'NOME / RAZÃO SOCIAL');
          PrintXY( 9.7,linha+0.2,'FRETE POR CONTA');
          PrintXY( 9.7,linha+0.45,'1 - EMITENTE');
          PrintXY( 9.7,linha+0.65,'2 - DESTINATÁRIO');
          PrintXY(12.4,linha+0.2,'CÓDIGO ANTT');
          PrintXY(14.0,linha+0.2,'PLACA DO VEÍCULO');
          PrintXY(16.2,linha+0.2,'UF');
          PrintXY(17.0,linha+0.2,'C.N.P.J / C.P.F');

          linha := 11.3+gDesl;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY( 1.2,linha+0.2,'ENDEREÇO');
          PrintXY( 9.7,linha+0.2,'MUNICÍPIO');
          PrintXY(16.2,linha+0.2,'UF');
          PrintXY(17.0,linha+0.2,'INSCRIÇÃO ESTADUAL');

          linha := 11.9+gDesl;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          PrintXY( 1.2,linha+0.2,'QUANTIDADE');
          PrintXY( 3.9,linha+0.2,'ESPÉCIE');
          PrintXY( 6.8,linha+0.2,'MARCA');
          PrintXY( 9.7,linha+0.2,'NÚMERO');
          PrintXY(14.2,linha+0.2,'PESO BRUTO');
          PrintXY(17.6,linha+0.2,'PESO LÍQUIDO');

          linha := 12.5+gDesl;
          MoveTo(colini,linha);
          LineTo(colfin,linha);
          SetFont('Arial',6);
          Bold := True;
          PrintXY(1.2,linha+0.3,'DADOS DO PRODUTO');
          SetFont('Arial',4);
          Bold := false;

          linha := 12.9+gDesl;
          MoveTo(colini,linha);   // cabecalho dos itens
          LineTo(colfin,linha);

          linha := 13.2+gDesl;
          MoveTo(colini,linha);   // cabecalho dos itens
          LineTo(colfin,linha);

          // desenho das colunas gerais
          linini := 6.0;
          linfin := 6.6;
          coluna := 12.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          coluna := 17.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini := 6.6;
          linfin := 7.1;
          coluna := 10.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 14.6;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 17.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini := 7.1;
          linfin := 7.6;
          coluna :=  7.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 11.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 12.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 17.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini := 9.0;
          linfin := 9.6;
          coluna :=  4.8;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna :=  8.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 12.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 16.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini := 9.6;
          linfin :=10.1;
          coluna :=  4.8;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna :=  8.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 12.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 16.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini :=10.5+gDesl;
          linfin :=11.3+gDesl;
          coluna :=  9.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 12.2;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 13.8;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 16.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 16.8;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini :=11.3+gDesl;
          linfin :=11.9+gDesl;
          coluna :=  9.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 16.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 16.8;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini :=11.9+gDesl;
          linfin :=12.5+gDesl;
          coluna :=  3.7;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna :=  6.6;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna :=  9.5;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 14.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          coluna := 17.4;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          // DESENHA COLUNAS DOS ITENS
          linini :=12.9+gDesl;
          linfin :=13.2+gDesl;
          coluna :=  2.4;         // 1 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(1.2,13.1+gDesl,'CÓD.PRODUTO');
          coluna := 8.8;         // 2 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(4.5,13.1+gDesl,'DESCRIÇÃO DOS PRODUTOS');
          coluna := 10.2;         // 3 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(9.1,13.1+gDesl,'NCM / SH');
          coluna := 10.9;         // 4 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(10.4,13.1+gDesl,'UND');
          coluna := 11.5;         // 5 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(11,13.1+gDesl,'ST');
          coluna := 12.3;         // 6 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(11.7,13.1+gDesl,'CFOP');
          coluna := 13.6;         // 7 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(12.6,13.1+gDesl,'QUANT.');
          coluna := 15;         // 8 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(13.8,13.1+gDesl,'VLR UNITÁRIO');
          coluna := 16.4;         // 9 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(15.4,13.1+gDesl,'VLR TOTAL');
          coluna := 17.5;         // 10 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(16.82,13.1+gDesl,'BC ICMS');
          coluna := 18.8;         // 11 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(17.9,13.1+gDesl,'VLR ICMS');
          coluna := 19.7;         // 12 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(19.0,13.1+gDesl,'SUBST');
          PrintXY(20,13.1+gDesl,'Aliq');

          linini :=23.5;
          linfin :=26.7;
          coluna :=  9.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini :=27.2;
          linfin :=28.6;
          coluna :=  6.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini :=27.6;
          linfin :=28.6;
          coluna := 10.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
        end
      else
        begin
          linha  := 5.6;
          MoveTo(colini,linha);
          LineTo(colfin,linha);

          SetFont('Arial',6);
          Bold := True;
          PrintXY(1.2,linha+0.3,'DADOS DO PRODUTO');
          SetFont('Arial',4);
          Bold := false;

          linha := 6.0;
          MoveTo(colini,linha);
          LineTo(colfin,linha);

          linha := 6.3;
          MoveTo(colini,linha);
          LineTo(colfin,linha);

          // DESENHA COLUNAS DOS ITENS
          linini :=6.0;
          linfin :=6.3;
          coluna :=  2.4;         // 1 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(1.2,6.2,'CÓD.PRODUTO');
          coluna := 8.8;         // 2 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(4.5,6.2,'DESCRIÇÃO DOS PRODUTOS');
          coluna := 10.2;         // 3 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(9.1,6.2,'NCM / SH');
          coluna := 10.9;         // 4 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(10.4,6.2,'UND');
          coluna := 11.5;         // 5 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(11,6.2,'ST');
          coluna := 12.3;         // 6 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(11.7,6.2,'CFOP');
          coluna := 13.6;         // 7 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(12.6,6.2,'QUANT.');
          coluna := 15;         // 8 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(13.8,6.2,'VLR UNITÁRIO');
          coluna := 16.4;         // 9 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(15.4,6.2,'VLR TOTAL');
          coluna := 17.5;         // 10 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(16.82,6.2,'BC ICMS');
          coluna := 18.8;         // 11 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(17.9,6.2,'VLR ICMS');
          coluna := 19.7;         // 12 coluna
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
          PrintXY(19.0,6.2,'SUBST');
          PrintXY(20,6.2,'Aliq');

          linini :=23.5;
          linfin :=26.7;
          coluna :=  9.1;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini :=27.2;
          linfin :=28.6;
          coluna :=  6.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);

          linini :=27.6;
          linfin :=28.6;
          coluna := 10.0;
          MoveTo(coluna,linini);
          LineTo(coluna,linfin);
        end;

     SetFont('Arial',12);
     Bold := True;

     PrintXY(1,26.9,'_ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ __ _');
     SetFont('Arial',6);
     Bold := False;
   end;

end;

function TFormEnviaImprime.CalculaDigEAN13(Cod: String): String;
var
    i,
    SomaPar,
    SomaImpar:Integer;
begin
     // se for ean8 entao completa numeros
     IF Length(Trim(Cod)) = 8 THEN
       Cod := '00000'+Cod;

     SomaPar   := 0;
     SomaImpar := 0;
     for i:=1 to 12 do
       if Par(i) then
          SomaPar := SomaPar+StrToInt(Cod[i])
       else
          SomaImpar := SomaImpar+StrToInt(Cod[i]);

      SomaPar := SomaPar * 3;

      i := 0;
      while i < (SomaPar+SomaImpar) do
        Inc(i,10);

      Result := IntToStr(i-(SomaPar+SomaImpar));
end;


function TFormEnviaImprime.Par(Cod: Integer): Boolean;
begin
  Result:= Cod Mod 2 = 0 ;
end;

function TFormEnviaImprime.Right(cTexto: string; Tam: integer): string;
begin
 result := Copy(cTexto,(Length(Trim(cTexto))-(Tam-1)),Tam);
end;

procedure TFormEnviaImprime.BitBtn2Click(Sender: TObject);
var
  cDigCalc:string;
  lErro: Boolean;
begin
  BitBtn2.Enabled := False;
  DM.ATCadPd1.GoTop;
  while not DM.ATCadPd1.Eof DO
    begin
      if Pos('cEAN',DM.ATCadPd1.FieldByName('RTSEFAZ').Text) > 0 then
        Break;

      DM.ATCadPd1.Skip(1);
    end;

  lErro := False;
  IF Pos('cEAN',DM.ATCadPd1.FieldByName('RTSEFAZ').Text) > 0 then
    begin
      ProgressBar1.Max := dm.ATCadPd1.FieldByName('TOTITENS').Value;
      DM.ATCadPd2.SetOrder(4);   // NUMPED + CODPRO
      DM.ATCadPd2.Seek(DM.ATCadPd1.FieldByName('NUMPED').AsString);

      while DM.ATCadPd1.FieldByName('NUMPED').AsString = DM.ATCadPd2.FieldByName('NUMPED').AsString do
        begin
          ProgressBar1.Position := ProgressBar1.Position + 1;
          DM.ATCadPro.SetOrder(1);
          DM.ATCadPro.Seek(DM.ATCadPd2.FieldByName('CODPRO').AsString );
          if (Length(DM.ATCadPro.FieldByName('codbarra').AsString) = 13) or (Length(DM.ATCadPro.FieldByName('codbarra').AsString) = 8) then
            begin
              cDigCalc := CalculaDigEAN13(DM.ATCadPro.FieldByName('codbarra').AsString);

              if cDigCalc <> Right(DM.ATCadPro.FieldByName('codbarra').AsString,1) then
                begin
                  ShowMessage('Produto: '+DM.ATCadPro.FieldByName('codpro').AsString+' o EAN correto É: '+Copy(DM.ATCadPro.FieldByName('codbarra').AsString,1,12)+cDigCalc);
                  lErro := True;
                end;
            end
          else if Length(DM.ATCadPro.FieldByName('codbarra').AsString) = 14 then
            begin
              ShowMessage('Produto: '+DM.ATCadPro.FieldByName('codpro').AsString+' EAN com 14 dígitos: '+DM.ATCadPro.FieldByName('CODBARRAV').AsString);
            end;
          DM.ATCadPd2.Skip(1);
        end;
    end;

    if not lErro then
      ShowMessage('Fim do processamento dos EANs !');

    ProgressBar1.Position := 0;
    BitBtn2.Enabled := True;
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
