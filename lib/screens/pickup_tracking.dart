import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/pickup_model.dart';

class PickupTrackingScreen extends StatelessWidget {
  final PickupModel pickup;

  const PickupTrackingScreen({super.key, required this.pickup});

  @override
  Widget build(BuildContext context) {
    // Define the sequence of statuses for the stepper
    final List<String> statuses = [
      "Pending",
      "Accepted",
      "On the Way",
      "Completed"
    ];

    // Find the index of the current status to highlight steps
    int currentStep = statuses.indexOf(pickup.status);
    if (currentStep == -1) currentStep = 0; // Default to first step if status mismatch

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAF8),
      appBar: AppBar(
        title: const Text("Track Pickup"),
        backgroundColor: const Color(0xFF1B4332),
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Summary Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  )
                ],
              ),
              child: Column(
                children: [
                  _buildDetailRow(Icons.eco, "Waste Type", pickup.wasteType),
                  const Divider(height: 30),
                  _buildDetailRow(Icons.location_on, "Address", pickup.address),
                  const Divider(height: 30),
                  _buildDetailRow(
                      Icons.calendar_today,
                      "Scheduled For",
                      "${DateFormat('MMM dd').format(pickup.date)} at ${pickup.time}"
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),
            const Text(
              "Pickup Progress",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1B4332),
              ),
            ),
            const SizedBox(height: 20),

            // Stepper for Tracking
            Theme(
              data: Theme.of(context).copyWith(
                colorScheme: const ColorScheme.light(primary: Color(0xFF2D6A4F)),
              ),
              child: Stepper(
                physics: const NeverScrollableScrollPhysics(),
                //shrinkWrap: true,
                currentStep: currentStep,
                controlsBuilder: (context, details) => const SizedBox.shrink(),
                steps: statuses.map((status) {
                  int index = statuses.indexOf(status);
                  return Step(
                    title: Text(
                      status,
                      style: TextStyle(
                        fontWeight: index == currentStep ? FontWeight.bold : FontWeight.normal,
                        color: index <= currentStep ? const Color(0xFF1B4332) : Colors.grey,
                      ),
                    ),
                    content: Text(
                      _getStatusDescription(status),
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    isActive: index <= currentStep,
                    state: index < currentStep
                        ? StepState.complete
                        : (index == currentStep ? StepState.editing : StepState.indexed),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, color: const Color(0xFF40916C), size: 24),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ],
    );
  }

  String _getStatusDescription(String status) {
    switch (status) {
      case "Pending": return "Your request has been received and is awaiting approval.";
      case "Accepted": return "A recycling partner has been assigned to your request.";
      case "On the Way": return "Our vehicle is moving toward your location.";
      case "Completed": return "The waste has been collected. Thank you for recycling! 🌱";
      default: return "";
    }
  }
}