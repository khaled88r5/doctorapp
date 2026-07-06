import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../models/appointment.dart';
import '../providers/appointment_provider.dart';
import '../widgets/appointment_card.dart';
import '../widgets/appointment_status_tab.dart';
import '../widgets/empty_state_widget.dart';

class AppointmentsScreen extends StatelessWidget {
  const AppointmentsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppointmentProvider>(
      builder: (ctx, prov, _) {
        return Scaffold(
          body: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Appointments',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    AppointmentStatusTab(
                      text: 'Upcoming',
                      isSelected:
                          prov.selectedStatus == AppointmentStatus.upcoming,
                      onTap: () => prov.setSelectedStatus(
                        AppointmentStatus.upcoming,
                      ),
                    ),
                    const SizedBox(width: 11),
                    AppointmentStatusTab(
                      text: 'Completed',
                      isSelected:
                          prov.selectedStatus == AppointmentStatus.completed,
                      onTap: () => prov.setSelectedStatus(
                        AppointmentStatus.completed,
                      ),
                    ),
                    const SizedBox(width: 12),
                    AppointmentStatusTab(
                      text: 'Canceled',
                      isSelected:
                          prov.selectedStatus == AppointmentStatus.canceled,
                      onTap: () => prov.setSelectedStatus(
                        AppointmentStatus.canceled,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Expanded(
                  child: prov.appointments.isEmpty
                      ? const EmptyStateWidget(
                          icon: Icons.calendar_today,
                          title: 'No Appointments',
                          message:
                              'You have no appointments scheduled for this category.',
                        )
                      : ListView.separated(
                          itemCount: prov.appointments.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 16),
                          itemBuilder: (c, i) {
                            final appt = prov.appointments[i];
                            final when = DateFormat.yMMMd().add_jm().format(
                                  appt.dateTime,
                                );
                            return AppointmentCard(
                              doctorName: appt.doctor.name,
                              specialty: appt.doctor.specialty,
                              location: appt.doctor.location,
                              date: when,
                              time: '',
                              isConfirmed:
                                  appt.status == AppointmentStatus.upcoming,
                              appointmentId: appt.id,
                              status: appt.status,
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
