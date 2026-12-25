import 'package:material_ui/material_ui.dart';

import 'auth/login_page.dart';

const _ink = Color(0xFF172B25);
const _green = Color(0xFF27745B);
const _muted = Color(0xFF75817B);
const _canvas = Color(0xFFF5F7F3);
const _units = <String>['g', 'kg', 'ml', 'L', 'ea'];
const _unitTypes = <String, String>{
  'g': 'mass',
  'kg': 'mass',
  'ml': 'volume',
  'L': 'volume',
  'ea': 'count',
};
const _unitFactors = <String, double>{
  'g': 1,
  'kg': 1000,
  'ml': 1,
  'L': 1000,
  'ea': 1,
};

void main() {
  runApp(const ShoppingPricePerUnitApp());
}

class ShoppingPricePerUnitApp extends StatelessWidget {
  const ShoppingPricePerUnitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shopping Price Per Unit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _green),
        scaffoldBackgroundColor: _canvas,
      ),
      home: LoginPage(
        onAuthenticated: (context, accessToken, email) {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) =>
                  ComparisonHomePage(accessToken: accessToken, email: email),
            ),
          );
        },
      ),
    );
  }
}

class ComparisonHomePage extends StatefulWidget {
  const ComparisonHomePage({
    super.key,
    required this.accessToken,
    required this.email,
  });

  final String accessToken;
  final String email;

  @override
  State<ComparisonHomePage> createState() => _ComparisonHomePageState();
}

class _ComparisonHomePageState extends State<ComparisonHomePage> {
  final _priceAController = TextEditingController();
  final _quantityAController = TextEditingController();
  final _priceBController = TextEditingController();
  final _quantityBController = TextEditingController();

  String _unitA = 'g';
  String _unitB = 'g';
  String? _error;
  _ComparisonResult? _result;

  @override
  void dispose() {
    _priceAController.dispose();
    _quantityAController.dispose();
    _priceBController.dispose();
    _quantityBController.dispose();
    super.dispose();
  }

  void _comparePackages() {
    final priceA = _parsePositive(_priceAController.text);
    final quantityA = _parsePositive(_quantityAController.text);
    final priceB = _parsePositive(_priceBController.text);
    final quantityB = _parsePositive(_quantityBController.text);

    if (priceA == null ||
        quantityA == null ||
        priceB == null ||
        quantityB == null) {
      setState(() {
        _result = null;
        _error = 'Enter a price and package size greater than zero for both.';
      });
      return;
    }

    if (_unitTypes[_unitA] != _unitTypes[_unitB]) {
      setState(() {
        _result = null;
        _error =
            'Choose matching unit types to compare (mass, volume, or each).';
      });
      return;
    }

    final commonUnit = _unitTypes[_unitA] == 'count'
        ? 'item'
        : _unitTypes[_unitA] == 'mass'
        ? '100 g'
        : '100 ml';
    final basis = _unitTypes[_unitA] == 'count' ? 1.0 : 100.0;
    final unitPriceA = priceA / (quantityA * _unitFactors[_unitA]!) * basis;
    final unitPriceB = priceB / (quantityB * _unitFactors[_unitB]!) * basis;

    setState(() {
      _error = null;
      _result = _ComparisonResult(
        unitPriceA: unitPriceA,
        unitPriceB: unitPriceB,
        commonUnit: commonUnit,
      );
    });
  }

