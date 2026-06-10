import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/validators/validators.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../controllers/talep_olusturma_controller.dart';

class TalepDetaylar extends ConsumerStatefulWidget {
  const TalepDetaylar({super.key});

  @override
  ConsumerState<TalepDetaylar> createState() => _TalepDetaylarState();
}

class _TalepDetaylarState extends ConsumerState<TalepDetaylar> {
  final _titleCtrl = TextEditingController();
  final _descriptionCtrl = TextEditingController();
  final _isUrgent = ValueNotifier<bool>(false);

  @override
  void initState() {
    super.initState();
    final draft = ref.read(
      talepOlusturmaControllerProvider.select((s) => s.draft),
    );
    if (draft != null) {
      _titleCtrl.text = draft.title;
      _descriptionCtrl.text = draft.description ?? '';
      _isUrgent.value = draft.isUrgent;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _descriptionCtrl.dispose();
    _isUrgent.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionCard(
          icon: Icons.description_outlined,
          title: 'İş Detayları',
          children: [
            AuthTextField(
              label: 'Başlık',
              controller: _titleCtrl,
              hintText: 'Örn: Klima montajı yapılacak',
              textCapitalization: TextCapitalization.sentences,
              maxLines: 2,
              validator: Validators.compose([
                Validators.required,
                Validators.minLength(5, 'Başlık'),
                Validators.maxLength(100, 'Başlık'),
              ]),
              onChanged: (_) => _updateDraft(),
            ),
            const SizedBox(height: AppSpacing.md),
            AuthTextField(
              label: 'Açıklama',
              controller: _descriptionCtrl,
              hintText: 'Sorununuzu veya ihtiyacınızı detaylıca açıklayın...',
              textCapitalization: TextCapitalization.sentences,
              maxLines: 5,
              validator: Validators.maxLength(1000, 'Açıklama'),
              onChanged: (_) => _updateDraft(),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        _buildSectionCard(
          icon: Icons.priority_high_rounded,
          title: 'Acil Çağrı',
          children: [
            ValueListenableBuilder<bool>(
              valueListenable: _isUrgent,
              builder: (context, isUrgent, _) {
                return SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(
                    'Acil servise ihtiyacım var',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  subtitle: const Text(
                    'Acil talepler öne çıkarılır ve daha hızlı yanıt alırsınız.',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  value: isUrgent,
                  activeTrackColor: AppColors.error.withValues(alpha: 0.3),
                  activeThumbColor: AppColors.error,
                  onChanged: (value) {
                    _isUrgent.value = value;
                    _updateDraft();
                  },
                );
              },
            ),
          ],
        ),
      ],
    );
  }

  void _updateDraft() {
    ref.read(talepOlusturmaControllerProvider.notifier).updateDraft(
      (d) => d.copyWith(
        title: _titleCtrl.text,
        description:
            _descriptionCtrl.text.isEmpty ? null : _descriptionCtrl.text,
        isUrgent: _isUrgent.value,
        clearDescription: _descriptionCtrl.text.isEmpty,
      ),
    );
  }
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
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        ...children,
      ],
    ),
  );
}
