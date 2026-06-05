import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/errors/supabase_error_mapper.dart';
import '../domain/appointment.dart';
import '../domain/appointment_status.dart';

class AppointmentRepository {
  const AppointmentRepository(this._supabase);

  final SupabaseClient _supabase;

  Future<Appointment> createAppointment(Appointment appointment) async {
    return SupabaseErrorMapper.guard(
      'AppointmentRepository.createAppointment',
      () async {
        final response = await _supabase
            .from('appointments')
            .insert(appointment.toJson())
            .select()
            .single();
        return Appointment.fromJson(response);
      },
    );
  }

  Future<List<Appointment>> getCustomerAppointments(String customerId) async {
    return SupabaseErrorMapper.guard(
      'AppointmentRepository.getCustomerAppointments',
      () async {
        final response = await _supabase
            .from('appointments')
            .select()
            .eq('customer_id', customerId)
            .order('scheduled_at', ascending: true);
        return response.map(Appointment.fromJson).toList();
      },
    );
  }

  Future<List<Appointment>> getProviderAppointments(String providerId) async {
    return SupabaseErrorMapper.guard(
      'AppointmentRepository.getProviderAppointments',
      () async {
        final response = await _supabase
            .from('appointments')
            .select()
            .eq('provider_id', providerId)
            .order('scheduled_at', ascending: true);
        return response.map(Appointment.fromJson).toList();
      },
    );
  }

  Future<Appointment> updateStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    return SupabaseErrorMapper.guard(
      'AppointmentRepository.updateStatus',
      () async {
        final response = await _supabase
            .from('appointments')
            .update({'status': status.value})
            .eq('id', appointmentId)
            .select()
            .single();
        return Appointment.fromJson(response);
      },
    );
  }
}
