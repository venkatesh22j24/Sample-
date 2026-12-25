import 'package:material_ui/material_ui.dart';

const _ink = Color(0xFF172B25);
const _green = Color(0xFF27745B);
const _muted = Color(0xFF75817B);
const _canvas = Color(0xFFF5F7F3);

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
      home: const ComparisonHomePage(),
    );
  }
}

class ComparisonHomePage extends StatelessWidget {
  const ComparisonHomePage({super.key});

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
                      'A simple side-by-side comparison',
                      style: TextStyle(color: _muted, fontSize: 13),
                    ),
                    const SizedBox(height: 20),
                    const Row(
                      children: [
                        Expanded(
                          child: _PackagePanel(
                            label: 'PACKAGE A',
                            accent: Color(0xFF27745B),
                            fill: Color(0xFFF0F7F2),
                          ),
                        ),
                        SizedBox(width: 11),
                        Expanded(
                          child: _PackagePanel(
                            label: 'PACKAGE B',
                            accent: Color(0xFF5777B5),
                            fill: Color(0xFFF1F4FA),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Container(
                      height: 54,
                      decoration: BoxDecoration(
                        color: _green,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Compare unit prices',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(width: 9),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 18,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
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
                        'Compare the price for the same amount to find '
                        'which package offers better value.',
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
  });

  final String label;
  final Color accent;
  final Color fill;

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
          const _PlaceholderValue(label: 'PRICE', value: '\$ —'),
          const SizedBox(height: 10),
          const _PlaceholderValue(label: 'PACKAGE SIZE', value: 'e.g. 500 g'),
        ],
      ),
    );
  }
}

class _PlaceholderValue extends StatelessWidget {
  const _PlaceholderValue({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: _muted,
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.45,
          ),
        ),
        const SizedBox(height: 5),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: value == '\$ —' ? _ink : _muted,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
