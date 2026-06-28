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
import '../../domain/campaign.dart';
import '../controllers/srv_providers.dart';

class ProviderCampaignEditScreen extends ConsumerStatefulWidget {
  const ProviderCampaignEditScreen({super.key, required this.campaignId});

  final String campaignId;

  @override
  ConsumerState<ProviderCampaignEditScreen> createState() =>
      _ProviderCampaignEditScreenState();
}

class _ProviderCampaignEditScreenState
    extends ConsumerState<ProviderCampaignEditScreen> {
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
  String? _existingImageUrl;
  bool _isSubmitting = false;
  bool _initialized = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _cityCtrl.dispose();
    _districtsCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  void _initFromCampaign(Campaign campaign) {
    if (_initialized) return;
    _initialized = true;
    _titleCtrl.text = campaign.title;
    _descriptionCtrl.text = campaign.description ?? '';
    _cityCtrl.text = campaign.city ?? '';
    _districtsCtrl.text = campaign.districts?.join(', ') ?? '';
    _termsCtrl.text = campaign.terms ?? '';
    _startDate = campaign.startDate;
    _endDate = campaign.endDate;
    _existingImageUrl = campaign.imageUrl;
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

  Future<String?> _uploadImage() async {
    if (_pickedImage == null) return null;

    final mediaRepo = ref.read(mediaRepositoryProvider);
    final fileName = _pickedImage!.path.split('/').last;
    final mimeType = lookupMimeType(_pickedImage!.path) ?? 'image/jpeg';

    final mediaFile = await mediaRepo.uploadMedia(
      entityType: MediaEntityType.campaign,
      entityId: widget.campaignId,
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
      final imageUrl = await _uploadImage();

      final repo = ref.read(campaignRepositoryProvider);
      final districts = _districtsCtrl.text
          .split(',')
          .map((d) => d.trim())
          .where((d) => d.isNotEmpty)
          .toList();

      await repo.updateCampaignMetadata(
        campaignId: widget.campaignId,
        title: _titleCtrl.text.trim(),
        description: _descriptionCtrl.text.trim(),
        categoryId: _selectedCategory?.id,
        city: _cityCtrl.text.trim(),
        districts: districts,
        terms: _termsCtrl.text.trim(),
        startDate: _startDate!,
        endDate: _endDate!,
        imageUrl: imageUrl ?? _existingImageUrl,
      );

      ref.invalidate(providerCampaignsProvider);
      ref.invalidate(campaignDetailProvider(widget.campaignId));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Kampanya güncellendi.'),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Kampanya güncellenemedi: $e'),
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
    final campaignAsync = ref.watch(campaignDetailProvider(widget.campaignId));
    final categoriesAsync = ref.watch(activeCategoriesProvider);

    return campaignAsync.when(
      data: (campaign) {
        if (campaign == null) {
          return Scaffold(
            backgroundColor: AppColors.background,
            appBar: AppBar(
              backgroundColor: AppColors.background,
              foregroundColor: AppColors.text,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
            ),
            body: const Center(child: Text('Kampanya bulunamadı.')),
          );
        }
        _initFromCampaign(campaign);

        // Find matching category
        if (_selectedCategory == null && campaign.categoryId != null) {
          categoriesAsync.whenData((categories) {
            for (final c in categories) {
              if (c.id == campaign.categoryId) {
                _selectedCategory = c;
                break;
              }
            }
          });
        }

        return _buildForm(context, categoriesAsync);
      },
      loading: () => const Scaffold(
        backgroundColor: AppColors.background,
        body: Center(child: CircularProgressIndicator()),
      ),
      error: (err, _) => Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          backgroundColor: AppColors.background,
          foregroundColor: AppColors.text,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        body: Center(child: Text('Hata: $err')),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    AsyncValue<List<Category>> categoriesAsync,
  ) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Kampanya Düzenle'),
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
            tooltip: 'Görsel değiştir',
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
                ] else if (_existingImageUrl != null) ...[
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    child: Stack(
                      children: [
                        Image.network(
                          _existingImageUrl!,
                          height: 160,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => Container(
                            height: 160,
                            color: AppColors.surfaceVariant,
                            child: const Icon(Icons.campaign_outlined,
                                color: AppColors.textMuted, size: 40),
                          ),
                        ),
                        Positioned(
                          top: AppSpacing.xs,
                          right: AppSpacing.xs,
                          child: Container(
                            padding:
                                const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius:
                                  BorderRadius.circular(AppRadius.pill),
                            ),
                            child: const Text('Mevcut Görsel',
                                style: TextStyle(
                                    color: Colors.white, fontSize: 11)),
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
                      'Kaydet',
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
