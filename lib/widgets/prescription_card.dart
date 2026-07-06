import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prescription_provider.dart';

class PrescriptionCard extends StatelessWidget {
  final String title;
  final String date;
  final String doctor;
  final String description;
  final String type;
  final String status;
  final String prescription;
  final String? imageUrl;

  const PrescriptionCard({
    super.key,
    required this.title,
    required this.date,
    required this.doctor,
    required this.description,
    required this.type,
    required this.status,
    required this.prescription,
    this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Rx and type badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _getTypeColor(type).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  type,
                  style: TextStyle(
                    color: _getTypeColor(type),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          // Title and Date
          Text(
            title,
            maxLines: 1,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),

          Text(
            date,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 12,
            ),
          ),

          // Doctor info
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundImage: AssetImage(
                  Provider.of<PrescriptionProvider>(
                    context,
                    listen: false,
                  ).getDoctorImage(doctor),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  doctor,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          // Status and view button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                status,
                style: TextStyle(
                  color: status == 'Active' ? Colors.green : Colors.red,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextButton(
                onPressed: () {},
                style: TextButton.styleFrom(
                  foregroundColor: Theme.of(context).colorScheme.secondary,
                ),
                child: const Text('View →'),
              ),
            ],
          ),

          if (imageUrl != null)
            GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (_) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Image.asset(
                        imageUrl!,
                        fit: BoxFit.contain,
                      ),
                    ),
                  ),
                );
              },
              child: Container(
                height: 55,
                width: 150,
                margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  color: Colors.white.withValues(alpha: 0.1),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.asset(
                  imageUrl!,
                  fit: BoxFit.cover, // crop it to thumbnail nicely
                ),
              ),
            ),
        ],
      ),
    );
  }

  Color _getTypeColor(String type) {
    switch (type.toLowerCase()) {
      case 'eye':
        return Colors.blue;
      case 'mouth':
        return Colors.orange;
      case 'cancer':
        return Colors.purple;
      case 'heart':
        return Colors.red;
      default:
        return Colors.green;
    }
  }
}
