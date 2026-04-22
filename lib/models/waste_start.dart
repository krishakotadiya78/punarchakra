// lib/models/waste_stats.dart
class WasteStats {
  final double totalWeight;
  final int points;
  final int treesSaved;

  WasteStats({required this.totalWeight, required this.points, required this.treesSaved});
}

// lib/models/pickup_request.dart
enum PickupStatus { pending, inProgress, completed, cancelled }

class PickupRequest {
  final String id;
  final DateTime dateTime;
  final String address;
  final PickupStatus status;

  PickupRequest({required this.id, required this.dateTime, required this.address, required this.status});
}