// SITUAÇÃO DA VENDA
//  0:ABERTA
//  1:GERADA
//  2:TRANSMITIDA
//  3:INUTILIZADA
//  4:DUPLICIDADE
//  5:PEDIDO
//  6:CANCELADA
//  7:DENEGADA


unit uFormaPagamento;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Variants,
  System.Classes, Vcl.Graphics, blcksock, winInet, System.TypInfo,
  Vcl.Controls, Vcl.Forms, Vcl.Dialogs, Vcl.StdCtrls, ACBRSAT,
  Vcl.Mask, Vcl.ExtCtrls, Vcl.Buttons, pcnConversao, pcnConversaoNFe, acbrUtil,
  FireDAC.Stan.Intf, FireDAC.Stan.Option, FireDAC.Stan.Param,
  FireDAC.Stan.Error, FireDAC.DatS, FireDAC.Phys.Intf, FireDAC.DApt.Intf,
  FireDAC.Stan.Async, FireDAC.DApt, Data.DB, FireDAC.Comp.DataSet,
  FireDAC.Comp.Client, math, ACBrPosPrinter, ACBrDFeSSL,
  Vcl.ComCtrls, Vcl.DBCtrls, DBGridEhGrouping, ToolCtrlsEh, DBGridEhToolCtrls,
  DynVarsEh, EhLibVCL, GridsEh, DBAxisGridsEh, DBGridEh,
  Vcl.Imaging.pngimage, Vcl.Menus, ACBrValidador, ACBRDFeUtil,
  frxClass, frxDBSet, frxExportBaseDialog, frxExportPDF, ACBrBase,
  ACBrNFeDANFEClass, ACBrNFeDANFeESCPOS, ACBrDFeReport, ACBrDFeDANFeReport,
  ACBrNFeDANFeRLClass, ACBrDFe, ACBrNFe, ACBrDANFCeFortesFrA4, Vcl.Grids,
  Vcl.DBGrids, Vcl.DBCGrids, ACBrSATClass, ACBrIntegrador,
  ACBrSATExtratoReportClass, ACBrSATExtratoFortesFr, ACBrSATExtratoClass,
  ACBrSATExtratoESCPOS, ACBrMail, DBCtrlsEh, DBLookupEh, Vcl.Imaging.jpeg,
  ACBrTEFPayGoComum,
  Vcl.ExtDlgs, ACBrTEFD, ACBrTEFDClass, ACBrTEFPayGoWebComum, ACBrTEFComum,
  frxExportXLS, JvComponentBase, JvEnterTab, System.Actions, Vcl.ActnList,
  JvExControls, JvLabel, JvExExtCtrls, JvExtComponent, JvPanel, JvDBControls,
  cxGraphics, cxControls, cxLookAndFeels, cxLookAndFeelPainters, cxContainer,
  cxEdit, dxSkinsCore, dxSkinsDefaultPainters, cxTextEdit, cxDBEdit,
  JvExStdCtrls, JvEdit, RxToolEdit, RxCurrEdit, dxGDIPlusClasses, cxLabel,
  cxDBLabel, RzLabel, RzDBLbl, StrUtils, REST.Types, REST.Client,
  Data.Bind.Components, Data.Bind.ObjectScope, NetEncoding, ufuncoes,
  System.IOUtils, unique.faturamento.modal, System.Diagnostics, GIFImg, ACBrGIF,
  ACBrNFe.Classes,
  ACBRDFe.Conversao,
  Generics.Collections,
  ACBrNFeNotasFiscais,
  uIntegracaoNFeReforma,
  XMLIntf, XMLDoc,
  FireDAC.Stan.Def,
  FireDAC.Phys,
  FireDAC.Phys.SQLite,
  FireDAC.Phys.SQLiteDef;

type

  TStatusVenda = (stsLivre, stsIniciada, stsEmPagamento, stsCancelada,
    stsAguardandoTEF, stsOperacaoTEF, stsFinalizada);

  TTipoPessoa = (CNPJ, CPF);

  TfrmFechaVenda = class(TForm)
    qryFPG: TFDQuery;
    dsFPG: TDataSource;
    qryVendasFPG: TFDQuery;
    qryVendasFPGCODIGO: TIntegerField;
    qryVendasFPGVENDAS_MASTER: TIntegerField;
    qryVendasFPGID_FORMA: TIntegerField;
    dsVendasFPG: TDataSource;
    qryVendasFPGVIRTUAL_FORMA: TStringField;
    qryFPGCODIGO: TIntegerField;
    qryFPGDESCRICAO: TStringField;
    qryProduto: TFDQuery;
    qryProdutoCODIGO: TIntegerField;
    qryProdutoDESCRICAO: TStringField;
    qryProdutoUNIDADE: TStringField;
    qryProdutoTIPO: TStringField;
    qryProdutoCSTICMS: TStringField;
    qryProdutoCFOP: TStringField;
    qryProdutoCSOSN: TStringField;
    qryProdutoCSTE: TStringField;
    qryProdutoCSTS: TStringField;
    qryProdutoNCM: TStringField;
    qryProdutoCODBARRA: TStringField;
    qryFPGTIPO: TStringField;
    qryVendasFPGVIRTUAL_TIPO: TStringField;
    Memo1: TMemo;
    qryFPGDIAS: TSmallintField;
    qryVendasFPGFK_USUARIO: TIntegerField;
    qrySomaNFCe: TFDQuery;
    qryIBPT: TFDQuery;
    qryIBPTCODIGO: TStringField;
    qryIBPTEX: TStringField;
    qryIBPTTIPO: TStringField;
    qryIBPTDESCRICAO: TStringField;
    qryIBPTNACIONALFEDERAL: TStringField;
    qryIBPTIMPORTADOSFEDERAL: TStringField;
    qryIBPTESTADUAL: TStringField;
    qryIBPTMUNICIPAL: TStringField;
    qryIBPTVIGENCIAINICIO: TStringField;
    qryIBPTVIGENCIAFIM: TStringField;
    qryIBPTCHAVE: TStringField;
    qryIBPTVERSAO: TStringField;
    qryIBPTFONTE: TStringField;
    qryFPGGERACR: TStringField;
    qryFPGGERACH: TStringField;
    qryFPGECARTAO: TStringField;
    qryFPGUSAVD: TStringField;
    qryFPGUSACR: TStringField;
    qryFPGATIVO: TStringField;
    qryFPGINTERVALO: TIntegerField;
    qryFPGFKCONTADESTINO: TIntegerField;
    PopupMenu1: TPopupMenu;
    Pedido1: TMenuItem;
    FinalizarPedido1: TMenuItem;
    ACBrValidador1: TACBrValidador;

    qryVendasFPGSITUACAO: TStringField;
    qryVendasFPGTIPO: TStringField;
    qryVendasFPGTTOTAL: TAggregateField;
    qryProdutoPR_VENDA: TFMTBCDField;
    qryProdutoALIQ_ICM: TCurrencyField;
    qryProdutoALIQ_PIS: TCurrencyField;
    qryProdutoALIQ_COF: TCurrencyField;
    qryProdutoNACIONALFEDERAL: TStringField;
    qryProdutoIMPORTADOSFEDERAL: TStringField;
    qryProdutoESTADUAL: TStringField;
    qryProdutoMUNICIPAL: TStringField;
    qryFPGTAXA: TFMTBCDField;
    qryFPGENTRADA: TFMTBCDField;
    qryFPGPARCELAS: TIntegerField;
    qrySomaNFCeTOTAL: TFMTBCDField;
    qrySomaNFCeBASE_ICMS: TFMTBCDField;
    qrySomaNFCeVALOR_ICMS: TFMTBCDField;
    qrySomaNFCeBASE_PIS_ICMS: TFMTBCDField;
    qrySomaNFCeVALOR_PIS_ICMS: TFMTBCDField;
    qrySomaNFCeBASE_COF_ICMS: TFMTBCDField;
    qrySomaNFCeVALOR_COF_ICMS: TFMTBCDField;
    qrySomaNFCeBASE_ISS: TFMTBCDField;
    qrySomaNFCeVALOR_ISS: TFMTBCDField;
    qrySomaNFCeTOTALMUN: TFMTBCDField;
    qrySomaNFCeTOTALFED: TFMTBCDField;
    qrySomaNFCeTOTALEST: TFMTBCDField;
    qrySomaNFCeTOTALIMP: TFMTBCDField;
    qrySomaNFCeDESCONTOS: TFMTBCDField;
    qrySomaNFCeOUTROS: TFMTBCDField;
    qryVendasFPGVALOR: TFMTBCDField;
    qrySomaFPG: TFDQuery;
    qryBuscaOS: TFDQuery;
    qryBuscaOSCODIGO: TIntegerField;
    qryBuscaOSDATA_TERMINO: TDateField;
    qryBuscaOSTOTAL_GERAL: TFMTBCDField;
    qryBuscaOSTOTAL_PRODUTOS: TFMTBCDField;
    qryProdutoCEST: TStringField;

    qryVenda: TFDQuery;
    qryVendaCODIGO: TIntegerField;
    qryVendaDATA_EMISSAO: TDateField;
    qryVendaDATA_SAIDA: TDateField;
    qryVendaID_CLIENTE: TIntegerField;
    qryVendaFK_USUARIO: TIntegerField;
    qryVendaFK_CAIXA: TIntegerField;
    qryVendaFK_VENDEDOR: TIntegerField;
    qryVendaCPF_NOTA: TStringField;
    qryVendaTIPO_DESCONTO: TStringField;
    qryVendaOBSERVACOES: TMemoField;
    qryVendaSITUACAO: TStringField;
    qryVendaFKEMPRESA: TIntegerField;
    qryVendaTIPO: TStringField;
    qryVendaFKORCAMENTO: TIntegerField;
    qryVendaNECF: TIntegerField;
    qryVendaLOTE: TIntegerField;
    qryVendaGERA_FINANCEIRO: TStringField;
    qryVendaFK_TABELA: TIntegerField;
    qryVendaSUBTOTAL: TFMTBCDField;
    qryVendaDESCONTO: TFMTBCDField;
    qryVendaTROCO: TFMTBCDField;
    qryVendaDINHEIRO: TFMTBCDField;
    qryVendaTOTAL: TFMTBCDField;
    qryVendaPERCENTUAL: TFMTBCDField;
    qryVendaPERCENTUAL_ACRESCIMO: TFMTBCDField;
    qryVendaPEDIDO: TStringField;
    qryVendaTOTAL_TROCA: TFMTBCDField;
    qryVendaOS: TStringField;
    qryVendaFK_OS: TIntegerField;
    qryVendaFORMA_PAGAMENTO: TStringField;
    qryItem: TFDQuery;
    qryItemCODIGO: TIntegerField;
    qryItemFKVENDA: TIntegerField;
    qryItemITEM: TSmallintField;
    qryItemCOD_BARRA: TStringField;
    qryItemID_PRODUTO: TIntegerField;
    qryItemSITUACAO: TStringField;
    qryItemUNIDADE: TStringField;
    qryItemPRECO: TFMTBCDField;
    qryItemVALOR_ITEM: TFMTBCDField;
    qryItemVDESCONTO: TFMTBCDField;
    qryItemTOTAL: TFMTBCDField;
    qryItemACRESCIMO: TFMTBCDField;
    qryItemQTD: TFMTBCDField;
    qryItemE_MEDIO: TFMTBCDField;
    qryItemQTD_DEVOLVIDA: TFMTBCDField;
    qryItemFK_GRADE: TIntegerField;
    qryItemTTOTAL: TAggregateField;
    qryVendaFK_ENTREGADOR: TIntegerField;
    qryVendaVIRTUAL_CLIENTE: TStringField;
    qryVendaVIRTUAL_CNPJ: TStringField;
    qryItemDESCRICAO_SL: TStringField;
    qryItemEFISCAL: TStringField;
    qryVendaENTREGADOR: TStringField;
    dsVenda: TDataSource;
    qryCMovimento: TFDQuery;
    qryCMovimentoCODIGO: TIntegerField;
    qryCMovimentoID_CONTA_CAIXA: TIntegerField;
    qryCMovimentoID_USUARIO: TIntegerField;
    qryCMovimentoHISTORICO: TStringField;
    qryCMovimentoDATA: TDateField;
    qryCMovimentoHORA: TTimeField;
    qryCMovimentoFKVENDA: TIntegerField;
    qryCMovimentoLOTE: TIntegerField;
    qryCMovimentoENTRADA: TFMTBCDField;
    qryCMovimentoSAIDA: TFMTBCDField;
    qryCMovimentoTROCA: TFMTBCDField;
    qryCMovimentoSALDO: TFMTBCDField;
    qryReferencia: TFDQuery;
    IntegerField1: TIntegerField;
    IntegerField2: TIntegerField;
    dsReferencia: TDataSource;
    qryVendaFLAG_NFCE: TStringField;
    qryTabelas: TFDQuery;
    qryTabelasCODIGO: TIntegerField;
    qryTabelasDESCRICAO: TStringField;
    qryTabelasACRESCIMO: TFMTBCDField;
    qryTabelasFKEMPRESA: TIntegerField;
    qryTabelasATIVO: TStringField;
    qryVendaVIRTUAL_TX_ACRESC: TExtendedField;
    qryVendaVIRTUAL_TABELA: TStringField;
    qryVendaACRESCIMO: TFMTBCDField;
    dsTabelas: TDataSource;
    qryVendaVIRTUAL_VENDEDOR: TStringField;
    qryTotalFPG: TFDQuery;
    qryTotalFPGTIPO: TStringField;
    qryTotalFPGVALOR: TFMTBCDField;
    qryVendasFPGFLAG: TStringField;
    PageControl1: TPageControl;
    TabPrecoNormal: TTabSheet;
    TabFinaliza: TTabSheet;
    panel: TPanel;
    Bevel3: TBevel;
    Label4: TLabel;
    Label5: TLabel;
    ProgressBar1: TProgressBar;
    DBEdit6: TDBEdit;
    DBEdit8: TDBEdit;
    Panel4: TPanel;
    pnFinalizar: TPanel;
    btnFinalizar: TSpeedButton;
    pnOffline: TPanel;
    btnOffline: TSpeedButton;
    pnTransmitir: TPanel;
    btnTransmitir: TSpeedButton;
    pnPedido: TPanel;
    btnPedido: TSpeedButton;
    pnEndereco: TPanel;
    OpenPicture: TOpenPictureDialog;
    qryFPGFK_PESSOA: TIntegerField;
    Panel3: TPanel;
    Label9: TLabel;
    qryVendasFPGTROCO: TFMTBCDField;
    qryItemID_PRODUTO_SIMILAR: TIntegerField;
    qryTicket: TFDQuery;
    qryTicketDATA_EMISSAO: TDateField;
    qryTicketVENDA: TIntegerField;
    qryTicketCODIGO: TIntegerField;
    qryTicketDESCRICAO: TStringField;
    qryTicketQTD: TFMTBCDField;
    qryVendaNOME: TStringField;
    qryCliente: TFDQuery;
    qryClienteCODIGO: TIntegerField;
    qryClienteCNPJ: TStringField;
    qryClienteIE: TStringField;
    qryClienteRAZAO: TStringField;
    qryClienteFANTASIA: TStringField;
    qryClienteENDERECO: TStringField;
    qryClienteNUMERO: TStringField;
    qryClienteBAIRRO: TStringField;
    qryClienteCEP: TStringField;
    qryClienteUF: TStringField;
    qryClienteMUNICIPIO: TStringField;
    qryClienteCOMPLEMENTO: TStringField;
    qryClienteFONE1: TStringField;
    qryClienteCELULAR1: TStringField;
    qryClienteREFERENCIA: TIntegerField;
    dsCliente: TDataSource;
    mLog: TMemo;
    qryCartao: TFDQuery;
    qryCartaoCODIGO: TIntegerField;
    qryCartaoTIPO: TStringField;
    qryCartaoTTOTAL: TAggregateField;

    JvEnterAsTab1: TJvEnterAsTab;
    ActionList1: TActionList;
    actBusca: TAction;
    actSelecionaGrid: TAction;
    actTabela: TAction;
    actDesconto: TAction;
    actAcrescimo: TAction;
    actCPF: TAction;
    actConcluir: TAction;
    actCancelar: TAction;
    dsSomaFPG: TDataSource;
    acDAV: TAction;
    qrpg: TFDQuery;
    qrpgCODIGO: TIntegerField;
    qrpgTIPO: TStringField;
    qrpgVALOR: TFMTBCDField;
    qrpgINDICE: TStringField;
    qryFPGFLAG: TStringField;
    qrpgADMINISTRADORA: TStringField;
    qrpgNSU: TStringField;
    qryFPGUSA_TEF: TStringField;
    pnmensagemtef: TPanel;
    qrDinheiro: TFDQuery;
    dsDinheiro: TDataSource;
    qrCredito: TFDQuery;
    dsCredito: TDataSource;
    qrDebito: TFDQuery;
    dsDebito: TDataSource;
    qryCashBack: TFDQuery;
    qryCashBackCODIGO: TIntegerField;
    qryCashBackFK_CLIENTE: TIntegerField;
    qryCashBackHISTORICO: TStringField;
    qryCashBackDATA_CADASTRO: TDateField;
    qryCashBackENTRADA: TSingleField;
    qryCashBackSAIDA: TSingleField;
    qryCashBackFKEMPRESA: TIntegerField;
    qryCashBackFK_USUARIO: TIntegerField;
    qryCashBackFK_DEVOLUCAO: TIntegerField;
    qryCashBackFK_VENDA_FPG: TIntegerField;
    qryCashBackFK_VENDA: TIntegerField;
    qrCashback: TFDQuery;
    dsCashbackPago: TDataSource;
    qrCashbackPago: TFDQuery;
    qrPixDepositos: TFDQuery;
    dsPixDepositos: TDataSource;
    qrOutrasFormas: TFDQuery;
    dsOutrasFormas: TDataSource;
    qrPrazo: TFDQuery;
    dsPrazo: TDataSource;
    qrChecaValor: TFDQuery;

    Memo2: TMemo;
    MemoItem: TMemo;
    qryItemImpAuto: TFDQuery;
    qryItemImpAutoCODIGO: TIntegerField;
    qryItemImpAutoFKVENDA: TIntegerField;
    qryItemImpAutoID_PRODUTO: TIntegerField;
    qryItemImpAutoITEM: TSmallintField;
    qryItemImpAutoCOD_BARRA: TStringField;
    qryItemImpAutoQTD: TFMTBCDField;
    qryItemImpAutoE_MEDIO: TFMTBCDField;
    qryItemImpAutoPRECO: TFMTBCDField;
    qryItemImpAutoVALOR_ITEM: TFMTBCDField;
    qryItemImpAutoVDESCONTO: TFMTBCDField;
    qryItemImpAutoTOTAL: TFMTBCDField;
    qryItemImpAutoSITUACAO: TStringField;
    qryItemImpAutoUNIDADE: TStringField;
    qryItemImpAutoQTD_DEVOLVIDA: TFMTBCDField;
    qryItemImpAutoACRESCIMO: TFMTBCDField;
    qryItemImpAutoOS: TStringField;
    qryItemImpAutoFK_GRADE: TIntegerField;
    qryItemImpAutoID_PRODUTO_SIMILAR: TIntegerField;
    qryItemImpAutoID_SERIAL: TIntegerField;
    qryItemImpAutoFK_MESA: TIntegerField;
    qryItemImpAutoQTD_RESTANTE: TFMTBCDField;
    qryItemImpAutoOBSERVACAO: TStringField;
    qryItemImpAutoDESCRICAO: TStringField;
    qryItemImpAutoTIPO_ALIMENTO: TStringField;
    qryItemImpAutoIMPRIMIU: TStringField;
    qryItemImp: TFDQuery;
    qryItemImpCODIGO: TIntegerField;
    qryItemImpFKVENDA: TIntegerField;
    qryItemImpID_PRODUTO: TIntegerField;
    qryItemImpITEM: TSmallintField;
    qryItemImpCOD_BARRA: TStringField;
    qryItemImpQTD: TFMTBCDField;
    qryItemImpE_MEDIO: TFMTBCDField;
    qryItemImpPRECO: TFMTBCDField;
    qryItemImpVALOR_ITEM: TFMTBCDField;
    qryItemImpVDESCONTO: TFMTBCDField;
    qryItemImpTOTAL: TFMTBCDField;
    qryItemImpSITUACAO: TStringField;
    qryItemImpUNIDADE: TStringField;
    qryItemImpQTD_DEVOLVIDA: TFMTBCDField;
    qryItemImpACRESCIMO: TFMTBCDField;
    qryItemImpOS: TStringField;
    qryItemImpFK_GRADE: TIntegerField;
    qryItemImpID_PRODUTO_SIMILAR: TIntegerField;
    qryItemImpID_SERIAL: TIntegerField;
    qryItemImpFK_MESA: TIntegerField;
    qryItemImpQTD_RESTANTE: TFMTBCDField;
    qryItemImpOBSERVACAO: TStringField;
    qryItemImpDESCRICAO: TStringField;
    qryItemImpTIPO_ALIMENTO: TStringField;
    qryItemImpIMPRIMIU: TStringField;
    qrProdutoClasse: TFDQuery;
    DataSource1: TDataSource;
    qrProdutoClasseCODIGO: TIntegerField;
    qrProdutoClasseFK_MESA: TIntegerField;
    qrProdutoClasseID_PRODUTO: TIntegerField;
    qrProdutoClasseDESCRICAO: TStringField;
    qrProdutoClasseTIPO_ALIMENTO: TStringField;
    qrProdutoClasseID_VENDA: TIntegerField;
    qrOfertasDia: TFDQuery;

    qrOfertasDiaDESCRICAO: TStringField;
    qrOfertasDiaCODBARRA: TStringField;
    qrOfertasDiaPR_VENDA: TFMTBCDField;
    qrOfertasDiaPRECO_PROMO_VAREJO: TFMTBCDField;
    qryVendaTELA: TStringField;
    qryVendaHORA: TTimeField;
    pnTabPreco: TPanel;
    Label17: TLabel;
    DBLookupComboBox4: TDBLookupComboBox;
    pnPrincipal: TPanel;
    Panel7: TPanel;
    pnLinha: TPanel;
    Panel14: TPanel;
    Panel15: TPanel;
    DBText2: TDBText;
    Panel16: TPanel;
    Label11: TLabel;
    Label12: TLabel;
    Label13: TLabel;
    Label14: TLabel;
    chkEntrega: TCheckBox;
    DBText5: TDBText;
    Panel2: TPanel;
    Label1: TLabel;
    Label8: TLabel;
    Label10: TLabel;
    Label15: TLabel;
    Label16: TLabel;
    labTroco: TLabel;
    DBText8: TDBText;
    DBText9: TDBText;
    DBText10: TDBText;
    Label19: TLabel;
    Label20: TLabel;
    Label21: TLabel;
    DBGridEh1: TDBGridEh;
    qryVendasFPGNSU: TStringField;
    edtCashback: TLabel;
    DBCtrlGridCategoria: TDBCtrlGrid;
    pnFormaPgto: TPanel;
    imgCategoria: TImage;
    labFormaForma: TRzDBLabel;
    labValorPgto: TRzDBLabel;
    Image2: TImage;
    Image1: TImage;
    Image3: TImage;
    acDeleteForma: TAction;
    gdPagamentos: TDBGridEh;
    pngeral: TPanel;
    pnACrescimo: TJvPanel;
    JvLabel11: TJvLabel;
    edtPercentualAcrescimo: TDBEdit;
    edtAcrescimo: TDBEdit;
    PnDesconto: TJvPanel;
    JvLabel12: TJvLabel;
    edtPercenutal: TDBEdit;
    edtDesconto: TDBEdit;
    pnCPF: TJvPanel;
    JvLabel17: TJvLabel;
    DBEdit5: TDBEdit;
    pnMaisInfo: TJvPanel;
    JvLabel18: TJvLabel;
    DBMemo1: TDBMemo;
    Panel1: TPanel;
    edtVlRestante: TCurrencyEdit;
    qryFPGPIX_INTEGRADO: TStringField;
    pnCancelar: TPanel;
    btnCancelar: TSpeedButton;
    pnConfirmar: TPanel;
    btnConcluir: TSpeedButton;
    pnDAV: TPanel;
    btDAV: TSpeedButton;
    Label2: TLabel;
    Label3: TLabel;
    DBText1: TDBText;
    qryDescontoItens: TFDQuery;
    dsDescontoItens: TDataSource;
    RESTClient1: TRESTClient;
    RESTRequest1: TRESTRequest;
    RESTResponse1: TRESTResponse;
    qryVendaPRE_VENDA: TStringField;
    qryEnviaSync: TFDQuery;
    Label6: TLabel;
    edSaldoDevolucao: TLabel;
    qrSaldoDevolucao: TFDQuery;
    qrpgFUNCAO: TStringField;
    qryFPGFUNCAO: TStringField;
    qryItemADREMICMS: TFMTBCDField;
    qryItemTOTAL_VICMSMONORET: TFMTBCDField;
    qryItemCALCULA_CST: TStringField;
    qryProdutoADREMICMS: TFMTBCDField;
    SomaCST053: TFDQuery;
    SomaCST053TOTAL_ICMSMONORET: TFMTBCDField;
    SomaCST053TOTAL_QTD: TFMTBCDField;
    SomaCST061: TFDQuery;
    SomaCST061TOTAL_ICMSMONORET: TFMTBCDField;
    SomaCST061TOTAL_QTD: TFMTBCDField;
    qryDescontoItensDESCONTOITENS: TFloatField;
    qrySomaFPGDINHEIRO: TFloatField;
    qrySomaFPGOUTROS: TFloatField;
    qrySomaFPGTOTAL: TFloatField;
    qrDinheiroVALOR: TFloatField;
    qrCreditoVALOR: TFloatField;
    qrDebitoVALOR: TFloatField;
    qrCashbackPagoVALOR: TFloatField;
    qrPixDepositosVALOR: TFloatField;
    qrOutrasFormasVALOR: TFloatField;
    qrPrazoVALOR: TFloatField;
    qrChecaValorVALOR: TFloatField;
    qryCartaoVALOR: TFloatField;
    qryCartaoINDICE: TStringField;
    qrCashbackVALOR: TFloatField;
    qrSaldoDevolucaoVALOR: TFloatField;
    frxCashbackCoupon: TfrxReport;
    frxDBCliente: TfrxDBDataset;
    frxDBDataset1: TfrxDBDataset;
    frxDBEmpresa: TfrxDBDataset;
    frxDBItens: TfrxDBDataset;
    frxDBOfertas: TfrxDBDataset;
    frxDBPV: TfrxDBDataset;
    frxPDFExport1: TfrxPDFExport;
    frxReport: TfrxReport;
    frxXLSExport1: TfrxXLSExport;
    frxPromoDiaria: TfrxReport;
    qryFPGGERAR_NF_AUTOMATICAMENTE: TStringField;
    qryAux: TFDQuery;
    qryVendaTIPO_VENDA: TStringField;
    qrpgREDE: TStringField;
    qrpgREDECNPJ: TStringField;
    ACBrNFe1: TACBrNFe;
    ACBrNFeDANFeRL1: TACBrNFeDANFeRL;
    ACBrNFeDANFeRL2: TACBrNFeDANFeRL;
    qryNFE_M: TFDQuery;
    qryNFE_D: TFDQuery;
    dsNFE_M: TDataSource;
    dsNFE_D: TDataSource;
    qryNFE_MCODIGO: TIntegerField;
    qryNFE_MNUMERO: TIntegerField;
    qryNFE_MCHAVE: TStringField;
    qryNFE_MMODELO: TStringField;
    qryNFE_MSERIE: TStringField;
    qryNFE_MDATA_EMISSAO: TDateField;
    qryNFE_MDATA_SAIDA: TDateField;
    qryNFE_MHORA_EMISSAO: TTimeField;
    qryNFE_MHORA_SAIDA: TTimeField;
    qryNFE_MID_EMITENTE: TIntegerField;
    qryNFE_MID_CLIENTE: TIntegerField;
    qryNFE_MID_TRANSPORTADOR: TIntegerField;
    qryNFE_MFK_USUARIO: TIntegerField;
    qryNFE_MFK_CAIXA: TIntegerField;
    qryNFE_MFK_VENDEDOR: TIntegerField;
    qryNFE_MTIPO_FRETE: TStringField;
    qryNFE_MSUBTOTAL: TFMTBCDField;
    qryNFE_MTIPO_DESCONTO: TStringField;
    qryNFE_MDESPESAS: TFMTBCDField;
    qryNFE_MSEGURO: TFMTBCDField;
    qryNFE_MFRETE: TFMTBCDField;
    qryNFE_MDESCONTO: TFMTBCDField;
    qryNFE_MTROCO: TFMTBCDField;
    qryNFE_MDINHEIRO: TFMTBCDField;
    qryNFE_MTOTAL: TFMTBCDField;
    qryNFE_MBASE_ST: TFMTBCDField;
    qryNFE_MTOTAL_ST: TFMTBCDField;
    qryNFE_MBASE_IPI: TFMTBCDField;
    qryNFE_MTOTAL_IPI: TFMTBCDField;
    qryNFE_MBASEICMS: TFMTBCDField;
    qryNFE_MTOTALICMS: TFMTBCDField;
    qryNFE_MBASEICMSPIS: TFMTBCDField;
    qryNFE_MTOTALICMSPIS: TFMTBCDField;
    qryNFE_MBASEICMSCOF: TFMTBCDField;
    qryNFE_MTOTALICMSCOFINS: TFMTBCDField;
    qryNFE_MBASEISS: TFMTBCDField;
    qryNFE_MTOTALISS: TFMTBCDField;
    qryNFE_MOBSFISCO: TMemoField;
    qryNFE_MOBSCONTRIBUINTE: TMemoField;
    qryNFE_MEMAIL: TStringField;
    qryNFE_MXML: TMemoField;
    qryNFE_MPROTOCOLO: TStringField;
    qryNFE_MTRIB_MUN: TFMTBCDField;
    qryNFE_MTRIB_EST: TFMTBCDField;
    qryNFE_MTRIB_FED: TFMTBCDField;
    qryNFE_MTRIB_IMP: TFMTBCDField;
    qryNFE_MFLAG: TStringField;
    qryNFE_MFKORCAMENTO: TIntegerField;
    qryNFE_MFKVENDA: TIntegerField;
    qryNFE_MFKNOTA: TIntegerField;
    qryNFE_MESPECIE: TStringField;
    qryNFE_MMARCA: TStringField;
    qryNFE_MNVOL: TStringField;
    qryNFE_MQVOL: TIntegerField;
    qryNFE_MPESOB: TFMTBCDField;
    qryNFE_MPESOL: TFMTBCDField;
    qryNFE_MPLACA: TStringField;
    qryNFE_MUFPLACA: TStringField;
    qryNFE_MRNTC: TStringField;
    qryNFE_MSITUACAO: TStringField;
    qryNFE_MFKEMPRESA: TIntegerField;
    qryNFE_MTIPO_EMISSAO: TStringField;
    qryNFE_MFINALIDADE: TStringField;
    qryNFE_MMOVIMENTO: TStringField;
    qryNFE_MCFOP: TIntegerField;
    qryNFE_MCHAVE_NFE_REFERENCIADA: TStringField;
    qryNFE_MMOTIVO_CONTIGENCIA: TStringField;
    qryNFE_MBASE_ICMS_ST: TFMTBCDField;
    qryNFE_MVALOR_ICMS_ST: TFMTBCDField;
    qryNFE_MVFCPUFDEST: TFMTBCDField;
    qryNFE_MVICMSUFDEST: TFMTBCDField;
    qryNFE_MVICMSUFREMET: TFMTBCDField;
    qryNFE_MCONSUMIDOR_FINAL: TStringField;
    qryNFE_MNPEDIDO: TStringField;
    qryNFE_MOUTROS: TFMTBCDField;
    qryNFE_MGERA_ES: TStringField;
    qryNFE_MVFCP: TFMTBCDField;
    qryNFE_MNUMERO_AUTORIZACAO: TStringField;
    qryNFE_MCNPJ_CARTAO: TStringField;
    qryNFE_MTPINTEGRA: TSmallintField;
    qryNFE_MTPBANDEIRA: TSmallintField;
    qryNFE_MINDPAG: TSmallintField;
    qryNFE_MTPPAG: TSmallintField;
    qryNFE_MTOTAL_DESONERACAO: TFMTBCDField;
    qryNFE_MNUMERACAO: TStringField;
    qryNFE_MNOME: TStringField;
    qryNFE_MPERC_DESCONTO: TFMTBCDField;
    qryNFE_MXML_CANCELAMENTO: TMemoField;
    qryNFE_MCNF: TStringField;
    qryNFE_MIMPORTOU: TStringField;
    qryNFE_MTOTAL_ICMSMONORET: TFMTBCDField;
    qryNFE_MTOTAL_QBCMONORET: TFMTBCDField;
    qryNFE_MEXPORTA_UFSAIDAPAIS: TWideStringField;
    qryNFE_MEXPORTA_XLOCEXPORTA: TWideStringField;
    qryNFE_MEXPORTA_XLOCDESPACHO: TWideStringField;
    qryNFE_MONLINE: TIntegerField;
    qryNFE_MCMUN_FG_IBS: TIntegerField;
    qryNFE_MTOTAL_IBS_UF: TFMTBCDField;
    qryNFE_MTOTAL_IBS_MUN: TFMTBCDField;
    qryNFE_MTOTAL_CBS: TFMTBCDField;
    qryNFE_MTOTAL_IS: TFMTBCDField;
    qryNFE_MTOTAL_BASE_ST: TFMTBCDField;
    qryNFE_MTOTAL_ICMS_ST: TFMTBCDField;
    qryNFE_MTOTAL_FCP: TFMTBCDField;
    qryNFE_MTOTAL_FCP_ST: TFMTBCDField;
    qryNFE_MVIRTUAL_CFOP: TStringField;
    qryNFE_MVIRTUAL_UF_CLIENTE: TStringField;
    qryNFE_MVIRTUAL_EMPRESA: TStringField;
    qryNFE_MVIRTUAL_EMAIL: TStringField;
    qryNFE_MVIRTUAL_ISENTO: TStringField;
    qryNFE_MVIRTUAL_SITUACAO: TStringField;
    qryNFE_MVIRTUAL_CLIENTE: TStringField;
    qryNFE_DCODIGO: TIntegerField;
    qryNFE_DFKNFE: TIntegerField;
    qryNFE_DID_PRODUTO: TIntegerField;
    qryNFE_DITEM: TSmallintField;
    qryNFE_DCOD_BARRA: TStringField;
    qryNFE_DNCM: TStringField;
    qryNFE_DCFOP: TStringField;
    qryNFE_DCST: TStringField;
    qryNFE_DCSOSN: TStringField;
    qryNFE_DTIPO: TStringField;
    qryNFE_DE_MEDIO: TFMTBCDField;
    qryNFE_DBASE_ICMS: TFMTBCDField;
    qryNFE_DALIQ_ICMS: TFMTBCDField;
    qryNFE_DVALOR_ICMS: TFMTBCDField;
    qryNFE_DCST_COFINS: TStringField;
    qryNFE_DBASE_COFINS_ICMS: TFMTBCDField;
    qryNFE_DALIQ_COFINS_ICMS: TFMTBCDField;
    qryNFE_DVALOR_COFINS_ICMS: TFMTBCDField;
    qryNFE_DCST_PIS: TStringField;
    qryNFE_DBASE_PIS_ICMS: TFMTBCDField;
    qryNFE_DALIQ_PIS_ICMS: TFMTBCDField;
    qryNFE_DVALOR_PIS_ICMS: TFMTBCDField;
    qryNFE_DTRIB_MUN: TFMTBCDField;
    qryNFE_DTRIB_EST: TFMTBCDField;
    qryNFE_DTRIB_FED: TFMTBCDField;
    qryNFE_DTRIB_IMP: TFMTBCDField;
    qryNFE_DSITUACAO: TStringField;
    qryNFE_DFLAG: TStringField;
    qryNFE_DUNIDADE: TStringField;
    qryNFE_DFRETE: TFMTBCDField;
    qryNFE_DDESPESAS: TFMTBCDField;
    qryNFE_DSEGURO: TFMTBCDField;
    qryNFE_DDESCONTO: TFMTBCDField;
    qryNFE_DBASE_IPI: TFMTBCDField;
    qryNFE_DALIQ_IPI: TFMTBCDField;
    qryNFE_DVALOR_IPI: TFMTBCDField;
    qryNFE_DBASE_ICMS_ST: TFMTBCDField;
    qryNFE_DVALOR_ICMS_ST: TFMTBCDField;
    qryNFE_DVBCUFDEST: TFMTBCDField;
    qryNFE_DVFCP: TFMTBCDField;
    qryNFE_DPICMSUFDEST: TFMTBCDField;
    qryNFE_DPICMSINTER: TFMTBCDField;
    qryNFE_DPICMSINTERPART: TFMTBCDField;
    qryNFE_DVFCPUFDEST: TFMTBCDField;
    qryNFE_DVICMSUFDEST: TFMTBCDField;
    qryNFE_DVICMSUFREMET: TFMTBCDField;
    qryNFE_DCST_IPI: TStringField;
    qryNFE_DOUTROS: TFMTBCDField;
    qryNFE_DALIQ_ICMS_ST: TFMTBCDField;
    qryNFE_DGERA_ES: TStringField;
    qryNFE_DBASE_DESONERACAO: TFMTBCDField;
    qryNFE_DALIQ_DESONERACAO: TFMTBCDField;
    qryNFE_DMOTDESICMS: TSmallintField;
    qryNFE_DVICMSDESON: TFMTBCDField;
    qryNFE_DCEST: TStringField;
    qryNFE_DTOTAL: TFMTBCDField;
    qryNFE_DPESO_L: TFMTBCDField;
    qryNFE_DPESO_B: TFMTBCDField;
    qryNFE_DFK_GRADE: TIntegerField;
    qryNFE_DVBCSTRET: TFMTBCDField;
    qryNFE_DVICMSSTRET: TFMTBCDField;
    qryNFE_DVBCSTDEST: TFMTBCDField;
    qryNFE_DVICMSSTDEST: TFMTBCDField;
    qryNFE_DVL_OPERACAO: TFMTBCDField;
    qryNFE_DDESCRICAO: TStringField;
    qryNFE_DCOD_ENQ_IPI: TStringField;
    qryNFE_DMVA: TFMTBCDField;
    qryNFE_DPICMSDEFERIDO: TFMTBCDField;
    qryNFE_DVICMSDEFERIDO: TFMTBCDField;
    qryNFE_DVALOR_ICMS_ST_RET: TFMTBCDField;
    qryNFE_DBLOQUEADO: TStringField;
    qryNFE_DE_S: TStringField;
    qryNFE_DEVENDA: TStringField;
    qryNFE_DNPEDIDO: TIntegerField;
    qryNFE_DDESCRICAO_COMPLEMENTAR: TStringField;
    qryNFE_DINFO_ADICIONAIS: TStringField;
    qryNFE_DCALCULA_CST: TStringField;
    qryNFE_DADREMICMS: TFMTBCDField;
    qryNFE_DTOTAL_VICMSMONORET: TFMTBCDField;
    qryNFE_DUNIDADE_TRIBUTARIA: TStringField;
    qryNFE_DPRECO: TFMTBCDField;
    qryNFE_DQTD: TFMTBCDField;
    qryNFE_DTPESO_L: TFMTBCDField;
    qryNFE_DTPESO_B: TFMTBCDField;
    qryNFE_DCONFERIDO: TStringField;
    qryNFE_DPERCENTUAL_FCP: TFMTBCDField;
    qryNFE_DVALOR_FCP: TFMTBCDField;
    qryNFE_DPERCENTUAL_FCPST: TFMTBCDField;
    qryNFE_DVALOR_FCPST: TFMTBCDField;
    qryNFE_DPREDBCST: TFMTBCDField;
    qryNFE_DPMVAST: TFMTBCDField;
    qryNFE_DCST_IBS_CBS: TStringField;
    qryNFE_DCCLASS_TRIB: TStringField;
    qryNFE_DBASE_IBS_CBS: TFMTBCDField;
    qryNFE_DALIQ_IBS_UF: TFMTBCDField;
    qryNFE_DVALOR_IBS_UF: TFMTBCDField;
    qryNFE_DALIQ_IBS_MUN: TFMTBCDField;
    qryNFE_DVALOR_IBS_MUN: TFMTBCDField;
    qryNFE_DALIQ_CBS: TFMTBCDField;
    qryNFE_DVALOR_CBS: TFMTBCDField;
    qryNFE_DVALOR_IS: TFMTBCDField;
    qryNFE_DBASE_ST: TFMTBCDField;
    qryNFE_DTOTAL_ST: TFMTBCDField;
    qryNFE_DVLR_FCP_ST: TFMTBCDField;
    qryNFE_DVITUAL_CODBARRA: TStringField;
    qryNFE_DVIRTUAL_ALIQ_COF: TExtendedField;
    qryNFE_DVIRTUAL_ALIQ_PIS: TExtendedField;
    qryNFE_DVIRTUAL_CST_S: TStringField;
    qryNFE_DVIRTUAL_ALIQ_ICMS: TExtendedField;
    qryNFE_DVIRTUAL_CSOSN: TStringField;
    qryNFE_DVIRTUAL_CST: TStringField;
    qryNFE_DVIRTUAL_NCM: TIntegerField;
    qryNFE_DVIRTUAL_UN: TStringField;
    qryNFE_DVIRTUAL_PRECO: TExtendedField;
    qryNFE_DVIRTUAL_PRODUTO: TStringField;
    qryNFE_DVIRTUAL_FCP: TExtendedField;
    qryNFE_DVIRTUAL_MVA: TExtendedField;
    qryNFE_DVIRTUAL_REDUCAO: TExtendedField;
    qryNFE_DVIRTUAL_DIFERIDO: TFloatField;
    qryNFE_DVIRTUAL_COMBUSTIVEL: TStringField;
    qrySomaNFE: TFDQuery;
    qrySomaNFESUBTOTAL: TFMTBCDField;
    qrySomaNFEBIPI: TFMTBCDField;
    qrySomaNFEBICMS: TFMTBCDField;
    qrySomaNFEBPIS: TFMTBCDField;
    qrySomaNFEBCOFINS: TFMTBCDField;
    qrySomaNFEVLIPI: TFMTBCDField;
    qrySomaNFEVLICMS: TFMTBCDField;
    qrySomaNFEVLPIS: TFMTBCDField;
    qrySomaNFEVLCOF: TFMTBCDField;
    qrySomaNFEDESCONTO: TFMTBCDField;
    qrySomaNFEDESPESAS: TFMTBCDField;
    qrySomaNFEFRETE: TFMTBCDField;
    qrySomaNFEDESONERACAO: TFMTBCDField;
    qrySomaNFESEGURO: TFMTBCDField;
    qrySomaNFETMUN: TFMTBCDField;
    qrySomaNFETEST: TFMTBCDField;
    qrySomaNFETFED: TFMTBCDField;
    qrySomaNFETIMP: TFMTBCDField;
    qrySomaNFEVFCPUFDEST: TFMTBCDField;
    qrySomaNFEVICMSUFDEST: TFMTBCDField;
    qrySomaNFEVICMSUFREMET: TFMTBCDField;
    qrySomaNFEBASE_ICMS_ST: TFMTBCDField;
    qrySomaNFEVALOR_ICMS_ST: TFMTBCDField;
    qrySomaNFEPESO_B: TFMTBCDField;
    qrySomaNFEPESO_L: TFMTBCDField;
    qrySomaNFEQTDE: TFMTBCDField;
    qrySomaNFEVFCP: TFMTBCDField;
    qrySomaNFEVFCPST: TFMTBCDField;
    qryProdutoQTD_ATUAL: TFMTBCDField;
    qryProdutoCST_EXTERNO: TStringField;
    qryProdutoCFOP_EXTERNO: TIntegerField;
    qryProdutoCSOSN_EXTERNO: TStringField;
    qryProdutoALIQ_ICMS_EXTERNO: TFMTBCDField;
    qryProdutoALIQ_IPI: TFMTBCDField;
    qryProdutoCSTIPI: TStringField;
    qryProdutoFCP: TFMTBCDField;
    qryProdutoCOD_ENQ_IPI: TStringField;
    qryProdutoCOD_BENEFICIO: TStringField;
    qryProdutoMOTIVO_DESONERACAO: TIntegerField;
    qryProdutoPESO_L: TFMTBCDField;
    qryProdutoPESO_B: TFMTBCDField;
    qryCR: TFDQuery;
    qryCRCODIGO: TIntegerField;
    qryCRDATA: TDateField;
    qryCRFKCLIENTE: TIntegerField;
    qryCRDOC: TStringField;
    qryCRDTVENCIMENTO: TDateField;
    qryCRDATA_RECEBIMENTO: TDateField;
    qryCRSITUACAO: TStringField;
    qryCRFKEMPRESA: TIntegerField;
    qryCRFK_VENDA: TIntegerField;
    qryCRFKCONTA: TIntegerField;
    qryCRTIPO: TStringField;
    qryCRVALOR: TCurrencyField;
    qryCRDESCONTO: TCurrencyField;
    qryCRJUROS: TFMTBCDField;
    qryCRVRECEBIDO: TCurrencyField;
    qryCRVL_RESTANTE: TFMTBCDField;
    qryCRNBOLETO: TIntegerField;
    qryCRID_VENDEDOR: TIntegerField;
    qryCRCARTAO: TStringField;
    qryCRFPG_VENDA: TIntegerField;
    qryCRREMESSA: TStringField;
    qryCRREMESSA_REENVIAR: TStringField;
    qryCRID_CBR_REMESSA_UUID: TStringField;
    qryCRREMESSA_ARQUIVO: TStringField;
    qryCRFK_NFE: TIntegerField;
    qryCRFK_PEDIDO: TIntegerField;
    qryCRHISTORICO: TMemoField;
    qryCRTVALOR: TAggregateField;
    dsCR: TDataSource;
    SomaCST002: TFDQuery;
    SomaCST002TOTAL_ICMSMONORET: TFMTBCDField;
    SomaCST002TOTAL_QTD: TFMTBCDField;
    qrySoma: TFDQuery;
    qrySomaSUBTOTAL: TFMTBCDField;
    qrySomaBIPI: TFMTBCDField;
    qrySomaBICMS: TFMTBCDField;
    qrySomaBPIS: TFMTBCDField;
    qrySomaBCOFINS: TFMTBCDField;
    qrySomaVLIPI: TFMTBCDField;
    qrySomaVLICMS: TFMTBCDField;
    qrySomaVLPIS: TFMTBCDField;
    qrySomaVLCOF: TFMTBCDField;
    qrySomaDESCONTO: TFMTBCDField;
    qrySomaDESPESAS: TFMTBCDField;
    qrySomaFRETE: TFMTBCDField;
    qrySomaSEGURO: TFMTBCDField;
    qrySomaTMUN: TFMTBCDField;
    qrySomaTEST: TFMTBCDField;
    qrySomaTFED: TFMTBCDField;
    qrySomaTIMP: TFMTBCDField;
    qrySomaVFCPUFDEST: TFMTBCDField;
    qrySomaVICMSUFDEST: TFMTBCDField;
    qrySomaVICMSUFREMET: TFMTBCDField;
    qrySomaBASE_ICMS_ST: TFMTBCDField;
    qrySomaVALOR_ICMS_ST: TFMTBCDField;
    qrySomaDESONERACAO: TFMTBCDField;
    qrySomaPESO_B: TFMTBCDField;
    qrySomaPESO_L: TFMTBCDField;
    qrySomaQTDE: TFMTBCDField;
    qrySomaVFCP: TFMTBCDField;
    qrySomaVFCPST: TFMTBCDField;
    dsSoma: TDataSource;
    qryTransp: TFDQuery;
    qryTranspCODIGO: TIntegerField;
    qryTranspPESSOA: TStringField;
    qryTranspCNPJ: TStringField;
    qryTranspIE: TStringField;
    qryTranspNOME: TStringField;
    qryTranspAPELIDO: TStringField;
    qryTranspENDERECO: TStringField;
    qryTranspNUMERO: TStringField;
    qryTranspBAIRRO: TStringField;
    qryTranspCOD_CIDADE: TIntegerField;
    qryTranspCIDADE: TStringField;
    qryTranspUF: TStringField;
    qryTranspCEP: TStringField;
    qryTranspPLACA: TStringField;
    qryTranspUFPLACA: TStringField;
    qryTranspRNTC: TStringField;
    qryTranspATIVO: TStringField;
    qryTranspEMPRESA: TIntegerField;
    qryTranspRENAVAM: TStringField;
    qryTranspMOTORISTA: TStringField;
    qryTranspCPF_MOTORISTA: TStringField;
    qryClienteEMAIL1: TStringField;
    qryClienteISENTO: TStringField;
    qryClienteREGIME_TRIBUTARIO: TStringField;
    qryClienteTIPO: TStringField;
    qryProdutoTOTAL_COMPRA: TFMTBCDField;
    qryProdutoTOTAL_VENDA: TFMTBCDField;
    qryProdutoREFERENCIA: TStringField;
    qryProdutoGRUPO: TIntegerField;
    qryProdutoULTFORN: TIntegerField;
    qryProdutoLOCALIZACAO: TStringField;
    qryProdutoPR_CUSTO: TFMTBCDField;
    qryProdutoMARGEM: TCurrencyField;
    qryProdutoQTD_MIN: TFMTBCDField;
    qryProdutoE_MEDIO: TFMTBCDField;
    qryProdutoCOMISSAO: TCurrencyField;
    qryProdutoDESCONTO: TCurrencyField;
    qryProdutoFOTO: TBlobField;
    qryProdutoATIVO: TStringField;
    qryProdutoPR_CUSTO_ANTERIOR: TFMTBCDField;
    qryProdutoPR_VENDA_ANTERIOR: TFMTBCDField;
    qryProdutoULT_COMPRA: TIntegerField;
    qryProdutoULT_COMPRA_ANTERIOR: TIntegerField;
    qryProdutoPRECO_ATACADO: TFMTBCDField;
    qryProdutoQTD_ATACADO: TFMTBCDField;
    qryProdutoCOD_BARRA_ATACADO: TStringField;
    qryProdutoEMPRESA: TSmallintField;
    qryProdutoGRADE: TStringField;
    qryProdutoEFISCAL: TStringField;
    qryProdutoPAGA_COMISSAO: TStringField;
    qryProdutoPESO: TFMTBCDField;
    qryProdutoCOMPOSICAO: TStringField;
    qryProdutoPRECO_PROMO_ATACADO: TFMTBCDField;
    qryProdutoPRECO_PROMO_VAREJO: TFMTBCDField;
    qryProdutoINICIO_PROMOCAO: TDateField;
    qryProdutoFIM_PROMOCAO: TDateField;
    qryProdutoESTOQUE_INICIAL: TFMTBCDField;
    qryProdutoPR_VENDA_PRAZO: TFMTBCDField;
    qryProdutoPRECO_VARIAVEL: TStringField;
    qryProdutoAPLICACAO: TStringField;
    qryProdutoREDUCAO_BASE: TFMTBCDField;
    qryProdutoMVA: TFMTBCDField;
    qryProdutoPRODUTO_PESADO: TStringField;
    qryProdutoSERVICO: TStringField;
    qryProdutoDT_CADASTRO: TDateField;
    qryProdutoPR_CUSTO2: TFMTBCDField;
    qryProdutoPERC_CUSTO: TFMTBCDField;
    qryProdutoRESTAUTANTE: TStringField;
    qryProdutoTEMPO_ESPERA: TIntegerField;
    qryProdutoCOMPLEMENTO: TStringField;
    qryProdutoFK_MARCA: TIntegerField;
    qryProdutoPREFIXO_BALANCA: TStringField;
    qryProdutoFK_PRINCIPIO_ATIVO: TIntegerField;
    qryProdutoREMEDIO: TStringField;
    qryProdutoTIPO_RESTAURANTE: TStringField;
    qryProdutoFK_TECIDO: TDateField;
    qryProdutoCHATBOOT: TStringField;
    qryProdutoFABRICADO: TStringField;
    qryProdutoALIQ_DESON: TFMTBCDField;
    qryProdutoSERIAL: TStringField;
    qryProdutoMVA_NORMAL: TFMTBCDField;
    qryProdutoIMPRIME_TICKET: TStringField;
    qryProdutoICMS_DIFERIDO: TFMTBCDField;
    qryProdutoQTD_SABORES: TIntegerField;
    qryProdutoTRIBUTACAO_MONOFASICA: TStringField;
    qryProdutoID_MENU: TIntegerField;
    qryProdutoVALOR_PEQUENA: TFMTBCDField;
    qryProdutoVALOR_MEDIA: TFMTBCDField;
    qryProdutoVALOR_GRANDE: TFMTBCDField;
    qryProdutoTIPO_ALIMENTO: TStringField;
    qryProdutoQTD_FISCAL: TFMTBCDField;
    qryProdutoID_PRODUTO_SIMILAR: TIntegerField;
    qryProdutoDATA_PRECO: TDateField;
    qryProdutoORIGEM: TIntegerField;
    qryProdutoGLP: TFMTBCDField;
    qryProdutoGNN: TFMTBCDField;
    qryProdutoGNI: TFMTBCDField;
    qryProdutoPESO_LIQ: TFMTBCDField;
    qryProdutoANP: TStringField;
    qryProdutoCOMBUSTIVEL: TStringField;
    qryProdutoFK_LCP: TStringField;
    qryProdutoISSQN: TFMTBCDField;
    qryProdutoETQ: TStringField;
    qryProdutoTIPO_TRIBUTACAO: TStringField;
    qryProdutoUSA_PRECO_TABELADO: TSmallintField;
    qryProdutoSUBGRUPO: TIntegerField;
    qryProdutoCASHBACK: TFMTBCDField;
    qryProdutoDATA_ULT_ALTERACAO: TSQLTimeStampField;
    qryProdutoIND_SINCRONIZAR: TStringField;
    qryProdutoUSA_LOTE: TStringField;
    qryProdutoEXIBIR_OFERTA: TStringField;
    qryProdutoDIAS_VALIDADE: TIntegerField;
    qryProdutoVALOR_TAM_P: TFMTBCDField;
    qryProdutoVALOR_TAM_M: TFMTBCDField;
    qryProdutoVALOR_TAM_G: TFMTBCDField;
    qryProdutoVALOR_TAM_GG: TFMTBCDField;
    qryProdutoVALOR_TAM_EXTRA: TFMTBCDField;
    qryProdutoB_VENDA_TAMANHO: TStringField;
    qryProdutoTAMANHO_PADRAO: TStringField;
    qryProdutoENVIADO_SYNC: TStringField;
    qryProdutoFK_DEPARTAMENTO: TIntegerField;
    qryProdutoFK_SECAO: TIntegerField;
    qryProdutoUNIDADE_TRIBUTARIA: TStringField;
    qryProdutoFK_SERVICO: TStringField;
    qryProdutoBASE_PIS: TFMTBCDField;
    qryProdutoTOTAL_PIS: TFMTBCDField;
    qryProdutoBASE_COFINS: TFMTBCDField;
    qryProdutoTOTAL_COFINS: TFMTBCDField;
    qryProdutoBASE_IPI: TFMTBCDField;
    qryProdutoTOTAL_IPI: TFMTBCDField;
    qryProdutoBASE_ICMS: TFMTBCDField;
    qryProdutoTOTAL_ICMS: TFMTBCDField;
    qryProdutoBASE_ST: TFMTBCDField;
    qryProdutoTOTAL_ST: TFMTBCDField;
    qryProdutoFRETE: TFMTBCDField;
    qryProdutoVFCP: TFMTBCDField;
    qryProdutoONLINE: TIntegerField;
    qryProdutoPERMITE_TROCA: TStringField;
    qryProdutoLOCACAO_PERMITIR: TWideStringField;
    qryProdutoLOCACAO_VLOR_DIARIA: TFMTBCDField;
    qryProdutoLOCACAO_STATUS: TWideStringField;
    qryProdutoVALE_PRESENTE: TStringField;
    qryProdutoVEICULO_MODELO: TStringField;
    qryProdutoVEICULO_RENAVAM: TStringField;
    qryProdutoVEICULO_ANO: TStringField;
    qryProdutoVEICULO_COR: TStringField;
    qryProdutoVEICULO_PLACA: TStringField;
    qryProdutoVEICULO_CIDADE: TStringField;
    qryProdutoALIQ_IBS: TCurrencyField;
    qryProdutoALIQ_CBS: TCurrencyField;
    qryProdutoALIQ_IS: TCurrencyField;
    qryProdutoREGIME_APURACAO_IBS: TStringField;
    qryProdutoREGIME_APURACAO_CBS: TStringField;
    qryProdutoID_CATEGORIA: TIntegerField;
    qryProdutoALIQ_FCP: TCurrencyField;
    qryProdutoALIQ_FCP_ST: TCurrencyField;
    qryProdutoALIQ_CREDITO_SN: TCurrencyField;
    qryProdutoALIQ_ICMS: TCurrencyField;
    qryProdutoMVA_ST: TCurrencyField;
    qryProdutoCCLASS_TRIB: TStringField;
    qryProdutoCST_IBS_CBS: TStringField;
    qryProdutoALIQ_IBS_UF: TCurrencyField;
    qryProdutoALIQ_IBS_MUN: TCurrencyField;
    qryProdutoSUJEITO_IS: TStringField;
    qryProdutoCST_IS: TStringField;
    qryProdutoALIQ_ICMS_ST: TCurrencyField;
        qryLogMaster: TFDQuery;
    qryInsertItem: TFDQuery;
    qryInsertItemCODIGO: TIntegerField;
    qryInsertItemFKVENDA: TIntegerField;
    qryInsertItemID_PRODUTO: TIntegerField;
    qryInsertItemITEM: TSmallintField;
    qryInsertItemCOD_BARRA: TStringField;
    qryInsertItemNCM: TStringField;
    qryInsertItemCFOP: TStringField;
    qryInsertItemCST: TStringField;
    qryInsertItemCSOSN: TStringField;
    qryInsertItemTIPO: TStringField;
    qryInsertItemQTD: TFMTBCDField;
    qryInsertItemE_MEDIO: TFMTBCDField;
    qryInsertItemPRECO: TFMTBCDField;
    qryInsertItemVALOR_ITEM: TFMTBCDField;
    qryInsertItemVDESCONTO: TFMTBCDField;
    qryInsertItemBASE_ICMS: TFMTBCDField;
    qryInsertItemALIQ_ICMS: TFMTBCDField;
    qryInsertItemVALOR_ICMS: TFMTBCDField;
    qryInsertItemP_REDUCAO_ICMS: TFMTBCDField;
    qryInsertItemCST_COFINS: TStringField;
    qryInsertItemBASE_COFINS_ICMS: TFMTBCDField;
    qryInsertItemALIQ_COFINS_ICMS: TFMTBCDField;
    qryInsertItemVALOR_COFINS_ICMS: TFMTBCDField;
    qryInsertItemCST_PIS: TStringField;
    qryInsertItemBASE_PIS_ICMS: TFMTBCDField;
    qryInsertItemALIQ_PIS_ICMS: TFMTBCDField;
    qryInsertItemVALOR_PIS_ICMS: TFMTBCDField;
    qryInsertItemBASE_ISS: TFMTBCDField;
    qryInsertItemALIQ_ISS: TFMTBCDField;
    qryInsertItemVALOR_ISS: TFMTBCDField;
    qryInsertItemCMUNFG: TIntegerField;
    qryInsertItemCLISTASERV: TIntegerField;
    qryInsertItemTRIB_MUN: TFMTBCDField;
    qryInsertItemTRIB_EST: TFMTBCDField;
    qryInsertItemTRIB_FED: TFMTBCDField;
    qryInsertItemTRIB_IMP: TFMTBCDField;
    qryInsertItemSITUACAO: TStringField;
    qryInsertItemFLAG: TStringField;
    qryInsertItemUNIDADE: TStringField;
    qryInsertItemTOTAL: TFMTBCDField;
    qryInsertItemOUTROS: TFMTBCDField;
    qryInsertItemCEST: TStringField;
    qryInsertItemFK_GRADE: TIntegerField;
    qryInsertItemVICMSDESON: TFMTBCDField;
    qryInsertItemALIQICMSDESON: TFMTBCDField;
    qryInsertItemBLOQUEADO: TStringField;
    qryInsertItemCALCULA_CST: TStringField;
    qryInsertItemTOTAL_VICMSMONORET: TFMTBCDField;
    qryInsertItemADREMICMS: TFMTBCDField;
    Image4: TImage;
    panelEnvioNFCE: TPanel;
    gifAguarde: TACBrGIF;
    lbEnviando: TLabel;
    lbFechandoDav: TLabel;
    qryFPGCOD_BEMA: TStringField;
    qryFPGCOD_DARU: TStringField;
    qryFPGCOD_ELGI: TStringField;
    qryFPGCOD_EPSO: TStringField;
    qryFPGFK_BANDEIRA: TIntegerField;
    qryFPGGERACC: TStringField;
    qryFPGGERACX: TStringField;
    qryFPGCHAVE_PIX: TStringField;
    qryFPGIMAGEM_PIX: TStringField;
    qryFPGCASHBACK: TStringField;
    qryFPGTIPO_AJUSTE: TStringField;
    qryFPGVALOR_AJUSTE: TFMTBCDField;
    qryFPGTIPO_VALOR: TStringField;
    qryFPGAPLICAR_SOBRE: TStringField;
    qryItemOS: TStringField;
    qryItemIMPRIMIU: TStringField;
    qryItemOBSERVACAO: TStringField;
    qryItemFK_MESA: TIntegerField;
    qryItemQTD_RESTANTE: TFMTBCDField;
    qryItemID_SERIAL: TIntegerField;
    qryItemGRADE: TStringField;
    qryItemFK_LOTE: TIntegerField;
    qryItemB_VENDA_TAMANHO: TStringField;
    qryItemTAMANHO: TStringField;
    qryItemFK_COMANDA: TIntegerField;
    qryItemITEM_FRACIONADO: TIntegerField;
    qryItemCPF_PROMOCAO: TStringField;
    qryItemFK_PROMOCAO: TIntegerField;
    qryItemEM_PRODUCAO: TStringField;
    qryItemENTREGUE: TStringField;
    qryItemITEM_PRESENTE: TStringField;
    qryVendaFK_MESA: TIntegerField;
    qryVendaSTATUS_DELIVERY: TStringField;
    qryVendaNRO_CLIENTES: TIntegerField;
    qryVendaCOUVERT_MASCULO: TIntegerField;
    qryVendaCOUVERT_FEMININO: TIntegerField;
    qryVendaSITUACAO_PEDIDO: TStringField;
    qryVendaFK_COMANDA: TIntegerField;
    qryVendaFK_PREVENDA: TIntegerField;
    qryVendaENVIADO_SYNC: TStringField;
    qryVendaFKPEDIDOVENDA: TIntegerField;
    qryVendaBASE_PIS: TFMTBCDField;
    qryVendaONLINE: TIntegerField;
    qryVendaVENDA_DEVOLVIDA: TStringField;
    qryNFE_DCODIGO_1: TIntegerField;
    qryNFE_DTIPO_1: TStringField;
    qryNFE_DCODBARRA: TStringField;
    qryNFE_DREFERENCIA: TStringField;
    qryNFE_DGRUPO: TIntegerField;
    qryNFE_DUNIDADE_1: TStringField;
    qryNFE_DULTFORN: TIntegerField;
    qryNFE_DLOCALIZACAO: TStringField;
    qryNFE_DALIQ_ICM: TCurrencyField;
    qryNFE_DALIQ_PIS: TCurrencyField;
    qryNFE_DALIQ_COF: TCurrencyField;
    qryNFE_DPR_CUSTO: TFMTBCDField;
    qryNFE_DMARGEM: TCurrencyField;
    qryNFE_DPR_VENDA: TFMTBCDField;
    qryNFE_DQTD_ATUAL: TFMTBCDField;
    qryNFE_DQTD_MIN: TFMTBCDField;
    qryNFE_DE_MEDIO_1: TFMTBCDField;
    qryNFE_DCSTICMS: TStringField;
    qryNFE_DCSTE: TStringField;
    qryNFE_DCSTS: TStringField;
    qryNFE_DCSTIPI: TStringField;
    qryNFE_DCSOSN_1: TStringField;
    qryNFE_DNCM_1: TStringField;
    qryNFE_DCOMISSAO: TCurrencyField;
    qryNFE_DDESCONTO_1: TCurrencyField;
    qryNFE_DFOTO: TBlobField;
    qryNFE_DATIVO: TStringField;
    qryNFE_DCFOP_1: TStringField;
    qryNFE_DPR_CUSTO_ANTERIOR: TFMTBCDField;
    qryNFE_DPR_VENDA_ANTERIOR: TFMTBCDField;
    qryNFE_DULT_COMPRA: TIntegerField;
    qryNFE_DULT_COMPRA_ANTERIOR: TIntegerField;
    qryNFE_DPRECO_ATACADO: TFMTBCDField;
    qryNFE_DQTD_ATACADO: TFMTBCDField;
    qryNFE_DCOD_BARRA_ATACADO: TStringField;
    qryNFE_DALIQ_IPI_1: TFMTBCDField;
    qryNFE_DEMPRESA: TSmallintField;
    qryNFE_DCEST_1: TStringField;
    qryNFE_DGRADE: TStringField;
    qryNFE_DEFISCAL: TStringField;
    qryNFE_DPAGA_COMISSAO: TStringField;
    qryNFE_DPESO: TFMTBCDField;
    qryNFE_DCOMPOSICAO: TStringField;
    qryNFE_DPRECO_PROMO_ATACADO: TFMTBCDField;
    qryNFE_DPRECO_PROMO_VAREJO: TFMTBCDField;
    qryNFE_DINICIO_PROMOCAO: TDateField;
    qryNFE_DFIM_PROMOCAO: TDateField;
    qryNFE_DESTOQUE_INICIAL: TFMTBCDField;
    qryNFE_DPR_VENDA_PRAZO: TFMTBCDField;
    qryNFE_DPRECO_VARIAVEL: TStringField;
    qryNFE_DAPLICACAO: TStringField;
    qryNFE_DREDUCAO_BASE: TFMTBCDField;
    qryNFE_DMVA_1: TFMTBCDField;
    qryNFE_DFCP: TFMTBCDField;
    qryNFE_DPRODUTO_PESADO: TStringField;
    qryNFE_DSERVICO: TStringField;
    qryNFE_DDT_CADASTRO: TDateField;
    qryNFE_DDESCRICAO_1: TStringField;
    qryNFE_DPR_CUSTO2: TFMTBCDField;
    qryNFE_DPERC_CUSTO: TFMTBCDField;
    qryNFE_DRESTAUTANTE: TStringField;
    qryNFE_DTEMPO_ESPERA: TIntegerField;
    qryNFE_DCOMPLEMENTO: TStringField;
    qryNFE_DFK_MARCA: TIntegerField;
    qryNFE_DPREFIXO_BALANCA: TStringField;
    qryNFE_DFK_PRINCIPIO_ATIVO: TIntegerField;
    qryNFE_DREMEDIO: TStringField;
    qryNFE_DTIPO_RESTAURANTE: TStringField;
    qryNFE_DFK_TECIDO: TDateField;
    qryNFE_DCFOP_EXTERNO: TIntegerField;
    qryNFE_DPESO_L_1: TFMTBCDField;
    qryNFE_DPESO_B_1: TFMTBCDField;
    qryNFE_DCHATBOOT: TStringField;
    qryNFE_DFABRICADO: TStringField;
    qryNFE_DALIQ_DESON: TFMTBCDField;
    qryNFE_DMOTIVO_DESONERACAO: TIntegerField;
    qryNFE_DCOD_BENEFICIO: TStringField;
    qryNFE_DCOD_ENQ_IPI_1: TStringField;
    qryNFE_DSERIAL: TStringField;
    qryNFE_DMVA_NORMAL: TFMTBCDField;
    qryNFE_DIMPRIME_TICKET: TStringField;
    qryNFE_DICMS_DIFERIDO: TFMTBCDField;
    qryNFE_DQTD_SABORES: TIntegerField;
    qryNFE_DTRIBUTACAO_MONOFASICA: TStringField;
    qryNFE_DID_MENU: TIntegerField;
    qryNFE_DVALOR_PEQUENA: TFMTBCDField;
    qryNFE_DVALOR_MEDIA: TFMTBCDField;
    qryNFE_DVALOR_GRANDE: TFMTBCDField;
    qryNFE_DTIPO_ALIMENTO: TStringField;
    qryNFE_DQTD_FISCAL: TFMTBCDField;
    qryNFE_DID_PRODUTO_SIMILAR: TIntegerField;
    qryNFE_DDATA_PRECO: TDateField;
    qryNFE_DCSOSN_EXTERNO: TStringField;
    qryNFE_DCST_EXTERNO: TStringField;
    qryNFE_DALIQ_ICMS_EXTERNO: TFMTBCDField;
    qryNFE_DORIGEM: TIntegerField;
    qryNFE_DGLP: TFMTBCDField;
    qryNFE_DGNN: TFMTBCDField;
    qryNFE_DGNI: TFMTBCDField;
    qryNFE_DPESO_LIQ: TFMTBCDField;
    qryNFE_DANP: TStringField;
    qryNFE_DCOMBUSTIVEL: TStringField;
    qryNFE_DFK_LCP: TStringField;
    qryNFE_DISSQN: TFMTBCDField;
    qryNFE_DETQ: TStringField;
    qryNFE_DTIPO_TRIBUTACAO: TStringField;
    qryNFE_DUSA_PRECO_TABELADO: TSmallintField;
    qryNFE_DSUBGRUPO: TIntegerField;
    qryNFE_DCASHBACK: TFMTBCDField;
    qryNFE_DDATA_ULT_ALTERACAO: TSQLTimeStampField;
    qryNFE_DIND_SINCRONIZAR: TStringField;
    qryNFE_DUSA_LOTE: TStringField;
    qryNFE_DEXIBIR_OFERTA: TStringField;
    qryNFE_DDIAS_VALIDADE: TIntegerField;
    qryNFE_DVALOR_TAM_P: TFMTBCDField;
    qryNFE_DVALOR_TAM_M: TFMTBCDField;
    qryNFE_DVALOR_TAM_G: TFMTBCDField;
    qryNFE_DVALOR_TAM_GG: TFMTBCDField;
    qryNFE_DVALOR_TAM_EXTRA: TFMTBCDField;
    qryNFE_DB_VENDA_TAMANHO: TStringField;
    qryNFE_DTAMANHO_PADRAO: TStringField;
    qryNFE_DENVIADO_SYNC: TStringField;
    qryNFE_DADREMICMS_1: TFMTBCDField;
    qryNFE_DFK_DEPARTAMENTO: TIntegerField;
    qryNFE_DFK_SECAO: TIntegerField;
    qryNFE_DUNIDADE_TRIBUTARIA_1: TStringField;
    qryNFE_DFK_SERVICO: TStringField;
    qryNFE_DBASE_PIS: TFMTBCDField;
    qryNFE_DTOTAL_PIS: TFMTBCDField;
    qryNFE_DBASE_COFINS: TFMTBCDField;
    qryNFE_DTOTAL_COFINS: TFMTBCDField;
    qryNFE_DBASE_IPI_1: TFMTBCDField;
    qryNFE_DTOTAL_IPI: TFMTBCDField;
    qryNFE_DBASE_ICMS_1: TFMTBCDField;
    qryNFE_DTOTAL_ICMS: TFMTBCDField;
    qryNFE_DBASE_ST_1: TFMTBCDField;
    qryNFE_DTOTAL_ST_1: TFMTBCDField;
    qryNFE_DFRETE_1: TFMTBCDField;
    qryNFE_DVFCP_1: TFMTBCDField;
    qryNFE_DONLINE: TIntegerField;
    qryNFE_DPERMITE_TROCA: TStringField;
    qryNFE_DLOCACAO_PERMITIR: TWideStringField;
    qryNFE_DLOCACAO_VLOR_DIARIA: TFMTBCDField;
    qryNFE_DLOCACAO_STATUS: TWideStringField;
    qryNFE_DVALE_PRESENTE: TStringField;
    qryNFE_DVEICULO_MODELO: TStringField;
    qryNFE_DVEICULO_RENAVAM: TStringField;
    qryNFE_DVEICULO_ANO: TStringField;
    qryNFE_DVEICULO_COR: TStringField;
    qryNFE_DVEICULO_PLACA: TStringField;
    qryNFE_DVEICULO_CIDADE: TStringField;
    qryNFE_DALIQ_IBS: TCurrencyField;
    qryNFE_DALIQ_CBS_1: TCurrencyField;
    qryNFE_DALIQ_IS: TCurrencyField;
    qryNFE_DREGIME_APURACAO_IBS: TStringField;
    qryNFE_DREGIME_APURACAO_CBS: TStringField;
    qryNFE_DID_CATEGORIA: TIntegerField;
    qryNFE_DALIQ_CREDITO_SN: TCurrencyField;
    qryNFE_DALIQ_ICMS_1: TCurrencyField;
    qryNFE_DMVA_ST: TCurrencyField;
    qryNFE_DCCLASS_TRIB_1: TStringField;
    qryNFE_DCST_IBS_CBS_1: TStringField;
    qryNFE_DALIQ_IBS_UF_1: TCurrencyField;
    qryNFE_DALIQ_IBS_MUN_1: TCurrencyField;
    qryNFE_DSUJEITO_IS: TStringField;
    qryNFE_DCST_IS: TStringField;
    qryNFE_DALIQ_ICMS_ST_1: TCurrencyField;
    qryNFE_DALIQ_FCP: TCurrencyField;
    qryNFE_DALIQ_FCP_ST: TCurrencyField;
    qryNFE_DCST_REFORMA: TStringField;
    qryNFE_DVBC_IBSCBS: TFMTBCDField;
    qryNFE_DPIBSUF: TFMTBCDField;
    qryNFE_DVIBSUF: TFMTBCDField;
    qryNFE_DPDIF_IBSUF: TFMTBCDField;
    qryNFE_DVDIF_IBSUF: TFMTBCDField;
    qryNFE_DVDEVTRIB_IBSUF: TFMTBCDField;
    qryNFE_DPREDALIQ_IBSUF: TFMTBCDField;
    qryNFE_DPALIQEFET_IBSUF: TFMTBCDField;
    qryNFE_DPIBSMUN: TFMTBCDField;
    qryNFE_DVIBSMUN: TFMTBCDField;
    qryNFE_DPDIF_IBSMUN: TFMTBCDField;
    qryNFE_DVDIF_IBSMUN: TFMTBCDField;
    qryNFE_DVDEVTRIB_IBSMUN: TFMTBCDField;
    qryNFE_DPREDALIQ_IBSMUN: TFMTBCDField;
    qryNFE_DPALIQEFET_IBSMUN: TFMTBCDField;
    qryNFE_DVIBS_TOTAL: TFMTBCDField;
    qryNFE_DPCBS: TFMTBCDField;
    qryNFE_DVCBS: TFMTBCDField;
    qryNFE_DPDIF_CBS: TFMTBCDField;
    qryNFE_DVDIF_CBS: TFMTBCDField;
    qryNFE_DVDEVTRIB_CBS: TFMTBCDField;
    qryNFE_DPREDALIQ_CBS: TFMTBCDField;
    qryNFE_DPALIQEFET_CBS: TFMTBCDField;
    qryNFE_DCSTRIG: TSmallintField;
    qryNFE_DCCLASSTRIB_REG: TStringField;
    qryNFE_DPALIQEFET_REG_IBSUF: TFMTBCDField;
    qryNFE_DVTRIB_REG_IBSUF: TFMTBCDField;
    qryNFE_DPALIQEFET_REG_IBSMUN: TFMTBCDField;
    qryNFE_DVTRIB_REG_IBSMUN: TFMTBCDField;
    qryNFE_DPALIQEFET_REG_CBS: TFMTBCDField;
    qryNFE_DVTRIB_REG_CBS: TFMTBCDField;
    qryNFE_DQBC_MONO: TFMTBCDField;
    qryNFE_DADREM_MONO_CBS: TFMTBCDField;
    qryNFE_DADREM_MONO_IBS: TFMTBCDField;
    qryNFE_DVCBS_MONO: TFMTBCDField;
    qryNFE_DVIBS_MONO: TFMTBCDField;
    qryNFE_DQBC_MONO_RETEN: TFMTBCDField;
    qryNFE_DADREM_MONO_RETEN_IBS: TFMTBCDField;
    qryNFE_DVIBS_MONO_RETEN: TFMTBCDField;
    qryNFE_DVCBS_MONO_RETEN: TFMTBCDField;
    qryNFE_DQBC_MONO_RET: TFMTBCDField;
    qryNFE_DADREM_MONO_RET_IBS: TFMTBCDField;
    qryNFE_DVIBS_MONO_RET: TFMTBCDField;
    qryNFE_DVCBS_MONO_RET: TFMTBCDField;
    qryNFE_DPDIF_MONO_IBS: TFMTBCDField;
    qryNFE_DVIBS_MONO_DIF: TFMTBCDField;
    qryNFE_DPDIF_MONO_CBS: TFMTBCDField;
    qryNFE_DVCBS_MONO_DIF: TFMTBCDField;
    qryNFE_DVTOT_IBSMONO_ITEM: TFMTBCDField;
    qryNFE_DVTOT_CBSMONO_ITEM: TFMTBCDField;
    qryNFE_DVIBS_ESTCRED: TFMTBCDField;
    qryNFE_DVCBS_ESTCRED: TFMTBCDField;
    qryNFE_DCCREDPRES: TSmallintField;
    qryNFE_DVBC_CREDPRES: TFMTBCDField;
    qryNFE_DPCREDPRES_CBS: TFMTBCDField;
    qryNFE_DVCREDPRES_CBS: TFMTBCDField;
    qryNFE_DVCREDPRES_COND_SUS_CBS: TFMTBCDField;
    qryNFE_DPCREDPRES_IBS: TFMTBCDField;
    qryNFE_DVCREDPRES_IBS: TFMTBCDField;
    qryNFE_DVCREDPRES_COND_SUS_IBS: TFMTBCDField;
    qryNFE_DVCREDPRES_IBSZFM: TFMTBCDField;
    qryNFE_DVTRANSFCRED_IBS: TFMTBCDField;
    qryNFE_DVTRANSFCRED_CBS: TFMTBCDField;
    qryNFE_DIBSCBS_DOACAO: TIntegerField;
    qryNFE_DINDICADOR_OPERACAO: TIntegerField;
    qryNFE_MTOTAL_BC_IBSCBS: TFMTBCDField;
    qryNFE_MTOTAL_IBSUF: TFMTBCDField;
    qryNFE_MTOTAL_DIF_UF: TFMTBCDField;
    qryNFE_MTOTAL_DEVTRIB_UF: TFMTBCDField;
    qryNFE_MTOTAL_IBSMUN: TFMTBCDField;
    qryNFE_MTOTAL_DIF_MUN: TFMTBCDField;
    qryNFE_MTOTAL_DEVTRIB_MUN: TFMTBCDField;
    qryNFE_MTOTAL_DIF_CBS: TFMTBCDField;
    qryNFE_MTOTAL_DEVTRIB_CBS: TFMTBCDField;
    qryNFE_MTOTAL_IBSMONO: TFMTBCDField;
    qryNFE_MTOTAL_CBSMONO: TFMTBCDField;
    qryNFE_MTOTAL_IBSMONO_RETEN: TFMTBCDField;
    qryNFE_MTOTAL_CBSMONO_RETEN: TFMTBCDField;
    qryNFE_MTOTAL_IBSMONO_RET: TFMTBCDField;
    qryNFE_MTOTAL_CBSMONO_RET: TFMTBCDField;
    qryNFE_MTOTAL_IBS_ESTCRED: TFMTBCDField;
    qryNFE_MTOTAL_CBS_ESTCRED: TFMTBCDField;
    qryNFE_MTOTAL_CREDPRES_CBS: TFMTBCDField;
    qryNFE_MTOTAL_CREDPRES_COND_SUS_CBS: TFMTBCDField;
    qryNFE_MTOTAL_CREDPRES_IBS: TFMTBCDField;
    qryNFE_MTOTAL_CREDPRES_COND_SUS_IBS: TFMTBCDField;
    procedure FormShow(Sender: TObject);
    procedure qryVendasFPGNewRecord(DataSet: TDataSet);
    procedure qryVendasFPGBeforeOpen(DataSet: TDataSet);
    procedure qryVendasFPGBeforeInsert(DataSet: TDataSet);
    procedure qryFPGAfterPost(DataSet: TDataSet);
    procedure btnOfflineClick(Sender: TObject);
    procedure btnTransmitirClick(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure edtDescontoExit(Sender: TObject);
    procedure btnFinalizarClick(Sender: TObject);
    procedure btnPedidoClick(Sender: TObject);
    procedure Pedido1Click(Sender: TObject);
    procedure FinalizarPedido1Click(Sender: TObject);
    procedure edtPercenutalExit(Sender: TObject);
    procedure FormCreate(Sender: TObject);
    procedure DBEdit5KeyPress(Sender: TObject; var Key: Char);
    procedure frxReportGetValue(const VarName: string; var Value: Variant);
    procedure DBLookupComboBox4Exit(Sender: TObject);
    procedure DBGridEh1KeyPress(Sender: TObject; var Key: Char);
    procedure qryVendasFPGAfterPost(DataSet: TDataSet);
    procedure dsVendasFPGDataChange(Sender: TObject; Field: TField);
    procedure qryVendaBeforePost(DataSet: TDataSet);
    procedure qryVendaAfterDelete(DataSet: TDataSet);
    procedure qryCMovimentoBeforePost(DataSet: TDataSet);
    procedure qryVendaAfterPost(DataSet: TDataSet);
    procedure FormActivate(Sender: TObject);
    procedure qryItemAfterPost(DataSet: TDataSet);
    procedure qryItemAfterDelete(DataSet: TDataSet);
    procedure edtPercentualAcrescimoExit(Sender: TObject);
    procedure edtAcrescimoExit(Sender: TObject);
    procedure qryVendasFPGAfterDelete(DataSet: TDataSet);
    procedure DBMemo1Enter(Sender: TObject);
    procedure DBMemo1Exit(Sender: TObject);
    procedure DBLookupComboboxEh2Exit(Sender: TObject);
    procedure DBLookupComboboxEh1Enter(Sender: TObject);
    procedure DBLookupComboboxEh1Exit(Sender: TObject);
    procedure grpPessoaExit(Sender: TObject);
    procedure DBGridPesDblClick(Sender: TObject);
    procedure ImageFpgDblClick(Sender: TObject);
    procedure actBuscaExecute(Sender: TObject);
    procedure actSelecionaGridExecute(Sender: TObject);
    procedure actTabelaExecute(Sender: TObject);
    procedure actDescontoExecute(Sender: TObject);
    procedure actAcrescimoExecute(Sender: TObject);
    procedure actCPFExecute(Sender: TObject);
    procedure actConcluirExecute(Sender: TObject);
    procedure actCancelarExecute(Sender: TObject);
    procedure DBEdit27KeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DBEdit27Exit(Sender: TObject);
    procedure DBEdit5Exit(Sender: TObject);
    procedure acDAVExecute(Sender: TObject);
    procedure gdPagamentosEnter(Sender: TObject);
    procedure gdPagamentosKeyDown(Sender: TObject; var Key: Word;
      Shift: TShiftState);
    procedure gdPagamentosKeyPress(Sender: TObject; var Key: Char);
    procedure btnConcluirClick(Sender: TObject);
    procedure btDAVClick(Sender: TObject);
    procedure btnCancelarClick(Sender: TObject);
    procedure DBCtrlGridCategoriaPaintPanel(DBCtrlGrid: TDBCtrlGrid;
      Index: Integer);
    procedure acDeleteFormaExecute(Sender: TObject);
    procedure DBGridEh1Enter(Sender: TObject);
    procedure Panel2Enter(Sender: TObject);
    procedure qryVendaAfterOpen(DataSet: TDataSet);
    procedure lLoadingTimerTimer(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure qryNFE_MNewRecord(DataSet: TDataSet);
    procedure qryItemPRECOChange(Sender: TField);
    procedure qryItemITEMChange(Sender: TField);
  private
    ClicouPedido, notaexiste, AplicouDesconto: Boolean;
    FTotalNotaCalculado: Currency;
    FTotalBC_IBSCBS: Currency;
    FTotalTrib: Currency;
    FTotalBC: Currency;
    FTotalICMS: Currency;
    FTotalBCST: Currency;
    FTotalST: Currency;
    FTotalFCP: Currency;
    FTotalFCPST: Currency;
    FTotalDesc: Currency;
    FTotalPIS: Currency;
    FTotalCOFINS: Currency;
    FTotal_vIBSUF: Currency;
    FTotal_vIBSMun: Currency;
    FTotal_vCBS: Currency;
    FTotal_vCBSDif: Currency;
    FTotal_vCBSDevTrib: Currency;
    FTotal_vIBS: Currency;
    FTotalDifUF: Currency;
    FTotalDifMun: Currency;
    FTotalDevTribUF: Currency;
    FTotalDevTribMun: Currency;
    FTotalCBSMono: Currency;
    FTotalIBSMono: Currency;
    FTotalCBSMonoReten: Currency;
    FTotalIBSMonoReten: Currency;
    FTotalIBSMonoRet: Currency;
    FTotalCBSMonoRet: Currency;
    FTotalIBSEstCred: Currency;
    FTotalCBSEstCred: Currency;
    FTotalCBSCredPres: Currency;
    FTotalCBSCredPresCondSus: Currency;
    FTotalvCredPres: Currency;
    FTotalCredPresCondSus: Currency;
    FPodeFecharPos: Boolean;
    FTotalCartao: Extended;
    nNfce: Integer;
    ValorCreditoUsado: Currency;
    UsouCredito: Boolean;
    FIdBandeira : Integer;
    Mensagem, filtratipo: string;
    sSql, vPorta, TipoEmissao: string;
    vUsaGaveta, vImprime, vContingencia, voffline, vFazEntrega: Boolean;
    vNumeracao, vSerie, vVias: Integer;
    vLogHistorico: string;
    FTipoPagamento: TDictionary<string, TpcnFormaPagamento>;
    FPreviewJaMostrado: Boolean;
    FParcela: Extended;
    NotaF: NotaFiscal;
    Servico: TDetCollectionItem;
    Produto: TDetCollectionItem;
    Volume: TVolCollectionItem;
    Duplicata: TDupCollectionItem;
    Pagamento: TpagCollectionItem;
    ObsComplementar: TobsContCollectionItem;
    ObsFisco: TobsFiscoCollectionItem;
    Referenciada: TNFrefCollectionItem;
    DI: TDICollectionItem;
    Adicao: TAdiCollectionItem;
    ProcReferenciado: TprocRefCollectionItem;
     totalIS,totalBCIBSCBS,totalIBS ,totalvCredPres,
    totalCredPresCondSus , totalDifUF, totalDevTribUF, totalIBSUF,
    totalIBSMun, totalDifMun, totalDevTribMun,
    totalCBSDif,  totalCBSDevTrib, totalCBS, totalCBSCredPres,totalCBSCredPresCondSus,
    totalIBSMono,totalCBSMono,totalIBSMonoReten, totalCBSMonoReten,totalIBSMonoRet,
    totalCBSMonoRet, totalIBSEstCred, totalCBSEstCred, totalIBSCBSISNF : Currency;
    FConnection: TFDConnection;
    FIntegrador: TIntegradorNFeReforma;
    procedure ConectarBanco;

    procedure PreencherTipoPagamento(ATiposPag: TDictionary<string, TpcnFormaPagamento>);
    function GetTipoPag(ATipo: string): TpcnFormaPagamento;
    function GetBandeira(ABandeira: string): TpcnBandeiraCartao;
    procedure ProcessarCreditoCliente;

    function CalcularBaseIBSNFe(): Extended;
    function CalcularBaseCBSNFe(): Extended;

    procedure PreencherPagamentoNFCe(ANFe: TNFe);
    procedure ImprimirCupom;
    procedure GerarNFCe(NumNFe: String);
    procedure GeraFinanceiro;
    procedure ImportaPedido;
    procedure Gera;
    function ValidaNegocios: Boolean;
    procedure RatearDesconto;
    procedure ApagaFpgZerada;
    procedure CadastraFPG;
    procedure ImprimeA4;
    procedure CalculaTroco;
    procedure GravaTotal;
    procedure BuscaOS(numero: Integer);
    procedure LancaCartaoDebitoCaixa;
    procedure LancaNotinha;
    procedure LancaCartaCreditoCaixa;
    procedure LancaCartaoCreditoParcelas;
    procedure LancaContasReceber(idForma: Integer; Tipo: String);
    procedure LancaDepositoConta;
    procedure LancaChequesCR;

    procedure LancaTroca;
    function ValidaCPF_CNPJ: Boolean;
    function ChecaLimite: Boolean;
    function ChecaFaturas: Boolean;
    function ChecaNotinhas: Boolean;
    function ChecaLancamento: Boolean;
    procedure sTransmitida;
    procedure sCancelada;
    procedure sDenegado;
    procedure sDuplicidade;
    procedure sInutilizado;
    function Parcelas: string;
    function StrToPaginaCodigo(const AValor: String): TACBrPosPaginaCodigo;
    procedure GerarCFe(const ASerie, ANumero: Integer);
    procedure EnviarCFe(const ASerie, ANumero: Integer);
    procedure ImprimePedido;
    function GravarCFe(const ASerie, ANumero, ASerieSat, ANumeroSat: Integer;
      const AChave, ANumeroProtocolo: String; const ADataHoraRecto: TDateTime;
      const AXML: String): Boolean;
    procedure EnviarGravarNFCe;
    procedure AtualizaTotal;
    procedure FechaVenda(Tipo: string);
    procedure LancaContaMovimento;
    procedure ZeraFPG;
    procedure CarregaImagem;
    procedure LancaTroco;
    function VerificaEstoqueFiscal: Boolean;
    procedure ChamaEstoque_FI_Insuficiente;
    function TotalCartaoTEF: Extended;
    procedure ImprimeTicket;
    procedure GetCliente;
    function TotalTEF: Extended;
    function ChamaTEF: Boolean;
    procedure ChamarTefMultiPlus(ACodigoFPG: Integer);
    procedure FinalizaPedido;
    procedure FinalizaNFCeOffLine;
    function SomaCartao: Extended;
    procedure FechaTef;
    procedure InformarValor;
    procedure CalculaRestante;
    procedure LimparFormasdePagamento;
    procedure ValoresInformados;


    // Cashback Funcoes
    function CreditoCliente(aCodigo: Integer): currency;
    function CreditoDevolucao(aCodigo: Integer): currency;
    function CodigoFPG_Credito(aTipo: string): Integer;
    procedure UpdateCRedito(aVenda, aCodigo: Integer; AValor: currency);
    procedure CalculaCashBack(aVenda: Integer);
    procedure InsereCashBack(aCliente: Integer; AValor: currency);
    function ChecaValorCashback: Boolean;
    function ChecaValorTroca: Boolean;
    procedure DebitaCashback;
    procedure AtualizaSaldoCashback;
    procedure Ecolife;
    procedure OfertasDay;
    { Impressao de Producao begin }
    procedure MostraPainelFuncoes;

    procedure ImpressaoProducao;
    procedure ImprimeItemAuto(aCodigo: Integer);
    procedure GravaImprimiu(aCodigo: Integer);
    procedure RodapeImprimeItem(aCodigo: Integer);
    procedure UpdateItem(aCodigo: Integer);
    procedure CabecalhoImprimeItem(aMesa: String);
    procedure SalvarPersonaliacao;
    procedure EnviarPDFWPP;
    procedure ConvertFileToBase64(const AInFileName, AOutFileName: string);
    function ObterValorCreditoValido(CreditoDisponivel: Currency): Currency;

    function DeterminarFatoGeradorMunicipio(): integer;
    function ValidarNCMComReformaTributaria(IDProduto: Integer; var vCSTIBS, vCClassTrib: string): string;
    function CalcularBaseIBS(): Extended;
    function CalcularBaseCBS(): Extended;
    function BuscarAliquotaFCP(IDProduto: Integer): Extended;
    function BuscarAliquotaFCPST(IDProduto: Integer): Extended;
    function BuscarMVAST(IDProduto: Integer): Extended;
    function BuscarAliquotaST(IDProduto: Integer): Extended;
    function CalcularBaseICMS(): Extended;
    function BuscarAliquotaICMS(IDProduto: Integer): Extended;
    function CalcularBaseST(): Extended;
    function ObterTotalBaseST(): Extended;
    function ObterTotalICMSST(): Extended;
    function ObterTotalFCP(): Extended;
    function ObterTotalFCPST(): Extended;
    function ValidarCFOP(CFOP, UFEmitente, UFDestinatario: string): Boolean;
    function BuscarAliquotaCreditoSN(IDProduto: integer): Extended;
    function StrToCSTIBSCBS(const s: string): TCSTIBSCBS;
    function BuscarAliquotaIBSCBS(CodigoProduto: Integer; UFDestino: string;
      out AliqIBSUF, AliqIBSMun, AliqCBS: Double;
      out CSTIBSCBS, CClassTrib: string
      ): Boolean;

    procedure ConfigurarDadosEmitente;
    procedure ConfigurarDadosDestinatario;
    procedure ConfigurarGTINEAN(const Prod: TProd);
    procedure BuscarDadosProdutoComIBSCBS(IDProduto: integer; var vCSTIBS, vCClassTrib: string);
    procedure ConfigurarIBSCBS(Item: TDetCollectionItem);
    procedure ConfigurarTotaisComIBSCBS(var FTOTALDESON: Extended);
    procedure ConfigurarICMS(var FAliqDeson: Extended; var FTOTALDESON: Extended; var vMsg: string);
    procedure ConfigurarPIS();
    procedure ConfigurarCOFINS();
    procedure ConfigurarInformacoesComplementaresReforma(var vMsg: string);
    procedure CalcularTotaisIBSCBS();
    procedure ValidarRegrasReformaTributaria();
    procedure ConfigurarPagamento;
    procedure ConfigurarICMSSimplesNacional;
    procedure ConfigurarICMSRegimeNormal(var vMsg: string);
    procedure ConfigurarFCP();
    procedure DeterminarTipoNota(var vTipoNotaCredito, vTipoNotaDebito: string);
    procedure ConfigurarURLConsultaPorUF();
    procedure ValidarOperacaoEspecialNFCe();
    procedure ValidarCoerenciaIBSCBSNFCe();

    // Rotinas ALdy
    procedure removeErrosVenda(idVenda: Integer; Tipo: Integer);
    { Impressao de Producao  end }

    { Private declarations }

    procedure ImprimeSenha(ANumeroSenha : String; ASL: TStringList);
    function GerarSenhaAtendimento: Integer;

    function Tipo_Transmissao: Integer;
    function ValidarTipoPessoa(const pIDCliente: string): TTipoPessoa;
    procedure GerarNFe(NumNFe: String);

    procedure Nota_Produto;
    procedure Nota_Produto_Adicionais;
    procedure Nota_Produto_Combustiveis;
    procedure Nota_Produto_Lei_Transparencia;
    procedure Nota_Produto_Zera_Impostos;
    procedure Nota_Produto_Desoneracao(var FTOTALDESON: Extended);
    procedure Nota_Produto_CST;
    procedure Nota_Produto_ICMS;
    procedure Nota_Produto_Icms_Retido;
    procedure Nota_Produto_Icms_diferido;
    procedure Nota_Produto_ICMS_ST;
    procedure Nota_Produto_Icms_Partilha;
    procedure Nota_Produto_CST_IPI;
    procedure Nota_produto_IPI;
    procedure Nota_produto_Pis;
    procedure Nota_Produto_Cofins;
    procedure Nota_Produto_Complementar;
    procedure Nota_total;
    procedure Nots_Total_Lei_Transparencia;
    procedure Nota_Total_Partilha;
    procedure Nota_Transportadora;
    procedure Nota_Bahia;
    procedure Nota_Volume;
    procedure Nota_Pagamento;
    procedure Nota_Duplicta;
    procedure Nota_Responsavel;
    procedure Notas_Adicionais;
    procedure Nota_Finaliza_NFe;
    function NotaPlaca: String;
    procedure TotalNFe;
    procedure ZeraImpostos;
    procedure Calcula_Icms_Proprio;
    procedure Calcula_ICMS_Proprio_Reducao;
    procedure Calcula_IPI;
    procedure Calcula_PIS;
    procedure CalculaCOFINS;
    procedure Zera_ICMS_Simples_Nacional;
    procedure CalculaDiferimento;
    function CalculaCredito: extended;
    procedure UPdateItens(codigo: Integer);
    procedure Nota_Ide(NumNFe: string);
    procedure Nota_Emitente;
    procedure Nota_Destinatario;

    procedure ImportaPedidoNFE;
    procedure EmitirNFe;
    procedure CalculaTotais;
    procedure CSTOrigem;
    procedure CSTRegimeSimples;
    procedure CSTRegimeNormal;
    procedure sDenegada;
    procedure sInutilizada;
    procedure sTransmitidaNFe;
    function SomenteNumeros(const Texto: string): string;
    procedure ConfigurarIBSCBSNFe(Item: TDetCollectionItem);
    procedure sCanceladaNFE;
    procedure sDenegadaNFE;
    procedure sDuplicidadeNFE;
    procedure sInutilizadaNFE;
    procedure sDenegadoNFE;

     procedure IntegraReforma(LNCM: string;
  LUF: string;
  LCidade: Integer;
  LValor: Currency;
  LData: TDateTime;
  LTipoOperacao: TTipoOperacao;
  LCFOP: string);
    procedure totalizarReforma(TotaisIS,totaisBCIBSCBS,totaisIBS ,totaisvCredPres,
  totaisCredPresCondSus , totaisDifUF, totaisDevTribUF, totaisIBSUF,
  totaisIBSMun, totaisDifMun, totaisDevTribMun,
  totaisCBSDif,  totaisCBSDevTrib, totaisCBS, totaisCBSCredPres,totaisCBSCredPresCondSus,
  totaisIBSMono,totaisCBSMono,totaisIBSMonoReten, totaisCBSMonoReten,totaisIBSMonoRet,
  totaisCBSMonoRet, totaisIBSEstCred, totaisCBSEstCred, totaisIBSCBSISNF: Currency; classtrib:string);


    {function EmitirNFeSimplificadaSemFR: Boolean;
    procedure AdicionarPagamentosAoXML(var NF: NotaFiscal);
    procedure CalcularTotaisViaSQL(const ANFeID: Integer);
    function SomaVTotTribDoXML(const NotaF: NotaFiscal): Double;
    procedure PreencherInfAdic(const NotaF: NotaFiscal; const ANFeID: Integer);
    procedure SalvarXMLIndependente(const ANFeID: Integer; const AEtiqueta: string);
    function PersistirNFeNoBanco(out ANFeID: Integer): Boolean;
    procedure AtualizaNFeMasterPosAutorizacao(const ANFeID: Integer);
    function ToCurr2(const V: Double): Currency;
    procedure SomarIBPTDosItens(const ANFeID: Integer;
      out vMun, vEst, vFed, vImp: Double); }
  public
    vPessoa: String;
    vInsereFPG, vFinalizou, vTerminalCaixa: Boolean;
    id_nfce: Integer;
    total_cashback_venda: double;
    // Validações Cartões com Bandeira
    xcAut, xCNPJ, dcAut, dCNPJ: string;
    bInformou_CPF: Boolean;
    bInformou_CNPJ: Boolean;
    BandeiraCartaoC, BandeiraCartaoD: Integer;

    function ObterCreditoDisponivel(CodigoCliente: Integer): Currency;
    procedure AplicarCreditoCliente(CodigoCliente: Integer; ValorUsado: currency);
    procedure RegistrarRecebimentoCliente(CodReceber, CodCliente: Integer; Valor: Double);
    function ValidarAntesDeGerarNFe_FP: Boolean;
    function ValidarEmitente_FP(Erros: TStrings): Boolean;
    function ValidarDestinatario_FP(Erros: TStrings): Boolean;
    procedure AbrirCadastroClienteFP;
    function SefazDisponivel(out AMotivo: string): Boolean;
  end;

var
  frmFechavenda: TfrmFechaVenda;
  Autorizador: String;

implementation

{$R *.dfm}

uses Udados, uVendaPagar, uVendaCheque, uVendaCartao, uContaDeposito,
  uDadosWeb, ufrmStatus, uSupervisor, uEstoque_FI_Insuficiente, frExibeMensagem,
  uTef, uDmNFe, udmImpressao, uDMSat, uDMEstoque, uPDV, uSelecaoPOS, uBandeiras,
  uInformarValor, uBuscaCliente, uMensagem, uNumeroWpp, pcnVFPe,
  uPrincipalPix, uController.PixInter, PixCDPIXPDV, TEFAutonomo, TefMultiPlus,
  uCadPessoa, uRotinasComuns, uHelperReformaTributaria,
  uRTCVersaoBase ;

function TfrmFechaVenda.SomenteNumeros(const Texto: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(Texto) do
  begin
    if Texto[i] in ['0'..'9'] then
      Result := Result + Texto[i];
  end;
end;

function TfrmFechaVenda.StrToPaginaCodigo(const AValor: String)
  : TACBrPosPaginaCodigo;
begin
  Result := TACBrPosPaginaCodigo
    (GetEnumValue(TypeInfo(TACBrPosPaginaCodigo), AValor));
end;

procedure TfrmFechaVenda.ConectarBanco;
var
  LCaminhoDb: string;
  LVersao: string;
  LMensagem: string;
begin
  { Base do motor de calculo: prioriza o executavel atual e mantem o caminho legado como fallback. }
  LCaminhoDb := IncludeTrailingPathDelimiter(ExtractFilePath(Application.ExeName)) + 'calculadora.db';
  if not FileExists(LCaminhoDb) then
    LCaminhoDb := 'C:\OBJETIVADSA\UNIQUE\calculadora\calculadora.db';

   if Assigned(FConnection) then
    Exit;

  FConnection := TFDConnection.Create(nil);
  try
    FConnection.LoginPrompt := False;
    FConnection.DriverName := 'SQLite';
    FConnection.Params.Database := LCaminhoDb;

    FConnection.Connected := True;

   // ShowMessage('SQLite conectado com FireDAC:' + sLineBreak + LCaminhoDb);
  except
    on E: Exception do
    begin
      FreeAndNil(FConnection);
      ShowMessage('Erro calculadora fiscal: ' + E.Message);
      raise;
    end;
  end;

  { Checagem bloqueante de versao da base de regras: sem V0066 ou superior
    o calculo tributario nao pode ser executado. }
  if not ValidarVersaoBase(FConnection, LVersao, LMensagem) then
  begin
    FreeAndNil(FConnection);
    raise EVersaoBaseInvalida.Create(LMensagem);
  end;

  Caption := Caption + ' [Base ' + LVersao + ']';
end;


procedure TfrmFechaVenda.CalculaCashBack(aVenda: Integer);
begin
  if (qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger)
  then
  begin
    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Clear;
    dados.qryConsulta.SQL.add('select sum(valor) as valor from(');
    dados.qryConsulta.SQL.add
      ('select coalesce(((vd.total * coalesce(pro.cashback,0))/100),0) as valor  from vendas_detalhe vd');
    dados.qryConsulta.SQL.add
      ('left join produto pro on pro.codigo=vd.id_produto');
    dados.qryConsulta.SQL.add('where');
    dados.qryConsulta.SQL.add('vd.fkvenda=:codigo and pro.cashback>0)');
    dados.qryConsulta.Params[0].AsInteger := aVenda;
    dados.qryConsulta.Open;

    if (dados.qryConsulta.Fields[0].AsFloat > 0) then
      InsereCashBack(qryVendaID_CLIENTE.AsInteger,
        dados.qryConsulta.Fields[0].AsFloat);

    total_cashback_venda := dados.qryConsulta.Fields[0].AsFloat;

    AtualizaSaldoCashback;
  end;
end;

procedure TfrmFechaVenda.CalculaRestante;
var
  vTotal: Extended;
  lTipoAjuste, lTipoValor: string;
  lValorFinal, lValorAjuste, lValorAcressimo, lValorDesconto, lValor: Currency;
begin

  if edtVlRestante.Value > 0 then
  begin
    if (not(qryVendasFPG.State in dsEditModes)) and (vInsereFPG) then
    begin
      qryVendasFPG.Edit;
      qryVendasFPGVALOR.Value := edtVlRestante.Value;
      qryVendasFPG.Post;
    end;
  end;


  lTipoAjuste := qryFPG.FieldByName('TIPO_AJUSTE').AsString;
  lValorAjuste := qryFPG.FieldByName('VALOR_AJUSTE').AsCurrency;
  lTipoValor := qryFPG.FieldByName('TIPO_VALOR').AsString;

  if not (AplicouDesconto) and (lTipoAjuste <> 'N') then
  begin

    if (lTipoValor = 'P') then
      lValorFinal := trunc(qryVendaTOTAL.AsFloat * (lValorAjuste/100)*100)/100
    else
      lValorFinal := lValorAjuste;

    qryVenda.Edit;

    lValorAcressimo := qryVendaACRESCIMO.AsFloat;
    lValorDesconto := qryVendaDESCONTO.AsFloat;

    if (lTipoAjuste = 'A') then
    begin
      lValorFinal := lValorFinal+qryVendaACRESCIMO.AsFloat;
      qryVendaTOTAL.AsFloat := qryVendaTOTAL.AsFloat + lValorFinal;
      qryVendaACRESCIMO.AsFloat := lValorFinal;
      lValor := qryVendasFPGVALOR.AsFloat+lValorFinal; //dados.qryExecute.ParamByName('VALOR').AsFloat+lValorFinal;

      {dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'update vendas_fpg set valor=:vvalor where vendas_master=:codigo and FEZ_TEF=''N''';
      dados.qryExecute.Params[0].Value := qryVenda.FieldByName('codigo').AsInteger;
      dados.qryExecute.Params[1].Value := lValor;
      dados.qryExecute.ExecSQL;}

      qryAux.Close;
      qryAux.SQL.Text := 'update vendas_fpg set valor=:vvalor where vendas_master=:codigo and FEZ_TEF=''N''';
      qryAux.Params[0].Value := qryVenda.FieldByName('codigo').AsInteger;
      qryAux.Params[1].Value := qryVendasFPGTTOTAL.Value+lValorFinal;
      qryAux.ExecSQL;
    end
    else
    if (lTipoAjuste = 'D') then
    begin
      lValorFinal := lValorFinal+qryVendaDESCONTO.AsFloat;
      qryVendaTOTAL.AsFloat := qryVendaTOTAL.AsFloat - lValorFinal;
      qryVendaDESCONTO.AsFloat := lValorFinal;
      lValor := qryVendasFPGVALOR.AsFloat-lValorFinal; //dados.qryExecute.ParamByName('VALOR').AsFloat-lValorFinal;

      {dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'update vendas_fpg set valor=:vvalor where vendas_master=:codigo and FEZ_TEF=''N''';
      dados.qryExecute.Params[0].Value := qryVenda.FieldByName('codigo').AsInteger;
      dados.qryExecute.Params[1].Value := lValor;
      dados.qryExecute.ExecSQL;}

      qryAux.Close;
      qryAux.SQL.Text := 'update vendas_fpg set valor=:vvalor where vendas_master=:codigo and FEZ_TEF=''N''';
      qryAux.Params[0].Value := qryVenda.FieldByName('codigo').AsInteger;
      qryAux.Params[1].Value := qryVendasFPGTTOTAL.Value-lValorFinal;
      qryAux.ExecSQL;
    end;
    qryVenda.Post;

    //lValorFinal := lValorFinal+lValorAcressimo;
    //lValorFinal := lValorFinal-lValorDesconto;

    AplicouDesconto := true;
  end;
  dados.Conexao.Commit;

  qryVendasFPG.Refresh;

  edtVlRestante.Value := 0.00;
  if qryVendasFPGTTOTAL.IsNull then
    edtVlRestante.Value := qryVendaTOTAL.AsFloat
  else
  begin
    if (((qryVendasFPGTTOTAL.Value+qryVendaACRESCIMO.AsFloat)-qryVendaDESCONTO.AsFloat)
        < (qryVendaTOTAL.AsFloat)) then
    begin
      edtVlRestante.Value := qryVendaTOTAL.AsFloat - qryVendasFPGTTOTAL.Value;
    end
    else if ((qryVendasFPGTTOTAL.Value < qryVendaTOTAL.AsFloat) and (lTipoAjuste = 'A'))
      or (((qryVendasFPGTTOTAL.Value+lValorFinal) < (qryVendaTOTAL.AsFloat)) and (lTipoAjuste = 'D'))
      or (((qryVendasFPGTTOTAL.Value-lValorAcressimo+lValorDesconto) = (qryVendaTOTAL.AsFloat+lValorFinal)) and (lTipoAjuste = 'D'))then
    begin
      qryVendasFPG.Next;
      qryVendasFPG.Edit;
      qryVendasFPGVALOR.AsFloat := lValor;
      qryVendasFPG.Post;
    end;
  end;
  Application.ProcessMessages;

end;

procedure TfrmFechaVenda.GerarCFe(const ASerie, ANumero: Integer);
var
  NumItem: Integer;
  vOK: Boolean;
  CodigoGTIN: String;
  MsgErroGTIN: String;
begin

  dados.qryNFCE_M.Close;
  dados.qryNFCE_M.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryNFCE_M.Open;

  dados.qryNFCE_D.Close;
  dados.qryNFCE_D.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
  dados.qryNFCE_D.Open;

  ImportaPedido; // passo 3: importa dados da venda

  dados.qryNFCE_D.Close;
  dados.qryNFCE_D.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
  dados.qryNFCE_D.Open;

  if dados.qryNFCE_D.IsEmpty then
  begin
    ShowMessage('Não Existe Produto Cadastrado Para Venda!' + #13 +
      'Vá na tela cadastro de produtos' + #13 +
      ' e marque a opção Permitir Venda');
    exit;
  end;

  // Verifica atualiza cadastro de produtos
  ProgressBar1.Position := 50;
  Application.ProcessMessages;

  try

    dmSat.ACBrSAT1.InicializaCFe;

    // Montando uma Venda //
    with dmSat.ACBrSAT1.CFe do
    begin
      ide.numeroCaixa := dados.idCaixa;

      // dados do cliente
      if (qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger) then
      begin
        dados.qryConsulta.Close;
        dados.qryConsulta.SQL.Text := 'SELECT * FROM PESSOA WHERE CODIGO=:ID';
        dados.qryConsulta.Params[0].Value := dados.qryNFCE_MID_CLIENTE.Value;
        dados.qryConsulta.Open;

        Dest.CNPJCPF := SomenteNumeros(dados.qryNFCE_MCPF_NOTA.AsString);
        Dest.xNome := dados.qryConsulta.FieldByName('RAZAO').AsString;
      end
      else
      begin
        if length(TiraPontos(qryVendaCPF_NOTA.Value)) >= 9 then
          Dest.CNPJCPF := SomenteNumeros(qryVendaCPF_NOTA.AsString)
        else
          Dest.CNPJCPF := '';
          Dest.xNome := 'CONSUMIDOR FINAL';
      end;

      // endereço de entrega
      Entrega.xLgr    := '';
      Entrega.nro     := '';
      Entrega.xCpl    := '';
      Entrega.xBairro := '';
      Entrega.xMun    := '';
      Entrega.UF      := '';

      // itens da venda
      NumItem := 0;

      dados.qryNFCE_D.First;
      while not dados.qryNFCE_D.Eof do
      begin
        NumItem := NumItem + 1;

        with Det.add do
        begin
          CodigoGTIN := Trim(OnlyNumber(dados.QRYNFCE_DCOD_BARRA.AsString));
          if CodigoGTIN <> '' then
          begin
            MsgErroGTIN := Trim(ACBrValidador.ValidarGTIN(CodigoGTIN));
            if MsgErroGTIN <> '' then
              raise EDatabaseError.Create('GTIN inválido: ' + MsgErroGTIN);
          end
          else
            CodigoGTIN := '';

          nItem := NumItem;
          Prod.cProd := dados.qryNFCE_DID_PRODUTO.AsString;
          Prod.cEAN := CodigoGTIN;
          Prod.xProd := dados.qryNFCE_DDESCRICAO.AsString;
          Prod.NCM := dados.qryNFCE_DNCM.AsString;
          Prod.CFOP := dados.qryNFCE_DCFOP.AsString;
          Prod.uCom := dados.QRYNFCE_DUNIDADE.AsString;
          Prod.indRegra := irTruncamento;
          Prod.qCom := dados.QRYNFCE_DQTD.AsFloat;
          Prod.vUnCom := dados.QRYNFCE_DPRECO.AsFloat;
          Prod.vDesc := dados.QRYNFCE_DVDESCONTO.AsFloat;
          Prod.vOutro := dados.qryNFCE_DOUTROS.AsFloat;
          Prod.CEST := '';

          // observações do produto
          infAdProd := '';

          // ICMS ********************************************************
          if vOK then
          begin
            Imposto.ICMS.orig :=
              StrToOrig(copy(dados.QRYNFCE_DCST.Value, 1, 1));
          end else
          begin
            raise Exception.CreateFmt
              ('Código origem "%d" inválida para o item "%s - %s"',
              [copy(dados.QRYNFCE_DCST.Value, 1, 1),
              dados.qryNFCE_DID_PRODUTO.AsString,
              dados.qryNFCE_DDESCRICAO.AsString]);
          end;

          if dmSat.ACBrSAT1.Config.emit_cRegTrib = RTRegimeNormal then
          begin
            if vOK then
            begin
              Imposto.ICMS.CST :=
                StrToCSTICMS(copy(dados.QRYNFCE_DCST.AsString, 2, 2));
            end else
            begin
              raise Exception.CreateFmt
                ('Código do CST "%s" inválido para o item "%s - %s"',
                [copy(dados.QRYNFCE_DCST.AsString, 2, 2),
                dados.qryNFCE_DID_PRODUTO.AsString,
                dados.qryNFCE_DDESCRICAO.AsString]);
            end;

            Imposto.ICMS.pICMS := dados.QRYNFCE_DALIQ_ICMS.AsFloat;
          end else
          begin
            if vOK then
            begin
              Imposto.ICMS.CSOSN := StrToCSOSNIcms(dados.QRYNFCE_DCSOSN.AsString);
            end else
            begin
              raise Exception.CreateFmt
                ('Código do VSOSN "%s" inválido para o item "%s - %s"',
                [dados.QRYNFCE_DCSOSN.AsString,
                dados.qryNFCE_DID_PRODUTO.AsString,
                dados.qryNFCE_DDESCRICAO.AsString]);
            end;
          end;

          // PIS *********************************************************
          with Imposto.PIS do
          begin
            if (Imposto.ICMS.CSOSN = csosn500) or
              (dmSat.ACBrSAT1.Config.emit_cRegTrib = RTSimplesNacional) then
            begin
              CST := pis49
            end else
            begin
              if vOK then
                CST := StrToCSTPIS(dados.QRYNFCE_DCST_PIS.AsString);
            end;

            if not vOK then
            begin
              raise Exception.CreateFmt
                ('Código CST do Pis "%d" inválido para o item "%s - %s"',
                [dados.QRYNFCE_DCST_PIS.AsString,
                dados.qryNFCE_DID_PRODUTO.AsString,
                dados.qryNFCE_DDESCRICAO.AsString]);
            end;

            if dados.QRYNFCE_DALIQ_PIS_ICMS.AsFloat > 0 then
            begin
              vBC := dados.QRYNFCE_DBASE_PIS_ICMS.AsFloat;
              pPIS := dados.QRYNFCE_DALIQ_PIS_ICMS.AsFloat / 100;

              qBCProd := 0;
              vAliqProd := 0;
            end
            else
            begin
              vBC := 0;
              pPIS := 0;
              qBCProd := 0;
              vAliqProd := 0;
            end;
          end;

          // COFINS ******************************************************
          with Imposto.COFINS do
          begin
            if (Imposto.ICMS.CSOSN = csosn500) or
              (dmSat.ACBrSAT1.Config.emit_cRegTrib = RTSimplesNacional) then
            begin
              CST := cof49
            end else
            begin
              if vOK then
                CST := StrToCSTCOFINS(dados.QRYNFCE_DCST_COFINS.AsString);
            end;

            if not vOK then
            begin
              raise Exception.CreateFmt
                ('Código CST do Cofins "%d" inválido para o item "%s - %s"',
                [dados.QRYNFCE_DCST_COFINS.AsString,
                dados.qryNFCE_DID_PRODUTO.AsString,
                dados.qryNFCE_DDESCRICAO.AsString]);
            end;

            if dados.QRYNFCE_DALIQ_COFINS_ICMS.AsFloat > 0 then
            begin
              vBC := dados.QRYNFCE_DBASE_COFINS_ICMS.AsFloat;
              pCOFINS := dados.QRYNFCE_DALIQ_COFINS_ICMS.AsFloat / 100;

              qBCProd := 0;
              vAliqProd := 0;
            end
            else
            begin
              vBC := 0;
              pCOFINS := 0;
              qBCProd := 0;
              vAliqProd := 0;
            end;
          end;

          // imposto aproximado
          Imposto.vItem12741 := dados.QRYNFCE_DTRIB_FED.AsFloat +
            dados.QRYNFCE_DTRIB_EST.AsFloat + dados.QRYNFCE_DTRIB_MUN.AsFloat;
        end;

        dados.qryNFCE_D.Next;
      end;

      Total.DescAcrEntr.vDescSubtot := dados.qryNFCE_MDESCONTO.AsFloat;

      Total.vCFeLei12741 := dados.qryNFCE_MTRIB_FED.AsFloat +
        dados.qryNFCE_MTRIB_EST.AsFloat + dados.qryNFCE_MTRIB_MUN.AsFloat;

      if dados.qryNFCE_MTOTAL.Value = qryVendaTOTAL.AsFloat then
      begin
        qryVendasFPG.First;
        while not qryVendasFPG.Eof do
        begin
          if qryVendasFPGVALOR.Value > 0 then
          begin
            if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'D' then
            begin
              with Pagto.add do
              begin
                cMP := mpDinheiro;
                vMP := qryVendaDINHEIRO.AsFloat;
              end;
            end;
          end;

          if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'Q' then
          begin
            if qryVendasFPGVALOR.Value > 0 then
            begin
              with Pagto.add do
              begin
                cMP := mpCheque;
                vMP := qryVendasFPGVALOR.AsFloat;
              end;
            end;
          end;

          if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'T' then
          begin
            if qryVendasFPGVALOR.Value > 0 then
            begin
              with Pagto.add do
              begin
                cMP := mpOutros;
                vMP := qryVendasFPGVALOR.AsFloat;
              end;
            end;
          end;

          if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'C' then
          begin
            if qryVendasFPGVALOR.Value > 0 then
            begin
              with Pagto.add do
              begin
                cAdmC := 999;
                cMP := mpCartaodeCredito;
                vMP := qryVendasFPGVALOR.AsFloat;

              end;
            end;
          end;

          if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'E' then
          begin
            if qryVendasFPGVALOR.Value > 0 then
            begin
              with Pagto.add do
              begin
                cAdmC := 999;
                cMP := mpCartaodeDebito;
                vMP := qryVendasFPGVALOR.AsFloat;
              end;
            end;
          end;
          if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'F' then
          begin
            if qryVendasFPGVALOR.Value > 0 then
            begin
              with Pagto.add do
              begin
                cMP := mpCreditoLoja;
                vMP := qryVendasFPGVALOR.AsFloat;
              end;
            end;
          end;
          if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'N' then
          begin
            if qryVendasFPGVALOR.Value > 0 then
            begin
              with Pagto.add do
              begin
                cMP := mpCreditoLoja;
                vMP := qryVendasFPGVALOR.AsFloat;
              end;
            end;
          end;
          if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'X' then
          begin
            if qryVendasFPGVALOR.Value > 0 then
            begin
              with Pagto.add do
              begin
                cMP := mpCreditoLoja;
                vMP := qryVendasFPGVALOR.AsFloat;
              end;
            end;
          end;

          if qryVendasFPGVALOR.Value > 0 then
          begin
            if UpperCase(qryVendasFPGVIRTUAL_TIPO.Value) = 'U' then
            begin
              with Pagto.add do
              begin
                cMP := mpPagamentoInstantaneo;
                vMP := qryVendasFPGVALOR.AsFloat;


              end;
            end;
          end;

          qryVendasFPG.Next;
        end;
      end
      else
      begin
        with Pagto.add do
        begin
          cMP := mpDinheiro;
          vMP := dados.qryNFCE_MTOTAL.AsFloat;
        end;
      end;

    end;
  except
    on e: Exception do
      raise Exception.Create(e.Message);
  end;
end;
  {
function TfrmFechaVenda.EmitirNFeSimplificadaSemFR: Boolean;
var
  NF: NotaFiscal;
  I, NFeID, CFOPNum: Integer;
  vQtd, vUnit, vTotal, vDesc: Currency;
  vTotTribAll: Double;
  UFCliente, UFEmpresa: string;
  ForaEstado: Boolean;
  OwnTx: Boolean;
  function OnlyNumbers(const S: string): string;
  var ch: Char;
  begin
    Result := '';
    for ch in S do
      if ch in ['0'..'9'] then Result := Result + ch;
  end;

  function BuscarNumeroDaNFe(const AId: Integer): Integer;
  var Q: TFDQuery;
  begin
        Result := Dados.Numerador('NFE_MASTER', 'NUMERO',
    'N', '', '');
  end;

  // retorna 0 se o campo não existir ou estiver nulo
  function GetF(const DS: TDataSet; const AField: string): Double;
  var F: TField;
  begin
    F := DS.FindField(AField);
    if (F <> nil) and (not F.IsNull) then
      Result := F.AsFloat
    else
      Result := 0;
  end;

  procedure PreencherTotaisDoXML(const ANFeID: Integer);
  var
    bmk: TBookmark;
    sumProd, sumFrete, sumSeg, sumDesc, sumOutros,
    sumIPI, sumICMS, sumBCICMS, sumBCST, sumST, sumFCPST,
    sumPIS, sumCOF, sumDeson, sumTMUN, sumTEST, sumTFED, sumTIMP,
    sumFCPUFD, sumICMSUFD, sumICMSUFR, vNFCalc: Double;
    Q: TFDQuery;
  begin
    sumProd := 0; sumFrete := 0; sumSeg := 0; sumDesc := 0; sumOutros := 0;
    sumIPI := 0; sumICMS := 0; sumBCICMS := 0; sumBCST := 0; sumST := 0; sumFCPST := 0;
    sumPIS := 0; sumCOF := 0; sumDeson := 0; sumTMUN := 0; sumTEST := 0; sumTFED := 0; sumTIMP := 0;
    sumFCPUFD := 0; sumICMSUFD := 0; sumICMSUFR := 0;

    bmk := qryItem.GetBookmark;
    qryItem.DisableControls;
    try
      qryItem.First;
      while not qryItem.Eof do
      begin
        if qryItem.FindField('TOTAL') <> nil then
          sumProd := sumProd + GetF(qryItem, 'TOTAL')
        else
          sumProd := sumProd + (GetF(qryItem,'QTD') * GetF(qryItem,'PRECO'));

        sumFrete  := sumFrete  + GetF(qryItem, 'FRETE');
        sumSeg    := sumSeg    + GetF(qryItem, 'SEGURO');
        sumOutros := sumOutros + GetF(qryItem, 'ACRESCIMO');
        sumDesc   := sumDesc   + GetF(qryItem, 'VDESCONTO');

        sumBCICMS := sumBCICMS + GetF(qryItem, 'BASE_ICMS');
        sumICMS   := sumICMS   + GetF(qryItem, 'VALOR_ICMS');

        sumBCST   := sumBCST   + GetF(qryItem, 'BASE_ICMS_ST');
        sumST     := sumST     + GetF(qryItem, 'VALOR_ICMS_ST');
        sumFCPST  := sumFCPST  + GetF(qryItem, 'VALOR_FCP_ST');

        sumIPI    := sumIPI    + GetF(qryItem, 'VALOR_IPI');
        sumPIS    := sumPIS    + GetF(qryItem, 'VALOR_PIS_ICMS');
        sumCOF    := sumCOF    + GetF(qryItem, 'VALOR_COFINS_ICMS');

        sumDeson  := sumDeson  + GetF(qryItem, 'VICMSDESON');

        // Partilha DIFAL
        sumFCPUFD := sumFCPUFD + GetF(qryItem, 'VFCPUFDEST');
        sumICMSUFD:= sumICMSUFD+ GetF(qryItem, 'VICMSUFDEST');
        sumICMSUFR:= sumICMSUFR+ GetF(qryItem, 'VICMSUFREMET');

        qryItem.Next;
      end;
    finally
      if qryItem.BookmarkValid(bmk) then qryItem.GotoBookmark(bmk);
      qryItem.FreeBookmark(bmk);
      qryItem.EnableControls;
    end;

    // >>> SOMA IBPT a partir da NFE_DETALHE (onde os TRIB_* foram gravados)
    Q := TFDQuery.Create(nil);
    try
      Q.Connection := Dados.Conexao;
      Q.SQL.Text :=
        'select '+
        ' coalesce(sum(trib_mun),0) mun, '+
        ' coalesce(sum(trib_est),0) est, '+
        ' coalesce(sum(trib_fed),0) fed, '+
        ' coalesce(sum(trib_imp),0) imp '+
        'from nfe_detalhe where fknfe = :id';
      Q.ParamByName('id').AsInteger := ANFeID;
      Q.Open;
      sumTMUN := Q.FieldByName('mun').AsFloat;
      sumTEST := Q.FieldByName('est').AsFloat;
      sumTFED := Q.FieldByName('fed').AsFloat;
      sumTIMP := Q.FieldByName('imp').AsFloat;
    finally
      Q.Free;
    end;

    // vNF seguindo sua regra atual
    vNFCalc := (sumProd + sumIPI + sumFrete + sumOutros + sumSeg + sumST + sumFCPST)
               - sumDesc - sumDeson;

    with NF.NFe.Total.ICMSTot do
    begin
      vBC        := SimpleRoundTo(sumBCICMS, -2);
      vICMS      := SimpleRoundTo(sumICMS,   -2);
      vBCST      := SimpleRoundTo(sumBCST,   -2);
      vST        := SimpleRoundTo(sumST,     -2);
      vProd      := SimpleRoundTo(sumProd,   -2);
      vFCPST     := SimpleRoundTo(sumFCPST,  -2);
      vFrete     := SimpleRoundTo(sumFrete,  -2);
      vSeg       := SimpleRoundTo(sumSeg,    -2);
      vDesc      := SimpleRoundTo(sumDesc,   -2);
      vICMSDeson := SimpleRoundTo(sumDeson,  -2);
      vII        := 0;
      vIPI       := SimpleRoundTo(sumIPI,    -2);
      vPIS       := SimpleRoundTo(sumPIS,    -2);
      vCOFINS    := SimpleRoundTo(sumCOF,    -2);
      vOutro     := SimpleRoundTo(sumOutros, -2);
      vNF        := SimpleRoundTo(vNFCalc,   -2);

      // >>> aqui é o que alimenta o DANFE:
      vTotTrib := SimpleRoundTo(sumTMUN + sumTEST + sumTFED + sumTIMP, -2);

      if sumFCPUFD > 0 then
      begin
        vFCPUFDest  := SimpleRoundTo(sumFCPUFD, -2);
        vICMSUFDest := SimpleRoundTo(sumICMSUFD, -2);
        vICMSUFRemet:= SimpleRoundTo(sumICMSUFR, -2);
      end;
    end;
  end;
  procedure ExcluirNFeDoBanco(const ANFeID: Integer);
  begin
    with Dados.qryExecute do
    begin
      Close;
      SQL.Text :=
        'execute block (pid integer = :pid) as '+
        'begin '+
        '  delete from NFE_FATURA     where FKNFE = :pid; '+
        '  delete from NFE_REFERENCIA where FK_NFE = :pid; '+
        '  delete from NFE_DETALHE    where FKNFE = :pid; '+
        '  delete from NFE_MASTER     where CODIGO = :pid; '+
        'end';
      ParamByName('pid').AsInteger := ANFeID;
      ExecSQL;
    end;
  end;
begin
  Result := False;
  OwnTx := not Dados.Conexao.InTransaction;
  if OwnTx then
    Dados.Conexao.StartTransaction;
  // força a UF do WS
  ACBrNFe1.Configuracoes.WebServices.UF := Dados.qryEmpresaUF.AsString;
  ACBrNFe1.WebServices.Enviar.Sincrono := True;
  ACBrNFe1.NotasFiscais.Clear;
  NF := ACBrNFe1.NotasFiscais.Add;
  // >>> garantir UF cliente x empresa ANTES de usar em IDE/itens
  Dados.qryClientes.Close;
  Dados.qryClientes.Params[0].Value := qryVendaID_CLIENTE.Value;
  Dados.qryClientes.Open;

  UFCliente := UpperCase(Trim(Dados.qryClientes.FieldByName('UF').AsString));
  UFEmpresa := UpperCase(Trim(Dados.qryEmpresa.FieldByName('UF').AsString));
  ForaEstado := (UFCliente <> '') and (UFEmpresa <> '') and (UFCliente <> UFEmpresa);
  // IDE
  with NF.NFe.ide do
  begin
    cUF      := StrToIntDef(Dados.qryEmpresa.FieldByName('ID_UF').AsString, 35);
    cMunFG   := Dados.qryEmpresaID_CIDADE.Value;
    natOp    := 'VENDA';
    modelo   := 55;
    serie    := Dados.qryEmpresa.FieldByName('NFE_SERIE').AsInteger;
    nNF      := 0; // será ajustado após persistir
    dEmi     := Date;
    dSaiEnt  := Date;
    hSaiEnt  := Now;
    tpNF     := tnSaida;
    idDest   := doInterna;            // << manter INTERNA
    finNFe   := fnNormal;
    indFinal := cfConsumidorFinal;    // << manter CONSUMIDOR FINAL
    indPres  := pcPresencial;
    tpAmb    := ACBrNFe1.Configuracoes.WebServices.Ambiente;
    tpImp    := tiSimplificado;
    procEmi  := peAplicativoContribuinte;
    verProc  := 'Gerencial Sistemas';
  end;

  // Emitente
  with NF.NFe.Emit do
  begin
    CNPJCPF  := OnlyNumbers(Dados.qryEmpresa.FieldByName('CNPJ').AsString);
    xNome    := Dados.qryEmpresa.FieldByName('RAZAO').AsString;
    xFant    := Dados.qryEmpresa.FieldByName('FANTASIA').AsString;
    IE       := OnlyNumbers(Dados.qryEmpresa.FieldByName('IE').AsString);

    if Dados.qryEmpresa.FieldByName('CRT').AsInteger = 1
      then CRT := crtSimplesNacional
      else CRT := crtRegimeNormal;

    with enderEmit do
    begin
      xLgr    := Dados.qryEmpresa.FieldByName('ENDERECO').AsString;
      nro     := Dados.qryEmpresa.FieldByName('NUMERO').AsString;
      xBairro := Dados.qryEmpresa.FieldByName('BAIRRO').AsString;
      cMun    := StrToIntDef(Dados.qryEmpresa.FieldByName('ID_CIDADE').AsString, 0);
      xMun    := Dados.qryEmpresa.FieldByName('CIDADE').AsString;
      UF      := Dados.qryEmpresa.FieldByName('UF').AsString;
      CEP     := StrToInt(TiraPontos(Dados.qryEmpresaCEP.AsString));
      fone    := OnlyNumbers(Dados.qryEmpresa.FieldByName('FONE').AsString);
    end;
  end;

  // Destinatário (AJUSTE APENAS DO indIEDest)
  with NF.NFe.dest do
  begin
    Dados.qryClientes.Close;
    Dados.qryClientes.Params[0].Value := qryVendaID_CLIENTE.Value;
    Dados.qryClientes.Open;

    // CNPJ ou CPF (pega o que existir)
    CNPJCPF := OnlyNumbers(Dados.qryClientes.FieldByName('CNPJ').AsString);
    if CNPJCPF = '' then
      CNPJCPF := OnlyNumbers(Dados.qryClientes.FieldByName('CPF').AsString);

    xNome := Dados.qryClientes.FieldByName('RAZAO').AsString;

    // Busca ISENTO/IE do cadastro
    Dados.qryconsulta.Close;
    Dados.qryconsulta.SQL.Text := 'select ISENTO, IE from pessoa where codigo=:cod';
    Dados.qryconsulta.Params[0].Value := qryVendaID_CLIENTE.Value;
    Dados.qryconsulta.Open;

    // Normalizações
    var Doc    := CNPJCPF;
    var EhPF   := Length(Doc) = 11;
    var EhPJ   := Length(Doc) = 14;
    var IE_txt := Trim(Dados.qryconsulta.FieldByName('IE').AsString);
    var IsentoCod: Integer;

    if Dados.qryconsulta.FieldByName('ISENTO').IsNull then
      IsentoCod := 2 // default = NÃO contribuinte
    else
      IsentoCod := Dados.qryconsulta.FieldByName('ISENTO').AsInteger;

    // --------- AJUSTE pedidо: definir indIEDest somente pelo campo ISENTO ----------
    // Mapas: 0=Contribuinte, 1=Isento, 2=Não contribuinte
    indIEDest := inNaoContribuinte;
    IE        := '';

    if EhPF then
    begin
      // Pessoa física sempre não contribuinte
      indIEDest := inNaoContribuinte;
      IE        := '';
    end
    else if EhPJ then
    begin
      case IsentoCod of
        0: begin
             indIEDest := inContribuinte;
             IE        := TiraPontos(IE_txt); // envia IE se houver; se vazio, SEFAZ pode exigir
           end;
        1: begin
             indIEDest := inIsento;
             IE        := '';
           end;
      else
             indIEDest := inNaoContribuinte;
             IE        := '';
      end;
    end;

    with enderDest do
    begin
      xLgr    := Dados.qryClientes.FieldByName('ENDERECO').AsString;
      nro     := Dados.qryClientes.FieldByName('NUMERO').AsString;
      xBairro := Dados.qryClientes.FieldByName('BAIRRO').AsString;
      cMun    := StrToIntDef(Dados.qryClientes.FieldByName('CODMUN').AsString, 0);
      xMun    := Dados.qryClientes.FieldByName('MUNICIPIO').AsString;
      UF      := Dados.qryClientes.FieldByName('UF').AsString;
      CEP     := StrToInt(TiraPontos(Dados.qryClientes.FieldByName('CEP').AsString));
      fone    := OnlyNumbers(Dados.qryClientes.FieldByName('FONE1').AsString);
    end;
  end;

  // Itens
  qryItem.DisableControls;
  try
    qryItem.First;
    I := 0;
    while not qryItem.Eof do
    begin
      Inc(I);
      with NF.NFe.det.Add do
      begin
        Prod.nItem := I;

        vQtd   := ToCurr2(qryItemQTD.AsFloat);
        vUnit  := ToCurr2(qryItemPRECO.AsFloat);
        vTotal := ToCurr2(vQtd * vUnit);
        vDesc  := ToCurr2(qryItemVDESCONTO.AsFloat);

        qryProduto.Close;
        qryProduto.Params[0].Value := qryItemID_PRODUTO.Value;
        qryProduto.Open;

        with Prod do
        begin
          cProd   := qryProdutoCODIGO.AsString;
          xProd   := qryProdutoDESCRICAO.AsString;
          NCM     := qryProdutoNCM.AsString;
          CFOP    := Trim(qryProdutoCFOP.AsString);
          uCom    := qryProdutoUNIDADE.AsString;
          qCom    := vQtd;
          vUnCom  := vUnit;
          vProd   := vTotal;
          vDesc   := vDesc;

          cEAN := 'SEM GTIN';
          if Dados.qryEmpresaINFORMAR_GTIN.Value = 'S' then
          begin
            if (Dados.QRYNFCE_DCOD_BARRA.Value <> 'SEM GTIN') and
               (Dados.QRYNFCE_DCOD_BARRA.Value <> '777') and
               (Trim(Dados.QRYNFCE_DCOD_BARRA.Value) <> '') then
              cEAN := FormatFloat('0000000000000',
                       StrToFloatDef(Dados.QRYNFCE_DCOD_BARRA.Value, 0));
          end;

          cEANTrib := cEAN;
          uTrib    := uCom; qTrib := qCom; vUnTrib := vUnCom;
          indTot   := TpcnIndicadorTotal.itSomaTotalNFe;
        end;

        Prod.CEST := qryProdutoCEST.Value;

        // Origem + CSOSN ou ICMS normal
        Dados.qryConsulta.Close;
        Dados.qryConsulta.SQL.Text :=
          'SELECT COD_BENEFICIO, ORIGEM, MOTIVO_DESONERACAO FROM PRODUTO WHERE CODIGO=:ID';
        Dados.qryConsulta.Params[0].Value := qryItemID_PRODUTO.Value;
        Dados.qryConsulta.Open;

        Prod.cBenef := Dados.qryConsulta.FieldByName('COD_BENEFICIO').AsString;

        if Dados.qryEmpresaCRT.AsInteger = 1 then
        begin
          with Imposto.ICMS do
          begin
            case Dados.qryConsulta.FieldByName('ORIGEM').AsInteger of
              0: orig := oeNacional;
              1: orig := oeEstrangeiraImportacaoDireta;
              2: orig := oeEstrangeiraAdquiridaBrasil;
              3: orig := oeNacionalConteudoImportacaoSuperior40;
              4: orig := oeNacionalProcessosBasicos;
              5: orig := oeNacionalConteudoImportacaoInferiorIgual40;
              6: orig := oeEstrangeiraImportacaoDiretaSemSimilar;
              7: orig := oeNacionalConteudoImportacaoSuperior70;
            else orig := oeNacional;
            end;

            case qryProdutoCSOSN.AsInteger of
              101: CSOSN := csosn101;
              102: CSOSN := csosn102;
              103: CSOSN := csosn103;
              201: CSOSN := csosn201;
              202: CSOSN := csosn202;
              203: CSOSN := csosn203;
              300: CSOSN := csosn300;
              400: CSOSN := csosn400;
              500: CSOSN := csosn500;
              900: CSOSN := csosn900;
            else
              CSOSN := csosn102; // fallback
            end;
          end;
        end
        else
        begin
          with Imposto.ICMS do
          begin
            case Dados.qryConsulta.FieldByName('ORIGEM').AsInteger of
              0: orig := oeNacional;
              1: orig := oeEstrangeiraImportacaoDireta;
              2: orig := oeEstrangeiraAdquiridaBrasil;
              3: orig := oeNacionalConteudoImportacaoSuperior40;
              4: orig := oeNacionalProcessosBasicos;
              5: orig := oeNacionalConteudoImportacaoInferiorIgual40;
              6: orig := oeEstrangeiraImportacaoDiretaSemSimilar;
              7: orig := oeNacionalConteudoImportacaoSuperior70;
            else orig := oeNacional;
            end;

            case StrToIntDef(OnlyNumbers(qryProduto.FieldByName('CSTICMS').AsString), -1) of
              000: CST := cst00;
              010: CST := cst10;
              020: CST := cst20;
              030: CST := cst30;
              040: CST := cst40;
              041: CST := cst41;
              050: CST := cst50;
              051: CST := cst51;
              060: CST := cst60;
              070: CST := cst70;
              090: CST := cst90;
            else
              CST := cst00; // fallback seguro
            end;

            modBC := dbiValorOperacao;
            vBC   := 0; pICMS := 0; vICMS := 0;

            if qryProdutoALIQ_ICM.Value > 0 then
            begin
              vBC   := vTotal;
              pICMS := qryProdutoALIQ_ICM.AsFloat;
              vICMS := SimpleRoundTo((pICMS * vBC)/100, -2);
            end;
          end;
        end;

        // IPI / PIS / COFINS básicos
        with Imposto.IPI do begin CST := ipi49; vBC := 0; pIPI := 0; vIPI := 0; end;
        with Imposto.PIS do begin CST := pis99; vBC := 0; pPIS := 0; vPIS := 0; end;
        with Imposto.COFINS do begin CST := cof99; vBC := 0; pCOFINS := 0; vCOFINS := 0; end;

        // IBPT
        qryIBPT.Close;
        qryIBPT.Params[0].Value := qryProdutoNCM.Value;
        qryIBPT.Open;
        if qryIBPT.IsEmpty then
        begin
          ShowMessage('NCM do produto ' + qryProdutoCODIGO.AsString + '-' +
                      qryProdutoDESCRICAO.AsString + sLineBreak +
                      'Não foi encontrado!');
          Exit;
        end;

        Imposto.vTotTrib :=
          SimpleRoundTo((qryIBPTMUNICIPAL.AsFloat * vTotal)/100, -2) +
          SimpleRoundTo((qryIBPTESTADUAL.AsFloat  * vTotal)/100, -2) +
          SimpleRoundTo((qryIBPTNACIONALFEDERAL.AsFloat   * vTotal)/100, -2) +
          SimpleRoundTo((qryIBPTIMPORTADOSFEDERAL.AsFloat* vTotal)/100, -2);

        infAdProd := '';
      end;

      qryItem.Next;
    end;
  finally
    qryItem.EnableControls;
  end;

  // Pagamento (mínimo)
  AdicionarPagamentosAoXML(NF);
  // >>> Transporte / Frete e Volumes (solicitado)
  // TIPO_FRETE = 5 no XML
  NF.NFe.Transp.modFrete := TpcnModalidadeFrete(5);

  // QVOL = quantidade de itens (mesmo valor gravado no MASTER)
  if not qryItem.Active then qryItem.Open;
  with NF.NFe.Transp.Vol.Add do
  begin
    qVol  := qryItem.RecordCount;   // solicitado
    esp   := 'Volumes';
    marca := 'MARCA';               // opcional
    // nVol  := '';                 // se quiser numerar
    // pesoL/pesoB podem ficar zero se não usar
  end;

  CalcularTotaisViaSQL(NFeID);
  vTotTribAll := SimpleRoundTo(SomaVTotTribDoXML(NF), -2);
  NF.NFe.Total.ICMSTot.vTotTrib := vTotTribAll;
  PreencherInfAdic(NF, NFeID);

  //if Dados.qryConfigUF.Value = 'BA' then
  if Dados.qryParametro.FieldByName('UF').AsString = 'BA' then
  begin
    with NF.NFe.autXML.Add do
      CNPJCPF := '13937073000156';
  end;

  // Persiste master/detalhe e obtém NUMERO da NF
  if not PersistirNFeNoBanco(NFeID) then
    raise Exception.Create('Falha ao persistir NFe no banco.');
  NF.NFe.ide.nNF := Dados.Numerador('NFE_MASTER', 'NUMERO', 'N', '', '');
    CalcularTotaisViaSQL(NFeID);
  PreencherTotaisDoXML(NFeID);
  if Dados.qryEmpresaRESPONSAVEL_TECNICO.Value = 'S' then
  begin
    Dados.qryParametro.Close;
    Dados.qryParametro.Open;
    NF.NFe.infRespTec.CNPJ     := TiraPontos(Dados.qryParametroCNPJ.Value);
    NF.NFe.infRespTec.xContato := Dados.qryParametroCONTATO.Value;
    NF.NFe.infRespTec.email    := Dados.qryParametroEMAIL_SUPORTE.Value;
    NF.NFe.infRespTec.fone     := TiraPontos(Dados.qryParametroFONE1.Value);
    NF.NFe.infRespTec.hashCSRT := '';
  end;
  vTotTribAll := SimpleRoundTo(SomaVTotTribDoXML(NF), -2);
  NF.NFe.Total.ICMSTot.vTotTrib := vTotTribAll;
  PreencherInfAdic(NF, NFeID);
  // Assina e salva XML SEMPRE
  ACBrNFe1.NotasFiscais.Assinar;

  // Envia (salva em caso de erro)
  try
    ACBrNFe1.Enviar(NFeID, False, True);
  except
    on E: Exception do
    begin
      SalvarXMLIndependente(NFeID, 'ERRO_ENVIO');
      ExcluirNFeDoBanco(NFeID);
      raise;
    end;
  end;

  ACBrNFe1.Consultar;
  if not (ACBrNFe1.WebServices.Consulta.cStat in [100, 150]) then
  begin
    SalvarXMLIndependente(NFeID, 'NAO_AUTORIZADA');
    ExcluirNFeDoBanco(NFeID);
    raise Exception.CreateFmt('SEFAZ não autorizou: %d - %s',
      [ACBrNFe1.WebServices.Retorno.cStat, ACBrNFe1.WebServices.Retorno.xMotivo]);
  end
  else
  begin
    AtualizaNFeMasterPosAutorizacao(NFeID);

    ACBrNFe1.DANFE := ACBrNFeDANFeRL2;
    if not Dados.qryParametro.FieldByName('LOGOMARCA').IsNull then
      ACBrNFe1.DANFE.Logo := Dados.qryParametro.FieldByName('LOGOMARCA').Value;

    ACBrNFeDANFeRL2.Sistema := Dados.qryParametroEMPRESA.Value + ' | ' +
                               Dados.qryParametroFONE1.Value + ' ' + Dados.qryParametroFONE2.Value;
    ACBrNFeDANFeRL2.Site    := Dados.qryParametroSITE.Value;

    if FPreviewJaMostrado then
      Exit(True); // já imprimiu; evita duplicidade

    ACBrNFe1.NotasFiscais.Imprimir;
    ACBrNFe1.NotasFiscais.ImprimirPDF;

    FPreviewJaMostrado := True;

    Result := True;
  end;
end;
 }
procedure TfrmFechaVenda.EnviarCFe(const ASerie, ANumero: Integer);
var
  TempPath: string;
begin

  try
      if dados.qryVendasParametros.FieldByName('CFE_VERSAO').AsString <> '0.07' then
      begin
     //  DMSat.ACBrSAT1.ConsultarUltimaSessaoFiscal;
      end;

    dmSat.ACBrSAT1.EnviarDadosVenda;
  except
    on e: Exception do
    begin
      raise Exception.CreateFmt
        ('Ocorreu o seguinte erro ao tentar enviar o CF-e:' + sLineBreak +
        e.Message + sLineBreak + sLineBreak + '%d - %s',
        [dmSat.ACBrSAT1.Resposta.codigoDeErro,
        dmSat.ACBrSAT1.Resposta.mensagemRetorno]);
    end;
  end;

  if dmSat.ACBrSAT1.Resposta.codigoDeRetorno = 6000 then
  begin
    try
      dmSat.ACBrSAT1.ImprimirExtrato;

     //Salvar para enviar api dominio
     if Dados.QryEmpresaHabilita_dominio.Value = 'S' then begin
       try
         DMSat.ACBrSAT1.CFe.SaveToFile('C:\OBJETIVADSA\SYNC\NotasFiscais');
       except on E: Exception do
         begin
           TempPath := TPath.GetTempPath;
           if DirectoryExists(TempPath) then
             DMSat.ACBrSAT1.CFe.SaveToFile(TempPath);
         end;
       end;
     end;

    except
      on e: Exception do
        raise Exception.Create(e.Message);
    end;
    GravarCFe(ASerie, ANumero, dmSat.ACBrSAT1.CFe.ide.nserieSAT,
      dmSat.ACBrSAT1.CFe.ide.nCFe, OnlyNumber(dmSat.ACBrSAT1.CFe.infCFe.ID), '',
      dmSat.ACBrSAT1.CFe.ide.dEmi + dmSat.ACBrSAT1.CFe.ide.hEmi,
      dmSat.ACBrSAT1.CFe.AsXMLString);
  end
  else
    raise Exception.CreateFmt('%d - %s', [dmSat.ACBrSAT1.Resposta.codigoDeErro,
      dmSat.ACBrSAT1.Resposta.mensagemRetorno]);

end;

function TfrmFechaVenda.DeterminarFatoGeradorMunicipio(): integer;
begin
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text := 'SELECT '+
    'COALESCE(VM.MUNICIPIO_FATO_GERADOR, E.ID_CIDADE) AS MUNICIPIO_FG '+
    'FROM VENDAS_MASTER VM '+
    'CROSS JOIN EMPRESA E '+
    'WHERE VM.CODIGO = :ID_VENDA '+
    '  AND E.CODIGO = :ID_EMPRESA ';
  dados.qryConsulta.Params[0].AsInteger := QRYNFE_MCODIGO.Value;
  dados.qryConsulta.Params[1].AsInteger := dados.qryEmpresaCODIGO.Value;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
    result := dados.qryConsulta.FieldByName('MUNICIPIO_FG').Value
  else
    result := dados.qryEmpresaID_CIDADE.Value;
end;

procedure TfrmFechaVenda.ConfigurarDadosEmitente;
begin
  with dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe do
  begin
    Emit.CNPJCPF := SomenteNumeros(dados.qryEmpresaCNPJ.AsString);
    Emit.IE := TiraPontos(dados.qryEmpresaIE.AsString);
    Emit.xNome := dados.qryEmpresaRAZAO.AsString;
    Emit.xFant := dados.qryEmpresaFANTASIA.AsString;

    Emit.EnderEmit.fone := TiraPontos(dados.qryEmpresaFONE.AsString);
    Emit.EnderEmit.CEP := StrToIntDef(dados.qryEmpresaCEP.AsString, 0);
    Emit.EnderEmit.xLgr := dados.qryEmpresaENDERECO.AsString;
    Emit.EnderEmit.nro := dados.qryEmpresaNUMERO.AsString;
    Emit.EnderEmit.xCpl := dados.qryEmpresaCOMPLEMENTO.AsString;
    Emit.EnderEmit.xBairro := dados.qryEmpresaBAIRRO.AsString;
    Emit.EnderEmit.cMun := dados.qryEmpresaID_CIDADE.AsInteger;
    Emit.EnderEmit.xMun := dados.qryEmpresaCIDADE.AsString;
    Emit.EnderEmit.UF := dados.qryEmpresaUF.AsString;
    Emit.EnderEmit.cPais := 1058;
    Emit.IM := dados.qryEmpresaIM.AsString;
    Emit.EnderEmit.xPais := 'BRASIL';
    Emit.IEST := '';

    case dados.qryEmpresaCRT.Value of
          // (1-crtSimplesNacional, 2-crtSimplesExcessoReceita, 3- crtRegimeNormal)
      1:
        Emit.CRT := crtSimplesNacional;
      2:
        Emit.CRT := crtSimplesExcessoReceita;
      3:
        Emit.CRT := crtRegimeNormal;
    end;
  end;
end;

procedure TfrmFechaVenda.ConfigurarDadosDestinatario;
begin
  with dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe do
  begin
    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Text := 'SELECT * FROM PESSOA WHERE CODIGO=:ID';
    dados.qryConsulta.Params[0].Value := dados.qryNFCE_MID_CLIENTE.Value;
    dados.qryConsulta.Open;

    if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
    then
    begin
      Dest.CNPJCPF := SomenteNumeros(dados.qryConsulta.FieldByName('CNPJ').AsString);
      Dest.EnderDest.cPais := 1058;
      Dest.EnderDest.xPais := 'BRASIL';
      Dest.ISUF           := '';
      Dest.xNome          := dados.qryConsulta.FieldByName('RAZAO').AsString;
      Dest.EnderDest.fone := TiraPontos(dados.qryConsulta.FieldByName('FONE1').AsString);
      Dest.EnderDest.CEP  :=StrToIntDef(TiraPontos(dados.qryConsulta.FieldByName('CEP').AsString), 0);
      Dest.EnderDest.xLgr := dados.qryConsulta.FieldByName('ENDERECO').AsString;
      Dest.EnderDest.nro  := dados.qryConsulta.FieldByName('NUMERO').AsString;
      Dest.EnderDest.xCpl := '';
      Dest.EnderDest.xBairro := dados.qryConsulta.FieldByName('BAIRRO').AsString;
      Dest.EnderDest.cMun := dados.qryConsulta.FieldByName('codmun').AsInteger;
      Dest.EnderDest.xMun := dados.qryConsulta.FieldByName('municipio').AsString;
      Dest.EnderDest.UF   := dados.qryConsulta.FieldByName('UF').AsString;

    end
    else
    begin

      if Trim(dados.qryNFCE_MCPF_NOTA.Value) <> '' then
        Dest.CNPJCPF := SomenteNumeros(dados.qryNFCE_MCPF_NOTA.AsString);

      Dest.EnderDest.cPais := 1058;
      Dest.EnderDest.xPais := 'BRASIL';
      Dest.ISUF := '';
      Dest.xNome := 'CONSUMIDOR FINAL';

      if Trim(dados.qryConsulta.FieldByName('RAZAO').AsString) <> '' then
        Dest.xNome := dados.qryConsulta.FieldByName('RAZAO').AsString;

      Dest.EnderDest.cMun := dados.qryEmpresaID_CIDADE.AsInteger;
      Dest.EnderDest.xMun := dados.qryEmpresaCIDADE.AsString;
      Dest.EnderDest.UF := dados.qryEmpresaUF.AsString;

    end;

    Dest.indIEDest := inNaoContribuinte;
  end;
end;

function TfrmFechaVenda.ValidarNCMComReformaTributaria(IDProduto: Integer; var vCSTIBS, vCClassTrib: string):string;
begin
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT P.NCM, I.DESCRICAO AS NOME_NCM, I.CST_IBS_CBS, I.CCLASS_TRIB '+
    'FROM PRODUTO P '+
    'LEFT JOIN IBPT I ON I.CODIGO = P.NCM AND I.TIPO = ''NCM'' '+
    'WHERE P.CODIGO = :ID';
  dados.qryConsulta.Params[0].Value := IDProduto;
  dados.qryConsulta.Open;

  {if dados.qryConsulta.IsEmpty then
  begin
    vCSTIBS := '';
    vCClassTrib := '';
    Result := '';
    exit;
  end; }

  Result := Trim(dados.qryConsulta.FieldByName('NCM').AsString);

  {if Result = '' then
  begin
    vCSTIBS := '';
    vCClassTrib := '';
    Exit;
  end; }
  
  {vCSTIBS := Trim(dados.qryConsulta.FieldByName('CST_IBS_CBS').AsString);
  vCClassTrib := Trim(dados.qryConsulta.FieldByName('CCLASS_TRIB').AsString);

  if vCSTIBS = '' then
  begin
    vCSTIBS := '001';
  end;

  if vCClassTrib = '' then
  begin
    vCClassTrib := 'AL001';
  end; }

end;

procedure TfrmFechaVenda.ConfigurarGTINEAN(const Prod: Tprod);
begin
  prod.cEAN := 'SEM GTIN';
  if dados.qryEmpresaINFORMAR_GTIN.Value = 'S' then
  begin
    if (dados.QRYNFCE_DCOD_BARRA.Value <> 'SEM GTIN') and
       (dados.QRYNFCE_DCOD_BARRA.Value <> '777') and
       (Trim(dados.QRYNFCE_DCOD_BARRA.Value) <> '') then
    begin
      prod.cEAN := FormatFloat('0000000000000', StrToFloatDef(dados.QRYNFCE_DCOD_BARRA.Value,0));
    end;

  end;
end;

procedure TfrmFechaVenda.BuscarDadosProdutoComIBSCBS(IDProduto: integer; var vCSTIBS, vCClassTrib: string);
begin
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT P.COD_BENEFICIO, P.ORIGEM, P.MOTIVO_DESONERACAO, P.COMBUSTIVEL, ' +
    'COALESCE(P.ANP, ''0'') AS ANP, P.GLP, P.GNN, P.GNI, P.PESO_LIQ, P.DESCRICAO, ' +
    'COALESCE(P.ALIQ_IBS_UF, E.ALIQ_IBS_UF) AS ALIQ_IBS_UF, COALESCE(P.ALIQ_IBS_MUN, ' +
    'E.ALIQ_IBS_MUN) AS ALIQ_IBS_MUN, COALESCE(P.ALIQ_CBS, E.ALIQ_CBS) AS ALIQ_CBS, ' +
    'COALESCE(P.CST_IBS_CBS, N.CST_IBS_CBS, I.CST_IBS_CBS, E.CST_IBS_CBS) AS CST_IBS_CBS, ' +
    'COALESCE(P.CCLASS_TRIB, N.CCLASS_TRIB, I.CCLASS_TRIB, E.CCLASS_TRIB) AS CCLASS_TRIB ' +
    'FROM PRODUTO P ' +
    'CROSS JOIN EMPRESA E ' +
    'LEFT JOIN DFE_NCM_NBS_IBS_CBS N ON N.NCM_NBS = P.NCM ' +
    'LEFT JOIN IBPT I ON I.CODIGO = P.NCM AND I.TIPO = ''NCM'' ' +
    'WHERE P.CODIGO = :ID AND E.CODIGO = :EMPRESA';
  dados.qryConsulta.Params[0].AsInteger := dados.QRYNFCE_DID_PRODUTO.Value;
  dados.qryConsulta.Params[1].AsInteger := dados.qryEmpresaCODIGO.Value;
  dados.qryConsulta.Open;

  vCSTIBS := dados.qryConsulta.FieldByName('CST_IBS_CBS').AsString;
  vCCLassTrib := dados.qryConsulta.FieldByName('CCLASS_TRIB').AsString;

  if vCSTIBS = '' then
    vCSTIBS := '001';

  if vCClassTrib = '' then
    vCClassTrib := 'AL001';
end;

function TfrmFechaVenda.StrToCSTIBSCBS(const s: string): TCSTIBSCBS;
var
  vCSTInt: Integer;
begin
  vCSTInt := StrToIntDef(Trim(s), 0);
  case vCSTInt of
    // 000 - Tributada integralmente
    0, 300, 400, 500, 800, 100, 600, 700, 90, 390, 490, 590, 890, 190, 690, 790:
      Result := cst000;
    // 010 - Tributada com ST
    10, 310, 410, 510, 810, 110, 610, 710, 210:
      Result := cst010;
    // 011 - Tributada com ST antecipada
    11, 811:
      Result := cst011;
    // 200 - Com redução de BC
    20, 320, 420, 520, 820, 70, 370, 470, 570, 870, 170, 670, 770, 270:
      Result := cst200;
    // 220 - Com redução de BC e ST
    220, 720, 120:
      Result := cst220;
    // 221
    221:
      Result := cst221;
    // 222
    222:
      Result := cst222;
    // 400 - Não tributada
    41, 341, 441, 541, 841, 141, 641, 741, 241:
      Result := cst400;
    // 410 - Isenta
    40, 340, 440, 540, 840, 140, 640, 740, 240:
      Result := cst410;
    // 510 - Com diferimento
    51, 351, 451, 551, 851, 151, 651, 751, 251:
      Result := cst510;
    // 515
    515:
      Result := cst515;
    // 550 - Com suspensão
    50, 350, 450, 550, 850, 150, 650, 750, 250:
      Result := cst550;
    // 620 - ICMS cobrado anteriormente por ST
    60, 360, 460, 560, 860, 620, 160, 660, 760, 260:
      Result := cst620;
    // 830 - Isenta/Não tributada com ST
    30, 330, 430, 530, 830, 130, 630, 730, 230:
      Result := cst830;
  else
    // Padrão
    Result := cst000;
  end;
end;

function tfrmFechaVenda.BuscarAliquotaIBSCBS(
    CodigoProduto: Integer;
    UFDestino: string;
    out AliqIBSUF, AliqIBSMun, AliqCBS: Double;
    out CSTIBSCBS, CClassTrib: string
    ): Boolean;
var
  UFEmpresa: string;
  OperacaoInterna: Boolean;
begin
  Result := False;

  UFEmpresa := dados.qryEmpresaUF.AsString;

  OperacaoInterna := (UFDestino = UFEmpresa);

  dados.qryConsulta.Close;

  if OperacaoInterna then
  begin
    dados.qryConsulta.SQL.Text :=
      'SELECT ' +
      '  P.COD_BENEFICIO, P.ORIGEM, P.MOTIVO_DESONERACAO, ' +
      '  P.COMBUSTIVEL, COALESCE(P.ANP, ''0'') AS ANP, ' +
      '  P.GLP, P.GNN, P.GNI, P.PESO_LIQ, P.DESCRICAO, ' +
      '  ' +
      '  COALESCE(P.ALIQ_IBS_UF, E.ALIQ_IBS_UF) AS ALIQ_IBS_UF, ' +
      '  COALESCE(P.ALIQ_IBS_MUN, E.ALIQ_IBS_MUN) AS ALIQ_IBS_MUN, ' +
      '  COALESCE(P.ALIQ_CBS, E.ALIQ_CBS) AS ALIQ_CBS, ' +
      '  COALESCE(NULLIF(TRIM(P.CST_IBS_CBS), ''''), NULLIF(TRIM(N.CST_IBS_CBS), ''''), ' +
      '           NULLIF(TRIM(I.CST_IBS_CBS), ''''), NULLIF(TRIM(E.CST_IBS_CBS), ''''), ''000'') AS CST_IBS_CBS, ' +
      '  COALESCE(NULLIF(TRIM(P.CCLASS_TRIB), ''''), NULLIF(TRIM(N.CCLASS_TRIB), ''''), ' +
      '           NULLIF(TRIM(I.CCLASS_TRIB), ''''), NULLIF(TRIM(E.CCLASS_TRIB), ''''), ''100101'') AS CCLASS_TRIB ' +
      '  ' +
      'FROM PRODUTO P ' +
      'LEFT JOIN EMPRESA E ON E.CODIGO = :EMPRESA ' +
      'LEFT JOIN DFE_NCM_NBS_IBS_CBS N ON N.NCM_NBS = P.NCM ' +
      'LEFT JOIN IBPT I ON I.CODIGO = P.NCM AND I.TIPO = ''NCM'' ' +
      'WHERE P.CODIGO = :ID';
  end
  else
  begin
    dados.qryConsulta.SQL.Text :=
      'SELECT ' +
      '  P.COD_BENEFICIO, P.ORIGEM, P.MOTIVO_DESONERACAO, ' +
      '  P.COMBUSTIVEL, COALESCE(P.ANP, ''0'') AS ANP, ' +
      '  P.GLP, P.GNN, P.GNI, P.PESO_LIQ, P.DESCRICAO, ' +
      '  ' +
      '  COALESCE(D.ALIQ_IBS_UF, E.ALIQ_IBS_UF) AS ALIQ_IBS_UF, ' +
      '  COALESCE(D.ALIQ_IBS_MUN, E.ALIQ_IBS_MUN) AS ALIQ_IBS_MUN, ' +
      '  COALESCE(E.ALIQ_CBS, 12.00) AS ALIQ_CBS, ' +
      '  COALESCE(NULLIF(TRIM(P.CST_IBS_CBS), ''''), NULLIF(TRIM(N.CST_IBS_CBS), ''''), ' +
      '           NULLIF(TRIM(I.CST_IBS_CBS), ''''), NULLIF(TRIM(E.CST_IBS_CBS), ''''), ''000'') AS CST_IBS_CBS, ' +
      '  COALESCE(NULLIF(TRIM(P.CCLASS_TRIB), ''''), NULLIF(TRIM(N.CCLASS_TRIB), ''''), ' +
      '           NULLIF(TRIM(I.CCLASS_TRIB), ''''), NULLIF(TRIM(E.CCLASS_TRIB), ''''), ''100101'') AS CCLASS_TRIB ' +
      '  ' +
      'FROM PRODUTO P ' +
      'LEFT JOIN EMPRESA E ON E.CODIGO = :EMPRESA ' +
      'LEFT JOIN DFE_ALIQUOTAS_UF_MUN D ON D.UF = :UF_DESTINO ' +
      'LEFT JOIN DFE_NCM_NBS_IBS_CBS N ON N.NCM_NBS = P.NCM ' +
      'LEFT JOIN IBPT I ON I.CODIGO = P.NCM AND I.TIPO = ''NCM'' ' +
      'WHERE P.CODIGO = :ID';

    dados.qryConsulta.ParamByName('UF_DESTINO').AsString := UFDestino;
  end;

  dados.qryConsulta.ParamByName('ID').AsInteger := CodigoProduto;
  dados.qryConsulta.ParamByName('EMPRESA').AsInteger := dados.qryEmpresaCODIGO.Value;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
  begin
    AliqIBSUF := dados.qryConsulta.FieldByName('ALIQ_IBS_UF').AsFloat;
    AliqIBSMun := dados.qryConsulta.FieldByName('ALIQ_IBS_MUN').AsFloat;
    AliqCBS := dados.qryConsulta.FieldByName('ALIQ_CBS').AsFloat;
    CSTIBSCBS := dados.qryConsulta.FieldByName('CST_IBS_CBS').AsString;
    CClassTrib := dados.qryConsulta.FieldByName('CCLASS_TRIB').AsString;
    Result := True;
  end;
end;

procedure TfrmFechaVenda.ConfigurarIBSCBSNFe(Item: TDetCollectionItem);
var
  vAliqIBSUF, vAliqIBSMun, vAliqCBS: Double;
  vCSTIBS, vCClassTrib: string;
  vUFDestino: string;
  vICMS: TICMS;
begin
  vUFDestino := NotaF.NFe.Dest.EnderDest.UF;

  vICMS := dmNFe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
            dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Count -1
            ].Imposto.ICMS;

  if not BuscarAliquotaIBSCBS(
    qryNFE_DID_PRODUTO.Value,
    vUFDestino,
    vAliqIBSUF,
    vAliqIBSMun,
    vAliqCBS,
    vCSTIBS,
    vCClassTrib
  ) then
  begin
    ShowMessage('Erro ao buscar alíquotas IBS/CBS!');
    Exit;
  end;

  with Item.Imposto.IBSCBS do
  begin
    with gIBSCBS do
    begin
      CST := StrToCSTIBSCBS(vCSTIBS);
      cClassTrib := vCClassTrib;
      vBC := CalcularBaseIBSNFE();

      with gCBS do
      begin
        pCBS := vAliqCBS;
        vCBS := SimpleRoundTo((vBC * pCBS / 100), -2);
      end;

      with gIBSUF do
      begin
        pIBSUF := vAliqIBSUF;
        vIBSUF := SimpleRoundTo((vBC * pIBSUF / 100), -2);
      end;

      with gIBSMun do
      begin
        pIBSMun := vAliqIBSMun;
        vIBSMun := SimpleRoundTo((vBC * pIBSMun / 100), -2);
      end;

      vIBS := SimpleRoundTo(gIBSUF.vIBSUF + gIBSMun.vIBSMun, -2);

      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'UPDATE NFE_DETALHE SET ' +
        '  CST_IBS_CBS = :CST, ' +
        '  CCLASS_TRIB = :CCLASS, ' +
        '  BASE_IBS_CBS = :BASE, ' +
        '  ALIQ_IBS_UF = :ALIQ_IBS_UF, ' +
        '  VALOR_IBS_UF = :VALOR_IBS_UF, ' +
        '  ALIQ_IBS_MUN = :ALIQ_IBS_MUN, ' +
        '  VALOR_IBS_MUN = :VALOR_IBS_MUN, ' +
        '  ALIQ_CBS = :ALIQ_CBS, ' +
        '  VALOR_CBS = :VALOR_CBS, ' +
        '  BASE_ST = :BASE_ST, '+
        '  TOTAL_ST = :TOTAL_ST, '+
        '  VFCP = :VFCP, '+
        '  VLR_FCP_ST = :VLR_FCP_ST '+
        'WHERE FKNFE = :FKNFE ' +
        '  AND ID_PRODUTO = :ID_PRODUTO ' +
        '  AND ITEM = :ITEM';

      dados.qryExecute.ParamByName('CST').AsString := vCSTIBS;
      dados.qryExecute.ParamByName('CCLASS').AsString := vCClassTrib;
      dados.qryExecute.ParamByName('BASE').AsFloat := vBC;
      dados.qryExecute.ParamByName('ALIQ_IBS_UF').AsFloat := vAliqIBSUF;
      dados.qryExecute.ParamByName('VALOR_IBS_UF').AsFloat := gIBSUF.vIBSUF;
      dados.qryExecute.ParamByName('ALIQ_IBS_MUN').AsFloat := vAliqIBSMun;
      dados.qryExecute.ParamByName('VALOR_IBS_MUN').AsFloat := gIBSMun.vIBSMun;
      dados.qryExecute.ParamByName('ALIQ_CBS').AsFloat := vAliqCBS;
      dados.qryExecute.ParamByName('VALOR_CBS').AsFloat := gCBS.vCBS;

      dados.qryExecute.ParamByName('BASE_ST').AsFloat :=  vICMS.vBCST;
      dados.qryExecute.ParamByName('TOTAL_ST').AsFloat := vICMS.vICMSST;
      dados.qryExecute.ParamByName('VFCP').AsFloat :=     vICMS.vFCP;
      dados.qryExecute.ParamByName('VLR_FCP_ST').AsFloat := vICMS.vFCPST;

      dados.qryExecute.ParamByName('FKNFE').AsInteger := qryVendaCODIGO.Value;
      dados.qryExecute.ParamByName('ID_PRODUTO').AsInteger := qryItemCODIGO.Value;
      dados.qryExecute.ParamByName('ITEM').AsInteger := dados.qryNFCE_DITEM.Value;
      dados.qryExecute.ExecSQL;
    end;

	{
    if dados.qryConsulta.FieldByName('ALIQ_IS').AsFloat > 0 then
    begin
      with gIS do
      begin
        CSTIS := vCSTIS;
        vBC := CalcularBaseIS();
        pIS := dados.qryConsulta.FieldByName('ALIQ_IS').AsFloat;
        vIS := SimpleRoundTo((vBC * pIS / 100), -2);
      end;
    end;
    https://www.projetoacbr.com.br/forum/topic/85765-constantes-do-is-imposto-seletivo/?&_rid=151479#findComment-556509
    AINDA NAO FOI DIVILGADO O IS
    }
  end;
end;

procedure TfrmFechaVenda.ConfigurarIBSCBS(Item: TDetCollectionItem);
var
  vAliqIBSUF, vAliqIBSMun, vAliqCBS: Double;
  vCSTIBS, vCClassTrib: string;
  vUFDestino: string;
  vICMS: TICMS;
begin
  with dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe do
    vUFDestino := Dest.EnderDest.UF;

  vICMS := dmNFe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
            dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Count -1
            ].Imposto.ICMS;

  if not BuscarAliquotaIBSCBS(
    dados.qryNFCE_DID_PRODUTO.Value,
    vUFDestino,
    vAliqIBSUF,
    vAliqIBSMun,
    vAliqCBS,
    vCSTIBS,
    vCClassTrib
  ) then
  begin
    ShowMessage('Erro ao buscar alíquotas IBS/CBS!');
    Exit;
  end;

  with Item.Imposto.IBSCBS do
  begin
    with gIBSCBS do
    begin
      CST := StrToCSTIBSCBS(vCSTIBS);
      cClassTrib := vCClassTrib;
      vBC := CalcularBaseIBS();

      with gCBS do
      begin
        pCBS := vAliqCBS;
        vCBS := SimpleRoundTo((vBC * pCBS / 100), -2);
      end;

      with gIBSUF do
      begin
        pIBSUF := vAliqIBSUF;
        vIBSUF := SimpleRoundTo((vBC * pIBSUF / 100), -2);
      end;

      with gIBSMun do
      begin
        pIBSMun := vAliqIBSMun;
        vIBSMun := SimpleRoundTo((vBC * pIBSMun / 100), -2);
      end;

      vIBS := SimpleRoundTo(gIBSUF.vIBSUF + gIBSMun.vIBSMun, -2);

      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'UPDATE NFCE_DETALHE SET ' +
        '  CST_IBS_CBS = :CST, ' +
        '  CCLASS_TRIB = :CCLASS, ' +
        '  BASE_IBS_CBS = :BASE, ' +
        '  ALIQ_IBS_UF = :ALIQ_IBS_UF, ' +
        '  VALOR_IBS_UF = :VALOR_IBS_UF, ' +
        '  ALIQ_IBS_MUN = :ALIQ_IBS_MUN, ' +
        '  VALOR_IBS_MUN = :VALOR_IBS_MUN, ' +
        '  ALIQ_CBS = :ALIQ_CBS, ' +
        '  VALOR_CBS = :VALOR_CBS, ' +
        '  BASE_ST = :BASE_ST, '+
        '  TOTAL_ST = :TOTAL_ST, '+
        '  VFCP = :VFCP, '+
        '  VLR_FCP_ST = :VLR_FCP_ST '+
        'WHERE FKVENDA = :FK_VENDA ' +
        '  AND ID_PRODUTO = :ID_PRODUTO ' +
        '  AND ITEM = :ITEM';

      dados.qryExecute.ParamByName('CST').AsString := vCSTIBS;
      dados.qryExecute.ParamByName('CCLASS').AsString := vCClassTrib;
      dados.qryExecute.ParamByName('BASE').AsFloat := vBC;
      dados.qryExecute.ParamByName('ALIQ_IBS_UF').AsFloat := vAliqIBSUF;
      dados.qryExecute.ParamByName('VALOR_IBS_UF').AsFloat := gIBSUF.vIBSUF;
      dados.qryExecute.ParamByName('ALIQ_IBS_MUN').AsFloat := vAliqIBSMun;
      dados.qryExecute.ParamByName('VALOR_IBS_MUN').AsFloat := gIBSMun.vIBSMun;
      dados.qryExecute.ParamByName('ALIQ_CBS').AsFloat := vAliqCBS;
      dados.qryExecute.ParamByName('VALOR_CBS').AsFloat := gCBS.vCBS;

      dados.qryExecute.ParamByName('BASE_ST').AsFloat := vICMS.vBCST;
      dados.qryExecute.ParamByName('TOTAL_ST').AsFloat := vICMS.vICMSST;
      dados.qryExecute.ParamByName('VFCP').AsFloat := vICMS.vFCP;
      dados.qryExecute.ParamByName('VLR_FCP_ST').AsFloat := vICMS.vFCPST;

      dados.qryExecute.ParamByName('FK_VENDA').AsInteger := qryVendaCODIGO.Value;
      dados.qryExecute.ParamByName('ID_PRODUTO').AsInteger := dados.qryNFCE_DID_PRODUTO.Value;
      dados.qryExecute.ParamByName('ITEM').AsInteger := dados.qryNFCE_DITEM.Value;
      dados.qryExecute.ExecSQL;
    end;
  end;
end;

function TfrmFechaVenda.CalcularBaseIBS(): Extended;
begin
  Result := dados.QRYNFCE_DVALOR_ITEM.AsFloat - dados.QRYNFCE_DVDESCONTO.AsFloat;
end;

function TfrmFechaVenda.CalcularBaseIBSNFe(): Extended;
begin
  Result := QRYNFE_DVL_OPERACAO.AsFloat - qryNFE_DDESCONTO.AsFloat
end;

function TfrmFechaVenda.CalcularBaseCBS(): Extended;
begin
  Result := dados.QRYNFCE_DVALOR_ITEM.AsFloat - dados.QRYNFCE_DVDESCONTO.AsFloat;
end;

function TfrmFechaVenda.CalcularBaseCBSNFe(): Extended;
begin
  Result := QRYNFE_DVL_OPERACAO.AsFloat - QRYNFE_DDESCONTO.AsFloat;
end;

procedure TfrmFechaVenda.ConfigurarTotaisComIBSCBS(var FTOTALDESON: Extended);
var
  lTotal: Double;
begin
  SomaCST061.Close;
  SomaCST061.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
  SomaCST061.Open;

  with dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Total do
  begin
    with ICMSTot do
    begin
      vProd := FTotalNotaCalculado;
      vNF   := FTotalNotaCalculado;
      vTotTrib := FTotalTrib;
      vBC     := FTotalBC;
      vICMS   := FTotalICMS;
      vBCST   := FTotalBCST;
      vST     := FTotalST;
      vFCP    := FTotalFCP;
      vFCPST  := FTotalFCPST;
      vDesc   := FTotalDesc;
      vPIS    := FTotalPIS;
      vCOFINS := FTotalCOFINS;
      vFrete  := 0;
      vSeg    := 0;
      vOutro  := 0;
      vII     := 0;
      vIPI    := 0;
    end;

    with IBSCBSTot do
    begin
      vBCIBSCBS := FTotalBC_IBSCBS;
      gCBS.vCBS := FTotal_vCBS;
      gIBS.vIBS := FTotal_vIBS;
      gIBS.gIBSUFTot.vIBSUF := FTotal_vIBSUF;
      gIBS.gIBSMunTot.vIBSMun := FTotal_vIBSMun;

    end;
  end;

  CalcularTotaisIBSCBS();

end;

function TfrmFechaVenda.ObterTotalBaseST(): Extended;
var
  Total: Currency ;
begin
  dados.qrySoma.Close;
  dados.qrySoma.SQL.Text := 'SELECT SUM(BASE_ST) AS TOTAL FROM NFCE_DETALHE ' +
                            'WHERE FKVENDA = :ID_VENDA';
  dados.qrySoma.ParamByName('ID_VENDA').AsInteger := qryVendaCODIGO.Value;
  dados.qrySoma.Open;

  Total := dados.qrySoma.FieldByName('TOTAL').AsCurrency;
  dados.qrySoma.Close;

  Result := Total;
end;

function TfrmFechaVenda.ObterTotalICMSST(): Extended;
var
  Total: Currency;
begin
  dados.qrySoma.Close;
  dados.qrySoma.SQL.Text := 'SELECT SUM(TOTAL_ST) AS TOTAL FROM NFCE_DETALHE '+
                            'WHERE FKVENDA = :ID_VENDA';
  dados.qrySoma.ParamByName('ID_VENDA').AsInteger := qryVendaCODIGO.Value;
  dados.qrySoma.Open;

  Total := dados.qrySoma.FieldByName('TOTAL').AsCurrency;
  dados.qrySoma.Close;

  Result := Total;
end;

function TfrmFechaVenda.ObterTotalFCP(): Extended;
var
  Total: Currency;
begin
  dados.qrySoma.Close;
  dados.qrySoma.SQL.Text := 'SELECT SUM(VFCP) AS TOTAL FROM NFCE_DETALHE ' +
                            'WHERE FKVENDA = :ID_VENDA';
  dados.qrySoma.ParamByName('ID_VENDA').AsInteger := qryVendaCODIGO.Value;
  dados.qrySoma.Open;
  Total := dados.qrySoma.FieldByName('TOTAL').AsCurrency;
  dados.qrySoma.Close;
  Result := Total;
end;

function TfrmFechaVenda.ObterTotalFCPST(): Extended;
var
  Total: Currency;
begin
  dados.qrySoma.Close;
  dados.qrySoma.SQL.Text := 'SELECT SUM(VLR_FCP_ST) AS TOTAL FROM NFCE_DETALHE ' +
                            'WHERE FKVENDA = :ID_VENDA';
  dados.qrySoma.ParamByName('ID_VENDA').AsInteger := qryVendaCODIGO.Value;
  dados.qrySoma.Open;
  Total := dados.qrySoma.FieldByName('TOTAL').AsCurrency;
  dados.qrySoma.Close;
  Result := Total;
end;

function TfrmFechaVenda.BuscarAliquotaCreditoSN(IDProduto: integer): Extended;
begin
  Result := 0;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
  'SELECT COALESCE(ALIQ_CREDITO_SN, 0) AS ALIQ_CREDITO' +
  'FROM PRODUTO WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].AsInteger := IDProduto;
  dados.qryCOnsulta.Open;

  if not dados.qryConsulta.IsEmpty then
    Result := dados.qryConsulta.FieldByName('ALIQ_CREDITO').AsFloat;

  if Result = 0 then
  begin
    case dados.QRYNFCE_DCSOSN.AsInteger of
      101: Result := 1.0;
      201: Result := 1.0;
      else Result := 0.0;
    end;
  end;

end;

procedure TfrmFechaVenda.ConfigurarICMSSimplesNacional();
var
  vAliqCreditoSN: Extended;
  vICMS: TICMS;
begin

  vAliqCreditoSN := 0;
  vICMS := dmNFe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
    dmnfe.acbrnfe.NotasFiscais.Items[0].NFe.Det.Count -1
  ].Imposto.ICMS;

  with vICMS do
  begin
    if dados.QRYNFCE_DCSOSN.AsInteger in [101,201] then
      vAliqCreditoSN := BuscarAliquotaCreditoSN(dados.QRYNFCE_DID_PRODUTO.Value);

    case dados.QRYNFCE_DCSOSN.AsInteger of
      101:
      begin
        CSOSN := csosn101;
        pCredSN := vAliqCreditoSN;
        vCredICMSSN := SimpleRoundTo((dados.QRYNFCE_DVALOR_ITEM.AsFloat * pCredSN / 100), -2);
      end;
      102: CSOSN := csosn102;
      103: CSOSN := csosn103;
      201:
      begin
        CSOSN := csosn201;
        modBCST := dbisMargemValorAgregado;
        pMVAST := BuscarMVAST(dados.qryNFCE_DID_PRODUTO.Value);
        vBCST := CalcularBaseST();
        pICMSST := BuscarAliquotaST(dados.qryNFCE_DID_PRODUTO.Value);
        vICMSST := SimpleRoundTo((vBCST * pICMSST / 100), -2);
        pCredSN := vAliqCreditoSN;
        vCredICMSSN := SimpleRoundTo((dados.QRYNFCE_DVALOR_ITEM.AsFloat * pCredSN / 100), -2);
      end;
      202, 203:
      begin
        if dados.QRYNFCE_DCSOSN.Value = '202' then
          CSOSN := csosn202
        else
          CSOSN := csosn203;
        modBCST := dbisMargemValorAgregado;
        pMVAST := BuscarMVAST(dados.qryNFCE_DID_PRODUTO.Value);
        vBCST := CalcularBaseST();
        pICMSST := BuscarAliquotaST(dados.qryNFCE_DID_PRODUTO.Value);
        vICMSST := SimpleRoundTo((vBCST * pICMSST / 100), -2);
      end;
      300: CSOSN := csosn300;
      400: CSOSN := csosn400;
      500:
      begin
        CSOSN := csosn500;
      end;
      900:
      begin
        CSOSN := csosn900;
        modBC := dbiValorOperacao;
        vBC := CalcularBaseICMS();
        pICMS := BuscarAliquotaICMS(dados.qryNFCE_DID_PRODUTO.Value);
        vICMS := SimpleRoundTo((vBC * pICMS / 100), -2);
      end;
    end;
  end;
end;

function TfrmFechaVenda.BuscarMVAST(IDProduto: Integer): Extended;
begin
  Result := 0;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT COALESCE(MVA_ST, 0) AS MVA FROM PRODUTO WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].AsInteger := IDProduto;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
    Result := dados.qryConsulta.FieldByName('MVA').AsFloat;
end;

function TfrmFechaVenda.BuscarAliquotaST(IDProduto: Integer): Extended;
begin
  Result := 18.0;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT COALESCE(ALIQ_ICMS_ST, 18.0) AS ALIQ_ST FROM PRODUTO WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].AsInteger := IDProduto;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
    Result := dados.qryConsulta.FieldByName('ALIQ_ST').AsFloat;
end;

function TfrmFechaVenda.CalcularBaseICMS(): Extended;
begin
  Result := dados.QRYNFCE_DVALOR_ITEM.AsFloat - dados.QRYNFCE_DVDESCONTO.AsFloat;
end;

function TfrmFechaVenda.CalcularBaseST(): Extended;
var
  vBase, vMVA: Extended;
begin
  vBase := dados.QRYNFCE_DVALOR_ITEM.AsFloat - dados.QRYNFCE_DVDESCONTO.AsFloat;
  vMVA := BuscarMVAST(dados.QRYNFCE_DID_PRODUTO.Value);

  if vMVA > 0 then
    Result := vBase * (1+vMVA/100)
  else
    Result := vBase;
end;

function TfrmFechaVenda.BuscarAliquotaICMS(IDProduto: Integer): Extended;
begin
  Result := 18.0; // Padrão

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT COALESCE(ALIQ_ICMS, 18.0) AS ALIQ FROM PRODUTO WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].AsInteger := IDProduto;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
    Result := dados.qryConsulta.FieldByName('ALIQ').AsFloat;
end;


procedure TfrmFechaVenda.ConfigurarICMSRegimeNormal(var vMsg: string);
var
  vICMS: TICMS;
begin
  vICMS := dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
    dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Count -1
  ].Imposto.ICMS;

  with vICMS do
  begin
    vBC := 0;
    vICMS := 0;
    vBCST := 0;
    vICMSST := 0;

    case StrToIntDef(Copy(dados.QRYNFCE_DCST.Value, 2, 2), 0) of
      0:
      begin
        CST := cst00;
        modBC := dbiValorOperacao;
        vBC := CalcularBaseICMS();
        pICMS := BuscarAliquotaICMS(dados.QRYNFCE_DID_PRODUTO.Value);
        vICMS := SimpleRoundTo((vBC * pICMS / 100), -2);
      end;
      10:
      begin
        CST := cst10;
        modBC := dbiValorOperacao;
        vBC := CalcularBaseICMS();
        pICMS := BuscarAliquotaICMS(dados.qryNFCE_DID_PRODUTO.Value);
        vICMS := SimpleRoundTo((vBC * pICMS / 100), -2);
        modBCST := dbisMargemValorAgregado;
        pMVAST := BuscarMVAST(dados.qryNFCE_DID_PRODUTO.Value);
        vBCST := CalcularBaseST();
        pICMSST := BuscarAliquotaST(dados.qryNFCE_DID_PRODUTO.Value);
        vICMSST := SimpleRoundTo((vBCST * pICMSST / 100), -2);
      end;
      20:
      begin
        CST := cst20;
        vMsg := 'Credito presumido na base de calculo do icms 77,5% de acordo com a resolução nº004 de 17 de janeiro de 2017';
      end;
      30:
      begin
        CST := cst30;
        modBCST := dbisMargemValorAgregado;
        pMVAST := BuscarMVAST(dados.qryNFCE_DID_PRODUTO.Value);
        vBCST := CalcularBaseST();
        pICMSST := BuscarAliquotaST(dados.qryNFCE_DID_PRODUTO.Value);
        vICMSST := SimpleRoundTo((vBCST * pICMSST / 100), -2);
      end;
      40: CST := cst40;
      41: CST := cst41;
      45: CST := cst45;
      50: CST := cst50;
      51: CST := cst51;
      60: CST := cst60;
      70: CST := cst70;
      80: CST := cst80;
      81: CST := cst81;
      90: CST := cst90;
    end;

    modBC := dbiValorOperacao;
    vBC := CalcularBaseICMS();
    pICMS := BuscarAliquotaICMS(dados.qryNFCE_DID_PRODUTO.Value);
    vICMS := SimpleRoundTo((vBC * pICMS / 100), -2);

    if BuscarMVAST(dados.qryNFCE_DID_PRODUTO.Value) > 0 then
    begin
      modBCST := dbisMargemValorAgregado;
      pMVAST := BuscarMVAST(dados.qryNFCE_DID_PRODUTO.Value);
      vBCST := CalcularBaseST();
      pICMSST := BuscarAliquotaST(dados.qryNFCE_DID_PRODUTO.Value);
      vICMSST := SimpleRoundTo((vBCST * pICMSST / 100), -2);
    end;
  end;
end;

procedure TfrmFechaVenda.ConfigurarICMS
(var FAliqDeson: Extended; var FTOTALDESON: Extended; var vMsg: string);
var
  vNFe: TNFe;
  vDet: TDetCollection;
  vUltimoItem: integer;
begin
  vNFe := dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe;
  vDet := vNFe.Det;
  vUltimoItem := vDet.Count - 1;
  with vDet.Items[vUltimoItem].Imposto.ICMS do
  begin
    case dados.qryConsulta.FieldByName('ORIGEM').AsInteger of
      0: orig := oeNacional;
      1: orig := oeEstrangeiraImportacaoDireta;
      2: orig := oeEstrangeiraAdquiridaBrasil;
      3: orig := oeNacionalConteudoImportacaoSuperior40;
      4: orig := oeNacionalProcessosBasicos;
      5: orig := oeNacionalConteudoImportacaoInferiorIgual40;
      6: orig := oeEstrangeiraImportacaoDiretaSemSimilar;
      7: orig := oeNacionalConteudoImportacaoSuperior70;
    else
      orig := oeNacional;
    end;

    if Trim(dados.qryConsulta.FieldByName('COD_BENEFICIO').AsString) <> '' then
    begin
      FAliqDeson := dados.BuscaIcms('', dados.qryEmpresaUF.Value, dados.qryEmpresaUF.Value) / 100;
      motDesICMS := TpcnMotivoDesoneracaoICMS(dados.qryConsulta.FieldByName('MOTIVO_DESONERACAO').AsInteger);
      vICMSDeson := SimpleRoundTo((dados.QRYNFCE_DTOTAL.AsFloat / (1 - FAliqDeson) * FAliqDeson), -2);

      //FTOTALDESON := FTOTALDESON + vICMSDeson;
    end;

    if dados.qryEmpresaCRT.Value = 1 then // Simples Nacional
    begin
      ConfigurarICMSSimplesNacional();
    end
    else
    begin
      ConfigurarICMSRegimeNormal(vMsg);
    end;

    ConfigurarFCP();
  end;
end;

procedure TfrmFechaVenda.ConfigurarFCP();
var
  vUFsComFCP: TStringList;
  vICMS: TICMS;
  vAliqFCP, vAliqFCPST: Extended;
begin
  vUFsComFCP := TStringList.Create;
  try
    vUFsComFCP.CommaText := 'RJ,CE,AL,PB,PE,PI,RN,SE,BA,GO,MS,MA,MT,AC,AP,AM,PA,RO,RR,TO';

    if vUFsComFCP.IndexOf(dados.qryEmpresaUF.Value) >= 0 then
    begin
      vICMS := dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
        dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Count -1
      ].Imposto.ICMS;

      with vICMS do
      begin
        vAliqFCP := BuscarAliquotaFCP(dados.qryNFCE_DID_PRODUTO.Value);
        if vAliqFCP > 0 then
        begin
          pFCP := vAliqFCP;
          vFCP := SimpleRoundTo((vBC * pFCP / 100), -2);
        end;

        vAliqFCPST := BuscarAliquotaFCPST(dados.qryNFCE_DID_PRODUTO.Value);
        if vAliqFCPST > 0 then
        begin
          pFCPST := vAliqFCPST;
          vFCPST := SimpleRoundTo((vBCST * pFCPST / 100), -2);
        end;
      end;
    end;
  finally
    vUFsComFCP.Free;
  end;
end;

function TfrmFechaVenda.BuscarAliquotaFCPST(IDProduto: Integer): Extended;
begin
  Result := 0;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT COALESCE(ALIQ_FCP_ST, 0) AS ALIQ_FCP_ST FROM PRODUTO WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].AsInteger := IDProduto;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
    Result := dados.qryConsulta.FieldByName('ALIQ_FCP_ST').AsFloat;
end;

function TfrmFechaVenda.BuscarAliquotaFCP(IDProduto: Integer): Extended;
begin
  Result := 0;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT COALESCE(ALIQ_FCP, 0) AS ALIQ_FCP FROM PRODUTO WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].AsInteger := IDProduto;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
    Result := dados.qryConsulta.FieldByName('ALIQ_FCP').AsFloat;
end;

   // Teste Deive aqui começa meu teste

procedure TfrmFechaVenda.ConfigurarPIS();
var
  vPIS: TPIS;
  CSTEntrada: Integer;
begin
  vPis := dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
    dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Count - 1
  ].Imposto.PIS;

  with vPis do
  begin
    CSTEntrada := StrToIntDef(dados.QRYNFCE_DCST_PIS.Value, 1);

    // ⭐ SIMPLES NACIONAL (CRT = 1)
    if dados.qryEmpresaCRT.Value = 1 then
    begin
      CST := pis49;
      vBC := 0;
      pPIS := 0;
      vPIS := 0;
      Exit;
    end;

    // ⭐ REGIME NORMAL (CRT = 3)
    if dados.qryEmpresaCRT.Value = 3 then
    begin
      case CSTEntrada of
        1: CST := pis01;  // Tributado
        2: CST := pis02;  // Aliq diferenciada
      else
        CST := pis01;     // padrão seguro
      end;
    end
    else
    begin
      // ⭐ Outros regimes (se sua base usar)
      case CSTEntrada of
        1: CST := pis01;
        2: CST := pis02;
        3: CST := pis03;
        4: CST := pis04;
        5: CST := pis05;
        6: CST := pis06;
        7: CST := pis07;
        8: CST := pis08;
        9: CST := pis09;
        49: CST := pis49;
        99: CST := pis99;
      else
        CST := pis01;
      end;
    end;

    vBC  := dados.QRYNFCE_DBASE_PIS_ICMS.AsFloat;
    pPIS := dados.QRYNFCE_DALIQ_PIS_ICMS.AsFloat;
    vPIS := dados.qryNFCE_DVALOR_PIS_ICMS.AsFloat;
  end;
end;

    // Teste DEIVE confins
procedure TfrmFechaVenda.ConfigurarCOFINS();
var
  vCOFINS: TCOFINS;
  CSTEntrada: Integer;
begin
  vCOFINS := dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
    dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Count - 1
  ].Imposto.COFINS;

  with vCOFINS do
  begin
    CSTEntrada := StrToIntDef(dados.QRYNFCE_DCST_COFINS.Value, 1);

    // ⭐ SIMPLES NACIONAL
    if dados.qryEmpresaCRT.Value = 1 then
    begin
      CST := cof49;
      vBC := 0;
      pCOFINS := 0;
      vCOFINS := 0;
      Exit;
    end;

    // ⭐ REGIME NORMAL
    if dados.qryEmpresaCRT.Value = 3 then
    begin
      case CSTEntrada of
        1: CST := cof01; // Tributado
        2: CST := cof02; // Aliq diferenciada
      else
        CST := cof01;
      end;
    end
    else
    begin
      // ⭐ Outros regimes
      case CSTEntrada of
        1: CST := cof01;
        2: CST := cof02;
        3: CST := cof03;
        4: CST := cof04;
        5: CST := cof05;
        6: CST := cof06;
        7: CST := cof07;
        8: CST := cof08;
        9: CST := cof09;
        49: CST := cof49;
        99: CST := cof99;
      else
        CST := cof01;
      end;
    end;

    vBC      := dados.QRYNFCE_DBASE_COFINS_ICMS.AsFloat;
    pCOFINS  := dados.QRYNFCE_DALIQ_COFINS_ICMS.AsFloat;
    vCOFINS  := dados.qryNFCE_DVALOR_COFINS_ICMS.AsFloat;
  end;
end;

      // Aqui acima acabou  meu TESTE Deive

{procedure TfrmFechaVenda.ConfigurarPIS();
var
  vPIS: TPIS;
begin

  vPis := dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Items[
    dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.Det.Count - 1
  ].Imposto.PIS;

  with vPis do
  begin
    if dados.qryEmpresaCRT.Value = 1 then
    begin
      CST := pis49;
      vBC := 0;
      pPIS := 0;
      vPIS := 0;
    end
    else
    begin
      case StrToIntDef(dados.QRYNFCE_DCST_PIS.Value, 1) of
        1: CST := pis01;
        2: CST := pis02;
        3: CST := pis03;
        4: CST := pis04;
        5: CST := pis05;
        6: CST := pis06;
        7: CST := pis07;
        8: CST := pis08;
        9: CST := pis09;
        49: CST := pis49;
        99: CST := pis99;
      else
        CST := pis01;
      end;

      vBC := dados.QRYNFCE_DBASE_PIS_ICMS.AsFloat;
      pPIS := dados.QRYNFCE_DALIQ_PIS_ICMS.AsFloat;
      vPIS := dados.qryNFCE_DVALOR_PIS_ICMS.AsFloat;
    end;
  end;
end;

procedure TfrmFechaVenda.ConfigurarCOFINS();
var
  vCOFINS: TCOFINS;
begin

  vCOFINS := dmnfe.ACBrNFe.NotasFiscais.Items[0].nfe.Det.items[
    dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.det.Count -1
  ].Imposto.COFINS;

  with vCOFINS do
  begin
    if dados.qryEmpresaCRT.Value = 1 then
    begin
      CST := cof49;
      vBC := 0;
      pCOFINS := 0;
      vCOFINS := 0;
    end
    else
    begin
      case StrToIntDef(dados.QRYNFCE_DCST_COFINS.Value, 1) of
        1: CST := cof01;
        2: CST := cof02;
        3: CST := cof03;
        4: CST := cof04;
        5: CST := cof05;
        6: CST := cof06;
        7: CST := cof07;
        8: CST := cof08;
        9: CST := cof09;
        49: CST := cof49;
        99: CST := cof99;
      else
        CST := cof01;
      end;

      vBC := dados.QRYNFCE_DBASE_COFINS_ICMS.AsFloat;
      pCOFINS := dados.QRYNFCE_DALIQ_COFINS_ICMS.AsFloat;
      vCOFINS := dados.qryNFCE_DVALOR_COFINS_ICMS.AsFloat;
    end;
  end;
end; }

procedure TfrmFechaVenda.ConfigurarInformacoesComplementaresReforma(var vMsg: string);
var
  vInfoComplementar: string;
  vTotalTributosAtuais, vTotalReforma, vTotalGeralTributos, vPercTributos: Double;
begin
  vInfoComplementar := '';

  vTotalTributosAtuais := dados.qryNFCE_MTRIB_FED.AsFloat +
    dados.qryNFCE_MTRIB_IMP.AsFloat + dados.qryNFCE_MTRIB_EST.AsFloat +
    dados.qryNFCE_MTRIB_MUN.AsFloat;

    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Text :=
      'SELECT COALESCE(TOTAL_IBS, 0)+COALESCE(TOTAL_CBS, 0)+COALESCE(TOTAL_IS, 0) '+
      'AS TOTAL_REFORMA '+
      'FROM NFCE_MASTER WHERE FK_VENDA = :FK_VENDA';
    dados.qryConsulta.Params[0].AsInteger := qryVendaCODIGO.Value;
    dados.qryConsulta.Open;
    
    vTotalReforma := 0.0;
    if not dados.qryConsulta.IsEmpty then
      vTotalReforma := dados.qryConsulta.FieldByName('TOTAL_REFORMA').AsFloat;
      
    vTotalGeralTributos := vTotalTributosAtuais + vTotalReforma;

    if vTotalGeralTributos > 0 then
    begin
      vPercTributos := (vTotalGeralTributos / dados.qryNFCE_MTOTAL.AsFloat) * 100;
      vInfoComplementar := 'Val.Aprox.Tributos R$ ' +
        FormatFloat('0.00', vTotalGeralTributos) +
        ' ( ' + FormatFloat('0.00', vPercTributos) + '%)';

      if vTotalReforma > 0 then
        vInfoComplementar := vInfoComplementar + sLineBreak +
          'IBS/CBS/IS R$ ' + FormatFloat('0.00', vTotalReforma);

      vInfoComplementar := vInfoComplementar + sLineBreak + 'Fonte: IBPT/empresometro.com.br';

    end;

    if vTotalReforma > 0 then
      vInfoComplementar := vInfoComplementar + sLineBreak +
        'Documento preparado para Reforma Tributária (LC 214/2025)';

    ConfigurarURLConsultaPorUF();

    if (dados.qryTerminalTIPOIMPRESSORA.Value = '1') or
       (dados.qryTerminalTIPOIMPRESSORA.Value = '2') then
    begin
      dmNFe.ACBrNFe.DANFE.vTribFed := dados.qryNFCE_MTRIB_FED.AsFloat +
        dados.qryNFCE_MTRIB_IMP.AsFloat;
      dmNFe.ACBrNFe.DANFE.vTribEst := dados.qryNFCE_MTRIB_EST.AsFloat;
      dmNFe.ACBrNFe.DANFE.vTribMun := dados.qryNFCE_MTRIB_MUN.AsFloat;
    end;

    with dmNFe.ACBrNFe.NotasFiscais.Items[0].NFe.InfAdic do
    begin
      if voffline then
        infCpl := 'NFCe EMITIDA EM MODO DE CONTINGÊNCIA - MOTIVO: SEM INTERNET' + sLineBreak +
                  dados.qryNFCE_MOBSERVACOES.Value
      else
        infCpl := dados.qryNFCE_MOBSERVACOES.Value + sLineBreak +
                  dados.qryEmpresaOBSNFCE.Value;

      infCpl := vInfoComplementar + sLineBreak +
                'OPERADOR: ' + dados.vUsuario + sLineBreak +
                'VENDEDOR: ' + qryVendaVIRTUAL_VENDEDOR.AsString + sLineBreak +
                dados.qryEmpresaOBSNFCE.AsString + sLineBreak + infCpl;

      infAdFisco := vMsg;
    end;

end;

procedure TfrmFechaVenda.ConfigurarURLConsultaPorUF();
begin
  //
end;

procedure TfrmFechaVenda.CalcularTotaisIBSCBS();
var
  vTotalIBSUF, vTotalIBSMun, vTotalCBS, vTotalIS: Extended;
begin
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT ' +
    'SUM(COALESCE(VALOR_IBS_UF, 0)) AS TOTAL_IBS_UF, ' +
    'SUM(COALESCE(VALOR_IBS_MUN, 0)) AS TOTAL_IBS_MUN, ' +
    'SUM(COALESCE(VALOR_CBS, 0)) AS TOTAL_CBS, ' +
    'SUM(COALESCE(VALOR_IS, 0)) AS TOTAL_IS ' +
    'FROM NFCE_DETALHE ' +
    'WHERE FKVENDA = :FK_VENDA';
  dados.qryConsulta.Params[0].AsInteger := dados.qryNFCE_MCODIGO.Value;
  dados.qryConsulta.Open;
  vTotalIBSUF := dados.qryConsulta.FieldByName('TOTAL_IBS_UF').AsFloat;
  vTotalIBSMun := dados.qryConsulta.FieldByName('TOTAL_IBS_MUN').AsFloat;
  vTotalCBS := dados.qryConsulta.FieldByName('TOTAL_CBS').AsFloat;
  vTotalIS := dados.qryConsulta.FieldByName('TOTAL_IS').AsFloat;
  dados.qryExecute.Close;
  dados.qryExecute.SQL.Text :=
    'UPDATE NFCE_MASTER SET ' +
    'TOTAL_IBS_UF = :IBS_UF, ' +
    'TOTAL_IBS_MUN = :IBS_MUN, ' +
    'TOTAL_CBS = :CBS, ' +
    'TOTAL_IS = :IS ' +
    'WHERE FK_VENDA = :FK_VENDA';
  DADOS.qryExecute.Params[0].AsFloat := vTotalIBSUF;
  DADOS.qryExecute.Params[1].AsFloat := vTotalIBSMun;
  DADOS.qryExecute.Params[2].AsFloat := vTotalCBS;
  DADOS.qryExecute.Params[3].AsFloat := vTotalIS;
  DADOS.qryExecute.Params[4].AsInteger := qryVendaCODIGO.Value;
  DADOS.qryExecute.ExecSQL;

end;
{
procedure TfrmFechaVenda.CalcularTotaisViaSQL(const ANFeID: Integer);
var
  Q, U: TFDQuery;
  vSUBTOTAL, vBIPI, vBICMS, vBICMSST, vBPIS, vBCOF, vVLIPI, vVLICMS,
  vVLFCPST, vVLICMSST, vVLPIS, vVLCOF, vDESON, vFRETE, vSEGURO, vOUTROS,
  vDESC, vTMUN, vTEST, vTFED, vTIMP, vTOTAL: Double;
begin
  Q := TFDQuery.Create(nil);
  U := TFDQuery.Create(nil);
  try
    Q.Connection := Dados.Conexao;
    U.Connection := Dados.Conexao;

    Q.SQL.Text :=
      'select '+
      '  coalesce(sum(TOTAL),0)               as SUBTOTAL, '+
      '  coalesce(sum(BASE_IPI),0)            as BIPI, '+
      '  coalesce(sum(BASE_ICMS),0)           as BICMS, '+
      '  coalesce(sum(BASE_ICMS_ST),0)        as BICMSST, '+
      '  coalesce(sum(BASE_PIS_ICMS),0)       as BPIS, '+
      '  coalesce(sum(BASE_COFINS_ICMS),0)    as BCOF, '+
      '  coalesce(sum(VALOR_IPI),0)           as VLIPI, '+
      '  coalesce(sum(VALOR_ICMS),0)          as VLICMS, '+
      '  coalesce(sum(VALOR_FCP_ST),0)        as VLFCPST, '+
      '  coalesce(sum(VALOR_ICMS_ST),0)       as VLICMSST, '+
      '  coalesce(sum(VALOR_PIS_ICMS),0)      as VLPIS, '+
      '  coalesce(sum(VALOR_COFINS_ICMS),0)   as VLCOF, '+
      '  coalesce(sum(VICMSDESON),0)          as DESON, '+
      '  coalesce(sum(FRETE),0)               as FRETE, '+
      '  coalesce(sum(SEGURO),0)              as SEGURO, '+
      '  coalesce(sum(OUTROS),0)              as OUTROS, '+
      '  coalesce(sum(DESCONTO),0)            as VDESC, '+
      '  coalesce(sum(TRIB_MUN),0)            as TMUN, '+
      '  coalesce(sum(TRIB_EST),0)            as TEST, '+
      '  coalesce(sum(TRIB_FED),0)            as TFED, '+
      '  coalesce(sum(TRIB_IMP),0)            as TIMP '+
      'from NFE_DETALHE where FKNFE = :ID';
    Q.ParamByName('ID').AsInteger := ANFeID;
    Q.Open;

    vSUBTOTAL := Q.FieldByName('SUBTOTAL').AsFloat;
    vBIPI     := Q.FieldByName('BIPI').AsFloat;
    vBICMS    := Q.FieldByName('BICMS').AsFloat;
    vBICMSST  := Q.FieldByName('BICMSST').AsFloat;
    vBPIS     := Q.FieldByName('BPIS').AsFloat;
    vBCOF     := Q.FieldByName('BCOF').AsFloat;
    vVLIPI    := Q.FieldByName('VLIPI').AsFloat;
    vVLICMS   := Q.FieldByName('VLICMS').AsFloat;
    vVLFCPST  := Q.FieldByName('VLFCPST').AsFloat;
    vVLICMSST := Q.FieldByName('VLICMSST').AsFloat;
    vVLPIS    := Q.FieldByName('VLPIS').AsFloat;
    vVLCOF    := Q.FieldByName('VLCOF').AsFloat;
    vDESON    := Q.FieldByName('DESON').AsFloat;
    vFRETE    := Q.FieldByName('FRETE').AsFloat;
    vSEGURO   := Q.FieldByName('SEGURO').AsFloat;
    vOUTROS   := Q.FieldByName('OUTROS').AsFloat;
    vDESC     := Q.FieldByName('VDESC').AsFloat;
    vTMUN     := Q.FieldByName('TMUN').AsFloat;
    vTEST     := Q.FieldByName('TEST').AsFloat;
    vTFED     := Q.FieldByName('TFED').AsFloat;
    vTIMP     := Q.FieldByName('TIMP').AsFloat;

    // mesmo cálculo que você usa no uNFeNew.CalculaTotais
    vTOTAL :=
      (vSUBTOTAL + vVLIPI + vFRETE + vOUTROS + vSEGURO + vVLICMSST + vVLFCPST)
      - vDESC - vDESON;

    if not Dados.Conexao.InTransaction then
      Dados.Conexao.StartTransaction;
    try
      U.SQL.Text :=
        'update NFE_MASTER set '+
        ' SUBTOTAL=:SUBTOTAL, BASE_IPI=:BIPI, BASEICMS=:BICMS, '+
        ' BASE_ICMS_ST=:BICMSST, BASEICMSPIS=:BPIS, BASEICMSCOF=:BCOF, '+
        ' TOTAL_IPI=:VLIPI, TOTALICMS=:VLICMS, VALOR_ICMS_ST=:VLICMSST, '+
        ' VFCP_ST=:VLFCPST, TOTALICMSPIS=:VLPIS, TOTALICMSCOFINS=:VLCOF, '+
        ' DESCONTO=:VDESC, OUTROS=:OUTROS, FRETE=:FRETE, SEGURO=:SEGURO, '+
        ' TOTAL_DESONERACAO=:DESON, '+
        ' TRIB_MUN=:TMUN, TRIB_EST=:TEST, TRIB_FED=:TFED, TRIB_IMP=:TIMP, '+
        ' TOTAL=:TOTAL '+
        'where CODIGO=:ID';
      U.ParamByName('SUBTOTAL').AsFloat := vSUBTOTAL;
      U.ParamByName('BIPI').AsFloat     := vBIPI;
      U.ParamByName('BICMS').AsFloat    := vBICMS;
      U.ParamByName('BICMSST').AsFloat  := vBICMSST;
      U.ParamByName('BPIS').AsFloat     := vBPIS;
      U.ParamByName('BCOF').AsFloat     := vBCOF;
      U.ParamByName('VLIPI').AsFloat    := vVLIPI;
      U.ParamByName('VLICMS').AsFloat   := vVLICMS;
      U.ParamByName('VLICMSST').AsFloat := vVLICMSST;
      U.ParamByName('VLFCPST').AsFloat  := vVLFCPST;
      U.ParamByName('VLPIS').AsFloat    := vVLPIS;
      U.ParamByName('VLCOF').AsFloat    := vVLCOF;
      U.ParamByName('VDESC').AsFloat    := vDESC;
      U.ParamByName('OUTROS').AsFloat   := vOUTROS;
      U.ParamByName('FRETE').AsFloat    := vFRETE;
      U.ParamByName('SEGURO').AsFloat   := vSEGURO;
      U.ParamByName('DESON').AsFloat    := vDESON;
      U.ParamByName('TMUN').AsFloat     := vTMUN;
      U.ParamByName('TEST').AsFloat     := vTEST;
      U.ParamByName('TFED').AsFloat     := vTFED;
      U.ParamByName('TIMP').AsFloat     := vTIMP;
      U.ParamByName('TOTAL').AsFloat    := vTOTAL;
      U.ParamByName('ID').AsInteger     := ANFeID;
      U.ExecSQL;

      Dados.Conexao.Commit;
    except
      if Dados.Conexao.InTransaction then
        Dados.Conexao.Rollback;
      raise;
    end;
  finally
    Q.Free;
    U.Free;
  end;

end;
}
procedure TfrmFechaVenda.ValidarRegrasReformaTributaria();
begin
if DeterminarFatoGeradorMunicipio() = 0 then
    raise Exception.Create('Município do fato gerador do IBS deve ser informado');
  // Verifica se há itens e se buscar alíquotas funcionou para todos
  dados.qryNFCE_D.First;
  if dados.qryNFCE_D.IsEmpty then
    raise Exception.Create('Não há itens para calcular IBS/CBS.');
  // Para cada item, tenta obter alíquotas — se faltar, aborta
  {while not dados.qryNFCE_D.Eof do
  begin
    if not BuscarAliquotaIBSCBS(
         dados.qryNFCE_DID_PRODUTO.Value,
         DeterminarUFDestino(), // ou vUFDestino que você já tem
         DummyAliqIBSUF, DummyAliqIBSMun, DummyAliqCBS,
         DummyCSTIBS, DummyCClassTrib) then
      raise Exception.CreateFmt('Erro ao buscar alíquotas IBS/CBS para o produto %d',
        [dados.qryNFCE_DID_PRODUTO.Value]);
    dados.qryNFCE_D.Next;
  end; }
  // Calcular e validar totais
  CalcularTotaisIBSCBS();
  // Garante que os totais calculados foram gravados e não são negativos
  if dados.qryConsulta.FieldByName('TOTAL_IBS_UF').AsFloat < 0 then
    raise Exception.Create('Total IBS UF inválido.');
  if dados.qryConsulta.FieldByName('TOTAL_IBS_MUN').AsFloat < 0 then
    raise Exception.Create('Total IBS MUN inválido.');
  if dados.qryConsulta.FieldByName('TOTAL_CBS').AsFloat < 0 then
    raise Exception.Create('Total CBS inválido.');
  // Se necessário, aqui poderia ser chamada rotina que prepara informações complementares
  // ConfigurarInformacoesComplementaresReforma(vMsg);
end;


function TfrmFechaVenda.ValidarTipoPessoa(
  const pIDCliente: string): TTipoPessoa;
var
  lQryValidarPessoa: TFDQuery;
  lTipo: string;
begin
  Result := TTipoPessoa.CPF;

  lQryValidarPessoa := TFDQuery.Create(nil);
  try
    lQryValidarPessoa.Connection := dados.Conexao;
    lQryValidarPessoa.SQL.Add('select tipo from pessoa ');
    lQryValidarPessoa.SQL.Add('where codigo = :codigo');
    lQryValidarPessoa.Params[0].AsInteger := pIDCliente.ToInteger;
    lQryValidarPessoa.Active := True;

    lTipo := lQryValidarPessoa.FieldByName('tipo').AsString;
    if lTipo = 'JURÍDICA' then
      Result := TTipoPessoa.CNPJ;
  finally
    lQryValidarPessoa.Free;
  end;
end;

procedure TfrmFechaVenda.ValidarCoerenciaIBSCBSNFCe();
begin
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT ND.ITEM, ND.CST_IBS_CBS, ND.VALOR_IBS, ND.VALOR_CBS, P.DESCRICAO ' +
    'FROM NFCE_DETALHE ND ' +
    'INNER JOIN PRODUTO P ON P.CODIGO = ND.ID_PRODUTO ' +
    'WHERE ND.FKVENDA = :FK_VENDA';
  dados.qryConsulta.Params[0].AsInteger := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  dados.qryConsulta.First;
  {while not dados.qryConsulta.Eof do
  begin
    var vCST := dados.qryConsulta.FieldByName('CST_IBS_CBS').AsString;
    var vValorIBS := dados.qryConsulta.FieldByName('VALOR_IBS').AsFloat;
    var vValorCBS := dados.qryConsulta.FieldByName('VALOR_CBS').AsFloat;
    var vItem := dados.qryConsulta.FieldByName('ITEM').AsInteger;
    var vProduto := dados.qryConsulta.FieldByName('DESCRICAO').AsString;

    case vCST of
      001: begin // Tributado
        if (vValorIBS = 0) and (vValorCBS = 0) then
        begin
          LogSistema('IBS_CBS',
            Format('Item %d (%s): CST 001 sem valores IBS/CBS', [vItem, vProduto]));
        end;
      end;

      010: begin // Isento
        if (vValorIBS > 0) or (vValorCBS > 0) then
        begin
          LogSistema('IBS_CBS',
            Format('Item %d (%s): CST 010 (isento) com valores IBS/CBS', [vItem, vProduto]));
        end;
      end;

      040: begin // Não tributado
        if (vValorIBS > 0) or (vValorCBS > 0) then
        begin
          LogSistema('IBS_CBS',
            Format('Item %d (%s): CST 040 (não tributado) com valores IBS/CBS', [vItem, vProduto]));
        end;
      end;
    end;

    dados.qryConsulta.Next;
  end;     }
end;

function TfrmFechaVenda.ValidarDestinatario_FP(Erros: TStrings): Boolean;
var
  DS: TDataSet;
  IsContrib, Tentativas, Resp: Integer;

  procedure RecarregarCliente;
  begin
    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Text := 'select * from PESSOA where CODIGO = :COD';
    dados.qryConsulta.ParamByName('COD').AsInteger := qryVendaID_CLIENTE.AsInteger;
    dados.qryConsulta.Open;
  end;

  procedure MontarErros;
  begin
    Erros.Clear;
    if DS.IsEmpty then
    begin
      Erros.Add('- Cliente não localizado');
      Exit;
    end;

    if Trim(DS.FieldByName('RAZAO').AsString) = '' then
      Erros.Add('- Nome/Razão Social do destinatário');

    if (Trim(TiraPontos(DS.FieldByName('CNPJ').AsString)) = '') and
       (Trim(TiraPontos(DS.FieldByName('CPF').AsString))  = '') then
      Erros.Add('- CNPJ ou CPF do destinatário');

    IsContrib := DS.FieldByName('ISENTO').AsInteger; // 0=Contrib, 1=Isento, 2=Não contrib
    if (IsContrib = 0) and (Trim(DS.FieldByName('IE').AsString) = '') then
      Erros.Add('- IE do destinatário (contribuinte)');

    if Trim(DS.FieldByName('ENDERECO').AsString) = '' then Erros.Add('- Logradouro do destinatário');
    if Trim(DS.FieldByName('NUMERO').AsString)   = '' then Erros.Add('- Número do destinatário');
    if Trim(DS.FieldByName('BAIRRO').AsString)   = '' then Erros.Add('- Bairro do destinatário');
    if DS.FieldByName('CODMUN').AsInteger = 0 then Erros.Add('- Código IBGE do município do destinatário');
    if Trim(DS.FieldByName('MUNICIPIO').AsString) = '' then Erros.Add('- Município (nome) do destinatário');
    if Trim(DS.FieldByName('UF').AsString)        = '' then Erros.Add('- UF do destinatário');
    if StrToIntDef(TiraPontos(DS.FieldByName('CEP').AsString), 0) = 0 then
      Erros.Add('- CEP do destinatário');
  end;

begin
  Result := False;

  RecarregarCliente;
  DS := dados.qryConsulta;

  Tentativas := 0;
  repeat
    Inc(Tentativas);
    MontarErros;

    if Erros.Count = 0 then
      Exit(True);

    Resp := Application.MessageBox(
      PWideChar('Pendências no cadastro do cliente:' + sLineBreak + sLineBreak +
                Erros.Text + sLineBreak +
                'Deseja abrir o cadastro do cliente agora para corrigir?'),
      'Validação do Cliente', MB_ICONWARNING or MB_YESNO);

    if Resp = IDYES then
    begin
      AbrirCadastroClienteFP;
      RecarregarCliente;
    end
    else
      Exit(False);

  until Tentativas >= 3;

  MontarErros;
  Result := Erros.Count = 0;
  if not Result then
    ShowMessage('Ainda há pendências no cadastro do cliente.' + sLineBreak + sLineBreak + Erros.Text);

end;

function TfrmFechaVenda.ValidarEmitente_FP(Erros: TStrings): Boolean;
begin
  Erros.Clear;
  with dados.qryEmpresa do
  begin
    if Trim(TiraPontos(FieldByName('CNPJ').AsString)) = '' then Erros.Add('- CNPJ do emitente');
    if Trim(FieldByName('RAZAO').AsString) = '' then Erros.Add('- Razão Social do emitente');
    if Trim(FieldByName('ENDERECO').AsString) = '' then Erros.Add('- Logradouro do emitente');
    if Trim(FieldByName('NUMERO').AsString) = '' then Erros.Add('- Número do emitente');
    if Trim(FieldByName('BAIRRO').AsString) = '' then Erros.Add('- Bairro do emitente');
    if FieldByName('ID_CIDADE').AsInteger = 0 then Erros.Add('- Código IBGE do município do emitente');
    if Trim(FieldByName('CIDADE').AsString) = '' then Erros.Add('- Município (nome) do emitente');
    if Trim(FieldByName('UF').AsString) = '' then Erros.Add('- UF do emitente');
    if StrToIntDef(TiraPontos(FieldByName('CEP').AsString), 0) = 0 then Erros.Add('- CEP do emitente');
  end;
  Result := Erros.Count = 0;
end;

procedure TfrmFechaVenda.ValidarOperacaoEspecialNFCe();
begin
  //
end;

procedure TfrmFechaVenda.ConfigurarPagamento;
begin
  qrpg.Close;
  qrpg.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrpg.Open;

  PreencherPagamentoNFCe(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe);
end;

function TfrmFechaVenda.ValidarAntesDeGerarNFe_FP: Boolean;
var
  L: TStringList;
begin
  L := TStringList.Create;
  try
    L.Clear;
    if not ValidarEmitente_FP(L) then
    begin
      ShowMessage('Pendências no cadastro da EMPRESA (emitente):' + sLineBreak + sLineBreak + L.Text);
      Exit(False);
    end;

    L.Clear;
    if not ValidarDestinatario_FP(L) then
    begin
      if L.Count > 0 then
        ShowMessage('Pendências no cadastro do CLIENTE (destinatário):' + sLineBreak + sLineBreak + L.Text);
      Exit(False);
    end;

    Result := True;
  finally
    L.Free;
  end;

end;

function TfrmFechaVenda.ValidarCFOP(CFOP, UFEmitente, UFDestinatario: string): Boolean;
begin
  Result := True;

  if Length(CFOP) <> 4 then
  begin
    Result := False;
    Exit;
  end;
end;

procedure TfrmFechaVenda.DeterminarTipoNota(var vTipoNotaCredito, vTipoNotaDebito: string);
begin
  vTipoNotaCredito := '';
  vTipoNotaDebito := '';

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text :=
    'SELECT TIPO_VENDA, VENDA_DEVOLVIDA FROM VENDAS_MASTER WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].AsInteger := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  if not dados.qryConsulta.IsEmpty then
  begin
    if dados.qryConsulta.FieldByName('TIPO_VENDA').AsString = 'VN' then
    begin
    
    end else
    if dados.qryConsulta.FieldByName('TIPO_VENDA').AsString = 'DV' then
    begin
      vTipoNotaCredito := '1';
    end;

    if dados.qryConsulta.FieldByName('VENDA_DEVOLVIDA').AsString = 'S' then
    begin
      vTipoNotaCredito := '1';
    end;
    
    
  end;
end;

procedure TfrmFechaVenda.GerarNFe(NumNFe: String);
Var
  vICMSIntra, vICMSInter, vDifal: extended;
  vFatoGeradorMunicipio: integer;
  vMsg, vCSTIBS, vCClassTrib: string;
  FTOTALDESON: Extended;
  LTipoOperacao: TTipoOperacao;
begin
    totalIS := 0;  totalBCIBSCBS := 0;  totalIBS  := 0;  totalvCredPres := 0;
  totalCredPresCondSus  := 0;   totalDifUF := 0;   totalDevTribUF := 0;   totalIBSUF := 0;
  totalIBSMun := 0;   totalDifMun := 0;   totalDevTribMun := 0;
  totalCBSDif := 0;    totalCBSDevTrib := 0;   totalCBS := 0;   totalCBSCredPres := 0;  totalCBSCredPresCondSus := 0;
  totalIBSMono := 0;  totalCBSMono := 0;  totalIBSMonoReten := 0;   totalCBSMonoReten := 0;  totalIBSMonoRet := 0;
  totalCBSMonoRet := 0;   totalIBSEstCred := 0;   totalCBSEstCred := 0;   totalIBSCBSISNF := 0;

  DmNFe.ACBrNFe.NotasFiscais.Clear;
  NotaF := DmNFe.ACBrNFe.NotasFiscais.Add;

  FTOTALDESON := 0;
  vFatoGeradorMunicipio := DeterminarFatoGeradorMunicipio;
  if vFatoGeradorMunicipio > 0 then
  begin
    Dados.qryExecute.Close;
    Dados.qryExecute.SQL.Text :=
      'UPDATE NFE_MASTER SET CMUN_FG_IBS = :CMUN WHERE FKVENDA = :FK_VENDA';
    Dados.qryExecute.Params[0].AsInteger := vFatoGeradorMunicipio;
    Dados.qryExecute.Params[1].AsInteger := qryVendaCODIGO.Value;
    Dados.qryExecute.ExecSQL;
  end;

  Nota_Ide(NumNFe);
  Nota_Emitente;
  Nota_Destinatario;

  QRYNFE_D.First;

  while not QRYNFE_D.Eof do
  begin
    try

      Produto := NotaF.NFe.Det.Add;
      Nota_Produto;
      Nota_Produto_Adicionais;
      Nota_Produto_Combustiveis;
      Nota_Produto_Lei_Transparencia;
      Nota_Produto_Zera_Impostos;

      if ValidarNCMComReformaTributaria(QRYNFE_D.FieldByName('ID_PRODUTO').Value, vCSTIBS, vCClassTrib) = '' then
        raise Exception.Create('NCM não encontrado para o produto: ' +
                                  QRYNFE_D.FieldByName('DESCRICAO').AsString);

      Nota_Produto_Desoneracao(FTOTALDESON);
      Nota_Produto_CST;
      Nota_Produto_Icms_Retido;
      Nota_Produto_ICMS_ST;
      Nota_Produto_Icms_diferido;
      Nota_Produto_Icms_Partilha;
      Nota_Produto_ICMS;
      Nota_Produto_CST_IPI;
      Nota_produto_IPI;
      Nota_produto_Pis;
      Nota_Produto_Cofins;

    //  IntegraReforma(qryProdutoNCM.Value, Dados.qryEmpresaUF.AsString,Dados.qryEmpresaID_CIDADE.AsInteger,qryItemTOTAL.AsFloat, Date, LTipoOperacao, qryProdutoCFOP.Value);


      ConfigurarIBSCBSNFe(Produto);

      FTotal_vIBSUF := FTotal_vIBSUF + produto.Imposto.IBSCBS.gIBSCBS.gIBSUF.vIBSUF;
      FTotal_vIBSMun := FTotal_vIBSMun + produto.Imposto.IBSCBS.gIBSCBS.gIBSMun.vIBSMun;
      FTotal_vCBS := FTotal_vCBS + produto.Imposto.IBSCBS.gIBSCBS.gCBS.vCBS;
      FTotal_vIBS := FTotal_vIBS + produto.Imposto.IBSCBS.gIBSCBS.vIBS;

      FTotalBC_IBSCBS := FTotalBC_IBSCBS + produto.Imposto.IBSCBS.gIBSCBS.vBC;

      FTotalBC    := FTotalBC + produto.Imposto.ICMS.vBC;
      FTotalICMS  := FTotalICMS + produto.Imposto.ICMS.vICMS;
      FTotalBCST  := FTotalBCST + produto.Imposto.ICMS.vBCST;
      FTotalST    := FTotalST + produto.Imposto.ICMS.vICMSST;
      FTotalFCP   := FTotalFCP + produto.Imposto.ICMS.vFCP;
      FTotalFCPST := FTotalFCPST + produto.Imposto.ICMS.vFCPST;

      FTotalPIS    := FTotalPIS + produto.Imposto.PIS.vPIS;
      FTotalCOFINS := FTotalCOFINS + produto.Imposto.COFINS.vCOFINS;

      var vItemTotal: Currency;
      vItemTotal := produto.Prod.vProd;
      vItemTotal := vItemTotal - produto.Prod.vDesc;
      vItemTotal := vItemTotal + produto.Prod.vFrete;
      vItemTotal := vItemTotal + produto.Prod.vSeg;
      vItemTotal := vItemTotal + produto.Prod.vOutro;
      vItemTotal := vItemTotal + produto.Imposto.ICMS.vICMSST;
      vItemTotal := vItemTotal + produto.Imposto.ICMS.vFCPST;
      FTotalNotaCalculado := FTotalNotaCalculado + vItemTotal;

      Nota_Produto_Complementar;
      QRYNFE_D.Next;

    except
      on e: Exception do
       ShowMessage('erro no cadastro de produto' + sLineBreak +
        'Item:' + QRYNFE_DITEM.AsString+
        sLineBreak+ e.Message);
      else
      raise ;
    end;
  end;
  Nota_total;
//  totalizarReforma(TotaisIS,totaisBCIBSCBS,totaisIBS ,totaisvCredPres,
//  totaisCredPresCondSus , totaisDifUF, totaisDevTribUF, totaisIBSUF,
//  totaisIBSMun, totaisDifMun, totaisDevTribMun,
//  totaisCBSDif,  totaisCBSDevTrib, totaisCBS, totaisCBSCredPres,totaisCBSCredPresCondSus,
//  totaisIBSMono,totaisCBSMono,totaisIBSMonoReten, totaisCBSMonoReten,totaisIBSMonoRet,
//  totaisCBSMonoRet, totaisIBSEstCred, totaisCBSEstCred, totaisIBSCBSISNF);

  Nots_Total_Lei_Transparencia;
  Nota_Total_Partilha;
  //Nota_Transportadora;
  Nota_Bahia;
  Nota_Volume;
  Nota_Pagamento;
  Nota_Duplicta;
  Nota_Responsavel;
  Notas_Adicionais;
  DmNFe.ACBrNFe.NotasFiscais.GerarNFe;
  Nota_Finaliza_NFe;

end;

procedure TfrmFechaVenda.Zera_ICMS_Simples_Nacional;
begin
    if Dados.qryEmpresaCRT.Value = 1 then
    // empresa do simples nacional
    begin
        QRYNFE_DALIQ_ICMS.AsFloat := 0;
        QRYNFE_DBASE_ICMS.AsFloat := 0;
        QRYNFE_DVALOR_ICMS.AsFloat := 0;
    end;
end;

procedure TfrmFechaVenda.CalculaCOFINS;
begin

  QRYNFE_DBASE_COFINS_ICMS.Value := QRYNFE_DTOTAL.AsFloat;
  QRYNFE_DVALOR_COFINS_ICMS.Value :=
    SimpleRoundTo(QRYNFE_DTOTAL.AsFloat * QRYNFE_DALIQ_COFINS_ICMS.AsFloat
    / 100, -2);
end;

procedure TfrmFechaVenda.Calcula_PIS;
begin
  QRYNFE_DBASE_PIS_ICMS.Value := QRYNFE_DTOTAL.AsFloat;
  QRYNFE_DVALOR_PIS_ICMS.Value :=
    SimpleRoundTo(QRYNFE_DTOTAL.AsFloat * QRYNFE_DALIQ_PIS_ICMS.AsFloat /
    100, -2);
end;

procedure TfrmFechaVenda.Calcula_IPI;
begin
  if QRYNFE_MFINALIDADE.Value = '3' then
    exit;

  QRYNFE_DBASE_IPI.Value := QRYNFE_DTOTAL.AsFloat;
  QRYNFE_DVALOR_IPI.Value := SimpleRoundTo(QRYNFE_DTOTAL.AsFloat *
    QRYNFE_DALIQ_IPI.AsFloat / 100, -2);
end;

procedure TfrmFechaVenda.Calcula_ICMS_Proprio_Reducao;
var
  pRedBC, vBC, pICMS, vICMS: extended;
begin

  if QRYNFE_MFINALIDADE.Value = '3' then
    exit;

  if (Pos('20', QRYNFE_DCST.Value) > 0) or (Pos('90', QRYNFE_DCST.Value) > 0) or
    (Pos('900', QRYNFE_DCSOSN.Value) > 0) then
  begin

    pRedBC := 0;
    vBC := 0;
    pICMS := 0;
    vICMS := 0;

    pRedBC := QRYNFE_DVIRTUAL_REDUCAO.AsFloat;

    if QRYNFE_MCONSUMIDOR_FINAL.Value = 'S' then
      vBC := (QRYNFE_DTOTAL.AsFloat + QRYNFE_DVALOR_IPI.AsFloat +
        QRYNFE_DSEGURO.AsFloat + QRYNFE_DFRETE.AsFloat - QRYNFE_DDESCONTO.AsFloat)
        * (1 - (pRedBC / 100))
    else
      vBC := (QRYNFE_DTOTAL.AsFloat + QRYNFE_DSEGURO.AsFloat +
        QRYNFE_DFRETE.AsFloat - QRYNFE_DDESCONTO.AsFloat) * (1 - (pRedBC / 100));

    pICMS := QRYNFE_DALIQ_ICMS.AsFloat;

    vICMS := (vBC * pICMS) / 100;

    QRYNFE_DBASE_ICMS.AsFloat := vBC;
    QRYNFE_DVALOR_ICMS.AsFloat := vICMS;

  end;

end;

procedure TfrmFechaVenda.Calcula_Icms_Proprio;
begin

  if QRYNFE_MFINALIDADE.Value = '3' then
    exit;

  if (Pos('00', QRYNFE_DCST.Value) > 0) or (Pos('10', QRYNFE_DCST.Value) > 0) or
    (Pos('70', QRYNFE_DCST.Value) > 0) or (Pos('90', QRYNFE_DCST.Value) > 0) then
  begin

    if QRYNFE_MCONSUMIDOR_FINAL.Value = 'S' then
      QRYNFE_DBASE_ICMS.Value := QRYNFE_DTOTAL.Value + QRYNFE_DVALOR_IPI.AsFloat +
        QRYNFE_DSEGURO.AsFloat + QRYNFE_DFRETE.AsFloat - QRYNFE_DDESCONTO.AsFloat
    else
      QRYNFE_DBASE_ICMS.Value := QRYNFE_DTOTAL.Value + QRYNFE_DSEGURO.AsFloat +
        QRYNFE_DFRETE.AsFloat - QRYNFE_DDESCONTO.AsFloat;

    QRYNFE_DVALOR_ICMS.Value := SimpleRoundTo(QRYNFE_DBASE_ICMS.AsFloat *
      QRYNFE_DALIQ_ICMS.AsFloat / 100, -2);

  end;

end;

procedure TfrmFechaVenda.ZeraImpostos;
begin
  if QRYNFE_DALIQ_ICMS.AsFloat = 0 then
  begin
    QRYNFE_DBASE_ICMS.AsFloat := 0;
    QRYNFE_DVALOR_ICMS.AsFloat := 0;
  end;

  if QRYNFE_DALIQ_PIS_ICMS.AsFloat = 0 then
  begin
    QRYNFE_DBASE_PIS_ICMS.AsFloat := 0;
    QRYNFE_DVALOR_PIS_ICMS.AsFloat := 0;
  end;

  if QRYNFE_DALIQ_COFINS_ICMS.AsFloat = 0 then
  begin
    QRYNFE_DBASE_COFINS_ICMS.AsFloat := 0;
    QRYNFE_DVALOR_COFINS_ICMS.AsFloat := 0;
  end;

  if QRYNFE_DALIQ_IPI.AsFloat = 0 then
  begin
    QRYNFE_DBASE_IPI.AsFloat := 0;
    QRYNFE_DVALOR_IPI.AsFloat := 0;
  end;
end;

procedure TfrmFechaVenda.Nota_Finaliza_NFe;
begin
  if not(QRYNFE_M.State in dsEditModes) then
    QRYNFE_M.Edit;
  QRYNFE_MCHAVE.Value :=
    copy(DmNFe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.Id, 4, 100);
  QRYNFE_MXML.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0].XML;
  QRYNFE_M.Post;
  Dados.Conexao.CommitRetaining;

end;

procedure TfrmFechaVenda.Notas_Adicionais;
var
  ObsCredito: string;
  ValorCredito: extended;
begin
  ObsCredito := '';
  if Dados.qryEmpresaALIQUOTA_SIMPLES.AsFloat > 0 then
  begin
    ValorCredito := CalculaCredito;
    if ValorCredito > 0 then
    begin
      if not(Dados.qryEmpresaALIQUOTA_SIMPLES.AsFloat > 0) then
        raise exception.Create
          ('Informe a aliquota do simples no cadastro de empresa!');

      ObsCredito := 'PERMITE O APROVEITAMENTO DE CRÉDITO NO VALOR DE ' +
        FormatFloat(' R$ ,0.00',
        ((ValorCredito * Dados.qryEmpresaALIQUOTA_SIMPLES.AsFloat) / 100)) +
        ' CORRESPONDENTE A ALÍQUOTA DE ' + FormatFloat('0.00%',
        Dados.qryEmpresaALIQUOTA_SIMPLES.AsFloat) +
        ' NOS TERMOS DO ARTIGO 23 DA LC 123';
    end;

  end;

  if qryNFE_MFINALIDADE.Value = '3' then
    NotaF.NFe.InfAdic.infCpl := qryNFE_MOBSCONTRIBUINTE.Value + sLineBreak +
      NotaPlaca
  else
    NotaF.NFe.InfAdic.infCpl := ObsCredito +
      ' Fonte IBPT - Valor Aprox.Tributos R$' + FormatFloat(',0.00',
      qryNFE_MTRIB_MUN.AsFloat + qryNFE_MTRIB_EST.AsFloat +
      qryNFE_MTRIB_FED.AsFloat + qryNFE_MTRIB_IMP.AsFloat) + sLineBreak +
      qryNFE_MOBSCONTRIBUINTE.Value + sLineBreak + NotaPlaca;

  NotaF.NFe.InfAdic.infAdFisco := qryNFE_MOBSFISCO.Value;

  NotaF.NFe.compra.xNEmp := '';
  NotaF.NFe.compra.xPed := qryNFE_MNPEDIDO.Value;
  NotaF.NFe.compra.xCont := '';

  if qryCliente.FieldByName('TIPO').AsString = 'ESTRANGEIRO' then begin
    NotaF.NFe.exporta.UFSaidaPais := qryNFE_M.FieldByName('EXPORTA_UFSAIDAPAIS').AsString;
    NotaF.NFe.exporta.xLocExporta := qryNFE_M.FieldByName('EXPORTA_XLOCEXPORTA').AsString;
    NotaF.NFe.exporta.xLocDespacho := qryNFE_M.FieldByName('EXPORTA_XLOCDESPACHO').AsString;
  end;
end;

function TfrmFechaVenda.NotaPlaca: String;
begin
  result := '';
  if length(qryNFE_MPLACA.Value) >= 7 then
    result := ' Placa Veículo:' + qryNFE_MPLACA.Value + '-' +
      qryNFE_MUFPLACA.Value;
end;

procedure TfrmFechaVenda.Nota_Responsavel;
begin
  // responsavel tecnico 22-03-2019
  if Dados.qryEmpresaRESPONSAVEL_TECNICO.Value = 'S' then
  begin
    Dados.qryRespTecnico.Close;
    Dados.qryRespTecnico.Open;
    NotaF.NFe.infRespTec.CNPJ := TiraPontos(Dados.qryRespTecnicoCNPJ.Value);
    NotaF.NFe.infRespTec.xContato := Dados.qryRespTecnicoNOME.Value;
    NotaF.NFe.infRespTec.email := Dados.qryRespTecnicoEMAIL.Value;
    NotaF.NFe.infRespTec.fone := TiraPontos(Dados.qryRespTecnicoTELEFONE.Value);
    NotaF.NFe.infRespTec.hashCSRT := '';
  end;

end;

procedure TfrmFechaVenda.TotalNFe;
begin
  if qryNFE_M.State in dsEditModes then
    qryNFE_M.Edit;

  qryNFE_MTOTAL.Value := (qryNFE_MSUBTOTAL.Value + qryNFE_MTOTAL_IPI.Value +
    qryNFE_MFRETE.Value + qryNFE_MOUTROS.Value + qryNFE_MSEGURO.Value +
    qryNFE_MVALOR_ICMS_ST.AsFloat) - qryNFE_MDESCONTO.Value -
    qryNFE_MTOTAL_DESONERACAO.AsFloat;
end;

procedure TfrmFechaVenda.CalculaDiferimento;
var
  pRedBC, vBC, pICMS, vICMSOp, pDif, vICMSDif, vICMS: extended;
begin
  // calculo substuição tributária

  if qryNFE_MFINALIDADE.Value = '3' then // devolução
    exit;

  if (Pos('51', qryNFE_DCST.Value) <> 0) then
  begin
    qryNFE_DPICMSDEFERIDO.Value := 0;
    qryNFE_DVICMSDEFERIDO.Value := 0;

    pRedBC := 0;
    vBC := 0;
    pICMS := 0;
    vICMSOp := 0;
    pDif := 0;
    vICMSDif := 0;
    vICMS := 0;

    vBC := SimpleRoundTo((qryNFE_DTOTAL.AsFloat + qryNFE_DSEGURO.AsFloat + qryNFE_DFRETE.AsFloat - qryNFE_DDESCONTO.AsFloat) * (1 - (pRedBC / 100)), -2);

    pICMS     := qryNFE_DALIQ_ICMS.AsFloat;
    pDif      := qryNFE_DVIRTUAL_DIFERIDO.AsFloat;
    vICMSOp   := (pICMS * vBC) / 100;
    vICMSDif  := (vICMSOp * pDif) / 100;
    vICMS     := vICMSOp - vICMSDif;

    if (not(qryItem.State in dsEditModes)) then
      qryItem.Edit;

    qryNFE_DBASE_ICMS.AsFloat := vBC;
    qryNFE_DPICMSDEFERIDO.AsFloat := pDif;
    qryNFE_DVICMSDEFERIDO.AsFloat := vICMSDif;
    qryNFE_DVALOR_ICMS.AsFloat := vICMS;

  end;
end;

function TfrmFechaVenda.CalculaCredito: extended;
begin
  Dados.qryconsulta.Close;
  Dados.qryconsulta.SQL.Text :=
    'select coalesce(sum(total),0) as total from nfe_detalhe where fknfe=:codigo and (csosn in (''101'',''201'',''900''))';
  Dados.qryconsulta.Params[0].Value := qryNFE_MCODIGO.Value;
  Dados.qryconsulta.Open;
  if Dados.qryconsulta.Fields[0].AsFloat > 0 then
    result := Dados.qryconsulta.Fields[0].AsFloat
  else
    result := 0;
end;

procedure TfrmFechaVenda.Nota_Duplicta;
var
  idParcela: Integer;
begin
  if (qryNFE_MINDPAG.Value = 1) or (qryNFE_MINDPAG.Value = 2) then
  begin
    qryCR.First;
    if not qryCR.IsEmpty then
    begin
      NotaF.NFe.Cobr.Fat.nFat := qryNFE_MNUMERO.AsString;
      NotaF.NFe.Cobr.Fat.vOrig := qryNFE_MTOTAL.AsFloat;
      NotaF.NFe.Cobr.Fat.vDesc := 0;
      NotaF.NFe.Cobr.Fat.vLiq := qryNFE_MTOTAL.AsFloat;
      qryCR.First;
      idParcela := 1;
      while not qryCR.Eof do
      begin
        Duplicata := NotaF.NFe.Cobr.Dup.Add;
        Duplicata.nDup := FormatFloat('000', idParcela);
        Duplicata.dVenc := qryCRDTVENCIMENTO.Value;
        Duplicata.vDup := qryCRVALOR.AsFloat;
        qryCR.Next;
        idParcela := idParcela + 1;
      end;
      qryCR.Refresh;
    end;
  end;
end;

procedure TfrmFechaVenda.UPdateItens(codigo: Integer);
begin
  Dados.qryExecute.Close;
  Dados.qryExecute.SQL.Clear;
  Dados.qryExecute.SQL.Text :=
    'update nfe_detalhe set situacao=''2'' where fknfe=:codigo';
  Dados.qryExecute.Params[0].Value := codigo;
  Dados.qryExecute.ExecSQL;
  Dados.Conexao.CommitRetaining;

end;

procedure TfrmFechaVenda.Nota_Pagamento;
begin
  if qryNFE_MFINALIDADE.Value <> '3' then
  begin
    Pagamento := NotaF.NFe.pag.Add;
    Pagamento.indPag := TpcnIndicadorPagamento(qryNFE_MINDPAG.Value);
    Pagamento.tPag := TpcnFormaPagamento(qryNFE_MTPPAG.Value);
    case qryNFE_MTPPAG.Value of
      2 .. 3:
        begin
          Pagamento.tpIntegra := TtpIntegra(qryNFE_MTPINTEGRA.Value);
          Pagamento.CNPJ := qryNFE_MCNPJ_CARTAO.Value;
          Pagamento.tBand := TpcnBandeiraCartao(qryNFE_MTPBANDEIRA.Value);
          Pagamento.cAut := qryNFE_MNUMERO_AUTORIZACAO.Value;
        end;
    end;
  end
  else
  begin
    Pagamento := NotaF.NFe.pag.Add;
    Pagamento.tPag := fpSemPagamento;
    Pagamento.vPag := 0;
  end;
end;

procedure TfrmFechaVenda.Nota_Volume;
begin
  Volume := NotaF.NFe.Transp.Vol.Add;
  Volume.qVol := qryNFE_MQVOL.Value;
  Volume.esp := qryNFE_MESPECIE.Value;
  Volume.marca := qryNFE_MMARCA.Value;
  Volume.nVol := qryNFE_MNUMERACAO.Value;
  Volume.pesoL := qryNFE_MPESOL.AsFloat;
  Volume.pesoB := qryNFE_MPESOB.AsFloat;
end;

procedure TfrmFechaVenda.Nota_Bahia;
begin
  if Dados.qryVendasParametros.FieldByName('UF').Value = 'BA' then
    NotaF.NFe.autXML.Add.CNPJCPF := '13937073000156';
end;

procedure TfrmFechaVenda.Nota_Transportadora;
begin
  Dados.qryconsulta.Close;
  Dados.qryconsulta.SQL.Text :=
    'select * from TRANSPORTADORA where codigo=:cod';
  Dados.qryconsulta.Params[0].Value := qryNFE_MID_TRANSPORTADOR.Value;
  Dados.qryconsulta.Open;
  NotaF.NFe.Transp.modFrete := TpcnModalidadeFrete
    (qryNFE_MTIPO_FRETE.AsInteger);
  if (qryNFE_MID_TRANSPORTADOR.AsFloat <> Dados.qryVendasParametros.FieldByName('TRANSPORTADOR_PADRAO').
    AsFloat) and (qryNFE_MTIPO_FRETE.Value <> '5') then
  begin
    try
      NotaF.NFe.Transp.Transporta.CNPJCPF := Dados.qryconsulta.FieldByName
        ('CNPJ').Value;
      NotaF.NFe.Transp.Transporta.xNome := Dados.qryconsulta.FieldByName
        ('NOME').Value;
      if Dados.qryconsulta.FieldByName('PESSOA').AsString <> 'FÍSICA' then
      begin
        if Dados.qryconsulta.FieldByName('IE').IsNull then
          NotaF.NFe.Transp.Transporta.IE := ''
        else
          NotaF.NFe.Transp.Transporta.IE := Dados.qryconsulta.FieldByName
            ('IE').AsString;
      end;
      NotaF.NFe.Transp.Transporta.xEnder := Dados.qryconsulta.FieldByName
        ('ENDERECO').AsString;
      NotaF.NFe.Transp.Transporta.xMun := Dados.qryconsulta.FieldByName
        ('CIDADE').Value;
      NotaF.NFe.Transp.Transporta.UF := Dados.qryconsulta.FieldByName
        ('UF').Value;
    except
      raise exception.Create('Erro no cadastro de transportador');
    end;
  end;
end;

procedure TfrmFechaVenda.Nota_Total_Partilha;
begin
  // partilha do icms e fundo de probreza
  if qryNFE_MVFCPUFDEST.AsFloat > 0 then
  begin
    NotaF.NFe.Total.ICMSTot.vFCPUFDest := qryNFE_MVFCPUFDEST.AsFloat;
    NotaF.NFe.Total.ICMSTot.vICMSUFDest := qryNFE_MVICMSUFDEST.AsFloat;
    NotaF.NFe.Total.ICMSTot.vICMSUFRemet := qryNFE_MVICMSUFREMET.AsFloat;
  end;
end;

procedure TfrmFechaVenda.Nots_Total_Lei_Transparencia;
begin
  // lei da transparencia de impostos
  NotaF.NFe.Total.ICMSTot.vTotTrib := 0;
  if qryNFE_MFINALIDADE.Value <> '3' then
  begin
    NotaF.NFe.Total.ICMSTot.vTotTrib := qryNFE_MTRIB_MUN.AsFloat +
      qryNFE_MTRIB_EST.AsFloat + qryNFE_MTRIB_FED.AsFloat +
      qryNFE_MTRIB_IMP.AsFloat;
  end;
end;

procedure TfrmFechaVenda.Nota_total;
begin
  SomaCST002.Close;
  SomaCST002.Params[0].Value := qryVendaCODIGO.Value;
  SomaCST002.Open;

  SomaCST053.Close;
  SomaCST053.Params[0].Value := qryVendaCODIGO.Value;
  SomaCST053.Open;

  SomaCST061.Close;
  SomaCST061.Params[0].Value := qryVendaCODIGO.Value;
  SomaCST061.Open;

  if SomaCST061TOTAL_ICMSMONORET.AsFloat > 0 then
  begin
    NotaF.NFe.Total.ICMSTot.vBC        := 0;
    NotaF.NFe.Total.ICMSTot.vICMS      := 0;
  end else
  begin
    NotaF.NFe.Total.ICMSTot.vBC        := qryNFE_MBASEICMS.AsFloat;
    NotaF.NFe.Total.ICMSTot.vICMS      := qryNFE_MTOTALICMS.AsFloat;
  end;

  NotaF.NFe.Total.ICMSTot.vBCST      := qryNFE_MBASE_ICMS_ST.AsFloat;
  NotaF.NFe.Total.ICMSTot.vST        := qryNFE_MVALOR_ICMS_ST.AsFloat;
  NotaF.NFe.Total.ICMSTot.vProd      := qryNFE_MSUBTOTAL.AsFloat;
  NotaF.NFe.Total.ICMSTot.vFrete     := qryNFE_MFRETE.AsFloat;
  NotaF.NFe.Total.ICMSTot.vSeg       := qryNFE_MSEGURO.AsFloat;
  NotaF.NFe.Total.ICMSTot.vDesc      := qryNFE_MDESCONTO.AsFloat;
  NotaF.NFe.Total.ICMSTot.vICMSDeson := qryNFE_MTOTAL_DESONERACAO.AsFloat;
  NotaF.NFe.Total.ICMSTot.vII        := 0;
  NotaF.NFe.Total.ICMSTot.vIPI       := qryNFE_MTOTAL_IPI.AsFloat;
  NotaF.NFe.Total.ICMSTot.vPIS       := qryNFE_MTOTALICMSPIS.AsFloat;
  NotaF.NFe.Total.ICMSTot.vCOFINS    := qryNFE_MTOTALICMSCOFINS.AsFloat;
  NotaF.NFe.Total.ICMSTot.vOutro     := qryNFE_MOUTROS.AsFloat;

  //NT 2023/001
  {NotaF.NFe.Total.ICMSTot.vICMSMono      := 0.00;
  NotaF.NFe.Total.ICMSTot.vICMSMonoReten  := 0.00;
  NotaF.NFe.Total.ICMSTot.vICMSMonoRet    := 12571; }

  //002
  if SomaCST002TOTAL_ICMSMONORET.AsFloat > 0 then
  begin
    NotaF.NFe.Total.ICMSTot.qBCMono         := SomaCST002TOTAL_QTD.AsFloat;
    NotaF.NFe.Total.ICMSTot.vICMSMono       := SomaCST002TOTAL_ICMSMONORET.AsFloat;
  end;

  //053
  if SomaCST053TOTAL_ICMSMONORET.AsFloat > 0 then
  begin
    NotaF.NFe.Total.ICMSTot.qBCMono         := SomaCST053TOTAL_QTD.AsFloat;
    NotaF.NFe.Total.ICMSTot.vICMSMono       := SomaCST053TOTAL_ICMSMONORET.AsFloat;
  end;

  //061
  if SomaCST061TOTAL_ICMSMONORET.AsFloat > 0 then
  begin
    NotaF.NFe.Total.ICMSTot.qBCMonoRet      := SomaCST061TOTAL_QTD.AsFloat;
    NotaF.NFe.Total.ICMSTot.vICMSMonoRet    := SomaCST061TOTAL_ICMSMONORET.AsFloat;

  end;

  NotaF.NFe.Total.ICMSTot.vNF             := qryNFE_MTOTAL.AsFloat;

  NotaF.NFe.Total.ICMSTot.vFCP  := qrySomaVFCP.AsFloat;
  NotaF.NFe.Total.ICMSTot.vFCPST  := qrySomaVFCPST.AsFloat;

end;

procedure TfrmFechaVenda.CalculaTotais;
begin
  try
    qryNFE_M.DisableControls;

    qrySoma.Close;
    qrySoma.Params[0].Value := qryNFE_MCODIGO.Value;
    qrySoma.Open;


    SomaCST002.Close;
    SomaCST002.Params[0].Value := qryNFE_MCODIGO.Value;
    SomaCST002.Open;

    SomaCST053.Close;
    SomaCST053.Params[0].Value := qryNFE_MCODIGO.Value;
    SomaCST053.Open;

    SomaCST061.Close;
    SomaCST061.Params[0].Value := qryNFE_MCODIGO.Value;
    SomaCST061.Open;

    CalcularTotaisIBSCBS;

    if not(qryNFE_M.State in dsEditModes) then
      qryNFE_M.Edit;

    qryNFE_MTOTAL_ICMSMONORET.AsFloat := SomaCST061TOTAL_ICMSMONORET.AsFloat;
    qryNFE_MTOTAL_QBCMONORET.AsFloat  := SomaCST061TOTAL_QTD.AsFloat;

    qryNFE_MSUBTOTAL.AsFloat := qrySomaSUBTOTAL.AsFloat;

    qryNFE_MBASE_IPI.AsFloat := qrySomaBIPI.AsFloat;
    qryNFE_MBASEICMS.AsFloat := qrySomaBICMS.AsFloat;
    qryNFE_MBASE_ICMS_ST.AsFloat := qrySomaBASE_ICMS_ST.AsFloat;
    qryNFE_MBASEICMSPIS.AsFloat := qrySomaBPIS.AsFloat;
    qryNFE_MBASEICMSCOF.AsFloat := qrySomaBCOFINS.AsFloat;
    qryNFE_MTOTAL_IPI.AsFloat := qrySomaVLIPI.AsFloat;
    qryNFE_MTOTALICMS.AsFloat := qrySomaVLICMS.AsFloat;
    qryNFE_MVALOR_ICMS_ST.AsFloat := qrySomaVALOR_ICMS_ST.AsFloat;
    qryNFE_MTOTALICMSPIS.AsFloat := qrySomaVLPIS.AsFloat;
    qryNFE_MTOTALICMSCOFINS.AsFloat := qrySomaVLCOF.AsFloat;
    qryNFE_MTOTAL_DESONERACAO.AsFloat := qrySomaDESONERACAO.AsFloat;
    {qryVendaPESOB.AsFloat := qrySomaPESO_B.AsFloat;
    qryVendaPESOL.AsFloat := qrySomaPESO_L.AsFloat; }
    qryNFE_MTOTAL.Value := (qryNFE_MSUBTOTAL.Value + qryNFE_MTOTAL_IPI.Value +
      qryNFE_MFRETE.Value + qryNFE_MOUTROS.Value + qryNFE_MSEGURO.Value +
      qryNFE_MVALOR_ICMS_ST.AsFloat) - qryNFE_MDESCONTO.Value -
      qryNFE_MTOTAL_DESONERACAO.AsFloat;

    qryNFE_MVFCP.Value := qrySomaVFCP.Value;
    qryNFE_MVFCPUFDEST.Value := qrySomaVFCPUFDEST.Value;
    qryNFE_MVICMSUFDEST.Value := qrySomaVICMSUFDEST.Value;
    qryNFE_MVICMSUFREMET.Value := qrySomaVICMSUFREMET.Value;

    qryNFE_MTRIB_MUN.Value := 0;
    qryNFE_MTRIB_IMP.Value := 0;
    qryNFE_MTRIB_EST.Value := 0;
    qryNFE_MTRIB_FED.Value := 0;

    if qryNFE_MFINALIDADE.Value <> '3' then
    begin
      qryNFE_MTRIB_MUN.Value := qrySomaTMUN.AsFloat;
      qryNFE_MTRIB_IMP.Value := qrySomaTIMP.AsFloat;
      qryNFE_MTRIB_EST.Value := qrySomaTEST.AsFloat;
      qryNFE_MTRIB_FED.Value := qrySomaTFED.AsFloat;
    end;

    qryNFE_M.Post;

  finally
    qryNFE_M.EnableControls;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_Complementar;
begin
  if trim(qryNFE_DDESCRICAO_COMPLEMENTAR.AsString) <> '' then
    Produto.infAdProd := qryNFE_DDESCRICAO_COMPLEMENTAR.Value;
end;

procedure TfrmFechaVenda.Nota_Produto_Cofins;
begin
  with Produto.Imposto.COFINS do
  begin
    if qryNFE_DCST_COFINS.Value = '01' then
      CST := cof01;
    if qryNFE_DCST_COFINS.Value = '02' then
      CST := cof02;
    if qryNFE_DCST_COFINS.Value = '03' then
      CST := cof03;
    if qryNFE_DCST_COFINS.Value = '04' then
      CST := cof04;
    if qryNFE_DCST_COFINS.Value = '05' then
      CST := cof05;
    if qryNFE_DCST_COFINS.Value = '06' then
      CST := cof06;
    if qryNFE_DCST_COFINS.Value = '07' then
      CST := cof07;
    if qryNFE_DCST_COFINS.Value = '08' then
      CST := cof08;
    if qryNFE_DCST_COFINS.Value = '09' then
      CST := cof09;
    if qryNFE_DCST_COFINS.Value = '49' then
      CST := cof49;
    if qryNFE_DCST_COFINS.Value = '99' then
      CST := cof99;
    vBC := qryNFE_DBASE_COFINS_ICMS.AsFloat;
    pCOFINS := qryNFE_DALIQ_COFINS_ICMS.AsFloat;
    vCOFINS := qryNFE_DVALOR_COFINS_ICMS.AsFloat;
  end;
end;

procedure TfrmFechaVenda.Nota_produto_Pis;
begin
  with Produto.Imposto.PIS do
  begin
    if qryNFE_DCST_PIS.Value = '01' then
      CST := pis01;
    if qryNFE_DCST_PIS.Value = '02' then
      CST := pis02;
    if qryNFE_DCST_PIS.Value = '03' then
      CST := pis03;
    if qryNFE_DCST_PIS.Value = '04' then
      CST := pis04;
    if qryNFE_DCST_PIS.Value = '05' then
      CST := pis05;
    if qryNFE_DCST_PIS.Value = '06' then
      CST := pis06;
    if qryNFE_DCST_PIS.Value = '07' then
      CST := pis07;
    if qryNFE_DCST_PIS.Value = '08' then
      CST := pis08;
    if qryNFE_DCST_PIS.Value = '09' then
      CST := pis09;
    if qryNFE_DCST_PIS.Value = '49' then
      CST := pis49;
    if qryNFE_DCST_PIS.Value = '99' then
      CST := pis99;
    vBC := qryNFE_DBASE_PIS_ICMS.AsFloat;
    pPIS := qryNFE_DALIQ_PIS_ICMS.AsFloat;
    vPIS := qryNFE_DVALOR_PIS_ICMS.AsFloat;
  end;
end;

procedure TfrmFechaVenda.Nota_produto_IPI;
begin
  with Produto.Imposto.IPI do
  begin
    if (qryNFE_MFINALIDADE.Value = '3') and (qryNFE_MMOVIMENTO.Value = 'S') then
    begin
      if not qryNFE_DCOD_ENQ_IPI.IsNull then
        cEnq := qryNFE_DCOD_ENQ_IPI.AsString;
    end
    else
    begin
      if not qryNFE_DCOD_ENQ_IPI.IsNull then
        cEnq := qryNFE_DCOD_ENQ_IPI.AsString;
    end;
    clEnq := '999';
    CNPJProd := '';
    cSelo := '';
    qSelo := 0;
    vBC := 0;
    qUnid := 0;
    vUnid := 0;
    pIPI := 0;
    vIPI := 0;

    if qryNFE_DBASE_IPI.AsFloat <> 0 then
    begin
      vBC := qryNFE_DBASE_IPI.AsFloat;
      qUnid := qryNFE_DQTD.AsFloat;
      vUnid := qryNFE_DPRECO.AsFloat;
      pIPI := qryNFE_DALIQ_IPI.AsFloat;
      vIPI := qryNFE_DVALOR_IPI.AsFloat;
    end else
    begin
      vBC := 0;
      qUnid := 0;
      vUnid := 0;
      pIPI := 0;
      vIPI := 0;
    end;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_CST_IPI;
begin
  with Produto.Imposto.IPI do
  begin
    if qryNFE_DCST_IPI.Value = '00' then
      CST := ipi00;
    if qryNFE_DCST_IPI.Value = '01' then
      CST := ipi01;
    if qryNFE_DCST_IPI.Value = '02' then
      CST := ipi02;
    if qryNFE_DCST_IPI.Value = '03' then
      CST := ipi03;
    if qryNFE_DCST_IPI.Value = '04' then
      CST := ipi04;
    if qryNFE_DCST_IPI.Value = '05' then
      CST := ipi05;
    if qryNFE_DCST_IPI.Value = '49' then
      CST := ipi49;
    if qryNFE_DCST_IPI.Value = '50' then
      CST := ipi50;
    if qryNFE_DCST_IPI.Value = '51' then
      CST := ipi51;
    if qryNFE_DCST_IPI.Value = '52' then
      CST := ipi52;
    if qryNFE_DCST_IPI.Value = '53' then
      CST := ipi53;
    if qryNFE_DCST_IPI.Value = '54' then
      CST := ipi54;
    if qryNFE_DCST_IPI.Value = '55' then
      CST := ipi55;
    if qryNFE_DCST_IPI.Value = '99' then
      CST := ipi99;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_Icms_Partilha;
begin
  if qryNFE_MCONSUMIDOR_FINAL.Value = 'S' then // consumidor final
  begin
    if (Pos('102', qryNFE_DCSOSN.Value) <> 0) or
      (Pos('103', qryNFE_DCSOSN.Value) <> 0) or
      (Pos('400', qryNFE_DCSOSN.Value) <> 0) or
      (Pos('500', qryNFE_DCSOSN.Value) <> 0) or
      (Pos('00', qryNFE_DCST.Value) <> 0) or (Pos('20', qryNFE_DCST.Value) <> 0)
      or (Pos('40', qryNFE_DCST.Value) <> 0) or
      (Pos('41', qryNFE_DCST.Value) <> 0) or (Pos('60', qryNFE_DCST.Value) <> 0)
    then
    begin
      if qryNFE_DVBCUFDEST.AsFloat > 0 then
      begin
        Produto.Imposto.ICMSUFDest.vBCUFDest      := qryNFE_DVBCUFDEST.AsFloat;
        Produto.Imposto.ICMSUFDest.vBCFCPUFDest   := qryNFE_DVBCUFDEST.AsFloat;
        Produto.Imposto.ICMSUFDest.pFCPUFDest     := qryNFE_DVFCP.AsFloat;
        Produto.Imposto.ICMSUFDest.pICMSUFDest    := qryNFE_DPICMSUFDEST.AsFloat;
        Produto.Imposto.ICMSUFDest.pICMSInter     := qryNFE_DPICMSINTER.AsFloat;
        Produto.Imposto.ICMSUFDest.pICMSInterPart := qryNFE_DPICMSINTERPART.AsFloat;
        Produto.Imposto.ICMSUFDest.vFCPUFDest     := qryNFE_DVFCPUFDEST.AsFloat;
        Produto.Imposto.ICMSUFDest.vICMSUFDest    := qryNFE_DVICMSUFDEST.AsFloat;
        Produto.Imposto.ICMSUFDest.vICMSUFRemet   := qryNFE_DVICMSUFREMET.AsFloat;
      end;
    end;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_ICMS_ST;
begin
  if (Pos('10', qryNFE_DCST.Value) <> 0) or (Pos('30', qryNFE_DCST.Value) <> 0) or
    (Pos('70', qryNFE_DCST.Value) <> 0) or (Pos('90', qryNFE_DCST.Value) <> 0) or
    (Pos('201', qryNFE_DCSOSN.Value) <> 0) or
    (Pos('202', qryNFE_DCSOSN.Value) <> 0) or
    (Pos('900', qryNFE_DCSOSN.Value) <> 0) then
  begin
    Produto.Imposto.ICMS.modBCST := dbisMargemValorAgregado;
    Produto.Imposto.ICMS.pMVAST := qryNFE_DVIRTUAL_MVA.AsFloat;
    Produto.Imposto.ICMS.pRedBCST := 0;
    Produto.Imposto.ICMS.vBCST := qryNFE_DBASE_ICMS_ST.AsFloat;
    Produto.Imposto.ICMS.pICMSST :=
      Dados.BuscaIcms('', qryNFE_MVIRTUAL_UF_CLIENTE.AsString,
      qryNFE_MVIRTUAL_UF_CLIENTE.AsString);
    Produto.Imposto.ICMS.vICMSST := qryNFE_DVALOR_ICMS_ST.AsFloat;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_Icms_diferido;
begin
  // Valor do ICMS Diferido no CST=51 difere do produto Valor ICMS Operação e percentual diferimento
  if Pos('51', qryNFE_DCST.Value) <> 0 then
  begin
    Produto.Imposto.ICMS.pDif := qryNFE_DPICMSDEFERIDO.AsFloat;
    Produto.Imposto.ICMS.vICMSDif := qryNFE_DVICMSDEFERIDO.AsFloat;
    Produto.Imposto.ICMS.pRedBC := 0;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_Icms_Retido;
begin

  // Produto tributado pelo ICMS 60 ou CSOSN 500,  para operações que não sejam para consumidor final (tag: indFinal=0, Normal)

  if QRYNFE_MFINALIDADE.Value <> '3' then // não é devolução
  begin
    if (Pos('500', QRYNFE_DCSOSN.Value) <> 0) or
      (Pos('60', QRYNFE_DCST.Value) <> 0) then
    begin
      Produto.Imposto.ICMS.vBCSTRet := QRYNFE_DVBCSTRET.AsFloat;
      Produto.Imposto.ICMS.vICMSSTRet := QRYNFE_DVICMSSTRET.AsFloat;
      Produto.Imposto.ICMS.vBCSTDest := QRYNFE_DVBCSTDEST.AsFloat;
      Produto.Imposto.ICMS.vICMSSTDest := QRYNFE_DVICMSSTDEST.AsFloat;
    end;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_ICMS;
begin


  if qryNFE_DALIQ_ICMS.Value > 0 then
  begin
    Produto.Imposto.ICMS.modBC := dbiValorOperacao;
    Produto.Imposto.ICMS.vBC := qryNFE_DBASE_ICMS.AsFloat;
    Produto.Imposto.ICMS.pICMS := qryNFE_DALIQ_ICMS.AsFloat;
    Produto.Imposto.ICMS.vICMS := qryNFE_DVALOR_ICMS.AsFloat;
  end;

  If qryNFE_DPERCENTUAL_FCP.AsFloat > 0 then
  begin
    Produto.Imposto.ICMS.vBCFCP := qryNFE_DBASE_ICMS.AsFloat;
    Produto.Imposto.ICMS.pFCP := qryNFE_DPERCENTUAL_FCP.AsFloat;
    Produto.Imposto.ICMS.vFCP := qryNFE_DVALOR_FCP.AsFloat;
  end;

  If qryNFE_DVALOR_FCPST.AsFloat > 0 then
  begin
    Produto.Imposto.ICMS.vBCFCPST := qryNFE_DBASE_ICMS_ST.AsFloat;
    Produto.Imposto.ICMS.pFCPST := 1;
    Produto.Imposto.ICMS.vFCPST := qryNFE_DVALOR_FCPST.AsFloat;
    //Produto.Imposto.ICMS.vICMSSubstituto := 0;
  end;

end;

procedure TfrmFechaVenda.Nota_Produto_CST;
begin
  if (QRYNFE_MFINALIDADE.Value = '3') and (QRYNFE_MMOVIMENTO.Value = 'S') then
  begin

    if qryNFE_DALIQ_ICMS.Value > 0 then
      // CSTRegimeNormal    tratar erro
       CSTRegimeSimples
    else
      CSTRegimeSimples;
  end
  else
  begin
    if Dados.qryEmpresaCRT.Value = 1 then
      CSTRegimeSimples
    else
      CSTRegimeNormal;
  end;
  CSTOrigem;
end;

procedure TfrmFechaVenda.CSTRegimeNormal;
begin
  // empresas que não são do simples nacional
  if copy(qryNFE_DCST.Value, 2, 2) = '00' then
    Produto.Imposto.ICMS.CST := cst00;
  if copy(qryNFE_DCST.Value, 2, 2) = '10' then
    Produto.Imposto.ICMS.CST := cst10;
  if copy(qryNFE_DCST.Value, 2, 2) = '20' then
    Produto.Imposto.ICMS.CST := cst20;
  if copy(qryNFE_DCST.Value, 2, 2) = '30' then
    Produto.Imposto.ICMS.CST := cst30;
  if copy(qryNFE_DCST.Value, 2, 2) = '40' then
    Produto.Imposto.ICMS.CST := cst40;
  if copy(qryNFE_DCST.Value, 2, 2) = '41' then

    Produto.Imposto.ICMS.CST := cst41;
  if copy(qryNFE_DCST.Value, 2, 2) = '45' then

    Produto.Imposto.ICMS.CST := cst45;
  if copy(qryNFE_DCST.Value, 2, 2) = '50' then
    Produto.Imposto.ICMS.CST := cst50;

  if copy(qryNFE_DCST.Value, 2, 2) = '51' then
    Produto.Imposto.ICMS.CST := cst51;

   with  Produto.Prod.comb.CIDE do
     begin
       qBCProd   := qryItemTOTAL.AsFloat;
       vAliqProd := 0;
       vCIDE     := 0;
     end;



  if qryNFE_DVIRTUAL_COMBUSTIVEL.Value = 'S' then
  begin
    if copy(qryNFE_DCST.Value, 2, 2) <> '61' then
      qryNFE_DCST.Value := '061';

    if copy(qryNFE_DCST.Value, 2, 2) = '60' then
      Produto.Imposto.ICMS.CST := cstRep60;

    if copy(qryNFE_DCST.Value, 2, 2) = '02' then
    begin
      Produto.Imposto.ICMS.CST := cst53;

     with  Produto.Prod.comb.origComb.add do
      begin

             indImport := iiNacional;
             cUFOrig   :=  27;
             pOrig     :=  100 ;

             Produto.Imposto.ICMS.qBCMono      := qryNFE_DQTD.AsFloat;
             Produto.Imposto.ICMS.adRemICMS    := qryNFE_DADREMICMS.AsFloat;
             Produto.Imposto.ICMS.vICMSMono    := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;

             Produto.infAdProd := 'ICMS monofásico sobre combustíveis cobrado anteriormente conforme Convênio ICMS 199/2022';

             Dados.qryExecute.close;
             Dados.qryExecute.SQL.Text :=
             'UPDATE NFE_DETALHE SET CALCULA_CST = ''S'', TOTAL_VICMSMONORET = :VALOR WHERE FKNFE = :IDNFE AND ID_PRODUTO = :IDPROD AND ITEM = :ITEM';
             Dados.qryExecute.Params[0].Value := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Dados.qryExecute.Params[1].Value := qryNFE_MCODIGO.AsInteger;
             Dados.qryExecute.Params[2].Value := qryNFE_DID_PRODUTO.AsInteger;
             Dados.qryExecute.Params[3].Value := qryNFE_DITEM.AsInteger;
             Dados.qryExecute.ExecSQL;
             Dados.Conexao.CommitRetaining;

      end;
    end;

    if copy(qryNFE_DCST.Value, 2, 2) = '53' then
    begin
      Produto.Imposto.ICMS.CST := cst53;

     with  Produto.Prod.comb.origComb.add do
      begin

             indImport := iiNacional;
             cUFOrig   :=  27;
             pOrig     :=  100 ;

             Produto.Imposto.ICMS.qBCMono     := qryNFE_DQTD.AsFloat;
             Produto.Imposto.ICMS.adRemICMS  := qryNFE_DADREMICMS.AsFloat;
             Produto.Imposto.ICMS.vICMSMono  := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;

             Produto.infAdProd := 'ICMS monofásico sobre combustíveis cobrado anteriormente conforme Convênio ICMS 199/2022';

             Dados.qryExecute.close;
             Dados.qryExecute.SQL.Text :=
             'UPDATE NFE_DETALHE SET CALCULA_CST = ''S'', TOTAL_VICMSMONORET = :VALOR WHERE FKNFE = :IDNFE AND ID_PRODUTO = :IDPROD AND ITEM = :ITEM';
             Dados.qryExecute.Params[0].Value := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Dados.qryExecute.Params[1].Value := qryNFE_MCODIGO.AsInteger;
             Dados.qryExecute.Params[2].Value := qryNFE_DID_PRODUTO.AsInteger;
             Dados.qryExecute.Params[3].Value := qryNFE_DITEM.AsInteger;
             Dados.qryExecute.ExecSQL;
             Dados.Conexao.CommitRetaining;

      end;
    end;

    if copy(qryNFE_DCST.Value, 2, 2) = '61' then
    begin
      Produto.Imposto.ICMS.CST := cst61;

     with  Produto.Prod.comb.origComb.add do
      begin

             indImport := iiNacional;
             cUFOrig   :=  27;
             pOrig     :=  100 ;

             Produto.Imposto.ICMS.qBCMonoRet   := qryNFE_DQTD.AsFloat;
             Produto.Imposto.ICMS.adRemICMSRet := qryNFE_DADREMICMS.AsFloat;
             Produto.Imposto.ICMS.vICMSMonoRet := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Produto.infAdProd := 'ICMS monofásico sobre combustíveis cobrado anteriormente conforme Convênio ICMS 199/2022';

             Dados.qryExecute.close;
             Dados.qryExecute.SQL.Text :=
             'UPDATE NFE_DETALHE SET CALCULA_CST = ''S'', TOTAL_VICMSMONORET = :VALOR WHERE FKNFE = :IDNFE AND ID_PRODUTO = :IDPROD AND ITEM = :ITEM';
             Dados.qryExecute.Params[0].Value := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Dados.qryExecute.Params[1].Value := qryNFE_MCODIGO.AsInteger;
             Dados.qryExecute.Params[2].Value := qryNFE_DID_PRODUTO.AsInteger;
             Dados.qryExecute.Params[3].Value := qryNFE_DITEM.AsInteger;
             Dados.qryExecute.ExecSQL;
             Dados.Conexao.CommitRetaining;

      end;
    end;




  end
  else
  begin
    if copy(qryNFE_DCST.Value, 2, 2) = '60' then
      Produto.Imposto.ICMS.CST := cst60;

  end;

  if copy(qryNFE_DCST.Value, 2, 2) = '70' then
    Produto.Imposto.ICMS.CST := cst70;
  if copy(qryNFE_DCST.Value, 2, 2) = '80' then
    Produto.Imposto.ICMS.CST := cst80;
  if copy(qryNFE_DCST.Value, 2, 2) = '81' then
    Produto.Imposto.ICMS.CST := cst81;
  if copy(qryNFE_DCST.Value, 2, 2) = '90' then
    Produto.Imposto.ICMS.CST := cst90;

    CalculaTotais;
end;

procedure TfrmFechaVenda.CSTRegimeSimples;
begin
  // empresas do simples nacional
  if qryNFE_DCSOSN.Value = '101' then
    Produto.Imposto.ICMS.CSOSN := csosn101;
  if qryNFE_DCSOSN.Value = '102' then
    Produto.Imposto.ICMS.CSOSN := csosn102;
  if qryNFE_DCSOSN.Value = '103' then
    Produto.Imposto.ICMS.CSOSN := csosn103;
  if qryNFE_DCSOSN.Value = '201' then
    Produto.Imposto.ICMS.CSOSN := csosn201;
  if qryNFE_DCSOSN.Value = '202' then
    Produto.Imposto.ICMS.CSOSN := csosn202;
  if qryNFE_DCSOSN.Value = '203' then
    Produto.Imposto.ICMS.CSOSN := csosn203;
  if qryNFE_DCSOSN.Value = '300' then
    Produto.Imposto.ICMS.CSOSN := csosn300;
  if qryNFE_DCSOSN.Value = '400' then
    Produto.Imposto.ICMS.CSOSN := csosn400;

  if qryNFE_DCSOSN.Value = '500' then
    Produto.Imposto.ICMS.CSOSN := csosn500;

  if qryNFE_DCSOSN.Value = '900' then
    Produto.Imposto.ICMS.CSOSN := csosn900;


    if copy(qryNFE_DCST.Value, 2, 2) = '02' then
    begin
      Produto.Imposto.ICMS.CST := cst53;

     with  Produto.Prod.comb.origComb.add do
      begin

             indImport := iiNacional;
             cUFOrig   :=  27;
             pOrig     :=  100 ;

             Produto.Imposto.ICMS.qBCMono      := qryNFE_DQTD.AsFloat;
             Produto.Imposto.ICMS.adRemICMS    := qryNFE_DADREMICMS.AsFloat;
             Produto.Imposto.ICMS.vICMSMono    := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;

             Produto.infAdProd := 'ICMS monofásico sobre combustíveis cobrado anteriormente conforme Convênio ICMS 199/2022';

             Dados.qryExecute.close;
             Dados.qryExecute.SQL.Text :=
             'UPDATE NFE_DETALHE SET CALCULA_CST = ''S'', TOTAL_VICMSMONORET = :VALOR WHERE FKNFE = :IDNFE AND ID_PRODUTO = :IDPROD AND ITEM = :ITEM';
             Dados.qryExecute.Params[0].Value := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Dados.qryExecute.Params[1].Value := qryNFE_MCODIGO.AsInteger;
             Dados.qryExecute.Params[2].Value := qryNFE_DID_PRODUTO.AsInteger;
             Dados.qryExecute.Params[3].Value := qryNFE_DITEM.AsInteger;
             Dados.qryExecute.ExecSQL;
             Dados.Conexao.CommitRetaining;

      end;
    end;

    if copy(qryNFE_DCST.Value, 2, 2) = '53' then
    begin
      Produto.Imposto.ICMS.CST := cst53;

     with  Produto.Prod.comb.origComb.add do
      begin

             indImport := iiNacional;
             cUFOrig   :=  27;
             pOrig     :=  100 ;

             Produto.Imposto.ICMS.qBCMono    := qryNFE_DQTD.AsFloat;
             Produto.Imposto.ICMS.adRemICMS  := qryNFE_DADREMICMS.AsFloat;
             Produto.Imposto.ICMS.vICMSMono  := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;

             Produto.infAdProd := 'ICMS monofásico sobre combustíveis cobrado anteriormente conforme Convênio ICMS 199/2022';

             Dados.qryExecute.close;
             Dados.qryExecute.SQL.Text :=
             'UPDATE NFE_DETALHE SET CALCULA_CST = ''S'', TOTAL_VICMSMONORET = :VALOR WHERE FKNFE = :IDNFE AND ID_PRODUTO = :IDPROD AND ITEM = :ITEM';
             Dados.qryExecute.Params[0].Value := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Dados.qryExecute.Params[1].Value := qryNFE_MCODIGO.AsInteger;
             Dados.qryExecute.Params[2].Value := qryNFE_DID_PRODUTO.AsInteger;
             Dados.qryExecute.Params[3].Value := qryNFE_DITEM.AsInteger;
             Dados.qryExecute.ExecSQL;
             Dados.Conexao.CommitRetaining;

      end;
    end;

    if copy(qryNFE_DCST.Value, 2, 2) = '61' then
    begin
      Produto.Imposto.ICMS.CST := cst61;

     with  Produto.Prod.comb.origComb.add do
      begin

             indImport := iiNacional;
             cUFOrig   :=  27;
             pOrig     :=  100 ;

             Produto.Imposto.ICMS.qBCMonoRet   := qryNFE_DQTD.AsFloat;
             Produto.Imposto.ICMS.adRemICMSRet := qryNFE_DADREMICMS.AsFloat;
             Produto.Imposto.ICMS.vICMSMonoRet := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Produto.infAdProd := 'ICMS monofásico sobre combustíveis cobrado anteriormente conforme Convênio ICMS 199/2022';

             Dados.qryExecute.close;
             Dados.qryExecute.SQL.Text :=
             'UPDATE NFE_DETALHE SET CALCULA_CST = ''S'', TOTAL_VICMSMONORET = :VALOR WHERE FKNFE = :IDNFE AND ID_PRODUTO = :IDPROD AND ITEM = :ITEM';
             Dados.qryExecute.Params[0].Value := qryNFE_DQTD.AsFloat * qryNFE_DADREMICMS.AsFloat;
             Dados.qryExecute.Params[1].Value := qryNFE_MCODIGO.AsInteger;
             Dados.qryExecute.Params[2].Value := qryNFE_DID_PRODUTO.AsInteger;
             Dados.qryExecute.Params[3].Value := qryNFE_DITEM.AsInteger;
             Dados.qryExecute.ExecSQL;
             Dados.Conexao.CommitRetaining;

      end;
    end;


end;

procedure TfrmFechaVenda.CSTOrigem;
begin
  Dados.qryconsulta.Close;
  Dados.qryconsulta.SQL.Text := 'SELECT ORIGEM FROM PRODUTO WHERE CODIGO=:ID';
  Dados.qryconsulta.Params[0].Value := qryItemID_PRODUTO.Value;
  Dados.qryconsulta.Open;
  case Dados.qryconsulta.FieldByName('ORIGEM').AsInteger of
    0:
      Produto.Imposto.ICMS.orig := oeNacional;
    1:
      Produto.Imposto.ICMS.orig := oeEstrangeiraImportacaoDireta;
    2:
      Produto.Imposto.ICMS.orig := oeEstrangeiraAdquiridaBrasil;
    3:
      Produto.Imposto.ICMS.orig := oeNacionalConteudoImportacaoSuperior40;
    4:
      Produto.Imposto.ICMS.orig := oeNacionalProcessosBasicos;
    5:
      Produto.Imposto.ICMS.orig := oeNacionalConteudoImportacaoInferiorIgual40;
    6:
      Produto.Imposto.ICMS.orig := oeEstrangeiraImportacaoDiretaSemSimilar;
    7:
      Produto.Imposto.ICMS.orig := oeNacionalConteudoImportacaoSuperior70;
  else
      Produto.Imposto.ICMS.orig := oeNacional;
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_Desoneracao(var FTOTALDESON: Extended);
var
  vAliqDeson: Extended;
  vICMSDesonItem: Extended;
  vCodBeneficio: string;
  vMotivoDeson: integer;
begin
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text := 'SELECT COD_BENEFICIO, MOTIVO_DESONERACAO ' +
                                'FROM PRODUTO WHERE CODIGO = :ID';
  dados.qryConsulta.Params[0].Value := QRYNFE_D.FieldByName('ID_PRODUTO').Value;
  dados.qryConsulta.Open;

  vCodBeneficio := '';
  vMotivoDeson := 0;
  if not dados.qryConsulta.IsEmpty then
  begin
    vCodBeneficio := dados.qryConsulta.FieldByName('COD_BENEFICIO').AsString;
    vMotivoDeson := dados.qryConsulta.FieldByName('MOTIVO_DESONERACAO').AsInteger;
  end;

  vICMSDesonItem := 0;

  if Trim(vCodBeneficio) <> '' then
  begin
    vAliqDeson := dados.BuscaIcms('', dados.qryEmpresaUF.Value, dados.qryEmpresaUF.Value) / 100;
    vICMSDesonItem := RoundTo((QRYNFE_D.FieldByName('VL_ITEM').AsFloat / (1 - vAliqDeson) * vAliqDeson), 2);

    if vICMSDesonItem > 0 then
    begin
      Produto.Imposto.ICMS.vICMSDeson := vICMSDesonItem;
      Produto.Imposto.ICMS.motDesICMS := TpcnMotivoDesoneracaoICMS(vMotivoDeson);

      if not (QRYNFE_D.State in dsEditModes) then
        QRYNFE_D.Edit;
      QRYNFE_D.FieldByName('VICMSDESON').AsFloat := vICMSDesonItem;
      QRYNFE_D.FieldByName('MOTDESICMS').AsInteger := vMotivoDeson;

      FTOTALDESON := FTOTALDESON + vICMSDesonItem;
    end;
  end;

  if QRYNFE_DVICMSDESON.AsFloat > 0 then
  begin
    Produto.Imposto.ICMS.vICMSDeson := QRYNFE_DVICMSDESON.AsFloat;
    // deseoneração
    Produto.Imposto.ICMS.motDesICMS := TpcnMotivoDesoneracaoICMS
      (QRYNFE_DMOTDESICMS.Value);
  end;
end;

procedure TfrmFechaVenda.Nota_Produto_Zera_Impostos;
begin
  Produto.Imposto.ICMS.modBC := dbiValorOperacao;
  Produto.Imposto.ICMS.vBC := 0;
  Produto.Imposto.ICMS.pICMS := 0;

  Produto.Imposto.ICMS.vBC := 0;
  Produto.Imposto.ICMS.pICMS := 0;
  Produto.Imposto.ICMS.vICMS := 0;
  Produto.Imposto.ICMS.modBCST := dbisMargemValorAgregado;
  Produto.Imposto.ICMS.pMVAST := 0;
  Produto.Imposto.ICMS.pRedBCST := 0;
  Produto.Imposto.ICMS.vBCST := 0;
  Produto.Imposto.ICMS.pICMSST := 0;
  Produto.Imposto.ICMS.vICMSST := 0;
  Produto.Imposto.ICMS.pRedBC := 0;
  Produto.Imposto.ICMS.vBCSTRet := 0;
  Produto.Imposto.ICMS.vICMSSTRet := 0;
  Produto.Imposto.ICMS.pST := 0;
  Produto.Imposto.ICMS.vICMSSubstituto := 0;
end;

procedure TfrmFechaVenda.Nota_Produto_Lei_Transparencia;
begin
  Produto.Imposto.vTotTrib := 0;
  if QRYNFE_MFINALIDADE.Value <> '3' then
    Produto.Imposto.vTotTrib := QRYNFE_DTRIB_IMP.AsFloat +
      QRYNFE_DTRIB_MUN.AsFloat + QRYNFE_DTRIB_EST.AsFloat +
      QRYNFE_DTRIB_FED.AsFloat;
end;

procedure TfrmFechaVenda.Nota_Produto_Combustiveis;
begin
  // combustivel
  Dados.qryconsulta.Close;
  Dados.qryconsulta.SQL.Text :=
    'SELECT ORIGEM, COMBUSTIVEL, ANP, GLP,GNN, GNI, PESO_LIQ, DESCRICAO FROM PRODUTO WHERE CODIGO=:ID';
  Dados.qryconsulta.Params[0].Value := QRYNFE_DID_PRODUTO.Value;
  Dados.qryconsulta.Open;
  if Dados.qryconsulta.FieldByName('combustivel').AsString = 'S' then
  begin
    Produto.Prod.comb.cProdANP := Dados.qryconsulta.FieldByName('ANP').AsInteger;
    Produto.Prod.comb.descANP  := Dados.qryconsulta.FieldByName('DESCRICAO').AsString;
    Produto.Prod.comb.UFcons   := NotaF.NFe.Dest.EnderDest.UF;
    Produto.Prod.comb.pGLP     := Dados.qryconsulta.FieldByName('GLP').AsFloat;
    Produto.Prod.comb.pGNn     := Dados.qryconsulta.FieldByName('GNN').AsFloat;
    Produto.Prod.comb.pGNi     := Dados.qryconsulta.FieldByName('GNI').AsFloat;
    Produto.Prod.comb.vPart    := Dados.qryconsulta.FieldByName('PESO_LIQ').AsFloat;



  end;
end;

procedure TfrmFechaVenda.Nota_Produto_Adicionais;
var
  FAliqDeson: extended;
begin

  qryProduto.Close;
  qryProduto.Params[0].Value := QRYNFE_DID_PRODUTO.Value;
  qryProduto.Open;

  Produto.Prod.CEST := qryProdutoCEST.Value;
  Produto.Prod.cBenef := qryProdutoCOD_BENEFICIO.Value;
  Produto.Imposto.ICMS.motDesICMS := TpcnMotivoDesoneracaoICMS
    (qryProdutoMOTIVO_DESONERACAO.AsInteger);

  Produto.infAdProd := '';
end;

procedure TfrmFechaVenda.Nota_Ide(NumNFe: string);
begin
  try
    NotaF.NFe.Ide.natOp := 'VENDA';
    NotaF.NFe.Ide.indFinal := cfNao;
    //if qryVendaCONSUMIDOR_FINAL.AsString = 'S' then
      NotaF.NFe.Ide.indFinal := cfConsumidorFinal;
    NotaF.NFe.Ide.indPres := pcOutros;

    NotaF.NFe.Ide.indIntermed := iiOperacaoSemIntermediador;

    NotaF.NFe.Ide.modelo := 55;
    NotaF.NFe.Ide.serie := dados.qryTerminal.FieldByName('SERIE').AsInteger;
    NotaF.NFe.Ide.nNF := StrToInt(NumNFe);
    NotaF.NFe.Ide.cNF := QRYNFE_MCNF.AsInteger;
    NotaF.NFe.Ide.dEmi := QRYNFE_MDATA_EMISSAO.Value;
    NotaF.NFe.Ide.dSaiEnt := QRYNFE_MDATA_SAIDA.Value + Time;
    NotaF.NFe.Ide.hSaiEnt := Now;
    NotaF.NFe.Ide.tpNF := tnEntrada;
    NotaF.NFe.Ide.tpNF := tnSaida;
    NotaF.NFe.Ide.tpEmis := TpcnTipoEmissao(Dados.qryVendasParametros.FieldByName('FORMAEMISSAO').Value);

    NotaF.NFe.Ide.tpAmb := TpcnTipoAmbiente(Dados.qryVendasParametros.FieldByName('AMBIENTE').Value);

    NotaF.NFe.Ide.indIntermed := TindIntermed(1);

    { TODO -oNFCe -cNFCE : 13-03-2021 Indicador de Intermediario Ambiente de Homologação }

    NotaF.NFe.Ide.verProc := '1.0';
    // Versão do seu sistema
    NotaF.NFe.Ide.cUF := Dados.qryEmpresaID_UF.Value;
    NotaF.NFe.Ide.cMunFG := Dados.qryEmpresaID_CIDADE.Value;
   { NotaF.NFe.Ide.idDest := doInterna;
    qryClientes.Locate('codigo', qryVendaID_CLIENTE.Value, []);
    if (qryClientesUF.Value <> Dados.qryEmpresaUF.Value) then
      NotaF.NFe.Ide.idDest := doInterestadual;}
    NotaF.NFe.Ide.finNFe := fnNormal;//TpcnFinalidadeNFe(qryVendaFINALIDADE.AsInteger);
    if Dados.qryEmpresaID_UF.Value = 23 then
     begin
      if TipoEmissao = 'OFF' then
      begin
        NotaF.NFe.ide.tpEmis := TpcnTipoEmissao(7);
        NotaF.NFe.ide.xJust := 'Problema de conexão Internet';
        NotaF.NFe.ide.dhCont := now;
      end;
     end else
     begin
     if TipoEmissao = 'OFF' then
      begin
        NotaF.NFe.ide.tpEmis := TpcnTipoEmissao(8);
        NotaF.NFe.ide.xJust := 'Problema de conexão Internet';
        NotaF.NFe.ide.dhCont := now;
      end;
     end;
    {if (dados.qryNFCE_DCFOP.Value = 5929) or (qryVendaCFOP.Value = 6929) then
    begin
      qryReferencia.First;
      while not qryReferencia.Eof do
      begin
        with NotaF.NFe.Ide.NFref.Add do
          refNFe := qryReferenciaREFERENCIA.Value;
        qryReferencia.Next;
      end;
    end
    else
    begin
      if (qryVendaFINALIDADE.Value = '1') then
      begin
        // nota complementar
        qryReferencia.First;
        while not qryReferencia.Eof do
        begin
          Referenciada := NotaF.NFe.Ide.NFref.Add;
          Referenciada.refNFe := qryReferenciaREFERENCIA.Value;
          qryReferencia.Next;
        end;
      end;
      if (qryVendaFINALIDADE.Value = '3') then
      // devolução
      begin
        qryReferencia.First;
        while not qryReferencia.Eof do
        begin
          with NotaF.NFe.Ide.NFref.Add do
          begin
            refNFe := qryReferenciaREFERENCIA.Value;
          end;
          qryReferencia.Next;
        end;
      end;
    end;}
    if Assigned(DmNFe.ACBrNFe.DANFE) then
      NotaF.NFe.Ide.tpImp := DmNFe.ACBrNFe.DANFE.TipoDANFE;
  except
    raise exception.Create('Erro na configuração da nota!');
  end;
end;

procedure TfrmFechaVenda.Nota_Emitente;
begin
  try
    if TiraPontos(Dados.qryEmpresaCNPJ.AsString) = '03904057000103' then
      NotaF.NFe.Emit.CNPJCPF := '0390405700010'
    else
      NotaF.NFe.Emit.CNPJCPF := SomenteNumeros(Dados.qryEmpresaCNPJ.AsString);
    NotaF.NFe.Emit.IE := TiraPontos(Dados.qryEmpresaIE.AsString);
    NotaF.NFe.Emit.xNome := Dados.qryEmpresaRAZAO.AsString;
    NotaF.NFe.Emit.xFant := Dados.qryEmpresaFANTASIA.AsString;
    NotaF.NFe.Emit.EnderEmit.fone := Dados.qryEmpresaFONE.AsString;
    NotaF.NFe.Emit.EnderEmit.CEP :=
      StrToInt(TiraPontos(Dados.qryEmpresaCEP.AsString));
    NotaF.NFe.Emit.EnderEmit.xLgr := Dados.qryEmpresaENDERECO.AsString;
    NotaF.NFe.Emit.EnderEmit.nro := Dados.qryEmpresaNUMERO.AsString;
    NotaF.NFe.Emit.EnderEmit.xCpl := Dados.qryEmpresaCOMPLEMENTO.AsString;
    NotaF.NFe.Emit.EnderEmit.xBairro := Dados.qryEmpresaBAIRRO.AsString;
    NotaF.NFe.Emit.EnderEmit.cMun := Dados.qryEmpresaID_CIDADE.AsInteger;
    NotaF.NFe.Emit.EnderEmit.xMun := Dados.qryEmpresaCIDADE.AsString;
    NotaF.NFe.Emit.EnderEmit.UF := Dados.qryEmpresaUF.AsString;
    NotaF.NFe.Emit.EnderEmit.cPais := 1058;
    NotaF.NFe.Emit.EnderEmit.xPais := 'BRASIL';
    NotaF.NFe.Emit.IEST := '';
    NotaF.NFe.Emit.IM := Dados.qryEmpresaIM.AsString;
    NotaF.NFe.Emit.CNAE := TiraPontos(Dados.qryEmpresaCNAE.AsString);
     //Comentado para testes

   { if (qryVendaFINALIDADE.Value = '3') and (qryVendaMOVIMENTO.Value = 'S') then
    begin
      if qryVendaBASEICMS.AsFloat > 0 then
        NotaF.NFe.Emit.CRT := crtRegimeNormal
      else
        NotaF.NFe.Emit.CRT := crtSimplesNacional;
    end
    else
    begin}
      case Dados.qryEmpresaCRT.Value of
        1:
          NotaF.NFe.Emit.CRT := crtSimplesNacional;
        2:
          NotaF.NFe.Emit.CRT := crtSimplesExcessoReceita;
        3:
          NotaF.NFe.Emit.CRT := crtRegimeNormal;
      end;
    {end; }

  except
    raise exception.Create('Erro no cadastro do emitente!');
  end;

end;

procedure TfrmFechaVenda.Nota_Destinatario;
begin
  Dados.qryconsulta.Close;
  Dados.qryconsulta.SQL.Clear;
  Dados.qryconsulta.SQL.Add('select ps.nome AS xpais, p.* from pessoa p');
  Dados.qryconsulta.SQL.Add(' left join paises ps on p.cpais = ps.codigo');
  Dados.qryconsulta.SQL.Add('where p.codigo=:cod');
  Dados.qryconsulta.Params[0].Value := QRYNFE_MID_CLIENTE.Value;
  Dados.qryconsulta.Open;
  try

    NotaF.NFe.Dest.CNPJCPF := SomenteNumeros(Dados.qryconsulta.FieldByName('CNPJ').AsString);
    NotaF.NFe.Dest.ISUF    := '';
    NotaF.NFe.Dest.xNome   := Dados.qryconsulta.FieldByName('RAZAO').Value;

    case StrToIntDef(Dados.qryconsulta.FieldByName('ISENTO').Value, 3) of
      0:
        begin
          NotaF.NFe.Dest.indIEDest := inContribuinte;
          NotaF.NFe.Dest.IE :=
            TiraPontos(Dados.qryconsulta.FieldByName('IE').Value);
        end;
      1:
        begin
          NotaF.NFe.Dest.indIEDest := inIsento;
          NotaF.NFe.Dest.IE :=
            TiraPontos(Dados.qryconsulta.FieldByName('IE').Value);
        end;
      2:
        begin
          NotaF.NFe.Dest.indIEDest := inNaoContribuinte;
          NotaF.NFe.Dest.IE := '';
        end;
      3:
        raise exception.Create
          ('Informe o Tipo de Contribuinte no cadastro de pessoas!');
    end;
    if trim(TiraPontos(Dados.qryconsulta.FieldByName('FONE1').AsString)) <> ''
    then
      NotaF.NFe.Dest.EnderDest.fone :=
        TiraPontos(Dados.qryconsulta.FieldByName('FONE1').AsString)
    else if trim(TiraPontos(Dados.qryconsulta.FieldByName('FONE2').AsString)) <> ''
    then
      NotaF.NFe.Dest.EnderDest.fone :=
        TiraPontos(Dados.qryconsulta.FieldByName('CELULAR1').AsString)
    else if trim(TiraPontos(Dados.qryconsulta.FieldByName('CELULAR1').AsString))
      <> '' then
      NotaF.NFe.Dest.EnderDest.fone :=
        TiraPontos(Dados.qryconsulta.FieldByName('CELULAR2').AsString)
    else
      NotaF.NFe.Dest.EnderDest.fone :=
        TiraPontos(Dados.qryconsulta.FieldByName('CELULAR2').AsString);

    NotaF.NFe.Dest.EnderDest.CEP :=
      StrToInt(TiraPontos(Dados.qryconsulta.FieldByName('CEP').AsString));
    NotaF.NFe.Dest.EnderDest.xLgr := Dados.qryconsulta.FieldByName
      ('ENDERECO').Value;
    NotaF.NFe.Dest.EnderDest.nro := Dados.qryconsulta.FieldByName
      ('NUMERO').Value;
    NotaF.NFe.Dest.EnderDest.xCpl := '';
    NotaF.NFe.Dest.EnderDest.xBairro := Dados.qryconsulta.FieldByName
      ('BAIRRO').Value;

    if not Dados.qryconsulta.FieldByName('CODMUN').IsNull then
      NotaF.NFe.Dest.EnderDest.cMun := Dados.qryconsulta.FieldByName('CODMUN').Value;

    NotaF.NFe.Dest.EnderDest.xMun := Dados.qryconsulta.FieldByName
      ('MUNICIPIO').Value;

    NotaF.NFe.Dest.EnderDest.UF := Dados.qryconsulta.FieldByName('UF').Value;
    if Dados.qryconsulta.FieldByName('CPAIS').AsString = '' then
    begin
      NotaF.NFe.Dest.EnderDest.cPais := 1058;
      NotaF.NFe.Dest.EnderDest.xPais := 'BRASIL';
    end
    else
    begin
      NotaF.NFe.Dest.EnderDest.cPais := Dados.qryconsulta.FieldByName('CPAIS').AsInteger;
      NotaF.NFe.Dest.EnderDest.xPais := Dados.qryconsulta.FieldByName('XPAIS').AsString;
      {if qryClientes.FieldByName('TIPO').AsString = 'ESTRANGEIRO' then begin
        NotaF.NFe.Ide.idDest := doExterior;
      end;   }
    end;

  except
    raise exception.Create('Erro no cadastro de destinatário!');
  end;
end;

procedure TfrmFechaVenda.Nota_Produto;
begin
  // Número sequencial, para cada item deve ser incrementado
  Produto.Prod.nItem := QRYNFE_DITEM.Value;
  Produto.Prod.xPed := QRYNFE_MNPEDIDO.Value;
  Produto.Prod.cProd := QRYNFE_DID_PRODUTO.AsString;
  Produto.Prod.cEAN := 'SEM GTIN';
  if Dados.qryEmpresaINFORMAR_GTIN.Value = 'S' then
  begin
    if (QRYNFE_DCOD_BARRA.Value <> 'SEM GTIN') and
      (QRYNFE_DCOD_BARRA.Value <> '777') and (trim(QRYNFE_DCOD_BARRA.Value) <> '')
    then
      Produto.Prod.cEAN := QRYNFE_DCOD_BARRA.Value;
  end;
  Produto.Prod.xProd := QRYNFE_DDESCRICAO.AsString;
  Produto.Prod.NCM   := QRYNFE_DNCM.AsString;
  // Tabela NCM disponível em  http://www.receita.fazenda.gov.br/Aliquotas/DownloadArqTIPI.htm
  Produto.Prod.EXTIPI := '';
  Produto.Prod.cfop := QRYNFE_DCFOP.AsString;
  Produto.Prod.uCom := QRYNFE_DUNIDADE.Value;
  Produto.Prod.qCom := QRYNFE_DQTD.AsFloat;
  Produto.Prod.vUnCom := QRYNFE_DPRECO.AsFloat;
  Produto.Prod.vProd := SimpleRoundTo(Produto.Prod.qCom * Produto.Prod.vUnCom, -2);
  Produto.Prod.nItemPed := QRYNFE_DNPEDIDO.AsString;
  Produto.Prod.cEANTrib := 'SEM GTIN';

  if Dados.qryEmpresaINFORMAR_GTIN.Value = 'S' then
  begin
    if (QRYNFE_DCOD_BARRA.Value <> 'SEM GTIN') and
      (QRYNFE_DCOD_BARRA.Value <> '777') and (trim(QRYNFE_DCOD_BARRA.Value) <> '')
    then
      Produto.Prod.cEANTrib := QRYNFE_DCOD_BARRA.Value;
  end;

  Produto.Prod.uTrib   := ifThen(QRYNFE_DUNIDADE_TRIBUTARIA.AsString <> '',
                                 QRYNFE_DUNIDADE_TRIBUTARIA.AsString, 'UN');
  Produto.Prod.qTrib   := QRYNFE_DQTD.AsFloat;
  Produto.Prod.vUnTrib := QRYNFE_DPRECO.AsFloat;
  Produto.Prod.vOutro  := QRYNFE_DOUTROS.AsFloat;
  Produto.Prod.vFrete  := QRYNFE_DFRETE.AsFloat;
  Produto.Prod.vSeg    := QRYNFE_DSEGURO.AsFloat;
  Produto.Prod.vDesc   := QRYNFE_DDESCONTO.AsFloat;
end;

procedure TfrmFechaVenda.GerarNFCe(NumNFe: String);
var
  vMsg: string;
  FAliqDeson: Extended;
  FTOTALDESON: Extended;
  vFatoGeradorMunicipio: integer;
  vNCMValidado: string;
  vCSIBS: string;
  vCClassTrib: string;
  vCSTIBS: string;
  vTipoNotaCredito, vTipoNotaDebito: string;
  LResultado: TIBSCBSNFe;
  LResReforma: TResultadoReforma;
  LTipoOperacao: TTipoOperacao;
  LValor: Currency;
  lUf: string;
  LGrupoTrib: uHelperReformaTributaria.TCClassTribGrupo;
  { Flags por nota: os grupos do IBSCBSTot dependem do CONJUNTO dos itens,
    e nao apenas do ultimo item processado (D19). }
  LNadaCalcularIBSCBS, LNadaMono, LNadaTransfCred: Boolean;
begin
  totalIS := 0;  totalBCIBSCBS := 0;  totalIBS  := 0;  totalvCredPres := 0;
  totalCredPresCondSus  := 0;   totalDifUF := 0;   totalDevTribUF := 0;   totalIBSUF := 0;
  totalIBSMun := 0;   totalDifMun := 0;   totalDevTribMun := 0;
  totalCBSDif := 0;    totalCBSDevTrib := 0;   totalCBS := 0;   totalCBSCredPres := 0;  totalCBSCredPresCondSus := 0;
  totalIBSMono := 0;  totalCBSMono := 0;  totalIBSMonoReten := 0;   totalCBSMonoReten := 0;  totalIBSMonoRet := 0;
  totalCBSMonoRet := 0;   totalIBSEstCred := 0;   totalCBSEstCred := 0;   totalIBSCBSISNF := 0;
  LNadaCalcularIBSCBS := False;  LNadaMono := False;  LNadaTransfCred := False;

  try
    vMsg := '';
    FAliqDeson := 0;
    FTOTALDESON := 0;

    with dmnfe.ACBrNFe.NotasFiscais.add.NFe do
    begin
      ide.cNF := dados.qryNFCE_MCNF.AsInteger;
      // Caso não seja preenchido será gerado um número aleatório pelo componente
      ide.natOp := 'VENDA';
      ide.indPag := ipVista;
      ide.Modelo := 65;

      if dados.qryVendasParametros.FieldByName('TIPO_APLICATIVO').Value = 'S' then
        ide.Modelo := 59;

      ide.serie := dados.qryTerminal.FieldByName('SERIE').AsInteger;
      ide.nNF := StrToInt(NumNFe);

      vFatoGeradorMunicipio := DeterminarFatoGeradorMunicipio();
      if vFatoGeradorMunicipio > 0 then
      begin
        dados.qryExecute.Close;
        dados.qryExecute.SQL.Text :=
          'UPDATE NFCE_MASTER SET CMUN_FG_IBS = :CMUN WHERE FK_VENDA = :FK_VENDA';
        dados.qryExecute.Params[0].AsInteger := vFatoGeradorMunicipio;
        dados.qryExecute.Params[1].AsInteger := qryVendaCODIGO.Value;
        dados.qryExecute.ExecSQL;
      end;

      DeterminarTipoNota(vTipoNotaCredito, vTipoNotaDebito);

      // Salva o numero da NFC-e corretamente
      dados.qryConsulta.Close;
      dados.qryConsulta.SQL.Text :=
        'UPDATE NFCE_MASTER SET NUMERO = :NNF WHERE FK_VENDA = :FK_VENDA';
        //'UPDATE NFCE_MASTER SET NUMERO =:NNF, TIPO_NOTA_DEBITO = :DEBITO, '+
        //'TIPO_NOTA_CREDITO = :CREDITO WHERE FK_VENDA = :FK_VENDA';
      dados.qryConsulta.Params[0].AsInteger := StrToInt(NumNFe);
      //dados.qryConsulta.Params[1].AsString := vTipoNotaDebito;
      //dados.qryConsulta.Params[2].AsString := vTipoNotaCredito;
      dados.qryConsulta.Params[1].AsInteger := qryVendaCODIGO.Value;
      dados.qryConsulta.ExecSQL;

      ide.dEmi := now;
      // Ide.dSaiEnt := now;
      // Ide.hSaiEnt := now;
      ide.tpNF := tnSaida;
      if TipoEmissao = 'ON' then
        ide.tpEmis := TpcnTipoEmissao(0);

     //CONTINGENCIA OFFLINE
     if Dados.qryEmpresaID_UF.Value = 23 then
     begin
      if TipoEmissao = 'OFF' then
      begin
        ide.tpEmis := TpcnTipoEmissao(7);
        ide.xJust := 'Problema de conexão Internet';
        ide.dhCont := now;
      end;
     end else
     begin
     if TipoEmissao = 'OFF' then
      begin
        ide.tpEmis := TpcnTipoEmissao(8);
        ide.xJust := 'Problema de conexão Internet';
        ide.dhCont := now;
      end;
     end;
      // não mudar é forma de emissão mesmo

      if dados.qryVendasParametros.FieldByName('AMBIENTE').Value = 0 then
        ide.tpAmb := taProducao
      else
        ide.tpAmb := taHomologacao;

      ide.cUF := dados.qryEmpresaID_UF.Value;
      ide.cMunFG := dados.qryEmpresaID_CIDADE.Value;
      ide.finNFe := fnNormal;
      ide.tpImp := tiNFCe;
      ide.indFinal := cfConsumidorFinal;
      ide.indPres := pcPresencial;

      // Implementações Arthur 15/10/25
      Ide.tpNFDebito := tdNenhum;
      Ide.tpNFCredito := tcNenhum;
      {Ide.gCompraGov.tpEnteGov := tcgEstados;
      Ide.gCompraGov.pRedutor := 5;
      Ide.gCompraGov.tpOperGov := togFornecimento;}

      ConfigurarDadosEmitente;
      ConfigurarDadosDestinatario;

      FTotalNotaCalculado := 0;
      FTotalBC_IBSCBS := 0;
      FTotalTrib := 0;
      FTotalBC := 0;
      FTotalICMS := 0;
      FTotalBCST := 0;
      FTotalST := 0;
      FTotalFCP := 0;
      FTotalFCPST := 0;
      FTotalDesc := 0;
      FTotalPIS := 0;
      FTotalCOFINS := 0;
      FTotal_vIBSUF := 0;
      FTotal_vIBSMun := 0;
      FTotal_vCBS := 0;
      FTotal_vIBS := 0;

      dados.qryNFCE_D.First;
      while not dados.qryNFCE_D.Eof do
      begin
        with Det.add do
        begin
          Prod.xProd := dados.QRYNFCE_DDESCRICAO.AsString;
          Prod.nItem := dados.qryNFCE_DITEM.Value;
          Prod.cProd := dados.qryNFCE_DID_PRODUTO.AsString;

          vNCMValidado := ValidarNCMComReformaTributaria
          (dados.QRYNFCE_DID_PRODUTO.Value, vCSIBS, vCClassTrib);
          if vNCMValidado = '' then
            raise Exception.Create('NCM não encontrado para o produto: ' +
                                    dados.QRYNFCE_DDESCRICAO.AsString);

          Prod.NCM := vNCMValidado;

          ConfigurarGTINEAN(Prod);

          Prod.EXTIPI := '';

          if not ValidarCFOP(dados.qryNFCE_DCFOP.AsString, dados.qryEmpresaUF.Value, Dest.EnderDest.UF) then
            raise Exception.Create('CFOP inválido para esta operação: ' + dados.QRYNFCE_DCFOP.AsString);

          Prod.CFOP := dados.qryNFCE_DCFOP.AsString;
          Prod.uCom := dados.QRYNFCE_DUNIDADE.AsString;
          Prod.qCom := dados.QRYNFCE_DQTD.AsFloat;;
          Prod.vUnCom := dados.QRYNFCE_DPRECO.AsFloat;
          Prod.vProd := SimpleRoundTo(Prod.qCom * Prod.vUnCom, -2);

          Prod.cEANTrib := Prod.cEAN;

          Prod.uTrib := dados.QRYNFCE_DUNIDADE.AsString;
          Prod.qTrib := dados.QRYNFCE_DQTD.AsFloat;
          Prod.vUnTrib := dados.QRYNFCE_DPRECO.AsFloat;

          Prod.vOutro := dados.qryNFCE_DOUTROS.AsFloat;
          Prod.vFrete := 0;
          Prod.vSeg := 0;
          Prod.vDesc := dados.QRYNFCE_DVDESCONTO.AsFloat;

          if trim(dados.QRYNFCE_DCEST.Value) <> '' then
            Prod.CEST := dados.QRYNFCE_DCEST.Value;

          BuscarDadosProdutoComIBSCBS(dados.QRYNFCE_DID_PRODUTO.Value, vCSTIBS, vCClassTrib);

          // pesquisa produto
          dados.qryConsulta.Close;
          dados.qryConsulta.SQL.Text :=
          'SELECT P.COD_BENEFICIO, P.ORIGEM, P.MOTIVO_DESONERACAO, P.COMBUSTIVEL, ' +
          'COALESCE(P.ANP, ''0'') AS ANP, P.GLP, P.GNN, P.GNI, P.PESO_LIQ, P.DESCRICAO, ' +
          'COALESCE(P.ALIQ_IBS_UF, E.ALIQ_IBS_UF) AS ALIQ_IBS_UF, COALESCE(P.ALIQ_IBS_MUN, ' +
          'E.ALIQ_IBS_MUN) AS ALIQ_IBS_MUN, COALESCE(P.ALIQ_CBS, E.ALIQ_CBS) AS ALIQ_CBS, ' +
          'COALESCE(P.CST_IBS_CBS, N.CST_IBS_CBS, I.CST_IBS_CBS, E.CST_IBS_CBS) AS CST_IBS_CBS, ' +
          'COALESCE(P.CCLASS_TRIB, N.CCLASS_TRIB, I.CCLASS_TRIB, E.CCLASS_TRIB) AS CCLASS_TRIB ' +
          'FROM PRODUTO P ' +
          'CROSS JOIN EMPRESA E ' +
          'LEFT JOIN DFE_NCM_NBS_IBS_CBS N ON N.NCM_NBS = P.NCM ' +
          'LEFT JOIN IBPT I ON I.CODIGO = P.NCM AND I.TIPO = ''NCM'' ' +
          'WHERE P.CODIGO = :ID AND E.CODIGO = :EMPRESA';
          dados.qryConsulta.Params[0].Value := dados.qryNFCE_DID_PRODUTO.Value;
          dados.qryConsulta.Params[1].Value := dados.qryEmpresaCODIGO.Value;
          dados.qryConsulta.Open;


          Prod.cBenef := dados.qryConsulta.FieldByName('COD_BENEFICIO').AsString;

          // combustivel

          if dados.qryConsulta.FieldByName('combustivel').AsString = 'S' then
          begin
            Prod.comb.cProdANP := dados.qryConsulta.FieldByName('ANP').AsInteger;
            Prod.comb.descANP := dados.qryConsulta.FieldByName('DESCRICAO').AsString;
            Prod.comb.UFcons := Dest.EnderDest.UF;
            Prod.comb.pGLP := dados.qryConsulta.FieldByName('GLP').AsFloat;
            Prod.comb.pGNn := dados.qryConsulta.FieldByName('GNN').AsFloat;
            Prod.comb.pGNi := dados.qryConsulta.FieldByName('GNI').AsFloat;
            Prod.comb.vPart := dados.qryConsulta.FieldByName('PESO_LIQ').AsFloat;
          end;
          // Arthur
          Prod.indBemMovelUsado := tieNenhum;

          LValor := dados.QRYNFCE_DPRECO.AsCurrency;
          LUf := dados.qryEmpresaUF.AsString;

          with Imposto do
          begin
            LResultado := FIntegrador.CalcularNFeCompleto(
                  vNCMValidado,
                  LUf,
                  dados.qryEmpresaID_CIDADE.AsInteger,
                  LValor,
                  LTipoOperacao,
                  Date,
                  dados.qryNFCE_DCFOP.AsString
                );

            LResReforma := TReformaHelper.ResolverTributacao
                          (vNCMValidado, LResultado.cClassTrib, LUf, Date);

            if not TReformaHelper.ValidaCClassTribXNCM(LResReforma.cClassTrib, vNCMValidado) then
                 raise Exception.Create('cClassTrib incompatível com NCM ' + vNCMValidado);

            LGrupoTrib := LResReforma.Grupo;
//LResReforma.Grupo;

            // Atualizar apenas se resolver retornou um cClassTrib diferente (fallback aplicado)
            if LResReforma.cClassTrib <> LResultado.cClassTrib then
            begin
              LResultado.CST := LResReforma.CST;
              LResultado.cClassTrib := LResReforma.cClassTrib;
                  // IMPORTANTE: Recalcular redução para o novo cClassTrib (fallback)
              // pois a redução anterior era para o cClassTrib original
              LResultado.pRedAliqCBS := FIntegrador.ObterPercentualReducaoPorClassTribEUF(LResultado.cClassTrib, LUF, 2);
              LResultado.pRedAliqIBSUF := FIntegrador.ObterPercentualReducaoPorClassTribEUF(LResultado.cClassTrib, LUF, 3);
              LResultado.pRedAliqIBSMun := FIntegrador.ObterPercentualReducaoPorClassTribEUF(LResultado.cClassTrib, LUF, 4);

              { Recalcular alíquotas efetivas com a nova redução }
              LResultado.pAliqEfetCBS := RoundTo(LResultado.AliquotaCBS * (1 - LResultado.pRedAliqCBS / 100), -4);
              LResultado.pAliqEfetIBSUF := RoundTo(LResultado.AliquotaIBSUF * (1 - LResultado.pRedAliqIBSUF / 100), -4);
              LResultado.pAliqEfetIBSMun := RoundTo(LResultado.AliquotaIBSMun * (1 - LResultado.pRedAliqIBSMun / 100), -4);

              { Recalcular valores }
              LResultado.ValorCBS := RoundTo(LValor * (LResultado.pAliqEfetCBS / 100), -2);
              LResultado.ValorIBSUF := RoundTo(LValor * (LResultado.pAliqEfetIBSUF / 100), -2);
              LResultado.ValorIBSMun := RoundTo(LValor * (LResultado.pAliqEfetIBSMun / 100), -2);

            end;

            IBSCBS.indDoacao := tieNenhum;
            IBSCBS.cClassTrib := LResultado.cClassTrib;

            { Acumuladores por item (D19): os totalizadores da nota sao a soma
              de todos os itens e nao dependem do ultimo item do laco. }
            totalIS := totalIS + LResultado.ValorIS;
            totalIBSCBSISNF := totalIBSCBSISNF + LResultado.TotalTributos;

            if LResReforma.PodeCalcular then
              LNadaCalcularIBSCBS := True;
            if TReformaHelper.PodeIBSCBSMono(LResReforma.cClassTrib) then
              LNadaMono := True;
            if TReformaHelper.PodeTransfCredito(LResReforma.cClassTrib) then
              LNadaTransfCred := True;

             //  Informa  es do tributo: Imposto Seletivo s  para 2027 e para os
             //  os produtos nocivos ao meio ambiente e a sa de.
             { O Imposto Seletivo (IS) e a tributacao do item sao calculados pelo
               motor oficial (uIntegracaoNFeReforma.CalcularValores) a partir do
               cClassTrib e das tabelas de aliquota/IS do banco. O bloco antigo de
               exemplo (vBCIS=100, pIS=5, uTrib='UNIDAD') foi removido por gerar
               valores ficticios no XML. }

             {
               Utilize os CST (cst000, cst200, cst220, cst510 e cst550) e os cClassTrib
               correspondentes para gerar o grupo IBSCBS
               Utilize o CST cst620 e os cClassTrib correspondentes para gerar o grupo
               IBSCBSMono
               Utilize o CST cst800 e os cClassTrib correspondentes para gerar o grupo
               gTransfCred
               Utilize o CST cst810 e os cClassTrib correspondentes para gerar o grupo
               gCredPresIBSZFM
             }

             //  Informa  es do tributo: IBS / CBS
             { Converter string CST para enum TCSTIBSCBS }
            if LResultado.CST = '000' then
               IBSCBS.CST := cst000
             else if LResultado.CST = '011' then
               IBSCBS.CST := cst011
             else if LResultado.CST = '200' then
               IBSCBS.CST := cst200
             else if LResultado.CST = '220' then
               IBSCBS.CST := cst220
             else if LResultado.CST = '400' then
               IBSCBS.CST := cst400
             else if LResultado.CST = '410' then
               IBSCBS.CST := cst410
             else if LResultado.CST = '510' then
               IBSCBS.CST := cst510
             else if LResultado.CST = '550' then
               IBSCBS.CST := cst550
             else if LResultado.CST = '620' then
               IBSCBS.CST := cst620
             else if LResultado.CST = '800' then
               IBSCBS.CST := cst800
             else if LResultado.CST = '810' then
               IBSCBS.CST := cst810
             else if LResultado.CST = '811' then
               IBSCBS.CST := cst811
             else
               IBSCBS.CST := cst000;


             //   IBSCBS.cClassTrib := LResultado.cClassTrib;


                // ============================================================
               // gIBSCBS (cálculo detalhado) — só quando PodeCalcular
               // ============================================================
               if LResReforma.PodeCalcular then
               begin
             //  var LResReforma: TResultadoReforma;
                 // Base de cálculo
                 IBSCBS.gIBSCBS.vBC := LResultado.vBC;
                 FTotalBC_IBSCBS := FTotalBC_IBSCBS + LResultado.vBC;

                 // ========== IBS UF ==========
                 IBSCBS.gIBSCBS.gIBSUF.pIBSUF := LResultado.AliquotaIBSUF;
                 IBSCBS.gIBSCBS.gIBSUF.vIBSUF := LResultado.ValorIBSUF;
                 FTotal_vIBSUF := FTotal_vIBSUF + LResultado.ValorIBSUF;

                 IBSCBS.gIBSCBS.gIBSUF.gDif.pDif := LResultado.pDifIBSUF;
                 IBSCBS.gIBSCBS.gIBSUF.gDif.vDif := LResultado.vDifIBSUF;
                 FTotalDifUF := FTotalDifUF + LResultado.vDifIBSUF;

                 IBSCBS.gIBSCBS.gIBSUF.gDevTrib.vDevTrib := LResultado.vDevTribIBSUF;
                 FTotalDevTribUF := FTotalDevTribUF + LResultado.vDevTribIBSUF;

                 // gRed: só quando permitido/obrigatório OU quando houver redução realmente
                 if ((LResReforma.PodeReducao) or (LResReforma.ReducaoObrigatoria)) and
                    ((LResultado.pRedAliqIBSUF > 0) or (LResReforma.ReducaoObrigatoria)) then
                 begin
             //  var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBS.gIBSUF.gRed.pRedAliq := LResultado.pRedAliqIBSUF;
                   // pAliqEfet: se integrador não vier preenchido, usa a própria pIBSUF
                 if (LResultado.cClassTrib = '200003') and (LUF = 'AC') then
                     IBSCBS.gIBSCBS.gIBSUF.gRed.pAliqEfet := 0//LResultado.pAliqEfetIBSUF
                   else
                   if LResultado.pAliqEfetIBSUF > 0 then
                     IBSCBS.gIBSCBS.gIBSUF.gRed.pAliqEfet := LResultado.pAliqEfetIBSUF
                   else
                     IBSCBS.gIBSCBS.gIBSUF.gRed.pAliqEfet := LResultado.AliquotaIBSUF;
                 end;

                 // ========== IBS Município ==========
                 IBSCBS.gIBSCBS.gIBSMun.pIBSMun := LResultado.AliquotaIBSMun;
                 IBSCBS.gIBSCBS.gIBSMun.vIBSMun := LResultado.ValorIBSMun;
                 FTotal_vIBSMun := FTotal_vIBSMun + LResultado.ValorIBSMun;

                 IBSCBS.gIBSCBS.gIBSMun.gDif.pDif := LResultado.pDifIBSMun;
                 IBSCBS.gIBSCBS.gIBSMun.gDif.vDif := LResultado.vDifIBSMun;
                 FTotalDifMun := FTotalDifMun + LResultado.vDifIBSMun;

                 IBSCBS.gIBSCBS.gIBSMun.gDevTrib.vDevTrib := LResultado.vDevTribIBSMun;
                 FTotalDevTribMun := FTotalDevTribMun + LResultado.vDevTribIBSMun;

                 if ((LResReforma.PodeReducao) or (LResReforma.ReducaoObrigatoria)) and
                    ((LResultado.pRedAliqIBSMun > 0) or (LResReforma.ReducaoObrigatoria)) then
                 begin
             //  var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBS.gIBSMun.gRed.pRedAliq := LResultado.pRedAliqIBSMun;
                   if LResultado.pAliqEfetIBSMun > 0 then
                     IBSCBS.gIBSCBS.gIBSMun.gRed.pAliqEfet := LResultado.pAliqEfetIBSMun
                   else
                     IBSCBS.gIBSCBS.gIBSMun.gRed.pAliqEfet := LResultado.AliquotaIBSMun;
                 end;

                 // Total IBS do item
                 IBSCBS.gIBSCBS.vIBS := LResultado.ValorIBSUF + LResultado.ValorIBSMun;
                // totalIBS := totalIBS + IBSCBS.gIBSCBS.vIBS;

                 // ========== CBS ==========
                 IBSCBS.gIBSCBS.gCBS.pCBS := LResultado.AliquotaCBS;
                 IBSCBS.gIBSCBS.gCBS.vCBS := LResultado.ValorCBS;
                 FTotal_vCBS := FTotal_vCBS + LResultado.ValorCBS;

                 IBSCBS.gIBSCBS.gCBS.gDif.pDif := LResultado.pDifCBS;
                 IBSCBS.gIBSCBS.gCBS.gDif.vDif := LResultado.vDifCBS;
                 FTotal_vCBSDif := FTotal_vCBSDif + LResultado.vDifCBS;

                 IBSCBS.gIBSCBS.gCBS.gDevTrib.vDevTrib := LResultado.vDevTribCBS;
                 FTotal_vCBSDevTrib := FTotal_vCBSDevTrib + LResultado.vDevTribCBS;

                 if ((LResReforma.PodeReducao) or (LResReforma.ReducaoObrigatoria)) and
                    ((LResultado.pRedAliqCBS > 0) or (LResReforma.ReducaoObrigatoria)) then
                 begin
             //  var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBS.gCBS.gRed.pRedAliq := LResultado.pRedAliqCBS;
                   if (LResultado.cClassTrib = '200003') and (LUF = 'AC') then
                     IBSCBS.gIBSCBS.gCBS.gRed.pAliqEfet := 0//LResultado.pAliqEfetIBSUF
                   else
                   if LResultado.pAliqEfetCBS > 0 then
                     IBSCBS.gIBSCBS.gCBS.gRed.pAliqEfet := LResultado.pAliqEfetCBS
                   else
                     IBSCBS.gIBSCBS.gCBS.gRed.pAliqEfet := LResultado.AliquotaCBS;
                 end;

                 // gTribRegular — somente quando permitido pelo cClassTrib
                 if (LResultado.tributacaoRegularCBS.tributoDevido > 0) and LResReforma.PodeTribRegular then
                 begin
              // var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBS.gTribRegular.CSTReg := IBSCBS.CST;
                   IBSCBS.gIBSCBS.gTribRegular.cClassTribReg := LResultado.cClassTrib;
                   IBSCBS.gIBSCBS.gTribRegular.pAliqEfetRegIBSUF := LResultado.tributacaoRegularIBSUF.aliquotaEfetiva;
                   IBSCBS.gIBSCBS.gTribRegular.vTribRegIBSUF := LResultado.tributacaoRegularIBSUF.tributoDevido;
                   IBSCBS.gIBSCBS.gTribRegular.pAliqEfetRegIBSMun := LResultado.tributacaoRegularIBSMun.aliquotaEfetiva;
                   IBSCBS.gIBSCBS.gTribRegular.vTribRegIBSMun := LResultado.tributacaoRegularIBSMun.tributoDevido;
                   IBSCBS.gIBSCBS.gTribRegular.pAliqEfetRegCBS := LResultado.tributacaoRegularCBS.aliquotaEfetiva;
                   IBSCBS.gIBSCBS.gTribRegular.vTribRegCBS := LResultado.tributacaoRegularCBS.tributoDevido;
                 end;
               end; // PodeCalcular

               // ============================================================
               // Monofasia / Transferência / ZFM (mantém seu comportamento)
               // ============================================================

               if LGrupoTrib = uHelperReformaTributaria.ctMonofasico then
               begin
               //var LResReforma: TResultadoReforma;
                 if LResultado.grupoMonofasia.tributoMonofasico.valor > 0 then
                 begin
             //  var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBSMono.gMonoPadrao.qBCMono := LResultado.grupoMonofasia.tributoMonofasico.quantidade;
                   IBSCBS.gIBSCBSMono.gMonoPadrao.adRemCBS := LResultado.grupoMonofasia.tributoMonofasico.aliquotaAdRem;
                   IBSCBS.gIBSCBSMono.gMonoPadrao.adRemIBS := LResultado.grupoMonofasia.tributoMonofasico.aliquotaAdRem;
                   IBSCBS.gIBSCBSMono.gMonoPadrao.vCBSMono := LResultado.grupoMonofasia.tributoMonofasico.valor;
                   IBSCBS.gIBSCBSMono.gMonoPadrao.vIBSMono := LResultado.grupoMonofasia.tributoMonofasico.valor;
                   FTotalCBSMono := FTotalCBSMono + LResultado.grupoMonofasia.tributoMonofasico.valor;
                   FTotalIBSMono := FTotalIBSMono + LResultado.grupoMonofasia.tributoMonofasico.valor;
                 end;

                 if LResultado.grupoMonofasia.tributoSujeitoRetencao.valor > 0 then
                 begin
             //  var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBSMono.gMonoReten.qBCMonoReten := LResultado.grupoMonofasia.tributoSujeitoRetencao.quantidade;
                   IBSCBS.gIBSCBSMono.gMonoReten.adRemIBSReten := LResultado.grupoMonofasia.tributoSujeitoRetencao.aliquotaAdRem;
                   IBSCBS.gIBSCBSMono.gMonoReten.vIBSMonoReten := LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;
                   IBSCBS.gIBSCBSMono.gMonoReten.vCBSMonoReten := LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;
                   FTotalCBSMonoReten := FTotalCBSMonoReten + LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;
                   FTotalIBSMonoReten := FTotalIBSMonoReten + LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;
                 end;

                 if LResultado.grupoMonofasia.tributoRetido.valor > 0 then
                 begin
              // var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBSMono.gMonoRet.qBCMonoRet := LResultado.grupoMonofasia.tributoRetido.quantidade;
                   IBSCBS.gIBSCBSMono.gMonoRet.adRemIBSRet := LResultado.grupoMonofasia.tributoRetido.aliquotaAdRem;
                   IBSCBS.gIBSCBSMono.gMonoRet.vIBSMonoRet := LResultado.grupoMonofasia.tributoRetido.valor;
                   IBSCBS.gIBSCBSMono.gMonoRet.vCBSMonoRet := LResultado.grupoMonofasia.tributoRetido.valor;
                   FTotalIBSMonoRet := FTotalIBSMonoRet + LResultado.grupoMonofasia.tributoRetido.valor;
                   FTotalCBSMonoRet := FTotalCBSMonoRet + LResultado.grupoMonofasia.tributoRetido.valor;
                 end;

                 if LResultado.grupoMonofasia.tributoDiferido.valor > 0 then
                 begin
            //   var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBSMono.gMonoDif.pDifIBS := LResultado.diferimentoIBSUF.pDif;
                   IBSCBS.gIBSCBSMono.gMonoDif.vIBSMonoDif := LResultado.grupoMonofasia.tributoDiferido.valor;
                   IBSCBS.gIBSCBSMono.gMonoDif.pDifCBS := LResultado.diferimentoCBS.pDif;
                   IBSCBS.gIBSCBSMono.gMonoDif.vCBSMonoDif := LResultado.grupoMonofasia.tributoDiferido.valor;
                //   totalDifMun := totalDifMun + LResultado.grupoMonofasia.tributoDiferido.valor;
                //   totalCBSDif := totalCBSDif + LResultado.grupoMonofasia.tributoDiferido.valor;
                 end;

                 if (LResultado.vIBSMono > 0) and (LResultado.vCBSMono > 0) then
                 begin
    //           var LResReforma: TResultadoReforma;
                   IBSCBS.gIBSCBSMono.vTotIBSMonoItem := LResultado.vIBSMono;
                   IBSCBS.gIBSCBSMono.vTotCBSMonoItem := LResultado.vCBSMono;
                 end;
               end;

               // Estorno de Crédito
               IBSCBS.gEstornoCred.vIBSEstCred := LResultado.vIBSEstCred;
               FTotalIBSEstCred := FTotalIBSEstCred + LResultado.vIBSEstCred;
               IBSCBS.gEstornoCred.vCBSEstCred := LResultado.vCBSEstCred;
               FTotalCBSEstCred := FTotalCBSEstCred + LResultado.vCBSEstCred;

               // Crédito Presumido Operacional
               if (LResultado.vCredPresCBS > 0) or (LResultado.vCredPresIBS > 0) then
               begin
  //             var LResReforma: TResultadoReforma;
                 IBSCBS.gCredPresOper.cCredPres := cpNenhum;
                 IBSCBS.gCredPresOper.vBCCredPres := LResultado.vBC;

                 IBSCBS.gCredPresOper.gCBSCredPres.pCredPres := LResultado.tributacaoRegularCBS.aliquotaEfetiva;
                 IBSCBS.gCredPresOper.gCBSCredPres.vCredPres := LResultado.vCredPresCBS;
                 IBSCBS.gCredPresOper.gCBSCredPres.vCredPresCondSus := LResultado.vCredPresCondSusCBS;
                 FTotalCBSCredPres := FTotalCBSCredPres + LResultado.vCredPresCBS;
                 FTotalCBSCredPresCondSus := FTotalCBSCredPresCondSus + LResultado.vCredPresCondSusCBS;

                 IBSCBS.gCredPresOper.gIBSCredPres.pCredPres := LResultado.tributacaoRegularIBSUF.aliquotaEfetiva;
                 IBSCBS.gCredPresOper.gIBSCredPres.vCredPres := LResultado.vCredPresIBS;
                 IBSCBS.gCredPresOper.gIBSCredPres.vCredPresCondSus := LResultado.vCredPresCondSusIBS;
                 FTotalvCredPres := FTotalvCredPres + LResultado.vCredPresIBS;
                 FTotalCredPresCondSus := FTotalCredPresCondSus + LResultado.vCredPresCondSusIBS;
               end;

               // Crédito Presumido ZFM
               if LGrupoTrib = uHelperReformaTributaria.ctCredPresZFM then
                 IBSCBS.gCredPresIBSZFM.vCredPresIBSZFM := LResultado.vCredPresIBS;

               // Transferência de Crédito
               if LGrupoTrib = uHelperReformaTributaria.ctTransfCredito then
               begin
//               var LResReforma: TResultadoReforma;
                 IBSCBS.gTransfCred.vIBS := LResultado.vCredPresIBS;
                 IBSCBS.gTransfCred.vCBS := LResultado.vCredPresCBS;
               end;




            {vTotTrib := SimpleRoundTo(
                      dados.QRYNFCE_DTRIB_MUN.AsFloat +
                      dados.QRYNFCE_DTRIB_IMP.AsFloat +
                      dados.QRYNFCE_DTRIB_EST.AsFloat +     YGOR - 12/01/2026
                      dados.QRYNFCE_DTRIB_FED.AsFloat,
                    -2);

            FTotalTrib := FTotalTrib + vTotTrib;      }

            ConfigurarICMS(FAliqDeson, FTOTALDESON, vMsg);

            ConfigurarPIS;

            ConfigurarCOFINS;

            dados.qryConsulta.Close;
            dados.qryConsulta.SQL.Text :=
              'SELECT P.COD_BENEFICIO, P.ORIGEM, P.MOTIVO_DESONERACAO, P.COMBUSTIVEL, ' +
              'COALESCE(P.ANP, ''0'') AS ANP, P.GLP, P.GNN, P.GNI, P.PESO_LIQ, P.DESCRICAO, ' +
              'COALESCE(P.ALIQ_IBS_UF, E.ALIQ_IBS_UF) AS ALIQ_IBS_UF, COALESCE(P.ALIQ_IBS_MUN, ' +
              'E.ALIQ_IBS_MUN) AS ALIQ_IBS_MUN, COALESCE(P.ALIQ_CBS, E.ALIQ_CBS) AS ALIQ_CBS, ' +
              'COALESCE(P.CST_IBS_CBS, N.CST_IBS_CBS, I.CST_IBS_CBS, E.CST_IBS_CBS) AS CST_IBS_CBS, ' +
              'COALESCE(P.CCLASS_TRIB, N.CCLASS_TRIB, I.CCLASS_TRIB, E.CCLASS_TRIB) AS CCLASS_TRIB ' +
              'FROM PRODUTO P ' +
              'CROSS JOIN EMPRESA E ' +
              'LEFT JOIN DFE_NCM_NBS_IBS_CBS N ON N.NCM_NBS = P.NCM ' +
              'LEFT JOIN IBPT I ON I.CODIGO = P.NCM AND I.TIPO = ''NCM'' ' +
              'WHERE P.CODIGO = :ID AND E.CODIGO = :EMPRESA';
            dados.qryConsulta.Params[0].Value := dados.qryNFCE_DID_PRODUTO.Value;
            dados.qryConsulta.Params[1].Value := dados.qryEmpresaCODIGO.Value;
            dados.qryConsulta.Open;

            //ConfigurarIBSCBS(Det.Items[Det.Count - 1]); YGOR - 12/01/2026

            {FTotal_vIBSUF := FTotal_vIBSUF + Imposto.IBSCBS.gIBSCBS.gIBSUF.vIBSUF;  YGOR - 12/01/2026
            FTotal_vIBSMun := FTotal_vIBSMun + Imposto.IBSCBS.gIBSCBS.gIBSMun.vIBSMun;
            FTotal_vCBS := FTotal_vCBS + Imposto.IBSCBS.gIBSCBS.gCBS.vCBS;

            FTotal_vIBS := FTotal_vIBS + Imposto.IBSCBS.gIBSCBS.vIBS; }
          end;

          {FTotalBC_IBSCBS := FTotalBC_IBSCBS + Imposto.IBSCBS.gIBSCBS.vBC; YGOR - 12/01/2026 }

          FTotalBC    := FTotalBC + Imposto.ICMS.vBC;
          FTotalICMS  := FTotalICMS + Imposto.ICMS.vICMS;
          FTotalBCST  := FTotalBCST + Imposto.ICMS.vBCST;
          FTotalST    := FTotalST + Imposto.ICMS.vICMSST;
          FTotalFCP   := FTotalFCP + Imposto.ICMS.vFCP;
          FTotalFCPST := FTotalFCPST + Imposto.ICMS.vFCPST;

          FTotalPIS    := FTotalPIS + Imposto.PIS.vPIS;
          FTotalCOFINS := FTotalCOFINS + Imposto.COFINS.vCOFINS;

          var vItemTotal: Currency;
          vItemTotal := Prod.vProd;
          vItemTotal := vItemTotal - Prod.vDesc;
          vItemTotal := vItemTotal + Prod.vFrete;
          vItemTotal := vItemTotal + Prod.vSeg;
          vItemTotal := vItemTotal + Prod.vOutro;
          vItemTotal := vItemTotal + Imposto.ICMS.vICMSST;
          vItemTotal := vItemTotal + Imposto.ICMS.vFCPST;
          FTotalNotaCalculado := FTotalNotaCalculado + vItemTotal;

        end;

        dados.qryNFCE_D.Next;
      end;

      {if  totalIS > 0 then
      Total.ISTot.vIS := totalIS;}

      if totalIS > 0 then
        Total.ISTot.vIS := totalIS;

//     if TReformaHelper.PermiteIBSCBS(LResultado.cClassTrib) then
//        begin
//          Total.IBSCBSTot.vBCIBSCBS := FTotalBC_IBSCBS;
//        end;

      Total.IBSCBSTot.vBCIBSCBS := FTotalBC_IBSCBS;

      if LNadaCalcularIBSCBS then
        begin
          Total.IBSCBSTot.gIBS.vIBS := FTotal_vIBSUF + FTotal_vIBSMun;//totalIBS;
          Total.IBSCBSTot.gIBS.vCredPres := FTotalvCredPres;
          Total.IBSCBSTot.gIBS.vCredPresCondSus := FTotalCredPresCondSus;

          // IBS UF
          Total.IBSCBSTot.gIBS.gIBSUFTot.vDif := FTotalDifUF;
          Total.IBSCBSTot.gIBS.gIBSUFTot.vDevTrib := FTotalDevTribUF;
          Total.IBSCBSTot.gIBS.gIBSUFTot.vIBSUF := FTotal_vIBSUF;

          // IBS Município
          Total.IBSCBSTot.gIBS.gIBSMunTot.vDif := FTotalDifMun;
          Total.IBSCBSTot.gIBS.gIBSMunTot.vDevTrib := FTotalDevTribMun;
          Total.IBSCBSTot.gIBS.gIBSMunTot.vIBSMun := FTotal_vIBSMun;
        end;

      if LNadaCalcularIBSCBS then
        begin
          // CBS - Contribuição sobre Bens e Serviços
          Total.IBSCBSTot.gCBS.vDif := FTotal_vCBSDif;
          Total.IBSCBSTot.gCBS.vDevTrib := FTotal_vCBSDevTrib;
          Total.IBSCBSTot.gCBS.vCBS := FTotal_vCBS;
          Total.IBSCBSTot.gCBS.vCredPres := FTotalCBSCredPres;
          Total.IBSCBSTot.gCBS.vCredPresCondSus := FTotalCBSCredPresCondSus;
        end;

      if LNadaMono then
        begin
          Total.IBSCBSTot.gMono.vIBSMono := FTotalIBSMono;
          Total.IBSCBSTot.gMono.vCBSMono := FtotalCBSMono;

          Total.IBSCBSTot.gMono.vIBSMonoReten := FtotalIBSMonoReten;
          Total.IBSCBSTot.gMono.vCBSMonoReten := FtotalCBSMonoReten;

          Total.IBSCBSTot.gMono.vIBSMonoRet := FtotalIBSMonoRet;
          Total.IBSCBSTot.gMono.vCBSMonoRet := FtotalCBSMonoRet;
        end;


//      Total.IBSCBSTot.gMono.vIBSMono := totalIBSMono;
//      Total.IBSCBSTot.gMono.vCBSMono := totalCBSMono;
//      Total.IBSCBSTot.gMono.vIBSMonoReten := totalIBSMonoReten;
//      Total.IBSCBSTot.gMono.vCBSMonoReten := totalCBSMonoReten;
//      Total.IBSCBSTot.gMono.vIBSMonoRet := totalIBSMonoRet;
//      Total.IBSCBSTot.gMono.vCBSMonoRet := totalCBSMonoRet;

      if LNadaTransfCred then
        begin
          Total.IBSCBSTot.gEstornoCred.vIBSEstCred := FtotalIBSEstCred;
          Total.IBSCBSTot.gEstornoCred.vCBSEstCred := FtotalCBSEstCred;
        end;


//      Total.IBSCBSTot.gEstornoCred.vIBSEstCred := totalIBSEstCred;
//      Total.IBSCBSTot.gEstornoCred.vCBSEstCred := totalCBSEstCred;

      // Valor total da NF-e com IBS / CBS / IS (impostos por fora, conforme o
      // leiaute da NT): valor da nota + soma dos tributos dos itens.
      if Total.ICMSTot.vNF > 0 then
        Total.vNFTot := Total.ICMSTot.vNF + totalIBSCBSISNF;


      FTotalNotaCalculado := SimpleRoundTo(FTotalNotaCalculado, -2);
      FTotalBC_IBSCBS     := SimpleRoundTo(FTotalBC_IBSCBS, -2);
      FTotalTrib          := SimpleRoundTo(FTotalTrib, -2);
      FTotalBC            := SimpleRoundTo(FTotalBC, -2);
      FTotalICMS          := SimpleRoundTo(FTotalICMS, -2);
      FTotalBCST          := SimpleRoundTo(FTotalBCST, -2);
      FTotalST            := SimpleRoundTo(FTotalST, -2);          //  YGOR - 12/01/2026
      FTotalFCP           := SimpleRoundTo(FTotalFCP, -2);
      FTotalFCPST         := SimpleRoundTo(FTotalFCPST, -2);
      FTotalDesc          := SimpleRoundTo(FTotalDesc, -2);
      FTotalPIS           := SimpleRoundTo(FTotalPIS, -2);
      FTotalCOFINS        := SimpleRoundTo(FTotalCOFINS, -2);
      FTotal_vIBSUF       := SimpleRoundTo(FTotal_vIBSUF, -2);
      FTotal_vIBSMun      := SimpleRoundTo(FTotal_vIBSMun, -2);
      FTotal_vCBS         := SimpleRoundTo(FTotal_vCBS, -2);
      FTotal_vIBS         := SimpleRoundTo(FTotal_vIBS, -2);

     // ConfigurarTotaisComIBSCBS(FTOTALDESON);

      Transp.modFrete := mfSemFrete; // NFC-e não pode ter FRETE

      ConfigurarPagamento;

      // responsavel tecnico
      if dados.qryEmpresaRESPONSAVEL_TECNICO.Value = 'S' then
      begin
        dados.qryRespTecnico.Close;
        dados.qryRespTecnico.Open;
        infRespTec.CNPJ := TiraPontos(dados.qryRespTecnicoCNPJ.Value);
        infRespTec.xContato := dados.qryRespTecnicoNOME.Value;
        infRespTec.email := dados.qryRespTecnicoEMAIL.Value;
        infRespTec.fone := TiraPontos(dados.qryRespTecnicoTELEFONE.Value);
        infRespTec.hashCSRT := '';
      end;

      ConfigurarInformacoesComplementaresReforma(vMsg);

      ValidarRegrasReformaTributaria();


      dmnfe.ACBrNFe.NotasFiscais.GerarNFe;

      dados.qryTerminal.Edit;
      dados.qryTerminalNUMERO_NFCE.AsString := IntToStr(StrToInt(dados.qryTerminalNUMERO_NFCE.AsString) + 1);
      dados.qryTerminalNUMERO_NFCE.AsString := NumNFe;
      dados.qryTerminal.Post;

    end;
  except
    on e: Exception do
      raise Exception.Create('Erro ao gerar NFCe:' + e.Message);
  end;

end;

function TfrmFechaVenda.GerarSenhaAtendimento: Integer;
var
  LQry: TFDQuery;
begin
  Result := -1;
  LQry := nil;
  try
    LQry := TFDQuery.Create(nil);
    LQry.Connection := dados.Conexao;

    LQry.SQL.Add('SELECT e.codigo,');
    LQry.SQL.Add('       e.ultimasenha,');
    LQry.SQL.Add('       e.dataultimasenha,');
    LQry.SQL.Add('       current_date AS dt_atual');
    LQry.SQL.Add('FROM EMPRESA e');
    LQry.SQL.Add('WHERE e.codigo = :codemp');
    LQry.ParamByName('codemp').AsInteger := dados.qryEmpresa.FieldByName('CODIGO').AsInteger;
    LQry.Open;

    if LQry.FieldByName('dataultimasenha').AsDateTime <> LQry.FieldByName('dt_atual').AsDateTime then
    begin
      LQry.Edit;
      LQry.FieldByName('ultimasenha').AsInteger := 1;
      LQry.FieldByName('dataultimasenha').AsDateTime := Now;
      LQry.Post;
    end
    else
    begin
      LQry.Edit;
      LQry.FieldByName('ultimasenha').AsInteger := LQry.FieldByName('ultimasenha').AsInteger + 1;
      LQry.Post;
    end;

    dados.Conexao.CommitRetaining;

    Result := LQry.FieldByName('ultimasenha').AsInteger;
  finally
    LQry.Free;
  end;

  {if (dados.qryEmpresaDATAULTIMASENHA.AsDateTime - Date) <> 0 then
  begin
    dados.Conexao.ExecSQL('UPDATE EMPRESA SET ULTIMASENHA = 1, DATAULTIMASENHA = current_date WHERE ' +
                  'CODIGO = ' + dados.qryEmpresaCODIGO.AsString);
  end else
  begin
    dados.Conexao.ExecSQL('UPDATE EMPRESA SET ULTIMASENHA = ULTIMASENHA + 1 WHERE ' +
                  'CODIGO = ' + dados.qryEmpresaCODIGO.AsString);
  end;

  var Senha : Integer;
  Senha := dados.Conexao.ExecSQLScalar('SELECT ULTIMASENHA FROM EMPRESA WHERE ' +
                  'CODIGO = ' + dados.qryEmpresaCODIGO.AsString);  }
end;

procedure TfrmFechaVenda.GeraFinanceiro;
var
  ValorTaxa: Extended;
begin

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add
    ('select vfpg.*, fpg.geracr as tipo_fpg from vendas_fpg  vfpg');
  dados.qryConsulta.SQL.add
    ('left join forma_pagamento fpg on fpg.codigo=vfpg.id_forma');
  dados.qryConsulta.SQL.add('where');
  dados.qryConsulta.SQL.add('vfpg.vendas_master=:CODIGO and vfpg.valor>0');
  dados.qryConsulta.SQL.add('order by vfpg.tipo');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  dados.qryConsulta.First;

  while not dados.qryConsulta.Eof do
  begin

    // TROCA DE MERCADORIA
    if (dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'T') then
      LancaTroca;

    // CONTAS A RECEBER
    if (dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'R') then
    begin
      if (dados.qryConsulta.FieldByName('tipo').AsString = 'Q') then
        LancaChequesCR
      else if (dados.qryConsulta.FieldByName('tipo').AsString = 'F') then
        LancaContasReceber(dados.qryConsulta.FieldByName('id_forma')
          .AsInteger, 'F')
      else if (dados.qryConsulta.FieldByName('tipo').AsString = 'C') then
      begin

        if dados.qryEmpresaGERAR_PARCELAR_CARTAO.Value = 'S' then
        begin
          if dados.qryEmpresaLANCAR_CARTAO_CR.Value = 'S' then
          // lançar no caixa
            LancaCartaCreditoCaixa
          else
            LancaContasReceber(dados.qryConsulta.FieldByName('id_forma')
              .AsInteger, 'C')
        end;

      end
      else if (dados.qryConsulta.FieldByName('tipo').AsString = 'E') then
      begin

        if dados.qryEmpresaGERAR_PARCELAR_CARTAO.Value = 'S' then
        begin
          if dados.qryEmpresaLANCAR_CARTAO_CR.Value = 'S' then
          // lançar no caixa
            LancaCartaoDebitoCaixa
          else
            LancaContasReceber(dados.qryConsulta.FieldByName('id_forma')
              .AsInteger, 'E');
        end;

      end
      else if (dados.qryConsulta.FieldByName('tipo').AsString = 'B') then
        LancaContasReceber(dados.qryConsulta.FieldByName('id_forma')
          .AsInteger, 'F')
      else if (dados.qryConsulta.FieldByName('tipo').AsString = 'T') then
        LancaContasReceber(dados.qryConsulta.FieldByName('id_forma')
          .AsInteger, 'F')
    end;

    // DEPÓSITO
    if (dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'D') then
    begin
      // LancaDepositoConta;
    end;

    // NOTINHA À PRAZO
    if (dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'C') then
      LancaNotinha;

    dados.qryConsulta.Next;
  end;

end;

procedure TfrmFechaVenda.GravaTotal;
begin

  if not(qryVenda.State in dsEditModes) then
    qryVenda.Edit;

  if qrySomaFPGDINHEIRO.AsFloat = 0 then
  begin
    qryVendaTROCO.Value := 0;
    qryVendaDINHEIRO.Value := 0;
  end
  else
  begin

    qryVendaDINHEIRO.AsFloat := qrySomaFPGDINHEIRO.AsFloat;
    qryVendaTROCO.AsFloat := qrySomaFPGTOTAL.AsFloat - qryVendaTOTAL.AsFloat;
  end;

  qryVenda.Post;
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.grpPessoaExit(Sender: TObject);
begin
  pnPedido.Height := 48;
end;

function TfrmFechaVenda.SomaCartao: Extended;
begin
  Result := 0;
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add
    ('select coalesce(SUM(VFPG.valor),0)TOTAL from vendas_fpg vfpg');
  dados.qryConsulta.SQL.add
    ('left join forma_pagamento fpg on fpg.codigo=vfpg.id_forma');
  dados.qryConsulta.SQL.add('where');
  dados.qryConsulta.SQL.add('vfpg.vendas_master=:venda and');
  dados.qryConsulta.SQL.add('vfpg.tipo in (''C'',''E'') ');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.AsInteger;
  dados.qryConsulta.Open;

  Result := dados.qryConsulta.FieldByName('total').AsFloat;

end;
{
procedure TfrmFechaVenda.SomarIBPTDosItens(const ANFeID: Integer; out vMun,
  vEst, vFed, vImp: Double);
var Q: TFDQuery;
begin
  vMun := 0; vEst := 0; vFed := 0; vImp := 0;
  Q := TFDQuery.Create(nil);
  try
    Q.Connection := Dados.Conexao;
    Q.SQL.Text :=
      'select ' +
      '  coalesce(sum(trib_mun),0) mun, ' +
      '  coalesce(sum(trib_est),0) est, ' +
      '  coalesce(sum(trib_fed),0) fed, ' +
      '  coalesce(sum(trib_imp),0) imp ' +
      'from nfe_detalhe where fknfe = :id';
    Q.ParamByName('id').AsInteger := ANFeID;
    Q.Open;
    vMun := Q.FieldByName('mun').AsFloat;
    vEst := Q.FieldByName('est').AsFloat;
    vFed := Q.FieldByName('fed').AsFloat;
    vImp := Q.FieldByName('imp').AsFloat;
  finally
    Q.Free;
  end;

end;
}
{
function TfrmFechaVenda.SomaVTotTribDoXML(const NotaF: NotaFiscal): Double;
var
  k: Integer;
begin
  Result := 0;
  for k := 0 to NotaF.NFe.Det.Count-1 do
    Result := Result + NotaF.NFe.Det.Items[k].Imposto.vTotTrib;
end;
       }
procedure TfrmFechaVenda.btnCancelarClick(Sender: TObject);
begin
  LimparFormasdePagamento;
  Close;
end;
{
function TfrmFechaVenda.ToCurr2(const V: Double): Currency;
begin
  // normaliza para 2 casas evitando .005
  Result := StrToCurrDef(FormatFloat('0.00', V), 0);
end;}

function TfrmFechaVenda.TotalCartaoTEF: Extended;
begin
  Result := 0;
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add
    ('select coalesce(SUM(VFPG.valor),0)TOTAL from vendas_fpg vfpg');
  dados.qryConsulta.SQL.add
    ('left join forma_pagamento fpg on fpg.codigo=vfpg.id_forma');
  dados.qryConsulta.SQL.add('where');
  dados.qryConsulta.SQL.add('vfpg.vendas_master=:venda and');
  dados.qryConsulta.SQL.add
    ('vfpg.tipo in (''C'',''E'') and (fpg.usa_tef=''S'') ');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.AsInteger;
  dados.qryConsulta.Open;

  Result := dados.qryConsulta.FieldByName('total').AsFloat;

end;

procedure TfrmFechaVenda.totalizarReforma(TotaisIS, totaisBCIBSCBS, totaisIBS,
  totaisvCredPres, totaisCredPresCondSus, totaisDifUF, totaisDevTribUF,
  totaisIBSUF, totaisIBSMun, totaisDifMun, totaisDevTribMun, totaisCBSDif,
  totaisCBSDevTrib, totaisCBS, totaisCBSCredPres, totaisCBSCredPresCondSus,
  totaisIBSMono, totaisCBSMono, totaisIBSMonoReten, totaisCBSMonoReten,
  totaisIBSMonoRet, totaisCBSMonoRet, totaisIBSEstCred, totaisCBSEstCred,
  totaisIBSCBSISNF: Currency; classtrib:string);
begin
//    if  totaisIS > 0 then
//          Total.ISTot.vIS := totaisIS;


  if TReformaHelper.PodeCalcularIBSCBS(classtrib) then
   begin
     //      -- Totalizadores Base de Cálculo e IBS UF
      qryNFE_M.FieldByName('TOTAL_BC_IBSCBS').AsCurrency := totaisBCIBSCBS;
      qryNFE_M.FieldByName('TOTAL_IBSUF').AsCurrency := totaisDifUF;
      qryNFE_M.FieldByName('TOTAL_DIF_UF').AsCurrency :=  totaisDifUF;
      qryNFE_M.FieldByName('TOTAL_DEVTRIB_UF').AsCurrency :=  totaisDevTribUF;

    //      -- Totalizadores IBS Município
      qryNFE_M.FieldByName('TOTAL_IBSMUN').AsCurrency :=   totaisIBSMun;
      qryNFE_M.FieldByName('TOTAL_DIF_MUN').AsCurrency := totaisDifMun;
      qryNFE_M.FieldByName('TOTAL_DEVTRIB_MUN').AsCurrency := totaisDevTribUF;

     //     -- Totalizadores CBS
      qryNFE_M.FieldByName('TOTAL_CBS').AsCurrency :=  totaisCBS;
      qryNFE_M.FieldByName('TOTAL_DIF_CBS').AsCurrency := totaisCBSDif;
      qryNFE_M.FieldByName('TOTAL_DEVTRIB_CBS').AsCurrency := totaisDevTribMun;
   end;

//      -- Totalizadores Monofasia
 if TReformaHelper.PodeIBSCBSMono(classtrib) then
 begin
    qryNFE_M.FieldByName('TOTAL_IBSMONO').AsCurrency := totaisIBSMono;
    qryNFE_M.FieldByName('TOTAL_CBSMONO').AsCurrency := totaisCBSMono;
    qryNFE_M.FieldByName('TOTAL_IBSMONO_RETEN').AsCurrency := totaisIBSMonoReten;
    qryNFE_M.FieldByName('TOTAL_CBSMONO_RETEN').AsCurrency := totaisCBSMonoReten;
    qryNFE_M.FieldByName('TOTAL_IBSMONO_RET').AsCurrency := totaisIBSMonoRet;
    qryNFE_M.FieldByName('TOTAL_CBSMONO_RET').AsCurrency := totaisCBSMonoRet;

 end;
//      -- Totalizadores Estorno de Crédito
  if TReformaHelper.PodeTransfCredito(classtrib) then
   begin
     qryNFE_M.FieldByName('TOTAL_IBS_ESTCRED').AsCurrency := totaisIBSEstCred;
     qryNFE_M.FieldByName('TOTAL_CBS_ESTCRED').AsCurrency := totaisCBSEstCred;
   end;

//     -- Totalizadores Crédito Presumido Operacional
  if TReformaHelper.PodeTransfCredito(classtrib) then
   begin
      qryNFE_M.FieldByName('TOTAL_CREDPRES_CBS').AsCurrency :=  totaisCBSEstCred;
      qryNFE_M.FieldByName('TOTAL_CREDPRES_COND_SUS_CBS').AsCurrency := totaisCBSCredPresCondSus;
      qryNFE_M.FieldByName('TOTAL_CREDPRES_IBS').AsCurrency := totaisIBSEstCred;
      qryNFE_M.FieldByName('TOTAL_CREDPRES_COND_SUS_IBS').AsCurrency := totaisCredPresCondSus;
   end;





end;

function TfrmFechaVenda.TotalTEF: Extended;
begin
  Result := 0;
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add
    ('select coalesce(SUM(VFPG.valor),0)TOTAL from vendas_fpg vfpg');
  dados.qryConsulta.SQL.add('where');
  dados.qryConsulta.SQL.add('vfpg.vendas_master=:venda and');
  dados.qryConsulta.SQL.add('vfpg.FEZ_TEF=''S''');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.AsInteger;
  dados.qryConsulta.Open;

  Result := dados.qryConsulta.FieldByName('total').AsFloat;

end;

procedure TfrmFechaVenda.UpdateCRedito(aVenda, aCodigo: Integer;
  AValor: currency);
begin
  if qryVendasFPG.Locate('ID_FORMA', CodigoFPG_Credito('R'), []) then
  begin
    if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
    then
    begin
      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'update vendas_fpg set valor=:valor where vendas_master=:codigo and id_forma=:id ';
      dados.qryExecute.Params[0].AsFloat := AValor;
      dados.qryExecute.Params[1].AsInteger := aVenda;
      dados.qryExecute.Params[2].AsInteger := aCodigo;
      dados.qryExecute.ExecSQL;
      dados.Conexao.CommitRetaining;
      qryVendasFPG.Refresh;
    end;
  end;
end;

procedure TfrmFechaVenda.UpdateItem(aCodigo: Integer);
var
  qryUpdate: TFDQuery;
begin
  try
    qryUpdate := TFDQuery.Create(nil);
    qryUpdate.Connection := dados.Conexao;

    qryUpdate.Close;
    qryUpdate.SQL.Clear;
    qryUpdate.SQL.Text :=
      'update vendas_detalhe set IMPRIMIU=''S'' where codigo=:codigo';
    qryUpdate.Params[0].Value := aCodigo;
    qryUpdate.ExecSQL;
    dados.Conexao.CommitRetaining;
  finally
    qryUpdate.Free;
  end;

end;

procedure TfrmFechaVenda.LancaTroco;
begin
  if qryVendaTROCO.AsFloat > 0 then
  begin

    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Text :=
      'select first 1 vf.codigo from vendas_fpg vf where vf.tipo=''D''  and vf.valor>0 and vf.vendas_master=:venda';
    dados.qryConsulta.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
    dados.qryConsulta.Open;

    dados.qryUpdate.Close;
    dados.qryUpdate.SQL.Text :=
      'update vendas_fpg set troco=:troco where codigo=:codigo';
    if qryVendaTROCO.AsFloat > 0 then
      dados.qryUpdate.ParamByName('troco').AsFloat := qryVendaTROCO.AsFloat
    else
      dados.qryUpdate.ParamByName('troco').AsFloat := 0;

    dados.qryUpdate.ParamByName('codigo').Value := dados.qryConsulta.FieldByName
      ('codigo').AsInteger;
    dados.qryUpdate.ExecSQL;

    dados.Conexao.CommitRetaining;

  end;

end;

procedure TfrmFechaVenda.LimparFormasdePagamento;
begin
  dados.qryExecute.Close;
  dados.qryExecute.SQL.Text := '';
  dados.qryExecute.SQL.Text :=
    'DELETE FROM VENDAS_FPG WHERE FEZ_TEF=''N'' AND VENDAS_MASTER = :ID_VENDA';
  dados.qryExecute.ParamByName('id_venda').AsInteger :=
    qryVendasFPGVENDAS_MASTER.AsInteger;
  dados.qryExecute.ExecSQL;

end;

procedure TfrmFechaVenda.lLoadingTimerTimer(Sender: TObject);
begin
  application.ProcessMessages;
end;

procedure TfrmFechaVenda.MostraPainelFuncoes;
begin
  if pngeral.Visible then
    pngeral.Visible := false
  else
    pngeral.Visible := true;
end;

function TfrmFechaVenda.ObterCreditoDisponivel(
  CodigoCliente: Integer): Currency;
var
  qry : TFDQuery;
begin
  Result := 0;
  qry := TFDQuery.Create(nil);
  try
    qry.Connection := dados.Conexao;
    qry.SQL.Text :=
                    'SELECT SUM(VL_RESTANTE) AS TOTAL ' +
                    'FROM CRECEBER ' +
                    'WHERE FKCLIENTE = :CLIENTE ' +
                    ' AND CREDITO = ''S'' ' +
                    ' AND SITUACAO = ''A''';
    qry.ParamByName('CLIENTE').AsInteger := CodigoCliente;
    qry.Open;

    if not qry.FieldByName('TOTAL').IsNull then
      Result := qry.FieldByName('TOTAL').AsCurrency;
  finally
    FreeAndNil(qry);
  end;
end;

function TfrmFechaVenda.ObterValorCreditoValido(
  CreditoDisponivel: Currency): Currency;
var
  ValorInformado: Currency;
begin
  repeat
    frmInformarValor.edValor.Value := Min(edtVlRestante.Value, CreditoDisponivel);

    if frmInformarValor.ShowModal <> mrOk then
    begin
      Result := 0;
      Exit;
    end;

    ValorInformado := frmInformarValor.edValor.Value;

    if ValorInformado > CreditoDisponivel then
    begin
      ShowMessage(Format('Valor informado (R$ %.2f) é maior que o crédito disponível (R$ %.2f).',
        [ValorInformado, CreditoDisponivel]));
    end;
  until (ValorInformado <= CreditoDisponivel);
  Result:= ValorInformado;
end;

procedure TfrmFechaVenda.OfertasDay;
begin
  qrOfertasDia.Close;
  qrOfertasDia.Open();

  if qrOfertasDia.RecordCount > 0 then
  begin
    frxPromoDiaria.PrintOptions.Printer :=
      dados.qryTerminalIMPRESSORA_NFCE.AsString;
    frxPromoDiaria.PrepareReport(true);
    frxPromoDiaria.PrintOptions.ShowDialog := false;
    frxPromoDiaria.Print;
  end;

end;

function TfrmFechaVenda.ChamaTEF: Boolean;
Var
  okTef: Boolean;
begin
  try

    okTef := false;
    Result := okTef;
    FrmTEF.ConfigurarTEF(dados.qryTerminalTEF_LOG.AsString,
      dados.qryTerminalTEF_TROCO_MAXIMO.AsFloat,
      dados.qryTerminalTEF_VIA_REDUZIDA.AsString = 'S',
      dados.qryTerminalTEF_MULTIPLO_CARTOES.AsString = 'S',
      dados.qryTerminalTEF_MAX_CARTOES.AsInteger,
      dados.qryTerminalTEF_SOFT_HOUSE.AsString,
      dados.qryTerminalTEF_REGISTRO.AsString,
      dados.qryTerminalTEF_APLICACAO.AsString,
      dados.qryTerminalTEF_VERSAO.AsString);

    FrmTEF.AtivarTef(dados.qryTerminalTEF_GERENCIADOR.AsInteger);
    FrmTEF.VerificarTestePayGo;
    FrmTEF.StatusPagamento;

    qryCartao.Close;
    qryCartao.Params[0].Value := qryVendaCODIGO.AsInteger;
    qryCartao.Open;

    qryCartao.First;

    while not qryCartao.Eof do
    begin

      FrmTEF.FTotalVenda := TotalCartaoTEF;
      FrmTEF.FTotalPago := TotalTEF;

      if qryCartaoTIPO.Value = 'C' then
        okTef := FrmTEF.AdicionarPagamento('03', qryCartaoVALOR.AsFloat,
          TotalCartaoTEF, TotalTEF, qryCartaoCODIGO.Value);

      if qryCartaoTIPO.Value = 'E' then
        okTef := FrmTEF.AdicionarPagamento('04', qryCartaoVALOR.AsFloat,
          TotalCartaoTEF, TotalTEF, qryCartaoCODIGO.Value);

      qryCartao.Next;

      Result := okTef;
    end;

    if (TotalCartaoTEF = TotalTEF) and (okTef) then
    begin
      try
        // btnTransmitirClick(self);
        FechaTef;
      except
        FechaTef;
      end;

    end;

    if not okTef then
    begin
      dados.qryExecute.Close;
      dados.qryExecute.SQL.Clear;
      dados.qryExecute.SQL.Text :=
        'DELETE FROM VENDAS_FPG WHERE FEZ_TEF=''N'' AND CODIGO=:ID';
      dados.qryExecute.ParamByName('ID').AsInteger := qryCartaoCODIGO.AsInteger;
      dados.qryExecute.ExecSQL;
      dados.Conexao.CommitRetaining;
    end;

    pnmensagemtef.Visible := false;

    Application.ProcessMessages;

  except

    FrmTEF.CancelarVenda;
  end;
end;

procedure TfrmFechaVenda.FinalizaPedido;
begin
  try
    dados.vEnviarSefa := 'N';
    TipoEmissao := 'OFF';
    btnFinalizar.Enabled := false;

    qryItem.First;
    while not qryItem.Eof do
    begin
      if not (qryVendaFKPEDIDOVENDA.AsInteger > 0) then
      begin

        DMEstoque.AtualizaEstoque(qryItemID_PRODUTO.Value, qryItemQTD.AsFloat,
          0, 'S', 'R', false);

        DMEstoque.AtualizaGrade(qryItemID_PRODUTO.Value,
          qryItemFK_GRADE.Value, qryItemQTD.AsFloat, 'S', 0);

        DMEstoque.AtualizaLote(qryItemID_PRODUTO.Value,
          qryItemFK_LOTE.AsInteger, qryItemQTD.AsFloat, 'S', 0);

        DMEstoque.AtualizaComposicao(qryItemID_PRODUTO.Value,
          qryItemQTD.AsFloat, 0, 'S', 'R');

      end;
      qryItem.Next;
    end;

    if not ClicouPedido then
    begin
      ProgressBar1.Position := 0;
      Sleep(200);
    end;
    FechaVenda('N');
    if not ClicouPedido then
    begin
      ProgressBar1.Position := 25;
      Sleep(200);
    end;
    ApagaFpgZerada;
    if not ClicouPedido then
    begin
      ProgressBar1.Position := 50;
      Sleep(200);
    end;
    if not ClicouPedido then
    begin
      ProgressBar1.Position := 75;
      Sleep(200);
    end;
    if not ClicouPedido then
    begin
      ProgressBar1.Position := 100;
      Sleep(200);
    end;

    vFinalizou := true;

    if UsouCredito and (ValorCreditoUsado > 0) then
    begin
      AplicarCreditoCliente(qryVendaID_Cliente.AsInteger, ValorCreditoUsado);
    end;


    Close;
  finally
    btnFinalizar.Enabled := true;
  end;

  qryEnviaSync.Close;
  qryEnviaSync.SQL.Text :=
    'UPDATE VENDAS_MASTER SET ENVIADO_SYNC = ''N'' WHERE CODIGO = :COD';
  qryEnviaSync.Params[0].Value := qryVendaCODIGO.AsInteger;
  qryEnviaSync.ExecSQL;

  dados.Conexao.CommitRetaining;

  PreVendaEdit := false;
end;

procedure TfrmFechaVenda.FinalizaNFCeOffLine;
begin
  // grava chave do nfe no banco de dados
  if not(dados.qryNFCE_M.State in dsEditModes) then
    dados.qryNFCE_M.Edit;
  dados.qryNFCE_MCHAVE.Value    := copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100);
  dados.qryNFCE_MXML.Value      := dmnfe.ACBrNFe.NotasFiscais.Items[0].XML;
  dados.qryNFCE_MFLAG.Value     := 'N';
  dados.qryNFCE_MABERTO.Value   := 'N';
  dados.qryNFCE_MSITUACAO.Value := 'O';
  dados.qryNFCE_MDATA_EMISSAO.Value := DATE;
  dados.qryNFCE_MDATA_SAIDA.Value   := DATE;
  dados.qryNFCE_MHORA_EMISSAO.Value := now;
  dados.qryNFCE_MHORA_SAIDA.Value   := now;
  dados.qryNFCE_MFK_VENDA.Value     := qryVendaCODIGO.Value;
  dados.qryNFCE_M.Post;
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.btnConcluirClick(Sender: TObject);
var
  lMonitoramento: TStopwatch;
  lTempo: Double;
  lGifImage: TGIFImage;
begin

  {panelEnvioNFCE.visible := true;
  gifAguarde.Active := true;
  lbEnviando.Visible := false;
  lbFechandoDav.Visible := true;}

  try
    //lMonitoramento := TStopwatch.StartNew;

    {lGifImage.LoadFromFile(ExtractFilePath(Application.ExeName)+'\IMAGEM\GIFAGUARDE.GIF');
    Image4.Picture.Assign(lGifImage);
    lGifImage.Animate := True;
    lGifImage.AnimateLoop := glEnabled;

    //image4.Parent := frmFechavenda;
    image4.Left := (self.ClientWidth - Image4.Width) div 2;
    image4.Top := (self.ClientHeight - image4.Height) div 2;
    image4.Visible := True;
    image4.BringToFront;

    lLoadingTimer.Interval := 50;
    lLoadingTimer.Enabled := True;  }

    FTotalCartao := SomaCartao;
    FPodeFecharPos := false;

    vImprime := dados.qryTerminalIMPRIME.Value = 'S';

    btnConcluir.Enabled := false;

    if qryVenda.State in dsEditModes then
      qryVenda.Post;

    if qryVendasFPG.State in dsEditModes then
      qryVendasFPG.Post;
    dados.Conexao.CommitRetaining;

    if qryVendaVIRTUAL_VENDEDOR.IsNull or
      (qryVendaVIRTUAL_VENDEDOR.AsString = '') then
    begin
      ShowMessage('Selecione um vendedor!');
      exit;
    end;

    dados.vChamaImpressao := True;

    if not dados.qryTerminal.Locate('nome', dados.Getcomputer, []) then
    begin
      ShowMessage('Terminal não cadastrado!');
      exit;
    end;

    // chkEntrega.Enabled := True;
    { if dados.FTIpoPDV = 'DELIVERY' then
      begin
      chkEntrega.Checked := True;
      chkEntrega.Enabled := False;
      end; }

    if not dados.TerminalCaixa then
    begin
      if dados.qryTerminalFLAG.Value = 'P' then
        btnPedidoClick(self);

      if dados.qryTerminalFLAG.Value = 'F' then
        btnFinalizarClick(self);
    end else
    begin
      try
        qrySomaFPG.Close;
        qrySomaFPG.Params[0].Value := qryVendaCODIGO.Value;
        qrySomaFPG.Open;

        RatearDesconto;
        GravaTotal;
        AtualizaTotal;
        if (qryVenda.State in dsEditModes) then
          qryVenda.Post;

        qrChecaValor.Close;
        qrChecaValor.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
        qrChecaValor.Open;

        if qrChecaValorVALOR.AsFloat > qryVendaTOTAL.AsFloat then
        begin
          ShowMessage('Total do pagamento maior que Total da Venda!');
          exit;
        end;

        if qryVendaTOTAL.AsFloat > qrySomaFPGTOTAL.AsFloat then
        begin
          ShowMessage('Total do pagamento menor que Total da Venda!');
          DBCtrlGridCategoria.SetFocus;
          exit;
        end;
        { TODO -oFecha Venda -cFecha Venda : 10-07-2021 Valor do CashBack Insuficiente }
        if not ChecaValorCashback then 
        begin
          ShowMessage('Valor do CashBack Insuficiente!');
          exit;
        end;

        { TODO -oFecha Venda -cFecha Venda : 10-07-2021 Valor do CashBack Insuficiente }
        if not ChecaValorTroca then 
        begin
          ShowMessage('SALDO DE TROCA INSUFICIENTE!');
          exit;
        end;

        if (qryVenda.State in dsEditModes) then
          qryVenda.Post;

        if not ValidaCPF_CNPJ then
          exit;

        // Checa limites e contas atrasadas
        if not ChecaFaturas then
          exit;

        if not ChecaNotinhas then
          exit;

        if not ChecaLimite then
          exit;

        dados.EstornaFinanceiro(qryVendaCODIGO.Value);
        GeraFinanceiro;
        LancaTroco;

        if not ChecaLancamento then
          exit;

        // Salva Hora De fechamento
        dados.qryConsulta.Close;
        dados.qryConsulta.SQL.Text :=
          'UPDATE VENDAS_MASTER set HORA = :p, DATA_EMISSAO =:P2 where CODIGO = :pFK';
        dados.qryConsulta.Params[0].AsTime :=
          StrToTime(FormatDateTime('HH:MM:SS', now));
        dados.qryConsulta.Params[1].AsDate :=
          StrToDate(FormatDateTime('DD/MM/YYYY', now));
        dados.qryConsulta.Params[2].AsInteger := qryVendaCODIGO.Value;
        dados.qryConsulta.ExecSQL;

        case ValidarTipoPessoa(qryVendaID_CLIENTE.AsString) of
            CNPJ:
            begin
              // === NF-e (se CNPJ + auto) ===
              EmitirNFe;
            end;
            CPF:
            begin
               // === NFC-e (CPF ou forma auto sem CNPJ) ===
               btnTransmitirClick(self);
            end;
        end;
        ImprimirCupom;
        frmFechavenda.Caption := 'Tipo de Impressão';
        Application.ProcessMessages;

      except
        on E: Exception do
          raise;
      end;
    end;
    //lTempo := lMonitoramento.Elapsed.TotalMilliseconds;
    //ShowMessage(FloatToStr(lTempo));

  finally
    btnConcluir.Enabled := true;

    panelEnvioNFCE.visible := false;
    gifAguarde.Active := false;
    lbEnviando.Visible := true;
    lbFechandoDav.Visible := false;

    //lGifImage.Free;
    //image4.Visible := False;
    //lLoadingTimer.Enabled := False;
  end;
end;

procedure TfrmFechaVenda.EmitirNFe;
begin
  DmNFe.ConfiguraNFe('NFe');
  DmNFe.ImpressoraA4NFe('NFe');

  qryNFE_M.Close;
  qryNFE_M.Params[0].Value := qryVendaCODIGO.Value;
  qryNFE_M.Open;

  qryNFE_D.Close;
  qryNFE_D.Params[0].Value := qryNFE_MCODIGO.Value;
  qryNFE_D.Open;

  ImportaPedidoNFE;

  CalculaTotais;
  //Dados.BloqueiaCliente;

  Dados.qryEmpresa.Locate('CODIGO', qryNFE_MFKEMPRESA.Value, []);

  try
    try
      btnTransmitir.Enabled := false;
      Application.ProcessMessages;

      GerarNFe(qryNFE_MNUMERO.AsString);

      if Dados.qryVendasParametros.FieldByName('FORMAEMISSAO').Value = 0 then
      begin

        try
          if DmNFe.ACBrNFe.Enviar(qryNFE_MCODIGO.Value, false, true) then
            sTransmitidaNFE;
        except
          on e: exception do
          begin

            case DmNFe.ACBrNFe.WebServices.Enviar.cStat of
              101: // cancelada
                begin
                  DmNFe.ACBrNFe.Consultar;
                  sCanceladaNFE;
                end;
              110, 302, 303: // denegada
                begin
                  sDenegadaNFE;
                end;
              204, 539: // duplicidade
                begin
                  DmNFe.ACBrNFe.Consultar;
                  if DmNFe.ACBrNFe.WebServices.Consulta.cStat = 100 then
                    sTransmitidaNFE
                  else
                    sDuplicidadeNFE;
                end;
              563: // inutilizada
                begin
                  sInutilizadaNFE;
                end
            else
              begin
                case DmNFe.ACBrNFe.WebServices.Retorno.cStat of
                  101: // cancelada
                    begin
                      sCanceladaNFE;
                    end;
                  302, 303: // denegada
                    begin
                      sDenegadoNFE;
                    end;
                  204, 539: // duplicidade
                    begin
                      sDuplicidadeNFE;
                    end;
                  563: // inutilizada
                    begin
                      sInutilizadaNFE;
                    end
                else
                  begin
                    ShowMessage('Retorno:' + DmNFe.ACBrNFe.WebServices.Retorno.
                      cStat.ToString + ' - ' +
                      DmNFe.ACBrNFe.WebServices.Retorno.xMotivo + sLineBreak +
                      'Erro:' + e.Message);
                    exit
                  end;
                end;
              end;
            end;
          end;
        end;
      end
      else
      begin
        DmNFe.ACBrNFe.NotasFiscais.Assinar;

        if not(qryNFE_M.State in dsEditModes) then
          qryNFE_M.Edit;
        qryNFE_MCHAVE.Value :=
          copy(DmNFe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.Id, 4, 100);
        qryNFE_MXML.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0].XML;
        qryNFE_MSITUACAO.Value := '7';
        qryNFE_M.Post;

      end;
    except
      on e: exception do
        raise exception.Create(e.Message);
    end;
  finally
    if qryNFE_MSITUACAO.Value = '2' then
    begin
      btnTransmitir.Enabled := True;
      dmNFe.ACBrNFe.DANFE.TipoDANFE := tiSimplificado;
      DmNFe.ACBrNFe.NotasFiscais.Imprimir;
      DmNFe.ACBrNFe.NotasFiscais.ImprimirPDF;
    end;

    if qryNFE_MSITUACAO.Value = '1' then
    begin
      btnTransmitir.Enabled := True;
      dmNFe.ACBrNFe.DANFE.TipoDANFE := tiSimplificado;
      DmNFe.ACBrNFe.NotasFiscais.Imprimir;
      DmNFe.ACBrNFe.NotasFiscais.ImprimirPDF;
    end;


    FrmTEF.FinalizarVenda;
    if FrmTEF.mImpressao.Text <> '' then
    begin
      pnmensagemtef.Visible := true;
      pnmensagemtef.Caption :=
        'Gerando comprovante da transação [ TEF ], aguarde!';
      Application.ProcessMessages;

      DMImpressao.ConfiguraImpressora('');
      DMImpressao.aCBrPosPrinter1.Buffer.Assign(FrmTEF.mImpressao.Lines);
      DMImpressao.aCBrPosPrinter1.Imprimir;

      pnmensagemtef.Visible := false;
      Application.ProcessMessages;
    end;

    Application.ProcessMessages;
  end;

  vFinalizou := True;
  Close;
end;

procedure TfrmFechaVenda.sInutilizada;
begin
  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;
  qryNFE_MSITUACAO.Value := '5';
  qryNFE_M.Post;
  Dados.Conexao.CommitRetaining;
  ShowMessage(DmNFe.ACBrNFe.WebServices.Retorno.xMotivo);
  Close;
end;

procedure TfrmFechaVenda.sDenegada;
begin
  DmNFe.ACBrNFe.NotasFiscais.Items[0].GravarXML;
  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;
  qryNFE_MCHAVE.Value := copy(DmNFe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.infNFe.Id, 4, 100);
  qryNFE_MXML.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0].XML;
  qryNFE_MPROTOCOLO.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.procNFe.nProt;
  qryNFE_MFLAG.Value := 'N';
  qryNFE_MSITUACAO.Value := '6';
  qryNFE_MHORA_EMISSAO.Value := Now;
  qryNFE_MHORA_SAIDA.Value := Now;
  qryNFE_M.Post;
  Dados.Conexao.CommitRetaining;
  Close;
end;

{procedure TfrmFechaVenda.ConfiguraNFe;
var
  Ok: boolean;
begin
  Dados.qryConfig.Close;
  Dados.qryConfig.Params[0].Value := Dados.qryEmpresaCODIGO.Value;
  Dados.qryConfig.Open;

  Dados.qryconsulta.Close;
  Dados.qryconsulta.SQL.Text :=
    'select CONTINGENCIA,PORTA,MODELO,NVIAS,IMPRIME,USAGAVETA from VENDAS_TERMINAIS where NOME='
    + QuotedStr(Dados.Getcomputer);
  Dados.qryconsulta.Open;

  if (Dados.qryConfig.IsEmpty) then
  begin
    ShowMessage('Configure os parametros para emissão do NFCe!');
    exit;
  end;
  ACBrNFe1.WebServices.Enviar.Sincrono := True;
  with ACBrNFe1.Configuracoes.Geral do // configurações gerais
  begin
    ExibirErroSchema := false;
    if Dados.qryConfigVISUALIZAERROSCHEMA.Value = 'S' then
      ExibirErroSchema := true;
    FormatoAlerta := Dados.qryConfigFORMATOALERTA.Value;
    FormaEmissao := TpcnTipoEmissao(teNormal);
    ModeloDF := TpcnModeloDF(moNFe);
    VersaoDF := TpcnVersaoDF(Dados.qryConfigVERSAONFE.Value);

    CamposFatObrigatorios := false;
    if Dados.qryConfigAMBIENTE.Value = 1 then // homollogação
      CamposFatObrigatorios := true;

    Salvar := false;
    SSLLib := TSSLLib(Dados.qryConfigTIPO_EMISSAO.Value);
    SSLCryptLib := TSSLCryptLib(Dados.qryConfigCRYPTLIB.AsInteger);
    SSLHttpLib := TSSLHttpLib(Dados.qryConfigHTTPLIB.AsInteger);
    SSLXmlSignLib := TSSLXmlSignLib(Dados.qryConfigXMLSIGN.AsInteger);
    Salvar := true;
  end;

  // certificado
  ACBrNFe1.Configuracoes.Certificados.Senha :=
    Dados.qryConfigSENHACERTIFICADO.Value;
  ACBrNFe1.Configuracoes.Certificados.ArquivoPFX :=
    Dados.qryConfigCAMINHO_CERTIFICADO.Value;
  ACBrNFe1.Configuracoes.Certificados.NumeroSerie :=
    Dados.qryConfigNUMEROSERIECERTFICADO.Value;

  // ACBrNFe.SSL.CarregarCertificado;

  with ACBrNFe1.Configuracoes.WebServices do // configura webservice
  begin
    UF := Dados.qryConfigUF.AsString;
    Ambiente := StrToTpAmb(Ok, IntToStr(Dados.qryConfigAMBIENTE.Value + 1));

    Visualizar := false;
    if Dados.qryConfigVISUALIZAR.Value = 'S' then
      Visualizar := true;

    Salvar := false;
    if Dados.qryConfigSALVARSOAP.Value = 'S' then
      Salvar := true;

    AjustaAguardaConsultaRet := false;
    if Dados.qryConfigAJUSTARAUTO.Value = 'S' then
      AjustaAguardaConsultaRet := true;

    if NaoEstaVazio(Dados.qryConfigAGUARDAR.AsString) then
    begin
      AguardarConsultaRet := ifThen(StrToInt(Dados.qryConfigAGUARDAR.AsString) <
        1000, StrToInt(Dados.qryConfigAGUARDAR.AsString) * 1000,
        StrToInt(Dados.qryConfigAGUARDAR.AsString));
      TimeOut := ifThen(StrToInt(Dados.qryConfigAGUARDAR.AsString) <
        1000, StrToInt(Dados.qryConfigAGUARDAR.AsString) * 1000,
        StrToInt(Dados.qryConfigAGUARDAR.AsString));
    end
    else
      Dados.qryConfigAGUARDAR.AsString := IntToStr(AguardarConsultaRet);
      TimeOut:= 60000;

    if NaoEstaVazio(Dados.qryConfigTENTATIVAS.AsString) then
      Tentativas := StrToInt(Dados.qryConfigTENTATIVAS.AsString)
    else
      Dados.qryConfigTENTATIVAS.AsString := IntToStr(Tentativas);

    if NaoEstaVazio(Dados.qryConfigINTERVALO.AsString) then
      IntervaloTentativas := ifThen(StrToInt(Dados.qryConfigINTERVALO.AsString)
        < 1000, StrToInt(Dados.qryConfigINTERVALO.AsString) * 1000,
        StrToInt(Dados.qryConfigINTERVALO.AsString))
    else
      Dados.qryConfigINTERVALO.AsString :=
        IntToStr(ACBrNFe1.Configuracoes.WebServices.IntervaloTentativas);

    ProxyHost := '';
    ProxyPort := '';
    ProxyUser := '';
    ProxyPass := '';

    ACBrNFe1.SSL.SSLType := TSSLType(Dados.qryconfigSSL_TIPO.AsInteger);
  end;

  with ACBrNFe1.Configuracoes.Arquivos do
  begin
    Salvar := false;
    SepararPorMes := true;
    AdicionarLiteral := false;
    if Dados.qryConfigLITERAL.Value = 'S' then
      AdicionarLiteral := true;

    EmissaoPathNFe := true;
    SalvarEvento := true;
    SepararPorCNPJ := true;
    SepararPorModelo := false;

    PathSalvar := Dados.qryConfigPATHSALVARNFE.Value;
    PathSchemas := Dados.qryConfigPATHSCHEMAS_NFE.Value;                //ExtractFileDir(Application.ExeName)) + 'temp.xml'
    PathNFe := Dados.qryConfigPATHENVIADA_NFE.Value;
    PathInu := Dados.qryConfigPATHINUTI_NFE.Value;
    PathEvento := Dados.qryConfigPATHEVENTO_NFE.Value;
  end;

  if ACBrNFe1.DANFE <> nil then
    if not Dados.qryConfigLOGOMARCA.IsNull then
      ACBrNFe1.DANFE.logo := Dados.qryConfigLOGOMARCA.Value;

  ACBrNFeDANFeRL2.Sistema := Dados.qryParametroEMPRESA.Value + ' | ' +
    Dados.qryParametroFONE1.Value + ' ' + Dados.qryParametroFONE2.Value;
  ACBrNFeDANFeRL2.Site := Dados.qryParametroSITE.Value;
  //ACBrNFeDANFeRL1.ImprimeNomeFantasia :=  True;
end;   }

function TfrmFechaVenda.Tipo_Transmissao: Integer;
var
  temPixAuto, temCartaoAuto, temAuto: Boolean;

  function ExisteSQL(const ASQL: string): Boolean;
  begin
    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Text := ASQL;
    dados.qryConsulta.ParamByName('venda').AsInteger := qryVendaCODIGO.AsInteger;
    dados.qryConsulta.Open;
    Result := (dados.qryConsulta.FieldByName('flg').AsInteger = 1);
  end;

  function SQL_ExistePix: string;
  begin
    Result :=
      'select iif(exists (' +
      '  select 1 from vendas_fpg vfpg ' +
      '  join forma_pagamento fpg on fpg.codigo = vfpg.id_forma ' +
      '  where vfpg.vendas_master = :venda ' +
      '    and vfpg.total > 0 ' +
      '    and upper(fpg.tipo) = ''I''), 1, 0) as flg ' +
      'from rdb$database';
  end;

  function SQL_ExisteCartao: string;
  begin
    Result :=
      'select iif(exists (' +
      '  select 1 from vendas_fpg vfpg ' +
      '  join forma_pagamento fpg on fpg.codigo = vfpg.id_forma ' +
      '  where vfpg.vendas_master = :venda ' +
      '    and vfpg.total > 0 ' +
      '    and upper(fpg.tipo) in (''C'',''E'')), 1, 0) as flg ' +
      'from rdb$database';
  end;

begin



  if bInformou_CNPJ then
    Exit(2); // NF-e

  if not bInformou_CPF then
    Exit(1); // NFC-e

  if temAuto then
    Exit(1);

  Result := 0; // não emite automático
end;

procedure TfrmFechaVenda.AbrirCadastroClienteFP;
var
  Form: TfrmCadPessoa;
  IdCli: Integer;
begin
  if qryVendaID_CLIENTE.IsNull then
  begin
    ShowMessage('Selecione um cliente antes de editar.');
    Exit;
  end;

  IdCli := qryVendaID_CLIENTE.AsInteger;

  // Garante qryPessoas aberta e posicionada
  if not dados.qryPessoas.Active then
    dados.qryPessoas.Open;

  if not dados.qryPessoas.Locate('CODIGO', IdCli, []) then
    raise Exception.CreateFmt('Cliente %d não encontrado.', [IdCli]);

  Form := TfrmCadPessoa.Create(Application);
  try
    if Form.ShowModal = mrOk then
    begin
      if dados.qryPessoas.State in dsEditModes then
        dados.qryPessoas.Post;
      if dados.qryPessoas.CachedUpdates then
        dados.qryPessoas.ApplyUpdates(0);
      dados.qryPessoas.Refresh;
    end
    else
    begin
      if dados.qryPessoas.State in dsEditModes then
        dados.qryPessoas.Cancel;
    end;
  finally
    Form.Free;
  end;
end;

procedure TfrmFechaVenda.acDAVExecute(Sender: TObject);
begin
  if dados.qryTerminalEXIBE_F4.Value = 'S' then
  begin
    btDAVClick(self);
  end;
end;

procedure TfrmFechaVenda.acDeleteFormaExecute(Sender: TObject);
begin
  // qryVendasFPG.Delete;
end;

procedure TfrmFechaVenda.actAcrescimoExecute(Sender: TObject);
begin
  MostraPainelFuncoes;
  if PageControl1.ActivePage = TabPrecoNormal then
  begin
    pnACrescimo.Visible := true;
    PnDesconto.Visible := false;
    pnCPF.Visible := false;
    pnMaisInfo.Visible := false;
    edtPercentualAcrescimo.SetFocus;
  end;

  if PageControl1.ActivePage = TabFinaliza then
  begin
    if btnPedido.Enabled = true then
      btnPedido.Click;
  end;

end;

procedure TfrmFechaVenda.actBuscaExecute(Sender: TObject);
var
  aSaldo, aCredito: currency;
  CNPJInformado: string;
  ClienteExiste: Boolean;
  CodCliente: Integer;
  RazaoCliente: string;
begin
  qryCliente.Refresh;
  frmBuscarCliente := tfrmBuscarCliente.Create(self);
  try
    frmBuscarCliente.ShowModal;
  finally
    if frmBuscarCliente.Tag = 1 then
    begin
      qryVenda.Edit;
      if frmBuscarCliente.idCliente = 1 then
      begin
        qryVendaNOME.AsString := 'CONSUMIDOR FINAL';
        bInformou_CNPJ := False;
        bInformou_CPF := False;
      end else
      begin
        qryVendaNOME.AsString := frmBuscarCliente.qryClienteRAZAO.Value;
        if Length(frmBuscarCliente.qryClienteCNPJ.AsString) >= 15 then
        begin
          bInformou_CNPJ := True;
          bInformou_CPF := False
        end else
        begin
          bInformou_CPF := True;
          bInformou_CNPJ := False;
         end;

      end;

      CreditoDevolucao(frmBuscarCliente.idCliente);
      CreditoCliente(qryVendaID_CLIENTE.AsInteger);

      qryVendaID_CLIENTE.AsInteger := frmBuscarCliente.idCliente;
      qryVenda.Post;

      qryCliente.Refresh;
      aCredito := 0;

      if dados.qryEmpresa.FieldByName('CASHBACK').Value = 'S' then
      begin
        if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
        then
        begin
          aCredito := CreditoCliente(qryVendaID_CLIENTE.AsInteger);
        end;
      end;
    end else
    begin
      CNPJInformado := TiraPontos(frmBuscarCliente.edBuscaClientes.Text);
      if (Length(CNPJInformado) = 14) then
      begin
        // Verifica se cliente já existe em PESSOAS
        with Dados.qryExecute  do
        begin
          Close;
          SQL.Text := 'SELECT CODIGO, RAZAO FROM PESSOA WHERE CNPJ = :CNPJ';
          Params[0].AsString := CNPJInformado;
          Open;
          ClienteExiste := not IsEmpty;
          if ClienteExiste then
          begin
            CodCliente   := FieldByName('CODIGO').AsInteger;
            RazaoCliente := FieldByName('RAZAO').AsString;
          end;
          Close;
        end;
        if not dados.qryVendasParametrosNUMEROSERIECERTFICADO.IsNull then
        begin
          // Se não existir, cadastra novo cliente
          if not ClienteExiste then
          begin
            with Dados.qryExecute  do
            begin
              SQL.Clear;
              SQL.Add('INSERT INTO PESSOA (');
              SQL.Add('  CODIGO, CNPJ, RAZAO, FANTASIA, ENDERECO, NUMERO, BAIRRO, CEP,');
              SQL.Add('  EMAIL1, MUNICIPIO, UF, CODMUN, TIPO, ATIVO, CLI, EMPRESA,');
              SQL.Add('  FORN, FAB, IE, FUN, ADM, LIMITE, ISENTO, SALARIO, CCF, SPC,');
              SQL.Add('  TRAN, FATURA, CHEQUE, DT_CADASTRO, REGIME_TRIBUTARIO');
              SQL.Add(') VALUES (');
              SQL.Add('  :CODIGO, :CNPJ, :RAZAO, :FANTASIA, :ENDERECO, :NUMERO, :BAIRRO, :CEP,');
              SQL.Add('  :EMAIL1, :MUNICIPIO, :UF, :CODMUN, :TIPO, :ATIVO, :CLI, :EMPRESA,');
              SQL.Add('  :FORN, :FAB, :IE, :FUN, :ADM, :LIMITE, :ISENTO, :SALARIO, :CCF, :SPC,');
              SQL.Add('  :TRAN, :FATURA, :CHEQUE, :DT_CADASTRO, :REGIME_TRIBUTARIO');
              SQL.Add(');');

              // Parâmetros chaves
              dmrotinas.Pessoa.Clear;
              dmrotinas.BuscaCNPJ(CNPJInformado);
              ParamByName('CODIGO').AsInteger := Dados.Numerador('PESSOA','CODIGO','N','','');
              ParamByName('CNPJ').AsString   := CNPJInformado;
              ParamByName('RAZAO').AsString  := UpperCase(dmrotinas.Pessoa.razao);
              if dmrotinas.Pessoa.fantasia = '' then
                ParamByName('FANTASIA').AsString := UpperCase(dmrotinas.Pessoa.razao)
              else
                ParamByName('FANTASIA').AsString := UpperCase(dmrotinas.Pessoa.fantasia);
              ParamByName('ENDERECO').AsString := UpperCase(dmrotinas.Pessoa.Logradouro);
              ParamByName('NUMERO').AsString   := UpperCase(dmrotinas.Pessoa.numero);
              ParamByName('BAIRRO').AsString   := UpperCase(dmrotinas.Pessoa.Bairro);
              ParamByName('CEP').AsString      := TiraPontos(dmrotinas.Pessoa.cep);
              ParamByName('EMAIL1').AsString   := UpperCase(dmrotinas.Pessoa.email);

              Dados.qryConsulta.Close;
              Dados.qryConsulta.SQL.Text :=
                'SELECT DESCRICAO ' +
                'FROM CIDADE ' +
                'WHERE UPPER(' +
                '  REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(DESCRICAO, ''Á'', ''A''), ''Ã'', ''A''), ''Ç'', ''C''), ''É'', ''E''), ''Í'', ''I''), ''Ó'', ''O''), ''Ú'', ''U'')' +
                ') =:COD';
              Dados.qryConsulta.Params[0].AsString :=
                UpperCase(TiraAcentos(dmrotinas.Pessoa.Municipio));
              Dados.qryConsulta.Open;
              if not Dados.qryConsulta.IsEmpty then
                ParamByName('MUNICIPIO').AsString := Dados.qryConsulta.FieldByName('DESCRICAO').AsString
              else
                ParamByName('MUNICIPIO').AsString := UpperCase(dmrotinas.Pessoa.Municipio);

              ParamByName('UF').AsString        := UpperCase(dmrotinas.Pessoa.uf);
              ParamByName('CODMUN').AsInteger   := Dados.BuscaCodigoIbge(
                                                    ParamByName('MUNICIPIO').AsString,
                                                    ParamByName('UF').AsString
                                                  );

              // Campos adicionais fixos
              ParamByName('TIPO').AsString       := 'JURÍDICA';
              ParamByName('ATIVO').AsString      := 'S';
              ParamByName('CLI').AsString        := 'S';
              ParamByName('EMPRESA').AsInteger   := Dados.qryEmpresaCODIGO.Value;
              ParamByName('FORN').AsString       := 'N';
              ParamByName('FAB').AsString        := 'N';
              ParamByName('REGIME_TRIBUTARIO').AsString := 'SIMPLES';
              dmNFe.ConfiguraNFe('NFe');
              dmNFe.ACBrNFe.WebServices.ConsultaCadastro.Clear;
              dmNFe.ACBrNFe.WebServices.ConsultaCadastro.UF := UpperCase(dmrotinas.Pessoa.uf);
              dmNFe.ACBrNFe.WebServices.ConsultaCadastro.CNPJ := CNPJInformado;

              var sIE: string;
              if dmNFe.ACBrNFe.WebServices.ConsultaCadastro.Executar then
              begin
                // Ajusta regime
                if SameText(dmNFe.ACBrNFe.WebServices.ConsultaCadastro.RetConsCad.InfCad.Items[0].xRegApur, 'NORMAL') then
                  ParamByName('REGIME_TRIBUTARIO').AsString := 'NORMAL'
                else
                  ParamByName('REGIME_TRIBUTARIO').AsString := 'SIMPLES';

                // Define ISENTO/IE corretamente
                sIE := Trim(dmNFe.ACBrNFe.WebServices.ConsultaCadastro.RetConsCad.InfCad.Items[0].IE);

                if SameText(sIE, 'ISENTO') then
                begin
                  // Contribuinte ISENTO
                  ParamByName('ISENTO').AsString := '1';  // 0=Contrib., 1=Isento, 2=Não contrib.
                  ParamByName('IE').Clear;                // NÃO envie 'ISENTO' na IE
                end
                else if sIE <> '' then
                begin
                  // Contribuinte normal (tem IE numérica)
                  ParamByName('ISENTO').AsString := '0';
                  ParamByName('IE').AsString     := TiraPontos(sIE);
                end
                else
                begin
                  // Não contribuinte
                  ParamByName('ISENTO').AsString := '2';
                  ParamByName('IE').Clear;
                end;
              end
              else
              begin
                // Falha na consulta: mantém como não contribuinte e sem IE
                ParamByName('ISENTO').AsString := '2';
                ParamByName('IE').Clear;
              end;

              ParamByName('FUN').AsString        := 'N';
              ParamByName('ADM').AsString        := 'N';
              ParamByName('LIMITE').AsCurrency   := 0;
              ParamByName('ISENTO').AsString     := '2';
              ParamByName('SALARIO').AsCurrency  := 0;
              ParamByName('CCF').AsString        := 'N';
              ParamByName('SPC').AsString        := 'N';
              ParamByName('TRAN').AsString       := 'N';
              ParamByName('FATURA').AsString     := 'N';
              ParamByName('CHEQUE').AsString     := 'N';
              ParamByName('DT_CADASTRO').AsDate  := Date;

              // Executa e comita
              ExecSQL;
              Dados.Conexao.Commit;

              // Captura resultados
              CodCliente   := ParamByName('CODIGO').AsInteger;
              RazaoCliente := ParamByName('RAZAO').AsString;
            end;
          end;

          if not dados.qryVendasParametrosNUMEROSERIECERTFICADO.IsNull then
          begin
            bInformou_CNPJ := True;
          end;
          // Atribui cliente na venda e exibe no formulário
          //lblCliente.Caption := RazaoCliente;
          if qryVenda.State in dsEditModes then
            qryVenda.Edit;
          qryVendaID_CLIENTE.Value := CodCliente;
          qryVendaCPF_NOTA.Value   := CNPJInformado;
          qryVendaNOME.Value       := RazaoCliente;
          qryVenda.Post;
        end
        else
        begin
          if qryVenda.State in dsEditModes then
            qryVenda.Edit;
          qryVendaCPF_NOTA.Value := CNPJInformado;
        end;

      end;
      if (Length(CNPJInformado) = 11) then
      begin
        if qryVenda.State in dsEditModes then
          qryVenda.Edit;
        qryVendaCPF_NOTA.Value := CNPJInformado;
        if not dados.qryVendasParametrosNUMEROSERIECERTFICADO.IsNull then
        begin
          bInformou_CPF := True;
        end;
        qryVenda.Post;
      end;
    end;

    frmBuscarCliente.Free;
  end;

end;

procedure TfrmFechaVenda.actCancelarExecute(Sender: TObject);
begin
  if PageControl1.ActivePage = TabPrecoNormal then
    btnCancelarClick(self);
  if PageControl1.ActivePage = TabFinaliza then
    Close;
end;

procedure TfrmFechaVenda.actConcluirExecute(Sender: TObject);
begin
  if dados.qryTerminalEXIBE_F3.Value = 'S' then
  begin
    btnConcluir.Click;
  end;

end;

procedure TfrmFechaVenda.actCPFExecute(Sender: TObject);
var
  CPFTef: string;
begin
  MostraPainelFuncoes;
  if PageControl1.ActivePage = TabPrecoNormal then
  begin

    PnDesconto.Visible := false;
    pnACrescimo.Visible := false;
    pnCPF.Visible := true;
    pnMaisInfo.Visible := false;
    DBEdit5.SetFocus;

    if dados.qryEmpresausa_tef.Value = 'S' then
    begin

      FrmTEF.ConfigurarTEF(dados.qryTerminalTEF_LOG.AsString,
        dados.qryTerminalTEF_TROCO_MAXIMO.AsFloat,
        dados.qryTerminalTEF_VIA_REDUZIDA.AsString = 'S',
        dados.qryTerminalTEF_MULTIPLO_CARTOES.AsString = 'S',
        dados.qryTerminalTEF_MAX_CARTOES.AsInteger,
        dados.qryTerminalTEF_SOFT_HOUSE.AsString,
        dados.qryTerminalTEF_REGISTRO.AsString,
        dados.qryTerminalTEF_APLICACAO.AsString,
        dados.qryTerminalTEF_VERSAO.AsString);

      FrmTEF.AtivarTef(dados.qryTerminalTEF_GERENCIADOR.AsInteger);
      CPFTef := FrmTEF.SolicitaCPF;

      if CPFTef <> '' then
      begin
        if qryVenda.State in dsEditModes then
          qryVenda.Edit;
        qryVendaCPF_NOTA.Value := CPFTef;
      end;
    end;
  end;

  if PageControl1.ActivePage = TabFinaliza then
  begin
    if btnFinalizar.Enabled = true then
      btnFinalizar.Click;
  end;

end;

procedure TfrmFechaVenda.actDescontoExecute(Sender: TObject);
begin
  //Desconto aplicado na tela de pdv, não se faz necessário essa rotina.
  Exit;

  if FrmPDV.qrPermissoes.FieldByName('PERCENTUAL_DESCONTO').AsFloat <= 0 then
  begin
    ShowMessage('Você não possuí percentual de desconto para aplicar');
    Exit;
  end;

  MostraPainelFuncoes;
  if PageControl1.ActivePage = TabPrecoNormal then
  begin
    PnDesconto.Visible := true;
    pnACrescimo.Visible := false;
    pnCPF.Visible := false;
    pnMaisInfo.Visible := false;
    edtDesconto.SetFocus;
  end;

  if PageControl1.ActivePage = TabFinaliza then
  begin
    if btnTransmitir.Enabled = true then
      btnTransmitir.Click;
  end;

end;

procedure TfrmFechaVenda.actSelecionaGridExecute(Sender: TObject);
begin

  if PageControl1.ActivePage = TabPrecoNormal then
  begin
    qryVendasFPG.First;
    DBCtrlGridCategoria.SetFocus;
    gdPagamentos.SelectedIndex := 2;
  end;

end;

procedure TfrmFechaVenda.actTabelaExecute(Sender: TObject);
begin
  if pnTabPreco.Visible = false then
    exit;

  DBLookupComboBox4.SetFocus;
end;

{procedure TfrmFechaVenda.AdicionarPagamentosAoXML(var NF: NotaFiscal);
  function OnlyNumbers(const S: string): string;
  var ch: Char;
  begin
    Result := '';
    for ch in S do
      if ch in ['0'..'9'] then Result := Result + ch;
  end;

  function MapFormaToTPag(const AIdForma: Integer): TpcnFormaPagamento;
  var Q: TFDQuery; SDesc, STipo: string;
  begin
    Result := fpOutro;
    Q := TFDQuery.Create(nil);
    try
      Q.Connection := Dados.Conexao;
      Q.SQL.Text := 'select descricao, tipo from forma_pagamento where codigo=:id';
      Q.ParamByName('id').AsInteger := AIdForma;
      Q.Open;
      SDesc := UpperCase(Q.FieldByName('DESCRICAO').AsString);
      STipo := UpperCase(Q.FieldByName('TIPO').AsString);

      if (STipo = 'I') or (Pos('PIX', SDesc) > 0) then
        Result := fpPagamentoInstantaneo
      else if (STipo = 'E') or (Pos('DÉBITO', SDesc) > 0) or (Pos('DEBITO', SDesc) > 0) then
        Result := fpCartaoDebito
      else if (STipo = 'C') or (Pos('CRÉDITO', SDesc) > 0) or (Pos('CREDITO', SDesc) > 0) then
        Result := fpCartaoCredito
      else if (STipo = 'D') or (Pos('DIN', SDesc) > 0) or (Pos('DINHEIRO', SDesc) > 0) then
        Result := fpDinheiro
      else if Pos('BOLETO', SDesc) > 0 then
        Result := fpBoletoBancario
      else if Pos('CHEQUE', SDesc) > 0 then
        Result := fpCheque
      else if (STipo = 'F') or (Pos('CRÉDITO LOJA', SDesc) > 0) then
        Result := fpCreditoLoja
      else if Pos('VALE REFEI', SDesc) > 0 then
        Result := fpValeRefeicao
      else if Pos('VALE PRES', SDesc) > 0 then
        Result := fpValePresente;
    finally
      Q.Free;
    end;
  end;

var vTrocoAcum, vValor: Double;
begin
  vTrocoAcum := 0;
  if not qryVendasFPG.Active then
  begin
    qryVendasFPG.Params[0].Value := qryVendaCODIGO.Value;
    qryVendasFPG.Open;
  end;

  qryVendasFPG.First;
  while not qryVendasFPG.Eof do
  begin
    vValor := qryVendasFPGVALOR.AsFloat;
    if vValor > 0 then
    begin
      with NF.NFe.pag.Add do
      begin
        tPag := MapFormaToTPag(qryVendasFPGID_FORMA.AsInteger);
        // valor efetivamente pago nessa linha (descontando troco daquela linha, se houver)
        vPag := ToCurr2(vValor - qryVendasFPGTROCO.AsFloat);
      end;
      vTrocoAcum := vTrocoAcum + qryVendasFPGTROCO.AsFloat;
    end;
    qryVendasFPG.Next;
  end;

  // fallback: se não houver nenhuma linha, garante um pagamento mínimo (compatibilidade)
  if NF.NFe.pag.Count = 0 then
  begin
    with NF.NFe.pag.Add do
    begin
      tPag := fpDinheiro;
      vPag := ToCurr2(qryVenda.FieldByName('TOTAL').AsFloat);
    end;
  end;

  if vTrocoAcum > 0 then
    NF.NFe.pag.vTroco := ToCurr2(vTrocoAcum);
end;
}
procedure TfrmFechaVenda.ApagaFpgZerada;
begin
  dados.qryExecute.Close;
  dados.qryExecute.SQL.Text :=
    'delete from vendas_fpg  where vendas_master=:codigo and valor=0 and fez_tef=''N''';
  dados.qryExecute.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryExecute.ExecSQL;
  dados.Conexao.CommitRetaining;

end;

procedure TfrmFechaVenda.AplicarCreditoCliente(CodigoCliente: Integer;
  ValorUsado: currency);
var
  qry: TFDQuery;
  ValorRestante, ValorAtual, NovoValor, ValorBaixa: Currency;
  Codigo: Integer;
begin
  ValorRestante := ValorUsado;

  qry := TFDQuery.Create(nil);
  try
    qry.Connection := dados.Conexao;
    qry.FetchOptions.Unidirectional := True;
    qry.SQL.Text :=
      'SELECT CODIGO, VL_RESTANTE, COALESCE(VRECEBIDO, 0) AS RECEBIDO ' +
      'FROM CRECEBER ' +
      'WHERE CREDITO = ''S'' AND SITUACAO = ''A'' AND FKCLIENTE = :ID ' +
      'AND VL_RESTANTE < 0 ORDER BY DATA';
    qry.ParamByName('ID').AsInteger := CodigoCliente;
    qry.Open;

    while not qry.Eof and (ValorRestante > 0) do
    begin
      ValorAtual := Abs(qry.FieldByName('VL_RESTANTE').AsCurrency);
      Codigo := qry.FieldByName('CODIGO').AsInteger;
      ValorBaixa := min(ValorAtual, ValorRestante);
      NovoValor := -(ValorAtual - ValorBaixa);


      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'UPDATE CRECEBER SET ' +
        'VL_RESTANTE = :NOVO_VALOR, ' +
        'VRECEBIDO = COALESCE(VRECEBIDO, 0) + :VALOR_BAIXA, ' +
        'HISTORICO = COALESCE(HISTORICO, '''') || :HIST, ' +
        ' DATA_RECEBIMENTO = :DATA_REC, ' +
        'SITUACAO = CASE WHEN ABS(:NOVO_VALOR) <= 0.009 THEN ''T'' ELSE SITUACAO END ' +
        'WHERE CODIGO = :COD';

      dados.qryExecute.ParamByName('NOVO_VALOR').AsCurrency := NovoValor;
      dados.qryExecute.ParamByName('VALOR_BAIXA').AsCurrency := ValorBaixa;
      dados.qryExecute.ParamByName('HIST').AsString :=
        ('|Pagamento via crédito venda: ' + qryVendaCODIGO.AsString);
      dados.qryExecute.ParamByName('DATA_REC').AsDate := Date;
      dados.qryExecute.ParamByName('COD').AsInteger := Codigo;
      dados.qryExecute.ExecSQL;

      RegistrarRecebimentoCliente(Codigo, CodigoCliente, ValorBaixa);

      ValorRestante := ValorRestante - ValorBaixa;
      qry.Next;
    end;
    dados.Conexao.CommitRetaining;
  finally
    qry.Close;
    FreeAndNil(qry);
  end;
end;

procedure TfrmFechaVenda.btnFinalizarClick(Sender: TObject);
begin
  if btnFinalizar.Visible = false then
    exit;

  if vImprime then
  begin
    if Application.messageBox('Deseja Finalizar Venda?', 'Confirmação',
      mb_Yesno) = mrNo then
    begin
      vFinalizou := false;
      exit;
    end;
  end;
  FinalizaPedido;
end;

procedure TfrmFechaVenda.ImprimePedido;
var
  vEndereco, sTexto: String;
  SL: TStringList;
  CreditoTotal, CreditoRestante: Currency;
  LSenha: Integer;
begin

  try

    SL := TStringList.Create;

    SL.add('</ce>' + dados.qryEmpresaFANTASIA.AsString);
    SL.add('</ce>' + 'CNPJ ' + dados.qryEmpresaCNPJ.AsString);
    SL.add(dados.qryEmpresaENDERECO.AsString + ',' +
      dados.qryEmpresaNUMERO.Value);
    SL.add(Trim(dados.qryEmpresaBAIRRO.AsString) + ' - ' +
      Trim(dados.qryEmpresaCIDADE.AsString) + '-' +
      Trim(dados.qryEmpresaUF.AsString));
    SL.add('Fone: ' + Trim(dados.qryEmpresaFONE.AsString));

    qryCliente.Locate('CODIGO', qryVendaID_CLIENTE.Value);

    vEndereco := qryCliente.FieldByName('ENDERECO').AsString + ',' +
      qryCliente.FieldByName('NUMERO').AsString;

    SL.add('</linha_simples>');
    if dados.TerminalCaixa then
      sTexto := 'NOTA No. ' + FormatFloat('0000', qryVendaCODIGO.AsFloat)
    else
      sTexto := 'PRE VENDA No. ' + FormatFloat('0000', qryVendaCODIGO.AsFloat);

    SL.add('<n>' + PadCenter(sTexto, dados.qryTerminalCOLUNAS.AsInteger, '*')
      + '</n>');
    SL.add('</linha_simples>');
    sTexto := FormatFloat('0000', qryCliente.FieldByName('CODIGO').AsFloat) +
      '=>' + qryCliente.FieldByName('RAZAO').AsString;
    SL.add('</ae>Cliente...: ' + sTexto);
    if chkEntrega.Checked then
    begin

      SL.add('CNPJ/CPF..:' + qryCliente.FieldByName('CNPJ').AsString);
      SL.add('Endereco..: ' + vEndereco);
      SL.add('Comp......:' + qryCliente.FieldByName('COMPLEMENTO').AsString);
      SL.add('Bairro....: ' + qryCliente.FieldByName('BAIRRO').AsString);
      SL.add('Cidade....: ' + qryCliente.FieldByName('MUNICIPIO').AsString + '-'
        + qryCliente.FieldByName('UF').AsString);
      SL.add('CEP.......: ' + qryCliente.FieldByName('CEP').AsString);
      SL.add('Telefone..: ' + qryCliente.FieldByName('FONE1').AsString + ' ' +
        qryCliente.FieldByName('CELULAR1').AsString);
    end;

    SL.add('Emitido em:' + qryVendaDATA_EMISSAO.AsString);
    SL.add('Hora......:' + FormatDateTime('HH:MM:SS', now));
    SL.add('Vendedor..:' + qryVendaVIRTUAL_VENDEDOR.Value);

    SL.add('</linha_simples>');
    SL.add('<c>' + PadRight('COD', 5) + PadRight('PRODUTO', 26) + '     ' +
      PadRight('QTD', 6) + PadLeft('V.UNIT', 8) + PadLeft('TOTAL', 10)
      + '</c>');
    SL.add('</linha_simples>');

    qryItem.Close;
    qryItem.Params[0].Value := qryVendaCODIGO.Value;
    qryItem.Open;

    qryItem.First;
    While not qryItem.Eof do
    begin
      SL.add('<c>' + PadRight(qryItem.FieldByName('ID_PRODUTO').AsString, 5) +
        ' ' + PadRight(qryItem.FieldByName('DESCRICAO_SL').AsString, 26) +
        '     ' + PadRight(qryItem.FieldByName('QTD').AsString, 6) +
        PadLeft(FormatFloat('0.00', qryItem.FieldByName('PRECO').AsFloat), 7) +
        PadLeft(FormatFloat('0.00', qryItem.FieldByName('VALOR_ITEM').AsFloat),
        10) + '</c>');
      qryItem.Next;
    end;

    SL.add('</linha_simples>');

    if dados.TerminalCaixa then
    begin
      SL.add('</ae>SubtTotal..: ' + FormatFloat('###,##0.00',
        qryVendaSUBTOTAL.AsFloat));
      SL.add('Desconto...: ' + FormatFloat('##0.00',
        qryVenda.FieldByName('DESCONTO').AsFloat) + '| Desconto itens.: ' +
        FormatFloat('##0.00', qryDescontoItensDESCONTOITENS.AsFloat));

      { SL.add('Desconto nos itens.: ' + FormatFloat('##0.00',
        qryDescontoItensDESCONTOITENS.AsFloat)); }

    end;
    SL.add('Total......: ' + FormatFloat('###,##0.00', qryVendaTOTAL.AsFloat));

    if dados.TerminalCaixa then
    begin
      SL.add('Valor Pago.: ' + FormatFloat('###,##0.00',
        qryVendaDINHEIRO.AsFloat) + '| Troco......: ' +
        FormatFloat('###,##0.00', qryVendaTROCO.AsFloat));
      { SL.add('Troco......: ' + FormatFloat('###,##0.00',
        qryVendaTROCO.AsFloat)); }
    end;

    if dados.TerminalCaixa then
    begin

      SL.add('<n>' + PadCenter('Forma de pagamento',
        dados.qryTerminalCOLUNAS.AsInteger, '*') + '</n>');

      qryVendasFPG.First;
      while not qryVendasFPG.Eof do
      begin
        if qryVendasFPGVALOR.AsFloat > 0 then
          SL.add(PadRight(qryVendasFPGVIRTUAL_FORMA.Value, 20, '.') + ': ' +
            FormatFloat(',0.00', qryVendasFPGVALOR.AsFloat));
        qryVendasFPG.Next;
      end;
    end;

    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Clear;
    dados.qryConsulta.SQL.add
      ('select cr.dtvencimento, cr.valor from creceber cr');
    dados.qryConsulta.SQL.add('where');
    dados.qryConsulta.SQL.add('cr.fk_venda=:id');
    dados.qryConsulta.Params[0].Value := qryVendaCODIGO.AsInteger;
    dados.qryConsulta.Open;
    dados.qryConsulta.First;

    if not dados.qryConsulta.IsEmpty then
      SL.add('<n>' + PadCenter('Parcelas', dados.qryTerminalCOLUNAS.AsInteger,
        '*') + '</n>');

    while not dados.qryConsulta.Eof do
    begin
      sTexto := '';

      sTexto := dados.qryConsulta.FieldByName('dtvencimento').AsString + ' ' +
        FormatFloat('0.00', dados.qryConsulta.FieldByName('valor').AsFloat);
      dados.qryConsulta.Next;

      if not dados.qryConsulta.Eof then
        sTexto := sTexto + ' ' + dados.qryConsulta.FieldByName('dtvencimento')
          .AsString + ' ' + FormatFloat('0.00',
          dados.qryConsulta.FieldByName('valor').AsFloat);

      SL.add(sTexto);

      dados.qryConsulta.Next;
    end;

    if Trim(qryVendaOBSERVACOES.AsString) <> '' then
    begin
      SL.add('</linha_simples>');
      SL.add(qryVendaOBSERVACOES.AsString);
    end;

    SL.add('</linha_simples>');
    SL.add('</ae>Declaro ter recebido a mercadoria, ');
    SL.add('Assinatura:');
    SL.add('</linha_simples>');
    if UsouCredito and (ValorCreditoUsado > 0) then
    begin
      CreditoTotal := Abs(ObterCreditoDisponivel(qryVendaID_CLIENTE.AsInteger) + ValorCreditoUsado);
      CreditoRestante := CreditoTotal - ValorCreditoUsado;
      SL.Add('</linha_simples>');
      SL.Add('Crédito utilizado: R$ ' + FormatFloat('#,##0.00', ValorCreditoUsado));
      SL.Add('Crédito restante: R$ ' + FormatFloat('#,##0.00', CreditoRestante));
      SL.Add('</linha_simples>');
    end;
    SL.add('<ce><n>DOCUMENTO NAO FISCAL</n></ce>');
    SL.add('<ce>' + dados.qryEmpresaOBSDAV.AsString + '</ce>');
    SL.add('</linha_dupla>');
    SL.Add('<barra_largura>'+ '5' +'</barra_largura>');
    SL.Add('<barra_altura>'+ '75' +'</barra_altura>');
    SL.Add('<ean13>' + qryVendaCODIGO.AsString + '</ean13>');


    if dados.qryEmpresaIMPRIMIR_SENHA_PEDIDO.AsString = 'S' then
    begin
      LSenha := GerarSenhaAtendimento;

      ImprimeSenha(IntToStr(LSenha), SL);
    end;

    SL.add('</corte>');
    Memo1.Lines.Text := SL.Text;
  finally
    SL.Free;
  end;

  DMImpressao.ConfiguraImpressora('');

  Memo1.Lines.SaveToFile(ExtractFilePath(Application.ExeName) + 'caixa.txt');

  if DMImpressao.aCBrPosPrinter1.Ativo then
  begin
    DMImpressao.ImprimeLogo;
    DMImpressao.ImprimeTexto(Memo1.Text);
  end
  else
    ShowMessage('Erro ao imprimir!');

  if dados.qryTerminalIMPRIMIR_FICHAS_PRODUCAO.AsString = 'S' then
  begin
    ImpressaoProducao;
  end;

  OfertasDay;

end;

procedure TfrmFechaVenda.ImprimeSenha(ANumeroSenha: String; ASL: TStringList);
var
  sTexto: string;
  qrySenha : TFDQuery;
begin

  qrySenha := TFDQuery.Create(nil);
  try
    qrySenha.Connection := dados.Conexao;
    qrySenha.Close;
    qrySenha.SQL.Add('select vm.fkempresa,');
    qrySenha.SQL.Add('       emp.fantasia,');
    qrySenha.SQL.Add('       emp.cnpj,');
    qrySenha.SQL.Add('       vm.codigo as venda,');
    qrySenha.SQL.Add('       vm.data_emissao');
    qrySenha.SQL.Add('from vendas_master vm');
    qrySenha.SQL.Add('inner join empresa emp on emp.codigo = vm.fkempresa');
    qrySenha.SQL.Add('where vm.codigo = :venda');
    qrySenha.SQL.Add('  and vm.fkempresa = :empresa');
    qrySenha.ParamByName('venda').Value := qryVendaCODIGO.Value;
    qrySenha.ParamByName('empresa').Value := qryVendaFKEMPRESA.Value;
    qrySenha.Open;

    ASL.Add('</zera>');
    ASL.add('</linha_dupla>');
    ASL.add('</ae><c><n>' + dados.qryEmpresaFANTASIA.AsString + '</n></c>');
    ASL.add('<c><n>CNPJ:' + dados.qryEmpresaCNPJ.AsString + '</n></c>');
    ASL.add('</linha_dupla>');
    ASL.add('</fn></ce><a><e><n>****SENHA No. ' + ANumeroSenha + '****</n></e></a>');
    ASL.add('</fn></ae><e><n>DATA:' + qrySenha.FieldByName('DATA_EMISSAO').AsString + '</n></e>');
    ASL.add('<e><n>Hora:' + timetostr(now) + '</n></e>');
    ASL.add('<e><n>Vendedor:' + qryVendaVIRTUAL_VENDEDOR.AsString + '</n></e>');
    ASL.add('<e><n>VENDA:' + qryVendaCODIGO.AsString + '</n></e>');
    ASL.add('</linha_dupla>');

    ASL.SaveToFile(ExtractFilePath(Application.ExeName) + 'senha.txt');

  finally
    FreeAndNil(qrySenha);
  end;


end;

procedure TfrmFechaVenda.gdPagamentosEnter(Sender: TObject);
begin
  gdPagamentos.SelectedIndex := 2;
end;

procedure TfrmFechaVenda.gdPagamentosKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = vk_escape then
    Close;
end;

procedure TfrmFechaVenda.gdPagamentosKeyPress(Sender: TObject; var Key: Char);
var
  LLetra: string;
begin

  if Key = #13 then
  begin
    if qryVendasFPG.State = dsEdit then
      qryVendasFPG.Post;

    if not qryVendasFPG.Eof then
    begin

      Key := #0;
      if (Sender is TDBGrid) then
        TDBGrid(Sender).Perform(WM_KEYDOWN, VK_DOWN, 0)
      else
        Perform(Wm_NextDlgCtl, 0, 0);
    end;

    if qryVendasFPGTTOTAL.AsVariant >= qryVendaTOTAL.AsFloat then
      btnConcluirClick(Sender);
  end;

  LLetra := UpperCase(Key);

  if not qryFPG.Locate('TIPO', LLetra, []) then
    Exit;

  if MatchStr(LLetra, ['A', 'B', 'C', 'D', 'G', 'H', 'I', 'J', 'K', 'L',
                       'M', 'N', 'O', 'P', 'Q', 'R', 'S', 'T', 'U', 'V', 'W']) then
  begin
    InformarValor;
    CalculaRestante;
    DBCtrlGridCategoria.SetFocus;
  end;

  if MatchStr(LLetra, ['E', 'F']) then
  begin
    valor_informado := edtVlRestante.Value;
    InformarValor;
    CalculaRestante;
    DBCtrlGridCategoria.SetFocus;
  end;

  if MatchStr(LLetra, ['X', 'Y', 'Z']) then
    DBCtrlGridCategoria.SetFocus;


  if (StrToFloatDef(edtVlRestante.Text, 0) = 0) and (qryFPG.FieldByName('GERAR_NF_AUTOMATICAMENTE').AsString = 'S') then
    btnTransmitirClick(btnTransmitir);

end;

procedure TfrmFechaVenda.sCanceladaNFE;
begin
  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;
  qryNFE_MSITUACAO.Value := '3';
  qryNFE_M.Post;
  Dados.Conexao.CommitRetaining;
  ShowMessage(DmNFe.ACBrNFe.WebServices.Retorno.xMotivo);
  Close;
end;

procedure TfrmFechaVenda.sDenegadaNFE;
begin
  DmNFe.ACBrNFe.NotasFiscais.Items[0].GravarXML;
  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;
  qryNFE_MCHAVE.Value := copy(DmNFe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.infNFe.Id, 4, 100);
  qryNFE_MXML.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0].XML;
  qryNFE_MPROTOCOLO.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.procNFe.nProt;
  qryNFE_MFLAG.Value := 'N';
  qryNFE_MSITUACAO.Value := '6';
  qryNFE_MHORA_EMISSAO.Value := Now;
  qryNFE_MHORA_SAIDA.Value := Now;
  qryNFE_M.Post;
  Dados.Conexao.CommitRetaining;
  Close;
end;

procedure TfrmFechaVenda.sDuplicidadeNFE;
begin
  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;
  qryNFE_MSITUACAO.Value := '4';
  qryNFE_MHORA_EMISSAO.Value := Now;
  qryNFE_MHORA_SAIDA.Value := Now;
  qryNFE_M.Post;
  Dados.Conexao.CommitRetaining;
  //ShowMessage(DmNFe.ACBrNFe.WebServices.Retorno.xMotivo);
  ShowMessage(DmNFe.ACBrNFe.WebServices.Enviar.xMotivo);
  Close;
end;

procedure TfrmFechaVenda.sInutilizadaNFE;
begin
  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;
  qryNFE_MSITUACAO.Value := '5';
  qryNFE_M.Post;
  Dados.Conexao.CommitRetaining;
  ShowMessage(DmNFe.ACBrNFe.WebServices.Retorno.xMotivo);
  Close;
end;

procedure TfrmFechaVenda.sDenegadoNFE;
begin
  DmNFe.ACBrNFe.NotasFiscais.Items[0].GravarXML;
  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;
  qryNFE_MCHAVE.Value := copy(DmNFe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.infNFe.Id, 4, 100);
  qryNFE_MXML.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0].XML;
  qryNFE_MPROTOCOLO.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.procNFe.nProt;
  qryNFE_MFLAG.Value := 'N';
  qryNFE_MSITUACAO.Value := '6';
  qryNFE_MHORA_EMISSAO.Value := Now;
  qryNFE_MHORA_SAIDA.Value := Now;
  qryVenda.Post;
  Dados.Conexao.CommitRetaining;
  Close;
end;

procedure TfrmFechaVenda.sInutilizado;
begin
  if not(dados.qryNFCE_M.State in dsEditModes) then
    dados.qryNFCE_M.Edit;
  dados.qryNFCE_MFLAG.Value := 'N';
  dados.qryNFCE_MABERTO.Value := 'N';
  dados.qryNFCE_MSITUACAO.Value := 'D';
  dados.qryNFCE_MDATA_EMISSAO.Value := DATE;
  dados.qryNFCE_MDATA_SAIDA.Value := DATE;
  dados.qryNFCE_MHORA_EMISSAO.Value := now;
  dados.qryNFCE_MHORA_SAIDA.Value := now;
  dados.qryNFCE_MFK_VENDA.Value := qryVendaCODIGO.Value;
  dados.qryNFCE_M.Post;
  dados.Conexao.CommitRetaining;

  FechaVenda('S');

  ApagaFpgZerada;
  ShowMessage('Retorno:' + dmnfe.ACBrNFe.WebServices.Enviar.cStat.ToString +
    ' - ' + dmnfe.ACBrNFe.WebServices.Enviar.xMotivo);
end;

procedure TfrmFechaVenda.sDuplicidade;
begin
  if not(dados.qryNFCE_M.State in dsEditModes) then
    dados.qryNFCE_M.Edit;
  dados.qryNFCE_MFLAG.Value := 'N';
  dados.qryNFCE_MABERTO.Value := 'N';
  dados.qryNFCE_MSITUACAO.Value := 'D';
  dados.qryNFCE_MDATA_EMISSAO.Value := DATE;
  dados.qryNFCE_MDATA_SAIDA.Value := DATE;
  dados.qryNFCE_MHORA_EMISSAO.Value := now;
  dados.qryNFCE_MHORA_SAIDA.Value := now;
  dados.qryNFCE_MFK_VENDA.Value := qryVendaCODIGO.Value;
  dados.qryNFCE_M.Post;
  dados.Conexao.CommitRetaining;

  FechaVenda('S');

  ApagaFpgZerada;

  ShowMessage('Retorno:' + dmnfe.ACBrNFe.WebServices.Enviar.cStat.ToString +
    ' - ' + dmnfe.ACBrNFe.WebServices.Enviar.xMotivo);
end;

function TfrmFechaVenda.SefazDisponivel(out AMotivo: string): Boolean;
begin
  AMotivo := '';
  try
    ACBrNFe1.WebServices.StatusServico.Executar;
    Result := (ACBrNFe1.WebServices.StatusServico.cStat = 107); // Serviço em Operação
    if not Result then
      AMotivo := Format('%d - %s',
        [ACBrNFe1.WebServices.StatusServico.cStat,
         ACBrNFe1.WebServices.StatusServico.xMotivo]);
  except
    on E: Exception do
    begin
      AMotivo := E.Message;
      Result := False;
    end;
  end;
end;

procedure TfrmFechaVenda.sDenegado;
begin
  if not(dados.qryNFCE_M.State in dsEditModes) then
    dados.qryNFCE_M.Edit;
  dados.qryNFCE_MFLAG.Value := 'N';
  dados.qryNFCE_MABERTO.Value := 'N';
  dados.qryNFCE_MSITUACAO.Value := 'X';
  dados.qryNFCE_MDATA_EMISSAO.Value := DATE;
  dados.qryNFCE_MDATA_SAIDA.Value := DATE;
  dados.qryNFCE_MHORA_EMISSAO.Value := now;
  dados.qryNFCE_MHORA_SAIDA.Value := now;
  dados.qryNFCE_MFK_VENDA.Value := qryVendaCODIGO.Value;
  dados.qryNFCE_M.Post;
  dados.Conexao.CommitRetaining;

  FechaVenda('S');

  ApagaFpgZerada;

  ShowMessage('Retorno:' + dmnfe.ACBrNFe.WebServices.Enviar.cStat.ToString +
    ' - ' + dmnfe.ACBrNFe.WebServices.Enviar.xMotivo);
end;

procedure TfrmFechaVenda.sCancelada;
begin

  if not(dados.qryNFCE_M.State in dsEditModes) then
    dados.qryNFCE_M.Edit;
  dados.qryNFCE_MCHAVE.Value :=
    copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100);
  dados.qryNFCE_MPROTOCOLO.Value := dmnfe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.procNFe.nProt;
  dados.qryNFCE_MXML.Value := dmnfe.ACBrNFe.NotasFiscais.Items[0].XML;
  dados.qryNFCE_MFLAG.Value := 'N';
  dados.qryNFCE_MABERTO.Value := 'N';
  dados.qryNFCE_MSITUACAO.Value := 'C';
  dados.qryNFCE_MFK_VENDA.Value := qryVendaCODIGO.Value;
  dados.qryNFCE_M.Post;

  FechaVenda('S');

  ApagaFpgZerada;

  ShowMessage('Retorno:' + dmnfe.ACBrNFe.WebServices.Enviar.cStat.ToString +
    ' - ' + dmnfe.ACBrNFe.WebServices.Enviar.xMotivo);
end;

procedure TfrmFechaVenda.sTransmitidaNFe;
var
  TempPath: string;
begin
  if dados.qryTerminalUSAGAVETA.Value = 'S' then
  begin
    dmnfe.ACBrNFe.DANFE := dmnfe.ACBrNFeDANFeESCPOS1;
    dmnfe.aCBrPosPrinter1.AbrirGaveta;
  end;

  DmNFe.ACBrNFe.NotasFiscais.Items[0].GravarXML;
  DmNFe.ACBrNFe.NotasFiscais.ImprimirPDF;

  if not(qryNFE_M.State in dsEditModes) then
    qryNFE_M.Edit;

  qryNFE_MCHAVE.Value :=
    copy(DmNFe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.Id, 4, 100);

  qryNFE_MXML.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0].XML;

  qryNFE_MPROTOCOLO.Value := DmNFe.ACBrNFe.NotasFiscais.Items[0]
    .NFe.procNFe.nProt;

  qryNFE_MFLAG.Value := 'N';

  //    qryVendaSITUACAO.Value := '2';

  //    if Dados.qryVendasParametros.FieldByName('FORMAEMISSAO').Value <> 0 then
  //      // Nota emitida em contigencia
  //      qryVendaSITUACAO.Value := '7';

  qryNFE_MHORA_EMISSAO.Value := Now;
  qryNFE_MHORA_SAIDA.Value := Now;
  qryNFE_MSITUACAO.Value := '2'; // Transmitida...
  qryNFE_M.Post;

  Dados.Conexao.CommitRetaining;

  if Dados.qryEmpresaENVIAR_EMAIL_NFE.AsString = 'S' then
  begin
    DmNFe.EnviarEmal(qryNFE_MVIRTUAL_EMAIL.AsString, qryNFE_MNUMERO.AsString,
      qryNFE_MXML.AsString, qryNFE_MVIRTUAL_CLIENTE.AsString);
  end;

  Application.ProcessMessages;

  UPdateItens(qryNFE_MCODIGO.Value);

if Dados.qryEmpresa.FieldByName('EXIBE_ESTOQUE_FISCAL').Value = 'S' then
  begin
    dmestoque.AtualizaEstoqueFiscal('NFE', qryNFE_MCODIGO.AsInteger,
      qryNFE_MMOVIMENTO.AsString, Dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value);
  end
  else
    dmestoque.AtualizaEstoqueReal('NFE', qryNFE_MCODIGO.AsInteger,
      qryNFE_MMOVIMENTO.AsString, 0);

  if dados.qryEmpresacfop_personalizado.asstring = 'S' then
  begin
    dados.qryCFOP_Custom.Edit;
    dados.qryCFOP_CustomSEQUENCIA.AsInteger := dados.qryCFOP_CustomSEQUENCIA.AsInteger + 1;
    dados.qryCFOP_Custom.Post;
  end;

  //Salvar para enviar api dominio
  if Dados.QryEmpresaHabilita_dominio.Value = 'S' then begin
    try
      dmnfe.ACBrNFe.NotasFiscais.Items[0].GravarXML(copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100)+'.xml','C:\OBJETIVADSA\SYNC\NotasFiscais');
    except on E: Exception do
      begin
        TempPath := TPath.GetTempPath;
        if DirectoryExists(TempPath) then
          dmnfe.ACBrNFe.NotasFiscais.Items[0].GravarXML(copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100)+'.xml', TempPath);
      end;
    end;
  end;

  ShowMessage('Nota Transmitida com sucesso!!');
end;

procedure TfrmFechaVenda.sTransmitida;
var
  TempPath: string;
begin

  // atualiza status da nfce
  if dmnfe.ACBrNFe.WebServices.Enviar.cStat = 100 then
  begin
    dmnfe.ACBrNFe.NotasFiscais.Items[0].GravarXML('');
    if not(dados.qryNFCE_M.State in dsEditModes) then
      dados.qryNFCE_M.Edit;
    dados.qryNFCE_MCHAVE.Value :=
      copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100);
    dados.qryNFCE_MPROTOCOLO.Value := dmnfe.ACBrNFe.NotasFiscais.Items[0]
      .NFe.procNFe.nProt;
    dados.qryNFCE_MXML.Value := dmnfe.ACBrNFe.NotasFiscais.Items[0].XML;
    dados.qryNFCE_MFLAG.Value := 'N';
    dados.qryNFCE_MABERTO.Value := 'N';
    dados.qryNFCE_MSITUACAO.Value := 'T';
    dados.qryNFCE_MDATA_EMISSAO.Value := DATE;
    dados.qryNFCE_MDATA_SAIDA.Value := DATE;
    dados.qryNFCE_MHORA_EMISSAO.Value := now;
    dados.qryNFCE_MHORA_SAIDA.Value := now;
    dados.qryNFCE_MFK_VENDA.Value := qryVendaCODIGO.Value;
    dados.qryNFCE_M.Post;
    dados.Conexao.CommitRetaining;

    //Salvar para enviar api dominio
    if Dados.QryEmpresaHabilita_dominio.Value = 'S' then begin
      try
        dmnfe.ACBrNFe.NotasFiscais.Items[0].GravarXML(copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100)+'.xml','C:\OBJETIVADSA\SYNC\NotasFiscais');
      except on E: Exception do
        begin
          TempPath := TPath.GetTempPath;
          if DirectoryExists(TempPath) then
            dmnfe.ACBrNFe.NotasFiscais.Items[0].GravarXML(copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100)+'.xml', TempPath);
        end;
      end;
    end;

    if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
    begin
      dmEstoque.AtualizaEstoqueFiscal('NFCE', dados.qryNFCE_MCODIGO.Value, 'S',
      dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value);
    end
    else
      dmestoque.AtualizaEstoqueReal('NFCE', dados.qryNFCE_MCODIGO.AsInteger,'S', 0);

    FechaVenda('S');

    ApagaFpgZerada;

    if dados.qryTerminalUSAGAVETA.Value = 'S' then
    // abre gaveta
    begin
      dmnfe.ACBrNFe.DANFE := dmnfe.ACBrNFeDANFeESCPOS1;
      dmnfe.aCBrPosPrinter1.AbrirGaveta;
    end;

    if dados.qryTerminalIMPRIME.AsString <> 'S' then
    begin
      if dados.qryTerminalTIPOIMPRESSORA.Value = '3' then
        dmnfe.ImpressoraPadraoWindows
      else
        dmnfe.ACBrNFe.NotasFiscais.Imprimir;

      if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
      begin
        if dados.vMudouEstoque then
          ImprimePedido;
      end;

    end
    else
    begin

      if Application.messageBox(Pwidechar('Deseja Imprimir NFC-e?'),
        'Confirmação', mb_Yesno) = mrYes then
      begin
        if dados.qryTerminalTIPOIMPRESSORA.Value = '3' then
        begin
          dmnfe.ImpressoraPadraoWindows;
        end
        else
        begin
          dmnfe.ACBrNFe.NotasFiscais.Imprimir;
        end;
        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          if dados.vMudouEstoque then
            ImprimePedido;
        end;
      end
      else
        Ecolife;
    end;

  end;
end;

procedure TfrmFechaVenda.GravaImprimiu(aCodigo: Integer);
var
  qryUpdate: TFDQuery;
begin
  try

    qryUpdate := TFDQuery.Create(nil);
    qryUpdate.Connection := dados.Conexao;

    qryUpdate.Close;
    qryUpdate.SQL.Clear;
    qryUpdate.SQL.add
      ('update vendas_detalhe set imprimiu=''S'' WHERE CODIGO=:CODIGO ');
    qryUpdate.Params[0].AsInteger := aCodigo;
    qryUpdate.ExecSQL;

  finally
    qryUpdate.Free;
  end;

end;

function TfrmFechaVenda.GravarCFe(const ASerie, ANumero, ASerieSat,
  ANumeroSat: Integer; const AChave, ANumeroProtocolo: String;
  const ADataHoraRecto: TDateTime; const AXML: String): Boolean;
begin

  ProgressBar1.Position := 100;
  Application.ProcessMessages;

  if not(dados.qryNFCE_M.State in dsEditModes) then
    dados.qryNFCE_M.Edit;
  dados.qryNFCE_MPROTOCOLO.Value := ANumeroProtocolo;
  dados.qryNFCE_MXML.Value := AXML;
  dados.qryNFCE_MCHAVE.Value := AChave;
  dados.qryNFCE_MSAT_NUMERO_CFE.Value := ANumeroSat;
  dados.qryNFCE_MSAT_NUMERO_SERIE.AsInteger := ASerieSat;
  dados.qryNFCE_MFLAG.Value := 'N';
  dados.qryNFCE_MABERTO.Value := 'N';
  dados.qryNFCE_MSITUACAO.Value := 'T';
  dados.qryNFCE_MDATA_EMISSAO.Value := ADataHoraRecto;
  dados.qryNFCE_MDATA_SAIDA.Value := ADataHoraRecto;
  dados.qryNFCE_MHORA_EMISSAO.Value := ADataHoraRecto;
  dados.qryNFCE_MHORA_SAIDA.Value := ADataHoraRecto;
  dados.qryNFCE_MFK_VENDA.Value := qryVendaCODIGO.Value;
  dados.qryNFCE_M.Post;
  dados.Conexao.CommitRetaining;

  FechaVenda('S');

  ApagaFpgZerada;

end;

function TfrmFechaVenda.ChecaLancamento: Boolean;
begin

  Result := true;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add
    ('select vfpg.*, fpg.geracr as tipo_fpg, fpg.descricao from vendas_fpg  vfpg');
  dados.qryConsulta.SQL.add
    ('left join forma_pagamento fpg on fpg.codigo=vfpg.id_forma');
  dados.qryConsulta.SQL.add('where');
  dados.qryConsulta.SQL.add('vfpg.vendas_master=:CODIGO and vfpg.valor>0');
  dados.qryConsulta.SQL.add('order by vfpg.tipo');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  dados.qryConsulta.First;

  while not dados.qryConsulta.Eof do
  begin

    // caixa
    if (dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'X') OR
      (dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'D') then
    begin
      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'select SUM(ENTRADA) ENTRADA FROM CAIXA WHERE FKVENDA=:VD AND FPG=:FPG';
      dados.qryExecute.Params[0].Value := qryVendaCODIGO.Value;
      dados.qryExecute.Params[1].Value := dados.qryConsulta.FieldByName
        ('id_forma').AsInteger;
      dados.qryExecute.Open;
      if dados.qryExecute.IsEmpty then
      begin
        Result := false;
        raise Exception.Create('Não foi gerado ' + dados.qryConsulta.FieldByName
          ('descricao').AsString + ' [CAIXA]');
        exit;
      end;
    end;

    // contas a receber

    if dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'R' then
    begin
      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'select fk_venda FROM CRECEBER WHERE FK_VENDA=:VD AND FPG_VENDA=:PFG';
      dados.qryExecute.Params[0].Value := qryVendaCODIGO.Value;
      dados.qryExecute.Params[1].Value := dados.qryConsulta.FieldByName
        ('ID_FORMA').AsInteger;
      dados.qryExecute.Open;

      // Gerar parcela do cartao credito e debito
      { if dados.qryExecute.IsEmpty then
        begin

        if (dados.qryConsulta.FieldByName('tipo').AsString = 'C') or
        (dados.qryConsulta.FieldByName('tipo').AsString = 'E') then
        begin
        if not(dados.qryEmpresaLANCAR_CARTAO_CR.Value = 'S') then
        begin

        Result := False;
        raise Exception.Create('Não foi gerado ' +
        dados.qryConsulta.FieldByName('descricao').AsString +
        ' [CONTAS RECEBER]');
        end;
        end
        else
        begin
        Result := False;
        raise Exception.Create('Não foi gerado ' +
        dados.qryConsulta.FieldByName('descricao').AsString +
        ' [CONTAS RECEBER]');
        end;

        exit;
        end; }
    end;

    // Notinha
    if dados.qryConsulta.FieldByName('tipo_fpg').AsString = 'C' then
    begin
      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'select fkvenda FROM PESSOA_CONTA WHERE FKVENDA=:VD';
      dados.qryExecute.Params[0].Value := qryVendaCODIGO.Value;
      dados.qryExecute.Open;

      if dados.qryExecute.IsEmpty then
      begin
        Result := false;
        raise Exception.Create('Não foi gerado ' + dados.qryConsulta.FieldByName
          ('descricao').AsString + ' [FICHA CLIENTE]');
        exit;
      end;
    end;

    dados.qryConsulta.Next;
  end;

end;

function TfrmFechaVenda.ChecaNotinhas: Boolean;
var
  totaldebito: Real;
  Data: TDate;
  VlCompra: Real;
  vTotal: Real;
begin

  Autorizador := qryVendaVIRTUAL_VENDEDOR.AsString;
  Result := true;
  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add(' select CAST(COALESCE(SUM(fpg.valor), 0) AS DOUBLE PRECISION) from vendas_fpg  fpg ');
  dados.qryConsulta.SQL.add(' where');
  dados.qryConsulta.SQL.add(' fpg.vendas_master=:CODIGO and ');
  dados.qryConsulta.SQL.add(' fpg.tipo=''N'' and valor>0');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  if (dados.qryConsulta.Fields[0].AsFloat > 0) then
  begin

    if dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger = qryVendaID_CLIENTE.AsInteger
    then
    begin
      raise Exception.Create('Selecione o CLIENTE!');
      Result := false;
    end;
  end;

  if (dados.qryConsulta.Fields[0].AsFloat > 0) then
  begin
    if dados.qryEmpresaPRAZO_MAXIMO.IsNull then
    begin
      ShowMessage
        ('Atenção! Vá em cadastro de empresa, configurações e informe o Prazo Máximo da Nota!');
      Result := false;
      exit;
    end;

    dados.qryExecute.Close;
    dados.qryExecute.SQL.Text :=
      ' select sum(entrada - saida) from pessoa_conta ' + ' where ' +
      'fkpessoa=:id';
    dados.qryExecute.Params[0].Value := qryVendaID_CLIENTE.Value;
    dados.qryExecute.Open;
    totaldebito := 0;
    if dados.qryEmpresaPRAZO_MAXIMO.Value > 0 then
    begin
      if dados.qryExecute.Fields[0].AsFloat < 0 then
        totaldebito := -1 * dados.qryExecute.Fields[0].AsFloat;
      if totaldebito > 0 then
      begin
        dados.qryExecute.Close;
        dados.qryExecute.SQL.Text := ' select sum(entrada)from pessoa_conta ' +
          ' where entrada>0 and ' + 'fkpessoa=:id and data_emissao>:data';
        dados.qryExecute.Params[0].Value := qryVendaID_CLIENTE.Value;
        Data := DATE - dados.qryEmpresaPRAZO_MAXIMO.AsInteger;
        dados.qryExecute.Params[1].AsDate := Data;
        dados.qryExecute.Open;
        if dados.qryExecute.Fields[0].AsFloat = 0 then
        begin
          ShowMessage('ATENÇÃO! EXISTEM DÉBITOS A MAIS DE ' +
            dados.qryEmpresaPRAZO_MAXIMO.AsString + ' DIAS' + ''#13'' +
            'EM NOME DESTE CLIENTE.' + ''#13'' + 'TOTAL DO DÉBITO ....:' +
            FormatFloat(',0.00', totaldebito));
          dados.vAutorizar := true;
          if not dados.eSupervisor then
          begin
            try
              frmSupervisor := TFrmSupervisor.Create(Application);
              dados.vAutorizar := false;
              frmSupervisor.ShowModal;
            finally
              Autorizador := frmSupervisor.qrySupervisorLOGIN.AsString;
              FreeAndNil(frmSupervisor);
            end;
          end
          else
          begin
            if Application.messageBox('Deseja continuar a venda?',
              'Confirmação', mb_Yesno) <> mrYes then
            begin
              Result := false;
              exit;
            end;
          end;
        end;

        if dados.vAutorizar then
        begin
          GravarLog(dados.Numerador('LOG_MASTER', 'CODIGO', 'N', '', ''), now,
            FormatDateTime('hh:mm:ss', now), 1, 'FUNÇÃO PDV ',
            'LIBERAÇÃO DE VENDA A PRAZO', 1,
            '[ Valor : ' + FloatToStr(qryVendaTOTAL.AsFloat) +
            ' Autorizado por : ' + Autorizador + ' ]',
            'VENDA: ' + IntToStr(qryVendaCODIGO.Value));
        end;

        if not dados.vAutorizar then
        begin
          Result := false;
          exit;
        end;
      end;
    end;
  end;
end;

function TfrmFechaVenda.ChecaValorCashback: Boolean;
var
  qryTotal: TFDQuery;
  saldo_cashback: currency;
begin
  { TODO -oFecha Venda -cFecha Venda : 10-07-2021 Valor do CashBack Insuficiente }
  try
    Result := true;
    qryTotal := TFDQuery.Create(nil);
    qryTotal.Connection := dados.Conexao;

    qryTotal.Close;
    qryTotal.SQL.Text :=
      'select coalesce(sum(valor),0) as valor from vendas_fpg where vendas_master=:CODIGO and tipo=''R'' and funcao = ''C''';
    qryTotal.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
    qryTotal.Open;

    saldo_cashback := StrToFloat(edtCashback.Caption);

    if qryTotal.FieldByName('valor').AsFloat > saldo_cashback then
      Result := false

  finally
    qryTotal.Free;
  end;
end;

function TfrmFechaVenda.ChecaValorTroca: Boolean;
var
  qryTotal: TFDQuery;
  saldo_troca: currency;
begin
  { TODO -oFecha Venda -cFecha Venda : 10-07-2021 Valor do CashBack Insuficiente }
  try
    Result := true;
    qryTotal := TFDQuery.Create(nil);
    qryTotal.Connection := dados.Conexao;

    qryTotal.Close;
    qryTotal.SQL.Text :=
      'select coalesce(sum(valor),0) as valor from vendas_fpg where vendas_master=:CODIGO and tipo=''R'' and funcao = ''T''';
    qryTotal.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
    qryTotal.Open;

    saldo_troca := StrToFloat(edtCashback.Caption);

    if qryTotal.FieldByName('valor').AsFloat > saldo_troca then
      Result := false

  finally
    qryTotal.Free;
  end;

end;

function TfrmFechaVenda.CodigoFPG_Credito(aTipo: string): Integer;
var
  aqryFPG: TFDQuery;
begin
  Result := 0;

  aqryFPG := TFDQuery.Create(nil);
  try
    aqryFPG.Connection := dados.Conexao;

    if dados.qryEmpresa.FieldByName('CASHBACK').AsString = 'S' then
    begin
      aqryFPG.Close;
      aqryFPG.SQL.Clear;
      aqryFPG.SQL.Text :=
        'select coalesce(codigo,0) from FORMA_PAGAMENTO where tipo=''R''';
      aqryFPG.Open;

      Result := aqryFPG.Fields[0].AsInteger;
    end;

  finally
    aqryFPG.Free;
  end;

end;

function TfrmFechaVenda.CreditoCliente(aCodigo: Integer): currency;
var
  qryCredito: TFDQuery;
begin
  { TODO : 21-06-2021 - CashBack }
  try
    Result := 0;

    qryCredito := TFDQuery.Create(nil);
    qryCredito.Connection := dados.Conexao;

    qryCredito.Close;
    qryCredito.SQL.Clear;
    qryCredito.SQL.Text :=
      'select COALESCE(CASHBACK,0) as cashback, saldo_devolucao from PESSOA WHERE CODIGO=:CODIGO';
    qryCredito.Params[0].AsInteger := aCodigo;
    qryCredito.Open;

    Result := qryCredito.FieldByName('cashback').AsFloat;
    edtCashback.Caption := FloatToStr(qryCredito.FieldByName('cashback').AsFloat);
  finally
    qryCredito.Free;
  end;

end;

function TfrmFechaVenda.CreditoDevolucao(aCodigo: Integer): currency;
var
  qryCredito: TFDQuery;
begin
  { TODO : 21-06-2021 - CashBack }
  try
    Result := 0;

    qryCredito := TFDQuery.Create(nil);
    qryCredito.Connection := dados.Conexao;

    qryCredito.Close;
    qryCredito.SQL.Clear;
    qryCredito.SQL.Text :=
      'select COALESCE(saldo_devolucao,0) as saldo_devolucao from PESSOA WHERE CODIGO=:CODIGO';
    qryCredito.Params[0].AsInteger := aCodigo;
    qryCredito.Open;

    Result := qryCredito.FieldByName('saldo_devolucao').AsFloat;
    edSaldoDevolucao.Caption := FloatToStr(qryCredito.FieldByName('saldo_devolucao').AsFloat);
  finally
    qryCredito.Free;
  end;
end;

function TfrmFechaVenda.ChecaFaturas: Boolean;
begin
  Autorizador := qryVendaVIRTUAL_VENDEDOR.AsString;
  Result := true;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add(' select CAST(COALESCE(SUM(fpg.valor), 0) AS DOUBLE PRECISION) from vendas_fpg  fpg ');
  dados.qryConsulta.SQL.add(' where');
  dados.qryConsulta.SQL.add(' fpg.vendas_master=:CODIGO and ');
  dados.qryConsulta.SQL.add(' fpg.tipo in (''Q'',''F'') and valor>0');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  if (dados.qryConsulta.Fields[0].AsFloat > 0) then
  begin

    if dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger = qryVendaID_CLIENTE.AsInteger
    then
    begin
      raise Exception.Create('Selecione o CLIENTE!');
      Result := false;
    end;

    dados.qryExecute.Close;
    dados.qryExecute.SQL.Text :=
      ' select CAST(COALESCE(SUM(VL_RESTANTE), 0) AS DOUBLE PRECISION) from CRECEBER ' +
      ' where FKCLIENTE=:id  and dtvencimento<current_date and situacao<>''T''';
    dados.qryExecute.Params[0].Value := qryVendaID_CLIENTE.Value;
    dados.qryExecute.Open;
    if dados.qryExecute.Fields[0].AsFloat > 0 then
    begin
      ShowMessage('ATENÇÃO! Existem parcelas em atraso!');
      dados.vAutorizar := true;
      if not dados.eSupervisor then
      begin
        try
          frmSupervisor := TFrmSupervisor.Create(Application);
          dados.vAutorizar := false;
          frmSupervisor.ShowModal;
        finally
          Autorizador := frmSupervisor.qrySupervisorLOGIN.AsString;
          frmSupervisor.Release;
        end;
      end
      else
      begin
        if Application.messageBox('Deseja continuar a venda?', 'Confirmação',
          mb_Yesno) <> mrYes then
        begin
          Result := false;
        end;
      end;
      if not dados.vAutorizar then
      begin
        Result := false;
      end;

      if dados.vAutorizar then
      begin
        GravarLog(dados.Numerador('LOG_MASTER', 'CODIGO', 'N', '', ''), now,
          FormatDateTime('hh:mm:ss', now), 1, 'FUNÇÃO PDV ',
          'LIBERAÇÃO DE VENDA A PRAZO', 1,
          '[ Valor : ' + FloatToStr(qryVendaTOTAL.AsFloat) +
          ' Autorizado por : ' + Autorizador + ' ]',
          'VENDA: ' + IntToStr(qryVendaCODIGO.Value));
      end;
    end;
  end;
end;

function TfrmFechaVenda.ChecaLimite: Boolean;
var
  VlCompra: Real;
  totaldebito: Real;
  vTotal: Real;
  vLimite: Real;
begin
  Autorizador := qryVendaVIRTUAL_VENDEDOR.AsString;
  Result := true;

  if (qryVendaID_CLIENTE.AsInteger = dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').Value) then
    exit;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Text := ' select limite from pessoa ' + ' where ' +
    'codigo=:id';
  dados.qryConsulta.Params[0].Value := qryVendaID_CLIENTE.Value;
  dados.qryConsulta.Open;

  vLimite := dados.qryConsulta.FieldByName('LIMITE').AsFloat;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add(' select CAST(COALESCE(SUM(fpg.valor), 0) AS DOUBLE PRECISION) from vendas_fpg  fpg ');
  dados.qryConsulta.SQL.add(' where');
  dados.qryConsulta.SQL.add(' fpg.vendas_master=:CODIGO and ');
  dados.qryConsulta.SQL.add
    (' fpg.tipo in (''X'',''C'',''E'',''D'') and valor>0');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  if dados.qryConsulta.Fields[0].AsFloat > vLimite then
    exit;

  if dados.qryEmpresaCHECA_LIMITE.Value = 'S' then
  begin
    // inicio de checagem de limite

    dados.qryConsulta.Close;
    dados.qryConsulta.SQL.Clear;
    dados.qryConsulta.SQL.add(' select SUM(fpg.valor) from vendas_fpg  fpg ');
    dados.qryConsulta.SQL.add(' where');
    dados.qryConsulta.SQL.add(' fpg.vendas_master=:CODIGO and ');
    dados.qryConsulta.SQL.add(' fpg.tipo in (''Q'',''F'',''N'') and valor>0');
    dados.qryConsulta.Params[0].Value := qryVendaCODIGO.Value;
    dados.qryConsulta.Open;

    VlCompra := dados.qryConsulta.Fields[0].AsFloat;

    dados.qryExecute.Close;
    dados.qryExecute.SQL.Clear;
    dados.qryExecute.SQL.add(' select sum(total) as total from(');
    dados.qryExecute.SQL.add(' select sum(cr.VL_RESTANTE) total');
    dados.qryExecute.SQL.add(' from CRECEBER cr');
    dados.qryExecute.SQL.add(' where ');
    dados.qryExecute.SQL.add(' cr.FKCLIENTE=:id');
    dados.qryExecute.SQL.add(' union all');
    dados.qryExecute.SQL.add(' select sum(pc.entrada-pc.saida) total');
    dados.qryExecute.SQL.add(' from pessoa_conta pc');
    dados.qryExecute.SQL.add(' where');
    dados.qryExecute.SQL.add(' pc.fkpessoa=:id)');
    dados.qryExecute.Params[0].Value := qryVendaID_CLIENTE.Value;
    dados.qryExecute.Open;
    totaldebito := 0;

    if dados.qryExecute.Fields[0].AsFloat > 0 then
      totaldebito := dados.qryExecute.Fields[0].AsFloat;
    dados.qryExecute.Close;
    dados.qryExecute.SQL.Text := ' select limite from pessoa ' + ' where ' +
      'codigo=:id';
    dados.qryExecute.Params[0].Value := qryVendaID_CLIENTE.Value;
    dados.qryExecute.Open;
    vTotal := VlCompra + totaldebito;
    if dados.qryExecute.Fields[0].AsFloat < vTotal then
    begin
      ShowMessage
        ('ATENÇÃO! VENDA À PRAZO ACIMA DO LIMITE PERMITIDO P/ O CLIENTE' +
        ''#13'' + 'LIMITE DO CLIENTE....:' + FormatFloat(',0.00',
        dados.qryExecute.Fields[0].AsFloat) + ''#13'' + 'TOTAL DE DÉBITOS ....:'
        + FormatFloat(',0.00', totaldebito) + ''#13'' + 'TOTAL DA VENDA ......:'
        + FormatFloat(',0.00', VlCompra) + ''#13'' + 'TOTAL................:' +
        FormatFloat(',0.00', vTotal));
      dados.vAutorizar := true;

      if not dados.eSupervisor then
      begin
        try
          frmSupervisor := TFrmSupervisor.Create(Application);
          dados.vAutorizar := false;
          frmSupervisor.ShowModal;
        finally

          Autorizador := frmSupervisor.qrySupervisorLOGIN.AsString;
          frmSupervisor.Release;
        end;
      end
      else
      begin
        if Application.messageBox('DESEJA PROSSEGUIR COM A VENDA?',
          'Confirmação', mb_Yesno) <> mrYes then
          Result := false;

      end;

      if not dados.vAutorizar then
      begin
        Result := false;
      end;

    end;
  end;

  // fim de checagem de limite
end;

function TfrmFechaVenda.ValidaCPF_CNPJ: Boolean;
begin
  // Valida CPF/CNPF CPF NA NOTA
  Result := true;
  if Trim(TiraPontos(qryVendaCPF_NOTA.AsString)) <> '' then
  begin

    if (length(TiraPontos(qryVendaCPF_NOTA.Value)) <> 11) and
      (length(TiraPontos(qryVendaCPF_NOTA.Value)) <> 14) then
    begin
      Result := false;
      raise Exception.Create('Tamanho do CPF/CNPJ Inválido!');
    end;

    if length(TiraPontos(qryVendaCPF_NOTA.Value)) = 11 then
    begin
      if dados.qryEmpresaTIPO.Value = 'FÍSICA' then
      begin
        ACBrValidador1.TipoDocto := docCPF;
        ACBrValidador1.Documento := TiraPontos(qryVendaCPF_NOTA.Value);
        if not ACBrValidador1.Validar then
        begin
          DBEdit5.SetFocus;
          Result := false;
          raise Exception.Create(ACBrValidador1.MsgErro);
        end;
      end;

      if length(TiraPontos(qryVendaCPF_NOTA.Value)) = 14 then
      begin
        if dados.qryEmpresaTIPO.Value = 'JURÍDICA' then
        begin
          ACBrValidador1.TipoDocto := docCNPJ;
          ACBrValidador1.Documento := TiraPontos(qryVendaCPF_NOTA.Value);
          if not ACBrValidador1.Validar then
          begin
            Result := false;
            DBEdit5.SetFocus;
            raise Exception.Create(ACBrValidador1.MsgErro);
          end;
        end;
      end;
    end;

    if (length(TiraPontos(qryVendaCPF_NOTA.Value)) <> 11) and
      (length(TiraPontos(qryVendaCPF_NOTA.Value)) <> 14) then
    begin
      if qryVendaTOTAL.Value > 10000 then
      begin
        DBEdit5.SetFocus;
        Result := false;
        raise Exception.Create('Informe o CPF/CNPJ!');
      end;
    end;
  end;

end;

procedure TfrmFechaVenda.LancaTroca;
begin
  dados.qryExecute.Close;
  dados.qryExecute.SQL.Clear;
  dados.qryExecute.SQL.add
    ('select coalesce(sum(valor),0) as TOTAL from vendas_fpg  vfpg');
  dados.qryExecute.SQL.add
    ('left join forma_pagamento fpg on fpg.codigo=vfpg.id_forma');
  dados.qryExecute.SQL.add('where');
  dados.qryExecute.SQL.add('vfpg.vendas_master=:CODIGO and fpg.geracr=''T''');
  dados.qryExecute.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryExecute.Open;

  if not(qryVenda.State in dsEditModes) then
    qryVenda.Edit;
  qryVendaTOTAL_TROCA.Value := dados.qryExecute.Fields[0].AsFloat;
  qryVenda.Post;
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.LancaChequesCR;
begin
  try
    qryFPG.Locate('codigo', dados.qryConsulta.FieldByName('ID_FORMA')
      .AsInteger, []);

    frmCRParcela := tfrmCRParcela.Create(Application);
    frmCRParcela.edtTotal.Text := FormatFloat('0.00',
      dados.qryConsulta.FieldByName('valor').Value);
    frmCRParcela.vValor := dados.qryConsulta.FieldByName('valor').Value;
    frmCRParcela.idForma := dados.qryConsulta.FieldByName('id_forma').AsInteger;
    frmCRParcela.idVenda := qryVendaCODIGO.Value;
    frmCRParcela.idCliente := qryVendaID_CLIENTE.Value;
    frmCRParcela.idVendedor := qryVendaFK_VENDEDOR.Value;
    frmCRParcela.edtParcela.Text := qryFPGPARCELAS.AsString;
    frmCRParcela.edtIntervalo.Text := qryFPGINTERVALO.AsString;
    frmCRParcela.eOpcao := 'Q';
    dados.vChamaImpressao := false;
    frmCRParcela.ShowModal;
  finally
    frmCRParcela.Release;
  end;
end;

procedure TfrmFechaVenda.LancaDepositoConta;
begin
  try
    FrmContaDeposito := tFrmContaDeposito.Create(Application);
    dados.vChamaImpressao := false;
    FrmContaDeposito.idCodigo := qryVendaCODIGO.Value;
    FrmContaDeposito.idForma := dados.qryConsulta.FieldByName('id_forma')
      .AsInteger;
    FrmContaDeposito.vValor := qryVendaTOTAL.AsFloat;
    FrmContaDeposito.ShowModal;
  finally
    FrmContaDeposito.Release;
  end;
end;

procedure TfrmFechaVenda.LancaContasReceber(idForma: Integer; Tipo: String);
begin

  BuscaOS(0);
  try

    qryFPG.Locate('codigo', idForma, []);

    frmCRParcela := tfrmCRParcela.Create(Application);
    if dados.qryEmpresaLOJA_ROUPA.Value = 'S' then
      if not qryBuscaOSDATA_TERMINO.IsNull then
        frmCRParcela.data_vencimento := qryBuscaOSDATA_TERMINO.Value;

    frmCRParcela.edtTotal.Text := FormatFloat('0.00',
      dados.qryConsulta.FieldByName('valor').AsFloat);

    frmCRParcela.eOpcao := Tipo;
    frmCRParcela.idForma := idForma;
    frmCRParcela.vValor := dados.qryConsulta.FieldByName('valor').AsFloat;
    frmCRParcela.idVenda := qryVendaCODIGO.Value;
    frmCRParcela.idCliente := qryVendaID_CLIENTE.Value;
    frmCRParcela.idVendedor := qryVendaFK_VENDEDOR.Value;
    frmCRParcela.idAdministradora := FIdBandeira;

    if (Tipo = 'C') or (Tipo = 'E') then
    begin
      if not qryFPGFK_PESSOA.IsNull then
      begin
        frmCRParcela.idCliente := qryFPGFK_PESSOA.AsInteger;
      end;
    end;

    frmCRParcela.edtParcela.Text := qryFPGPARCELAS.AsString;
    frmCRParcela.edtIntervalo.Text := qryFPGINTERVALO.AsString;

    dados.vChamaImpressao := false;
    frmCRParcela.ShowModal;
  finally
    frmCRParcela.Release;
  end;
end;

procedure TfrmFechaVenda.LancaCartaoCreditoParcelas;
begin
  qryFPG.Locate('codigo', dados.qryConsulta.FieldByName('ID_FORMA')
    .AsInteger, []);
  try
    frmCartaoParcela := tfrmCartaoParcela.Create(Application);
    frmCartaoParcela.Caption := 'Cartão de Crédito: ' + qryFPGDESCRICAO.Value;
    // cartao de debito
    frmCartaoParcela.edtTotal.Text :=
      FormatFloat('0.00', dados.qryConsulta.FieldByName('valor').AsFloat);
    frmCartaoParcela.vValor := dados.qryConsulta.FieldByName('valor').AsFloat;
    frmCartaoParcela.idVenda := qryVendaCODIGO.Value;
    frmCartaoParcela.idFpg := qryFPGCODIGO.Value;
    frmCartaoParcela.idCliente := qryVendaID_CLIENTE.Value;
    frmCartaoParcela.idConta := qryFPGFKCONTADESTINO.Value;
    frmCartaoParcela.edtParcela.Text := qryFPGPARCELAS.AsString;
    frmCartaoParcela.edtIntervalo.Text := qryFPGINTERVALO.AsString;
    dados.vChamaImpressao := false;
    frmCartaoParcela.ShowModal;
  finally
    frmCartaoParcela.Release;
  end;
end;

procedure TfrmFechaVenda.LancaCartaCreditoCaixa;
var
  i, Parcelas, Intervalo: Integer;
  ValorTaxa, valorDif, ValorParcela, SomaTaxa, SomaParcela, TTaxa,
    TVenda: Extended;
begin

  ValorTaxa := 0;

  qryFPG.Locate('codigo', dados.qryConsulta.FieldByName('ID_FORMA')
    .AsInteger, []);

  try
    Parcelas := qryFPGPARCELAS.AsInteger;
    if Parcelas = 0 then
      Parcelas := 1;
  except
    Parcelas := 1;
  end;

  try
    Intervalo := qryFPGINTERVALO.Value;
  except
    Intervalo := 0;
  end;

  SomaTaxa := 0;
  SomaParcela := 0;

  TTaxa := (qryFPGTAXA.AsFloat * dados.qryConsulta.FieldByName('VALOR')
    .AsFloat) / 100;
  TVenda := dados.qryConsulta.FieldByName('valor').AsFloat;

  ValorTaxa := SimpleRoundTo((TTaxa / Parcelas), -2);
  ValorParcela := SimpleRoundTo((TVenda / Parcelas), -2);

  dados.qryCaixa.Close;
  dados.qryCaixa.Params[0].Value := -1;
  dados.qryCaixa.Open;

  for i := 1 to Parcelas do
  begin

    // cartao de credito
    dados.qryCaixa.Insert;
    dados.qryCaixaEMISSAO.Value := DATE;
    dados.qryCaixaEMPRESA.Value := dados.qryEmpresaCODIGO.Value;
    dados.qryCaixaEMISSAO.Value := DATE + (Intervalo * i);
    dados.qryCaixaDOC.Value := qryVendaCODIGO.AsString;
    dados.qryCaixaTIPO_MOVIMENTO.Value := 'CC';
    dados.qryCaixaHISTORICO.Value := 'VENDA Nº' + qryVendaCODIGO.AsString +
      ' - ' + qryFPGDESCRICAO.Value;
    dados.qryCaixaENTRADA.Value := ValorParcela;
    dados.qryCaixaSAIDA.Value := 0;
    dados.qryCaixaHORA_EMISSAO.Value := time;
    dados.qryCaixaID_USUARIO.Value := dados.idUsuario;
    dados.qryCaixaFKPLANO.Value := dados.qryEmpresaID_PLANO_VENDA.Value;
    if dados.qryCaixaFKCONTA.Value > 0 then
      dados.qryCaixaFKCONTA.Value := qryFPGFKCONTADESTINO.Value
    else
      dados.qryCaixaFKCONTA.Value := dados.qryEmpresaID_CAIXA_GERAL.Value;
    dados.qryCaixaFK_CARTAO.Value := qryFPGCODIGO.Value;
    dados.qryCaixaFPG.Value := qryFPGCODIGO.Value;
    dados.qryCaixaECARTAO.Value := 'C';
    dados.qryCaixaFKVENDA.Value := qryVendaCODIGO.Value;
    dados.qryCaixaTRANSFERENCIA.Value := 0;
    dados.qryCaixaCODIGO.Value := dados.Numerador('CAIXA', 'CODIGO',
      'N', '', '');
    dados.qryCaixa.Post;

    SomaParcela := SomaParcela + dados.qryCaixaENTRADA.AsFloat;

    dados.Conexao.CommitRetaining;

    if i = Parcelas then
    begin
      valorDif := TVenda - SomaParcela;
      if valorDif <> 0 then
      begin
        dados.qryCaixa.Edit;
        dados.qryCaixaENTRADA.AsFloat := dados.qryCaixaENTRADA.AsFloat
          - valorDif;
        dados.qryCaixa.Post;
        dados.Conexao.CommitRetaining;
      end;
    end;

    if ValorTaxa > 0 then
    begin
      dados.qryCaixa.Insert;
      dados.qryCaixaCODIGO.Value := dados.Numerador('CAIXA', 'CODIGO',
        'N', '', '');
      dados.qryCaixaEMISSAO.Value := DATE;
      dados.qryCaixaEMPRESA.Value := dados.qryEmpresaCODIGO.Value;
      dados.qryCaixaEMISSAO.Value := DATE + (Intervalo * i);
      dados.qryCaixaDOC.Value := qryVendaCODIGO.AsString;
      dados.qryCaixaHISTORICO.Value := 'VENDA Nº' + qryVendaCODIGO.AsString +
        ' - TAXA CARTÃO';
      dados.qryCaixaENTRADA.Value := 0;
      dados.qryCaixaSAIDA.AsFloat := ValorTaxa;
      dados.qryCaixaHORA_EMISSAO.Value := time;
      dados.qryCaixaTIPO_MOVIMENTO.Value := 'TC';
      dados.qryCaixaID_USUARIO.Value := dados.idUsuario;
      dados.qryCaixaFKPLANO.Value := dados.qryEmpresaID_PLANO_TAXA_CARTAO.Value;
      if dados.qryCaixaFKCONTA.Value > 0 then
        dados.qryCaixaFKCONTA.Value := qryFPGFKCONTADESTINO.Value
      else
        dados.qryCaixaFKCONTA.Value := dados.qryEmpresaID_CAIXA_GERAL.Value;
      dados.qryCaixaECARTAO.Value := 'C';
      dados.qryCaixaFPG.Value := qryFPGCODIGO.Value;
      dados.qryCaixaFKVENDA.Value := qryVendaCODIGO.Value;
      dados.qryCaixaTRANSFERENCIA.Value := 0;
      dados.qryCaixa.Post;
      SomaTaxa := SomaTaxa + dados.qryCaixaSAIDA.AsFloat;

      if i = Parcelas then
      begin
        valorDif := TTaxa - SomaTaxa;
        if valorDif <> 0 then
        begin
          dados.qryCaixa.Edit;
          dados.qryCaixaSAIDA.AsFloat := dados.qryCaixaSAIDA.AsFloat - valorDif;
          dados.qryCaixa.Post;
          dados.Conexao.CommitRetaining;
        end;
      end;
      dados.Conexao.CommitRetaining;
    end;

  end;

end;

procedure TfrmFechaVenda.LancaNotinha;
begin
  dados.qryCC.Close;
  dados.qryCC.SQL.Text := ' select * from pessoa_conta' + ' where' +
    ' fkempresa=:empresa' + ' /*where*/';
  dados.qryCC.Open;
  dados.qryCC.Insert;
  dados.qryCCCODIGO.Value := dados.Numerador('PESSOA_CONTA', 'CODIGO',
    'N', '', '');
  dados.qryCCDATA_EMISSAO.Value := DATE;
  dados.qryCCDATA_VENCIMENTO.Value := DATE;
  dados.qryCCDocumento.Value := qryVendaCODIGO.AsString;
  dados.qryCCHISTORICO.Value := 'REF.A VENDA Nº' + qryVendaCODIGO.AsString;
  dados.qryCCENTRADA.Value := 0;
  dados.qryCCSAIDA.Value := dados.qryConsulta.FieldByName('VALOR').AsFloat;
  dados.qryCCFKVENDA.Value := qryVendaCODIGO.Value;
  dados.qryCCFKPESSOA.Value := qryVendaID_CLIENTE.Value;
  dados.qryCCFKEMPRESA.Value := dados.qryEmpresaCODIGO.Value;
  dados.qryCCBLOQUEADO.Value := 'S';
  dados.qryCC.Post;
  dados.Conexao.CommitRetaining;
end;


procedure TfrmFechaVenda.LancaCartaoDebitoCaixa;
var
  i, Parcelas, Intervalo: Integer;
  ValorTaxa, valorDif, ValorParcela, SomaTaxa, SomaParcela, TTaxa,
    TVenda: Extended;
begin

  qryFPG.Locate('codigo', dados.qryConsulta.FieldByName('ID_FORMA')
    .AsInteger, []);

  try
    Parcelas := qryFPGPARCELAS.AsInteger;
    if Parcelas = 0 then
      Parcelas := 1;
  except
    Parcelas := 1;
  end;

  try
    Intervalo := qryFPGINTERVALO.Value;
  except
    Intervalo := 0;
  end;

  SomaTaxa := 0;
  SomaParcela := 0;

  TTaxa := (qryFPGTAXA.AsFloat * dados.qryConsulta.FieldByName('VALOR')
    .AsFloat) / 100;
  TVenda := dados.qryConsulta.FieldByName('valor').AsFloat;

  ValorTaxa := SimpleRoundTo((TTaxa / Parcelas), -2);
  ValorParcela := SimpleRoundTo((TVenda / Parcelas), -2);


  // cartao de debito

  dados.qryCaixa.Close;
  dados.qryCaixa.Params[0].Value := -1;
  dados.qryCaixa.Open;

  for i := 1 to Parcelas do
  begin

    dados.qryCaixa.Insert;
    dados.qryCaixaCODIGO.Value := dados.Numerador('CAIXA', 'CODIGO',
      'N', '', '');
    dados.qryCaixaEMISSAO.Value := DATE;
    dados.qryCaixaEMPRESA.Value := dados.qryEmpresaCODIGO.Value;
    dados.qryCaixaEMISSAO.Value := DATE + qryFPGDIAS.AsInteger;
    dados.qryCaixaDOC.Value := qryVendaCODIGO.AsString;
    dados.qryCaixaHISTORICO.Value := 'VENDA Nº' + qryVendaCODIGO.AsString +
      ' - CARTÃO DE DÉBITO';
    dados.qryCaixaENTRADA.AsFloat := ValorParcela;
    dados.qryCaixaSAIDA.Value := 0;
    dados.qryCaixaTIPO_MOVIMENTO.Value := 'CD';
    dados.qryCaixaHORA_EMISSAO.Value := time;
    dados.qryCaixaID_USUARIO.Value := dados.idUsuario;
    dados.qryCaixaFKPLANO.Value := dados.qryEmpresaID_PLANO_VENDA.Value;
    dados.qryCaixaFKCONTA.Value := qryFPGFKCONTADESTINO.Value;
    dados.qryCaixaECARTAO.Value := 'D';
    dados.qryCaixaFKVENDA.Value := qryVendaCODIGO.Value;
    dados.qryCaixaTRANSFERENCIA.Value := 0;
    dados.qryCaixaFPG.Value := qryFPGCODIGO.Value;
    dados.qryCaixaID_ADMINISTRADORA.Value := FIdBandeira;
    dados.qryCaixa.Post;
    dados.Conexao.CommitRetaining;
    SomaParcela := SomaParcela + dados.qryCaixaENTRADA.AsFloat;

    if i = Parcelas then
    begin
      valorDif := TVenda - SomaParcela;
      if valorDif <> 0 then
      begin
        dados.qryCaixa.Edit;
        dados.qryCaixaENTRADA.AsFloat := dados.qryCaixaENTRADA.AsFloat
          - valorDif;
        dados.qryCaixa.Post;
        dados.Conexao.CommitRetaining;
      end;
    end;

    if ValorTaxa > 0 then
    begin
      dados.qryCaixa.Insert;
      dados.qryCaixaCODIGO.Value := dados.Numerador('CAIXA', 'CODIGO',
        'N', '', '');
      dados.qryCaixaEMISSAO.Value := DATE;
      dados.qryCaixaEMPRESA.Value := dados.qryEmpresaCODIGO.Value;
      dados.qryCaixaEMISSAO.Value := DATE + qryFPGDIAS.AsInteger;
      dados.qryCaixaDOC.Value := qryVendaCODIGO.AsString;
      dados.qryCaixaHISTORICO.Value := 'VENDA Nº' + qryVendaCODIGO.AsString +
        ' - TAXA CARTÃO';
      dados.qryCaixaTIPO_MOVIMENTO.Value := 'TD';
      dados.qryCaixaENTRADA.Value := 0;
      dados.qryCaixaSAIDA.AsFloat := ValorTaxa;
      dados.qryCaixaHORA_EMISSAO.Value := time;
      dados.qryCaixaID_USUARIO.Value := dados.idUsuario;
      dados.qryCaixaFKPLANO.Value := dados.qryEmpresaID_PLANO_TAXA_CARTAO.Value;
      dados.qryCaixaFKCONTA.Value := qryFPGFKCONTADESTINO.Value;
      dados.qryCaixaECARTAO.Value := 'D';
      dados.qryCaixaFKVENDA.Value := qryVendaCODIGO.Value;
      dados.qryCaixaTRANSFERENCIA.Value := 0;
      dados.qryCaixaFPG.Value := qryFPGCODIGO.Value;
      dados.qryCaixa.Post;
      dados.Conexao.CommitRetaining;

      SomaTaxa := SomaTaxa + dados.qryCaixaSAIDA.AsFloat;

      if i = Parcelas then
      begin
        valorDif := TTaxa - SomaTaxa;
        if valorDif <> 0 then
        begin
          dados.qryCaixa.Edit;
          dados.qryCaixaSAIDA.AsFloat := dados.qryCaixaSAIDA.AsFloat - valorDif;
          dados.qryCaixa.Post;
          dados.Conexao.CommitRetaining;
        end;
      end;
    end;

  end;
end;

procedure TfrmFechaVenda.ImpressaoProducao;
var
  QryDetalhe: TFDQuery;
  QryMaster: TFDQuery;
  aMesa: Integer;
begin

  try

    DMImpressao.ConfiguraImpressora('');

    QryMaster := TFDQuery.Create(self);
    QryMaster.Connection := dados.Conexao;

    QryMaster.Close;
    QryMaster.SQL.Clear;
    QryMaster.SQL.add
      ('SELECT distinct(vm.CODIGO) as fk_mesa FROM VENDAS_MASTER vm');
    QryMaster.SQL.add('left join vendas_detalhe vd on vd.fkvenda=vm.codigo');
    QryMaster.SQL.add('where');
    QryMaster.SQL.add
      ('vd.imprimiu is null and vm.situacao=''X'' and vm.tela=''PDV'' and vm.data_emissao>=current_date and vd.codigo>0');
    QryMaster.Open;

    QryDetalhe := TFDQuery.Create(self);
    QryDetalhe.Connection := dados.Conexao;

    QryDetalhe.Close;
    QryDetalhe.SQL.Clear;
    QryDetalhe.SQL.add
      ('SELECT vd.codigo, vm.FK_MESA, pro.codigo as id_produto, pro.descricao, pro.tipo_alimento,  vm.codigo as id_venda FROM VENDAS_MASTER vm');
    QryDetalhe.SQL.add('left join vendas_detalhe vd on vd.fkvenda=vm.codigo');
    QryDetalhe.SQL.add('left join produto pro on pro.codigo = vd.id_produto');
    QryDetalhe.SQL.add('where');
    QryDetalhe.SQL.add
      ('vd.imprimiu is null and vm.situacao=''X'' and vm.tela=''PDV'' and vm.data_emissao>=current_date and vd.codigo>0');
    QryDetalhe.SQL.add('order by 2');
    QryDetalhe.Open;

    MemoItem.Lines.Clear;
    aMesa := 0;

    QryMaster.First;
    while not QryMaster.Eof do
    begin

      QryDetalhe.Filtered := false;
      QryDetalhe.Filter := 'id_venda=' + IntToStr(qryVendaCODIGO.AsInteger) +
        ' and tipo_alimento=''C''';
      QryDetalhe.Filtered := true;
      QryDetalhe.First;

      if QryDetalhe.RecordCount > 0 then
      begin
        CabecalhoImprimeItem(QryMaster.FieldByName('fk_mesa').AsString);

        while not QryDetalhe.Eof do
        begin

          ImprimeItemAuto(QryDetalhe.FieldByName('codigo').AsInteger);
          GravaImprimiu(QryDetalhe.FieldByName('codigo').AsInteger);
          QryDetalhe.Next;
        end;

        RodapeImprimeItem(qryVendaCODIGO.AsInteger);

      end;
      QryMaster.Next;
    end;

    // Bebidas
    QryMaster.First;
    while not QryMaster.Eof do
    begin

      QryDetalhe.Filtered := false;
      QryDetalhe.Filter := 'id_venda=' + IntToStr(qryVendaCODIGO.AsInteger) +
        ' and tipo_alimento=''B''';
      QryDetalhe.Filtered := true;
      QryDetalhe.First;

      if QryDetalhe.RecordCount > 0 then
      begin
        CabecalhoImprimeItem(QryMaster.FieldByName('fk_mesa').AsString);

        while not QryDetalhe.Eof do
        begin
          ImprimeItemAuto(QryDetalhe.FieldByName('codigo').AsInteger);
          GravaImprimiu(QryDetalhe.FieldByName('codigo').AsInteger);
          QryDetalhe.Next;
        end;

        RodapeImprimeItem(qryVendaCODIGO.AsInteger);

      end;
      QryMaster.Next;
    end;

  finally
    QryDetalhe.Free;
    QryMaster.Free;
  end;

end;

procedure TfrmFechaVenda.ImprimeA4;
begin

  dados.qryPV.Close;
  dados.qryPV.SQL.Text :=
    ' select PV.*, PES.razao, ve.nome as vendedor,  co.descricao as conta from VENDAS_MASTER PV '
    + ' LEFT JOIN pessoa PES on PES.codigo= PV.id_cliente ' +
    ' LEFT JOIN contas co on co.codigo= PV.fk_caixa ' +
    ' LEFT JOIN vendedores ve on ve.codigo= PV.fk_vendedor ' + ' where' +
    ' pv.codigo=:codigo';
  dados.qryPV.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryPV.Open;

  dados.qryPV_Itens.Close;
  dados.qryPV_Itens.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryPV_Itens.Open;

  qryCliente.Close;
  qryCliente.Params[0].Value := '%';
  qryCliente.Params[1].Value := '%';
  qryCliente.Open;

  qryCliente.Locate('CODIGO', qryVendaID_CLIENTE.Value, []);

  if not chkEntrega.Checked then
  begin
    frxReport.LoadFromFile(ExtractFilePath(Application.ExeName) +
      '\Relatorio\RelPedidoVenda.fr3');
    frxReport.ShowReport;
  end
  else
  begin
    frxReport.LoadFromFile(ExtractFilePath(Application.ExeName) +
      '\Relatorio\RelPedidoVendaEntrega.fr3');
    frxReport.ShowReport;
  end;
end;




procedure TfrmFechaVenda.ImprimeItemAuto(aCodigo: Integer);
begin

  qryItemImpAuto.Close;
  qryItemImpAuto.Params[0].Value := aCodigo;
  qryItemImpAuto.Open;

  // MemoItem.Lines.Add(PadRight('PRODUTO', 36) + PadRight('QTD', 6));
  MemoItem.Lines.add(PadRight(qryItemImpAuto.FieldByName('DESCRICAO').AsString,
    36) + PadRight(qryItemImpAuto.FieldByName('QTD').AsString, 6));

  if Trim(qryItemImpAuto.FieldByName('OBSERVACAO').AsString) <> '' then
    MemoItem.Lines.add(qryItemImpAuto.FieldByName('OBSERVACAO').AsString);

end;

procedure TfrmFechaVenda.Pedido1Click(Sender: TObject);
begin
  btnPedido.Click;
  if Application.messageBox('Deseja Finalizar Pedido?', 'Confirmação', mb_Yesno)
    = mrYes then
    btnFinalizar.Click;

end;

{function TfrmFechaVenda.PersistirNFeNoBanco(out ANFeID: Integer): Boolean;
var
  Q, QNum: TFDQuery;
  EmpresaID: Integer;
  Serie, CNF: string;
  Numero, NFeID: Integer;
  Parc, I, ItemOrdem: Integer;
  ValorParcela, SomaParcelas: Currency;
  Venc: TDateTime;

  // totais p/ atualizar MASTER no final
  vSubTotal, vDescTot, vFrete, vOutros, vSeguro, vTotalNF: Currency;
  vBaseICMS_Sum, vICMS_Sum, vTribMun_Sum, vTribEst_Sum, vTribFed_Sum, vTribImp_Sum: Currency;

  function GetFloatSafe(DS: TDataSet; const AField: string): Double;
  begin
    if (DS <> nil) and (DS.FindField(AField) <> nil) and not DS.FieldByName(AField).IsNull then
      Result := DS.FieldByName(AField).AsFloat
    else
      Result := 0;
  end;

  function NewQry: TFDQuery;
  begin
    Result := TFDQuery.Create(nil);
    Result.Connection := Dados.Conexao;
  end;

  function NextNumero(const AFKEmpresa: Integer; const ASerie: string): Integer;
  begin
    QNum := NewQry;
    try
      QNum.SQL.Text :=
        'SELECT COALESCE(MAX(NUMERO),0)+1 AS NXT '+
        'FROM NFE_MASTER WHERE FKEMPRESA = :E AND SERIE = :S';
      QNum.ParamByName('E').AsInteger := AFKEmpresa;
      QNum.ParamByName('S').AsString  := ASerie;
      QNum.Open;
      Result := QNum.FieldByName('NXT').AsInteger;
    finally
      QNum.Free;
    end;
  end;

var
  qtd, preco, vDesc, vTotalItem, vBaseICMS, aliqICMS, vICMS: Currency;
  cstICMS, csosn, ncm, cfop, und, codBar, cest, descProd: string;
  rMun, rEst, rFed, rImp: Double;
  vTribMun, vTribEst, vTribFed, vTribImp: Currency;
    // novos campos solicitados
  FKUsuario, FKCaixa, FKVendedor: Integer;
  ItemCount: Integer;
  CFOPNum: Integer;
  UFCliente, UFEmpresa: string;
  ForaEstado: Boolean;
begin
  Result := False;
  ANFeID := 0;

  EmpresaID := Dados.qryEmpresa.FieldByName('CODIGO').AsInteger;
  Serie     := Dados.qryEmpresa.FieldByName('NFE_SERIE').AsString; // VARCHAR(10)
  CNF       := FormatDateTime('hhnnss', Now);                      // VARCHAR(20)
  //Numero    := NextNumero(EmpresaID, Serie);

  // defaults de totais vindos da venda (se existirem)
  vFrete  := GetFloatSafe(qryVenda, 'FRETE');
  vOutros := GetFloatSafe(qryVenda, 'OUTROS');
  vSeguro := GetFloatSafe(qryVenda, 'SEGURO');
  vDescTot:= GetFloatSafe(qryVenda, 'DESCONTO');

  vSubTotal := 0;
  vBaseICMS_Sum := 0;
  vICMS_Sum     := 0;
  vTribMun_Sum  := 0;
  vTribEst_Sum  := 0;
  vTribFed_Sum  := 0;
  vTribImp_Sum  := 0;

  if not Dados.Conexao.InTransaction then
    Dados.Conexao.StartTransaction;
  try
    // ===== MASTER =====
    UFCliente := UpperCase(Trim(Dados.qryClientes.FieldByName('UF').AsString));
    UFEmpresa := UpperCase(Trim(Dados.qryEmpresa.FieldByName('UF').AsString));
    ForaEstado := (UFCliente <> '') and (UFEmpresa <> '') and (UFCliente <> UFEmpresa);
    NFeID   := Dados.Numerador('NFE_MASTER', 'CODIGO', 'N', '', '');
    Numero  := Dados.Numerador('NFE_MASTER', 'NUMERO', 'N', '', '');
    Q := NewQry;
    try
      Q.SQL.Text :=
        'INSERT INTO NFE_MASTER ('+
        ' CODIGO, FKEMPRESA, SERIE, NUMERO, CNF,'+
        ' ID_EMITENTE, ID_CLIENTE, ID_TRANSPORTADOR,'+
        ' FK_USUARIO, FK_CAIXA, FK_VENDEDOR,'+
        ' TIPO_FRETE, FKVENDA, CFOP, QVOL,'+
        ' NOME,'+
        ' DATA_EMISSAO, DATA_SAIDA, HORA_EMISSAO, HORA_SAIDA,'+
        ' MODELO, SITUACAO, CONSUMIDOR_FINAL,'+
        ' FRETE, OUTROS, SEGURO, DESCONTO, SUBTOTAL, TOTAL,'+
        ' BASEICMS, TOTALICMS, TRIB_MUN, TRIB_EST, TRIB_FED, TRIB_IMP, OBSFISCO'+
        ') VALUES ('+
        ' :CODIGO, :FKEMPRESA, :SERIE, :NUMERO, :CNF,'+
        ' :ID_EMITENTE, :ID_CLIENTE, :ID_TRANSPORTADOR,'+
        ' :FK_USUARIO, :FK_CAIXA, :FK_VENDEDOR,'+
        ' :TIPO_FRETE, :FKVENDA, :CFOP, :QVOL,'+
        ' :NOME,'+
        ' :DATA_EMISSAO, :DATA_SAIDA, :HORA_EMISSAO, :HORA_SAIDA,'+
        ' :MODELO, :SITUACAO, :CONSUMIDOR_FINAL,'+
        ' :FRETE, :OUTROS, :SEGURO, :DESCONTO, :SUBTOTAL, :TOTAL,'+
        ' :BASEICMS, :TOTALICMS, :TRIBMUN, :TRIBEST, :TRIBFED, :TRIBIMP, :OBSFISCO)';
      Q.ParamByName('CODIGO').AsInteger          := NFeID;
      Q.ParamByName('FKEMPRESA').AsInteger       := EmpresaID;
      Q.ParamByName('SERIE').AsString            := Serie;
      Q.ParamByName('NUMERO').AsInteger          := Numero;
      Q.ParamByName('CNF').AsString              := CNF;

      Q.ParamByName('ID_EMITENTE').AsInteger     := EmpresaID;
      Q.ParamByName('ID_CLIENTE').AsInteger      := qryVenda.FieldByName('ID_CLIENTE').AsInteger;
      Q.ParamByName('ID_TRANSPORTADOR').AsInteger:= 0;        // solicitado

      Q.ParamByName('FK_USUARIO').AsInteger      := FKUsuario;
      Q.ParamByName('FK_CAIXA').AsInteger        := FKCaixa;
      Q.ParamByName('FK_VENDEDOR').AsInteger     := FKVendedor;

      Q.ParamByName('TIPO_FRETE').AsString       := '5';      // solicitado
      Q.ParamByName('FKVENDA').AsInteger         := qryVendaCODIGO.Value; // solicitado
      Q.ParamByName('CFOP').AsInteger := 5102;  // dentro do estado (sua regra atual)
      // >>> QVOL = quantidade de itens
      if not qryItem.Active then qryItem.Open;
      ItemCount := qryItem.RecordCount;
      Q.ParamByName('QVOL').AsInteger            := ItemCount;// solicitado

      Q.ParamByName('NOME').AsString             := qryVenda.FieldByName('NOME').AsString;
      Q.ParamByName('DATA_EMISSAO').AsDateTime   := Date;
      Q.ParamByName('DATA_SAIDA').AsDateTime     := Date;
      Q.ParamByName('HORA_EMISSAO').AsDateTime   := Time;
      Q.ParamByName('HORA_SAIDA').AsDateTime     := Time;
      Q.ParamByName('MODELO').AsString           := '55';
      Q.ParamByName('SITUACAO').AsString         := '1';      // em edição
      Q.ParamByName('CONSUMIDOR_FINAL').AsString := 'N';      // CNPJ

      Q.ParamByName('FRETE').AsFloat             := vFrete;
      Q.ParamByName('OUTROS').AsFloat            := vOutros;
      Q.ParamByName('SEGURO').AsFloat            := vSeguro;
      Q.ParamByName('DESCONTO').AsFloat          := vDescTot;
      Q.ParamByName('SUBTOTAL').AsFloat          := 0;
      Q.ParamByName('TOTAL').AsFloat             := 0;
      Q.ParamByName('BASEICMS').AsFloat          := 0;
      Q.ParamByName('TOTALICMS').AsFloat         := 0;
      Q.ParamByName('TRIBMUN').AsFloat           := 0;
      Q.ParamByName('TRIBEST').AsFloat           := 0;
      Q.ParamByName('TRIBFED').AsFloat           := 0;
      Q.ParamByName('TRIBIMP').AsFloat           := 0;
      Q.ParamByName('OBSFISCO').AsString         := qryVendaOBSERVACOES.Value;
      Q.ExecSQL;
    finally
      Q.Free;
    end;

    // ===== DETALHE (qryItem) =====
    ItemOrdem := 0;
    qryItem.DisableControls;
    try
      qryItem.First;
      while not qryItem.Eof do
      begin
        Inc(ItemOrdem);

        qryProduto.Close;
        qryProduto.Params[0].Value := qryItem.FieldByName('ID_PRODUTO').Value;
        qryProduto.Open;

        qtd        := qryItem.FieldByName('QTD').AsFloat;
        preco      := qryItem.FieldByName('PRECO').AsFloat;
        vDesc      := GetFloatSafe(qryItem, 'DESCONTO'); // aqui usa o campo DESCONTO do detalhe
        vTotalItem := SimpleRoundTo(qtd * preco, -2);

        descProd := qryProduto.FieldByName('DESCRICAO').AsString;
        ncm      := qryProduto.FieldByName('NCM').AsString;
        CFOP := Trim(qryProdutoCFOP.AsString); // mantém sua regra interna

        und      := qryProduto.FieldByName('UNIDADE').AsString;
        if qryProduto.FindField('COD_BARRA')<>nil
          then codBar := qryProduto.FieldByName('COD_BARRA').AsString
          else codBar := '';

        if qryProduto.FindField('CEST')<>nil
          then cest := qryProduto.FieldByName('CEST').AsString
          else cest := '';

        if qryProduto.FindField('CSTICMS')<>nil
          then cstICMS := qryProduto.FieldByName('CSTICMS').AsString
          else cstICMS := qryProduto.FieldByName('CST').AsString;

        if qryProduto.FindField('CSOSN')<>nil
          then csosn := qryProduto.FieldByName('CSOSN').AsString
          else csosn := '';

        aliqICMS  := GetFloatSafe(qryProduto, 'ALIQ_ICM');
        vBaseICMS := vTotalItem - vDesc;
        vICMS     := SimpleRoundTo((aliqICMS * vBaseICMS)/100, -2);

        // IBPT (% para valor)
        rMun := 0; rEst := 0; rFed := 0; rImp := 0;
        vTribMun := 0; vTribEst := 0; vTribFed := 0; vTribImp := 0;

        qryIBPT.Close;
        qryIBPT.Params[0].Value := qryProduto.FieldByName('NCM').Value;
        qryIBPT.Open;
        if not qryIBPT.IsEmpty then
        begin
          // municipal/estadual
          if qryIBPT.FindField('MUNICIPAL') <> nil then
            rMun := StrToFloatDef(StringReplace(qryIBPT.FieldByName('MUNICIPAL').AsString, '.', ',', [rfReplaceAll]), 0);
          if qryIBPT.FindField('ESTADUAL') <> nil then
            rEst := StrToFloatDef(StringReplace(qryIBPT.FieldByName('ESTADUAL').AsString, '.', ',', [rfReplaceAll]), 0);

          // federal nacional
          if qryIBPT.FindField('NACIONALFEDERAL') <> nil then
            rFed := StrToFloatDef(StringReplace(qryIBPT.FieldByName('NACIONALFEDERAL').AsString, '.', ',', [rfReplaceAll]), 0)
          else if qryIBPT.FindField('NACIONAL') <> nil then
            rFed := StrToFloatDef(StringReplace(qryIBPT.FieldByName('NACIONAL').AsString, '.', ',', [rfReplaceAll]), 0);

          // federal importado
          if qryIBPT.FindField('IMPORTADOSFEDERAL') <> nil then
            rImp := StrToFloatDef(StringReplace(qryIBPT.FieldByName('IMPORTADOSFEDERAL').AsString, '.', ',', [rfReplaceAll]), 0)
          else if qryIBPT.FindField('IMPORTADO') <> nil then
            rImp := StrToFloatDef(StringReplace(qryIBPT.FieldByName('IMPORTADO').AsString, '.', ',', [rfReplaceAll]), 0);
        end;

        // valores em R$
        vTribMun := SimpleRoundTo((rMun * vTotalItem)/100, -2);
        vTribEst := SimpleRoundTo((rEst * vTotalItem)/100, -2);
        vTribFed := SimpleRoundTo((rFed * vTotalItem)/100, -2);
        vTribImp := SimpleRoundTo((rImp * vTotalItem)/100, -2);

        Q := NewQry;
        try
          Q.SQL.Text :=
            'INSERT INTO NFE_DETALHE ('+
            ' CODIGO, FKNFE, ID_PRODUTO, ITEM,'+
            ' COD_BARRA, NCM, CFOP, CST, CSOSN,'+
            ' QTD, UNIDADE, PRECO, DESCONTO, TOTAL,'+
            ' BASE_ICMS, ALIQ_ICMS, VALOR_ICMS,'+
            ' CEST, TRIB_MUN, TRIB_EST, TRIB_FED, TRIB_IMP,'+
            ' DESCRICAO, TIPO, E_S'+
            ') VALUES ('+
            ' :CODIGO, :FKNFE, :ID_PRODUTO, :ITEM,'+
            ' :COD_BARRA, :NCM, :CFOP, :CST, :CSOSN,'+
            ' :QTD, :UNIDADE, :PRECO, :DESCONTO, :TOTAL,'+
            ' :BASE_ICMS, :ALIQ_ICMS, :VALOR_ICMS,'+
            ' :CEST, :TRIB_MUN, :TRIB_EST, :TRIB_FED, :TRIB_IMP,'+
            ' :DESCRICAO, :TIPO, :E_S)';
          Q.ParamByName('CODIGO').AsInteger     := Dados.Numerador('NFE_DETALHE','CODIGO','N','','');
          Q.ParamByName('FKNFE').AsInteger      := NFeID;
          Q.ParamByName('ID_PRODUTO').AsInteger := qryItem.FieldByName('ID_PRODUTO').AsInteger;
          Q.ParamByName('ITEM').AsInteger       := ItemOrdem;

          Q.ParamByName('COD_BARRA').AsString   := codBar;
          Q.ParamByName('NCM').AsString         := ncm;
          Q.ParamByName('CFOP').AsInteger       := CFOPNum;
          Q.ParamByName('CST').AsString         := cstICMS;
          Q.ParamByName('CSOSN').AsString       := csosn;

          Q.ParamByName('QTD').AsFloat          := qtd;
          Q.ParamByName('UNIDADE').AsString     := und;
          Q.ParamByName('PRECO').AsFloat        := preco;
          Q.ParamByName('DESCONTO').AsFloat     := vDesc;
          Q.ParamByName('TOTAL').AsFloat        := vTotalItem;

          Q.ParamByName('BASE_ICMS').AsFloat    := vBaseICMS;
          Q.ParamByName('ALIQ_ICMS').AsFloat    := aliqICMS;
          Q.ParamByName('VALOR_ICMS').AsFloat   := vICMS;

          Q.ParamByName('CEST').AsString        := cest;
          Q.ParamByName('TRIB_MUN').AsFloat     := vTribMun;
          Q.ParamByName('TRIB_EST').AsFloat     := vTribEst;
          Q.ParamByName('TRIB_FED').AsFloat     := vTribFed;
          Q.ParamByName('TRIB_IMP').AsFloat     := vTribImp;

          Q.ParamByName('DESCRICAO').AsString   := descProd;
          Q.ParamByName('TIPO').AsString        := 'P';
          Q.ParamByName('E_S').AsString         := 'S';
          Q.ExecSQL;
        finally
          Q.Free;
        end;

        // acumula totais p/ MASTER
        vSubTotal     := vSubTotal + vTotalItem;
        vBaseICMS_Sum := vBaseICMS_Sum + vBaseICMS;
        vICMS_Sum     := vICMS_Sum + vICMS;
        vTribMun_Sum  := vTribMun_Sum + vTribMun;
        vTribEst_Sum  := vTribEst_Sum + vTribEst;
        vTribFed_Sum  := vTribFed_Sum + vTribFed;
        vTribImp_Sum  := vTribImp_Sum + vTribImp;

        qryItem.Next;
      end;
    finally
      qryItem.EnableControls;
    end;

    // total da NF
    vTotalNF := vSubTotal - vDescTot + vOutros + vFrete + vSeguro;

    // ===== UPDATE MASTER com os totais reais =====
    Q := NewQry;
    try
      Q.SQL.Text :=
        'UPDATE NFE_MASTER SET '+
        ' SUBTOTAL = :SUBTOTAL, DESCONTO = :DESCONTO, FRETE = :FRETE, OUTROS = :OUTROS, SEGURO = :SEGURO, TOTAL = :TOTAL,'+
        ' BASEICMS = :BASEICMS, TOTALICMS = :TOTALICMS,'+
        ' TRIB_MUN = :TRIBMUN, TRIB_EST = :TRIBEST, TRIB_FED = :TRIBFED, TRIB_IMP = :TRIBIMP '+
        'WHERE CODIGO = :ID';
      Q.ParamByName('SUBTOTAL').AsFloat  := vSubTotal;
      Q.ParamByName('DESCONTO').AsFloat  := vDescTot;
      Q.ParamByName('FRETE').AsFloat     := vFrete;
      Q.ParamByName('OUTROS').AsFloat    := vOutros;
      Q.ParamByName('SEGURO').AsFloat    := vSeguro;
      Q.ParamByName('TOTAL').AsFloat     := vTotalNF;

      Q.ParamByName('BASEICMS').AsFloat  := vBaseICMS_Sum;
      Q.ParamByName('TOTALICMS').AsFloat := vICMS_Sum;

      Q.ParamByName('TRIBMUN').AsFloat   := vTribMun_Sum;
      Q.ParamByName('TRIBEST').AsFloat   := vTribEst_Sum;
      Q.ParamByName('TRIBFED').AsFloat   := vTribFed_Sum;
      Q.ParamByName('TRIBIMP').AsFloat   := vTribImp_Sum;

      Q.ParamByName('ID').AsInteger      := NFeID;
      Q.ExecSQL;
    finally
      Q.Free;
    end;

    // ===== FATURA (se houver) =====
    Parc := Trunc(FParcela);
    if Parc > 0 then
    begin
      ValorParcela := SimpleRoundTo(qryVenda.FieldByName('TOTAL').AsFloat / Parc, -2);
      SomaParcelas := 0;
      for I := 1 to Parc do
      begin
        Venc := Date + (I * 30);
        Q := NewQry;
        try
          Q.SQL.Text :=
            'INSERT INTO NFE_FATURA ('+
            ' CODIGO, FKEMPRESA, FKNFE, DATA_VENCIMENTO, VALOR, NUMERO'+
            ') VALUES ('+
            ' :CODIGO, :FKEMPRESA, :FKNFE, :DATA_VENCIMENTO, :VALOR, :NUMERO)';
          Q.ParamByName('CODIGO').AsInteger           := Dados.Numerador('NFE_FATURA','CODIGO','N','','');
          Q.ParamByName('FKEMPRESA').AsInteger        := EmpresaID;
          Q.ParamByName('FKNFE').AsInteger            := NFeID;
          Q.ParamByName('DATA_VENCIMENTO').AsDateTime := Venc;
          if I < Parc then
          begin
            Q.ParamByName('VALOR').AsCurrency := ValorParcela;
            SomaParcelas := SomaParcelas + ValorParcela;
          end
          else
            Q.ParamByName('VALOR').AsCurrency :=
              StrToCurr(FormatFloat('0.00', qryVenda.FieldByName('TOTAL').AsFloat - SomaParcelas));
          Q.ParamByName('NUMERO').AsString := FormatFloat('000', I);
          Q.ExecSQL;
        finally
          Q.Free;
        end;
      end;
    end;

    Dados.Conexao.Commit;
    ANFeID := NFeID;
    Result := True;
  except
    on E: Exception do
    begin
      if Dados.Conexao.InTransaction then
        Dados.Conexao.Rollback;
      raise;
    end;
  end;

end;
}
{procedure TfrmFechaVenda.PreencherInfAdic(const NotaF: NotaFiscal;
  const ANFeID: Integer);
var
  vMun, vEst, vFed, vImp, vTot: Double;
  sIBPT, sObs: string;
begin
  // Se já tem rotina SomarIBPTDosItens(ANFeID, vMun, vEst, vFed, vImp), use-a:
  SomarIBPTDosItens(ANFeID, vMun, vEst, vFed, vImp);

  // fallback: se tudo vier 0, usa o que está nos <det> (nunca deixa zerado)
  vTot := SimpleRoundTo(SomaVTotTribDoXML(NotaF), -2);
  if (vMun+vEst+vFed+vImp = 0) and (vTot > 0) then
    vFed := vTot; // imprime ao menos o total (ou distribua como preferir)

  sIBPT := Format('Fonte IBPT - Valor Aprox.Tributos: R$%s',
            [FormatFloat('0.00', vTot)]);

  sObs := Trim(qryVendaOBSERVACOES.AsString);
  if sObs <> '' then
    NotaF.NFe.InfAdic.infCpl := Trim(sIBPT + sLineBreak + sObs)
  else
    NotaF.NFe.InfAdic.infCpl := sIBPT;

end;
}
procedure TfrmFechaVenda.PreencherPagamentoNFCe(ANFe: TNFe);
var
  LPagItem: TpagCollectionItem;
  vTotalPago: Currency;
  vTotalNota: Currency;
begin
  qrpg.First;
  ANFe.pag.Clear;

  vTotalPago := 0;

  while not qrpg.Eof do
  begin
    if (qrpg.FieldByName('TIPO').AsString = 'R') and
       (qrpg.FindField('FUNCAO') <> nil) then
    begin
      if (qrpg.FieldByName('FUNCAO').AsString = 'C') or
         (qrpg.FieldByName('FUNCAO').AsString = 'T') then
      begin
        qrpg.Next;
        Continue;
      end;
    end;

    LPagItem := ANFe.pag.Add;
    LPagItem.tPag := GetTipoPag(qrpg.FieldByName('TIPO').AsString);
    LPagItem.vPag := SimpleRoundTo(qrpg.FieldByName('VALOR').AsCurrency, -2);

    vTotalPago := vTotalPago + LPagItem.vPag;

    case LPagItem.tPag of
      fpDinheiro:
        begin

        end;

      fpCartaoCredito, fpCartaoDebito:
        begin
          LPagItem.tpIntegra := tiPagIntegrado;
          if qrpg.FindField('NSU') <> nil then
            LPagItem.cAut := Trim(qrpg.FieldByName('NSU').AsString);
          if qrpg.FindField('REDECNPJ') <> nil then
            LPagItem.CNPJ := Trim(qrpg.FieldByName('REDECNPJ').AsString);
          if qrpg.FindField('ADMINISTRADORA') <> nil then
            LPagItem.tBand := GetBandeira(qrpg.FieldByName('ADMINISTRADORA').AsString);
        end;

      fpPagamentoInstantaneo:
        begin

        end;
      else
        begin

        end;
    end;

    qrpg.Next;
  end;

  vTotalNota := FTotalNotaCalculado;

  if vTotalPago > vTotalNota then
  begin
    ANFe.pag.vTroco := SimpleRoundTo(vTotalPago - vTotalNota, -2);
  end
  else
  begin
    ANFe.pag.vTroco := 0;
  end;
end;

procedure TfrmFechaVenda.PreencherTipoPagamento(
  ATiposPag: TDictionary<string, TpcnFormaPagamento>);
begin
  ATiposPag.Add('A', fpValeAlimentacao);
  ATiposPag.Add('C', fpCartaoCredito);
  ATiposPag.Add('D', fpDinheiro);
  ATiposPag.Add('E', fpCartaoDebito);
  ATiposPag.Add('F', fpCreditoLoja);
  ATiposPag.Add('H', fpValePresente);
  ATiposPag.Add('M', fpCreditoLoja);
  ATiposPag.Add('N', fpOutro);
  ATiposPag.Add('Q', fpCheque);
  ATiposPag.Add('U', fpPagamentoInstantaneoEstatico);
  ATiposPag.Add('V', fpPagamentoInstantaneo);

  ATiposPag.Add('T', fpCreditoLoja);
  ATiposPag.Add('G', fpValeRefeicao);
  
  ATiposPag.Add('I', fpValeCombustivel);
  ATiposPag.Add('J', fpBoletoBancario);
  ATiposPag.Add('L', fpDepositoBancario);
  
  ATiposPag.Add('X', fpDepositoBancario);
  
end;

procedure TfrmFechaVenda.ProcessarCreditoCliente;
var
  LCredito: Currency;
  LMsg: string;
begin
  if qryVenda.Active and Assigned(qryVenda.FindField('ID_CLIENTE')) then
  begin
    if not qryVendaID_CLIENTE.IsNull then
    begin
      LCredito := ObterCreditoDisponivel(qryVendaID_CLIENTE.AsInteger);
      LMsg := Format('O cliente possui um crédito de R$ %.2f. Deseja utilizar esse valor para o pagamento?', [abs(LCredito)]);

      if LCredito < 0 then
      begin
        if MessageDlg(LMsg, mtConfirmation, [mbYes, mbNo], 0) = mrYes then
          if not qryFPG.Active then
            qryFPG.Open;

          if qryFPG.RecordCount >= 14 then
            qryFPG.RecNo := 14;

          InformarValor;
          CalculaRestante;
          DBCtrlGridCategoria.SetFocus;
        end;
      end;
    end;

end;

procedure TfrmFechaVenda.ChamaEstoque_FI_Insuficiente;
begin
  try
    frmEstoque_FI_Insuficiente := TfrmEstoque_FI_Insuficiente.Create
      (Application);
    frmEstoque_FI_Insuficiente.qryItem.Close;
    frmEstoque_FI_Insuficiente.qryItem.Params[0].Value := qryVendaCODIGO.Value;
    frmEstoque_FI_Insuficiente.qryItem.Open;

    if not frmEstoque_FI_Insuficiente.qryItem.IsEmpty then
      frmEstoque_FI_Insuficiente.ShowModal;

  finally
    frmEstoque_FI_Insuficiente.Release;
  end;
end;

procedure TfrmFechaVenda.ChamarTefMultiPlus(ACodigoFPG: Integer);
var
  LMtdPagamento: TMetodoPagamento;
begin
  Application.CreateForm(TFrmTEFAutonomo, FrmTEFAutonomo);
  try
    FrmTEFAutonomo.edtvalor.Text := frmInformarValor.edValor.Text;
    FrmTEFAutonomo.edtvalor.ReadOnly := True;

    FrmTEFAutonomo.CodigoFPG := ACodigoFPG;

    if (qryFPG.FieldByName('ECARTAO').AsString = 'S') and (qryFPG.FieldByName('PARCELAS').AsInteger > 0) then
    begin
      LMtdPagamento := TMetodoPagamento.mpCartaoCredito;
      FrmTEFAutonomo.spEdtParcelas.MinValue := 1;
      FrmTEFAutonomo.spEdtParcelas.MaxValue := qryFPG.FieldByName('PARCELAS').AsInteger;
      FrmTEFAutonomo.lbxMetodoPagamento.Enabled := False;
    end
    else
    if (qryFPG.FieldByName('ECARTAO').AsString = 'S') and (qryFPG.FieldByName('PARCELAS').AsInteger = 0) then
      LMtdPagamento := TMetodoPagamento.mpCartaoDebito
    else
      LMtdPagamento := TMetodoPagamento.mpPix;

    FrmTEFAutonomo.gbxQuempagajuros.Visible := False;
    FrmTEFAutonomo.gbDadosUltimaTransacao.Visible := False;
    FrmTEFAutonomo.pnlInformacoes.Visible := False;
    FrmTEFAutonomo.gpbPassarCartao.Visible := False;

    FrmTEFAutonomo.SelecionarMetodoPagamento(LMtdPagamento);
    FrmTEFAutonomo.Height := FrmTEFAutonomo.pnlPagamentoDSA.Height + 100;
    //FrmTEFAutonomo.gbxValor.Left := FrmTEFAutonomo.gbxQuempagajuros.Left;
    FrmTEFAutonomo.Width := FrmTEFAutonomo.pnlPagamentoDSA.Width;
    FrmTEFAutonomo.ShowModal;

    if not FrmTEFAutonomo.PagamentoRealizado then
      TFrmTEF.RemoverVendasFPG(ACodigoFPG);

  finally
    FreeAndNil(FrmTEFAutonomo);
  end;
end;

function TfrmFechaVenda.VerificaEstoqueFiscal: Boolean;
begin

  Result := false;

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add('select count(*) qtd FROM VENDAS_DETALHE VD');
  dados.qryConsulta.SQL.add
    ('left join produto pro on pro.codigo=vd.id_produto');
  dados.qryConsulta.SQL.add('where');
  dados.qryConsulta.SQL.add('VD.FKVENDA=:CODIGO and pro.qtd_fiscal<vd.qtd;');
  dados.qryConsulta.Params[0].Value := qryVendaCODIGO.Value;
  dados.qryConsulta.Open;

  if dados.qryConsulta.FieldByName('QTD').AsInteger > 0 then
    Result := true;

end;

procedure TfrmFechaVenda.btnOfflineClick(Sender: TObject);
var
  PodeImpimir: Boolean;
begin
  if btnOffline.Visible = false then
    exit;

  if not dados.TerminalCaixa then
    exit;

  ProgressBar1.Position := 0;
  Sleep(200);

  dados.AbreTerminal;
  if dados.qryTerminalTIPOIMPRESSORA.Value = '1' then
    dmnfe.ImpressoraA4NFCe('NFCe')
  else
    dmnfe.ImpressoraBobina('NFCe');

  dmnfe.ConfiguraNFe('NFCe');

  ProgressBar1.Position := 25;
  Sleep(200);

  try
    if dados.qryVendasParametros.FieldByName('VERSAODF').Value < 3 then
    begin
      ShowMessage('Informe a Versão do NFCE ');
      exit;
    end;

    if Trim(Mensagem) <> '' then
    begin
      ShowMessage(Mensagem);
      exit;
    end;

    TipoEmissao := 'OFF';

    dados.qryNFCE_M.Close;
    dados.qryNFCE_M.Params[0].Value := qryVendaCODIGO.Value;
    dados.qryNFCE_M.Open;

    dados.qryNFCE_D.Close;
    dados.qryNFCE_D.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
    dados.qryNFCE_D.Open;

    if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
    begin

      if VerificaEstoqueFiscal then
        ChamaEstoque_FI_Insuficiente;

      if not dados.vMudouEstoque then
      begin
        if VerificaEstoqueFiscal then
        begin
          ShowMessage('Existem produtos sem estoque fiscal!');
          exit;
        end;
      end;

    end;

    ImportaPedido;

    dados.qryNFCE_D.Close;
    dados.qryNFCE_D.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
    dados.qryNFCE_D.Open;

    if dados.qryNFCE_D.IsEmpty then
    begin
      ShowMessage('Não Existe Produto Cadastrado Para Venda!' + #13 +
        'Vá na tela cadastro de produtos' + #13 +
        ' e marque a opção Permitir Venda');
      exit;
    end;

    // Verifica atualiza cadastro de produtos
    ProgressBar1.Position := 50;
    Sleep(200);
    Application.ProcessMessages;

    ProgressBar1.Position := 75;
    Sleep(200);

    FinalizaNFCeOffLine;

    if not ValidaNegocios then
      exit;

    FechaVenda('S');

    ApagaFpgZerada;

    ProgressBar1.Position := 100;
    Application.ProcessMessages;

    if dados.qryTerminalUSAGAVETA.Value = 'S' then // abre gaveta
    begin
      try
        dmnfe.aCBrPosPrinter1.AbrirGaveta;
      except
        vFinalizou := true;
        Close;
        exit;
      end;
    end;

    PodeImpimir := true;

    if vImprime then
    begin
      PodeImpimir := Application.messageBox('Deseja Imprimir Contingência?',
        'Confirmação', mb_Yesno) = mrYes;
    end;

    if PodeImpimir then
    begin

      try
        if dados.qryTerminalTIPOIMPRESSORA.Value = '3' then
          dmnfe.ImpressoraPadraoWindows
        else
          dmnfe.ACBrNFe.NotasFiscais.Imprimir;
      except
        vFinalizou := true;
        Close;
      end;

      if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
      begin
        if dados.vMudouEstoque then
        begin
          try
            ImprimePedido;
          except
            vFinalizou := true;
            Close;
          end;
        end;
      end;

    end;

  finally
    dados.Conexao.CommitRetaining;
    btnTransmitir.Enabled := true;
  end;
  vFinalizou := true;
  Close;
end;

procedure TfrmFechaVenda.Panel2Enter(Sender: TObject);
begin
  DBCtrlGridCategoria.SetFocus;
end;

function TfrmFechaVenda.Parcelas: string;
begin
  Result := '|';
  qryVendasFPG.First;
  while not qryVendasFPG.Eof do
  begin
    if qryVendasFPGVALOR.AsFloat > 0 then
      Result := Result + qryVendasFPGVIRTUAL_FORMA.AsString + ':' +
        FormatFloat(',0.00', qryVendasFPGVALOR.AsFloat) + '|';
    qryVendasFPG.Next;
  end;

end;

procedure TfrmFechaVenda.ImprimeTicket;
var
  SL: TStringList;
  sTexto: string;
  FQtd: Integer;
begin
  try
    SL := TStringList.Create;

    qryTicket.Close;
    qryTicket.Params[0].Value := qryVendaCODIGO.Value;
    qryTicket.Open;
    qryTicket.First;
    while not qryTicket.Eof do
    begin
      for FQtd := 1 to qryTicketQTD.AsInteger do
      begin

        SL.Clear;

        SL.add('<n>' + dados.qryEmpresaFANTASIA.AsString + '</n>');
        SL.add('</linha_simples>');
        sTexto := 'TICKET No. ' + FormatFloat('0000', qryTicketVENDA.AsFloat);
        SL.add('<n>' + PadCenter(sTexto, dados.qryTerminalCOLUNAS.AsInteger,
          '*') + '</n>');
        sTexto := copy(qryTicketDATA_EMISSAO.AsString, 1, 33);
        SL.add('DATA:' + sTexto);
        sTexto := copy(qryTicketDATA_EMISSAO.AsString, 1, 33);
        SL.add('Hora:' + timetostr(now));
        SL.add('Vendedor:' + qryVendaVIRTUAL_VENDEDOR.Value);
        SL.add('</linha_simples>');
        SL.add('<n>' + qryTicketDESCRICAO.AsString + '</n>');
        SL.add('</linha_simples>');
        SL.Add('<code128c>' + qryVendaCODIGO.AsString + '</code128c>');
        //SL.add('</corte>');

        SL.SaveToFile(ExtractFilePath(Application.ExeName) + 'ticket.txt');
        Memo1.Text := SL.Text;

        DMImpressao.ConfiguraImpressora('');

        if DMImpressao.aCBrPosPrinter1.Ativo then
          DMImpressao.ImprimeTexto(Memo1.Text);

      end;

      qryTicket.Next;
    end;

  finally
    SL.Free;
  end;
end;

procedure TfrmFechaVenda.ImprimirCupom;
var
  SL: TStringList;
  LSenha: Integer;
begin
  SL := TStringList.Create;
  
  try
    try
      if dados.qryEmpresaIMPRIMIR_SENHA_PEDIDO.AsString = 'S' then
      begin
        LSenha := GerarSenhaAtendimento;

        ImprimeSenha(IntToStr(LSenha), SL);

        SL.add('</corte>');
        Memo1.Lines.Text := SL.Text;
        DMImpressao.ConfiguraImpressora('');

        Memo1.Lines.SaveToFile(ExtractFilePath(Application.ExeName) + 'senhanfce.txt');

        DMImpressao.ImprimeTexto(Memo1.Text);
      end;

    except
      on e: Exception do
      begin
        ShowMessage('Erro ao tentar imprimir Cupom: ' + e.Message);
      end
      else
        raise;

    end;
    

  finally
    SL.Free;
  end;
end;

procedure TfrmFechaVenda.InformarValor;
var
  lTipoAjuste, lTipoValor: string;
  lValorFinal, lValorAjuste: Currency;
var
  saldo_cashback, saldo_devolucao: currency;
  LCodigoFPG: Integer;
  vCodBarras: string;
begin
   FIdBandeira := 0;

  if qryFPGTIPO.AsString = 'H' then
  begin
   if InputQuery('Gift Card', 'Informe o codigo de barras do GiftCard: ', vCodBarras) then
    begin
      vCodBarras := Trim(vCodBarras);
      while Length(vCodBarras) < 13 do
        vCodBarras := '0' + vCodBarras;

      qryAux.Close;
      qryAux.SQL.Text :=
        'SELECT * FROM GIFTCARD ' +
        'WHERE CODBARRAS = :COD AND STATUS = ''A'' AND VALIDADE >= CURRENT_DATE';
      qryAux.ParamByName('COD').AsString := vCodBarras;
      qryAux.Open;
      if qryAux.IsEmpty then
      begin
        ShowMessage('GiftCard inválido, expirado ou já utilizado!');
        Exit;
      end;

      if qryAux.FieldByName('VALOR').AsFloat > qryVendaTOTAL.AsFloat then
      begin
        if Application.MessageBox(
        PChar('O Valor do Vale Presente é maior que o Valor da Venda.' + sLineBreak +
              'Deseja adicionar mais Produtos antes de finalizar a venda?'),
              'Vale Presente com Saldo Excedente', MB_YESNO + MB_ICONQUESTION) = IDYES then
        begin
          qryAux.Close;
          Exit;
        end;
      end;

      LCodigoFPG := dados.Numerador('VENDAS_FPG', 'CODIGO', 'N', '', '');
      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text :=
        'INSERT INTO VENDAS_FPG (CODIGO, VENDAS_MASTER, ID_FORMA, VALOR, FK_USUARIO, SITUACAO, ' +
        'TIPO, INDICE, FEZ_TEF, NSU, REDE, REDECNPJ, TROCO, ADMINISTRADORA, FUNCAO, ID_ADMINISTRADORA) ' +
        'VALUES (:CODIGO,:VENDAM,:IDFORMA,:VALOR, :FKUSUARIO, :SITUACAO, :TIPO, :INDICE, :FEZTEF, ' +
        ':NSU,:REDE,:REDECNPJ,:TROCO,:ADMINISTRADORA,:FUNCAO, :IDADMINISTRADORA)';
      dados.qryExecute.ParamByName('CODIGO').AsInteger := LCodigoFPG;
      dados.qryExecute.ParamByName('VENDAM').AsInteger := qryVendaCODIGO.AsInteger;
      dados.qryExecute.ParamByName('IDFORMA').AsInteger := qryFPGCODIGO.AsInteger;
      dados.qryExecute.ParamByName('VALOR').AsFloat := qryAux.FieldByName('VALOR').AsFloat;
      dados.qryExecute.ParamByName('FKUSUARIO').AsInteger := qryVendaFK_USUARIO.AsInteger;
      dados.qryExecute.ParamByName('SITUACAO').AsString := qryVendaSITUACAO.AsString;
      dados.qryExecute.ParamByName('TIPO').AsString := qryFPGTIPO.AsString;
      dados.qryExecute.ParamByName('FUNCAO').AsString := qryFPGFUNCAO.AsString;
      dados.qryExecute.ParamByName('INDICE').AsString := '';
      dados.qryExecute.ParamByName('FEZTEF').AsString := 'N';
      dados.qryExecute.ParamByName('NSU').AsString := '';
      dados.qryExecute.ParamByName('REDE').AsString := '';
      dados.qryExecute.ParamByName('REDECNPJ').AsString := '';
      dados.qryExecute.ParamByName('TROCO').AsFloat := 0;
      dados.qryExecute.ParamByName('ADMINISTRADORA').AsString := '';
      dados.qryExecute.ParamByName('IDADMINISTRADORA').AsInteger := 0;
      dados.qryExecute.ExecSQL;
      // Atualiza o GiftCard como utilizado
      qryAux.Close;
      qryAux.SQL.Text :=
        'UPDATE GIFTCARD SET STATUS = ''U'', DATA_UTILIZADO = CURRENT_DATE ' +
        'WHERE CODBARRAS = :COD';
      qryAux.ParamByName('COD').AsString := vCodBarras;
      qryAux.ExecSQL;
      dados.Conexao.CommitRetaining;
      // Atualiza a soma das FPGs
      qrySomaFPG.Close;
      qrySomaFPG.Params[0].Value := qryVendaCODIGO.Value;
      qrySomaFPG.Open;
      ValoresInformados;
      qryVendasFPG.Refresh;
      //CalculaTroco;
    end;
    Exit;
  end;

  // Código que pode gerar exceções
  if (qryFPGFUNCAO.AsString = 'C') OR (qryFPGFUNCAO.AsString = 'T') then
  begin
  if (qryVendaID_CLIENTE.AsInteger = dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger) then
  begin
    // ShowMessage('');
    actBuscaExecute(self);
   exit;
  end;
  end;

  try
    if qrySomaFPGTOTAL.AsFloat > qryVendaTOTAL.AsFloat then
    begin
      ShowMessage('O Valor recebido não poder se maior que o valor da venda.');
      exit;
    end;

    frmInformarValor := TfrmInformarValor.Create(self);
    frmInformarValor.edValor.Value := edtVlRestante.Value;
    valor_venda := edtVlRestante.Value;
    cartoes := (qryFPGTIPO.AsString = 'C') or (qryFPGTIPO.AsString = 'E') ;
    frmInformarValor.ShowModal;

    if qryFPGTIPO.AsString = 'M' then
    begin
      if frmInformarValor.edValor.Value > 0 then
      begin
        var CreditoDisponivel: Currency;
        CreditoDisponivel := Abs(ObterCreditoDisponivel(qryVendaID_CLIENTE.AsInteger));

        ValorCreditoUsado := frmInformarValor.edValor.Value;
        UsouCredito := True;

        if frmInformarValor.edValor.Value > CreditoDisponivel then
        begin
          Application.MessageBox(
                                PChar('O valor informado é maior que o crédito disponível: R$ ' + FormatFloat('0.00', CreditoDisponivel)),
                                'Crédito Insuficiente', MB_OK + MB_ICONWARNING);
          frmInformarValor.edValor.Value := CreditoDisponivel;
          frmInformarValor.ShowModal;

          if frmInformarValor.edValor.Value > CreditoDisponivel then
          begin
            ShowMessage('Operação cancelada. Valor ainda excede o crédito.');
            FreeAndNil(frmInformarValor);
            Exit;
          end;
        end;


        dados.qryExecute.Close;
        dados.qryExecute.SQL.Text := '';
        dados.qryExecute.SQL.add
          ('INSERT INTO VENDAS_FPG (CODIGO, VENDAS_MASTER, ID_FORMA, VALOR, FK_USUARIO, SITUACAO, TIPO, INDICE, FEZ_TEF, NSU, REDE, REDECNPJ, TROCO, ADMINISTRADORA, FUNCAO, ID_ADMINISTRADORA)');
        dados.qryExecute.SQL.add
          ('VALUES (:CODIGO,:VENDAM,:IDFORMA,:VALOR, :FKUSUARIO, :SITUACAO, :TIPO, :INDICE, :FEZTEF, :NSU,:REDE,:REDECNPJ,:TROCO,:ADMINISTRADORA,:FUNCAO, :IDADMINISTRADORA)');

        LCodigoFPG := dados.Numerador('VENDAS_FPG', 'CODIGO', 'N', '', '');
        dados.qryExecute.ParamByName('CODIGO').AsInteger    := LCodigoFPG;

        dados.qryExecute.ParamByName('VENDAM').AsInteger    := qryVendaCODIGO.AsInteger;
        dados.qryExecute.ParamByName('IDFORMA').AsInteger   := qryFPGCODIGO.AsInteger;
        dados.qryExecute.ParamByName('VALOR').AsFloat       := frmInformarValor.edValor.Value;
        dados.qryExecute.ParamByName('FKUSUARIO').AsInteger := qryVendaFK_USUARIO.AsInteger;
        dados.qryExecute.ParamByName('SITUACAO').AsString   := qryVendaSITUACAO.AsString;
        dados.qryExecute.ParamByName('TIPO').AsString       := qryFPGTIPO.AsString;
        dados.qryExecute.ParamByName('FUNCAO').AsString     := qryFPGFUNCAO.AsString;
        dados.qryExecute.ParamByName('INDICE').AsString     := '';
        dados.qryExecute.ParamByName('FEZTEF').AsString     := 'N';
        dados.qryExecute.ParamByName('NSU').AsString        := '';
        dados.qryExecute.ParamByName('REDE').AsString       := '';
        dados.qryExecute.ParamByName('REDECNPJ').AsString   := '';
        dados.qryExecute.ParamByName('TROCO').AsFloat       := 0;
        dados.qryExecute.ParamByName('ADMINISTRADORA').AsString := '';
        dados.qryExecute.ParamByName('IDADMINISTRADORA').AsInteger := 0;
        dados.qryExecute.ExecSQL;

        ValorCreditoUsado := frmInformarValor.edValor.Value;
        UsouCredito := True;

        qrySomaFPG.Close;
        qrySomaFPG.Params[0].Value := qryVendaCODIGO.Value;
        qrySomaFPG.Open;
        ValoresInformados;
        qryVendasFPG.Refresh;
        //CalculaTroco;
      end;
      Exit;
    end;

    // Inseri Forma de Pagamento
    if frmInformarValor.edValor.Value > 0 then
    begin
      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text := '';
      dados.qryExecute.SQL.add
        ('INSERT INTO VENDAS_FPG (CODIGO, VENDAS_MASTER, ID_FORMA, VALOR, FK_USUARIO, SITUACAO, TIPO, INDICE, FEZ_TEF, NSU, REDE, REDECNPJ, TROCO, ADMINISTRADORA, FUNCAO, ID_ADMINISTRADORA)');
      dados.qryExecute.SQL.add
        ('VALUES (:CODIGO,:VENDAM,:IDFORMA,:VALOR, :FKUSUARIO, :SITUACAO, :TIPO, :INDICE, :FEZTEF, :NSU,:REDE,:REDECNPJ,:TROCO,:ADMINISTRADORA,:FUNCAO, :IDADMINISTRADORA)');

      LCodigoFPG := dados.Numerador('VENDAS_FPG', 'CODIGO', 'N', '', '');
      dados.qryExecute.ParamByName('CODIGO').AsInteger    := LCodigoFPG;

      dados.qryExecute.ParamByName('VENDAM').AsInteger    := qryVendaCODIGO.AsInteger;
      dados.qryExecute.ParamByName('IDFORMA').AsInteger   := qryFPGCODIGO.AsInteger;
      dados.qryExecute.ParamByName('VALOR').AsFloat       := frmInformarValor.edValor.Value;
      dados.qryExecute.ParamByName('FKUSUARIO').AsInteger := qryVendaFK_USUARIO.AsInteger;
      dados.qryExecute.ParamByName('SITUACAO').AsString   := qryVendaSITUACAO.AsString;
      dados.qryExecute.ParamByName('TIPO').AsString       := qryFPGTIPO.AsString;
      dados.qryExecute.ParamByName('FUNCAO').AsString     := qryFPGFUNCAO.AsString;
      dados.qryExecute.ParamByName('INDICE').AsString     := '';
      dados.qryExecute.ParamByName('FEZTEF').AsString     := 'N';
      dados.qryExecute.ParamByName('NSU').AsString        := '';
      dados.qryExecute.ParamByName('REDE').AsString       := '';
      dados.qryExecute.ParamByName('REDECNPJ').AsString   := '';
      dados.qryExecute.ParamByName('TROCO').AsFloat       := 0;
      dados.qryExecute.ParamByName('ADMINISTRADORA').AsString := '';
      dados.qryExecute.ParamByName('IDADMINISTRADORA').AsInteger := 0;

      // Validacao do PIX
      if (dados.qryExecute.ParamByName('TIPO').AsString = 'U') OR (dados.qryExecute.ParamByName('TIPO').AsString = 'V') then
      begin
        if qryFPGPIX_INTEGRADO.AsString = 'S' then
        begin
                // fim  try
          try // inicio try
            frPixCDPIXPDV := tfrPixCDPIXPDV.Create(self);
            TotalVendaPix := frmInformarValor.edValor.Value;
            ID_Venda := qryVendaCODIGO.AsInteger;
            frPixCDPIXPDV.ShowModal;
          finally

            // Verifica se foi efetuado com sucesso
            if StatusPix then
            begin
              dados.qryExecute.ParamByName('FEZTEF').AsString := 'S';
              // salva como tef para nao ser apagado
              dados.qryExecute.ExecSQL;
            end
            else
            begin
              frPixCDPIXPDV.Free;
              Abort;
            end;
            frPixCDPIXPDV.Free;
          end; // fim  try


        end
        else
        begin
          dados.qryExecute.ExecSQL;
        end;

      end
      else
      begin
        dados.qryExecute.ExecSQL;
      end;

      if qryFPGUSA_TEF.AsString = 'N' then
      begin
        if (dados.qryTerminalINFORMAR_NSU.AsInteger = 1) then
        begin

          if (dados.qryExecute.ParamByName('TIPO').AsString = 'C') or
            (dados.qryExecute.ParamByName('TIPO').AsString = 'E') then
          begin
            frmSelecaoPOS := tfrmSelecaoPOS.Create(self);
            frmSelecaoPOS.ShowModal;

            if frmSelecaoPOS.Tag = 1 then
            begin
              try
                frmBandeiras := TfrmBandeiras.Create(self);
                frmBandeiras.ShowModal;
                //BandeiraCartaoC := SelecaoBandeira;
                xcAut := frmBandeiras.edNsu.Text;
                xCNPJ := frmBandeiras.qrBandeiras.FieldByName('CNPJ').AsString;

                // Grava NSU
                dados.qryExecute.Close;
                dados.qryExecute.SQL.Text :=
                  'UPDATE VENDAS_FPG SET ' +
                  ' NSU=:NSU, REDE=:REDE, REDECNPJ=:REDECNPJ, ADMINISTRADORA=:ADMINISTRADORA, '+
                  ' FEZ_TEF=''N'', ID_ADMINISTRADORA=:IDADMINISTRADORA '+
                  'WHERE VENDAS_MASTER=:ID AND CODIGO=:CODIGO';

                dados.qryExecute.ParamByName('NSU').AsString := xcAut;
                dados.qryExecute.ParamByName('REDE').AsString :=
                  frmBandeiras.qrBandeirasDESCRICAO.AsString;
                dados.qryExecute.ParamByName('REDECNPJ').AsString := xCNPJ;
                dados.qryExecute.ParamByName('ID').AsInteger :=
                  qryVendaCODIGO.AsInteger;
                dados.qryExecute.ParamByName('CODIGO').AsInteger :=
                  dados.qryExecute.ParamByName('CODIGO').AsInteger;
                dados.qryExecute.ParamByName('ADMINISTRADORA').AsString :=
                  IntToStr(frmBandeiras.qrBandeirasID_BANDEIRA.AsInteger);
                dados.qryExecute.ParamByName('idAdministradora').AsInteger :=
                  frmBandeiras.qrBandeirasID_BANDEIRA.AsInteger;
                dados.qryExecute.ExecSQL;

                dados.Conexao.CommitRetaining;
                // Grava NSU Fim

                FIdBandeira := frmBandeiras.qrBandeirasID_BANDEIRA.AsInteger;
              finally
                FreeAndNil(frmBandeiras);
              end;
            end
            else
            begin
              if frmInformarValor.edValor.Value > 0 then
              begin
                case TGerenciadorTef(Dados.qryTerminal.FieldByName('TEF_GERENCIADOR').AsInteger) of
                  TefDial:
                    begin
                      pnmensagemtef.Visible := true;
                      pnmensagemtef.Caption :=
                        'Processando pagamento [ TEF ], aguarde...';
                      Application.ProcessMessages;

                      ChamaTEF;
                    end;
                  MultiPlusCard:
                    begin
                      ChamarTefMultiPlus(LCodigoFPG);
                    end;

                end;
              end
              else
              begin
                ShowMessage('Valor Invalido');
                Abort;
              end;

              xcAut := '';
              xCNPJ := '';

            end;

            frmSelecaoPOS.Free;
          end;
        end;
      end
      else
      begin

        // if frmInformarValor.edValor.Value > 0  then
        // begin
        pnmensagemtef.Visible := true;
        pnmensagemtef.Caption := 'Processando pagamento [ TEF ], aguarde...';
        Application.ProcessMessages;
        ChamaTEF;

        qryVendasFPG.Close;
        qryVendasFPG.Params[0].Value := qryVendaCODIGO.Value;
        qryVendasFPG.Open;

        // Finaliza caso o valor total seja preenchido
        if qryVendasFPGTTOTAL.Value >= qryVendaTOTAL.AsFloat then
        begin
          btnConcluirClick(self);
        end;

        xcAut := '';
        xCNPJ := '';

      end;

      qrySomaFPG.Close;
      qrySomaFPG.Params[0].Value := qryVendaCODIGO.Value;
      qrySomaFPG.Open;

      if (qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').
        AsInteger) then
      begin
        if (qryFPGTIPO.AsString = 'R') AND (qryFPGFUNCAO.AsString = 'C') then
        begin
          saldo_cashback := CreditoCliente(qryVendaID_CLIENTE.AsInteger);

          if saldo_cashback < frmInformarValor.edValor.Value
          then { TODO -oFecha Venda -cFecha Venda : 10-07-2021 Valor do CashBack Insuficiente }
          begin
            ShowMessage('O Cliente não possuí saldo de Cashback suficiente!');

            dados.qryExecute.Close;
            dados.qryExecute.SQL.Clear;
            dados.qryExecute.SQL.Text := 'DELETE FROM VENDAS_FPG WHERE TIPO=''R'' AND FUNCAO = ''C'' AND VENDAS_MASTER=:ID';
            dados.qryExecute.ParamByName('ID').AsInteger := qryVendaCODIGO.AsInteger;
            dados.qryExecute.ExecSQL;
            dados.Conexao.CommitRetaining;

          end;
        end;

        if (qryFPGTIPO.AsString = 'R') AND (qryFPGFUNCAO.AsString = 'T') then
        begin

          saldo_devolucao := CreditoDevolucao(qryVendaID_CLIENTE.AsInteger);

          if saldo_devolucao < frmInformarValor.edValor.Value
          then { TODO -oFecha Venda -cFecha Venda : 10-07-2021 Valor do CashBack Insuficiente }
          begin

            ShowMessage('O Cliente não possuí saldo suficiente!');

            dados.qryExecute.Close;
            dados.qryExecute.SQL.Clear;
            dados.qryExecute.SQL.Text :=
              'DELETE FROM VENDAS_FPG WHERE TIPO=''R'' AND FUNCAO = ''T'' AND VENDAS_MASTER=:ID';
            dados.qryExecute.ParamByName('ID').AsInteger := qryVendaCODIGO.AsInteger;
            dados.qryExecute.ExecSQL;
            dados.Conexao.CommitRetaining;

          end;
        end;

      end;

      ValoresInformados;

      qryVendasFPG.Refresh;
      CalculaTroco;
    end
    else
    begin
      // ShowMessage('Valor não pode ser 0');

    end;

  finally
    StatusPix := false;
    FreeAndNil(frmInformarValor);
  end;

end;

procedure TfrmFechaVenda.InsereCashBack(aCliente: Integer; AValor: currency);
begin
  qryCashBack.Close;
  qryCashBack.Open;

  qryCashBack.Insert;
  qryCashBackCODIGO.AsInteger := dados.Numerador('CASHBACK', 'CODIGO',
    'N', '', '');
  qryCashBackFK_CLIENTE.Value := qryVendaID_CLIENTE.AsInteger;
  qryCashBackHISTORICO.Value := 'VENDA Nº ' + qryVendaCODIGO.AsString +
    ' USUÁRIO - ' + dados.vUsuario;
  qryCashBackDATA_CADASTRO.AsDateTime := DATE;

  qryCashBackFK_VENDA.AsInteger := qryVendaCODIGO.AsInteger;
  qryCashBackENTRADA.Value := AValor;
  qryCashBackSAIDA.Value := 0;

  qryCashBackFKEMPRESA.Value := dados.qryEmpresaCODIGO.AsInteger;
  qryCashBackFK_USUARIO.Value := dados.idUsuario;
  qryCashBack.Post;
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.IntegraReforma(LNCM, LUF: string; LCidade: Integer;
  LValor: Currency; LData: TDateTime; LTipoOperacao: TTipoOperacao;
  LCFOP: string);
var
  LResultado: TIBSCBSNFe;
   GrupoTrib:  uHelperReformaTributaria.TCClassTribGrupo;
  LResReforma: TResultadoReforma;
begin

     LResultado := FIntegrador.CalcularNFeCompleto(
        LNCM,
        LUF,
        LCidade,
        LValor,
        LTipoOperacao,
        LData,
        LCFOP
      );

       // Resolve automaticamente (NCM × cClassTrib × CST) + regras por UF/Data
       LResReforma := TReformaHelper.ResolverTributacao(LNCM, LResultado.cClassTrib, LUF, LData);

          // valida IBS/CBS x NCM
       if not TReformaHelper.ValidaCClassTribXNCM(LResReforma.cClassTrib, LNCM) then
       raise Exception.Create('cClassTrib incompatível com NCM ' + LNCM);

      GrupoTrib := LResReforma.Grupo;// TReformaHelper.GetGrupoCClassTrib(LResultado.cClassTrib);

      // Atualizar apenas se resolver retornou um cClassTrib diferente (fallback aplicado)
      if LResReforma.cClassTrib <> LResultado.cClassTrib then
      begin
        LResultado.CST := LResReforma.CST;
        LResultado.cClassTrib := LResReforma.cClassTrib;
      //  showmessage('cst' + LResReforma.CST + ' cclasstrib ' + LResReforma.cClassTrib);

        // IMPORTANTE: Recalcular redução para o novo cClassTrib (fallback)
        // pois a redução anterior era para o cClassTrib original
        LResultado.pRedAliqCBS := FIntegrador.ObterPercentualReducaoPorClassTribEUF(LResultado.cClassTrib, LUF, 2);
        LResultado.pRedAliqIBSUF := FIntegrador.ObterPercentualReducaoPorClassTribEUF(LResultado.cClassTrib, LUF, 3);
        LResultado.pRedAliqIBSMun := FIntegrador.ObterPercentualReducaoPorClassTribEUF(LResultado.cClassTrib, LUF, 4);

        { Recalcular alíquotas efetivas com a nova redução }
        LResultado.pAliqEfetCBS := RoundTo(LResultado.AliquotaCBS * (1 - LResultado.pRedAliqCBS / 100), -4);
        LResultado.pAliqEfetIBSUF := RoundTo(LResultado.AliquotaIBSUF * (1 - LResultado.pRedAliqIBSUF / 100), -4);
        LResultado.pAliqEfetIBSMun := RoundTo(LResultado.AliquotaIBSMun * (1 - LResultado.pRedAliqIBSMun / 100), -4);

        { Recalcular valores }
        LResultado.ValorCBS := RoundTo(LValor * (LResultado.pAliqEfetCBS / 100), -2);
        LResultado.ValorIBSUF := RoundTo(LValor * (LResultado.pAliqEfetIBSUF / 100), -2);
        LResultado.ValorIBSMun := RoundTo(LValor * (LResultado.pAliqEfetIBSMun / 100), -2);
      end;

  if Assigned(qryNFE_D) then
  begin

    qryNFE_D.FieldByName('CST_REFORMA').Asstring := LResultado.CST;
    qryNFE_D.FieldByName('CCLASS_TRIB').Asstring := LResultado.cClassTrib;

     qryNFE_D.FieldByName('CSTRIG').Asstring := LResultado.CST;
    qryNFE_D.FieldByName('CCLASSTRIB_REG').Asstring := LResultado.cClassTrib;
//     if LResReforma.PodeCalcular then
//     begin
   // -- Base de Cálculo IBS/CBS (Tag: IBSCBS.gIBSCBS.vBC)
   if LResReforma.PodeCalcular then
   begin
    qryNFE_D.FieldByName('VBC_IBSCBS').AsCurrency :=  LResultado.vBC;
    totalBCIBSCBS := totalBCIBSCBS + LResultado.vBC;

   // -- ========== IBS UF (Tags: IBSCBS.gIBSCBS.gIBSUF) ==========
    qryNFE_D.FieldByName('PIBSUF').AsCurrency :=  LResultado.AliquotaIBSUF;
    qryNFE_D.FieldByName('VIBSUF').AsCurrency :=  LResultado.ValorIBSUF;
     totalIBSUF := totalIBSUF + LResultado.ValorIBSUF;

    qryNFE_D.FieldByName('PDIF_IBSUF').AsCurrency := LResultado.pDifIBSUF;
    qryNFE_D.FieldByName('VDIF_IBSUF').AsCurrency :=  LResultado.vDifIBSUF;
    totalDifUF := totalDifUF + LResultado.vDifIBSUF;

    qryNFE_D.FieldByName('VDEVTRIB_IBSUF').AsCurrency := LResultado.vDevTribIBSUF;
    totalDevTribUF := totalDevTribUF + LResultado.vDevTribIBSUF;

     if ((LResReforma.PodeReducao) or (LResReforma.ReducaoObrigatoria)) and
        ((LResultado.pRedAliqIBSUF > 0) or (LResReforma.ReducaoObrigatoria)) then
     begin
 //  var LResReforma: TResultadoReforma;
       qryNFE_D.FieldByName('PREDALIQ_IBSUF').AsCurrency := LResultado.pRedAliqIBSUF;
       // pAliqEfet: se integrador não vier preenchido, usa a própria pIBSUF
     if (LResultado.cClassTrib = '200003') and (LUF = 'AC') then
         qryNFE_D.FieldByName('PALIQEFET_IBSUF').AsCurrency := 0//LResultado.pAliqEfetIBSUF
       else
       if LResultado.pAliqEfetIBSUF > 0 then
         qryNFE_D.FieldByName('PALIQEFET_IBSUF').AsCurrency := LResultado.pAliqEfetIBSUF
       else
         qryNFE_D.FieldByName('PALIQEFET_IBSUF').AsCurrency := LResultado.AliquotaIBSUF;
     end;


  //  -- ========== IBS Município (Tags: IBSCBS.gIBSCBS.gIBSMun) ==========
    qryNFE_D.FieldByName('PIBSMUN').AsCurrency := LResultado.AliquotaIBSMun;
    qryNFE_D.FieldByName('VIBSMUN').AsCurrency := LResultado.ValorIBSMun;
    totalIBSMun := totalIBSMun + LResultado.ValorIBSMun;

    qryNFE_D.FieldByName('PDIF_IBSMUN').AsCurrency := LResultado.pDifIBSMun;
    qryNFE_D.FieldByName('VDIF_IBSMUN').AsCurrency := LResultado.vDifIBSMun;
     totalDifMun := totalDifMun + LResultado.vDifIBSMun;

    qryNFE_D.FieldByName('VDEVTRIB_IBSMUN').AsCurrency := LResultado.vDevTribIBSMun;
    totalDevTribMun := totalDevTribMun + LResultado.vDevTribIBSMun;

    if ((LResReforma.PodeReducao) or (LResReforma.ReducaoObrigatoria)) and
       ((LResultado.pRedAliqIBSMun > 0) or (LResReforma.ReducaoObrigatoria)) then
    begin
      if not (LResultado.pAliqEfetIBSMun > 0) then
        qryNFE_D.FieldByName('PREDALIQ_IBSMUN').AsCurrency :=  LResultado.pRedAliqIBSMun
      else
         qryNFE_D.FieldByName('PALIQEFET_IBSMUN').AsCurrency := LResultado.pAliqEfetIBSMun;
    end;
  //  -- Total IBS do Item (Tag: IBSCBS.gIBSCBS.vIBS)
    qryNFE_D.FieldByName('VIBS_TOTAL').AsCurrency :=  LResultado.ValorIBSUF + LResultado.vDevTribIBSUF;

  //  -- ========== CBS (Tags: IBSCBS.gIBSCBS.gCBS) ==========
    qryNFE_D.FieldByName('PCBS').AsCurrency :=  LResultado.AliquotaCBS;
    qryNFE_D.FieldByName('VCBS').AsCurrency :=  LResultado.ValorCBS;
    totalCBS := totalCBS + LResultado.ValorCBS;

    qryNFE_D.FieldByName('PDIF_CBS').AsCurrency := LResultado.pDifCBS;
    qryNFE_D.FieldByName('VDIF_CBS').AsCurrency :=  LResultado.vDifCBS;
    totalCBSDif := totalCBSDif + LResultado.vDifCBS;

    qryNFE_D.FieldByName('VDEVTRIB_CBS').AsCurrency := LResultado.vDevTribCBS;
    totalCBSDevTrib := totalCBSDevTrib + LResultado.vDevTribCBS;

   if ((LResReforma.PodeReducao) or (LResReforma.ReducaoObrigatoria)) and
     ((LResultado.pRedAliqCBS > 0) or (LResReforma.ReducaoObrigatoria)) then
   begin
    if not (LResultado.pAliqEfetCBS > 0) then
      qryNFE_D.FieldByName('PREDALIQ_CBS').AsCurrency := LResultado.pRedAliqCBS
    else
      qryNFE_D.FieldByName('PALIQEFET_CBS').AsCurrency := LResultado.pAliqEfetCBS;
   end;

  //  -- ========== Tributação Regular (Tags: IBSCBS.gIBSCBS.gTribRegular) ==========
   if (LResultado.tributacaoRegularCBS.tributoDevido > 0) and LResReforma.PodeTribRegular then
   begin
    qryNFE_D.FieldByName('CSTRIG').Asstring := LResultado.CST;
    qryNFE_D.FieldByName('CCLASSTRIB_REG').Asstring :=  LResultado.cClassTrib;
    qryNFE_D.FieldByName('PALIQEFET_REG_IBSUF').AsCurrency := LResultado.tributacaoRegularIBSUF.aliquotaEfetiva;
    qryNFE_D.FieldByName('VTRIB_REG_IBSUF').AsCurrency :=  LResultado.tributacaoRegularIBSUF.tributoDevido;
    qryNFE_D.FieldByName('PALIQEFET_REG_IBSMUN').AsCurrency :=  LResultado.tributacaoRegularIBSMun.aliquotaEfetiva;
    qryNFE_D.FieldByName('VTRIB_REG_IBSMUN').AsCurrency :=  LResultado.tributacaoRegularIBSMun.tributoDevido;
    qryNFE_D.FieldByName('PALIQEFET_REG_CBS').AsCurrency := LResultado.tributacaoRegularCBS.aliquotaEfetiva;
    qryNFE_D.FieldByName('VTRIB_REG_CBS').AsCurrency :=  LResultado.tributacaoRegularCBS.tributoDevido;
   end;
  end;
   // -- ========== MONOFASIA (Tags: IBSCBS.gIBSCBSMono) ==========
   // -- gMonoPadrao
   if GrupoTrib = ctMonofasico then
   begin
    qryNFE_D.FieldByName('QBC_MONO').AsCurrency :=  LResultado.grupoMonofasia.tributoMonofasico.quantidade;
    qryNFE_D.FieldByName('ADREM_MONO_CBS').AsCurrency :=  LResultado.grupoMonofasia.tributoMonofasico.aliquotaAdRem;
    qryNFE_D.FieldByName('ADREM_MONO_IBS').AsCurrency := LResultado.grupoMonofasia.tributoMonofasico.aliquotaAdRem;
    qryNFE_D.FieldByName('VCBS_MONO').AsCurrency := LResultado.grupoMonofasia.tributoMonofasico.valor;
    qryNFE_D.FieldByName('VIBS_MONO').AsCurrency := LResultado.grupoMonofasia.tributoMonofasico.valor;
    totalCBSMono := totalCBSMono + LResultado.grupoMonofasia.tributoMonofasico.valor;
    totalIBSMono := totalIBSMono + LResultado.grupoMonofasia.tributoMonofasico.valor;

  //  -- gMonoReten
    qryNFE_D.FieldByName('QBC_MONO_RETEN').AsCurrency :=  LResultado.grupoMonofasia.tributoSujeitoRetencao.quantidade;
    qryNFE_D.FieldByName('ADREM_MONO_RETEN_IBS').AsCurrency := LResultado.grupoMonofasia.tributoSujeitoRetencao.aliquotaAdRem;
    qryNFE_D.FieldByName('VIBS_MONO_RETEN').AsCurrency := LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;
    qryNFE_D.FieldByName('VCBS_MONO_RETEN').AsCurrency := LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;
     totalCBSMonoReten := totalCBSMonoReten + LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;
     totalIBSMonoReten := totalIBSMonoReten + LResultado.grupoMonofasia.tributoSujeitoRetencao.valor;

   // -- gMonoRet
    qryNFE_D.FieldByName('QBC_MONO_RET').AsCurrency :=  LResultado.grupoMonofasia.tributoRetido.quantidade;
    qryNFE_D.FieldByName('ADREM_MONO_RET_IBS').AsCurrency := LResultado.grupoMonofasia.tributoRetido.aliquotaAdRem;
    qryNFE_D.FieldByName('VIBS_MONO_RET').AsCurrency :=  LResultado.grupoMonofasia.tributoRetido.valor;
    qryNFE_D.FieldByName('VCBS_MONO_RET').AsCurrency :=  LResultado.grupoMonofasia.tributoRetido.valor;
     totalIBSMonoRet := totalIBSMonoRet + LResultado.grupoMonofasia.tributoRetido.valor;
         totalCBSMonoRet := totalCBSMonoRet + LResultado.grupoMonofasia.tributoRetido.valor;

  //  -- gMonoDif
    qryNFE_D.FieldByName('PDIF_MONO_IBS').AsCurrency :=  LResultado.diferimentoIBSUF.pDif;
    qryNFE_D.FieldByName('VIBS_MONO_DIF').AsCurrency :=  LResultado.grupoMonofasia.tributoDiferido.valor;
    qryNFE_D.FieldByName('PDIF_MONO_CBS').AsCurrency :=  LResultado.diferimentoCBS.pDif;
    qryNFE_D.FieldByName('VCBS_MONO_DIF').AsCurrency :=  LResultado.grupoMonofasia.tributoDiferido.valor;


  //  -- Totais Monofasia do Item
    qryNFE_D.FieldByName('VTOT_IBSMONO_ITEM').AsCurrency := LResultado.vIBSMono;
    qryNFE_D.FieldByName('VTOT_CBSMONO_ITEM').AsCurrency := LResultado.vCBSMono;
   end;
   // -- ========== Estorno de Crédito (Tags: IBSCBS.gEstornoCred) ==========

    qryNFE_D.FieldByName('VIBS_ESTCRED').AsCurrency := LResultado.vIBSEstCred;
    qryNFE_D.FieldByName('VCBS_ESTCRED').AsCurrency := LResultado.vCBSEstCred;
     totalIBSEstCred := totalIBSEstCred + LResultado.vIBSEstCred;
     totalCBSEstCred := totalCBSEstCred + LResultado.vCBSEstCred;

   // -- ========== Crédito Presumido Operacional (Tags: IBSCBS.gCredPresOper) ==========
  if (LResultado.vCredPresCBS > 0) or (LResultado.vCredPresIBS > 0) then
  begin
    qryNFE_D.FieldByName('CCREDPRES').AsCurrency := 0;
    qryNFE_D.FieldByName('VBC_CREDPRES').AsCurrency := LResultado.vBC;
    qryNFE_D.FieldByName('PCREDPRES_CBS').AsCurrency := LResultado.tributacaoRegularCBS.aliquotaEfetiva;
    qryNFE_D.FieldByName('VCREDPRES_CBS').AsCurrency := LResultado.vCredPresCBS;
    qryNFE_D.FieldByName('VCREDPRES_COND_SUS_CBS').AsCurrency := LResultado.vCredPresCondSusCBS;
    totalCBSCredPres := totalCBSCredPres + LResultado.vCredPresCBS;
       totalCBSCredPresCondSus := totalCBSCredPresCondSus + LResultado.vCredPresCondSusCBS;


    qryNFE_D.FieldByName('PCREDPRES_IBS').AsCurrency := LResultado.tributacaoRegularIBSUF.aliquotaEfetiva;
    qryNFE_D.FieldByName('VCREDPRES_IBS').AsCurrency := LResultado.vCredPresIBS;
    qryNFE_D.FieldByName('VCREDPRES_COND_SUS_IBS').AsCurrency := LResultado.vCredPresCondSusIBS;
     totalvCredPres := totalvCredPres + LResultado.vCredPresIBS;
       totalCredPresCondSus := totalCredPresCondSus + LResultado.vCredPresCondSusIBS;
  end;
   // -- ========== Crédito Presumido ZFM (Tags: IBSCBS.gCredPresIBSZFM) ==========
   if GrupoTrib = ctCredPresZFM then
    qryNFE_D.FieldByName('VCREDPRES_IBSZFM').AsCurrency := LResultado.vCredPresIBS;

   // -- ========== Transferência de Crédito (Tags: IBSCBS.gTransfCred) ==========
   if GrupoTrib = ctTransfCredito then
   begin
    qryNFE_D.FieldByName('VTRANSFCRED_IBS').AsCurrency := LResultado.vCredPresIBS;
    qryNFE_D.FieldByName('VTRANSFCRED_CBS').AsCurrency := LResultado.vCredPresCBS;
   end;
 end;

end;

procedure TfrmFechaVenda.btnPedidoClick(Sender: TObject);
var
  PodeImpimir: Boolean;
  i: Integer;
begin
  PreVendaEdit := true;
  ClicouPedido := true;

  panelEnvioNFCE.visible := true;
  gifAguarde.Active := true;
  lbEnviando.Visible := false;
  lbFechandoDav.Visible := true;

  ProgressBar1.Position := 0;
  Sleep(200);

  ProgressBar1.Position := 25;
  Sleep(200);

  try

    dados.vEnviarSefa := 'N';
    TipoEmissao := 'OFF';
    btnPedido.Enabled := false;

    if dados.qryTerminalTIPOIMPRESSORA.Value = '1' then
      dmnfe.ImpressoraA4NFCe('NFCe')
    else
      dmnfe.ImpressoraBobina('NFCe');

    Application.ProcessMessages;

    if dados.qryTerminalUSAGAVETA.Value = 'S' then
    begin
      dmnfe.ACBrNFe.DANFE := dmnfe.ACBrNFeDANFeESCPOS1;
      dmnfe.aCBrPosPrinter1.AbrirGaveta;
    end;

    ProgressBar1.Position := 50;
    Sleep(200);

    PodeImpimir := true;

    if vImprime then
    begin
      PodeImpimir := Application.messageBox('Deseja Imprimir Pedido?',
        'Confirmação', mb_Yesno) = mrYes;
    end;

    if PodeImpimir then
    begin
      if dados.qryTerminalTIPOIMPRESSORA.Value = '1' then
      begin

        if not(qryVenda.State in dsEditModes) then
          qryVenda.Edit;

        qryVendaFORMA_PAGAMENTO.Value := Parcelas;
        qryVenda.Post;
        dados.Conexao.CommitRetaining;

        ImprimeA4;
      end;

      if dados.qryTerminalTIPOIMPRESSORA.Value = '2' then
      begin

        for i := 1 to dados.qryTerminalNVIAS.AsInteger do
          ImprimePedido;

        if dados.qryTerminalNVIAS.AsInteger = 1 then
        begin
          if dados.qryEmpresa.FieldByName('SEGUNDA_VIA_NFCE').AsString = 'S'
          then
            if Application.messageBox(Pwidechar('Deseja Imprimir Segunda Via'),
              'Confirmação', mb_Yesno) = mrYes then
              ImprimePedido;
        end;
        ImprimeTicket;

      end;
    end;

    ProgressBar1.Position := 75;
    Sleep(200);

    ProgressBar1.Position := 100;
    Sleep(200);

    FinalizaPedido;

    DebitaCashback;

    CalculaCashBack(qryVendaCODIGO.AsInteger);

    if total_cashback_venda > 0 then
    begin
      frxCashbackCoupon.PrintOptions.Printer :=
        dados.qryTerminalIMPRESSORA_NFCE.AsString;
      frxCashbackCoupon.Variables.Variables['Valor'] :=
        QuotedStr(FormatFloat('R$#,##0.00', total_cashback_venda));
      frxCashbackCoupon.PrepareReport(true);
      frxCashbackCoupon.PrintOptions.ShowDialog := false;
      frxCashbackCoupon.Print;
    end;

  finally
    panelEnvioNFCE.visible := false;
    gifAguarde.Active := false;

    ClicouPedido := false;
    btnPedido.Enabled := true;
  end;
end;

procedure TfrmFechaVenda.RatearDesconto;
var
  TSoma, TDif, TPercentual: Extended;
  TSomaOutro, TDifOutro: Extended;
  ValorDesconto, ValorAcrescimo: Extended;
  MaiorItem: Extended;
begin

  TSoma := 0;
  TSomaOutro := 0;
  ValorDesconto := 0;
  ValorAcrescimo := 0;
  qryItem.First;

  while not qryItem.Eof do
  begin

    TPercentual := qryItemVALOR_ITEM.AsFloat / qryVendaSUBTOTAL.AsFloat;

    ValorDesconto := SimpleRoundTo(TPercentual * qryVendaDESCONTO.AsFloat, -2);

    ValorAcrescimo := SimpleRoundTo
      (TPercentual * qryVendaACRESCIMO.AsFloat, -2);

    dados.qryExecute.Close;
    dados.qryExecute.SQL.Clear;
    dados.qryExecute.SQL.Text :=
      'update VENDAS_DETALHE set VDESCONTO=:DESCONTO, ACRESCIMO=:ACRESCIMO, TOTAL=:TOTAL WHERE CODIGO=:COD';
    dados.qryExecute.Params[0].Value := ValorDesconto;
    dados.qryExecute.Params[1].Value := ValorAcrescimo;
    dados.qryExecute.Params[2].Value := qryItemVALOR_ITEM.AsFloat -
      ValorDesconto + ValorAcrescimo;
    dados.qryExecute.Params[3].Value := qryItemCODIGO.Value;
    dados.qryExecute.ExecSQL;

    dados.Conexao.CommitRetaining;

    TSoma := TSoma + SimpleRoundTo(ValorDesconto, -2);
    TSomaOutro := TSomaOutro + SimpleRoundTo(ValorAcrescimo, -2);
    qryItem.Next;
  end;

  qryItem.Close;
  qryItem.Open;

  qryVenda.Refresh;

  TDif := SimpleRoundTo(qryVendaDESCONTO.AsFloat - TSoma, -2);
  TDifOutro := SimpleRoundTo(qryVendaACRESCIMO.AsFloat - TSomaOutro, -2);
  // desconto

  dados.qryConsulta.Close;
  dados.qryConsulta.SQL.Clear;
  dados.qryConsulta.SQL.add
    ('select first 1 codigo, coalesce(max(total),0) total from vendas_detalhe');
  dados.qryConsulta.SQL.add('where fkvenda=:cod');
  dados.qryConsulta.SQL.add('group by 1');
  dados.qryConsulta.SQL.add('order by 2 desc');
  dados.qryConsulta.Params[0].Value := qryItemFKVENDA.Value;
  dados.qryConsulta.Open;

  MaiorItem := dados.qryConsulta.Fields[0].AsInteger;

  if TDif <> 0 then
  begin

    dados.qryExecute.Close;
    dados.qryExecute.SQL.Clear;
    dados.qryExecute.SQL.Text :=
      'update VENDAS_DETALHE set VDESCONTO= VDESCONTO + :DESCONTO WHERE CODIGO=:COD';
    dados.qryExecute.Params[0].Value := TDif;
    dados.qryExecute.Params[1].Value := MaiorItem;
    dados.qryExecute.ExecSQL;
    dados.Conexao.CommitRetaining;
  end;

  if TDifOutro <> 0 then
  begin
    dados.qryExecute.Close;
    dados.qryExecute.SQL.Clear;
    dados.qryExecute.SQL.Text :=
      'update VENDAS_DETALHE set ACRESCIMO= ACRESCIMO + :ACRESCIMO WHERE CODIGO=:COD';
    dados.qryExecute.Params[0].Value := TDifOutro;
    dados.qryExecute.Params[1].Value := MaiorItem;
    dados.qryExecute.ExecSQL;
    dados.Conexao.CommitRetaining;
  end;

  qryItem.Refresh;
end;

procedure TfrmFechaVenda.RegistrarRecebimentoCliente(CodReceber, CodCliente: Integer; Valor: Double);
var
  qry: TFDQuery;
  codRecebimento: Integer;
begin
  qry := TFDQuery.Create(nil);
  try
    qry.Connection := Dados.Conexao;

    codRecebimento := dados.Numerador('CRRECEBIMENTO', 'CODIGO', 'N', '', '');
    qry.SQL.Text :=
                        'INSERT INTO CRRECEBIMENTO ( ' +
                        ' CODIGO, FKCLIENTE, FKRECEBER, DATA, VALOR_PARCELA, PERC_JUROS, JUROS, ' +
                        ' PERC_DESCONTO, DESCONTO, VALOR_RECEBIDO, FKPLANO, FKUSUARIO, FKKEMPRESA, ' +
                        ' FKCONTA, FK_FORMA_PGTO, ID_SUBCAIXA, FKLOTE, HISTORICO) ' +
                        ' VALUES (:CODIGO, :FKCLIENTE, :FKRECEBER, :DATA, :VALOR_PARCELA, :PERC_JUROS, :JUROS, ' +
                        ' :PERC_DESCONTO, :DESCONTO, :VALOR_RECEBIDO, :FKPLANO, :FKUSUARIO, :FKKEMPRESA, ' +
                        ' :FKCONTA, :FK_FORMA_PGTO, :ID_SUBCAIXA, :FKLOTE, :HISTORICO)';


    qry.ParamByName('CODIGO').AsInteger          := codRecebimento;
    qry.ParamByName('FKCLIENTE').AsInteger       := CodCliente;
    qry.ParamByName('FKRECEBER').AsInteger       := CodReceber;
    qry.ParamByName('DATA').AsDate               := Date;
    qry.ParamByName('VALOR_PARCELA').AsFloat     := Valor;
    qry.ParamByName('PERC_JUROS').AsFloat        := 0;
    qry.ParamByName('JUROS').AsFloat             := 0;
    qry.ParamByName('PERC_DESCONTO').AsFloat     := 0;
    qry.ParamByName('DESCONTO').AsFloat          := 0;
    qry.ParamByName('VALOR_RECEBIDO').AsFloat    := Valor;
    qry.ParamByName('FKPLANO').AsInteger         := 10;
    qry.ParamByName('FKUSUARIO').AsInteger       := dados.idUsuario;
    qry.ParamByName('FKKEMPRESA').AsInteger      := qryVendaFKEMPRESA.AsInteger;
    qry.ParamByName('FKCONTA').AsInteger         := qryVendaFK_CAIXA.AsInteger;
    qry.ParamByName('FK_FORMA_PGTO').AsInteger   := 14;
    qry.ParamByName('ID_SUBCAIXA').AsInteger     := dados.vidLote;
    qry.ParamByName('FKLOTE').AsInteger          := dados.vidLote;
    qry.ParamByName('HISTORICO').AsString        :=
    '|Pagamento via crédito venda: ' + qryVendaCODIGO.AsString;

    qry.ExecSQL;

    dados.Conexao.CommitRetaining;
  finally
    FreeAndNil(qry);
  end;
end;

procedure TfrmFechaVenda.removeErrosVenda(idVenda, Tipo: Integer);
var
  SQL: string;
  Qry: TFDQuery;
begin

  Case Tipo of

    0: // Remove detalhe da Nfce
      SQL := 'DELETE FROM NFCE_DETALHE WHERE FKVENDA = :id';
    1: // Remove cabeçalho da Nfce
      SQL := 'DELETE FROM NFCE_MASTER WHERE CODIGO = :id';
  end;

  Qry := TFDQuery.Create(nil);
  try
    try
      Qry.Connection := dados.Conexao;
      Qry.SQL.Clear;
      Qry.SQL.add(SQL);
      Qry.Params.ParamByName('id').AsInteger := idVenda;
      Qry.ExecSQL;
    Except
      on e: Exception do
        FazLogException(e, 'uFormapagamento', 'removeErrosVenda', 534);
    end;
  finally
    Qry.Free;
  end;
end;

procedure TfrmFechaVenda.RodapeImprimeItem(aCodigo: Integer);
var
  aImpressora: string;
begin
  qryItemImp.Close;
  qryItemImp.Params[0].Value := aCodigo;
  qryItemImp.Open;

  if dados.qryTerminalCAMINHO_BAR.AsString = dados.qryTerminalCAMINHO_COZINHA.AsString
  then
    aImpressora := dados.qryTerminalCAMINHO_BAR.Value
  else
  begin
    if qryItemImpTIPO_ALIMENTO.Value = 'C' then
    begin
      aImpressora := dados.qryTerminalCAMINHO_COZINHA.Value;
    end;
    if qryItemImpTIPO_ALIMENTO.Value = 'B' then
    begin
      aImpressora := dados.qryTerminalCAMINHO_BAR.Value;
    end;
    // end;

    MemoItem.Lines.add('</linha_dupla>');
    MemoItem.Lines.add('</corte>');

    UpdateItem(qryItemImpCODIGO.AsInteger);
  end;
  if DMImpressao.aCBrPosPrinter1.Ativo then
    DMImpressao.ImprimeTexto(MemoItem.Lines.Text)
  else
    ShowMessage('Erro ao imprimir!');

end;

procedure TfrmFechaVenda.SalvarPersonaliacao;
var
  Fonte, Botoes, Panels, Titulos: TColor;
begin
  dados.qryEmpresa.Refresh;
  // Cores Interface
  Panels := StringToColor(dados.qryEmpresaCOR_PDV.AsString);
  // Cor Fontes
  Botoes := StringToColor(dados.qryEmpresaCOR_BOTOES.AsString);

  // Cor Titulos
  Titulos := StringToColor(dados.qryEmpresaCOR_TITULO.AsString);

  // Cor
  Fonte := StringToColor(dados.qryEmpresaCOR_FONTES.AsString);

  // Personalizar. Panels
  pnFormaPgto.Color := RGB(GetRValue(Panels), GetGValue(Panels),
    GetBValue(Panels));
  Panel2.Color := RGB(GetRValue(Panels), GetGValue(Panels), GetBValue(Panels));
  Panel14.Color := RGB(GetRValue(Panels), GetGValue(Panels), GetBValue(Panels));
  pnACrescimo.Color := RGB(GetRValue(Panels), GetGValue(Panels),
    GetBValue(Panels));
  pnmensagemtef.Color := RGB(GetRValue(Panels), GetGValue(Panels),
    GetBValue(Panels));

  // Fontes EDITS.
  labFormaForma.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  labValorPgto.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label1.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label2.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label8.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label21.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label3.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label20.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  DBText8.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  DBText1.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  DBText9.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label15.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label10.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  Label19.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  DBText10.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));
  edtVlRestante.Font.Color := RGB(GetRValue(Fonte), GetGValue(Fonte),
    GetBValue(Fonte));

  // Titulos
  Label16.Font.Color := RGB(GetRValue(Titulos), GetGValue(Titulos),
    GetBValue(Titulos));
  labTroco.Font.Color := RGB(GetRValue(Titulos), GetGValue(Titulos),
    GetBValue(Titulos));
  DBText2.Font.Color := RGB(GetRValue(Titulos), GetGValue(Titulos),
    GetBValue(Titulos));

end;

{procedure TfrmFechaVenda.SalvarXMLIndependente(const ANFeID: Integer;
  const AEtiqueta: string);
var
  Q: TFDQuery;
  XMLTxt: string;

  function NewQry: TFDQuery;
  begin
    Result := TFDQuery.Create(nil);
    Result.Connection := Dados.Conexao;
  end;
begin
  if (ACBrNFe1.NotasFiscais.Count = 0) or (ACBrNFe1.NotasFiscais.Items[0] = nil) then
    Exit;

  XMLTxt := ACBrNFe1.NotasFiscais.Items[0].XML;
  if XMLTxt = '' then
  begin
    ACBrNFe1.NotasFiscais.Items[0].GerarXML;
    XMLTxt := ACBrNFe1.NotasFiscais.Items[0].XML;
  end;

  Q := NewQry;
  try
    Q.SQL.Text := 'UPDATE NFE_MASTER SET XML = :XML WHERE CODIGO = :ID';
    Q.ParamByName('XML').AsString := XMLTxt;
    Q.ParamByName('ID').AsInteger := ANFeID;

    if not Dados.Conexao.InTransaction then
      Dados.Conexao.StartTransaction;
    Q.ExecSQL;
    Dados.Conexao.Commit;
  finally
    Q.Free;
  end;

end;
}
procedure TfrmFechaVenda.CarregaImagem;
begin

  // if not dados.qryParametro.Active then
  // dados.qryParametro.Open;
  //
  // if FileExists(dados.qryParametro.FieldByName('CAMINHO_LOGO_FPG').AsString)
  // then
  // begin
  // ImageFpg.Picture.LoadFromFile
  // (dados.qryParametro.FieldByName('CAMINHO_LOGO_FPG').AsString);
  // Label8.Visible := False;
  // end
  // else
  // Label8.Visible := True;

end;

procedure TfrmFechaVenda.ImageFpgDblClick(Sender: TObject);
begin
  // if dados.qryParametroBLOQUEAR_PERSONALIZACAO.Value = 'S' then
  // exit;
  //
  // OpenPicture.Execute;
  // if Trim(OpenPicture.FileName) <> '' then
  // begin
  //
  // dados.qryParametro.Edit;
  // dados.qryParametro.FieldByName('CAMINHO_LOGO_FPG').AsString :=
  // OpenPicture.FileName;
  // dados.qryParametro.Post;
  // dados.Conexao.CommitRetaining;

  // CarregaImagem;

  // end;

end;

procedure TfrmFechaVenda.ImportaPedidoNFE;
var
  i: Integer;
  LFaturamento: TFaturamento;
  id_nfe: Integer;
   LTipoOperacao: TTipoOperacao;
begin
  TotalIS := 0;TotalBCIBSCBS := 0;TotalIBS  := 0;TotalvCredPres := 0;
        TotalCredPresCondSus  := 0; TotalDifUF := 0; TotalDevTribUF := 0; TotalIBSUF := 0;
        TotalIBSMun := 0; TotalDifMun := 0; TotalDevTribMun := 0;
        TotalCBSDif := 0;  TotalCBSDevTrib := 0; TotalCBS := 0; TotalCBSCredPres := 0;TotalCBSCredPresCondSus := 0;
        TotalIBSMono := 0;TotalCBSMono := 0;TotalIBSMonoReten := 0; TotalCBSMonoReten := 0;TotalIBSMonoRet := 0;
        TotalCBSMonoRet := 0; TotalIBSEstCred := 0; TotalCBSEstCred := 0; TotalIBSCBSISNF := 0;


  {LFaturamento := TFaturamento.Create(
                    qryVendaFKEMPRESA.AsInteger,
                    dados.qryTerminal.FieldByName('SERIE').AsInteger, Dados.Conexao);   }

  try
    try
      qryItem.DisableControls;
      qryItem.Close;
      qryItem.Open;

      dados.qryCFOP_Custom.Close;
      dados.qryCFOP_Custom.Open;

      if qryNFE_M.IsEmpty then
      begin
        qryNFE_M.Insert;
        qryNFE_MSERIE.Value := dados.qryTerminalSERIE.Value;

        qryNFE_MMOVIMENTO.Value := 'S';

        dados.qryCFOP_Custom.Edit;
        dados.qryCFOP_CustomSEQUENCIA.AsInteger := dados.qryCFOP_CustomSEQUENCIA.AsInteger + 1;
        dados.qryCFOP_Custom.Post;

        qryNFE_MCFOP.AsInteger := Dados.qryCFOP_Customcfop.asinteger;
        qryNFE_MSERIE.AsInteger := Dados.qryCFOP_Customserie.asinteger;
        qryNFE_MNUMERO.AsInteger := dados.qryCFOP_Customsequencia.asinteger;

        qryNFE_MCODIGO.Value := dados.Numerador('NFE_MASTER', 'CODIGO', 'N', '', '');

        //qryNFE_MNUMERO.AsInteger := LFaturamento.GerarNumNF(tpNFe);

        qryNFE_MCNF.AsString := IntToStr(GerarCodigoDFe(qryNFE_MNUMERO.Value));

        qryNFE_MMODELO.Value := '55';

        qryNFE_MSITUACAO.Value := '1'; // Em Digitação

        qryNFE_MFKVENDA.Value := qryVendaCODIGO.Value;
      end
      else
         qryNFE_M.Edit;

      id_nfe := qryNFE_MCODIGO.AsInteger;

      qryNFE_MFKEMPRESA.Value := qryVendaFKEMPRESA.Value;
      qryNFE_MDATA_EMISSAO.Value := DATE;
      qryNFE_MDATA_SAIDA.Value := DATE;
      qryNFE_MDINHEIRO.AsFloat := qryVendaDINHEIRO.AsFloat;

      qryNFE_MOBSFISCO.Value := qryVendaOBSERVACOES.Value;

      if qryNFE_MID_CLIENTE.IsNull then
        qryNFE_MID_CLIENTE.Value := qryVendaID_CLIENTE.Value;

      qryNFE_MFK_USUARIO.Value := qryVendaFK_USUARIO.Value;
      qryNFE_MFK_CAIXA.Value := dados.idCaixa;

      qryNFE_MSERIE.Value := dados.qryTerminalSERIE.Value;
      qryNFE_MFK_VENDEDOR.Value := qryVendaFK_VENDEDOR.Value;


      qryNFE_MSUBTOTAL.AsFloat := qryVendaSUBTOTAL.AsFloat;
      qryNFE_MOUTROS.AsFloat := qryVendaACRESCIMO.AsFloat;
      qryNFE_MDESCONTO.AsFloat := qryVendaDESCONTO.AsFloat;

      qryNFE_MTOTAL.AsFloat := qryVendaSUBTOTAL.AsFloat -
        qryVendaDESCONTO.AsFloat + qryVendaACRESCIMO.AsFloat;

      qryNFE_MTIPO_DESCONTO.Value := qryVendaTIPO_DESCONTO.Value;
      qryNFE_MTROCO.AsFloat := qryVendaTROCO.AsFloat;

      qryNFE_M.Post;

      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text := 'delete from nfe_detalhe where fknfe=:fk';
      dados.qryExecute.Params[0].Value := qryNFE_MCODIGO.Value;
      dados.qryExecute.ExecSQL;

      i := 1;
      qryItem.First;
      while not qryItem.Eof do
      begin
        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          qryProduto.Close;
          if qryItemID_PRODUTO_SIMILAR.IsNull then
            qryProduto.Params[0].Value := qryItemID_PRODUTO.Value
          else
            qryProduto.Params[0].Value := qryItemID_PRODUTO_SIMILAR.Value;
          qryProduto.Open;
        end
        else
        begin
          qryProduto.Close;
          qryProduto.Params[0].Value := qryItemID_PRODUTO.Value;
          qryProduto.Open;
        end;

        qryNFE_D.Insert;

        qryNFE_DCODIGO.Value := dados.Numerador('NFE_DETALHE', 'CODIGO', 'N', '', '');

        qryNFE_DFKNFE.Value := qryNFE_MCODIGO.Value;

        qryNFE_DGERA_ES.AsString := 'S';

        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          if qryItemID_PRODUTO_SIMILAR.IsNull then
            qryNFE_DID_PRODUTO.Value := qryItemID_PRODUTO.Value
          else
            qryNFE_DID_PRODUTO.Value := qryItemID_PRODUTO_SIMILAR.Value
        end
        else
          qryNFE_DID_PRODUTO.Value := qryItemID_PRODUTO.Value;

        QRYNFE_DDESCRICAO.Value := qryProdutoDESCRICAO.Value;
        QRYNFE_DUNIDADE_TRIBUTARIA.Value := qryProdutoUNIDADE_TRIBUTARIA.Value;
        qryNFE_DITEM.Value := i;
        qryNFE_DCOD_BARRA.Value := qryProdutoCODBARRA.Value;
        qryNFE_DNCM.Value := qryProdutoNCM.Value;
        qryNFE_DCFOP.Value := qryProdutoCFOP.Value;
        qryNFE_DCST.Value := qryProdutoCSTICMS.Value;
        qryNFE_DCST_PIS.Value := qryProdutoCSTS.Value;
        qryNFE_DCST_COFINS.Value := qryProdutoCSTS.Value;
        qryNFE_DCSOSN.Value := qryProdutoCSOSN.Value;
        qryNFE_DCEST.Value := qryProdutoCEST.Value;
        qryNFE_DTIPO.Value := qryProdutoTIPO.Value;
        qryNFE_DUNIDADE.Value := qryProdutoUNIDADE.Value;
        qryNFE_DADREMICMS.AsFloat := qryProdutoADREMICMS.AsFloat;
        qryNFE_DCALCULA_CST.AsString := '';
        qryNFE_DTOTAL_VICMSMONORET.AsFloat := 0;



        QRYNFE_DTOTAL.AsFloat := qryItemTOTAL.AsFloat;



        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          if qryItemID_PRODUTO_SIMILAR.IsNull then
            qryNFE_DQTD.Value := qryItemQTD.AsFloat
          else
            qryNFE_DQTD.Value := 1;
        end
        else
          qryNFE_DQTD.Value := qryItemQTD.AsFloat;

        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          if qryItemID_PRODUTO_SIMILAR.IsNull then
            qryNFE_DPRECO.AsFloat := qryItemPRECO.AsFloat
          else
            qryNFE_DPRECO.AsFloat := qryItemVALOR_ITEM.AsFloat;
        end
        else
          qryNFE_DPRECO.AsFloat := qryItemPRECO.AsFloat;

        if qryNFE_DQTD.Value > 0 then
          qryNFE_DPRECO.AsFloat := SimpleRoundTo(qryNFE_DTOTAL.AsFloat / qryNFE_DQTD.AsFloat, -6)
        else
          qryNFE_DPRECO.Value := 0;

        qryNFE_DDESCONTO.AsFloat := qryItemVDESCONTO.AsFloat;
        qryNFE_DOUTROS.AsFloat := qryItemACRESCIMO.AsFloat;

        // --- Cálculos de Impostos (Simples vs Normal) ---
        if dados.qryEmpresaCRT.Value = 1 then // Simples Nacional
        begin
          qryNFE_DALIQ_ICMS.AsFloat := 0;
          qryNFE_DBASE_ICMS.AsFloat := 0;
          qryNFE_DVALOR_ICMS.AsFloat := 0;
        end
        else
        begin
          qryNFE_DALIQ_ICMS.AsFloat := qryProdutoALIQ_ICM.Value;
          qryNFE_DBASE_ICMS.AsFloat := 0;
          if qryNFE_DALIQ_ICMS.AsFloat > 0 then
            qryNFE_DBASE_ICMS.AsFloat := qryItemTOTAL.AsFloat;

          qryNFE_DVALOR_ICMS.AsFloat :=
            SimpleRoundTo((qryProdutoALIQ_ICM.AsFloat * qryItemTOTAL.AsFloat) / 100, -2);
        end;


        qryNFE_DALIQ_COFINS_ICMS.AsFloat := qryProdutoALIQ_COF.Value;
        qryNFE_DBASE_COFINS_ICMS.AsFloat := 0;
        if qryNFE_DALIQ_COFINS_ICMS.AsFloat > 0 then
          qryNFE_DBASE_COFINS_ICMS.AsFloat := qryItemTOTAL.AsFloat;

        qryNFE_DVALOR_COFINS_ICMS.AsFloat :=
          SimpleRoundTo((qryProdutoALIQ_COF.AsFloat * qryItemTOTAL.AsFloat / 100), -2);

        qryNFE_DALIQ_PIS_ICMS.Value := qryProdutoALIQ_PIS.Value;
        qryNFE_DBASE_PIS_ICMS.Value := 0;
        if qryNFE_DALIQ_PIS_ICMS.Value > 0 then
          qryNFE_DBASE_PIS_ICMS.Value := qryItemTOTAL.AsFloat;

        qryNFE_DVALOR_PIS_ICMS.Value :=
          SimpleRoundTo((qryProdutoALIQ_PIS.Value * qryItemTOTAL.AsFloat / 100), -2);


        qryIBPT.Close;
        qryIBPT.Params[0].Value := qryProdutoNCM.Value;
        qryIBPT.Open;


        if qryProdutoNCM.AsString = '' then
        begin
          try
            frm_mensagem := tfrm_mensagem.Create(self);
            frm_mensagem.DadosMensagem('INCOSISTÊNCIA NO CADASTRO DO PRODUTO', qryProdutoDESCRICAO.AsString, 'NCM NÃO INFORMADO.', 1, qryProdutoCODIGO.AsInteger);
            frm_mensagem.ShowModal;
          finally
            if bResposta then Abort;
          end;
        end;

        if qryIBPT.IsEmpty then
        begin
          try
            frm_mensagem := tfrm_mensagem.Create(self);
            frm_mensagem.DadosMensagem('NCM DO PRODUTO', qryProdutoDESCRICAO.AsString, 'NCM NÃO CONSTA NA BASE DA SEFAZ.', 1, qryProdutoCODIGO.AsInteger);
            frm_mensagem.ShowModal;
          finally
            if bResposta then Abort;
          end;
        end;

        qryNFE_DTRIB_MUN.AsFloat :=
          SimpleRoundTo((StrToFloat(stringreplace(qryIBPTMUNICIPAL.Value, '.', ',', [])) * qryItemTOTAL.AsFloat) / 100, -2);
        qryNFE_DTRIB_EST.AsFloat :=
          SimpleRoundTo((StrToFloat(stringreplace(qryIBPTESTADUAL.Value, '.', ',', [])) * qryItemTOTAL.AsFloat) / 100, -2);
        qryNFE_DTRIB_FED.AsFloat :=
          SimpleRoundTo((StrToFloat(stringreplace(qryIBPTNACIONALFEDERAL.Value, '.', ',', [])) * qryItemTOTAL.AsFloat) / 100, -2);
        qryNFE_DTRIB_IMP.AsFloat :=
          SimpleRoundTo((StrToFloat(stringreplace(qryIBPTIMPORTADOSFEDERAL.Value, '.', ',', [])) * qryItemTOTAL.AsFloat) / 100, -2);

       IntegraReforma(qryProdutoNCM.Value, Dados.qryEmpresaUF.AsString,Dados.qryEmpresaID_CIDADE.AsInteger,qryItemTOTAL.AsFloat, Date, LTipoOperacao, qryProdutoCFOP.Value);



        qryNFE_D.Post;
        dados.Conexao.CommitRetaining;

        i := i + 1;
        qryItem.Next;
      end;

      if Assigned(qrySomaNFE) then
      begin
          qrySomaNFE.Close;
          qrySomaNFE.Params[0].Value := qryNFE_MCODIGO.Value;
          qrySomaNFE.Open;

          qryNFE_M.Edit;

          qryNFE_MSUBTOTAL.Value := SimpleRoundTo(qrySomaNFESUBTOTAL.AsFloat, -2);
          qryNFE_MDESCONTO.Value := SimpleRoundTo(qrySomaNFEDESCONTO.AsFloat, -2);
          qryNFE_MTOTAL_DESONERACAO.Value := SimpleRoundTo(qrySomaNFEDESONERACAO.AsFloat, -2);

          qryNFE_MFRETE.Value    := SimpleRoundTo(qrySomaNFEFRETE.AsFloat, -2);
          qryNFE_MSEGURO.Value   := SimpleRoundTo(qrySomaNFESEGURO.AsFloat, -2);
          qryNFE_MDESPESAS.Value := SimpleRoundTo(qrySomaNFEDESPESAS.AsFloat, -2);
          qryNFE_MOUTROS.Value   := 0;

          if dados.qryEmpresaCRT.Value = 1 then
          begin
            qryNFE_MBASEICMS.Value := 0;
            qryNFE_MTOTALICMS.Value := 0;
          end
          else
          begin
            qryNFE_MBASEICMS.Value  := SimpleRoundTo(qrySomaNFEBICMS.AsFloat, -2);
            qryNFE_MTOTALICMS.Value := SimpleRoundTo(qrySomaNFEVLICMS.AsFloat, -2);
          end;

          qryNFE_MBASE_IPI.Value  := SimpleRoundTo(qrySomaNFEBIPI.AsFloat, -2);
          qryNFE_MTOTAL_IPI.Value := SimpleRoundTo(qrySomaNFEVLIPI.AsFloat, -2);

          qryNFE_MBASEICMSPIS.Value      := SimpleRoundTo(qrySomaNFEBPIS.AsFloat, -2);
          qryNFE_MTOTALICMSPIS.Value     := SimpleRoundTo(qrySomaNFEVLPIS.AsFloat, -2);
          qryNFE_MBASEICMSCOF.Value      := SimpleRoundTo(qrySomaNFEBCOFINS.AsFloat, -2);
          qryNFE_MTOTALICMSCOFINS.Value  := SimpleRoundTo(qrySomaNFEVLCOF.AsFloat, -2);

          qryNFE_MBASE_ICMS_ST.Value  := SimpleRoundTo(qrySomaNFEBASE_ICMS_ST.AsFloat, -2);
          qryNFE_MVALOR_ICMS_ST.Value := SimpleRoundTo(qrySomaNFEVALOR_ICMS_ST.AsFloat, -2);

          qryNFE_MTOTAL_FCP.Value    := SimpleRoundTo(qrySomaNFEvFCP.AsFloat, -2);
          qryNFE_MTOTAL_FCP_ST.Value := SimpleRoundTo(qrySomaNFEvFCPST.AsFloat, -2);

          qryNFE_MVFCPUFDEST.Value   := SimpleRoundTo(qrySomaNFEvFCPUFDest.AsFloat, -2);
          qryNFE_MVICMSUFDEST.Value  := SimpleRoundTo(qrySomaNFEvICMSUFDest.AsFloat, -2);
          qryNFE_MVICMSUFREMET.Value := SimpleRoundTo(qrySomaNFEvICMSUFRemet.AsFloat, -2);

          qryNFE_MTRIB_MUN.Value := SimpleRoundTo(qrySomaNFETMUN.AsFloat, -2);
          qryNFE_MTRIB_EST.Value := SimpleRoundTo(qrySomaNFETEST.AsFloat, -2);
          qryNFE_MTRIB_FED.Value := SimpleRoundTo(qrySomaNFETFED.AsFloat, -2);
          qryNFE_MTRIB_IMP.Value := SimpleRoundTo(qrySomaNFETIMP.AsFloat, -2);

          qryNFE_MQVOL.AsInteger  := qrySomaNFEQTDE.AsInteger;
          qryNFE_MPESOB.Value     := qrySomaNFEPESO_B.AsFloat;
          qryNFE_MPESOL.Value     := qrySomaNFEPESO_L.AsFloat;

          qryNFE_MBASEISS.Value  := 0;
          qryNFE_MTOTALISS.Value := 0;

          qryNFE_MTOTAL.Value :=
              qrySomaNFESUBTOTAL.AsFloat
            - qrySomaNFEDESCONTO.AsFloat
            - qrySomaNFEDESONERACAO.AsFloat
            + qrySomaNFEVALOR_ICMS_ST.AsFloat
            + qrySomaNFEFRETE.AsFloat
            + qrySomaNFESEGURO.AsFloat
            + qrySomaNFEDESPESAS.AsFloat
            + qrySomaNFEVLIPI.AsFloat
            + qrySomaNFEvFCPST.AsFloat; // O FCP ST soma ao total da nota. O FCP normal geralmente já está no preço do produto ou IPI, valide conforme sua regra.

        totalizarReforma(TotalIS,TotalBCIBSCBS,TotalIBS ,TotalvCredPres,
        TotalCredPresCondSus , TotalDifUF, TotalDevTribUF, TotalIBSUF,
        TotalIBSMun, TotalDifMun, TotalDevTribMun,
        TotalCBSDif,  TotalCBSDevTrib, TotalCBS, TotalCBSCredPres,TotalCBSCredPresCondSus,
        TotalIBSMono,TotalCBSMono,TotalIBSMonoReten, TotalCBSMonoReten,TotalIBSMonoRet,
        TotalCBSMonoRet, TotalIBSEstCred, TotalCBSEstCred, TotalIBSCBSISNF,classtrib);

          qryNFE_M.Post;
      end;

    except
      on e: Exception do
      begin
         raise;
      end;
    end;

  finally
    qryItem.EnableControls;
    //FreeAndNil(LFaturamento);
  end;

  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.ImportaPedido;
var
  i: Integer;
  ii: integer;
  LFaturamento: TFaturamento;
  lMonitoramento: TStopwatch;
  lTempo: Double;

  qryTodosProdutos: TFDQuery;
  qryTodosIBPT: TFDQuery;
  //qryInsertItem: TFDQuery;

  lListaIDsProdutos: string;
  lListaNCMs: string;
  lParams: string;
begin
  //lMonitoramento := TStopwatch.StartNew;

  LFaturamento := TFaturamento.Create(
                    qryVendaFKEMPRESA.AsInteger,
                    dados.qryTerminal.FieldByName('SERIE').AsInteger, Dados.Conexao);
  qryTodosProdutos := TFDQuery.Create(nil);
  qryTodosIBPT := TFDQuery.Create(nil);
  //qryInsertItem := TFDQuery.Create(nil);
  try

    qryTodosProdutos.Connection := dados.Conexao;
    qryTodosIBPT.Connection := dados.Conexao;
    //qryInsertItem.Connection := dados.Conexao;

    {qryInsertItem.SQL.Text := 'INSERT INTO nfce_detalhe ( '+
        'codigo, fkvenda, id_produto, item, cod_barra, ncm, cfop,'+
        'cst, cst_pis, cst_cofins, csosn, cest, tipo, unidade,'+
        'adremicms, qtd, preco, valor_item, vdesconto, outros,' +
        'aliq_icms, base_icms, valor_icms, aliq_cofins_icms,'+
        'base_cofins_icms, valor_cofins_icms, aliq_pis_icms,'+
        'base_pis_icms, valor_pis_icms, base_iss, aliq_iss, valor_iss,'+
        'trib_mun, trib_est, trib_fed, trib_imp '+
        ') VALUES ('+
        ':codigo, :fkvenda, :id_produto, :item, :cod_barra, :ncm, :cfop,'+
        ':cst, :cst_pis, :cst_cofins, :csosn, :cest, :tipo, :unidade,'+
        ':adremicms, :qtd, :preco, :valor_item, :vdesconto, :outros,'+
        ':aliq_icms, :base_icms, :valor_icms, :aliq_cofins_icms,'+
        ':base_cofins_icms, :valor_cofins_icms, :aliq_pis_icms,'+
        ':base_pis_icms, :valor_pis_icms, :base_iss, :aliq_iss, :valor_iss,'+
        ':trib_mun, :trib_est, :trib_fed, :trib_imp)';}

    //qryInsertItem.Prepare;

    qryInsertItem.Close;

    dados.Conexao.StartTransaction;

    try
      qryItem.DisableControls;
      qryItem.Close;
      qryItem.Open;


      lListaIDsProdutos := '';
      lListaNCMs := '';
      qryItem.First;
      while not qryItem.Eof do
      begin
        if lListaIDsProdutos <> '' then
          lListaIDsProdutos := lListaIDsProdutos + ',';
        lListaIDsProdutos := lListaIdsProdutos + qryItemID_produto.AsString;
        qryItem.Next;
      end;

      qryTodosProdutos.SQL.Text :=
        ' select codigo, descricao, codbarra, ncm, cfop, csticms,'+
        ' csts, csosn, cest, tipo, unidade, adremicms, aliq_icm,'+
        ' aliq_cof, aliq_pis'+
        ' FROM produto'+
        ' WHERE codigo IN (' + lListaIDsProdutos + ')';
      qryTodosProdutos.Open;

      qryTodosProdutos.First;
      while not qryTodosProdutos.eof do
      begin
        if (qryTodosProdutos.FieldByName('ncm').AsString <> '') and
           (Pos(qryTodosProdutos.FieldByName('ncm').AsString, lListaNCMs)=0)then
        begin
          if lListaNCMs <> '' then
            lListaNCMs := lListaNCMs + ',';

          lListaNCMs := lListaNCMs + QuotedStr(qryTodosProdutos.FieldByName('ncm').AsString);
        end;
        qryTodosProdutos.Next;
      end;

      if lListaNCMs <> '' then
      begin
        qryTodosIBPT.SQL.Text :=
           ' SELECT codigo, municipal, estadual, nacionalfederal, importadosfederal'+
           '         FROM ibpt '+
           '        WHERE codigo IN (' + lListaNCMs + ')';
        qryTodosIBPT.Open;
      end;

      if dados.qryNFCE_M.IsEmpty then
      begin
        dados.qryNFCE_M.Insert;
        dados.qryNFCE_MSERIE.Value := dados.qryTerminalSERIE.Value;
        dados.qryNFCE_MCODIGO.Value := dados.Numerador('NFCE_MASTER', 'CODIGO',
          'N', '', '');

        dados.qryNFCE_M.FieldByName('NUMERO').AsInteger := LFaturamento.GerarNumNF(tpNFCe);

        dados.qryNFCE_MCNF.AsInteger := GerarCodigoDFe(dados.qryNFCE_MNUMERO.Value);

        dados.qryNFCE_MMODELO.Value := '65';
        if dados.qryVendasParametros.FieldByName('TIPO_APLICATIVO').Value = 'S' then
          dados.qryNFCE_MMODELO.Value := '59';

        dados.qryNFCE_MSITUACAO.Value := 'O';

        dados.qryNFCE_MFK_VENDA.Value := qryVendaCODIGO.Value;
      end
      else
         dados.qryNFCE_M.Edit;

        // Pegando o número da venda
        nNfce := dados.qryNFCE_MCODIGO.AsInteger;

      dados.qryNFCE_MFKEMPRESA.Value := qryVendaFKEMPRESA.Value;
      dados.qryNFCE_MDATA_EMISSAO.Value := DATE;
      dados.qryNFCE_MDATA_SAIDA.Value := DATE;
      dados.qryNFCE_MDINHEIRO.AsFloat := qryVendaDINHEIRO.AsFloat;
      dados.qryNFCE_MOBSERVACOES.Value := qryVendaOBSERVACOES.Value;
      if dados.qryNFCE_MID_CLIENTE.IsNull then
        dados.qryNFCE_MID_CLIENTE.Value := qryVendaID_CLIENTE.Value;
      dados.qryNFCE_MFK_USUARIO.Value := qryVendaFK_USUARIO.Value;
      dados.qryNFCE_MFK_CAIXA.Value := dados.idCaixa; // qryVendaFK_CAIXA.Value;
      dados.qryNFCE_MSERIE.Value := dados.qryTerminalSERIE.Value;
      dados.qryNFCE_MFK_VENDEDOR.Value := qryVendaFK_VENDEDOR.Value;
      dados.qryNFCE_MCPF_NOTA.Value := qryVendaCPF_NOTA.Value;
      dados.qryNFCE_MSUBTOTAL.AsFloat := qryVendaSUBTOTAL.AsFloat;
      dados.qryNFCE_MOUTROS.AsFloat := qryVendaACRESCIMO.AsFloat;
      dados.qryNFCE_MDESCONTO.AsFloat := qryVendaDESCONTO.AsFloat;
      dados.qryNFCE_MTOTAL.AsFloat := qryVendaSUBTOTAL.AsFloat -
        qryVendaDESCONTO.AsFloat + qryVendaACRESCIMO.AsFloat;
      dados.qryNFCE_MTIPO_DESCONTO.Value := qryVendaTIPO_DESCONTO.Value;
      dados.qryNFCE_MTROCO.AsFloat := qryVendaTROCO.AsFloat;
      dados.qryNFCE_M.Post;

      dados.qryExecute.Close;
      dados.qryExecute.SQL.Text := 'delete from nfce_detalhe where fkvenda=:fk';
      dados.qryExecute.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
      dados.qryExecute.ExecSQL;

      i := 1;
      qryItem.First;

      if not qryInsertItem.Active then
        qryInsertItem.Open;

      while not qryItem.Eof do
      begin
        if not qryTodosProdutos.Locate('codigo', qryItemID_PRODUTO.Value, []) then
        begin
          qryItem.Next;
          Continue;
        end;

        if (qryTodosProdutos.FieldByName('ncm').AsString <> '') and
           (not qryTodosIBPT.Locate('codigo', qryTodosProdutos.FieldByName('ncm').AsString, [])) then
        begin
          frm_mensagem := tfrm_mensagem.Create(self);
          try
            frm_mensagem.DadosMensagem('NCM DO PRODUTO',
              qryTodosProdutos.FieldByName('descricao').AsString,
              'NCM NÃO CONSTA NA BASE DA SEFAZ.', 1,
              qryTodosProdutos.FieldByName('codigo').AsInteger);
            frm_mensagem.ShowModal;
          finally
            if bResposta then
            begin
              frm_mensagem.Free;
              Abort;
            end;
          end;
        end;

        qryInsertItem.Insert;

        qryInsertItemCODIGO.AsInteger := dados.Numerador('NFCE_DETALHE', 'CODIGO', 'N', '', '');
        qryInsertItemFKVENDA.AsInteger := dados.qryNFCE_MCODIGO.Value;

        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          if qryItemID_PRODUTO_SIMILAR.IsNull then
            qryInsertItemID_PRODUTO.AsInteger := qryItemID_PRODUTO.AsInteger
          else
            qryInsertItemID_PRODUTO.AsInteger := qryItemID_PRODUTO_SIMILAR.AsInteger
        end
        else
        begin
          qryInsertItemID_PRODUTO.AsInteger := qryItemID_PRODUTO.AsInteger;
        end;

        qryInsertItemITEM.Value := i;
        qryInsertItemCOD_BARRA.AsString := qryTodosProdutos.FieldByName('codbarra').AsString;
        qryInsertItemNCM.AsString := qryTodosProdutos.FieldByName('ncm').AsString;
        qryInsertItemCFOP.AsString := qryTodosProdutos.FieldByName('cfop').AsString;
        qryInsertItemCST.AsString := qryTodosProdutos.FieldByName('csticms').AsString;
        qryInsertItemCST_PIS.AsString := qryTodosProdutos.FieldByName('csts').AsString;
        qryInsertItemCST_COFINS.Value := qryTodosProdutos.FieldByName('csts').AsString;
        qryInsertItemCSOSN.AsString := qryTodosProdutos.FieldByName('csosn').AsString;
        qryInsertItemCEST.AsString := qryTodosProdutos.FieldByName('cest').AsString;
        qryInsertItemTIPO.Value := Copy(qryTodosProdutos.FieldByName('tipo').AsString,1,1);
        qryInsertItemUNIDADE.AsString := qryTodosProdutos.FieldByName('unidade').AsString;

        if qryTodosProdutos.FieldByName('adremicms').IsNull then
          qryInsertItemADREMICMS.Value := 0
        else
          qryInsertItemADREMICMS.AsFloat := qryTodosProdutos.FieldByName('adremicms').AsFloat;

        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          if qryItemID_PRODUTO_SIMILAR.IsNull then
          begin
            if qryItemQTD.IsNull then
              qryInsertItemQTD.AsFloat := 0
            else
              qryInsertItemQTD.AsFloat := qryItemQTD.AsFloat;
          end
          else
            qryInsertItemQTD.AsFloat := 1;
        end
        else
          qryInsertItemQTD.AsFloat := qryItemQTD.AsFloat;

        if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
        begin
          if qryItemID_PRODUTO_SIMILAR.IsNull then
            qryInsertItemPRECO.AsCurrency := qryItemPRECO.AsCurrency
          else
            qryInsertItemPRECO.AsCurrency := qryItemVALOR_ITEM.AsCurrency
        end
        else
          qryInsertItemPRECO.AsCurrency := qryItemPRECO.AsCurrency;

        qryInsertItemVALOR_ITEM.AsCurrency := qryItemVALOR_ITEM.AsCurrency;
        qryInsertItemVDESCONTO.AsCurrency := qryItemVDESCONTO.AsCurrency;
        qryInsertItemOUTROS.AsCurrency := qryItemACRESCIMO.AsCurrency;

        if dados.qryEmpresaCRT.Value = 1 then // simples nacional
        begin
          qryInsertItemALIQ_ICMS.AsCurrency := 0;
          qryInsertItemBASE_ICMS.AsCurrency := 0;
          qryInsertItemVALOR_ICMS.AsCurrency := 0;
        end
        else
        begin
          qryInsertItemALIQ_ICMS.AsCurrency := qryTodosProdutos.FieldByName('aliq_icm').AsCurrency;
          qryInsertItemBASE_ICMS.AsCurrency := 0;

          if qryTodosProdutos.FieldByName('aliq_icm').AsCurrency > 0 then
            qryInsertItemBASE_ICMS.AsCurrency := qryItemTOTAL.AsCurrency;

          qryInsertItemVALOR_ICMS.AsCurrency :=
            SimpleRoundTo((qryTodosProdutos.FieldByName('aliq_icm').AsCurrency * qryItemTOTAL.AsCurrency) / 100, -2);
        end;

        qryInsertItemALIQ_COFINS_ICMS.AsCurrency := qryTodosProdutos.FieldByName('aliq_cof').AsCurrency;
        qryInsertItemBASE_COFINS_ICMS.AsCurrency := 0;

        if qryTodosProdutos.FieldByName('aliq_cof').AsCurrency > 0 then
          qryInsertItemBASE_COFINS_ICMS.AsCurrency := qryItemTOTAL.AsCurrency;

        qryInsertItemVALOR_COFINS_ICMS.AsCurrency :=
          SimpleRoundTo((qryTodosProdutos.FieldByName('aliq_cof').AsCurrency * qryItemTOTAL.AsCurrency / 100), -2);

        qryInsertItemALIQ_PIS_ICMS.AsCurrency := qryTodosProdutos.FieldByName('aliq_pis').AsCurrency;
        qryInsertItemBASE_PIS_ICMS.AsCurrency := 0;

        if qryTodosProdutos.FieldByName('aliq_pis').AsCurrency > 0 then
          qryInsertItemBASE_PIS_ICMS.AsCurrency := qryItemTOTAL.AsCurrency;

        qryInsertItemVALOR_PIS_ICMS.AsCurrency :=
          SimpleRoundTo((qryTodosProdutos.FieldByName('aliq_pis').AsCurrency * qryItemTOTAL.AsCurrency / 100), -2);

        qryInsertItemBASE_ISS.AsCurrency := 0;
        qryInsertItemALIQ_ISS.AsCurrency := 0;
        qryInsertItemVALOR_ISS.AsCurrency := 0;

        if qryTodosIBPT.RecordCount > 0 then
        begin
          qryInsertItemTRIB_MUN.AsCurrency :=
            SimpleRoundTo((StrToFloat(StringReplace(qryTodosIBPT.FieldByName('municipal').Value, '.', ',', [])) * qryItemTOTAL.AsCurrency) / 100, -2);

          qryInsertItemTRIB_EST.AsCurrency :=
            SimpleRoundTo((StrToFloat(StringReplace(qryTodosIBPT.FieldByName('estadual').Value, '.', ',', [])) * qryItemTOTAL.AsCurrency) / 100, -2);

          qryInsertItemTRIB_FED.AsCurrency :=
            SimpleRoundTo((StrToFloat(StringReplace(qryTodosIBPT.FieldByName('nacionalfederal').Value, '.', ',', [])) * qryItemTOTAL.AsCurrency) / 100, -2);

          qryInsertItemTRIB_IMP.AsCurrency :=
            SimpleRoundTo((StrToFloat(StringReplace(qryTodosIBPT.FieldByName('importadosfederal').Value, '.', ',', [])) * qryItemTOTAL.AsCurrency) / 100, -2);
        end
        else
        begin
          qryInsertItemTRIB_MUN.AsCurrency := 0;
          qryInsertItemTRIB_EST.AsCurrency := 0;
          qryInsertItemTRIB_FED.AsCurrency := 0;
          qryInsertItemTRIB_IMP.AsCurrency := 0;
        end;

        qryInsertItem.Post;

        i := i + 1;
        qryItem.Next;
      end;

      qrySomaNFCe.Close;
      qrySomaNFCe.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
      qrySomaNFCe.Open;

      id_nfce := dados.qryNFCE_MFK_VENDA.Value;

      dados.qryNFCE_M.Edit;

      if dados.qryEmpresaCRT.Value = 1 then
      begin // simples nacional
        dados.qryNFCE_MBASEICMS.Value := 0;
        dados.qryNFCE_MTOTALICMS.Value := 0;
      end
      else
      begin
        dados.qryNFCE_MBASEICMS.Value :=
          SimpleRoundTo(qrySomaNFCeBASE_ICMS.AsFloat, -2);
        dados.qryNFCE_MTOTALICMS.Value :=
          SimpleRoundTo(qrySomaNFCeVALOR_ICMS.AsFloat, -2);

      end;

      dados.qryNFCE_MBASEISS.Value :=
        SimpleRoundTo(qrySomaNFCeBASE_ISS.AsFloat, -2);
      dados.qryNFCE_MTOTALISS.Value :=
        SimpleRoundTo(qrySomaNFCeVALOR_ISS.AsFloat, -2);
      dados.qryNFCE_MBASEICMSPIS.Value :=
        SimpleRoundTo(qrySomaNFCeBASE_PIS_ICMS.AsFloat, -2);
      dados.qryNFCE_MTOTALICMSPIS.Value :=
        SimpleRoundTo(qrySomaNFCeVALOR_PIS_ICMS.AsFloat, -2);
      dados.qryNFCE_MBASEICMSCOF.Value :=
        SimpleRoundTo(qrySomaNFCeBASE_COF_ICMS.AsFloat, -2);
      dados.qryNFCE_MTOTALICMSCOFINS.Value :=
        SimpleRoundTo(qrySomaNFCeVALOR_COF_ICMS.AsFloat, -2);
      dados.qryNFCE_MTRIB_MUN.Value :=
        SimpleRoundTo(qrySomaNFCeTOTALMUN.AsFloat, -2);
      dados.QRYNFCE_MTRIB_IMP.Value :=
        SimpleRoundTo(qrySomaNFCeTOTALIMP.AsFloat, -2);
      dados.qryNFCE_MTRIB_EST.Value :=
        SimpleRoundTo(qrySomaNFCeTOTALEST.AsFloat, -2);
      dados.qryNFCE_MTRIB_FED.Value :=
        SimpleRoundTo(qrySomaNFCeTOTALFED.AsFloat, -2);
      dados.qryNFCE_MSUBTOTAL.Value :=
        SimpleRoundTo(qrySomaNFCeTOTAL.AsFloat, -2);
      dados.qryNFCE_MDESCONTO.Value :=
        SimpleRoundTo(qrySomaNFCeDESCONTOS.AsFloat, -2);
      dados.qryNFCE_MTOTAL.Value := qrySomaNFCeTOTAL.AsFloat -
        qrySomaNFCeDESCONTOS.AsFloat + qrySomaNFCeOUTROS.AsFloat;
      dados.qryNFCE_M.Post;

      dados.Conexao.Commit;

    except
      on e: Exception do
      begin
        if qryInsertItem.State in [dsInsert, dsEdit] then
          qryInsertItem.Cancel;
        ShowMessage(E.Message);
        dados.conexao.Rollback;
        removeErrosVenda(nNfce, 0);
        removeErrosVenda(nNfce, 1);
      end;
    end;
    qryItem.EnableControls;
  finally
    LFaturamento.Free;
    qryTodosProdutos.Free;
    qryTodosIBPT.Free;
  end;

  //lTempo := lMonitoramento.Elapsed.TotalMilliseconds;
  //ShowMessage(FloattoStr(lTempo));
end;

procedure TfrmFechaVenda.CalculaTroco;
var
  vTroco: Currency;
begin
  qrySomaFPG.Close;
  qrySomaFPG.Params[0].Value := qryVendaCODIGO.Value;
  qrySomaFPG.Open;

  vTroco := qrySomaFPGTOTAL.AsFloat - qryVendaTOTAL.AsFloat;

  if vTroco > 0 then
    labTroco.Caption := 'R$ ' + FormatFloat('#,##0.00', vTroco)
  else
    labTroco.Caption := 'R$ 0,00';

//  if qrySomaFPGDINHEIRO.AsFloat = 0 then
//    labTroco.Caption := 'R$ ' + '0,00'
//  else
//  begin
//    if (qrySomaFPGTOTAL.AsFloat - qryVendaTOTAL.AsFloat) > 0 then
//      labTroco.Caption := 'R$ ' + FormatFloat(',0.00', qrySomaFPGTOTAL.AsFloat -
//        qryVendaTOTAL.AsFloat);
//  end;

end;

procedure TfrmFechaVenda.LancaContaMovimento;
begin

  qryVenda.Refresh;

  if qryVendaSITUACAO.Value = 'F' then
  begin
    qryCMovimento.Close;
    qryCMovimento.Params[0].Value := qryVendaCODIGO.Value;
    qryCMovimento.Open;
    if qryCMovimento.IsEmpty then
      qryCMovimento.Insert
    else
      qryCMovimento.Edit;
    qryCMovimentoID_CONTA_CAIXA.Value := dados.idCaixa;
    qryCMovimentoID_USUARIO.Value := dados.idUsuario;
    qryCMovimentoHISTORICO.Value := 'REF.VENDA Nº' + qryVendaCODIGO.AsString;
    qryCMovimentoDATA.Value := DATE;
    qryCMovimentoHORA.Value := time;
    qryCMovimentoENTRADA.Value := qryVendaTOTAL.Value;
    qryCMovimentoTROCA.AsFloat := qryVendaTOTAL_TROCA.AsFloat;
    qryCMovimentoSAIDA.Value := 0;
    qryCMovimentoFKVENDA.Value := qryVendaCODIGO.Value;
    qryCMovimentoLOTE.Value := dados.Lote;
    qryCMovimento.Post;
  end;
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.FechaTef;
begin
  FrmTEF.TVenda(qryVendaCODIGO.AsInteger, TotalCartaoTEF, TotalTEF,
    dados.qryTerminalCOLUNAS.AsInteger);

  // FrmTEF.FinalizarVenda;

  // DMImpressao.ConfiguraImpressora('');
  FrmTEF.mImpressao.Lines.SaveToFile('C:\OBJETIVADSA\UNIQUE\tef.txt');

  // if DMImpressao.aCBrPosPrinter1.Ativo then
  // begin

  qryVendasFPG.Close;
  qryVendasFPG.Params[0].Value := qryVendaCODIGO.Value;
  qryVendasFPG.Open;

  { //Finaliza caso o valor total seja preenchido
    if qryVendasFPGTTOTAL.Value >= qryVendaTOTAL.AsFloat then
    begin
    btnTransmitirClick(self);
    end; }

  { pnmensagemtef.Visible := true;
    pnmensagemtef.Caption := 'Gerando comprovante da transação [ TEF ], aguarde!';
    Application.ProcessMessages;

    FrmTEF.FinalizarVenda;

    DMImpressao.ConfiguraImpressora('');
    DMImpressao.aCBrPosPrinter1.Buffer.Assign(FrmTEF.mImpressao.Lines);
    DMImpressao.aCBrPosPrinter1.Imprimir;

    pnmensagemtef.Visible := false;
    Application.ProcessMessages; }

  // end;
end;

procedure TfrmFechaVenda.FechaVenda(Tipo: string);
begin
  dados.qryUpdate.Close;
  dados.qryUpdate.SQL.Text :=
    'UPDATE VENDAS_MASTER SET SITUACAO=:SIT, FLAG_NFCE=:FLAG, TIPO=:TIPO, LOTE=:LOTE, NECF=:NECF WHERE CODIGO=:CODIGO';
  dados.qryUpdate.ParamByName('SIT').AsString := 'F';
  dados.qryUpdate.ParamByName('TIPO').AsString := 'V';
  dados.qryUpdate.ParamByName('FLAG').AsString := Tipo;
  dados.qryUpdate.ParamByName('LOTE').AsInteger := dados.Lote;
  dados.qryUpdate.ParamByName('NECF').AsInteger := dados.qryNFCE_MNUMERO.Value;
  dados.qryUpdate.ParamByName('CODIGO').AsInteger := qryVendaCODIGO.Value;
  dados.qryUpdate.ExecSQL;
  dados.Conexao.CommitRetaining;

  LancaContaMovimento;
  // CalculaCashBack(qryVendaCODIGO.AsInteger);
end;

procedure TfrmFechaVenda.edtPercentualAcrescimoExit(Sender: TObject);
begin
  if dados.qryEmpresaHABILITA_ACRESCIMO.Value = 'S' then
  begin
    if not(qryVenda.State in dsEditModes) then
      qryVenda.Edit;
    ZeraFPG;
    qryVendaACRESCIMO.AsFloat :=
      SimpleRoundTo((qryVendaSUBTOTAL.AsFloat *
      qryVendaPERCENTUAL_ACRESCIMO.AsFloat / 100), -2);

    if qryVendaPERCENTUAL_ACRESCIMO.AsFloat > 0 then
    begin
      if ((qryVendaFK_OS.AsInteger = 0) or (qryVendaFK_OS.IsNull)) and
        ((qryVendaFKORCAMENTO.AsInteger = 0) or (qryVendaFKORCAMENTO.IsNull))
      then
      begin
        qryVendaPERCENTUAL.AsFloat := 0;
        qryVendaDESCONTO.AsFloat := 0;
      end;
    end;

    AtualizaTotal;
    Gera;

  end;
end;

procedure TfrmFechaVenda.edtAcrescimoExit(Sender: TObject);
begin
  if dados.qryEmpresaHABILITA_ACRESCIMO.Value = 'S' then
  begin

    AtualizaTotal;
    ZeraFPG;
    if qryVendaSUBTOTAL.Value > 0 then
      qryVendaPERCENTUAL_ACRESCIMO.AsFloat :=
        SimpleRoundTo(((qryVendaACRESCIMO.AsFloat / qryVendaSUBTOTAL.AsFloat) *
        100), -2);

    if qryVendaACRESCIMO.AsFloat > 0 then
    begin
      if qryVendaPERCENTUAL_ACRESCIMO.AsFloat > 0 then
      begin
        if ((qryVendaFK_OS.AsInteger = 0) or (qryVendaFK_OS.IsNull)) and
          ((qryVendaFKORCAMENTO.AsInteger = 0) or (qryVendaFKORCAMENTO.IsNull))
        then
        begin
          qryVendaPERCENTUAL.AsFloat := 0;
          qryVendaDESCONTO.AsFloat := 0;
        end;
      end;
    end;

    if dados.TerminalCaixa then
    begin
      Gera;
      if PageControl1.ActivePageIndex = 0 then
      begin
        gdPagamentos.SelectedIndex := 1;
        DBCtrlGridCategoria.SetFocus;
        pnACrescimo.Visible := false;
      end;
    end;
  end;

  qryVendasFPG.Refresh;
  MostraPainelFuncoes;
end;

function TfrmFechaVenda.GetBandeira(ABandeira: string): TpcnBandeiraCartao;
begin
  case StrToInt(ABandeira) of
    1: Result := bcVisa;
    2: Result := bcMasterCard;
    3: Result := bcAmericanExpress;
    4: Result := bcSorocred;
    5: Result := bcDinersClub;
    6: Result := bcElo;
    7: Result := bcHipercard;
    8: Result := bcAura;
    9: Result := bcCabal;
    99: Result := bcOutros;
  else
    raise Exception.Create('Bandeira não tratada');
  end;
end;

procedure TfrmFechaVenda.GetCliente;
begin

  if (qryVenda.State in dsEditModes) then
    qryVenda.Edit;

  if not qryCliente.IsEmpty then
  begin
    qryVendaID_CLIENTE.AsInteger := qryClienteCODIGO.AsInteger;
    qryVendaNOME.AsString := qryClienteRAZAO.AsString;

  end
  else
  begin
    raise Exception.Create('Pessoa não foi encontrada!');
    qryVendaID_CLIENTE.Clear;
    qryVendaNOME.Clear;
  end;

end;

function TfrmFechaVenda.GetTipoPag(ATipo: string): TpcnFormaPagamento;
begin

  if not (FTipoPagamento.TryGetValue(ATipo, Result)) then
    Result := TpcnFormaPagamento.fpOutro;
end;

procedure TfrmFechaVenda.DBCtrlGridCategoriaPaintPanel(DBCtrlGrid: TDBCtrlGrid;
  Index: Integer);
begin
  // Define as imagens das formas de pagamento.
  if qryFPG.active then
  begin
    if qryFPG.RecordCount > 0 then
    begin
      case AnsiIndexStr(UpperCase(qryFPGTIPO.AsString), ['D', 'C', 'E', 'U']) of
        0:
          imgCategoria.Picture := Image1.Picture;
        1:
          imgCategoria.Picture := Image2.Picture;
        2:
          imgCategoria.Picture := Image2.Picture;
        3:
          imgCategoria.Picture := Image3.Picture;
      end;
    end;
  end;

end;

procedure TfrmFechaVenda.DBEdit27Exit(Sender: TObject);
begin
  // pnPessoa.Visible := False;
end;

procedure TfrmFechaVenda.DBEdit27KeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_UP then
    qryCliente.Prior;

  if Key = VK_DOWN then
    qryCliente.Next;

end;

procedure TfrmFechaVenda.DBEdit5Exit(Sender: TObject);
begin
  // btnConcluir.SetFocus;
  btnConcluirClick(Sender);
  pnCPF.Visible := false;
  MostraPainelFuncoes;
end;

procedure TfrmFechaVenda.DBEdit5KeyPress(Sender: TObject; var Key: Char);
begin
  if not(Key in ['0' .. '9', #8, #9, #13, #27]) then
    Key := #0;
end;

procedure TfrmFechaVenda.DBGridEh1Enter(Sender: TObject);
begin
  DBCtrlGridCategoria.SetFocus;
end;

procedure TfrmFechaVenda.DBGridEh1KeyPress(Sender: TObject; var Key: Char);
begin
  if Key = #13 then
  begin
    gdPagamentos.Perform(WM_KEYDOWN, VK_TAB, 0);
  end;

  if Key = #32 then
  begin

    qrySomaFPG.Close;
    qrySomaFPG.Params[0].Value := qryVendaCODIGO.Value;
    qrySomaFPG.Open;

  end;
end;

procedure TfrmFechaVenda.DBGridPesDblClick(Sender: TObject);
var
  aSaldo, aCredito: currency;
begin

  qryVendaNOME.AsString := qryClienteRAZAO.Value;
  qryVendaID_CLIENTE.AsInteger := qryClienteCODIGO.AsInteger;

  aCredito := 0;

  if dados.qryEmpresa.FieldByName('CASHBACK').Value = 'S' then
  begin
    if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
    then
    begin
      aCredito := CreditoCliente(qryVendaID_CLIENTE.AsInteger);
    end;
  end;

  //edtCashback.Caption := FormatFloat(',0.00', aCredito);

end;

procedure TfrmFechaVenda.DBLookupComboBox4Exit(Sender: TObject);
begin
  if not(qryVenda.State in dsEditModes) then
    qryVenda.Edit;

  qryVendaPERCENTUAL_ACRESCIMO.AsFloat := qryVendaVIRTUAL_TX_ACRESC.AsFloat;
  qryVendaACRESCIMO.AsFloat := SimpleRoundTo(qryVendaSUBTOTAL.AsFloat *
    qryVendaVIRTUAL_TX_ACRESC.AsFloat / 100, -2);

  if qryVendaVIRTUAL_TX_ACRESC.AsFloat > 0 then
  begin
    if qryVendaPERCENTUAL_ACRESCIMO.AsFloat > 0 then
    begin
      if ((qryVendaFK_OS.AsInteger = 0) or (qryVendaFK_OS.IsNull)) and
        ((qryVendaFKORCAMENTO.AsInteger = 0) or (qryVendaFKORCAMENTO.IsNull))
      then
      begin
        qryVendaPERCENTUAL.Value := 0;
        qryVendaDESCONTO.Value := 0;
      end;
    end;
  end;
  qryVenda.Post;

  AtualizaTotal;

  Gera;
end;

procedure TfrmFechaVenda.DBLookupComboboxEh1Enter(Sender: TObject);
begin
  KeyPreview := false;
end;

procedure TfrmFechaVenda.DBLookupComboboxEh1Exit(Sender: TObject);
begin
  KeyPreview := true;
end;

procedure TfrmFechaVenda.DBLookupComboboxEh2Exit(Sender: TObject);
begin
  qryCliente.Locate('codigo', qryVendaID_CLIENTE.Value, []);

  if not(qryVenda.State in dsEditModes) then
    qryVenda.Edit;

  if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
  then
  begin
    if Trim(qryClienteCNPJ.Value) <> '' then
      qryVendaCPF_NOTA.Value := TiraPontos(qryClienteCNPJ.Value)
    else
      qryVendaCPF_NOTA.Value := '';
  end
  else
    qryVendaCPF_NOTA.Value := '';
end;

procedure TfrmFechaVenda.DBMemo1Enter(Sender: TObject);
begin
  KeyPreview := false;
end;

procedure TfrmFechaVenda.DBMemo1Exit(Sender: TObject);
begin
  KeyPreview := true;
  btnConcluirClick(Sender);
  pnMaisInfo.Visible := false;
end;

procedure TfrmFechaVenda.DebitaCashback;
begin
  if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
  then
  begin

    dados.qryExecute.Close;
    dados.qryExecute.SQL.Text :=
      'update pessoa set cashback = cashback - :valor where codigo=:codigo';
    dados.qryExecute.Params[0].AsFloat := qrCashback.Fields[0].AsFloat;
    dados.qryExecute.Params[1].AsInteger := qryVendaID_CLIENTE.AsInteger;
    dados.qryExecute.ExecSQL;
    dados.Conexao.CommitRetaining;
    qryVendasFPG.Refresh;

    dados.qryExecute.Close;
    dados.qryExecute.SQL.Text :=
      'update pessoa set saldo_devolucao = saldo_devolucao - :valor where codigo=:codigo';
    dados.qryExecute.Params[0].AsFloat := qrSaldoDevolucao.Fields[0].AsFloat;
    dados.qryExecute.Params[1].AsInteger := qryVendaID_CLIENTE.AsInteger;
    dados.qryExecute.ExecSQL;
    dados.Conexao.CommitRetaining;
    qryVendasFPG.Refresh;

  end;
end;

procedure TfrmFechaVenda.dsVendasFPGDataChange(Sender: TObject; Field: TField);
var
  vTotal: Extended;
begin

  edtVlRestante.Text := '0,00';
  if qryVendasFPGTTOTAL.IsNull then
    edtVlRestante.Text := FormatFloat(',0.00', qryVendaTOTAL.AsFloat)
  else
  begin
    if qryVendasFPGTTOTAL.Value < qryVendaTOTAL.AsFloat then
      edtVlRestante.Text := FormatFloat(',0.00', qryVendaTOTAL.AsFloat -
        qryVendasFPGTTOTAL.Value);
  end;
end;

procedure TfrmFechaVenda.Ecolife;
var
  arquivo: string;
  FFone: String;

  JSON: String;
  Base64PDF, teste: string;
  arquivo_stream: TStreamReader;
  conteudo: string;
begin
  if dados.qryEmpresaECOLIFE.AsString = 'S' then
  begin
    dados.qryNFCE_M.Close;
    dados.qryNFCE_M.Params[0].AsInteger := id_nfce;
    dados.qryNFCE_M.Open();

    if dados.qryNFCE_M.IsEmpty then
      exit;

    if Trim(dados.qryNFCE_MXML.AsString) = '' then
      exit;

    dmnfe.ConfiguraNFe('NFe');
    dmnfe.ImpressoraA4NFCe('NFe');

    dmnfe.ACBrNFe.NotasFiscais.Clear;
    dmnfe.ACBrNFe.NotasFiscais.LoadFromString(dados.qryNFCE_MXML.AsString);

    arquivo := dmnfe.ACBrNFe.DANFE.PathPDF + dados.qryNFCE_MCHAVE.Value +
      '-nfe.PDF';

    if not FileExists(arquivo) then
    begin

      dmnfe.ACBrNFe.NotasFiscais.ImprimirPDF;
    end;

    if dados.qryEmpresaECOLIFE.AsString = 'S' then
    begin
        if FileExists(arquivo) then
        begin

          try
            frmNumeroWpp := TfrmNumeroWpp.Create(self);
            frmNumeroWpp.ShowModal;
            frmNumeroWpp.edWhats.Text := TiraPontos(dados.qryNFCE_MWHATSAPP.AsString);

          finally
            numero := numero;

          end;

          // Mensagem
          //http://127.0.0.1:21465/api/dsasoftware3/send-message
          RESTClient1.BaseURL := 'http://' + dados.qryEcoLifeECO_IPSERVER.AsString +
            ':21465/api/' + dados.qryEcoLifeECO_SESSAO.AsString + '/send-message';
          RESTRequest1.AddParameter('Content-Type', 'application/json',
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);
          RESTRequest1.AddParameter('Accept', '*/*',
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);
          RESTRequest1.AddParameter('Authorization',
            'Bearer ' + dados.qryEcoLifeECO_TOKEN.AsString,
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);

          JSON := '{"phone": "' + numero + '","message": " ' +
            'Olá, chegou seu *CUPOM*, a *' + dados.qryEmpresaFANTASIA.AsString +
            '* agradece por cuidar do meio ambiente não imprimindo cupom em papel e salvando *VIDAS*.'
            + '","isGroup": false}';

          RESTRequest1.ClearBody;
          RESTRequest1.Method := TRESTRequestMethod.rmPOST;
          RESTRequest1.AddBody(JSON,
            ContentTypeFromString(CONTENTTYPE_APPLICATION_JSON));
          RESTRequest1.Execute;

          // Enviar PDF
          RESTClient1.BaseURL := 'http://' + dados.qryEcoLifeECO_IPSERVER.AsString +
            ':21465/api/' + dados.qryEcoLifeECO_SESSAO.AsString +
            '/send-file-base64';
          RESTRequest1.AddParameter('Content-Type', 'application/json',
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);
          RESTRequest1.AddParameter('Accept', '*/*',
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);
          RESTRequest1.AddParameter('Authorization',
            'Bearer ' + dados.qryEcoLifeECO_TOKEN.AsString,
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);

          // Converte para Base64
          ConvertFileToBase64(arquivo, 'C:\OBJETIVADSA\UNIQUE\Temp\enviar.txt');

          // Tratar o base64
          arquivo_stream := TStreamReader.Create
            ('C:\OBJETIVADSA\UNIQUE\Temp\enviar.txt', TEncoding.UTF8);
          conteudo := arquivo_stream.ReadToEnd;
          conteudo := stringreplace(conteudo, #13#10, ' ', [rfReplaceAll]);
          Label1.Caption := conteudo;

          // Monta a mensagem para enviar
          JSON := '{' + ' "phone": "' + numero + '",' +
            ' "filename": "NotaFiscalEletronica.pdf",' +
            ' "base64": "data:application/pdf;base64, ' + Label1.Caption + '",' +
            ' "isGroup": false }';

          RESTRequest1.ClearBody;
          RESTRequest1.Method := TRESTRequestMethod.rmPOST;
          RESTRequest1.AddBody(JSON,
            ContentTypeFromString(CONTENTTYPE_APPLICATION_JSON));
          RESTRequest1.Execute;

          arquivo_stream.Free;

          // Mensagem Pub
          RESTClient1.BaseURL := 'http://' + dados.qryEcoLifeECO_IPSERVER.AsString +
            ':21465/api/' + dados.qryEcoLifeECO_SESSAO.AsString + '/send-message';
          RESTRequest1.AddParameter('Content-Type', 'application/json',
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);
          RESTRequest1.AddParameter('Accept', '*/*',
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);
          RESTRequest1.AddParameter('Authorization',
            'Bearer ' + dados.qryEcoLifeECO_TOKEN.AsString,
            TRESTRequestParameterKind.pkHTTPHEADER, [poDoNotEncode]);

          JSON := '{"phone": "' + numero + '","message": " ' +
            'Powered by *DSA Softwares*.' + '","isGroup": false}';

          RESTRequest1.ClearBody;
          RESTRequest1.Method := TRESTRequestMethod.rmPOST;
          RESTRequest1.AddBody(JSON,
            ContentTypeFromString(CONTENTTYPE_APPLICATION_JSON));
          RESTRequest1.Execute;

          // FIM CUPOM DIGITAL

          { Dados.InsereMensagemZap(arquivo, FFone,
            'Conforme solicitado, segue DANFE da Nota Número:' +
            Dados.qryNFCE_MNUMERO.AsString, '', Dados.qryNFCE_MRAZAO.AsString,
            Dados.qryEmpresaRAZAO.AsString, 'NFE'); }

        end;
    end;
    FFone := '';
    id_nfce := 0;
  end;

end;

procedure TfrmFechaVenda.BuscaOS(numero: Integer);
begin
  if dados.qryEmpresaLOJA_ROUPA.Value = 'S' then
  begin
    qryBuscaOS.Close;
    qryBuscaOS.Params[0].Value := qryVendaFK_OS.Value;
    qryBuscaOS.Open;
  end;
end;

procedure TfrmFechaVenda.ZeraFPG;
begin
  dados.qryExecute.Close;
  dados.qryExecute.SQL.Text :=
    'update vendas_fpg set valor=0 where vendas_master=:codigo and FEZ_TEF=''N''';
  dados.qryExecute.Params[0].Value := qryVenda.FieldByName('codigo').AsInteger;
  dados.qryExecute.ExecSQL;
  dados.Conexao.CommitRetaining;
  qryVendasFPG.Refresh;
end;

procedure TfrmFechaVenda.Gera;
Var
  aSaldo, aCredito: currency;
begin

  ZeraFPG;

  aCredito := 0;

  if dados.qryEmpresa.FieldByName('CASHBACK').Value = 'S' then
  begin
    if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
    then
    begin
      aCredito := CreditoCliente(qryVendaID_CLIENTE.AsInteger);
    end;
  end;

  //edtCashback.Caption := FormatFloat(',0.00', aCredito);

  qrySomaFPG.Close;
  qrySomaFPG.Params[0].Value := qryVenda.FieldByName('CODIGO').Value;
  qrySomaFPG.Open;

  if SimpleRoundTo(qrySomaFPGTOTAL.AsFloat, -2)
    = SimpleRoundTo(qryVendaTOTAL.AsFloat, -2) then
  begin
    qryVendasFPG.First;
    exit;
  end;
  BuscaOS(0);

  qryVendasFPG.First;

  if dados.qryEmpresaPAGAMENTO_DINHEIRO.Value = 'S' then
  begin
    if not(qryVendasFPG.State in dsEditModes) and (vInsereFPG) then
    begin
      qryVendasFPG.Edit;

      if not(qryVendasFPGTTOTAL.Value > 0) then
        qryVendasFPGVALOR.AsFloat := qryVendaTOTAL.AsFloat;

      if dados.qryEmpresaLOJA_ROUPA.Value = 'S' then
        qryVendasFPGVALOR.AsFloat := qryBuscaOSTOTAL_PRODUTOS.AsFloat;
      qryVendasFPG.Post;
    end;
  end;

  UpdateCRedito(qryVendaCODIGO.AsInteger, CodigoFPG_Credito('R'), aSaldo);

end;

procedure TfrmFechaVenda.edtDescontoExit(Sender: TObject);
begin

  if not(qryVenda.State in dsEditModes) then
    qryVenda.Edit;
  ZeraFPG;
  if qryVendaSUBTOTAL.Value > 0 then
    qryVendaPERCENTUAL.AsFloat :=
      SimpleRoundTo(((qryVendaDESCONTO.AsFloat / qryVendaSUBTOTAL.AsFloat) *
      100), -2);

  if qryVendaDESCONTO.AsFloat > 0 then
  begin
    qryVendaPERCENTUAL_ACRESCIMO.AsFloat := 0;
    qryVendaACRESCIMO.AsFloat := 0;

  end;

  AtualizaTotal;

  if dados.TerminalCaixa then
  begin
    Gera;
    if PageControl1.ActivePageIndex = 0 then
    begin
      gdPagamentos.SelectedIndex := 1;
      PnDesconto.Visible := false;
      DBCtrlGridCategoria.SetFocus;
    end;
  end;

  if dados.qryEmpresaDESCONTO_MAXIMO.AsFloat < qryVendaPERCENTUAL.AsFloat then
  // By verifica desconto maximo
  begin
    if dados.qryEmpresaDESCONTO_MAXIMO.AsFloat > 0 then
    begin

      ShowMessage('ATENÇÃO! Desconto maior que o máximo permitido!');

      dados.vAutorizar := true;

      try
        frmSupervisor := TFrmSupervisor.Create(Application);
        dados.vAutorizar := false;
        frmSupervisor.ShowModal;
      finally
        frmSupervisor.Release;
      end;

      if not dados.vAutorizar then
      begin
        Abort;
      end;
    end;

  end;
  MostraPainelFuncoes;

end;

procedure TfrmFechaVenda.edtPercenutalExit(Sender: TObject);
begin
  if not(qryVenda.State in dsEditModes) then
    qryVenda.Edit;
  ZeraFPG;
  if ((qryVendaFK_OS.AsInteger = 0) or (qryVendaFK_OS.IsNull)) and
    ((qryVendaFKORCAMENTO.AsInteger = 0) or (qryVendaFKORCAMENTO.IsNull)) then
  begin
    qryVendaDESCONTO.AsFloat :=
      SimpleRoundTo((qryVendaSUBTOTAL.AsFloat * qryVendaPERCENTUAL.AsFloat /
      100), -2);

    if qryVendaPERCENTUAL.AsFloat > 0 then
    begin
      qryVendaPERCENTUAL_ACRESCIMO.AsFloat := 0;
      qryVendaACRESCIMO.AsFloat := 0;

    end;
  end;

  AtualizaTotal;

  if dados.TerminalCaixa then
    Gera;

end;

procedure TfrmFechaVenda.FinalizarPedido1Click(Sender: TObject);
begin
  btnFinalizar.Click;
end;

procedure TfrmFechaVenda.FormActivate(Sender: TObject);
begin
  { dados.vForm := nil;
    dados.vForm := self;
    dados.GetComponentes; }
end;

procedure TfrmFechaVenda.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if vFinalizou then
  begin
    // não faz nada
  end
  else
  begin
    dados.EstornaFinanceiro(qryVendaCODIGO.Value);
    if Caption <> 'Forma de Pagamento' then
    begin
      Action := canone;
      if (Tag = 1) then
      begin
        PageControl1.ActivePageIndex := 0;
      end;
      if (Tag = 2) then
        PageControl1.ActivePageIndex := 0;

      frmFechavenda.Caption := 'Forma de Pagamento';
    end
    else
    begin
      if Application.messageBox
        ('Tem certeza de que deseja sair da tela de forma de pagamento?',
        'Confirmação', mb_Yesno) <> mrYes then
      begin
        dados.Conexao.Commit;
        FrmTEF.CancelarVenda;
        Action := canone;
      end
      else
      begin
        qryVenda.Edit;
        qryVendaDESCONTO.Value := 0;
        qryVendaACRESCIMO.Value := 0;
        qryVenda.Post;

        {qryItem.Close;
        qryItem.Params[0].Value := qryVendaCODIGO.Value;
        qryItem.Open;
        qryItem.First;
        while not qryItem.Eof do
        begin
          dados.qryExecute.Close;
          dados.qryExecute.SQL.Clear;
          dados.qryExecute.SQL.Text :=
            'update VENDAS_DETALHE set VDESCONTO= :DESCONTO WHERE CODIGO=:COD';
          dados.qryExecute.Params[0].Value := 0;
          dados.qryExecute.Params[1].Value := qryItemCODIGO.Value;
          dados.qryExecute.ExecSQL;
          dados.Conexao.CommitRetaining;
          qryItem.Next;
        end; }

      end;
    end;
  end;
end;

procedure TfrmFechaVenda.FormCreate(Sender: TObject);
var
  gif: string;
begin
  try
    ConectarBanco;
    FIntegrador := TIntegradorNFeReforma.Create(FConnection);
  except
    on E: EVersaoBaseInvalida do
    begin
      ShowMessage(E.Message);
      Application.Terminate;
      Exit;
    end;
    on E: Exception do
    begin
      Application.Terminate;
      Exit;
    end;
  end;

  gif := ExtractFileDir(GetCurrentDir) + '\UNIQUE\Imagem\gifAguarde.gif';

  if FileExists(gif) then
    gifAguarde.Filename := gif;


  if dados.qryEmpresaUSA_PDV_PERSONALIZADO.AsString = 'S' then
  begin
    SalvarPersonaliacao;
  end;

  TabPrecoNormal.TabVisible := false;
  TabFinaliza.TabVisible := false;

  qryCliente.Close;
  qryCliente.Params[0].Value := '%';
  qryCliente.Params[1].Value := '%';
  qryCliente.Open;

  qryTabelas.Close;
  qryTabelas.Open;

  if not dados.qryVendasParametros.active then
  begin
    dados.qryVendasParametros.Close;
    dados.qryVendasParametros.Params[0].Value := dados.qryEmpresaCODIGO.Value;
    dados.qryVendasParametros.Open;
  end;
  ValorCreditoUsado := 0;
  UsouCredito := False;

  FTipoPagamento := TDictionary<string, TpcnFormaPagamento>.Create;
  PreencherTipoPagamento(FTipoPagamento);

  bInformou_CNPJ := False;
end;

procedure TfrmFechaVenda.FormDestroy(Sender: TObject);
begin
  if Assigned(FConnection) then
  begin
    if FConnection.Connected then
      FConnection.Connected := False;

    FreeAndNil(FConnection);
  end;

  if Assigned(FIntegrador) then
  begin
    FreeAndNil(FIntegrador);
  end;


  FTipoPagamento.Free;
end;

procedure TfrmFechaVenda.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = vk_escape then
    actCancelarExecute(self);

  if Key = VK_DELETE then
  begin

    LimparFormasdePagamento;

    CalculaTroco;
    ValoresInformados;
    qryVendasFPG.Close;
    qryVendasFPG.Params[0].Value := qryVendaCODIGO.Value;
    qryVendasFPG.Open;
  end;

  if (ssAlt in Shift) and (Key = Ord('I')) then
  // Inserir Mais Informações - Alt + I
  begin
    PnDesconto.Visible := false;
    pnACrescimo.Visible := false;
    pnCPF.Visible := false;
    pnMaisInfo.Visible := true;
    DBMemo1.SetFocus;
  end;

end;

procedure TfrmFechaVenda.CabecalhoImprimeItem(aMesa: String);
var
  sTexto: string;
begin
  MemoItem.Lines.Clear;
  MemoItem.Lines.add('<n>' + dados.qryEmpresaFANTASIA.AsString + '</n>');
  MemoItem.Lines.add('<n>' + PadCenter('Pedido Restaurante',
    dados.qryTerminalCOLUNAS.AsInteger, '*') + '</n>');
  MemoItem.Lines.add('</linha_simples>');
  sTexto := aMesa;
  MemoItem.Lines.add('</ae>Mesa...: ' + sTexto + '  Data/Hora...:' +
    DateTimeToStr(now));
  MemoItem.Lines.add('</linha_simples>');

  MemoItem.Lines.add(PadRight('LISTAGEM DE PRODUTOS', 36) + PadRight('QTD', 6));

end;

procedure TfrmFechaVenda.CadastraFPG;
begin
  try
    vInsereFPG := true;
    dados.qryUpdate.Close;
    dados.qryUpdate.SQL.Clear;

    dados.qryUpdate.SQL.add(' Insert INTO VENDAS_FPG(');
    dados.qryUpdate.SQL.add(' CODIGO,');
    dados.qryUpdate.SQL.add(' VENDAS_MASTER,');
    dados.qryUpdate.SQL.add(' ID_FORMA,');
    dados.qryUpdate.SQL.add(' VALOR,');
    dados.qryUpdate.SQL.add(' TROCO,');
    dados.qryUpdate.SQL.add(' FK_USUARIO,');
    dados.qryUpdate.SQL.add(' SITUACAO,');
    dados.qryUpdate.SQL.add(' FEZ_TEF,');
    dados.qryUpdate.SQL.add(' Tipo)');

    dados.qryUpdate.SQL.add(' VALUES(');

    dados.qryUpdate.SQL.add(' :CODIGO,');
    dados.qryUpdate.SQL.add(' :VENDAS_MASTER,');
    dados.qryUpdate.SQL.add(' :ID_FORMA,');
    dados.qryUpdate.SQL.add(' :VALOR,');
    dados.qryUpdate.SQL.add(' :TROCO,');
    dados.qryUpdate.SQL.add(' :FK_USUARIO,');
    dados.qryUpdate.SQL.add(' :SITUACAO,');
    dados.qryUpdate.SQL.add(' :FEZ_TEF,');
    dados.qryUpdate.SQL.add(' :TIPO)');

    BuscaOS(0);

    qryFPG.Close;
    qryFPG.Open;
    qryFPG.First;

    qryVendasFPG.Close;
    qryVendasFPG.Params[0].Value := qryVendaCODIGO.Value;
    qryVendasFPG.Open;

    while not qryFPG.Eof do
    begin

      if qryFPGATIVO.Value = 'S' then
      begin
        if not qryVendasFPG.Locate('ID_FORMA', qryFPGCODIGO.AsInteger, []) then
        begin
          dados.qryUpdate.Close;

          dados.qryUpdate.ParamByName('CODIGO').Value :=
            dados.Numerador('VENDAS_FPG', 'CODIGO', 'N', '', '');
          dados.qryUpdate.ParamByName('VENDAS_MASTER').Value :=
            qryVendaCODIGO.Value;
          dados.qryUpdate.ParamByName('ID_FORMA').Value := qryFPGCODIGO.Value;

          dados.qryUpdate.ParamByName('VALOR').AsFloat := 0;
          dados.qryUpdate.ParamByName('TROCO').AsFloat := 0;
          dados.qryUpdate.ParamByName('FEZ_TEF').AsString := 'N';

          if dados.qryEmpresaPAGAMENTO_DINHEIRO.Value = 'S' then
          begin
            if qryFPGTIPO.Value = 'D' then
            begin
              if dados.qryEmpresaLOJA_ROUPA.Value = 'S' then
                dados.qryUpdate.ParamByName('VALOR').AsFloat :=
                  qryBuscaOSTOTAL_PRODUTOS.AsFloat
              else
                dados.qryUpdate.ParamByName('VALOR').AsFloat :=
                  qryVendaTOTAL.AsFloat;
            end;
          end
          else
            dados.qryUpdate.ParamByName('VALOR').AsFloat := 0;

          dados.qryUpdate.ParamByName('FK_USUARIO').Value := dados.idUsuario;
          dados.qryUpdate.ParamByName('TIPO').Value := qryFPGTIPO.Value;

          if qryVendasFPGTIPO.Value = 'F' then // faturado ou a prazo
          begin
            if dados.qryEmpresaLOJA_ROUPA.Value = 'S' then
              dados.qryUpdate.ParamByName('VALOR').AsFloat :=
                qryBuscaOSTOTAL_GERAL.AsFloat -
                qryBuscaOSTOTAL_PRODUTOS.AsFloat;
            if dados.qryUpdate.ParamByName('VALOR').AsFloat < 0 then
              dados.qryUpdate.ParamByName('VALOR').AsFloat := 0;
          end;

          dados.qryUpdate.Prepare;
          dados.qryUpdate.ExecSQL;
          dados.Conexao.CommitRetaining;
        end;
      end;

      qryFPG.Next;
    end;

  finally
    vInsereFPG := false;
  end;

end;

procedure TfrmFechaVenda.FormShow(Sender: TObject);
begin
  dados.qryTerminal.Close;
  dados.qryTerminal.Params[0].Value := dados.Getcomputer;
  dados.qryTerminal.Open;
  dados.qryEcoLife.Open();
  // CarregaImagem;
  if dados.TerminalCaixa then
  begin
    DBCtrlGridCategoria.SetFocus;
  end;

  vFinalizou := false;

  if dados.qryEmpresaCASHBACK.Value = 'S' then
  begin
    edtCashback.Visible := true;
  end
  else
  begin
    edtCashback.Visible := false;
  end;

  // Botoes Finalizacao  dav
  if dados.qryTerminalEXIBE_F4.Value = 'N' then
  begin
    btDAV.Visible := false;
    pnDAV.Caption := 'DESATIVADO';
    pnDAV.Enabled := false;
  end;

  // Botoes Finalizacao  nfce
  if dados.qryTerminalEXIBE_F3.Value = 'N' then
  begin
    btnConcluir.Visible := false;
    pnConfirmar.Caption := 'DESATIVADO';
    pnConfirmar.Enabled := false;
  end;


  // CadastraFPG;
  LimparFormasdePagamento;

  qryVendasFPG.Close;
  qryVendasFPG.Params[0].Value := qryVendaCODIGO.Value;
  qryVendasFPG.Open;

  qryDescontoItens.Close;
  qryDescontoItens.Params[0].Value := qryVendaCODIGO.Value;
  qryDescontoItens.Open;

  Gera;

  ProcessarCreditoCliente;

  qryReferencia.Close;
  qryReferencia.Open;
  AplicouDesconto := False;

  bInformou_CNPJ := qryVendaNOME.AsString <> 'CONSUMIDOR FINAL';
end;

procedure TfrmFechaVenda.frxReportGetValue(const VarName: string;
  var Value: Variant);
var
  FParcelas: String;
begin

  FParcelas := dados.GetParcelas(qryVendaCODIGO.Value);
  if Trim(FParcelas) <> '' then
    FParcelas := ' Parc:' + FParcelas;

  if VarName = 'FPG' then
  begin
    Value := ' TOTAL:' + FormatFloat(',0.00', dados.qryPVTOTAL.AsFloat);
  end;

  if VarName = 'FFPG' then
  begin
    qryVendasFPG.First;
    while not qryVendasFPG.Eof do
    begin
      if qryVendasFPGVALOR.AsFloat > 0 then
      begin
        Value := Value + ' ' + qryVendasFPGVIRTUAL_FORMA.AsString + ':' +
          FormatFloat(',0.00', qryVendasFPGVALOR.AsFloat);
      end;
      qryVendasFPG.Next;
    end;
    Value := Value + FParcelas;
  end;

end;

procedure TfrmFechaVenda.qryCMovimentoBeforePost(DataSet: TDataSet);
begin
  if qryCMovimento.State = dsinsert then
    qryCMovimentoCODIGO.Value := dados.Numerador('CONTAS_MOVIMENTO', 'CODIGO',
      'N', '', '');
end;

procedure TfrmFechaVenda.qryFPGAfterPost(DataSet: TDataSet);
begin
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.qryItemAfterDelete(DataSet: TDataSet);
begin
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.qryItemAfterPost(DataSet: TDataSet);
begin
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.qryItemITEMChange(Sender: TField);
begin
//  qryItemTOTAL.Value := RoundABNT(qryItemPRECO.AsFloat *
//    qryItemQTD.AsFloat, 10);
end;

procedure TfrmFechaVenda.qryItemPRECOChange(Sender: TField);
begin
//  qryItemTOTAL.Value := RoundABNT(qryItemPRECO.AsFloat *
//    qryItemQTD.AsFloat, 10);
end;

procedure TfrmFechaVenda.qryNFE_MNewRecord(DataSet: TDataSet);
begin
    qryNFE_MFKEMPRESA.Value := Dados.qryEmpresaCODIGO.Value;
  qryNFE_MSERIE.Value := Dados.qryEmpresaNFE_SERIE.AsString;

  qryNFE_MNUMERO.Value := Dados.GeraNumeroNFe(qryVendaFKEMPRESA.AsInteger,
    qryNFE_MSERIE.AsInteger) + 1;

  if qryNFE_MNUMERO.Value = 1 then
    qryNFE_MNUMERO.Value :=
      StrToIntDef(Dados.qryEmpresaN_INICIAL_NFE.AsString, 1);

  qryNFE_MCNF.AsInteger := GerarCodigoDFe(qryNFE_MNUMERO.Value);
end;

{procedure TfrmFechaVenda.AtualizaNFeMasterPosAutorizacao(const ANFeID: Integer);
var
  Q: TFDQuery;
  Chave, Protocolo, XML: string;
begin
  // Após Enviar, o ACBr preenche procNFe/protNFe
  Chave     := Copy(ACBrNFe1.NotasFiscais.Items[0].NFe.infNFe.Id, 4, 100);
  Protocolo := ACBrNFe1.NotasFiscais.Items[0].NFe.procNFe.nProt;
  XML       := ACBrNFe1.NotasFiscais.Items[0].XML;

  Q := TFDQuery.Create(nil);
  try
    Q.Connection := Dados.Conexao;
    Q.SQL.Text :=
      'UPDATE NFE_MASTER SET '+
      ' CHAVE = :CHAVE, PROTOCOLO = :PROTOCOLO, XML = :XML,'+
      ' SITUACAO = :SIT, HORA_EMISSAO = :HEMI, HORA_SAIDA = :HSAI '+
      'WHERE CODIGO = :ID';
    Q.ParamByName('CHAVE').AsString     := Chave;
    Q.ParamByName('PROTOCOLO').AsString := Protocolo;
    Q.ParamByName('XML').AsString       := XML;
    Q.ParamByName('SIT').AsString       := '2';    // autorizado
    Q.ParamByName('HEMI').AsDateTime    := Now;
    Q.ParamByName('HSAI').AsDateTime    := Now;
    Q.ParamByName('ID').AsInteger       := ANFeID;

    if not Dados.Conexao.InTransaction then
      Dados.Conexao.StartTransaction;
    Q.ExecSQL;
    Dados.Conexao.Commit;
  finally
    Q.Free;
  end;

end;
}
procedure TfrmFechaVenda.AtualizaSaldoCashback;
begin
  if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
  then
  begin
    dados.qryExecute.Close;
    dados.qryExecute.SQL.Text :=
      'update pessoa set cashback = coalesce(cashback, 0) + :valor, ENVIADO_SYNC = ''N'' where codigo=:codigo';
    dados.qryExecute.Params[0].AsFloat := dados.qryConsulta.Fields[0].AsFloat;
    dados.qryExecute.Params[1].AsInteger := qryVendaID_CLIENTE.AsInteger;
    dados.qryExecute.ExecSQL;
    dados.Conexao.CommitRetaining;
    qryVendasFPG.Refresh;

  end;
end;

procedure TfrmFechaVenda.AtualizaTotal;
var
  lTipoValor, lTipoAjuste: string;
  lValorAjuste, lValorFinal: currency;
begin
  if not(qryVenda.State in dsEditModes) then
    qryVenda.Edit;

  if qryVendaID_CLIENTE.AsInteger <> dados.qryVendasParametros.FieldByName('CLIENTE_PADRAO').AsInteger
  then
  begin
    if Trim(qryVendaVIRTUAL_CNPJ.Value) <> '' then
      qryVendaCPF_NOTA.Value := TiraPontos(qryVendaVIRTUAL_CNPJ.Value);
  end;

  qryVendaTOTAL.Value := qryVendaSUBTOTAL.Value - qryVendaDESCONTO.Value +
    qryVendaACRESCIMO.Value;

  {lTipoAjuste := dados.qryFPG.FieldByName('TIPO_AJUSTE').AsString;
  lValorAjuste := dados.qryFPG.FieldByName('VALOR_AJUSTE').AsCurrency;
  lTipoValor := dados.qryFPG.FieldByName('TIPO_VALOR').AsString;

  if (lTipoValor = 'P') then
    lValorFinal := qryVendaTOTAL.AsCurrency * (lValorAjuste/100)
  else
    lValorFinal := lValorAjuste;

  if (lTipoAjuste = 'A') then
    qryVendaTOTAL.Value := qryVendaTOTAL.AsCurrency + lValorFinal
  else if lTipoAjuste = 'D' then
    qryVendaTOTAL.Value := qryVendaTOTAL.AsCurrency - lValorFinal;}


  vLogHistorico := 'Registrada uma venda no valor de '+qryVendaTOTAL.AsString;

end;

procedure TfrmFechaVenda.btDAVClick(Sender: TObject);
begin
  try

    vImprime := dados.qryTerminalIMPRIME.Value = 'S';

    btDAV.Enabled := false;

    if qryVenda.State in dsEditModes then
      qryVenda.Post;

    if qryVendasFPG.State in dsEditModes then
      qryVendasFPG.Post;
    dados.Conexao.CommitRetaining;

    { if (qryVendaVIRTUAL_CLIENTE.IsNull) or
      (qryVendaVIRTUAL_CLIENTE.AsString = '') then
      begin
      ShowMessage('Selecione um cliente!');
      exit;
      end; }

    if qryVendaVIRTUAL_VENDEDOR.IsNull or
      (qryVendaVIRTUAL_VENDEDOR.AsString = '') then
    begin
      ShowMessage('Selecione um vendedor!');
      exit;
    end;

    if dados.qryEmpresaDESCONTO_MAXIMO.AsFloat < qryVendaPERCENTUAL.AsFloat then
    // By verifica desconto maximo
    begin

      if dados.qryEmpresaDESCONTO_MAXIMO.AsFloat > 0 then
      begin
        ShowMessage('ATENÇÃO! Desconto maior que o máximo permitido!');

        dados.vAutorizar := true;

        try
          frmSupervisor := TFrmSupervisor.Create(Application);
          dados.vAutorizar := false;
          frmSupervisor.ShowModal;
        finally
          frmSupervisor.Release;
        end;

        if not dados.vAutorizar then
        begin
          exit;
        end;
      end;

    end;

    dados.vChamaImpressao := true;

    dados.qryTerminal.Close;
    dados.qryTerminal.Params[0].Value := dados.Getcomputer;
    dados.qryTerminal.Open;

    if not dados.qryTerminal.Locate('nome', dados.Getcomputer, []) then
    begin
      ShowMessage('Terminal não cadastrado!');
      exit;
    end;

    // chkEntrega.Enabled := True;
    if dados.FTIpoPDV = 'DELIVERY' then
    begin
      chkEntrega.Checked := true;
      chkEntrega.Enabled := false;
    end;

    try

      qrySomaFPG.Close;
      qrySomaFPG.Params[0].Value := qryVendaCODIGO.Value;
      qrySomaFPG.Open;

      RatearDesconto;
      GravaTotal;
      AtualizaTotal;
      if (qryVenda.State in dsEditModes) then
        qryVenda.Post;

      if qryVendaTOTAL.AsFloat > qrySomaFPGTOTAL.AsFloat then
      begin
        ShowMessage('Total do pagamento menor que Total da Venda!');
        DBCtrlGridCategoria.SetFocus;
        exit;
      end;

      if qrySomaFPGOUTROS.AsFloat > qryVendaTOTAL.AsFloat then
      begin
        ShowMessage('Valor do pagamento está incorreto!');
        exit;
      end;

      if (qryVenda.State in dsEditModes) then
        qryVenda.Post;

      if vLogHistorico <> '' then
      begin
        qryLogMaster.Open;
        qryLogMaster.Append;
        qryLogMaster.FieldByName('CODIGO').AsInteger := dados.Numerador('LOG_MASTER', 'CODIGO','N', '', '');
        qryLogMaster.FieldByName('DATA').AsDateTime := Date;
        qryLogMaster.FieldByName('HORA').AsDateTime := Time;
        qryLogMaster.FieldByName('FK_USUARIO').AsInteger := Dados.idUsuario;
        qryLogMaster.FieldByName('TELA').AsString := 'FormaPagamentoPVD';
        qryLogMaster.FieldByName('OPERACAO').AsString := 'INCLUSAO';
        qryLogMaster.FieldByName('FK_EMPRESA').AsInteger := Dados.idEmpresa;
        qryLogMaster.FieldByName('DESCRICAO').AsString := vLogHistorico;
        qryLogMaster.FieldByName('REGISTRO').AsString := 'REGISTRO';
        qryLogMaster.Post;
      end;

      if not ValidaCPF_CNPJ then
        exit;

      // Checa limites e contas atrasadas

      if not ChecaFaturas then
        exit;

      if not ChecaNotinhas then
        exit;

      if not ChecaLimite then
        exit;

      dados.EstornaFinanceiro(qryVendaCODIGO.Value);
      GeraFinanceiro;
      LancaTroco;

      if not ChecaLancamento then
        exit;

      // Salva Hora De fechamento
      dados.qryConsulta.Close;
      dados.qryConsulta.SQL.Text :=
        'UPDATE VENDAS_MASTER set HORA = :p, DATA_EMISSAO =:P2 where CODIGO = :pFK';
      dados.qryConsulta.Params[0].AsTime :=
        StrToTime(FormatDateTime('HH:MM:SS', now));
      dados.qryConsulta.Params[1].AsDate :=
        StrToDate(FormatDateTime('DD/MM/YYYY', now));
      dados.qryConsulta.Params[2].AsInteger := qryVendaCODIGO.Value;
      dados.qryConsulta.ExecSQL;

      btnPedidoClick(self);

      frmFechavenda.Caption := 'Tipo de Impressão';
      Application.ProcessMessages;

    except
      On e: Exception do
        Showmessage(e.Message)
      else
        raise;
    end;

  finally
    btDAV.Enabled := true;

  end;
end;

procedure TfrmFechaVenda.qryVendaAfterDelete(DataSet: TDataSet);
begin
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.qryVendaAfterOpen(DataSet: TDataSet);
begin
 CreditoDevolucao(qryVendaID_CLIENTE.AsInteger);
 CreditoCliente(qryVendaID_CLIENTE.AsInteger);
end;

procedure TfrmFechaVenda.qryVendaAfterPost(DataSet: TDataSet);
begin

  dados.Conexao.CommitRetaining;

  if (qryVendaSITUACAO.Value = 'F') or (qryVendaSITUACAO.Value = 'T') or
    (qryVendaSITUACAO.Value = 'G') then
    ApagaFpgZerada;
end;

procedure TfrmFechaVenda.qryVendaBeforePost(DataSet: TDataSet);
begin
  AtualizaTotal;
end;

procedure TfrmFechaVenda.qryVendasFPGAfterDelete(DataSet: TDataSet);
begin
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.qryVendasFPGAfterPost(DataSet: TDataSet);
begin
  dados.Conexao.CommitRetaining;
  CalculaTroco;

end;

procedure TfrmFechaVenda.qryVendasFPGBeforeInsert(DataSet: TDataSet);
begin

  if (qryVenda.State in dsEditModes) then
    qryVenda.Post;
  dados.Conexao.CommitRetaining;
end;

procedure TfrmFechaVenda.qryVendasFPGBeforeOpen(DataSet: TDataSet);
begin
  qryFPG.Close;
  qryFPG.Open;
end;

procedure TfrmFechaVenda.qryVendasFPGNewRecord(DataSet: TDataSet);
begin
  qryVendasFPGCODIGO.Value := dados.Numerador('VENDAS_FPG', 'CODIGO',
    'N', '', '');
  qryVendasFPGVENDAS_MASTER.Value := qryVendaCODIGO.Value;
  qryVendasFPGFK_USUARIO.Value := qryVendaFK_USUARIO.Value;
  qryVendasFPGVALOR.Value := 0;
  qryVendasFPGTROCO.Value := 0;
end;

function TfrmFechaVenda.ValidaNegocios: Boolean;
var
  Msg: String;
  Inicio: TDateTime;
  Ok: Boolean;
  Tempo: String;
begin
  Result := true;
  Inicio := now;
  Ok := dmnfe.ACBrNFe.NotasFiscais.ValidarRegrasdeNegocios(Msg);
  Tempo := FormatDateTime('hh:nn:ss:zzz', now - Inicio);

  if not Ok then
  begin
    Result := false;
    ShowMessage('Erros encontrados' + #13 + Msg + #13 + sLineBreak + #13 +
      'Tempo: ' + Tempo);
  end;
end;

procedure TfrmFechaVenda.ValoresInformados;
begin
  qrDinheiro.Close;
  qrDinheiro.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrDinheiro.Open;

  qrCredito.Close;
  qrCredito.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrCredito.Open;

  qrDebito.Close;
  qrDebito.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrDebito.Open;

  qrCashback.Close;
  qrCashback.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrCashback.Open;

  qrSaldoDevolucao.Close;
  qrSaldoDevolucao.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrSaldoDevolucao.Open;

  qrCashbackPago.Close;
  qrCashbackPago.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrCashbackPago.Open;

  qrPixDepositos.Close;
  qrPixDepositos.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrPixDepositos.Open;

  qrPrazo.Close;
  qrPrazo.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrPrazo.Open;

  qrOutrasFormas.Close;
  qrOutrasFormas.Params[0].AsInteger := qryVendaCODIGO.AsInteger;
  qrOutrasFormas.Open;

end;

procedure TfrmFechaVenda.EnviarGravarNFCe;
begin

  if (dados.qryNFCE_MCHAVE.IsNull) or (Trim(dados.qryNFCE_MCHAVE.AsString) = '')
  then
  begin
    dados.qryNFCE_M.Edit;

    dados.qryNFCE_MCHAVE.Value :=
      copy(dmnfe.ACBrNFe.NotasFiscais.Items[0].NFe.infNFe.ID, 4, 100);
    dados.qryNFCE_MXML.Value := dmnfe.ACBrNFe.NotasFiscais.Items[0].XML;
    dados.qryNFCE_M.Post;
  end;
  dados.Conexao.CommitRetaining;

  // grava chave do nfe no banco de dados
  ProgressBar1.Position := 75;
  gifAguarde.Active := false;
  gifAguarde.Active := true;
  Application.ProcessMessages;

  try
    if dmnfe.ACBrNFe.Enviar('1', false, true) then
    // passo 6 envia nfce
    begin
      sTransmitida;
      gifAguarde.Active := false;
    end;

  except
    on e: Exception do
    begin
      gifAguarde.Active := false;
      case dmnfe.ACBrNFe.WebServices.Enviar.cStat of
        101:
          // cancelada
          sCancelada;
        110: // Denegado
          sDenegado;

        204, 539:
          begin // duplicidade
            dmnfe.ACBrNFe.Consultar;

            if dmnfe.ACBrNFe.WebServices.Consulta.cStat = 100 then
              sTransmitida
            else
              sDuplicidade;

          end;
        206, 563: // inutilizada
          sInutilizado;
      else
        begin
          case dmnfe.ACBrNFe.WebServices.Retorno.cStat of
            101:
              // cancelada
              sCancelada;
            204, 539:
              begin // duplicidade
                dmnfe.ACBrNFe.Consultar;
                if dmnfe.ACBrNFe.WebServices.Consulta.cStat = 100 then
                  sTransmitida
                else
                  sDuplicidade;

              end;
            206, 563: // inutilizada
              sInutilizado
          else
            if (pos('DUPLICIDADE', e.Message.ToUpper) > 0) then
            begin
              dmnfe.ACBrNFe.Consultar;
              if dmnfe.ACBrNFe.WebServices.Consulta.cStat = 100 then
                sTransmitida
              else
                sDuplicidade;
            end
            else
            begin
              if (pos('12007', e.Message.ToUpper) > 0) or
                (pos('12002', e.Message.ToUpper) > 0) or
                (pos('12029', e.Message.ToUpper) > 0) or
                (pos('10060', e.Message.ToUpper) > 0) or
                (pos('DATA DE VALIDADE DO CERTIFICADO',e.Message.ToUpper) > 0) or
                (pos('TIMED OUT', e.Message.ToUpper) > 0) then
              begin
                ShowMessage('Falha na conexão com o servidor SEFAZ!' +
                  sLineBreak + 'NFCe será emitido em contingência!');
                btnOffline.Click;
              end
              else

              // Verifica se a pasta não existe
              if not DirectoryExists('C:\OBJETIVADSA\UNIQUE\Logs') then
              begin
                // Cria a pasta se ela não existir
                 CreateDir('C:\OBJETIVADSA\UNIQUE\Logs')
              end ;

                // Validar   Parei aqui
                // ShowMessage(e.Message);
                { TODO -oAldy -cBUG: 13/111/2023 Todo erro gerado na Nfce vira venda off-line }
                GravaTXT('C:\OBJETIVADSA\UNIQUE\Logs\ErrosNota.txt', e.Message +#13+ ' Status da nota : ' + intToStr(dmnfe.ACBrNFe.WebServices.Enviar.cStat));
                btnOffline.Click;
              // exit;
            end;
          end;
        end;
      end;
      gifAguarde.active := false;
    end;
  end;

end;

procedure TfrmFechaVenda.ConvertFileToBase64(const AInFileName,
  AOutFileName: string);
var
  inStream: TStream;
  outStream: TStream;
begin
  inStream := TFileStream.Create(AInFileName, fmOpenRead);
  try
    outStream := TFileStream.Create(AOutFileName, fmCreate);
    try
      TNetEncoding.Base64.Encode(inStream, outStream);

    finally
      outStream.Free;
    end;

  finally
    inStream.Free;
  end;
end;

procedure TfrmFechaVenda.EnviarPDFWPP;
var
  JSON: String;
  Base64PDF, teste: string;
  arquivo: TStreamReader;
  conteudo: string;
begin

end;

procedure TfrmFechaVenda.btnTransmitirClick(Sender: TObject);
var
  i: Integer;
  lMonitoramento: TStopwatch;
  lTempo: Double;
begin
  if btnTransmitir.Visible = false then
    exit;

  if not dados.TerminalCaixa then
    exit;

  //lMonitoramento := TStopwatch.StartNew;

  try
    if dados.qryVendasParametros.FieldByName('VERSAODF').Value < 3 then
    begin
      ShowMessage('Informe a Versão do NFCE ');
      exit;
    end;

    if Trim(Mensagem) <> '' then
    begin
      ShowMessage(Mensagem);
      exit;
    end;

    if dados.qryVendasParametros.FieldByName('TIPO_APLICATIVO').Value = 'N' then
    begin
      dados.AbreTerminal;

      if dados.qryTerminalTIPOIMPRESSORA.Value = '1' then
        dmnfe.ImpressoraA4NFCe('NFCe')
      else
        dmnfe.ImpressoraA4NFCe('NFCe');

      dmnfe.ConfiguraNFe('NFCe');
    end;

    if dados.qryVendasParametros.FieldByName('TIPO_APLICATIVO').Value = 'S' then
      dmSat.ConfiguraSAT;

    try
      ProgressBar1.Position := 0;
      btnTransmitir.Enabled := false;
      Application.ProcessMessages;

      ProgressBar1.Position := 25;
      Application.ProcessMessages;

      TipoEmissao := 'ON';
      dmnfe.ACBrNFe.NotasFiscais.Clear;
      dmnfe.ACBrNFe.Configuracoes.Geral.ModeloDF := moNFCe;

      dados.qryNFCE_M.Close;
      dados.qryNFCE_M.Params[0].Value := qryVendaCODIGO.Value;
      dados.qryNFCE_M.Open;

      if dados.qryEmpresaEXIBE_ESTOQUE_FISCAL.Value = 'S' then
      begin
        if VerificaEstoqueFiscal then
          ChamaEstoque_FI_Insuficiente;

        if not dados.vMudouEstoque then
        begin
          if VerificaEstoqueFiscal then
          begin
            ShowMessage('Existem produtos sem estoque fiscal!');
            exit;
          end;
        end;
      end;

      ProgressBar1.Position := 50;
      Application.ProcessMessages;

      ImportaPedido; // Este método já foi otimizado e gera os dados.qryNFCE_D

      ProgressBar1.Position := 75;
      Application.ProcessMessages;

      dados.qryNFCE_D.Close;
      dados.qryNFCE_D.Params[0].Value := dados.qryNFCE_MCODIGO.Value;
      dados.QRYNFCE_D.Open;

      if dados.qryNFCE_D.IsEmpty then
      begin
        ShowMessage('Não Existe Produto Cadastrado Para Venda!' + #13 +
          'Vá na tela cadastro de produtos' + #13 +
          ' e marque a opção Permitir Venda');
        exit;
      end;

      ProgressBar1.Position := 85;
      Application.ProcessMessages;

      if dados.qryVendasParametros.FieldByName('TIPO_APLICATIVO').Value = 'N' then
      begin
        GerarNFCe(dados.qryNFCE_M.FieldByName('NUMERO').AsString);
        EnviarGravarNFCe;
      end;

      if dados.qryVendasParametros.FieldByName('TIPO_APLICATIVO').Value = 'S' then
      begin
        dmSat.ACBrSAT1.DesInicializar;
        dmSat.ACBrSAT1.Inicializar;

        if pos('8000', dmSat.ACBrSAT1.ConsultarSAT) <> 0 then
        begin
          GerarCFe(dados.qryNFCE_MSERIE.AsInteger, dados.qryNFCE_MNUMERO.Value);
          EnviarCFe(dados.qryNFCE_MSERIE.AsInteger, dados.qryNFCE_MNUMERO.Value);
          dmSat.ACBrSAT1.AtivarSAT(1, dados.qryEmpresaCNPJ.AsString, 23);
        end
        else
          raise Exception.Create(dmSat.ACBrSAT1.ConsultarSAT);
      end;

      ProgressBar1.Position := 95;
      Application.ProcessMessages;

    finally
      btnTransmitir.Enabled := true;
    end;

    FrmTEF.FinalizarVenda;

    if FrmTEF.mImpressao.Text <> '' then
    begin
      pnmensagemtef.Visible := true;
      pnmensagemtef.Caption := 'Gerando comprovante da transação [ TEF ], aguarde!';
      Application.ProcessMessages;

      DMImpressao.ConfiguraImpressora('');
      DMImpressao.aCBrPosPrinter1.Buffer.Assign(FrmTEF.mImpressao.Lines);
      DMImpressao.aCBrPosPrinter1.Imprimir;

      pnmensagemtef.Visible := false;
      Application.ProcessMessages;
    end;

    vFinalizou := true;
    DebitaCashback;

    // ATIVAR FLAG
    CalculaCashBack(qryVendaCODIGO.AsInteger);

    if total_cashback_venda > 0 then
    begin
      frxCashbackCoupon.PrintOptions.Printer := dados.qryTerminalIMPRESSORA_NFCE.AsString;
      frxCashbackCoupon.Variables.Variables['Valor'] := QuotedStr(FormatFloat('R$#,##0.00', total_cashback_venda));
      frxCashbackCoupon.PrepareReport(true);
      frxCashbackCoupon.PrintOptions.ShowDialog := false;
      frxCashbackCoupon.Print;
    end;

    ProgressBar1.Position := 100;
    //lTempo := lMonitoramento.Elapsed.TotalMilliseconds;

    //ShowMessage('Venda processada em: ' + FloattoStr(lTempo) + 'ms');

    Close;

  except
    on e: Exception do
    begin
      btnTransmitir.Enabled := true;
      ProgressBar1.Position := 0;
      raise Exception.Create('Erro na transmissão: ' + e.Message);
    end;
  end;
end;
end.

