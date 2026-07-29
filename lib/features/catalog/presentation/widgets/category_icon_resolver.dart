import 'package:flutter/material.dart';

import '../../domain/category.dart';

IconData categoryIconFor(Category category) {
  final icon = _normalize(category.icon);
  if (icon != null) {
    final iconMatch = _iconByKey[icon];
    if (iconMatch != null) return iconMatch;
  }

  final slug = _normalize(category.slug);
  if (slug != null) {
    final slugMatch = _iconByKey[slug];
    if (slugMatch != null) return slugMatch;
  }

  final text = _normalize('${category.slug} ${category.name}') ?? '';
  if (_containsAny(text, const ['arac_yardim', 'oto_yardim', 'yol_yardim'])) {
    return Icons.car_crash_rounded;
  }
  if (_containsAny(text, const ['arac_muayene', 'oto_muayene', 'muayene'])) {
    return Icons.fact_check_rounded;
  }
  if (_containsAny(text, const ['arac_servis', 'oto_servis', 'oto_tamir'])) {
    return Icons.car_repair_rounded;
  }
  if (_containsAny(text, const ['arac', 'oto', 'otomobil', 'vehicle'])) {
    return Icons.directions_car_rounded;
  }
  if (text.contains('elektr')) return Icons.electrical_services_rounded;
  if (text.contains('tesisat') || text.contains('plumb')) {
    return Icons.plumbing_rounded;
  }
  if (text.contains('klima')) return Icons.ac_unit_rounded;
  if (text.contains('kombi') || text.contains('isitma')) {
    return Icons.local_fire_department_rounded;
  }
  if (text.contains('boya') || text.contains('paint')) {
    return Icons.format_paint_rounded;
  }
  if (text.contains('mobilya') || text.contains('montaj')) {
    return Icons.carpenter_rounded;
  }
  if (text.contains('cilingir') || text.contains('kilit')) {
    return Icons.key_rounded;
  }
  if (text.contains('cam') || text.contains('window')) {
    return Icons.window_rounded;
  }
  if (text.contains('tadilat') || text.contains('construction')) {
    return Icons.construction_rounded;
  }
  if (text.contains('bahce') || text.contains('yard')) {
    return Icons.yard_rounded;
  }
  if (text.contains('temiz') || text.contains('clean')) {
    return Icons.cleaning_services_rounded;
  }
  if (text.contains('nakliye') || text.contains('tasima')) {
    return Icons.local_shipping_rounded;
  }
  if (text.contains('elektronik') || text.contains('devices')) {
    return Icons.devices_other_rounded;
  }
  if (text.contains('beyaz') || text.contains('esya')) {
    return Icons.kitchen_rounded;
  }
  if (text.contains('bilgisayar') || text.contains('it')) {
    return Icons.computer_rounded;
  }

  return Icons.home_repair_service_rounded;
}

