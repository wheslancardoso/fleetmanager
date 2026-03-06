import 'package:flutter/material.dart';
import 'models/veiculo.dart';

void main() {
  runApp(const FleetManagerApp());
}

class FleetManagerApp extends StatelessWidget {
  const FleetManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FleetManager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const FleetOverviewPage(),
    );
  }
}

class FleetOverviewPage extends StatefulWidget {
  const FleetOverviewPage({super.key});

  @override
  State<FleetOverviewPage> createState() => _FleetOverviewPageState();
}

class _FleetOverviewPageState extends State<FleetOverviewPage> {
  final List<Veiculo> _veiculos = [];
  List<Veiculo> _displayVeiculos = [];
  
  final TextEditingController _modeloController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _displayVeiculos = _veiculos;
  }

  void _cadastrarVeiculo() {
    final String modelo = _modeloController.text;
    final double? valor = double.tryParse(_valorController.text);

    if (modelo.isEmpty || valor == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, preencha o modelo e um valor válido.')),
      );
      return;
    }

    setState(() {
      _veiculos.add(Veiculo(modelo: modelo, valor: valor));
      _displayVeiculos = List.from(_veiculos);
      _modeloController.clear();
      _valorController.clear();
    });

    // Parte 3: uso de forEach para log
    print('--- Frota Atualizada ---');
    _veiculos.forEach((v) => print(v));

    // Parte 3: uso de every para validação
    final bool todosComNome = _veiculos.every((v) => v.modelo.isNotEmpty);
    print('Todos os veículos possuem nome: $todosComNome');

    // Parte 3: uso de firstWhere para busca (exemplo: primeiro 50k)
    try {
      final veiculo50k = _veiculos.firstWhere((v) => v.valor == 50000);
      print('Encontrado veículo de R\$ 50.000: ${veiculo50k.modelo}');
    } catch (_) {
      print('Nenhum veículo de exatamente R\$ 50.000 cadastrado ainda.');
    }
  }

  void _filtrarDisponiveis() {
    setState(() {
      // Uso de .where
      _displayVeiculos = _veiculos.where((v) => !v.isAlugado).toList();
    });
  }

  void _ordenarPorPreco() {
    setState(() {
      // Uso de .sort
      _displayVeiculos.sort((a, b) => a.valor.compareTo(b.valor));
    });
  }

  void _resetarFiltros() {
    setState(() {
      _displayVeiculos = List.from(_veiculos);
    });
  }

  double get _valorTotalFrota {
    // Uso de .fold
    return _veiculos.fold(0.0, (total, v) => total + v.valor);
  }

  bool get _temVeiculoCaro {
    // Uso de .any
    return _veiculos.any((v) => v.valor > 100000);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FleetManager'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Formulário de Entrada
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    TextField(
                      controller: _modeloController,
                      decoration: const InputDecoration(
                        labelText: 'Modelo do Veículo',
                        prefixIcon: Icon(Icons.car_rental),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _valorController,
                      decoration: const InputDecoration(
                        labelText: 'Valor (R\$)',
                        prefixIcon: Icon(Icons.attach_money),
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _cadastrarVeiculo,
                      icon: const Icon(Icons.add),
                      label: const Text('Cadastrar'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Área de Filtros
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _filtrarDisponiveis,
                    child: const Text('Disponíveis'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton(
                    onPressed: _ordenarPorPreco,
                    child: const Text('Ordenar Preço'),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _resetarFiltros,
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Resetar Filtros',
                )
              ],
            ),
            const SizedBox(height: 20),

            // Área de Indicadores
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Valor Total da Frota',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    Text(
                      'R\$ ${_valorTotalFrota.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.greenAccent,
                      ),
                    ),
                  ],
                ),
                if (_temVeiculoCaro)
                  const Tooltip(
                    message: 'Aviso: Veículo acima de R\$ 100.000 detectado!',
                    child: Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 40),
                  ),
              ],
            ),
            const Divider(height: 32),

            // Listagem
            Expanded(
              child: _displayVeiculos.isEmpty
                  ? const Center(child: Text('Nenhum veículo encontrado.'))
                  : ListView.builder(
                      itemCount: _displayVeiculos.length,
                      itemBuilder: (context, index) {
                        final v = _displayVeiculos[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: const CircleAvatar(child: Icon(Icons.directions_car)),
                            title: Text(v.modelo, style: const TextStyle(fontWeight: FontWeight.bold)),
                            subtitle: Text('R\$ ${v.valor.toStringAsFixed(2)}'),
                            trailing: Switch(
                              value: v.isAlugado,
                              onChanged: (val) {
                                setState(() {
                                  v.isAlugado = val;
                                });
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
