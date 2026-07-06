import 'package:flutter/material.dart' hide DatePickerTheme;
import 'package:provider/provider.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';

import '../models/appointment.dart';
import '../providers/appointment_provider.dart';
import '../core/date_picker_theme_config.dart';

class AppointmentCard extends StatelessWidget {
  final String doctorName;
  final String specialty;
  final String location;
  final String date;
  final String time;
  final bool isConfirmed;
  final String appointmentId;
  final AppointmentStatus status;

  const AppointmentCard({
    super.key,
    required this.doctorName,
    required this.specialty,
    required this.location,
    required this.date,
    required this.time,
    required this.isConfirmed,
    required this.appointmentId,
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(
            color: Theme.of(context).colorScheme.secondary,
            width: 4,
          ),
        ),
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: Colors.white.withValues(alpha: 0.1),
                child: const Icon(Icons.person_outline, color: Colors.white),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      doctorName,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      specialty,
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 16,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 8),
              Text(
                location,
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(
                Icons.calendar_today_outlined,
                size: 16,
                color: Colors.white.withValues(alpha: 0.7),
              ),
              const SizedBox(width: 8),
              Text(
                'Examination Date: $date - $time',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.7)),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isConfirmed
                      ? Colors.green.withValues(alpha: 0.2)
                      : Colors.red.withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  isConfirmed ? 'Confirmed' : 'Cancelled',
                  style: TextStyle(
                    color: isConfirmed ? Colors.green : Colors.red,
                    fontSize: 12,
                  ),
                ),
              ),
              const Spacer(),
              if (status == AppointmentStatus.upcoming) ...[
                TextButton(
                  onPressed: () async {
                    await Provider.of<AppointmentProvider>(
                      context,
                      listen: false,
                    ).updateAppointmentStatus(
                      appointmentId,
                      AppointmentStatus.canceled,
                    );
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.red),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () {
                    DatePicker.showDateTimePicker(
                      context,
                      showTitleActions: true,
                      minTime: DateTime.now(),
                      maxTime: DateTime.now().add(const Duration(days: 90)),
                      onConfirm: (date) async {
                        await Provider.of<AppointmentProvider>(
                          context,
                          listen: false,
                        ).rescheduleAppointment(appointmentId, date);
                      },
                      currentTime: DateTime.now(),
                      theme: DatePickerThemeConfig.of(context),
                    );
                  },
                  style: TextButton.styleFrom(foregroundColor: Colors.blue),
                  child: const Text('Reschedule'),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
