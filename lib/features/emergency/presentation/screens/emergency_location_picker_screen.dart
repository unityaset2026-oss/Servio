import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/localization/l10n_extensions.dart';
import '../../../../shared/domain/location_result.dart';
import '../../../../shared/widgets/location_picker_screen.dart';

typedef EmergencyLocationResult = LocationResult;

class EmergencyLocationPickerScreen extends ConsumerStatefulWidget {
  const EmergencyLocationPickerScreen({super.key});

  @override
  ConsumerState<EmergencyLocationPickerScreen> createState() =>
      _EmergencyLocationPickerScreenState();
}

class _EmergencyLocationPickerScreenState
    extends ConsumerState<EmergencyLocationPickerScreen> {
  @override
  Widget build(BuildContext context) {
    return LocationPickerScreen(title: context.l10n.selectYourLocation);
  }
}
