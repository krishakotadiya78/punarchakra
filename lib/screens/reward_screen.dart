import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/eco_provider.dart';

class RewardsScreen extends StatelessWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ecoProvider = Provider.of<EcoProvider>(context);
    final stats = ecoProvider.stats;

    // Logic: 1 Tree per 10 KG
    int treesPlanted = (stats.totalWeight / 10).floor();
    double treeProgress = (stats.totalWeight % 10) / 10;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text("Eco Rewards", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B4332),
        elevation: 0,
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Top Points Banner
            _buildPointsBanner(stats.points),

            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Tree Planting Progress
                  _buildTreeProgressCard(treesPlanted, treeProgress, stats.totalWeight),

                  const SizedBox(height: 25),
                  const Text("Available Rewards",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4332))),
                  const SizedBox(height: 15),

                  // Reward Items
                  _buildRewardItem("Amazon Gift Card", "500 Points", Icons.shopping_bag, Colors.orange),
                  _buildRewardItem("Eco-Friendly Kit", "1200 Points", Icons.card_giftcard, Colors.blue),
                  _buildRewardItem("Discount Voucher", "300 Points", Icons.confirmation_number, Colors.purple),
                  _buildRewardItem("Forest Donor Badge", "2000 Points", Icons.verified, Colors.teal),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPointsBanner(int points) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 30),
      decoration: const BoxDecoration(
        color: Color(0xFF1B4332),
        borderRadius: BorderRadius.only(bottomLeft: Radius.circular(30), bottomRight: Radius.circular(30)),
      ),
      child: Column(
        children: [
          const Text("Your Current Balance", style: TextStyle(color: Colors.white70, fontSize: 16)),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.stars_rounded, color: Colors.yellow, size: 40),
              const SizedBox(width: 10),
              Text("$points", style: const TextStyle(color: Colors.white, fontSize: 45, fontWeight: FontWeight.bold)),
            ],
          ),
          const Text("Eco Points", style: TextStyle(color: Colors.white, fontSize: 18)),
        ],
      ),
    );
  }

  Widget _buildTreeProgressCard(int planted, double progress, double totalWeight) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.park_rounded, color: Color(0xFF2D6A4F), size: 30),
              const SizedBox(width: 15),
              const Expanded(
                child: Text("One Tree per 10 KG Recycled",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
              Text("$planted Planted", style: const TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: const Color(0xFFD8F3DC),
            color: const Color(0xFF40916C),
            minHeight: 12,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 10),
          Text("${(10 - (totalWeight % 10)).toStringAsFixed(1)} KG more to plant your next tree!",
              style: const TextStyle(color: Colors.grey, fontSize: 13)),
        ],
      ),
    );
  }

  Widget _buildRewardItem(String title, String cost, IconData icon, Color color) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text("Cost: $cost"),
        trailing: ElevatedButton(
          onPressed: () {},
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1B4332),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
          ),
          child: const Text("Redeem", style: TextStyle(color: Colors.white, fontSize: 12)),
        ),
      ),
    );
  }
}