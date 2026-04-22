import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  // Current selected filter. "All" means no filter applied.
  String selectedFilter = "All";
  final List<String> categories = ["All", "Plastic", "Paper", "Metal", "E-Waste"];

  final String? userId = FirebaseAuth.instance.currentUser?.uid;

  String _formatDate(dynamic date) {
    if (date is Timestamp) {
      return DateFormat('MMM dd').format(date.toDate());
    } else if (date is String) {
      return date; // If it's already a string, just return it
    }
    return "N/A";
  }

  @override
  Widget build(BuildContext context) {
    if (userId == null) {
      return const Scaffold(body: Center(child: Text("Please login to view history")));
    }

    // 2. Updated Query Path: Pointing to the User's sub-collection
    Query query = FirebaseFirestore.instance
        .collection('Users')
        .doc(userId)
        .collection('pickups')
        .orderBy('createdAt', descending: true); // Using createdAt for accurate history sorting

    // 3. Apply category filter if not "All"
    if (selectedFilter != "All") {
      query = query.where('wasteType', isEqualTo: selectedFilter);
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pickup History", style: TextStyle(color: Color(0xFF1B4332), fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter Bar
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
            child: Row(
              children: categories.map((category) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Text(category),
                    selected: selectedFilter == category,
                    selectedColor: const Color(0xFF2D6A4F),
                    labelStyle: TextStyle(
                      color: selectedFilter == category ? Colors.white : Colors.black,
                    ),
                    onSelected: (bool selected) {
                      setState(() {
                        selectedFilter = category;
                      });
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // Firestore List
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: query.snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) return Center(child: Text("${snapshot.error}", textAlign: TextAlign.center));
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFF1B4332)));
                }

                final docs = snapshot.data!.docs;
                if (docs.isEmpty) {
                  return const Center(child: Text("No pickups found for this category."));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(15),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    var data = docs[index].data() as Map<String, dynamic>;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 15),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF95D5B2).withOpacity(0.3),
                          child: Icon(_getIcon(data['wasteType']), color: const Color(0xFF1B4332)),
                        ),
                        title: Text(data['wasteType'] ?? "Unknown Waste",
                            style: const TextStyle(fontWeight: FontWeight.bold)),
                        //subtitle: Text("${DateFormat('MMM dd').format(data['date'].toDate())} - ${data['time']}\n${data['address']}"),
                        subtitle: Text("${_formatDate(data['date'])} - ${data['time']}\n${data['address']}\n${data['weight'] ?? 0} KG Recycled"),
                        trailing: _buildStatusChip(data['status']),
                        isThreeLine: true,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  // Helper to show status colors
  Widget _buildStatusChip(String? status) {
    Color color = status == "Completed" ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Text(status ?? "Pending", style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold)),
    );
  }

  // Helper to get icons based on waste type
  IconData _getIcon(String? type) {
    switch (type?.toLowerCase()) {
      case 'plastic': return Icons.layers_outlined;
      case 'paper': return Icons.description_outlined;
      case 'metal': return Icons.precision_manufacturing_outlined;
      default: return Icons.recycling;
    }
  }
}