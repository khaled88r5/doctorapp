import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/prescription_provider.dart';
import '../widgets/prescription_card.dart';
import '../widgets/prescription_filter_chip.dart';
import '../widgets/empty_state_widget.dart';

class PrescriptionsScreen extends StatelessWidget {
  const PrescriptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const _PrescriptionsScreenContent();
  }
}

class _PrescriptionsScreenContent extends StatelessWidget {
  const _PrescriptionsScreenContent();

  @override
  Widget build(BuildContext context) {
    return Consumer<PrescriptionProvider>(
      builder: (context, prescriptionProvider, _) {
        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'My Prescriptions',
                      style: TextStyle(
                        fontSize:
                            MediaQuery.of(context).size.width < 600 ? 18 : 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        // Navigate to health overview
                      },
                      child: Row(
                        children: [
                          Text(
                            'My Health Overview',
                            style: TextStyle(
                              color: Theme.of(context).colorScheme.secondary,
                            ),
                          ),
                          Icon(
                            Icons.arrow_forward,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                const Text(
                  'Filter by Condition',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 48,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: prescriptionProvider.availableTypes.map((type) {
                      return PrescriptionFilterChip(
                        label: type,
                        isSelected: type == prescriptionProvider.selectedType,
                        onTap: () => prescriptionProvider.setSelectedType(type),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: prescriptionProvider.prescriptions.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.medical_services_outlined,
                          title: 'No Prescriptions',
                          message:
                              'You have no prescriptions for the selected condition.',
                        )
                      : GridView.builder(
                          gridDelegate:
                              SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent:
                                MediaQuery.of(context).size.width < 600
                                    ? 300
                                    : 400,
                            mainAxisSpacing: 24,
                            crossAxisSpacing: 24,
                            childAspectRatio: 0.75, // Reduced to fit better
                          ),
                          itemCount: prescriptionProvider.prescriptions.length,
                          itemBuilder: (context, index) {
                            final prescription =
                                prescriptionProvider.prescriptions[index];
                            return PrescriptionCard(
                              title: prescription.title,
                              date: prescription.date,
                              doctor: prescription.doctor,
                              description: prescription.description,
                              type: prescription.type,
                              status: prescription.status,
                              prescription: prescription.prescription,
                              imageUrl: prescription.imageUrl,
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
