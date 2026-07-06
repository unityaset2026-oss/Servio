import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/data/page_request.dart';
import '../../../core/errors/supabase_error_mapper.dart';
import '../../notifications/data/notification_repository.dart';
import '../domain/appointment.dart';
import '../domain/appointment_status.dart';

class AppointmentRepository {
  const AppointmentRepository(this._supabase, this._notificationRepo);

  static const _appointmentColumns =
      'id, job_id, offer_id, customer_id, provider_id, scheduled_at, status, '
      'address, note, created_at, updated_at';

  final SupabaseClient _supabase;
  final NotificationRepository _notificationRepo;

  Future<Appointment> createAppointment(Appointment appointment) async {
    final created = await SupabaseErrorMapper.guard(
      'AppointmentRepository.createAppointment',
      () async {
        final response = await _supabase
            .from('appointments')
            .insert(appointment.toJson())
            .select(_appointmentColumns)
            .single();
        return Appointment.fromJson(response);
      },
    );

    _dispatchAppointmentCreated(created);

    return created;
  }

  Future<Appointment> createAppointmentForOffer({
    required String offerId,
    required DateTime scheduledAt,
    String? address,
    String? note,
  }) async {
    final created = await SupabaseErrorMapper.guard(
      'AppointmentRepository.createAppointmentForOffer',
      () async {
        final response = await _supabase.rpc(
          'create_appointment_for_offer',
          params: {
            'p_offer_id': offerId,
            'p_scheduled_at': scheduledAt.toIso8601String(),
            'p_address': address,
            'p_note': note,
          },
        );
        return Appointment.fromJson(response);
      },
    );

    _dispatchAppointmentCreated(created);

    return created;
  }

  Future<Appointment?> getAppointmentByJobId(String jobId) async {
    return SupabaseErrorMapper.guard(
      'AppointmentRepository.getAppointmentByJobId',
      () async {
        final response = await _supabase
            .from('appointments')
            .select(_appointmentColumns)
            .eq('job_id', jobId)
            .maybeSingle();
        if (response == null) return null;
        return Appointment.fromJson(response);
      },
    );
  }

  Future<List<Appointment>> getCustomerAppointments(
    String customerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'AppointmentRepository.getCustomerAppointments',
      () async {
        final response = await _supabase
            .from('appointments')
            .select(_appointmentColumns)
            .eq('customer_id', customerId)
            .order('scheduled_at', ascending: true)
            .range(page.from, page.to);
        return response.map(Appointment.fromJson).toList();
      },
    );
  }

  Future<List<Appointment>> getProviderAppointments(
    String providerId, {
    PageRequest page = const PageRequest(),
  }) async {
    return SupabaseErrorMapper.guard(
      'AppointmentRepository.getProviderAppointments',
      () async {
        final response = await _supabase
            .from('appointments')
            .select(_appointmentColumns)
            .eq('provider_id', providerId)
            .order('scheduled_at', ascending: true)
            .range(page.from, page.to);
        return response.map(Appointment.fromJson).toList();
      },
    );
  }

  Future<Appointment> updateStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    final updated = await SupabaseErrorMapper.guard(
      'AppointmentRepository.updateStatus',
      () async {
        final response = await _supabase.rpc(
          'update_appointment_status',
          params: {'p_appointment_id': appointmentId, 'p_status': status.value},
        );
        return Appointment.fromJson(response);
      },
    );

    _dispatchAppointmentStatusUpdated(updated, status);

    return updated;
  }

  // ── Notification dispatch helpers ────────────────────────────────────────

  /// Dispatches an `appointment_created` notification to the provider.
  /// Fire-and-forget — failures are silently ignored.
  Future<void> _dispatchAppointmentCreated(Appointment appointment) async {
    try {
      final profileId = await fetchProviderProfileId(appointment.providerId);
      if (profileId == null) return;
      await _notificationRepo.dispatchNotification(
        recipientProfileId: profileId,
        title: 'Yeni Randevu',
        body: 'Yeni bir randevu oluşturuldu.',
        data: {
          'type': 'appointment_created',
          'appointment_id': appointment.id,
          'job_id': appointment.jobId,
          'offer_id': appointment.offerId,
          'customer_id': appointment.customerId,
        },
      );
    } catch (_) {
      // Fire-and-forget — do not block main flow
    }
  }

  /// Dispatches an `appointment_updated` notification to the customer.
  /// Fire-and-forget — failures are silently ignored.
  Future<void> _dispatchAppointmentStatusUpdated(
    Appointment appointment,
    AppointmentStatus newStatus,
  ) async {
    try {
      await _notificationRepo.dispatchNotification(
        recipientProfileId: appointment.customerId,
        title: 'Randevu Güncellendi',
        body:
            'Randevu durumu "${_statusNotificationLabel(newStatus)}" olarak güncellendi.',
        data: {
          'type': 'appointment_updated',
          'appointment_id': appointment.id,
          'job_id': appointment.jobId,
          'offer_id': appointment.offerId,
          'status': newStatus.value,
        },
      );
    } catch (_) {
      // Fire-and-forget — do not block main flow
    }
  }

  Future<String?> fetchProviderProfileId(String providerProfileId) async {
    try {
      final response = await _supabase.rpc(
        'get_profile_id_for_provider',
        params: {'p_provider_id': providerProfileId},
      );
      return response as String?;
    } catch (_) {
      return null;
    }
  }

  String _statusNotificationLabel(AppointmentStatus status) {
    return switch (status) {
      AppointmentStatus.scheduled => 'planlandı',
      AppointmentStatus.providerEnRoute => 'yola çıktı',
      AppointmentStatus.inProgress => 'devam ediyor',
      AppointmentStatus.completed => 'tamamlandı',
      AppointmentStatus.cancelled => 'iptal edildi',
    };
  }
}
