import 'package:flutter/material.dart' hide DatePickerTheme;
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker_plus/flutter_datetime_picker_plus.dart';

import '../providers/appointment_provider.dart';
import '../models/appointment.dart';
import '../models/doctor.dart';
import '../core/date_picker_theme_config.dart';

class BookingDialog {
  BookingDialog._();

  static void show(BuildContext context, Doctor doc) {
    final appointmentProvider = Provider.of<AppointmentProvider>(
      context,
      listen: false,
    );

    DatePicker.showDateTimePicker(
      context,
      showTitleActions: true,
      minTime: DateTime.now(),
      maxTime: DateTime.now().add(
        const Duration(days: 90),
      ),
      onConfirm: (date) async {
        // Create a new appointment
        final newAppointment = Appointment(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          doctor: doc,
          dateTime: date,
          reason: 'Consultation',
          status: AppointmentStatus.upcoming,
        );

        // Add the appointment
        await appointmentProvider.addAppointment(
          newAppointment,
        );

        if (!context.mounted) return;

        // Show confirmation
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Appointment booked with ${doc.name} on ${DateFormat('MMM d, yyyy - h:mm a').format(date)}',
            ),
            backgroundColor: Colors.green,
            duration: const Duration(seconds: 3),
          ),
        );
      },
      currentTime: DateTime.now(),
      theme: DatePickerThemeConfig.of(context),
    );
  }
}