  double? _parsePositive(String value) {
    final parsed = double.tryParse(value.trim().replaceAll(',', '.'));
    if (parsed == null || !parsed.isFinite || parsed <= 0) {
      return null;
    }
    return parsed;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 18, 22, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F0E8),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.shopping_basket_outlined,
                      color: _green,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'Shopping Price Per Unit',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  Icon(Icons.more_horiz, color: _ink.withValues(alpha: 0.65)),
                ],
              ),
              const SizedBox(height: 34),
              Text(
                'Signed in as ${widget.email}',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'SHOP WITH CONFIDENCE',
                style: TextStyle(
                  color: _green,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.5,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Compare value,\nnot package size.',
                style: TextStyle(
                  color: _ink,
                  fontSize: 31,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.1,
                ),
              ),
              const SizedBox(height: 12),
              const Text(
                'Different package sizes make prices difficult to compare. '
                'See the value clearly, side by side.',
                style: TextStyle(color: _muted, fontSize: 15, height: 1.55),
              ),
              const SizedBox(height: 27),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x0D172B25),
                      blurRadius: 24,
                      offset: Offset(0, 9),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Compare two packages',
                      style: TextStyle(
                        color: _ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Enter the price and size shown on each package.',
                      style: TextStyle(color: _muted, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(
                          child: _PackagePanel(
                            label: 'PACKAGE A',
                            accent: const Color(0xFF27745B),
                            fill: const Color(0xFFF0F7F2),
                            priceController: _priceAController,
                            quantityController: _quantityAController,
                            unit: _unitA,
                            onUnitChanged: (unit) {
                              if (unit != null) setState(() => _unitA = unit);
                            },
                          ),
                        ),
                        const SizedBox(width: 11),
                        Expanded(
                          child: _PackagePanel(
                            label: 'PACKAGE B',
                            accent: const Color(0xFF5777B5),
                            fill: const Color(0xFFF1F4FA),
                            priceController: _priceBController,
                            quantityController: _quantityBController,
                            unit: _unitB,
                            onUnitChanged: (unit) {
                              if (unit != null) setState(() => _unitB = unit);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: FilledButton(
                        onPressed: _comparePackages,
                        style: FilledButton.styleFrom(
                          backgroundColor: _green,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              'Compare unit prices',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(width: 9),
                            Icon(Icons.arrow_forward_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _error!,
                        key: const Key('comparison-error'),
                        style: const TextStyle(
                          color: Color(0xFFB3261E),
                          fontSize: 13,
                        ),
                      ),
                    ],
                    if (_result != null) ...[
                      const SizedBox(height: 16),
                      _ResultPanel(result: _result!),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 17),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 15,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1EA),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.lightbulb_outline_rounded,
                      color: _green,
                      size: 20,
                    ),
                    SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        'Mass is compared per 100 g, volume per 100 ml, '
                        'and counted items per item.',
                        style: TextStyle(
                          color: Color(0xFF496356),
                          fontSize: 13,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              const Center(
                child: Text(
                  'A little more clarity in every aisle.',
                  style: TextStyle(
                    color: _muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PackagePanel extends StatelessWidget {
  const _PackagePanel({
    required this.label,
    required this.accent,
    required this.fill,
    required this.priceController,
    required this.quantityController,
    required this.unit,
    required this.onUnitChanged,
  });

  final String label;
  final Color accent;
  final Color fill;
  final TextEditingController priceController;
  final TextEditingController quantityController;
  final String unit;
  final ValueChanged<String?> onUnitChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: accent.withValues(alpha: 0.13)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: accent,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.7,
            ),
          ),
          const SizedBox(height: 15),
          _InputLabel(label: 'PRICE'),
          const SizedBox(height: 5),
          TextField(
            key: Key('$label-price'),
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _inputDecoration(prefix: '\$ '),
          ),
          const SizedBox(height: 10),
          const _InputLabel(label: 'PACKAGE SIZE'),
          const SizedBox(height: 5),
          Row(
            children: [
              Expanded(
                child: TextField(
                  key: Key('$label-quantity'),
                  controller: quantityController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: _inputDecoration(),
                ),
              ),
              const SizedBox(width: 6),
              SizedBox(
                width: 60,
                child: DropdownButtonFormField<String>(
                  key: Key('$label-unit'),
                  initialValue: unit,
                  isExpanded: true,
                  items: _units
                      .map(
                        (value) =>
                            DropdownMenuItem(value: value, child: Text(value)),
                      )
                      .toList(),
                  onChanged: onUnitChanged,
                  decoration: _inputDecoration(),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

InputDecoration _inputDecoration({String? prefix}) {
  return InputDecoration(
    prefixText: prefix,
    isDense: true,
    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(10),
      borderSide: BorderSide.none,
    ),
  );
}

class _InputLabel extends StatelessWidget {
  const _InputLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text(
      label,
      style: const TextStyle(
        color: _muted,
        fontSize: 9,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.45,
      ),
    );
  }
}

class _ComparisonResult {
  const _ComparisonResult({
    required this.unitPriceA,
    required this.unitPriceB,
    required this.commonUnit,
  });

  final double unitPriceA;
  final double unitPriceB;
  final String commonUnit;

  String get betterPackage {
    if (unitPriceA == unitPriceB) return 'Both packages cost the same';
    return unitPriceA < unitPriceB
        ? 'Package A is better value'
        : 'Package B is better value';
  }
}

class _ResultPanel extends StatelessWidget {
  const _ResultPanel({required this.result});

  final _ComparisonResult result;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('comparison-result'),
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF4EC),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            result.betterPackage,
            style: const TextStyle(
              color: _green,
              fontWeight: FontWeight.w800,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Package A: \$${result.unitPriceA.toStringAsFixed(2)} per '
            '${result.commonUnit}',
            style: const TextStyle(color: _ink, fontSize: 13),
          ),
          const SizedBox(height: 4),
          Text(
            'Package B: \$${result.unitPriceB.toStringAsFixed(2)} per '
            '${result.commonUnit}',
            style: const TextStyle(color: _ink, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
