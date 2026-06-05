import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/route_paths.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/controllers/auth_providers.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../domain/profile_draft.dart';
import '../controllers/profile_setup_controller.dart';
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
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _districtCtrl = TextEditingController();
  final _addressCtrl = TextEditingController();

  String? _nameError;
  String? _phoneError;
  String? _cityError;
  String? _districtError;

  final _categories = [
    'Ev Bakımı',
    'Araç Servisi',
    'Elektronik',
    'Tesisat',
    'Montaj',
    'Acil Yardım',
  ];
  final _selectedCategories = <String>{};

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _addressCtrl.dispose();
    super.dispose();
  }

  bool _validate() {
    var valid = true;
    setState(() {
      _nameError =
          Validators.required(_nameCtrl.text, 'Ad soyad') ??
          Validators.minLength(3, 'Ad soyad')(_nameCtrl.text);
      _phoneError =
          Validators.required(_phoneCtrl.text, 'Telefon') ??
          Validators.phone(_phoneCtrl.text);
      _cityError = Validators.required(_cityCtrl.text, 'Şehir');
      _districtError = Validators.required(_districtCtrl.text, 'İlçe');

      if (_nameError != null ||
          _phoneError != null ||
          _cityError != null ||
          _districtError != null) {
        valid = false;
      }
    });
    return valid;
  }

  Future<void> _onSave() async {
    if (!_validate()) return;

    final authState = ref.read(authControllerProvider);
    final userId = authState.session?.user.id ?? _devProfileSetupUserId;

    final setupState = ref.read(profileSetupControllerProvider);
    final draft = ProfileDraft(
      userId: userId,
      fullName: _nameCtrl.text.trim(),
      phone: _phoneCtrl.text.trim(),
      email: _emailCtrl.text.trim().isEmpty ? null : _emailCtrl.text.trim(),
      city: _cityCtrl.text.trim(),
      district: _districtCtrl.text.trim(),
      address: _addressCtrl.text.trim().isEmpty
          ? null
          : _addressCtrl.text.trim(),
      role: setupState.selectedRole,
      preferredCategories: _selectedCategories.toList(),
    );

    ref
        .read(profileSetupControllerProvider.notifier)
        .updateCustomerDraft(draft);

    final success = await ref
        .read(profileSetupControllerProvider.notifier)
        .submitCustomerProfile();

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
            // Header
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
            // Personal info card
            _buildSectionCard(
              icon: Icons.person_rounded,
              title: 'Kişisel Bilgiler',
              children: [
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Ad Soyad',
                  controller: _nameCtrl,
                  hintText: isCorporate
                      ? 'Resmi Şirket Unvanı'
                      : 'Adınız Soyadınız',
                  textCapitalization: TextCapitalization.words,
                  errorText: _nameError,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Telefon',
                  controller: _phoneCtrl,
                  hintText: '5XX XXX XX XX',
                  keyboardType: TextInputType.phone,
                  errorText: _phoneError,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'E-posta',
                  controller: _emailCtrl,
                  hintText: 'ornek@email.com',
                  keyboardType: TextInputType.emailAddress,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // Address card
            _buildSectionCard(
              icon: Icons.location_on_outlined,
              title: 'Adres & Konum',
              children: [
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Şehir',
                  controller: _cityCtrl,
                  hintText: 'İstanbul',
                  textCapitalization: TextCapitalization.words,
                  errorText: _cityError,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'İlçe',
                  controller: _districtCtrl,
                  hintText: 'Kadıköy',
                  textCapitalization: TextCapitalization.words,
                  errorText: _districtError,
                ),
                const SizedBox(height: AppSpacing.md),
                AuthTextField(
                  label: 'Açık adres',
                  controller: _addressCtrl,
                  hintText: 'Mahalle, sokak, bina ve daire no...',
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 2,
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            // Categories card
            _buildSectionCard(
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
                Wrap(
                  spacing: AppSpacing.xs,
                  runSpacing: AppSpacing.xs,
                  children: _categories.map((category) {
                    final isSelected = _selectedCategories.contains(category);
                    return FilterChip(
                      label: Text(
                        category,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: isSelected
                              ? AppColors.surface
                              : AppColors.text,
                        ),
                      ),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedCategories.add(category);
                          } else {
                            _selectedCategories.remove(category);
                          }
                        });
                      },
                      backgroundColor: AppColors.surfaceVariant,
                      selectedColor: AppColors.secondary,
                      checkmarkColor: AppColors.surface,
                      side: BorderSide.none,
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.sm + 2,
                        vertical: AppSpacing.xs + 2,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.pill),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            // Buttons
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

  Widget _buildSectionCard({
    required IconData icon,
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border.withValues(alpha: 0.5)),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: Icon(icon, size: 20, color: AppColors.secondary),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    color: AppColors.text,
                    letterSpacing: -0.2,
                  ),
                ),
              ),
            ],
          ),
          ...children,
        ],
      ),
    );
  }
}

// TODO(profile-setup): Remove this dev fallback before production.
const _devProfileSetupUserId = 'dev-profile-setup-user';
