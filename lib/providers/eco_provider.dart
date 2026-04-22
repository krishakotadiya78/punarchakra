import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // 1. Added Auth import
import 'package:recycle_app/models/waste_start.dart';

class EcoProvider with ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance; // 2. Auth Instance

  WasteStats _stats = WasteStats(totalWeight: 0, points: 0, treesSaved: 0);
  PickupRequest? _nextPickup;
  bool _isLoading = true;
  String _userName = ""; // 3. Added name variable

  WasteStats get stats => _stats;
  PickupRequest? get nextPickup => _nextPickup;
  bool get isLoading => _isLoading;
  String get userName => _userName;

  EcoProvider() {
    fetchUserData();
  }

  Future<void> updateUserName(String newName) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid != null) {
      await FirebaseFirestore.instance.collection('Users').doc(uid).update({
        'fullName': newName,
      });
      // Update local state
      _userName = newName;
      notifyListeners();
    }
  }

  Future<void> fetchUserData() async {
    // 4. Get the real current user ID from Firebase Auth
    final User? currentUser = _auth.currentUser;

    if (currentUser == null) {
      _isLoading = false;
      notifyListeners();
      return;
    }

    final String uid = currentUser.uid;

    _isLoading = true;
    notifyListeners();

    try {
      // 5. Fetch User Profile from 'Users' (matched with your Registration logic)
      var userDoc = await _db.collection('Users').doc(uid).get();

      if (userDoc.exists) {
        // Get the name
        _userName = userDoc.data()?['fullName'] ?? "User";

        // Get weight and points
        double weight = (userDoc.data()?['totalWeight'] ?? 0.0).toDouble();
        int points = userDoc.data()?['points'] ?? 0;

        _stats = WasteStats(
          totalWeight: weight,
          points: points,
          treesSaved: (weight / 2.5).floor(),
        );
      }

      // 6. Fetch Next Pickup from the user's sub-collection
      var pickupSnap = await _db
          .collection('Users')
          .doc(uid)
          .collection('pickups')
          .where('status', isEqualTo: 'Pending')
          .orderBy('date')
          .limit(1)
          .get();

      if (pickupSnap.docs.isNotEmpty) {
        var data = pickupSnap.docs.first.data();
        _nextPickup = PickupRequest(
          id: pickupSnap.docs.first.id,
          dateTime: (data['date'] as Timestamp).toDate(),
          address: data['address'] ?? 'No Address',
          status: PickupStatus.pending,
        );
      } else {
        _nextPickup = null;
      }

    } catch (e) {
      debugPrint("Error fetching data: $e");
    }

    _isLoading = false;
    notifyListeners();
  }
}
