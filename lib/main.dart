import 'package:flutter/material.dart';

void main() {
  runApp(const FuelApp());
}

enum LoyaltyLevel { basico, prata, ouro }

class FuelApp extends StatelessWidget {
  const FuelApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Álcool ou Gasolina',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const FuelCalculatorPage(),
    );
  }
}

class FuelCalculatorPage extends StatefulWidget {
  const FuelCalculatorPage({super.key});

  @override
  State<FuelCalculatorPage> createState() => _FuelCalculatorPageState();
}

class _FuelCalculatorPageState extends State<FuelCalculatorPage> {
  final _alcoholController = TextEditingController();
  final _gasolineController = TextEditingController();

  LoyaltyLevel _selectedLevel = LoyaltyLevel.basico;
  String? _recommendedFuel;
  double? _finalPrice;

  @override
  void dispose() {
    _alcoholController.dispose();
    _gasolineController.dispose();
    super.dispose();
  }

  double _discountByLevel(LoyaltyLevel level) {
    switch (level) {
      case LoyaltyLevel.basico:
        return 0.0;
      case LoyaltyLevel.prata:
        return 0.02;
      case LoyaltyLevel.ouro:
        return 0.05;
    }
  }

  void _calculate() {
    final alcohol = double.tryParse(_alcoholController.text.replaceAll(',', '.'));
    final gasoline =
        double.tryParse(_gasolineController.text.replaceAll(',', '.'));

    if (alcohol == null || gasoline == null || alcohol <= 0 || gasoline <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe preços válidos para álcool e gasolina.'),
        ),
      );
      return;
    }

    final isAlcoholBest = alcohol <= gasoline * 0.7;
    final chosenPrice = isAlcoholBest ? alcohol : gasoline;
    final discount = _discountByLevel(_selectedLevel);

    setState(() {
      _recommendedFuel = isAlcoholBest ? 'Álcool' : 'Gasolina';
      _finalPrice = chosenPrice * (1 - discount);
    });
  }

  @override
  Widget build(BuildContext context) {
    final icon = _recommendedFuel == null
        ? Icons.local_gas_station
        : (_recommendedFuel == 'Álcool' ? Icons.eco : Icons.local_gas_station);

    final iconColor = _recommendedFuel == null
        ? Colors.grey
        : (_recommendedFuel == 'Álcool' ? Colors.green : Colors.amber);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calculadora de Combustível'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _alcoholController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Preço do Álcool',
                prefixText: 'R\$ ',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _gasolineController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Preço da Gasolina',
                prefixText: 'R\$ ',
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<LoyaltyLevel>(
              value: _selectedLevel,
              decoration: const InputDecoration(
                labelText: 'Nível de Fidelidade',
              ),
              items: const [
                DropdownMenuItem(
                  value: LoyaltyLevel.basico,
                  child: Text('Básico (0%)'),
                ),
                DropdownMenuItem(
                  value: LoyaltyLevel.prata,
                  child: Text('Prata (2%)'),
                ),
                DropdownMenuItem(
                  value: LoyaltyLevel.ouro,
                  child: Text('Ouro (5%)'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() => _selectedLevel = value);
                }
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _calculate,
              child: const Text('Calcular melhor opção'),
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(icon, size: 48, color: iconColor),
                    const SizedBox(height: 8),
                    Text(
                      _recommendedFuel == null
                          ? 'Preencha os dados para ver o resultado'
                          : 'Recomendado: $_recommendedFuel',
                      style: Theme.of(context).textTheme.titleMedium,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _finalPrice == null
                          ? 'Valor final com desconto: --'
                          : 'Valor final com desconto: R\$ ${_finalPrice!.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
