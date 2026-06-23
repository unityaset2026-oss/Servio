import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/phone_number.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../domain/corporate_profile_draft.dart';
import '../../domain/profile_draft.dart';
import '../controllers/profile_setup_controller.dart';
import '../widgets/customer_setup_category_chips.dart';
import '../widgets/customer_setup_corporate_step.dart';
import '../widgets/customer_setup_location_step.dart';
import '../widgets/customer_setup_personal_info_step.dart';
import '../widgets/customer_setup_section_card.dart';
import '../widgets/profile_setup_shell.dart';

class CustomerProfileSetupScreen extends ConsumerStatefulWidget {
  const CustomerProfileSetupScreen({super.key});

  @override
  ConsumerState<CustomerProfileSetupScreen> createState() =>
      _CustomerProfileSetupScreenState();
}

class _CustomerProfileSetupScreenState
    extends ConsumerState<CustomerProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _cityFocus = FocusNode();
  final _districtFocus = FocusNode();
  final _addressFocus = FocusNode();

  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  final _selectedCategories = <String>{};
  double? _latitude;
  double? _longitude;

  // --- corporate controllers ---
  final _sectorCtrl = TextEditingController();
  final _authorizedPersonCtrl = TextEditingController();
  final _authorizedTitleCtrl = TextEditingController();
  final _taxOfficeCtrl = TextEditingController();
  final _taxNumberCtrl = TextEditingController();

  final _sectorFocus = FocusNode();
  final _authorizedPersonFocus = FocusNode();
  final _authorizedTitleFocus = FocusNode();
  final _taxOfficeFocus = FocusNode();
  final _taxNumberFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    _prefillFromAuthSession();
  }

  @override
  void dispose() {
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _cityFocus.dispose();
    _districtFocus.dispose();
    _addressFocus.dispose();
    _sectorFocus.dispose();
    _authorizedPersonFocus.dispose();
    _authorizedTitleFocus.dispose();
    _taxOfficeFocus.dispose();
    _taxNumberFocus.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _addressCtrl.dispose();
    _sectorCtrl.dispose();
    _authorizedPersonCtrl.dispose();
    _authorizedTitleCtrl.dispose();
    _taxOfficeCtrl.dispose();
    _taxNumberCtrl.dispose();
    super.dispose();
  }

  void _prefillFromAuthSession() {
    final setupState = ref.read(profileSetupControllerProvider);
    final draft = setupState.customerDraft;
    if (draft != null) {
      _nameCtrl.text = draft.fullName;
      _phoneCtrl.text = draft.phone ?? '';
      _emailCtrl.text = draft.email ?? '';
      _cityCtrl.text = draft.city ?? '';
      _districtCtrl.text = draft.district ?? '';
      _addressCtrl.text = draft.address ?? '';
      _latitude = draft.latitude;
      _longitude = draft.longitude;
      _selectedCategories
        ..clear()
        ..addAll(draft.preferredCategories);
    } else {
      final user = ref.read(authControllerProvider).session?.user;
      if (user != null) {
        _nameCtrl.text = user.fullName ?? '';
        _phoneCtrl.text = user.phone ?? '';
        _emailCtrl.text = user.email ?? '';
      }
    }

    final corporateDraft = setupState.corporateDraft;
    if (corporateDraft != null) {
      _sectorCtrl.text = corporateDraft.sector ?? '';
      _authorizedPersonCtrl.text =
          corporateDraft.authorizedPersonName ?? '';
      _authorizedTitleCtrl.text =
          corporateDraft.authorizedPersonTitle ?? '';
      _taxOfficeCtrl.text = corporateDraft.taxOffice ?? '';
      _taxNumberCtrl.text = corporateDraft.taxNumber ?? '';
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

  Future<void> _onSave() async {
    if (!_formKey.currentState!.validate()) {
      _scrollToFirstError();
      return;
    }

    final authState = ref.read(authControllerProvider);
    final session = authState.session;
    if (session == null) {
      context.go(RoutePaths.login);
      return;
    }
    final userId = session.user.id;

    final setupState = ref.read(profileSetupControllerProvider);
    final isCorporate = setupState.accountType == AccountType.corporate;
    final controller = ref.read(profileSetupControllerProvider.notifier);

    final draft = ProfileDraft(
      userId: userId,
      fullName: _nameCtrl.text.trim(),
      phone: normalizeTurkishMobileNumber(_phoneCtrl.text),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
      latitude: _latitude,
      longitude: _longitude,
      customerType: isCorporate ? 'corporate' : 'individual',
      role: setupState.selectedRole,
      preferredCategories: _selectedCategories.toList(),
    );

    controller.updateCustomerDraft(draft);

    if (isCorporate) {
      final corporateDraft = CorporateProfileDraft(
        userId: userId,
        companyName: _nameCtrl.text.trim(),
        sector: _sectorCtrl.text.trim().isEmpty
            ? null
            : _sectorCtrl.text.trim(),
        authorizedPersonName: _authorizedPersonCtrl.text.trim().isEmpty
            ? null
            : _authorizedPersonCtrl.text.trim(),
        authorizedPersonTitle: _authorizedTitleCtrl.text.trim().isEmpty
            ? null
            : _authorizedTitleCtrl.text.trim(),
        taxOffice: _taxOfficeCtrl.text.trim().isEmpty
            ? null
            : _taxOfficeCtrl.text.trim(),
        taxNumber: _taxNumberCtrl.text.trim().isEmpty
            ? null
            : _taxNumberCtrl.text.trim(),
        address: _addressCtrl.text.trim().isEmpty
            ? null
            : _addressCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
      );
      controller.updateCorporateDraft(corporateDraft);
    }

    final success = isCorporate
        ? await controller.submitCorporateProfile()
        : await controller.submitCustomerProfile();

    if (!mounted) return;

    final failure = ref.read(profileSetupControllerProvider).failure;
    if (!success && failure != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(failure.message),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
      return;
    }

    if (success && mounted) {
      context.go(RoutePaths.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final setupState = ref.watch(profileSetupControllerProvider);
    final isCorporate = setupState.accountType == AccountType.corporate;
    final title = isCorporate
        ? 'Kurumsal Profilini Tamamla'
        : 'Profilini Tamamla';
    final subtitle = isCorporate
        ? 'İşletmenizin bilgilerini tamamlayarak teklif almaya başlayın.'
        : 'Size en uygun hizmetleri sunabilmemiz için\nbilgilerinizi tamamlayın.';

    return ProfileSetupShell(
      fallbackRoute: RoutePaths.profileSetup,
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: AppSpacing.md),
            Text(
              title,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
                height: 1.2,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w400,
                color: AppColors.textSecondary,
                height: 1.4,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            
            CustomerSetupPersonalInfoStep(
              isCorporate: isCorporate,
              nameCtrl: _nameCtrl,
              phoneCtrl: _phoneCtrl,
              emailCtrl: _emailCtrl,
              nameFocus: _nameFocus,
              phoneFocus: _phoneFocus,
              emailFocus: _emailFocus,
              nextFocus: isCorporate ? _sectorFocus : _cityFocus,
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            if (isCorporate) ...[
              CustomerSetupCorporateStep(
                sectorCtrl: _sectorCtrl,
                authorizedPersonCtrl: _authorizedPersonCtrl,
                authorizedTitleCtrl: _authorizedTitleCtrl,
                taxOfficeCtrl: _taxOfficeCtrl,
                taxNumberCtrl: _taxNumberCtrl,
                sectorFocus: _sectorFocus,
                authorizedPersonFocus: _authorizedPersonFocus,
                authorizedTitleFocus: _authorizedTitleFocus,
                taxOfficeFocus: _taxOfficeFocus,
                taxNumberFocus: _taxNumberFocus,
                nextFocus: _cityFocus,
              ),
              const SizedBox(height: AppSpacing.lg),
            ],
            
            CustomerSetupLocationStep(
              cityCtrl: _cityCtrl,
              districtCtrl: _districtCtrl,
              addressCtrl: _addressCtrl,
              latitude: _latitude,
              longitude: _longitude,
              onLocationSelected: (result) {
                _latitude = result.latitude;
                _longitude = result.longitude;
              },
              cityFocus: _cityFocus,
              districtFocus: _districtFocus,
              addressFocus: _addressFocus,
            ),
            
            const SizedBox(height: AppSpacing.lg),
            
            CustomerSetupSectionCard(
              icon: Icons.category_rounded,
              title: 'Tercih ettiğiniz hizmet alanları',
              children: [
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'İlgilendiğiniz kategorileri seçerek size özel teklifler alabilirsiniz.',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                    color: AppColors.textSecondary.withValues(alpha: 0.8),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                CustomerSetupCategoryChips(
                  selectedCategories: _selectedCategories,
                  onChanged: () => setState(() {}),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: setupState.isSubmitting ? null : _onSave,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.surface,
                  disabledBackgroundColor: AppColors.surfaceVariant,
                  disabledForegroundColor: AppColors.textMuted,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                  ),
                ),
                child: setupState.isSubmitting
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.surface,
                        ),
                      )
                    : const Text(
                        'Profili Kaydet',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          letterSpacing: -0.2,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            SizedBox(
              width: double.infinity,
              child: TextButton(
                onPressed: setupState.isSubmitting
                    ? null
                    : () => context.go(RoutePaths.home),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.textSecondary,
                ),
                child: const Text(
                  'Daha Sonra',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }
}
