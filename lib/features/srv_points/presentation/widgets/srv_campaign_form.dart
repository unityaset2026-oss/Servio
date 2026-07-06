import 'package:flutter/material.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/campaign.dart';

class CampaignForm extends StatefulWidget {
  const CampaignForm({super.key, required this.onSubmit, this.initialCampaign});

  final void Function({
    required String title,
    String? description,
    required double discountRate,
    required DateTime startDate,
    required DateTime endDate,
    String? categoryId,
    String? city,
    List<String>? districts,
    String? imageUrl,
    String? terms,
  })
  onSubmit;
  final Campaign? initialCampaign;

  @override
  State<CampaignForm> createState() => _CampaignFormState();
}

class _CampaignFormState extends State<CampaignForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleCtrl;
  late final TextEditingController _descriptionCtrl;
  late final TextEditingController _discountRateCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _termsCtrl;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    final c = widget.initialCampaign;
    _titleCtrl = TextEditingController(text: c?.title ?? '');
    _descriptionCtrl = TextEditingController(text: c?.description ?? '');
    _discountRateCtrl = TextEditingController(
      text: c != null ? '${c.discountRate}' : '',
    );
    _cityCtrl = TextEditingController(text: c?.city ?? '');
    _termsCtrl = TextEditingController(text: c?.terms ?? '');
    _startDate = c?.startDate ?? DateTime.now();
    _endDate = c?.endDate ?? DateTime.now().add(const Duration(days: 30));
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _discountRateCtrl.dispose();
    _cityCtrl.dispose();
    _termsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _titleCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.campaignTitleLabel,
              hintText: context.l10n.campaignTitleHint,
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? context.l10n.campaignTitleRequired : null,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _descriptionCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.campaignDescriptionLabel,
              hintText: context.l10n.campaignDescriptionHint,
            ),
            maxLines: 3,
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _discountRateCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.discountRateLabel,
              hintText: context.l10n.discountRateHint('10'),
              suffixText: '%',
            ),
            keyboardType: TextInputType.number,
            validator: (v) {
              if (v == null || v.trim().isEmpty) {
                return context.l10n.discountRateRequired;
              }
              final rate = double.tryParse(v);
              if (rate == null || rate <= 0 || rate > 100) {
                return context.l10n.discountRateRange;
              }
              return null;
            },
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: _DateField(
                  label: context.l10n.startDateLabel,
                  date: _startDate,
                  onChanged: (d) => setState(() => _startDate = d),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _DateField(
                  label: context.l10n.endDateLabel,
                  date: _endDate,
                  onChanged: (d) => setState(() => _endDate = d),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _cityCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.cityLabel,
              hintText: context.l10n.campaignCityHint,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          TextFormField(
            controller: _termsCtrl,
            decoration: InputDecoration(
              labelText: context.l10n.campaignTermsLabel,
              hintText: context.l10n.campaignTermsHint,
            ),
            maxLines: 4,
          ),
          const SizedBox(height: AppSpacing.lg),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _submit,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(
                context.l10n.createCampaign,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    widget.onSubmit(
      title: _titleCtrl.text.trim(),
      description: _descriptionCtrl.text.trim().isEmpty
          ? null
          : _descriptionCtrl.text.trim(),
      discountRate: double.parse(_discountRateCtrl.text.trim()),
      startDate: _startDate,
      endDate: _endDate,
      city: _cityCtrl.text.trim().isEmpty ? null : _cityCtrl.text.trim(),
      terms: _termsCtrl.text.trim().isEmpty ? null : _termsCtrl.text.trim(),
    );
  }
}

class _DateField extends StatelessWidget {
  const _DateField({
    required this.label,
    required this.date,
    required this.onChanged,
  });

  final String label;
  final DateTime date;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    final dateStr =
        '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';

    return InkWell(
      onTap: () async {
        final picked = await showDatePicker(
          context: context,
          initialDate: date,
          firstDate: DateTime.now().subtract(const Duration(days: 30)),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );
        if (picked != null) {
          onChanged(picked);
        }
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
        child: Text(dateStr, style: const TextStyle(fontSize: 14)),
      ),
    );
  }
}
