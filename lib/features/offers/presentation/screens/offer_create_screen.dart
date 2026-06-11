import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../jobs/domain/job_status.dart';
import '../../../jobs/domain/job.dart';
import '../controllers/offer_create_controller.dart';
import '../widgets/offer_form.dart';
import '../../../profile/domain/provider_verification_status.dart';
import '../../../profile/presentation/controllers/profile_view_providers.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';

class OfferCreateScreen extends ConsumerStatefulWidget {
  const OfferCreateScreen({super.key, required this.job});

  final Job job;

  @override
  ConsumerState<OfferCreateScreen> createState() => _OfferCreateScreenState();
}

class _OfferCreateScreenState extends ConsumerState<OfferCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _priceCtrl = TextEditingController();
  final _durationCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();

  @override
  void dispose() {
    _priceCtrl.dispose();
    _durationCtrl.dispose();
    _descriptionCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final price = double.tryParse(_priceCtrl.text);
    if (price == null) return;

    final currentUserId = ref.read(authControllerProvider).session?.user.id;
    if (currentUserId == null) return;

    if (widget.job.status != JobStatus.pending &&
        widget.job.status != JobStatus.offered) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu talep teklif almaya kapalı.')),
      );
      return;
    }

    final profileView = await ref.read(
      profileViewProvider(currentUserId).future,
    );
    if (!mounted) return;

    final providerProfile = profileView.providerProfile;
    if (providerProfile?.verificationStatus !=
        ProviderVerificationStatus.approved) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Teklif verebilmek için başvurunuzun onaylanması gerekiyor.',
          ),
        ),
      );
      return;
    }

    if (providerProfile?.categoryId != widget.job.categoryId) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu talep hizmet kategorinizle eşleşmiyor.'),
        ),
      );
      return;
    }

    final providerId = providerProfile?.id;

    if (providerId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Hizmet veren bilgisi bulunamadı.')),
      );
      return;
    }

    final success = await ref
        .read(offerCreateControllerProvider.notifier)
        .submitOffer(
          jobId: widget.job.id,
          providerId: providerId,
          price: price,
          description: _descriptionCtrl.text,
          estimatedDuration: _durationCtrl.text,
        );

    if (success != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Teklifiniz başarıyla gönderildi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } else if (mounted) {
      final failure = ref.read(offerCreateControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure?.message ?? 'Teklif gönderilemedi.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(offerCreateControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Teklif Ver')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.job.title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              '${widget.job.district ?? ''}${widget.job.district != null ? ', ' : ''}${widget.job.city ?? ''}',
              style: const TextStyle(color: Colors.grey),
            ),
            const Divider(height: AppSpacing.lg),
            OfferForm(
              formKey: _formKey,
              priceController: _priceCtrl,
              durationController: _durationCtrl,
              descriptionController: _descriptionCtrl,
            ),
            const SizedBox(height: AppSpacing.lg),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: state.isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
                child: state.isSubmitting
                    ? const CircularProgressIndicator()
                    : const Text(
                        'Teklifi Gönder',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
