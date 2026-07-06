import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/doctor_provider.dart';
import 'filters/specialty_filter_section.dart';
import 'filters/location_filter_section.dart';
import 'filters/rating_filter_section.dart';

class FilterPopup extends StatefulWidget {
  const FilterPopup({super.key});

  @override
  State<FilterPopup> createState() => _FilterPopupState();
}

class _FilterPopupState extends State<FilterPopup> {
  String _selectedSpecialty = 'All';
  String _selectedLocation = '';
  double _selectedRating = 0.0;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<DoctorProvider>(context, listen: false);
    _selectedSpecialty = provider.selectedSpecialty;
    _selectedLocation = provider.selectedLocation;
    _selectedRating = provider.minRating;
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      child: Container(
        width: MediaQuery.of(context).size.width * 0.9,
        constraints: const BoxConstraints(maxWidth: 400, maxHeight: 500),
        decoration: BoxDecoration(
          color: const Color(0xFF1a2b3c),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.1)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.1),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.tune, color: Colors.white, size: 20),
                  const SizedBox(width: 8),
                  const Text(
                    'Filter Doctors',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(
                      Icons.close,
                      color: Colors.white,
                      size: 20,
                    ),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),

            // Filter Content
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Specialty Filter
                    _buildFilterSection(
                      title: 'Specialty',
                      child: SpecialtyFilterSection(
                        selectedSpecialty: _selectedSpecialty,
                        selectedLocation: _selectedLocation,
                        onSpecialtyChanged: (specialty) {
                          setState(() {
                            _selectedSpecialty = specialty;
                          });
                        },
                        onLocationCleared: (location) {
                          setState(() {
                            _selectedLocation = location;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Location Filter
                    _buildFilterSection(
                      title: 'Location',
                      child: LocationFilterSection(
                        selectedSpecialty: _selectedSpecialty,
                        selectedLocation: _selectedLocation,
                        onLocationChanged: (location) {
                          setState(() {
                            _selectedLocation = location;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 16),

                    // Rating Filter
                    _buildFilterSection(
                      title: 'Minimum Rating',
                      child: RatingFilterSection(
                        selectedRating: _selectedRating,
                        onRatingChanged: (rating) {
                          setState(() {
                            _selectedRating = rating;
                          });
                        },
                      ),
                    ),

                    const SizedBox(height: 20),

                    // Action Buttons
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _selectedSpecialty = 'All';
                                _selectedLocation = '';
                                _selectedRating = 0.0;
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white),
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Clear All'),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              final provider = Provider.of<DoctorProvider>(
                                context,
                                listen: false,
                              );
                              provider.setSelectedSpecialty(_selectedSpecialty);
                              provider.setSelectedLocation(_selectedLocation);
                              provider.setMinRating(_selectedRating);
                              provider.saveUserPreferences();
                              Navigator.of(context).pop();
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor:
                                  Theme.of(context).colorScheme.secondary,
                              foregroundColor: Colors.black,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                            child: const Text('Apply Filters'),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        child,
      ],
    );
  }
}
