import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/emergency/domain/emergency_voice_analysis.dart';

void main() {
  group('EmergencyVoiceAnalysis', () {
    test('fromJson parses complete response', () {
      final json = <String, dynamic>{
        'transcript': 'Mutfakta su borusu patladi, en fazla 2500 lira',
        'title': 'Mutfakta su borusu patladi',
        'description': 'Mutfakta su baskini, acil tesisatci lazim',
        'category_id': 'cat-1',
        'category_name': 'Tesisat',
        'category_confidence': 0.93,
        'budget_min': null,
        'budget_max': 2500,
        'budget_confidence': 0.88,
        'needs_budget': false,
        'needs_category_confirmation': false,
        'warnings': <String>[],
      };

      final analysis = EmergencyVoiceAnalysis.fromJson(json);

      expect(analysis.transcript, 'Mutfakta su borusu patladi, en fazla 2500 lira');
      expect(analysis.title, 'Mutfakta su borusu patladi');
      expect(analysis.description, 'Mutfakta su baskini, acil tesisatci lazim');
      expect(analysis.categoryId, 'cat-1');
      expect(analysis.categoryName, 'Tesisat');
      expect(analysis.categoryConfidence, 0.93);
      expect(analysis.budgetMin, isNull);
      expect(analysis.budgetMax, 2500);
      expect(analysis.budgetConfidence, 0.88);
      expect(analysis.needsBudget, false);
      expect(analysis.needsCategoryConfirmation, false);
      expect(analysis.warnings, isEmpty);
    });

    test('fromJson parses low-confidence response', () {
      final json = <String, dynamic>{
        'transcript': 'Arabam yolda kaldi',
        'title': 'Arac yolda kaldi',
        'description': 'Acil yardim gerekiyor',
        'category_id': null,
        'category_name': null,
        'category_confidence': 0.41,
        'budget_min': null,
        'budget_max': null,
        'budget_confidence': 0,
        'needs_budget': true,
        'needs_category_confirmation': true,
        'warnings': ['Kategori net algilanamadi.', 'Butce bilgisi bulunamadi.'],
      };

      final analysis = EmergencyVoiceAnalysis.fromJson(json);

      expect(analysis.categoryId, isNull);
      expect(analysis.categoryName, isNull);
      expect(analysis.categoryConfidence, 0.41);
      expect(analysis.budgetMin, isNull);
      expect(analysis.budgetMax, isNull);
      expect(analysis.budgetConfidence, 0);
      expect(analysis.needsBudget, true);
      expect(analysis.needsCategoryConfirmation, true);
      expect(analysis.warnings.length, 2);
      expect(analysis.warnings, contains('Kategori net algilanamadi.'));
    });

    test('fromJson parses budget range', () {
      final json = <String, dynamic>{
        'transcript': '1500 ile 2500 arasi butce',
        'title': 'Test',
        'description': 'Test',
        'category_id': 'cat-1',
        'category_name': 'Tesisat',
        'category_confidence': 0.9,
        'budget_min': 1500,
        'budget_max': 2500,
        'budget_confidence': 0.85,
        'needs_budget': false,
        'needs_category_confirmation': false,
        'warnings': <String>[],
      };

      final analysis = EmergencyVoiceAnalysis.fromJson(json);

      expect(analysis.budgetMin, 1500);
      expect(analysis.budgetMax, 2500);
      expect(analysis.needsBudget, false);
    });

    test('defaults are correct', () {
      final json = <String, dynamic>{
        'transcript': 'test',
        'title': 'test',
        'description': 'test',
      };

      final analysis = EmergencyVoiceAnalysis.fromJson(json);

      expect(analysis.categoryConfidence, 0.0);
      expect(analysis.budgetConfidence, 0.0);
      expect(analysis.needsBudget, false);
      expect(analysis.needsCategoryConfirmation, false);
      expect(analysis.warnings, isEmpty);
    });
  });
}
