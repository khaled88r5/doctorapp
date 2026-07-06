import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/doctor_provider.dart';

class SpecialtyFilterSection extends StatelessWidget {
  final String selectedSpecialty;
  final String selectedLocation;
  final ValueChanged<String> onSpecialtyChanged;
  final ValueChanged<String> onLocationCleared;

  const SpecialtyFilterSection({
    super.key,
    required this.selectedSpecialty,
    required this.selectedLocation,
    required this.onSpecialtyChanged,
    required this.onLocationCleared,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<DoctorProvider>(
      builder: (context, provider, _) {
        return Wrap(
          spacing: 6,
          runSpacing: 6,
          children: provider.specialties.map((specialty) {
            return ChoiceChip(
              label: Text(
                specialty,
                style: const TextStyle(fontSize: 12),
              ),
              selected: selectedSpecialty == specialty,
              onSelected: (selected) {
                final newSpecialty = selected ? specialty : 'All';
                onSpecialtyChanged(newSpecialty);

                // Clear location if it's not available for the new specialty
                if (selectedLocation.isNotEmpty && newSpecialty != 'All') {
                  final availableLocations = provider.doctors
                      .where(
                        (doctor) => doctor.specialty == newSpecialty,
                      )
                      .map(
                        (doctor) => doctor.location,
                      )
                      .toSet()
                      .toList();

                  if (!availableLocations.contains(selectedLocation)) {
                    onLocationCleared('');
                  }
                }
              },
              selectedColor: Theme.of(context).colorScheme.secondary,
              backgroundColor: Colors.blue.withValues(
                alpha: 0.3,
              ),
              labelStyle: TextStyle(
                color: selectedSpecialty == specialty
                    ? Colors.black
                    : Colors.white,
                fontWeight: FontWeight.w500,
              ),
            );
          }).toList(),
        );
      },
    );
  }
}
