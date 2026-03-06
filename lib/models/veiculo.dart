class Veiculo {
  String modelo;
  double valor;
  bool isAlugado;

  Veiculo({required this.modelo, required this.valor, this.isAlugado = false});

  @override
  String toString() =>
      'Veiculo(modelo: $modelo, valor: R\$ ${valor.toStringAsFixed(2)}, alugado: $isAlugado)';
}
