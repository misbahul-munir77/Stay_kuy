import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

/// ============================================================================
///  FILTER PAGE - Halaman Filter Hotel
/// ============================================================================

class FilterPage extends StatefulWidget {
  const FilterPage({super.key});

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  // State untuk distance
  final TextEditingController _distanceController = TextEditingController();
  double _distance = 0;

  // State untuk price range
  RangeValues _priceRange = const RangeValues(200000, 700000);
  final TextEditingController _startPriceController = TextEditingController();

  // State untuk fitur hotel
  final TextEditingController _aulaController = TextEditingController();
  final TextEditingController _gymController = TextEditingController();
  final TextEditingController _spaController = TextEditingController();
  final TextEditingController _kolamController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _updatePriceDisplay();
    _startPriceController.text = _formatPrice(_priceRange.start.toInt());
  }

  @override
  void dispose() {
    _distanceController.dispose();
    _startPriceController.dispose();
    _aulaController.dispose();
    _gymController.dispose();
    _spaController.dispose();
    _kolamController.dispose();
    super.dispose();
  }

  String _formatPrice(int price) {
    final formatter = NumberFormat('#,###', 'id_ID');
    return formatter.format(price);
  }

  void _updatePriceDisplay() {
    _startPriceController.text = _formatPrice(_priceRange.start.toInt());
  }

  void _resetFilter() {
    setState(() {
      _distance = 0;
      _distanceController.clear();
      _priceRange = const RangeValues(200000, 700000);
      _updatePriceDisplay();
      _aulaController.clear();
      _gymController.clear();
      _spaController.clear();
      _kolamController.clear();
    });
  }

  void _applyFilter() {
    // TODO: Implementasi logika filter
    Navigator.pop(context, {
      'distance': _distance,
      'priceRange': _priceRange,
      'features': {
        'aula': _aulaController.text,
        'gym': _gymController.text,
        'spa': _spaController.text,
        'kolam': _kolamController.text,
      },
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey.shade200,
      body: SafeArea(
        child: Column(
          children: [
            // Header dengan back button dan title
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.arrow_back_ios_new,
                        color: Colors.black87,
                        size: 18,
                      ),
                    ),
                  ),
                  const Expanded(
                    child: Center(
                      child: Text(
                        'Filter',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 40), // Balance untuk back button
                ],
              ),
            ),

            // White card container dengan konten filter
            Expanded(
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Tombol Bersihkan di kanan atas
                      Row(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          TextButton(
                            onPressed: _resetFilter,
                            child: const Text(
                              'Bersihkan',
                              style: TextStyle(
                                color: Color(0xFF03A9F4),
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      // Section: Hotel Terdekat
                      _buildSectionHeader(
                        'Hotel Terdekat',
                        'Cari hotel dengan jarak terdekat sesuai kemauan anda!',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Dalam meter',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _distanceController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF03A9F4),
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    setState(() {
                                      _distance = double.tryParse(value) ?? 0;
                                    });
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 32),

                      // Section: Fitur Hotel
                      _buildSectionHeader(
                        'Fitur Hotel',
                        'Cari hotel dengan fitur lengkap sesuai kemauan anda!',
                      ),
                      const SizedBox(height: 16),
                      _buildFeatureInput(
                        icon: Icons.business,
                        label: 'Aula',
                        controller: _aulaController,
                      ),
                      const SizedBox(height: 12),
                      _buildFeatureInput(
                        icon: Icons.fitness_center,
                        label: 'Ruang Gym',
                        controller: _gymController,
                      ),
                      const SizedBox(height: 12),
                      _buildFeatureInput(
                        icon: Icons.spa,
                        label: 'Ruang Spa',
                        controller: _spaController,
                      ),
                      const SizedBox(height: 12),
                      _buildFeatureInput(
                        icon: Icons.pool,
                        label: 'Kolam Renang',
                        controller: _kolamController,
                      ),

                      const SizedBox(height: 32),

                      // Section: Jangkauan Harga
                      _buildSectionHeader(
                        'Jangkauan Harga',
                        'Cari hotel dengan harga sesuai kemauan anda!',
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Harga awal (Rp)',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                TextField(
                                  controller: _startPriceController,
                                  keyboardType: TextInputType.number,
                                  decoration: InputDecoration(
                                    hintText: '0',
                                    hintStyle: TextStyle(
                                      color: Colors.grey.shade400,
                                      fontSize: 14,
                                    ),
                                    filled: true,
                                    fillColor: Colors.grey.shade50,
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(
                                        color: Colors.grey.shade300,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: const BorderSide(
                                        color: Color(0xFF03A9F4),
                                        width: 2,
                                      ),
                                    ),
                                    contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 12,
                                    ),
                                  ),
                                  onChanged: (value) {
                                    final price = int.tryParse(
                                      value.replaceAll('.', ''),
                                    );
                                    if (price != null && price >= 0) {
                                      setState(() {
                                        _priceRange = RangeValues(
                                          price.toDouble(),
                                          _priceRange.end,
                                        );
                                      });
                                    }
                                  },
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Display current range
                      Text(
                        'Rp. ${_formatPrice(_priceRange.start.toInt())} - Rp. ${_formatPrice(_priceRange.end.toInt())}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Range Slider
                      RangeSlider(
                        values: _priceRange,
                        min: 0,
                        max: 5000000,
                        divisions: 100,
                        activeColor: const Color(0xFF03A9F4),
                        inactiveColor: Colors.grey.shade300,
                        labels: RangeLabels(
                          'Rp. ${_formatPrice(_priceRange.start.toInt())}',
                          'Rp. ${_formatPrice(_priceRange.end.toInt())}',
                        ),
                        onChanged: (RangeValues values) {
                          setState(() {
                            _priceRange = values;
                            _updatePriceDisplay();
                          });
                        },
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),

            // Tombol Filter di bawah
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: SafeArea(
                child: SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _applyFilter,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF03A9F4),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      elevation: 0,
                    ),
                    child: const Text(
                      'Filter',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, String description) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildFeatureInput({
    required IconData icon,
    required String label,
    required TextEditingController controller,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 24,
          color: Colors.grey.shade700,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
              color: Colors.black87,
            ),
          ),
        ),
        const SizedBox(width: 12),
        SizedBox(
          width: 100,
          child: TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            decoration: InputDecoration(
              hintText: '0',
              hintStyle: TextStyle(
                color: Colors.grey.shade400,
                fontSize: 14,
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: Colors.grey.shade300,
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color(0xFF03A9F4),
                  width: 2,
                ),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
