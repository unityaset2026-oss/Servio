import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';

class OfferForm extends StatelessWidget {
  const OfferForm({
    super.key,
    required this.formKey,
    required this.priceController,
    required this.durationController,
    required this.descriptionController,
  });

  final GlobalKey<FormState> formKey;
  final TextEditingController priceController;
  final TextEditingController durationController;
  final TextEditingController descriptionController;

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AuthTextField(
            label: 'Teklif Tutarı (₺)',
            controller: priceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
            ],
            validator: Validators.compose([
              Validators.required,
              (value) {
                final price = double.tryParse(value ?? '');
                if (price == null || price <= 0) {
                  return 'Lütfen geçerli bir tutar giriniz.';
                }
                return null;
              },
            ]),
            prefixIcon: Icons.payments_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Tahmini Süre',
            controller: durationController,
            hintText: 'Örn: 2 saat, 1 gün',
            inputFormatters: [LengthLimitingTextInputFormatter(50)],
            prefixIcon: Icons.timer_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          AuthTextField(
            label: 'Açıklama',
            controller: descriptionController,
            maxLines: 5,
            inputFormatters: [LengthLimitingTextInputFormatter(500)],
            textCapitalization: TextCapitalization.sentences,
            prefixIcon: Icons.notes_rounded,
          ),
        ],
      ),
    );
  }
}
