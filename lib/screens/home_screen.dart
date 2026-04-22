import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:recycle_app/screens/centers_screen.dart';
import 'package:recycle_app/screens/eco_tips_screen.dart';
import 'package:recycle_app/screens/history_screen.dart';
import 'package:recycle_app/screens/leaderboard_screen.dart';
import 'package:recycle_app/screens/profile_screen.dart';
import 'package:recycle_app/screens/reward_screen.dart';
import 'package:recycle_app/screens/scan_screen.dart';
import 'package:recycle_app/screens/schedule_pickup_screen.dart';
import 'package:recycle_app/widgets/information_sheet.dart';
import '../providers/eco_provider.dart';
import '../widgets/eco_elements.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  // List of screens for the navigation bar
  final List<Widget> _pages = [
    const HomeContent(),
    const HistoryScreen(),
    //const LeaderboardScreen(),
    const RewardsScreen(),
    const ProfileScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(index: _selectedIndex, children: _pages),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: const Color(0xFF2D6A4F),
        unselectedItemColor: Colors.grey,
        showSelectedLabels: true,
        showUnselectedLabels: true,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home_filled), label: "Home"),
          BottomNavigationBarItem(
            icon: Icon(Icons.history_rounded),
            label: "History",
          ),
          // BottomNavigationBarItem(
          //   icon: CircleAvatar(
          //     backgroundColor: Color(0xFF2D6A4F),
          //     radius: 20,
          //     child: Icon(Icons.leaderboard_rounded, color: Colors.white, size: 20),
          //   ),
          //   label: "Community",
          // ),
          BottomNavigationBarItem(
            icon: Icon(Icons.redeem_rounded),
            label: "Rewards",
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}

/// This widget contains your original Dashboard UI
class HomeContent extends StatelessWidget {
  const HomeContent({super.key});

  // void _showEcoTipsDialog(BuildContext context) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       title: const Text("Daily Eco Tips 🌱", style: TextStyle(color: Color(0xFF1B4332), fontWeight: FontWeight.bold)),
  //       content: Column(
  //         mainAxisSize: MainAxisSize.min,
  //         crossAxisAlignment: CrossAxisAlignment.start,
  //         children: const [
  //           Text("• Wash plastic containers before recycling."),
  //           SizedBox(height: 10),
  //           Text("• Remove plastic tape from cardboard boxes."),
  //           SizedBox(height: 10),
  //           Text("• Don't recycle greasy pizza boxes."),
  //           SizedBox(height: 10),
  //           Text("• Keep recyclables loose, not in plastic bags."),
  //         ],
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: const Text("Got it!", style: TextStyle(color: Color(0xFF2D6A4F))),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  @override
  Widget build(BuildContext context) {
    final ecoProvider = Provider.of<EcoProvider>(context);

    return ecoProvider.isLoading
        ? const Center(
            child: CircularProgressIndicator(color: Color(0xFF1B4332)),
          )
        : RefreshIndicator(
            onRefresh: () => ecoProvider.fetchUserData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: Column(
                children: [
                  _buildHeader(context, ecoProvider),
                  Padding(
                    padding: const EdgeInsets.all(20.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildImpactGrid(ecoProvider),
                        const SizedBox(height: 25),
                        _buildSectionTitle("Quick Actions"),
                        const SizedBox(height: 15),
                        _buildQuickActions(context),
                        const SizedBox(height: 25),
                        _buildSectionTitle("Waste Categories"),
                        const SizedBox(height: 15),
                        _buildCategories(context),
                        const SizedBox(height: 25),
                        _buildRewardsCard(ecoProvider),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
  }

  Widget _buildHeader(BuildContext context, EcoProvider provider) {
    final String displayName = provider.userName ?? "User";
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 30),
      decoration: const BoxDecoration(
        color: Color(0xFF1B4332),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Row(
        children: [
          const CircleAvatar(
            radius: 25,
            backgroundColor: Color(0xFF95D5B2),
            child: Icon(Icons.person, color: Color(0xFF1B4332)),
          ),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hello, $displayName 🌱",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Text(
                "Ready to save the planet?",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
            ],
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF1B4332),
      ),
    );
  }

  Widget _buildImpactGrid(EcoProvider provider) {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      crossAxisSpacing: 15,
      mainAxisSpacing: 15,
      childAspectRatio: 1.4,
      children: [
        ImpactCard(
          title: "Waste Recycled",
          value: "${provider.stats.totalWeight} kg",
          icon: Icons.recycling_rounded,
          gradient: const [Color(0xFF40916C), Color(0xFF1B4332)],
        ),
        ImpactCard(
          title: "Trees Saved",
          value: "${provider.stats.treesSaved} Trees",
          icon: Icons.park_rounded,
          gradient: const [Color(0xFF95D5B2), Color(0xFF40916C)],
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _actionItem(
          context,
          Icons.local_shipping_outlined,
          'Pickup',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const SchedulePickupScreen()),
          ),
        ),
        _actionItem(
          context,
          Icons.map_outlined,
          'Centers',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RecyclingCentersScreen()),
          ),
        ),

        _actionItem(
            context,
            Icons.lightbulb_outline_rounded,
            'Eco Tips',
                () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const EcoTipsScreen()),
                  );
            }
        ),

        _actionItem(
          context,
          Icons.stars_rounded,
          'Rewards',
          () => Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RewardsScreen()),
          ),
        ),
      ],
    );
  }

  Widget _actionItem(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(15),
              boxShadow: const [
                BoxShadow(color: Colors.black12, blurRadius: 10),
              ],
            ),
            child: Icon(icon, color: const Color(0xFF2D6A4F)),
          ),
          const SizedBox(height: 8),
          Text(label, style: const TextStyle(fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildCategories(BuildContext context) {
    // Added BuildContext
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _categoryItem(context, "Plastic", Icons.recycling_rounded, Colors.blue),
        const SizedBox(width: 15),
        _categoryItem(
          context,
          "Paper",
          Icons.description_rounded,
          Colors.orange,
        ),
        const SizedBox(width: 15),
        _categoryItem(
          context,
          "Metal",
          Icons.precision_manufacturing_rounded,
          Colors.blueGrey,
        ),
        const SizedBox(width: 15),
        _categoryItem(context, "E-Waste", Icons.devices_rounded, Colors.purple),
      ],
    );
  }

  Widget _categoryItem(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
  ) {
    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true, // Allows for more content
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
          ),
          builder: (context) =>
              CategoryInfoSheet(category: label, icon: icon, color: color),
        );
      },
      child: CategoryChip(label: label, icon: icon, color: color),
    );
  }

  Widget _buildRewardsCard(EcoProvider provider) {
    double progress = (provider.stats.points % 500) / 500;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1B4332), Color(0xFF081C15)],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Eco Points: ${provider.stats.points}",
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Icon(Icons.emoji_events_rounded, color: Colors.yellow.shade700),
            ],
          ),
          const SizedBox(height: 15),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white24,
            color: Colors.green.shade400,
            borderRadius: BorderRadius.circular(10),
          ),
          const SizedBox(height: 10),
          Text(
            "${500 - (provider.stats.points % 500)} points until your next Carbon Warrior badge!",
            style: const TextStyle(color: Colors.white70, fontSize: 12),
          ),
        ],
      ),
    );
  }
}
