import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../../data/campaign_repository.dart';
import '../../data/srv_points_repository.dart';
import '../../domain/campaign.dart';
import 'srv_providers.dart';

class SrvActionState {
  const SrvActionState({
    this.isSubmitting = false,
    this.isProcessing = false,
    this.error,
    this.result,
  });

  final bool isSubmitting;
  final bool isProcessing;
  final String? error;
  final Map<String, dynamic>? result;

  SrvActionState copyWith({
    bool? isSubmitting,
    bool? isProcessing,
    String? error,
    Map<String, dynamic>? result,
    bool clearError = false,
    bool clearResult = false,
  }) {
    return SrvActionState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      isProcessing: isProcessing ?? this.isProcessing,
      error: clearError ? null : error ?? this.error,
      result: clearResult ? null : result ?? this.result,
    );
  }
}

class SrvPointsActionController extends StateNotifier<SrvActionState> {
  SrvPointsActionController(this._srvRepo, this._campaignRepo, this._mediaRepo)
    : super(const SrvActionState());

  final SrvPointsRepository _srvRepo;
  final CampaignRepository _campaignRepo;
  final MediaRepository _mediaRepo;

  // ── Promotion ────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> purchasePromotion({
    required String promotionType,
    int days = 1,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final result = await _srvRepo.purchaseProviderPromotion(
        promotionType: promotionType,
        days: days,
      );
      state = state.copyWith(isSubmitting: false, result: result);
      return result;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Öne çıkarma başlatılamadı: $e',
      );
      return null;
    }
  }

  // ── Discount ─────────────────────────────────────────────────────────────

  Future<bool> requestDiscount({required String offerId}) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      await _srvRepo.requestSrvDiscount(offerId: offerId);
      state = state.copyWith(isSubmitting: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Talep gönderilemedi: $e',
      );
      return false;
    }
  }

  Future<bool> respondToDiscount({
    required String discountRequestId,
    required bool accept,
  }) async {
    state = state.copyWith(isProcessing: true, clearError: true);
    try {
      await _srvRepo.respondSrvDiscountRequest(
        discountRequestId: discountRequestId,
        accept: accept,
      );
      state = state.copyWith(isProcessing: false);
      return true;
    } catch (e) {
      state = state.copyWith(
        isProcessing: false,
        error: 'İşlem başarısız: $e',
      );
      return false;
    }
  }

  // ── Service Completion ───────────────────────────────────────────────────

  Future<Map<String, dynamic>?> confirmServiceCompletion({
    required String jobId,
    required String appointmentId,
    required String satisfaction,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final result = await _srvRepo.confirmServiceCompletion(
        jobId: jobId,
        appointmentId: appointmentId,
        satisfaction: satisfaction,
      );
      state = state.copyWith(isSubmitting: false, result: result);
      return result;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Onaylama sırasında bir hata oluştu: $e',
      );
      return null;
    }
  }

  // ── Loyalty ──────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>?> applyLoyaltyReward({
    required String offerId,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final result = await _srvRepo.applySrvLoyaltyReward(offerId: offerId);
      state = state.copyWith(isSubmitting: false, result: result);
      return result;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Sadakat indirimi uygulanamadı: $e',
      );
      return null;
    }
  }

  // ── Campaign ─────────────────────────────────────────────────────────────

  Future<Campaign?> createCampaign({
    required String title,
    String? description,
    double discountRate = 10.00,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final campaign = await _campaignRepo.createCampaign(
        title: title,
        description: description,
        discountRate: discountRate,
        categoryId: categoryId,
        city: city,
        districts: districts,
        imageUrl: imageUrl,
        terms: terms,
        startDate: startDate,
        endDate: endDate,
      );
      state = state.copyWith(isSubmitting: false);
      return campaign;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Kampanya oluşturulamadı: $e',
      );
      return null;
    }
  }

  Future<Campaign?> updateCampaign({
    required String campaignId,
    String? title,
    String? description,
    double? discountRate,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final campaign = await _campaignRepo.updateCampaignMetadata(
        campaignId: campaignId,
        title: title,
        description: description,
        discountRate: discountRate,
        categoryId: categoryId,
        city: city,
        districts: districts,
        imageUrl: imageUrl,
        terms: terms,
        startDate: startDate,
        endDate: endDate,
      );
      state = state.copyWith(isSubmitting: false);
      return campaign;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Kampanya güncellenemedi: $e',
      );
      return null;
    }
  }

  Future<Campaign?> pauseCampaign(String campaignId) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final campaign = await _campaignRepo.pauseCampaign(campaignId);
      state = state.copyWith(isSubmitting: false);
      return campaign;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Kampanya duraklatılamadı: $e',
      );
      return null;
    }
  }

  Future<Map<String, dynamic>?> boostCampaign({
    required String campaignId,
    int days = 1,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final result = await _campaignRepo.boostCampaign(
        campaignId: campaignId,
        days: days,
      );
      state = state.copyWith(isSubmitting: false, result: result);
      return result;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Kampanya öne çıkarılamadı: $e',
      );
      return null;
    }
  }

  // ── Media Upload ─────────────────────────────────────────────────────────

  Future<String?> uploadCampaignImage({
    required String entityId,
    required File file,
  }) async {
    state = state.copyWith(isSubmitting: true, clearError: true);
    try {
      final fileName = p.basename(file.path);
      final contentType = lookupMimeType(file.path) ?? 'image/jpeg';
      final mediaFile = await _mediaRepo.uploadMedia(
        entityType: MediaEntityType.campaign,
        entityId: entityId,
        file: file,
        fileName: fileName,
        contentType: contentType,
      );
      state = state.copyWith(isSubmitting: false);
      return mediaFile.url;
    } catch (e) {
      state = state.copyWith(
        isSubmitting: false,
        error: 'Görsel yüklenemedi: $e',
      );
      return null;
    }
  }
}

final srvPointsActionControllerProvider =
    StateNotifierProvider.autoDispose<
      SrvPointsActionController,
      SrvActionState
    >((ref) {
      return SrvPointsActionController(
        ref.watch(srvPointsRepositoryProvider),
        ref.watch(campaignRepositoryProvider),
        ref.watch(mediaRepositoryProvider),
      );
    });
