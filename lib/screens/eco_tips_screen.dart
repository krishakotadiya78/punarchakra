import 'package:flutter/material.dart';

class EcoTipsScreen extends StatelessWidget {
  const EcoTipsScreen({super.key});

  // List of unique tips
  static const List<Map<String, String>> _allTips = [
    {
      "title": "Wash Before You Toss",
      "description": "Food residue can contaminate an entire batch of recycling. Always rinse your plastic and glass containers.",
      "icon": "🧼"
    },
    {
      "title": "The Pizza Box Rule",
      "description": "Greasy pizza boxes cannot be recycled because the oil ruins the paper fibers. Compost the greasy part instead!",
      "icon": "🍕"
    },
    {
      "title": "No Plastic Bags",
      "description": "Never put your recyclables in plastic bags. They get caught in the sorting machinery at the facility.",
      "icon": "🚫"
    },
    {
      "title": "Bottle Caps Matter",
      "description": "Squeeze the air out of plastic bottles and screw the cap back on before recycling them.",
      "icon": "🍼"
    },
    {
      "title": "E-Waste is Special",
      "description": "Batteries and old phones contain toxic chemicals. Never put them in your home bin; take them to a certified center.",
      "icon": "🔋"
    },
    {
      "title": "Think Beyond Plastic",
      "description": "Try bar soaps and shampoos instead of bottled ones to reduce your plastic footprint significantly.",
      "icon": "🧼"
    },
  ];

  Map<String, String> _getDailyTip() {
    // This logic ensures the tip changes every day but stays the same for the whole day
    int dayOfYear = DateTime.now().difference(DateTime(DateTime.now().year, 1, 1)).inDays;
    return _allTips[dayOfYear % _allTips.length];
  }

  @override
  Widget build(BuildContext context) {
    final dailyTip = _getDailyTip();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Daily Eco Tip"),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              dailyTip['icon']!,
              style: const TextStyle(fontSize: 80),
            ),
            const SizedBox(height: 20),
            Text(
              dailyTip['title']!,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4332),
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFD8F3DC),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFB7E4C7)),
              ),
              child: Text(
                dailyTip['description']!,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 18,
                  height: 1.5,
                  color: Color(0xFF2D6A4F),
                ),
              ),
            ),
            const SizedBox(height: 40),
            const Text(
              "Come back tomorrow for a new tip!",
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            )
          ],
        ),
      ),
    );
  }
}