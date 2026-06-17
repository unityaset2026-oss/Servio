import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radius.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../auth/presentation/widgets/auth_text_field.dart';
import '../../../jobs/domain/job.dart';
import '../../../offers/domain/offer.dart';
import '../controllers/appointment_create_controller.dart';

class AppointmentCreateScreen extends ConsumerStatefulWidget {
  const AppointmentCreateScreen({
    super.key,
    required this.job,
    required this.offer,
  });

  final Job job;
  final Offer offer;

  @override
  ConsumerState<AppointmentCreateScreen> createState() =>
      _AppointmentCreateScreenState();
}

class _AppointmentCreateScreenState
    extends ConsumerState<AppointmentCreateScreen> {
  final _addressCtrl = TextEditingController();
  final _noteCtrl = TextEditingController();
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;

  @override
  void initState() {
    super.initState();
    _addressCtrl.text = widget.job.address ?? '';
    _selectedDate = widget.job.preferredDate;
  }

  @override
  void dispose() {
    _addressCtrl.dispose();
    _noteCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now.add(const Duration(days: 1)),
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
      helpText: 'Randevu Tarihi Seçin',
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? const TimeOfDay(hour: 10, minute: 0),
      helpText: 'Randevu Saati Seçin',
    );
    if (picked != null) {
      setState(() => _selectedTime = picked);
    }
  }

  Future<void> _submit() async {
    if (_selectedDate == null || _selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen tarih ve saat seçin.')),
      );
      return;
    }

    final scheduledAt = DateTime(
      _selectedDate!.year,
      _selectedDate!.month,
      _selectedDate!.day,
      _selectedTime!.hour,
      _selectedTime!.minute,
    );

    if (scheduledAt.isBefore(DateTime.now())) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Randevu zamanı gelecekte olmalıdır.')),
      );
      return;
    }

    final success = await ref
        .read(appointmentCreateControllerProvider.notifier)
        .createAppointmentForOffer(
          offerId: widget.offer.id,
          scheduledAt: scheduledAt,
          address: _addressCtrl.text.trim(),
          note: _noteCtrl.text.trim(),
        );

    if (success != null && mounted) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Randevu planlandı.')));
      context.pop(true);
    } else if (mounted) {
      final failure = ref.read(appointmentCreateControllerProvider).failure;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(failure?.message ?? 'Randevu planlanamadı.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appointmentCreateControllerProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Randevu Planla'),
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
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSection(
              title: 'Hizmet Veren',
              child: ListTile(
                contentPadding: EdgeInsets.zero,
                leading: CircleAvatar(
                  backgroundColor: AppColors.primary.withValues(alpha: 0.1),
                  child: const Icon(Icons.person, color: AppColors.primary),
                ),
                title: Text(
                  widget.job.title,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  'Teklif: ${NumberFormat.currency(locale: 'tr_TR', symbol: '₺').format(widget.offer.price)}',
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSection(
              title: 'Tarih ve Saat',
              child: Row(
                children: [
                  Expanded(
                    child: _buildPickerButton(
                      label: _selectedDate == null
                          ? 'Tarih Seç'
                          : DateFormat('d MMMM', 'tr').format(_selectedDate!),
                      icon: Icons.calendar_today_outlined,
                      onTap: _pickDate,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: _buildPickerButton(
                      label: _selectedTime == null
                          ? 'Saat Seç'
                          : _selectedTime!.format(context),
                      icon: Icons.access_time,
                      onTap: _pickTime,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSection(
              title: 'Adres',
              child: AuthTextField(
                label: 'Hizmet Adresi',
                controller: _addressCtrl,
                maxLines: 2,
                hintText: 'Hizmetin verileceği tam adresi girin',
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            _buildSection(
              title: 'Notlar (Opsiyonel)',
              child: AuthTextField(
                label: 'Hizmet Verene Not',
                controller: _noteCtrl,
                maxLines: 3,
                hintText:
                    'Eklemek istediğiniz özel bir not varsa buraya yazabilirsiniz',
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: ElevatedButton(
            onPressed: state.isSubmitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
            ),
            child: state.isSubmitting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Text(
                    'Randevuyu Kesinleştir',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        child,
      ],
    );
  }

  Widget _buildPickerButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        decoration: BoxDecoration(
          border: Border.all(color: AppColors.border),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            const SizedBox(width: AppSpacing.sm),
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }
}
