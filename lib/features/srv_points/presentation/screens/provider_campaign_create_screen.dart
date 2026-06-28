import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/domain/category.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../../media/data/media_repository.dart';
import '../../../media/domain/media_entity_type.dart';
import '../controllers/srv_providers.dart';

class ProviderCampaignCreateScreen extends ConsumerStatefulWidget {
  const ProviderCampaignCreateScreen({super.key});

  @override
  ConsumerState<ProviderCampaignCreateScreen> createState() =>
      _ProviderCampaignCreateScreenState();
}

class _ProviderCampaignCreateScreenState
    extends ConsumerState<ProviderCampaignCreateScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _cityCtrl = TextEditingController();
  final _districtsCtrl = TextEditingController();
  final _termsCtrl = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  Category? _selectedCategory;
  File? _pickedImage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _cityCtrl.dispose();
    _districtsCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final initial = isStart
        ? (_startDate ?? DateTime.now().add(const Duration(days: 1)))
        : (_endDate ??
            _startDate?.add(const Duration(days: 7)) ??
            DateTime.now().add(const Duration(days: 7)));

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      locale: const Locale('tr'),
    );

    if (picked != null) {
      setState(() {
        if (isStart) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(picked)) {
            _endDate = picked.add(const Duration(days: 7));
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    try {
      final xFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1200,
      );
      if (xFile == null) return;

      final file = File(xFile.path);
      final sizeInMb = await file.length() / (1024 * 1024);
      if (sizeInMb > 10) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Dosya boyutu 10 MB\'dan büyük olamaz.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      final mimeType = lookupMimeType(xFile.path);
      if (mimeType == null ||
          !['image/jpeg', 'image/png', 'image/webp'].contains(mimeType)) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Sadece JPEG, PNG ve WEBP kabul edilir.'),
            behavior: SnackBarBehavior.floating,
          ),
        );
        return;
      }

      setState(() => _pickedImage = file);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Görsel seçilemedi: $e'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<String?> _uploadImage(String entityId) async {
    if (_pickedImage == null) return null;

    final mediaRepo = ref.read(mediaRepositoryProvider);
    final fileName = _pickedImage!.path.split('/').last;
    final mimeType = lookupMimeType(_pickedImage!.path) ?? 'image/jpeg';

    final mediaFile = await mediaRepo.uploadMedia(
      entityType: MediaEntityType.campaign,
      entityId: entityId,
      file: _pickedImage!,
      fileName: fileName,
      contentType: mimeType,
    );

    return mediaFile.url;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Lütfen başlangıç ve bitiş tarihlerini seçin.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);
    try {
      final repo = ref.read(campaignRepositoryProvider);
      final districts = _districtsCtrl.text
          .split(',')
          .map((d) => d.trim())
          .where((d) => d.isNotEmpty)
          .toList();

      final campaign = await repo.createCampaign(
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        discountRate: 10.00,
        categoryId: _selectedCategory?.id,
        city: _cityCtrl.text.trim(),
        districts: districts,
        terms: _termsCtrl.text.trim(),
        startDate: _startDate!,
        endDate: _endDate!,
      );

      ref.invalidate(providerCampaignsProvider);

      String? imageError;
      if (_pickedImage != null) {
        try {
          final imageUrl = await _uploadImage(campaign.id);
          if (imageUrl != null) {
            await repo.updateCampaignMetadata(
              campaignId: campaign.id,
              imageUrl: imageUrl,
            );
          }
        } catch (e) {
          imageError = e.toString();
        }
      }

      if (!mounted) return;
      if (imageError != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Kampanya oluşturuldu, görsel yüklenemedi: $imageError',
            ),
            backgroundColor: AppColors.warning,
            behavior: SnackBarBehavior.floating,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Kampanyanız başarıyla oluşturuldu.'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kampanya oluşturulamadı: $e'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kampanya Oluştur'),
        backgroundColor: AppColors.background,
        foregroundColor: AppColors.text,
        titleTextStyle: const TextStyle(
          color: AppColors.text,
          fontSize: 18,
          fontWeight: FontWeight.w700,
          height: 1.25,
        ),
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        actions: [
          IconButton(
            tooltip: 'Görsel ekle',
            icon: Icon(
              _pickedImage != null ? Icons.check_circle : Icons.image_outlined,
              color: _pickedImage != null
                  ? AppColors.success
                  : AppColors.textSecondary,
            ),
            onPressed: _isSubmitting ? null : _pickImage,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.md,
            AppSpacing.lg,
            AppSpacing.xxl + 88,
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_pickedImage != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Stack(
                      children: [
                        Image.file(
                          _pickedImage!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                        Positioned(
                          top: AppSpacing.xs,
                          right: AppSpacing.xs,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _pickedImage = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(Icons.close,
                                  size: 18, color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                TextFormField(
                  controller: _titleCtrl,
                  decoration: _inputDecoration('Kampanya Başlığı'),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? 'Baslik zorunludur' : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionCtrl,
                  decoration: _inputDecoration('Açıklama'),
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                ),
                const SizedBox(height: AppSpacing.md),
                Container(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(
                        color: AppColors.border.withValues(alpha: 0.7)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: AppColors.success.withValues(alpha: 0.1),
                          borderRadius:
                              BorderRadius.circular(AppRadius.xs),
                        ),
                        child: const Icon(Icons.discount_outlined,
                            color: AppColors.success, size: 20),
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'İndirim Oranı',
                            style: TextStyle(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            '%10',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.success,
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.sm,
                          vertical: AppSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.infoBg,
                          borderRadius:
                              BorderRadius.circular(AppRadius.pill),
                        ),
                        child: const Text(
                          'MVP Sabit',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _DatePickerButton(
                        label: 'Başlangıç Tarihi',
                        date: _startDate,
                        onTap: () => _pickDate(context, true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _DatePickerButton(
                        label: 'Bitiş Tarihi',
                        date: _endDate,
                        onTap: () => _pickDate(context, false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                categoriesAsync.when(
                  data: (categories) => DropdownButtonFormField<Category>(
                    initialValue: _selectedCategory,
                    decoration: _inputDecoration('Kategori'),
                    items: categories.map((c) {
                      return DropdownMenuItem(
                        value: c,
                        child: Text(c.name),
                      );
                    }).toList(),
                    onChanged: (v) {
                      setState(() => _selectedCategory = v);
                    },
                    hint: const Text('Kategori seçin'),
                  ),
                  loading: () => const SizedBox(
                    height: 56,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _cityCtrl,
                  decoration: _inputDecoration('Şehir'),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _districtsCtrl,
                  decoration: _inputDecoration(
                    'Hizmet Bölgeleri',
                    helperText: 'Virgülle ayirarak girin',
                  ),
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _termsCtrl,
                  decoration: _inputDecoration('Kampanya Şartları'),
                  maxLines: 4,
                  textInputAction: TextInputAction.newline,
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.md,
          ),
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.96),
            border: Border(
              top: BorderSide(
                  color: AppColors.border.withValues(alpha: 0.7)),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: _isSubmitting ? null : _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.secondary,
                foregroundColor: AppColors.surface,
                disabledBackgroundColor: AppColors.surfaceVariant,
                disabledForegroundColor: AppColors.textMuted,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface,
                      ),
                    )
                  : const Text(
                      'Kampanyayı Yayınla',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(String label, {String? helperText}) {
    return InputDecoration(
      labelText: label,
      helperText: helperText,
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide:
            BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.secondary),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppRadius.md),
        borderSide: const BorderSide(color: AppColors.error),
      ),
      contentPadding: const EdgeInsets.all(AppSpacing.md),
    );
  }
}

class _DatePickerButton extends StatelessWidget {
  const _DatePickerButton({
    required this.label,
    required this.date,
    required this.onTap,
  });

  final String label;
  final DateTime? date;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(
            color: date != null
                ? AppColors.secondary.withValues(alpha: 0.5)
                : AppColors.border.withValues(alpha: 0.7),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                const Icon(Icons.calendar_today_outlined,
                    size: 16, color: AppColors.textSecondary),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('d MMM yyyy', 'tr').format(date!)
                        : 'Seçilmedi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight:
                          date != null ? FontWeight.w600 : FontWeight.w400,
                      color: date != null
                          ? AppColors.text
                          : AppColors.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
