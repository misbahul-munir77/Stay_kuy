import 'package:flutter/material.dart';

//////////////////////////////////////////////////////////

// ========== HALAMAN FILTER HOTEL ======================

//////////////////////////////////////////////////////////

class FilterPage extends StatefulWidget {
  // ignore: use_super_parameters
  const FilterPage({Key? key}) : super(key: key);

  @override
  State<FilterPage> createState() => _FilterPageState();
}

class _FilterPageState extends State<FilterPage> {
  double distance = 0;
  RangeValues priceRange = const RangeValues(200000, 700000);

  // Controller untuk input fitur hotel
  final TextEditingController aulaController = TextEditingController();
  final TextEditingController gymController = TextEditingController();
  final TextEditingController spaController = TextEditingController();
  final TextEditingController kolamController = TextEditingController();

  @override
  void dispose() {
    // Membersihkan controller agar tidak terjadi memory leak
    aulaController.dispose();
    gymController.dispose();
    spaController.dispose();
    kolamController.dispose();
    super.dispose();
  }

  void resetFilter() {
    setState(() {
      distance = 0;
      priceRange = const RangeValues(200000, 700000);
      aulaController.clear();
      gymController.clear();
      spaController.clear();
      kolamController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color.fromARGB(255, 236, 233, 233),
      appBar: AppBar(
        backgroundColor: const Color.fromARGB(255, 236, 233, 233),
        elevation: 0,
        title: const Text(
          "Filter",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Container(
        margin: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // =================== HOTEL TERDEKAT ===================
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  "Hotel Terdekat",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap: resetFilter,
                  child: const Text(
                    "Bersihkan",
                    style: TextStyle(
                        color: Colors.blue, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                const Text("Dalam meter"),
                const SizedBox(width: 10),
                Expanded(
                  child: TextField(
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(20),
                      ),
                      hintText: "0 ",
                    ),
                    onChanged: (value) {
                      setState(() {
                        distance = double.tryParse(value) ?? 0;
                      });
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),

            // =================== FITUR HOTEL ===================
            const Text(
              "Fitur Hotel",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Cari hotel dengan fitur lengkap sesuai kemauan anda!",
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 10),
            _buildNumberInput(Icons.meeting_room, "Aula", aulaController),
            _buildNumberInput(Icons.fitness_center, "Ruang Gym", gymController),
            _buildNumberInput(Icons.spa, "Ruang Spa", spaController),
            _buildNumberInput(Icons.pool, "Kolam Renang", kolamController),
            const Divider(height: 30, thickness: 1),

            // =================== HARGA HOTEL ===================
            const Text(
              "Jangkauan Harga",
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Text(
              "Cari hotel dengan harga sesuai kemauan anda!",
              style: TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 8),
            Text(
              "Rp ${priceRange.start.toStringAsFixed(0)} - Rp ${priceRange.end.toStringAsFixed(0)}",
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            RangeSlider(
              values: priceRange,
              min: 0,
              max: 5000000,
              divisions: 100,
              activeColor: Colors.blue,
              labels: RangeLabels(
                "Rp ${priceRange.start.toStringAsFixed(0)}",
                "Rp ${priceRange.end.toStringAsFixed(0)}",
              ),
              onChanged: (RangeValues values) {
                setState(() {
                  priceRange = values;
                });
              },
            ),
            const SizedBox(height: 30),

            // =================== TOMBOL FILTER ===================
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                padding:
                    const EdgeInsets.symmetric(horizontal: 30, vertical: 14),
              ),
              onPressed: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Filter diterapkan!")),
                );
              },
              child: const Text(
                "Filter",
                style: TextStyle(fontSize: 18, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =================== CUSTOM INPUT ===================
  Widget _buildNumberInput(
      IconData icon, String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Icon(icon, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Text(label, style: const TextStyle(fontSize: 16)),
          ),
          SizedBox(
            width: 100,
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                hintText: "0",
              ),
            ),
          ),
        ],
      ),
    );
  }
}
