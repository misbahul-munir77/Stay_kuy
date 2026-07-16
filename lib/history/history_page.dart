import 'package:flutter/material.dart';
import 'waiting_page.dart';
import 'completed_page.dart';
import 'cancelled_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  int _tabIndex = 0; // Tab aktif

  @override
  Widget build(BuildContext context) {
    final tabs = ["Mendatang", "Selesai", "Dibatalkan"];
    final pages = const [
      WaitingPage(),
      CompletedPage(),
      CancelledPage(),
    ];

    return Container(
      color: const Color(0xFFF8F9FB),
      child: Column(
        children: [
          // AppBar replacement
          Container(
            color: Colors.white,
            padding: EdgeInsets.only(
              top: MediaQuery.of(context).padding.top,
              bottom: 12,
            ),
            child: const Center(
              child: Text(
                "Pemesanan saya",
                style: TextStyle(
                  color: Colors.black87,
                  fontWeight: FontWeight.w600,
                  fontSize: 18,
                ),
              ),
            ),
          ),
          Expanded(
            child: Column(
              children: [
                const SizedBox(height: 12),
                // Custom Tab Buttons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: List.generate(tabs.length, (index) {
                      final isActive = _tabIndex == index;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: GestureDetector(
                            onTap: () => setState(() => _tabIndex = index),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: isActive ? const Color(0xFF009BEB) : Colors.white,
                                borderRadius: BorderRadius.circular(10),
                                boxShadow: [
                                  if (!isActive)
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 4,
                                      offset: const Offset(0, 2),
                                    ),
                                ],
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Text(
                                  tabs[index],
                                  style: TextStyle(
                                    color: isActive ? Colors.white : Colors.black54,
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 16),
                // Tab Content
                Expanded(child: pages[_tabIndex]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
