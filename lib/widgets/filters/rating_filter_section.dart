import 'package:flutter/material.dart';

class RatingFilterSection extends StatelessWidget {
  final double selectedRating;
  final ValueChanged<double> onRatingChanged;

  const RatingFilterSection({
    super.key,
    required this.selectedRating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _buildRatingButton(context, 'Any', 0.0),
        _buildRatingButton(context, '3+ Stars', 3.0),
        _buildRatingButton(context, '4+ Stars', 4.0),
        _buildRatingButton(context, '5 Stars', 5.0),
      ],
    );
  }

  Widget _buildRatingButton(BuildContext context, String label, double rating) {
    final isSelected = selectedRating == rating;
    return GestureDetector(
      onTap: () {
        onRatingChanged(rating);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? Theme.of(context).colorScheme.secondary
              : Colors.blue.withValues(alpha: 0.3),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? Theme.of(context).colorScheme.secondary
                : Colors.white.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (rating > 0) ...[
              Icon(
                Icons.star,
                color: isSelected ? Colors.black : Colors.amber,
                size: 16,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.black : Colors.white,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
