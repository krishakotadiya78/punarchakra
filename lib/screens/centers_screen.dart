import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class RecyclingCentersScreen extends StatelessWidget {
  const RecyclingCentersScreen({super.key});

  // Function to open Google Maps
  Future<void> _openMap() async {
    const String googleMapsUrl = "https://www.google.com/maps/search/recycling+centers+near+me";
    final Uri url = Uri.parse(googleMapsUrl);
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA), // Subtle light background
      appBar: AppBar(
        title: const Text("Locate Centers", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B4332),
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Stack(
        children: [
          // Header Background Green
          Container(
            height: 120,
            decoration: const BoxDecoration(
              color: Color(0xFF1B4332),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                _buildNearestCenterCard(),
                const SizedBox(height: 25),
                const Text(
                  "Quick Actions",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1B4332)),
                ),
                const SizedBox(height: 15),
                _buildActionTile(
                  icon: Icons.map_rounded,
                  title: "View All Centers on Map",
                  subtitle: "Open Google Maps to see all drop-off points",
                  onTap: _openMap,
                ),
                _buildActionTile(
                  icon: Icons.info_outline_rounded,
                  title: "What can I recycle?",
                  subtitle: "Check accepted items guidelines",
                  onTap: () => Navigator.pop(context), // Goes back to categories
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNearestCenterCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(25),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFD8F3DC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.location_on, color: Color(0xFF1B4332)),
              ),
              const SizedBox(width: 12),
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Nearest Center", style: TextStyle(color: Colors.grey, fontSize: 12, fontWeight: FontWeight.w600)),
                  Text("Green Earth Hub", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const Spacer(),
              const Text("1.2 km", style: TextStyle(color: Color(0xFF2D6A4F), fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 20),
          const Text("Address: 123 Eco Lane, Sector 5", style: TextStyle(color: Colors.black54)),
          const SizedBox(height: 8),
          const Text("Accepted: Plastic, Paper, Metal", style: TextStyle(color: Colors.black54)),
          const Divider(height: 30),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _openMap,
              icon: const Icon(Icons.directions_rounded, color: Colors.white),
              label: const Text("Get Directions", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1B4332),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: const Color(0xFF1B4332)),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
        trailing: const Icon(Icons.chevron_right, color: Colors.grey),
      ),
    );
  }
}