import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/services/supabase_provider.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../appointments/data/appointment_repository.dart';
import '../../../appointments/domain/appointment.dart';
import '../../../appointments/presentation/controllers/appointment_providers.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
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
        mediaRepository: ref.watch(mediaRepositoryProvider),
        supabaseClient: ref.watch(supabaseClientProvider),
      ),
    );

class ChatActionState {
  const ChatActionState({
    this.isLoading = false,
    this.isUploading = false,
    this.isSending = false,
    this.error,
  });

  final bool isLoading;
  final bool isUploading;
  final bool isSending;
  final String? error;

  ChatActionState copyWith({
    bool? isLoading,
    bool? isUploading,
    bool? isSending,
    String? error,
    bool clearError = false,
  }) {
    return ChatActionState(
      isLoading: isLoading ?? this.isLoading,
      isUploading: isUploading ?? this.isUploading,
      isSending: isSending ?? this.isSending,
      error: clearError ? null : error ?? this.error,
    );
  }
}

class ChatActionController extends StateNotifier<ChatActionState> {
  ChatActionController({
    required ChatRepository chatRepository,
    required OfferRepository offerRepository,
    required AppointmentRepository appointmentRepository,
    required MediaRepository mediaRepository,
    required SupabaseClient supabaseClient,
  }) : _chatRepository = chatRepository,
       _offerRepository = offerRepository,
       _appointmentRepository = appointmentRepository,
       _mediaRepository = mediaRepository,
       _supabaseClient = supabaseClient,
       super(const ChatActionState());

  final ChatRepository _chatRepository;
  final OfferRepository _offerRepository;
  final AppointmentRepository _appointmentRepository;
  final MediaRepository _mediaRepository;
  final SupabaseClient _supabaseClient;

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
        error: 'Offer information not found.',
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
        error: 'Appointment information not found.',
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
        error: 'Chat information could not be loaded.',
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

  Future<String?> resolveProviderProfileId(String profileId) async {
    try {
      final result = await _supabaseClient
          .from('provider_profiles')
          .select('id')
          .eq('profile_id', profileId)
          .maybeSingle();
      return result?['id'] as String?;
    } catch (_) {
      return null;
    }
  }

  void setSending(bool value) {
    state = state.copyWith(isSending: value);
  }

  void setUploading(bool value) {
    state = state.copyWith(isUploading: value);
  }

  Future<String?> createDirectConversation({
    required String customerId,
    required String providerId,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final conversation = await _chatRepository.getOrCreateDirectConversation(
        customerId: customerId,
        providerId: providerId,
      );
      state = state.copyWith(isLoading: false);
      return conversation.id;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Chat could not be started.',
      );
      return null;
    }
  }

  Future<String?> uploadChatImage({
    required String conversationId,
    required File file,
    required String fileName,
    required String contentType,
  }) async {
    state = state.copyWith(isUploading: true, clearError: true);
    try {
      final mediaFile = await _mediaRepository.uploadMedia(
        entityType: MediaEntityType.chat,
        entityId: conversationId,
        file: file,
        fileName: fileName,
        contentType: contentType,
      );
      state = state.copyWith(isUploading: false);
      return mediaFile.url;
    } catch (e) {
      state = state.copyWith(
        isUploading: false,
        error: 'Image could not be sent: $e',
      );
      return null;
    }
  }
}
