import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/state/async_controller_state.dart';
import '../../../appointments/data/appointment_repository.dart';
import '../../../appointments/domain/appointment.dart';
import '../../../appointments/presentation/controllers/appointment_providers.dart';
import '../../../chat/domain/conversation.dart';
import '../../../offers/domain/offer.dart';
import '../../../payments/data/payment_repository.dart';
import '../../../payments/domain/transaction.dart';
import '../../../payments/presentation/controllers/payment_providers.dart';

class PostAcceptanceState {
  final Offer? acceptedOffer;
  final Appointment? appointment;
  final Transaction? transaction;
  final Conversation? conversation;
  final AsyncControllerState<void> action;

  PostAcceptanceState({
    this.acceptedOffer,
    this.appointment,
    this.transaction,
    this.conversation,
    this.action = const AsyncControllerState(),
  });

  bool get isLoading =>
      acceptedOffer == null &&
      appointment == null &&
      transaction == null &&
      conversation == null &&
      action.isLoading;

  PostAcceptanceState copyWith({
    Offer? acceptedOffer,
    Appointment? appointment,
    Transaction? transaction,
    Conversation? conversation,
    AsyncControllerState<void>? action,
  }) {
    return PostAcceptanceState(
      acceptedOffer: acceptedOffer ?? this.acceptedOffer,
      appointment: appointment ?? this.appointment,
      transaction: transaction ?? this.transaction,
      conversation: conversation ?? this.conversation,
      action: action ?? this.action,
    );
  }
}

class PostAcceptanceController extends StateNotifier<PostAcceptanceState> {
  PostAcceptanceController({
    required String jobId,
    required Offer? acceptedOffer,
    required AppointmentRepository appointmentRepository,
    required PaymentRepository paymentRepository,
  }) : _jobId = jobId,
       _appointmentRepository = appointmentRepository,
       _paymentRepository = paymentRepository,
       super(PostAcceptanceState()) {
    _init(acceptedOffer);
  }

  final String _jobId;
  final AppointmentRepository _appointmentRepository;
  final PaymentRepository _paymentRepository;

  void _init(Offer? acceptedOffer) {
    if (acceptedOffer != null) {
      state = state.copyWith(acceptedOffer: acceptedOffer);
      _loadData(acceptedOffer);
    }
  }

  Future<void> _loadData(Offer acceptedOffer) async {
    if (!mounted) return;
    state = state.copyWith(action: state.action.copyWith(isLoading: true));
    try {
      final appointment = await _appointmentRepository.getAppointmentByJobId(
        _jobId,
      );
      final transaction = await _paymentRepository.getTransactionByJobId(
        _jobId,
      );
      if (!mounted) return;

      state = state.copyWith(
        appointment: appointment,
        transaction: transaction,
        action: state.action.copyWith(isLoading: false),
      );
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        action: state.action.copyWith(
          isLoading: false,
          error: repositoryExceptionFromObject(e),
        ),
      );
    }
  }

  Future<void> refresh() async {
    if (state.acceptedOffer != null) {
      await _loadData(state.acceptedOffer!);
    }
  }
}

final postAcceptanceControllerProvider = StateNotifierProvider.autoDispose
    .family<PostAcceptanceController, PostAcceptanceState, (String, Offer?)>((
      ref,
      arg,
    ) {
      final (jobId, acceptedOffer) = arg;
      return PostAcceptanceController(
        jobId: jobId,
        acceptedOffer: acceptedOffer,
        appointmentRepository: ref.watch(appointmentRepositoryProvider),
        paymentRepository: ref.watch(paymentRepositoryProvider),
      );
    });
