import 'package:flutter/material.dart' hide DatePickerTheme;
import 'package:provider/provider.dart';

import '../providers/doctor_provider.dart';
import '../widgets/doctor_card.dart';
import '../widgets/doctor_search_filter_chip.dart';
import '../widgets/filter_popup.dart';
import '../widgets/booking_dialog.dart';
import '../widgets/empty_state_widget.dart';

class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key});

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  @override
  void initState() {
    super.initState();
    // Load user preferences when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<DoctorProvider>(context, listen: false).loadUserPreferences();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [const Color(0xFF1a2b3c), Colors.black.withBlue(40)],
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Find Your Doctor',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 24),

              // Search box
              SizedBox(
                height: 44,
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for doctors...',
                    prefixIcon: const Icon(Icons.search, color: Colors.white),
                    suffixIcon: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => const FilterPopup(),
                        );
                      },
                      child: Container(
                        margin: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Theme.of(context).primaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.tune, color: Colors.white),
                      ),
                    ),
                  ),
                  style: const TextStyle(color: Colors.white),
                  onChanged: (q) => Provider.of<DoctorProvider>(
                    context,
                    listen: false,
                  ).setSearchQuery(q),
                ),
              ),
              const SizedBox(height: 16),

              // Active filters display
              Consumer<DoctorProvider>(
                builder: (ctx, docProv, _) {
                  final hasActiveFilters = docProv.selectedSpecialty != 'All' ||
                      docProv.selectedLocation.isNotEmpty ||
                      docProv.minRating > 0.0;

                  if (!hasActiveFilters) return const SizedBox.shrink();

                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.filter_list,
                          color: Colors.white,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Wrap(
                            spacing: 8,
                            children: [
                              if (docProv.selectedSpecialty != 'All')
                                DoctorSearchFilterChip(
                                  label:
                                      'Specialty: ${docProv.selectedSpecialty}',
                                ),
                              if (docProv.selectedLocation.isNotEmpty)
                                DoctorSearchFilterChip(
                                  label:
                                      'Location: ${docProv.selectedLocation}',
                                ),
                              if (docProv.minRating > 0.0)
                                DoctorSearchFilterChip(
                                  label:
                                      'Rating: ${docProv.minRating.toStringAsFixed(1)}+',
                                ),
                            ],
                          ),
                        ),
                        IconButton(
                          onPressed: () {
                            docProv.clearFilters();
                            docProv.saveUserPreferences();
                          },
                          icon: const Icon(
                            Icons.clear,
                            color: Colors.white,
                            size: 16,
                          ),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  );
                },
              ),

              const SizedBox(height: 16),

              // Specialty filter chips
              Consumer<DoctorProvider>(
                builder: (ctx, docProv, _) {
                  return SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: docProv.specialties.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (c, i) {
                        final spec = docProv.specialties[i];
                        return ChoiceChip(
                          label: Text(spec),
                          selected: spec == docProv.selectedSpecialty,
                          onSelected: (_) => docProv.setSelectedSpecialty(spec),
                          selectedColor:
                              Theme.of(context).colorScheme.secondary,
                          backgroundColor: Colors.blue.withValues(alpha: 0.3),
                          labelStyle: TextStyle(
                            color: spec == docProv.selectedSpecialty
                                ? Colors.black
                                : Colors.white,
                            fontWeight: FontWeight.w500,
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),

              // Doctor list (filtered)
              Expanded(
                child: Consumer<DoctorProvider>(
                  builder: (ctx, docProv, _) {
                    final list = docProv.filteredDoctors;
                    if (list.isEmpty) {
                      return const EmptyStateWidget(
                        icon: Icons.search_off,
                        title: 'No Doctors Found',
                        message: 'Try adjusting your filters or search terms.',
                      );
                    }
                    return GridView.builder(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount:
                            MediaQuery.of(context).size.width > 600 ? 3 : 2,
                        childAspectRatio: 0.7,
                        crossAxisSpacing: 12.0,
                        mainAxisSpacing: 12.0,
                      ),
                      itemCount: list.length,
                      itemBuilder: (_, int i) {
                        final doc = list[i];
                        return DoctorCard(
                          doctor: doc,
                          onBookNow: () {
                            BookingDialog.show(context, doc);
                          },
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
