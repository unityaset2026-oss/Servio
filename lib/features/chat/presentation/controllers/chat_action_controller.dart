import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../shared/domain/location_result.dart';
import '../../../appointments/data/appointment_repository.dart';
import '../../../appointments/domain/appointment.dart';
import '../../../appointments/presentation/controllers/appointment_providers.dart';
import '../../../offers/data/offer_repository.dart';
import '../../../offers/domain/offer.dart';
import '../../../offers/presentation/controllers/offer_providers.dart';
import '../../data/chat_repository.dart';
import '../../domain/conversation_summary.dart';
import 'chat_providers.dart';

final chatActionControllerProvider =
    StateNotifierProvider<ChatActionController, ChatActionState>(
      (ref) => ChatActionController(
        chatRepository: ref.watch(chatRepositoryProvider),
        offerRepository: ref.watch(offerRepositoryProvider),
        appointmentRepository: ref.watch(appointmentRepositoryProvider),
      ),
    );

class ChatActionState {
  const ChatActionState({this.isLoading = false, this.error});

  final bool isLoading;
  final String? error;

  ChatActionState copyWith({
    bool? isLoading,
    String? error,
    bool clearError = false,
  }) {
    return ChatActionState(
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ChatActionController extends StateNotifier<ChatActionState> {
  ChatActionController({
    required ChatRepository chatRepository,
    required OfferRepository offerRepository,
    required AppointmentRepository appointmentRepository,
  }) : _chatRepository = chatRepository,
       _offerRepository = offerRepository,
       _appointmentRepository = appointmentRepository,
       super(const ChatActionState());

  final ChatRepository _chatRepository;
  final OfferRepository _offerRepository;
  final AppointmentRepository _appointmentRepository;

  Future<Offer?> fetchOfferForDetail({
    required ConversationSummary summary,
    required String providerId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      if (summary.acceptedOfferId != null) {
        final offer = await _offerRepository.getOfferById(
          summary.acceptedOfferId!,
        );
        state = state.copyWith(isLoading: false);
        return offer;
      }
      if (summary.latestOfferId != null) {
        final offer = await _offerRepository.getOfferById(
          summary.latestOfferId!,
        );
        state = state.copyWith(isLoading: false);
        return offer;
      }
      if (summary.jobId != null) {
        final offer = await _offerRepository.getProviderOfferForJob(
          jobId: summary.jobId!,
          providerId: providerId,
        );
        state = state.copyWith(isLoading: false);
        return offer;
      }
      state = state.copyWith(isLoading: false);
      return null;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Teklif bilgisi bulunamadı.',
      );
      return null;
    }
  }

  Future<Appointment?> fetchAppointmentForJob(String jobId) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final appointment = await _appointmentRepository.getAppointmentByJobId(
        jobId,
      );
      state = state.copyWith(isLoading: false);
      return appointment;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Randevu bilgisi bulunamadı.',
      );
      return null;
    }
  }

  Future<ConversationSummary?> fetchConversationSummary({
    required String conversationId,
    required String role,
    required String profileId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final summary = await _chatRepository.getConversationSummary(
        conversationId,
        role: role,
        profileId: profileId,
      );
      state = state.copyWith(isLoading: false);
      return summary;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Sohbet bilgisi yüklenemedi.',
      );
      return null;
    }
  }

  String buildLocationShareMessage(LocationResult location) {
    final address = _compactAddress(location);
    final mapsUrl =
        'https://www.google.com/maps/search/?api=1&query='
        '${location.latitude},${location.longitude}';
    return 'Konum paylaşıldı\n$address\n$mapsUrl';
  }

  String _compactAddress(LocationResult location) {
    final parts = <String>[];
    final address = location.address?.trim();
    if (address != null && address.isNotEmpty) {
      parts.add(address);
    }

    for (final value in [location.district, location.city]) {
      final part = value?.trim();
      if (part == null || part.isEmpty) continue;
      final alreadyIncluded = parts.any(
        (existing) => existing.toLowerCase().contains(part.toLowerCase()),
      );
      if (!alreadyIncluded) parts.add(part);
    }

    if (parts.isEmpty) {
      return '${location.latitude.toStringAsFixed(6)}, '
          '${location.longitude.toStringAsFixed(6)}';
    }

    return parts.join(', ');
  }
}
