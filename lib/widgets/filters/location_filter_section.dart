import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/doctor_provider.dart';

class LocationFilterSection extends StatelessWidget {
  final String selectedSpecialty;
  final String selectedLocation;
  final ValueChanged<String> onLocationChanged;

  const LocationFilterSection({
    super.key,
    required this.selectedSpecialty,
    required this.selectedLocation,
    required this.onLocationChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DoctorProvider>(
      builder: (context, provider, _) {
        final locations = ['All', ...provider.locations];

        // Get available locations for selected specialty
        List<String> availableLocations = [];
        if (selectedSpecialty != 'All') {
          availableLocations = provider.doctors
              .where(
                (doctor) => doctor.specialty == selectedSpecialty,
              )
              .map((doctor) => doctor.location)
              .toSet()
              .toList();
        }

        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: locations.map((location) {
            final isSelected = selectedLocation.isEmpty && location == 'All' ||
                selectedLocation == location;

            // Check if location is available for selected specialty
            final isAvailable = location == 'All' ||
                selectedSpecialty == 'All' ||
                availableLocations.contains(location);

            return ChoiceChip(
              label: Text(
                location,
                style: TextStyle(
                  fontSize: 12,
                  color: isAvailable
                      ? (isSelected ? Colors.black : Colors.white)
                      : Colors.red[300],
                ),
              ),
              selected: isSelected && isAvailable,
              onSelected: isAvailable
                  ? (selected) {
                      onLocationChanged(
                        selected && location != 'All' ? location : '',
                      );
                    }
                  : null,
              selectedColor: Theme.of(context).colorScheme.secondary,
              backgroundColor: isAvailable
                  ? Colors.blue.withValues(alpha: 0.3)
                  : Colors.red.withValues(alpha: 0.2),
              disabledColor: Colors.red.withValues(alpha: 0.2),
              labelStyle: TextStyle(
                color: isAvailable
                    ? (isSelected ? Colors.black : Colors.white)
                    : Colors.red[300],
                fontWeight: FontWeight.w500,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
