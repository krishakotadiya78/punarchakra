import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class LeaderboardScreen extends StatelessWidget {
  const LeaderboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Community Leaderboard"),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: StreamBuilder<QuerySnapshot>(
        // Fetching users collection, ordered by 'points' in descending order
        stream: FirebaseFirestore.instance
            .collection('users')
            .orderBy('points', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}"));
          }

          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(child: Text("No users found."));
          }

          final users = snapshot.data!.docs;

          return ListView.builder(
            itemCount: users.length,
            padding: const EdgeInsets.all(15),
            itemBuilder: (context, index) {
              final userData = users[index].data() as Map<String, dynamic>;
              final String name = userData['name'] ?? 'Anonymous';
              final int points = userData['points'] ?? 0;

              // Styling for top 3 winners
              Color avatarColor;
              if (index == 0) avatarColor = const Color(0xFFFFD700); // Gold
              else if (index == 1) avatarColor = const Color(0xFFC0C0C0); // Silver
              else if (index == 2) avatarColor = const Color(0xFFCD7F32); // Bronze
              else avatarColor = Colors.grey[200]!;

              return Card(
                elevation: index < 3 ? 4 : 1,
                margin: const EdgeInsets.only(bottom: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: avatarColor,
                    child: Text(
                      "${index + 1}",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: index < 3 ? Colors.black : Colors.grey[700],
                      ),
                    ),
                  ),
                  title: Text(
                    name,
                    style: TextStyle(
                      fontWeight: index < 3 ? FontWeight.bold : FontWeight.normal,
                      fontSize: 16,
                    ),
                  ),
                  subtitle: Text("$points points"),
                  trailing: Icon(
                    Icons.eco_rounded,
                    color: index < 3 ? const Color(0xFF2D6A4F) : Colors.grey[400],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}