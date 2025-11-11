import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  runApp(const ElementCombinerApp());
}

class ElementCombinerApp extends StatelessWidget {
  const ElementCombinerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Element Combiner',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blueAccent,
        useMaterial3: true,
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const ElementFinder(),
    );
  }
}

class ElementFinder extends StatefulWidget {
  const ElementFinder({super.key});

  @override
  State<ElementFinder> createState() => _ElementFinderState();
}

class _ElementFinderState extends State<ElementFinder>
    with SingleTickerProviderStateMixin {
  String? selectedElement1;
  String? selectedElement2;
  List<Compound> results = [];
  bool showResult = false;

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  final List<String> elements = [
    'Hydrogen', 'Oxygen', 'Sodium', 'Chlorine', 'Carbon', 'Iron', 'Nitrogen',
    'Sulfur', 'Phosphorus', 'Calcium', 'Potassium', 'Magnesium', 'Aluminum',
    'Silicon', 'Copper', 'Zinc', 'Fluorine', 'Helium', 'Argon',
  ];

  // Expanded database: Map key -> List of compounds. Each compound has 'name' and 'info' (short one-line).
  final Map<String, List<Compound>> combinations = {
    _key('hydrogen', 'oxygen'): [
      Compound('💧 Water (H₂O)', 'Essential liquid for life; solvent and coolant.'),
      Compound('🧪 Hydrogen Peroxide (H₂O₂)', 'Bleaching/disinfectant; oxidizer in small concentrations.'),
    ],
    _key('carbon', 'oxygen'): [
      Compound('🌫 Carbon Dioxide (CO₂)', 'Produced by respiration and combustion; greenhouse gas.'),
      Compound('🌫 Carbon Monoxide (CO)', 'Toxic gas from incomplete combustion.'),
    ],
    _key('iron', 'oxygen'): [
      Compound('🧱 Iron(III) Oxide (Rust, Fe₂O₃)', 'Common corrosion product of iron in presence of water/air.'),
      Compound('🧱 Iron(II) Oxide (FeO)', 'Found in metallurgy and certain magnetic materials.'),
    ],
    _key('nitrogen', 'oxygen'): [
      Compound('⚡ Nitric Oxide (NO)', 'Signaling molecule in biology; intermediate in combustion.'),
      Compound('⚡ Nitrogen Dioxide (NO₂)', 'Air pollutant formed in combustion; brown toxic gas.'),
      Compound('⚡ Nitrous Oxide (N₂O)', 'Used as anesthetic and greenhouse gas (laughing gas).'),
    ],
    _key('nitrogen', 'hydrogen'): [
      Compound('🌾 Ammonia (NH₃)', 'Fertilizer precursor; pungent gas used in industry.'),
    ],
    _key('sulfur', 'oxygen'): [
      Compound('☁️ Sulfur Dioxide (SO₂)', 'Produced by burning sulfur; causes acid rain.'),
      Compound('☁️ Sulfur Trioxide (SO₃)', 'Highly reactive oxide; forms sulfuric acid with water.'),
    ],
    _key('carbon', 'hydrogen'): [
      Compound('🔥 Methane (CH₄)', 'Simple hydrocarbon fuel and greenhouse gas.'),
      Compound('🔥 Ethane (C₂H₆)', 'Component of natural gas; feedstock in petrochemicals.'),
      Compound('🔥 Propane (C₃H₈)', 'Portable fuel commonly used for heating/cooking.'),
    ],
    _key('sodium', 'chlorine'): [
      Compound('🧂 Sodium Chloride (NaCl)', 'Table salt; essential electrolyte and preservative.'),
    ],
    _key('potassium', 'chlorine'): [
      Compound('🧂 Potassium Chloride (KCl)', 'Fertilizer and potassium supplement; salt substitute.'),
    ],
    _key('calcium', 'oxygen'): [
      Compound('🏗 Calcium Oxide (CaO)', 'Quicklime; used in cement and steelmaking.'),
      Compound('🏗 Calcium Hydroxide (Ca(OH)₂)', 'Slaked lime; used in water treatment and mortar.'),
    ],
    _key('magnesium', 'oxygen'): [
      Compound('⚙️ Magnesium Oxide (MgO)', 'Refractory material; used in furnaces and as supplement.'),
    ],
    _key('aluminum', 'oxygen'): [
      Compound('🏗 Aluminum Oxide (Al₂O₃)', 'Hard ceramic (alumina) used in abrasives and ceramics.'),
    ],
    _key('silicon', 'oxygen'): [
      Compound('💎 Silicon Dioxide (SiO₂)', 'Main component of sand and quartz; glassmaking feedstock.'),
    ],
    _key('copper', 'oxygen'): [
      Compound('🪙 Copper(I) Oxide (Cu₂O)', 'Copper red oxide; used in pigments and antifouling paints.'),
      Compound('🪙 Copper(II) Oxide (CuO)', 'Black oxide used in ceramics and as catalyst.'),
    ],
    _key('zinc', 'oxygen'): [
      Compound('⚙️ Zinc Oxide (ZnO)', 'Used in rubber, sunscreens, and as a semiconductor.'),
    ],
    _key('iron', 'sulfur'): [
      Compound('⚫ Iron Sulfide (FeS)', 'Occurs in minerals; used in some chemical processes.'),
    ],
    _key('hydrogen', 'chlorine'): [
      Compound('💨 Hydrogen Chloride (HCl)', 'A corrosive gas; forms hydrochloric acid in water.'),
      Compound('💧 Hydrochloric Acid (HCl + H₂O)', 'Strong acid used in labs and industry.'),
    ],
    _key('hydrogen', 'fluorine'): [
      Compound('💨 Hydrogen Fluoride (HF)', 'Reactive acid used in etching and fluoride chemistry.'),
    ],
    _key('phosphorus', 'oxygen'): [
      Compound('🔥 Phosphorus Pentoxide (P₄O₁₀)', 'Used as a powerful dehydrating agent.'),
    ],
    _key('calcium', 'phosphorus'): [
      Compound('🦴 Calcium Phosphate (Ca₃(PO₄)₂)', 'Key mineral in bones and fertilizers.'),
    ],
    // Keep any other combos you previously had — none removed.
    _key('sodium', 'oxygen'): [
      Compound('🧂 Sodium Oxide (Na₂O)', 'Basic oxide used in glass and ceramics production.'),
    ],
    _key('carbon', 'chlorine'): [
      Compound('🧪 Carbon Tetrachloride (CCl₄)', 'Formerly used as solvent; toxic to liver.'),
    ],
    _key('calcium', 'carbon'): [
      Compound('🏗 Calcium Carbide (CaC₂)', 'Produces acetylene gas when treated with water; used in industry.'),
    ],
  };

  static String _key(String a, String b) {
    final sorted = [a.toLowerCase(), b.toLowerCase()]..sort();
    return sorted.join('+');
  }

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
  }

  void findProduct() {
    if (selectedElement1 == null || selectedElement2 == null) {
      setState(() {
        results = [Compound('⚠️ Select elements', 'Please select two elements first.')];
        showResult = true;
      });
      _controller.forward(from: 0);
      return;
    }

    final e1 = selectedElement1!.toLowerCase();
    final e2 = selectedElement2!.toLowerCase();
    final key = _key(e1, e2);

    List<Compound>? found = combinations[key];

    // Smart suggestions: check if either element commonly forms compounds with oxygen or hydrogen
    if (found == null) {
      final withOxygen = combinations[_key(e1, 'oxygen')] ??
          combinations[_key(e2, 'oxygen')];
      final withHydrogen = combinations[_key(e1, 'hydrogen')] ??
          combinations[_key(e2, 'hydrogen')];

      if (withOxygen != null || withHydrogen != null) {
        found = [
          Compound(
            '🔍 No direct compound',
            'But related compounds with oxygen/hydrogen exist:',
          ),
          ...?withOxygen,
          ...?withHydrogen,
        ];
      }
    }

    setState(() {
      results = found ?? [Compound('❌ Unknown', 'No known product for this combination.')];
      showResult = true;
    });

    _controller.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated gradient background
          AnimatedContainer(
            duration: const Duration(seconds: 3),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0D47A1), Color(0xFF1976D2), Color(0xFF64B5F6)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),

          // Glassmorphic card center
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(25),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 15, sigmaY: 15),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 600),
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(25),
                        border:
                            Border.all(color: Colors.white.withOpacity(0.3), width: 1),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.black26.withOpacity(0.1),
                              blurRadius: 25,
                              spreadRadius: 1)
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ScaleTransition(
                            scale: _scaleAnimation,
                            child: const Icon(Icons.science_rounded,
                                size: 80, color: Colors.white),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'Element Combiner',
                            style: GoogleFonts.exo2(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'Discover what compounds form when elements combine!',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                                color: Colors.white70, fontSize: 16),
                          ),
                          const SizedBox(height: 30),

                          // Dropdown selectors
                          _buildDropdown(
                            label: 'Element 1',
                            icon: Icons.filter_1_rounded,
                            value: selectedElement1,
                            onChanged: (v) => setState(() => selectedElement1 = v),
                          ),
                          const SizedBox(height: 20),
                          _buildDropdown(
                            label: 'Element 2',
                            icon: Icons.filter_2_rounded,
                            value: selectedElement2,
                            onChanged: (v) => setState(() => selectedElement2 = v),
                          ),

                          const SizedBox(height: 35),

                          // Find button
                          GestureDetector(
                            onTap: findProduct,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 40, vertical: 16),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [Color(0xFF2196F3), Color(0xFF64B5F6)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(18),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.blueAccent.withOpacity(0.4),
                                      blurRadius: 15,
                                      offset: const Offset(0, 6))
                                ],
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: const [
                                  Icon(Icons.search, color: Colors.white),
                                  SizedBox(width: 10),
                                  Text(
                                    'Find Product',
                                    style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 30),

                          // Results list (cards)
                          if (showResult)
                            FadeTransition(
                              opacity: _fadeAnimation,
                              child: ScaleTransition(
                                scale: _scaleAnimation,
                                child: Column(
                                  children: results
                                      .map((r) => Container(
                                            width: double.infinity,
                                            margin:
                                                const EdgeInsets.symmetric(vertical: 8),
                                            padding: const EdgeInsets.all(14),
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: [
                                                  Colors.white.withOpacity(0.95),
                                                  Colors.blue.shade50.withOpacity(0.95)
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                              borderRadius: BorderRadius.circular(14),
                                              border: Border.all(
                                                  color:
                                                      Colors.white.withOpacity(0.6)),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  r.name,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 18,
                                                    fontWeight: FontWeight.w700,
                                                    color: Colors.black87,
                                                  ),
                                                ),
                                                const SizedBox(height: 6),
                                                Text(
                                                  r.info,
                                                  style: GoogleFonts.poppins(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w500,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ))
                                      .toList(),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required String label,
    required IconData icon,
    required String? value,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      dropdownColor: Colors.white,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: Colors.white),
        filled: true,
        fillColor: Colors.white.withOpacity(0.2),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: Colors.white),
        ),
        labelStyle: const TextStyle(color: Colors.white),
      ),
      style: const TextStyle(color: Colors.black, fontSize: 16),
      items: elements.map((e) {
        return DropdownMenuItem(value: e, child: Text(e));
      }).toList(),
      onChanged: onChanged,
    );
  }
}

// Simple container class for compound data
class Compound {
  final String name;
  final String info;
  Compound(this.name, this.info);
}
