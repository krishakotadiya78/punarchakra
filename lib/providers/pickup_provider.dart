import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/pickup_model.dart';

class PickupProvider with ChangeNotifier {
  //final FirebaseFirestore _db = FirebaseFirestore.instance;
  bool _isLoading = false;

  bool get isLoading => _isLoading;

  // Stream for real-time updates on Home Screen
  Stream<List<PickupModel>> getPendingPickups(String userId) {
    return FirebaseFirestore.instance
        .collection('Users')
        .doc(userId)
        .collection('pickups')
        .where('status', isNotEqualTo: 'Completed')
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => PickupModel.fromFirestore(doc))
              .toList(),
        );
  }

  Future<bool> schedulePickup(PickupModel pickup) async {
    _isLoading = true;
    notifyListeners();
    try {
      final pickupData = pickup.toMap();

      pickupData['createdAt'] = FieldValue.serverTimestamp();
      // Path: Users -> {userId} -> pickups -> {auto-generated-doc}
      await FirebaseFirestore.instance
          .collection('Users')
          .doc(pickup.userId) // Ensure your PickupModel has the userId field
          .collection('pickups')
          .add(pickupData);

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint("Error saving pickup: $e");
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
