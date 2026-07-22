import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:path/path.dart' as p;

import '../../../../core/formatters/numeric_input_formatters.dart';
import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../../core/validators/validators.dart';
import '../../../../shared/widgets/app_cached_image.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../auth/presentation/widgets/phone_formatter.dart';
import '../../../auth/presentation/widgets/consent_tile.dart';
import '../../domain/provider_profile_draft.dart';
import '../controllers/profile_setup_controller.dart';
import 'profile_step_header.dart';
import 'provider_setup_helpers.dart';

class ProviderSetupPersonalInfoStep extends ConsumerStatefulWidget {
  const ProviderSetupPersonalInfoStep({super.key});

  @override
  ConsumerState<ProviderSetupPersonalInfoStep> createState() =>
      _ProviderSetupPersonalInfoStepState();
}

class _ProviderSetupPersonalInfoStepState
    extends ConsumerState<ProviderSetupPersonalInfoStep> {
  final _formKey = GlobalKey<FormState>();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _titleCtrl = TextEditingController();
  final _experienceCtrl = TextEditingController();
  final _descCtrl = TextEditingController();

  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _titleFocus = FocusNode();
  final _experienceFocus = FocusNode();
  final _descFocus = FocusNode();
  String? _avatarUrl;

  var _acceptedKvkk = false;
  var _acceptedAgreement = false;

  bool get _canContinue => _acceptedKvkk && _acceptedAgreement;

  @override
  void initState() {
    super.initState();
    _prefillFromAuthSession();
    _initConsents();
  }

  void _initConsents() {
    final setupState = ref.read(profileSetupControllerProvider);
    _acceptedKvkk = setupState.acceptedKvkk;
    _acceptedAgreement = setupState.acceptedAgreement;
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _titleFocus.dispose();
    _experienceFocus.dispose();
    _descFocus.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _titleCtrl.dispose();
    _experienceCtrl.dispose();
    _descCtrl.dispose();
    super.dispose();
  }

  void _prefillFromAuthSession() {
    final setupState = ref.read(profileSetupControllerProvider);
    final draft = setupState.providerDraft;
    if (draft != null) {
      _nameCtrl.text = draft.fullName;
      _phoneCtrl.text = draft.phone ?? '';
      _titleCtrl.text = draft.title;
      _avatarUrl = draft.avatarUrl;
      _experienceCtrl.text = draft.experienceYears > 0
          ? draft.experienceYears.toString()
          : '';
      _descCtrl.text = draft.description ?? '';
      return;
    }

    final customerDraft = setupState.customerDraft;
    if (customerDraft != null) {
      _nameCtrl.text = customerDraft.fullName;
      _phoneCtrl.text = customerDraft.phone ?? '';
      return;
    }

    final user = ref.read(authControllerProvider).session?.user;
    if (user == null) return;

    _nameCtrl.text = user.fullName ?? '';
    _phoneCtrl.text = user.phone ?? '';
  }

  void _onNext() async {
    if (!_formKey.currentState!.validate() || !_canContinue) {
      _scrollToFirstError();
      return;
    }

    final controller = ref.read(profileSetupControllerProvider.notifier);
    controller.acceptConsents(
      kvkk: _acceptedKvkk,
      agreement: _acceptedAgreement,
    );
    final setupState = ref.read(profileSetupControllerProvider);
    final currentDraft = setupState.providerDraft;
    final customerDraft = setupState.customerDraft;
    final session = ref.read(authControllerProvider).session;

    if (session == null) return;
    final userId = session.user.id;

    final draft =
        (currentDraft ??
                ProviderProfileDraft(
                  userId: userId,
                  fullName: '',
                  phone: '',
                  title: '',
                  city: '',
                  district: '',
                  email: customerDraft?.email ?? session.user.email ?? '',
                  avatarUrl: _avatarUrl,
                ))
            .copyWith(
              userId: userId,
              fullName: _nameCtrl.text.isNotEmpty
                  ? _nameCtrl.text.trim()
                  : currentDraft?.fullName,
              phone: _phoneCtrl.text.isNotEmpty
                  ? normalizePhoneNumber(_phoneCtrl.text)
                  : currentDraft?.phone,
              email:
                  currentDraft?.email ??
                  customerDraft?.email ??
                  session.user.email,
              avatarUrl: _avatarUrl,
              title: _titleCtrl.text.isNotEmpty
                  ? _titleCtrl.text.trim()
                  : currentDraft?.title,
              experienceYears: _experienceCtrl.text.isNotEmpty
                  ? int.tryParse(_experienceCtrl.text.trim()) ?? 0
                  : currentDraft?.experienceYears,
              description: _descCtrl.text.trim().isNotEmpty
                  ? _descCtrl.text.trim()
                  : currentDraft?.description,
            );

    controller.updateProviderDraft(draft);
    await controller.nextStep();
  }

  Future<void> _pickAvatar() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 70,
      maxWidth: 512,
      maxHeight: 512,
    );

    if (image == null) return;

    final userId = ref.read(authControllerProvider).session?.user.id;
    if (userId == null) return;

    final file = File(image.path);
    final fileName = p.basename(image.path);
    final contentType = lookupMimeType(image.path) ?? 'image/jpeg';

    final url = await ref
        .read(profileSetupControllerProvider.notifier)
        .uploadSetupAvatar(
          entityId: userId,
          file: file,
          fileName: fileName,
          contentType: contentType,
        );

    if (url != null && mounted) {
      setState(() => _avatarUrl = url);
    } else if (mounted) {
      final failure = ref.read(profileSetupControllerProvider).failure;
      if (failure != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failure.localizedMessage(context.l10n))));
      }
    }
  }

  void _scrollToFirstError() {
    final context = _formKey.currentContext;
    if (context == null) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeOut,
      alignment: 0.1,
    );
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(profileSetupControllerProvider);
    final isUploadingAvatar = setupState.isUploadingAvatar;
    final l10n = context.l10n;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: AppSpacing.md),
          ProfileStepHeader(
            currentStep: 1,
            totalSteps: 4,
            title: l10n.basicInfo,
            subtitle: l10n.providerBasicInfoSubtitle,
            titleSize: 28,
          ),
          const SizedBox(height: AppSpacing.lg),
          ProviderSetupSectionCard(
            icon: Icons.camera_alt_outlined,
            title: l10n.profilePhoto,
            children: [
              const SizedBox(height: AppSpacing.md),
              Row(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceVariant,
                      borderRadius: BorderRadius.circular(AppRadius.lg),
                      border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.5),
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _avatarUrl != null
                        ? AppCachedImage(
                            imageUrl: _avatarUrl,
                            fit: BoxFit.cover,
                          )
                        : const Icon(
                            Icons.add_a_photo_outlined,
                            size: 28,
                            color: AppColors.textMuted,
                          ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.profilePhotoHelp,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          l10n.maxPhotoSize,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            color: AppColors.textSecondary.withValues(
                              alpha: 0.7,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: isUploadingAvatar ? null : _pickAvatar,
                icon: isUploadingAvatar
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.add_photo_alternate_outlined, size: 18),
                label: Text(
                  _avatarUrl != null ? l10n.changePhoto : l10n.uploadPhoto,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg,
                    vertical: AppSpacing.sm,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ProviderSetupSectionCard(
            icon: Icons.badge_outlined,
            title: l10n.identityInfo,
            children: [
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.fullNameOrCompany,
                controller: _nameCtrl,
                focusNode: _nameFocus,
                hintText: l10n.fullNameOrCompanyHint,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.compose([
                  Validators.required,
                  Validators.minLength(3, l10n.fullNameValidationLabel),
                ]),
                onSubmitted: (_) => _phoneFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.phone,
                controller: _phoneCtrl,
                focusNode: _phoneFocus,
                hintText: l10n.phoneHint,
                keyboardType: TextInputType.text,
                textInputAction: TextInputAction.next,
                inputFormatters: [PhoneFormatter()],
                validator: Validators.compose([
                  Validators.required,
                  Validators.phone,
                ]),
                onSubmitted: (_) => _titleFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.professionalTitle,
                controller: _titleCtrl,
                focusNode: _titleFocus,
                hintText: l10n.professionalTitleHint,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                validator: Validators.compose([
                  Validators.required,
                  Validators.minLength(
                    3,
                    l10n.professionalTitleValidationLabel,
                  ),
                ]),
                onSubmitted: (_) => _experienceFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.experienceYears,
                controller: _experienceCtrl,
                focusNode: _experienceFocus,
                hintText: l10n.experienceYearsHint,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  NumericInputFormatters.digitsOnly(maxLength: 2),
                ],
                textInputAction: TextInputAction.next,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) return null;
                  final parsed = int.tryParse(value.trim());
                  if (parsed == null) return l10n.experienceYearsIntegerError;
                  if (parsed < 0) return l10n.experienceYearsNegativeError;
                  return null;
                },
                onSubmitted: (_) => _descFocus.requestFocus(),
              ),
              const SizedBox(height: AppSpacing.md),
              AuthTextField(
                label: l10n.shortDescription,
                controller: _descCtrl,
                focusNode: _descFocus,
                hintText: l10n.shortDescriptionHint,
                maxLines: 3,
                textCapitalization: TextCapitalization.sentences,
                validator: (value) {
                  if (value != null && value.trim().length > 500) {
                    return l10n.descriptionMaxLengthError;
                  }
                  return null;
                },
              ),
              const SizedBox(height: AppSpacing.xxs),
              Align(
                alignment: Alignment.centerRight,
                child: AnimatedBuilder(
                  animation: _descCtrl,
                  builder: (context, _) => Text(
                    '${_descCtrl.text.length} / 500',
                    style: TextStyle(
                      fontSize: 12,
                      color: _descCtrl.text.length > 500
                          ? AppColors.error
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.lg),
          ConsentTile(
            value: _acceptedKvkk,
            text: l10n.kvkkConsent,
            isRequired: true,
            onChanged: (v) => setState(() => _acceptedKvkk = v),
          ),
          ConsentTile(
            value: _acceptedAgreement,
            text: l10n.userAgreementConsent,
            isRequired: true,
            onChanged: (v) => setState(() => _acceptedAgreement = v),
          ),
          const SizedBox(height: AppSpacing.xl),
          ProviderSetupNextButton(
            label: l10n.continueAction,
            onPressed: _canContinue ? _onNext : null,
          ),
          const SizedBox(height: AppSpacing.lg),
        ],
      ),
    );
  }
}