const _iconByKey = <String, IconData>{
  'bolt': Icons.electrical_services_rounded,
  'electric': Icons.electrical_services_rounded,
  'electrical_services': Icons.electrical_services_rounded,
  'elektrik': Icons.electrical_services_rounded,
  'water_drop': Icons.plumbing_rounded,
  'plumbing': Icons.plumbing_rounded,
  'su_tesisati': Icons.plumbing_rounded,
  'su-tesisati': Icons.plumbing_rounded,
  'tesisat': Icons.plumbing_rounded,
  'ac_unit': Icons.ac_unit_rounded,
  'klima': Icons.ac_unit_rounded,
  'fireplace': Icons.local_fire_department_rounded,
  'kombi': Icons.local_fire_department_rounded,
  'kombi_isitma': Icons.local_fire_department_rounded,
  'kombi-isitma': Icons.local_fire_department_rounded,
  'format_paint': Icons.format_paint_rounded,
  'boya': Icons.format_paint_rounded,
  'boyaci': Icons.format_paint_rounded,
  'carpenter': Icons.carpenter_rounded,
  'mobilya': Icons.carpenter_rounded,
  'mobilya_montaj': Icons.carpenter_rounded,
  'mobilya-montaj': Icons.carpenter_rounded,
  'key': Icons.key_rounded,
  'cilingir': Icons.key_rounded,
  'locksmith': Icons.key_rounded,
  'window': Icons.window_rounded,
  'camci': Icons.window_rounded,
  'construction': Icons.construction_rounded,
  'tadilat': Icons.construction_rounded,
  'yard': Icons.yard_rounded,
  'bahce': Icons.yard_rounded,
  'cleaning_services': Icons.cleaning_services_rounded,
  'temizlik': Icons.cleaning_services_rounded,
  'local_shipping': Icons.local_shipping_rounded,
  'nakliye': Icons.local_shipping_rounded,
  'nakliyat': Icons.local_shipping_rounded,
  'devices': Icons.devices_other_rounded,
  'elektronik_tamiri': Icons.devices_other_rounded,
  'elektronik-tamiri': Icons.devices_other_rounded,
  'kitchen': Icons.kitchen_rounded,
  'beyaz_esya': Icons.kitchen_rounded,
  'beyaz-esya': Icons.kitchen_rounded,
  'computer': Icons.computer_rounded,
  'bilgisayar': Icons.computer_rounded,
  'bilgisayar_it': Icons.computer_rounded,
  'bilgisayar-it': Icons.computer_rounded,
  'arac': Icons.directions_car_rounded,
  'araç': Icons.directions_car_rounded,
  'oto': Icons.directions_car_rounded,
  'otomobil': Icons.directions_car_rounded,
  'vehicle': Icons.directions_car_rounded,
  'arac_yardim': Icons.car_crash_rounded,
  'arac-yardim': Icons.car_crash_rounded,
  'araç_yardım': Icons.car_crash_rounded,
  'araç-yardım': Icons.car_crash_rounded,
  'oto_yardim': Icons.car_crash_rounded,
  'oto-yardim': Icons.car_crash_rounded,
  'yol_yardim': Icons.car_crash_rounded,
  'yol-yardim': Icons.car_crash_rounded,
  'arac_servis': Icons.car_repair_rounded,
  'arac-servis': Icons.car_repair_rounded,
  'araç_servis': Icons.car_repair_rounded,
  'araç-servis': Icons.car_repair_rounded,
  'oto_servis': Icons.car_repair_rounded,
  'oto-servis': Icons.car_repair_rounded,
  'car_repair': Icons.car_repair_rounded,
  'car-repair': Icons.car_repair_rounded,
  'arac_muayene': Icons.fact_check_rounded,
  'arac-muayene': Icons.fact_check_rounded,
  'araç_muayene': Icons.fact_check_rounded,
  'araç-muayene': Icons.fact_check_rounded,
  'oto_muayene': Icons.fact_check_rounded,
  'oto-muayene': Icons.fact_check_rounded,
  'muayene': Icons.fact_check_rounded,
};

bool _containsAny(String text, List<String> needles) {
  for (final needle in needles) {
    if (text.contains(needle)) return true;
  }
  return false;
}

String? _normalize(String? value) {
  final text = value?.trim().toLowerCase();
  if (text == null || text.isEmpty) return null;

  return text
      .replaceAll('\u0131', 'i')
      .replaceAll('\u0130', 'i')
      .replaceAll('\u011f', 'g')
      .replaceAll('\u011e', 'g')
      .replaceAll('\u00fc', 'u')
      .replaceAll('\u00dc', 'u')
      .replaceAll('\u015f', 's')
      .replaceAll('\u015e', 's')
      .replaceAll('\u00f6', 'o')
      .replaceAll('\u00d6', 'o')
      .replaceAll('\u00e7', 'c')
      .replaceAll('\u00c7', 'c')
      .replaceAll(RegExp(r'\s+'), '_');
}
