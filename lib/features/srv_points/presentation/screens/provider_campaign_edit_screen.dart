import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:mime/mime.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../catalog/domain/category.dart';
import '../../../catalog/presentation/controllers/catalog_providers.dart';
import '../../domain/campaign.dart';
import '../controllers/srv_action_controller.dart';
import '../controllers/srv_providers.dart';
import '../widgets/campaign_location_selector.dart';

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
  final _termCtrl = TextEditingController();

  DateTime? _startDate;
  DateTime? _endDate;
  Category? _selectedCategory;
  String? _selectedCity;
  final _selectedDistricts = <String>{};
  final _terms = <String>[];
  File? _pickedImage;
  String? _existingImageUrl;
  bool _initialized = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _termCtrl.dispose();
    super.dispose();
  }

  void _initFromCampaign(Campaign campaign) {
    if (_initialized) return;
    _initialized = true;
    _titleCtrl.text = campaign.title;
    _descriptionCtrl.text = campaign.description ?? '';
    _selectedCity = campaign.city;
    _selectedDistricts
      ..clear()
      ..addAll(campaign.districts ?? const <String>[]);
    _terms
      ..clear()
      ..addAll(
        (campaign.terms ?? '')
            .split('\n')
            .map((term) => term.trim())
            .where((term) => term.isNotEmpty),
      );
    _startDate = campaign.startDate;
    _endDate = campaign.endDate;
    _existingImageUrl = campaign.imageUrl;
  }

  void _addTerm() {
    final value = _termCtrl.text.trim();
    if (value.isEmpty) return;
    setState(() {
      _terms.add(value);
      _termCtrl.clear();
    });
  }

  void _removeTerm(int index) {
    setState(() => _terms.removeAt(index));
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
      locale: Localizations.localeOf(context),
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
    final l10n = context.l10n;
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
          SnackBar(
            content: Text(l10n.imageTooBig10MB),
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
          SnackBar(
            content: Text(l10n.onlyImageAccepted),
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
          content: Text(l10n.imagePickFailed(e.toString())),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<String?> _uploadImage() async {
    if (_pickedImage == null) return null;
    return ref
        .read(srvPointsActionControllerProvider.notifier)
        .uploadCampaignImage(entityId: widget.campaignId, file: _pickedImage!);
  }

  Future<void> _submit() async {
    final l10n = context.l10n;
    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_startDate == null || _endDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.selectDates),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final imageUrl = await _uploadImage();

    final campaign = await ref
        .read(srvPointsActionControllerProvider.notifier)
        .updateCampaign(
          campaignId: widget.campaignId,
          title: _titleCtrl.text.trim(),
          description: _descriptionCtrl.text.trim(),
          categoryId: _selectedCategory?.id,
          city: _selectedCity,
          districts: _selectedDistricts.toList(),
          terms: _terms.join('\n'),
          startDate: _startDate!,
          endDate: _endDate!,
          imageUrl: imageUrl ?? _existingImageUrl,
        );

    if (!mounted) return;

    if (campaign != null) {
      ref.invalidate(providerCampaignsProvider);
      ref.invalidate(campaignDetailProvider(widget.campaignId));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(l10n.campaignUpdated),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
      context.pop();
    } else {
      final error = ref.read(srvPointsActionControllerProvider).error;
      if (error != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(error),
            backgroundColor: AppColors.error,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final campaignAsync = ref.watch(campaignDetailProvider(widget.campaignId));
    final categoriesAsync = ref.watch(activeCategoriesProvider);
    final providerCategoryIdAsync = ref.watch(
      currentProviderCategoryIdProvider,
    );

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
            body: Center(child: Text(l10n.campaignNotFound)),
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
        if (_selectedCategory == null &&
            providerCategoryIdAsync.valueOrNull != null) {
          categoriesAsync.whenData((categories) {
            for (final c in categories) {
              if (c.id == providerCategoryIdAsync.valueOrNull) {
                _selectedCategory = c;
                break;
              }
            }
          });
        }

        return _buildForm(
          context,
          categoriesAsync,
          providerCategoryIdAsync.valueOrNull,
        );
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
        body: Center(
          child: Text(context.l10n.errorWithMessage(err.toString())),
        ),
      ),
    );
  }

  Widget _buildForm(
    BuildContext context,
    AsyncValue<List<Category>> categoriesAsync,
    String? providerCategoryId,
  ) {
    final l10n = context.l10n;
    final isSubmitting = ref
        .watch(srvPointsActionControllerProvider)
        .isSubmitting;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(l10n.editCampaignTitle),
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
            tooltip: l10n.changeImage,
            icon: Icon(
              _pickedImage != null ? Icons.check_circle : Icons.image_outlined,
              color: _pickedImage != null
                  ? AppColors.success
                  : AppColors.textSecondary,
            ),
            onPressed: isSubmitting ? null : _pickImage,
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
                            onTap: () => setState(() => _pickedImage = null),
                            child: Container(
                              padding: const EdgeInsets.all(4),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                size: 18,
                                color: Colors.white,
                              ),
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
                            child: const Icon(
                              Icons.campaign_outlined,
                              color: AppColors.textMuted,
                              size: 40,
                            ),
                          ),
                        ),
                        Positioned(
                          top: AppSpacing.xs,
                          right: AppSpacing.xs,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(
                                AppRadius.pill,
                              ),
                            ),
                            child: Text(
                              l10n.currentImage,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                              ),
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
                  decoration: _inputDecoration(l10n.campaignTitleLabel),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? l10n.campaignTitleRequired
                      : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _descriptionCtrl,
                  decoration: _inputDecoration(l10n.campaignDescriptionLabel),
                  maxLines: 3,
                  textInputAction: TextInputAction.newline,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    Expanded(
                      child: _DatePickerButton(
                        label: l10n.startDateLabel,
                        date: _startDate,
                        onTap: () => _pickDate(context, true),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.sm),
                    Expanded(
                      child: _DatePickerButton(
                        label: l10n.endDateLabel,
                        date: _endDate,
                        onTap: () => _pickDate(context, false),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                categoriesAsync.when(
                  data: (categories) {
                    final allowedCategories = providerCategoryId == null
                        ? <Category>[]
                        : categories
                              .where((c) => c.id == providerCategoryId)
                              .toList();
                    if (_selectedCategory != null &&
                        !allowedCategories.any(
                          (c) => c.id == _selectedCategory!.id,
                        )) {
                      _selectedCategory = allowedCategories.isEmpty
                          ? null
                          : allowedCategories.first;
                    }
                    return DropdownButtonFormField<Category>(
                      initialValue: _selectedCategory,
                      decoration: _inputDecoration(l10n.categoryLabel),
                      items: allowedCategories.map((c) {
                        return DropdownMenuItem(value: c, child: Text(c.name));
                      }).toList(),
                      onChanged: allowedCategories.isEmpty
                          ? null
                          : (v) => setState(() => _selectedCategory = v),
                      hint: Text(
                        allowedCategories.isEmpty
                            ? l10n.providerCategoryNotFound
                            : l10n.categorySelectHint,
                      ),
                      validator: (v) =>
                          v == null ? l10n.campaignCategoryRequired : null,
                    );
                  },
                  loading: () => const SizedBox(
                    height: 56,
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (_, _) => const SizedBox.shrink(),
                ),
                const SizedBox(height: AppSpacing.md),
                CampaignLocationSelector(
                  selectedCity: _selectedCity,
                  selectedDistricts: _selectedDistricts,
                  onCityChanged: (city) {
                    setState(() => _selectedCity = city);
                  },
                  onDistrictsChanged: (districts) {
                    setState(() {
                      _selectedDistricts
                        ..clear()
                        ..addAll(districts);
                    });
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                _buildTermsEditor(context),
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
              top: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
            ),
          ),
          child: SizedBox(
            width: double.infinity,
            height: 54,
            child: ElevatedButton(
              onPressed: isSubmitting ? null : _submit,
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
              child: isSubmitting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.surface,
                      ),
                    )
                  : Text(
                      l10n.saveCampaign,
                      style: const TextStyle(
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
        borderSide: BorderSide(color: AppColors.border.withValues(alpha: 0.7)),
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

  Widget _buildTermsEditor(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          context.l10n.campaignTermsLabel,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: AppColors.text,
          ),
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          children: [
            Expanded(
              child: TextFormField(
                controller: _termCtrl,
                decoration: _inputDecoration(
                  context.l10n.campaignTermPlaceholder,
                ),
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _addTerm(),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            IconButton.filled(
              tooltip: context.l10n.addTermTooltip,
              onPressed: _addTerm,
              icon: const Icon(Icons.add_rounded),
            ),
          ],
        ),
        if (_terms.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.sm),
          ..._terms.asMap().entries.map((entry) {
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_rounded,
                    size: 18,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      entry.value,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.text,
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: context.l10n.removeTermTooltip,
                    onPressed: () => _removeTerm(entry.key),
                    icon: const Icon(Icons.close_rounded, size: 18),
                  ),
                ],
              ),
            );
          }),
        ],
      ],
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
    final l10n = context.l10n;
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
              style: const TextStyle(fontSize: 12, color: AppColors.textMuted),
            ),
            const SizedBox(height: AppSpacing.xxs),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 16,
                  color: AppColors.textSecondary,
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat(
                            'd MMM yyyy',
                            Localizations.localeOf(context).languageCode,
                          ).format(date!)
                        : l10n.notSelected,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: date != null
                          ? FontWeight.w600
                          : FontWeight.w400,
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
