unit uRTCFundamentacao;

interface

uses
  System.Classes, System.SysUtils;

type
  // Placeholder for future fundamentos.
  TFundamento = class
  private
    FDescricao: string;
  public
    constructor Create(const ADesc: string); reintroduce;
    property Descricao: string read FDescricao;
  end;

implementation

constructor TFundamento.Create(const ADesc: string);
begin
  inherited Create;
  FDescricao := ADesc;
end;

end.
