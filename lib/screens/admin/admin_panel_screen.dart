import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminPanelScreen extends StatefulWidget {
  const AdminPanelScreen({super.key});

  @override
  State<AdminPanelScreen> createState() => _AdminPanelScreenState();
}

class _AdminPanelScreenState extends State<AdminPanelScreen> {

  // 1. Updated: Use DocumentReference instead of just docID
  // because we are using a collectionGroup query
  Future<void> _approvePickup(DocumentReference docRef, double weight) async {
    try {

      int earnedPoints = (weight * 10).toInt();
      await docRef.update({
        'status': 'Completed',
        'weight': weight,
        'approvedAt': FieldValue.serverTimestamp(),
      });


      DocumentReference userRef = docRef.parent.parent!;
      await userRef.update({
        'points': FieldValue.increment(earnedPoints),
        'totalWeight' : FieldValue.increment(weight),
      });


      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Pickup Approved: $weight KG recorded!")),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    }
  }

  void _showWeightDialog(DocumentReference docRef) {
    final TextEditingController weightController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Enter Recycle Weight",
            style: TextStyle(color: Color(0xFF1B4332), fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Please enter the total weight of the items collected in KG."),
            const SizedBox(height: 15),
            TextField(
              controller: weightController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: "Weight (KG)",
                hintText: "e.g. 5.5",
                prefixIcon: const Icon(Icons.scale, color: Color(0xFF2D6A4F)),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF1B4332)),
            onPressed: () {
              double? weight = double.tryParse(weightController.text);
              if (weight != null && weight > 0) {
                Navigator.pop(context);
                _approvePickup(docRef, weight); // Use the reference
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Please enter a valid weight")),
                );
              }
            },
            child: const Text("Confirm & Complete", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.logout, color: Colors.white,),
          ),
        ],
        title: const Text("Admin: Manage All Pickups",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF1B4332),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: StreamBuilder<QuerySnapshot>(
        // 2. KEY CHANGE: Use collectionGroup to find 'pickups' in ALL user docs
        stream: FirebaseFirestore.instance
            .collectionGroup('pickups')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            // NOTE: If you get an error about "Indexes", click the link in the
            // Flutter Debug Console to create the required Firebase Index.
            return Center(child: Text("Error: ${snapshot.error}"));
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF1B4332)));
          }

          final docs = snapshot.data!.docs;
          if (docs.isEmpty) {
            return const Center(child: Text("No pickup requests found."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(15),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              var data = docs[index].data() as Map<String, dynamic>;
              DocumentReference pickupRef = docs[index].reference; // Get specific path
              DocumentReference userRef = pickupRef.parent.parent!;
              String status = data['status'] ?? "Pending";
              bool isPending = status == "Pending";

              return Card(
                elevation: 4,
                margin: const EdgeInsets.only(bottom: 15),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      FutureBuilder(
                        future: userRef.get(),
                        builder: (context, userSnapshot) {
                          String userName = "Loading...";
                          if (userSnapshot.hasData && userSnapshot.data!.exists) {
                            userName = userSnapshot.data!.get('fullName') ?? "Unknown User";
                          }
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              backgroundColor: Color(0xFFD8F3DC),
                              child: Icon(Icons.person, color: Color(0xFF1B4332)),
                            ),
                            // 3. Show User Name as the Main Title
                            title: Text(
                              userName,
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Color(0xFF1B4332)
                              ),
                            ),
                            // 4. Show Waste Type and Date as the Subtitle
                            subtitle: Text(
                              "Waste: ${data['wasteType'] ?? "Unknown"}\nDate: ${_formatDate(data['date'])}",
                            ),
                            trailing: _buildStatusIndicator(status),
                          );
                        }
                      ),
                      const Divider(),
                      Text("📍 Address: ${data['address']}", style: const TextStyle(color: Colors.black87)),
                      Text("⏰ Preferred Time: ${data['time']}", style: const TextStyle(color: Colors.black87)),
                      const SizedBox(height: 15),

                      if (isPending)
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            icon: const Icon(Icons.check_circle_outline, color: Colors.white),
                            onPressed: () => _showWeightDialog(pickupRef),
                            label: const Text("APPROVE PICKUP",
                                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2D6A4F),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          ),
                        )
                      else
                        Center(
                          child: Text("✅ Processed: ${data['weight'] ?? 0} KG Recycled",
                              style: const TextStyle(
                                  color: Color(0xFF2D6A4F),
                                  fontWeight: FontWeight.bold,
                                  fontStyle: FontStyle.italic
                              )),
                        ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date is Timestamp) return DateFormat('MMM dd, yyyy').format(date.toDate());
    return date.toString();
  }

  Widget _buildStatusIndicator(String status) {
    Color color = status == "Completed" ? Colors.green : Colors.orange;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Text(status, style: TextStyle(color: color, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }
}