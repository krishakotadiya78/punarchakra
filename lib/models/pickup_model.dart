import 'package:cloud_firestore/cloud_firestore.dart';

class PickupModel {
  final String? id;
  final String userId;
  final String address;
  final DateTime date;
  final String time;
  final String wasteType;
  final String? notes;
  final String status; // Pending, Accepted, On the Way, Completed
  final DateTime createdAt;

  PickupModel({
    this.id,
    required this.userId,
    required this.address,
    required this.date,
    required this.time,
    required this.wasteType,
    this.notes,
    this.status = "Pending",
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
    'userId': userId,
    'address': address,
    'date': date,
    'time': time,
    'wasteType': wasteType,
    'notes': notes,
    'status': status,
    'createdAt': createdAt,
  };

  factory PickupModel.fromFirestore(DocumentSnapshot doc) {
    Map data = doc.data() as Map;
    return PickupModel(
      id: doc.id,
      userId: data['userId'] ?? '',
      address: data['address'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      time: data['time'] ?? '',
      wasteType: data['wasteType'] ?? '',
      notes: data['notes'],
      status: data['status'] ?? 'Pending',
      createdAt: (data['createdAt'] as Timestamp).toDate(),
    );
  }
}