import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/media/domain/media_entity_type.dart';

void main() {
  group('MediaEntityType', () {
    test('has 7 entity types', () {
      expect(MediaEntityType.values.length, 7);
      expect(MediaEntityType.values, [
        MediaEntityType.avatar,
        MediaEntityType.job,
        MediaEntityType.portfolio,
        MediaEntityType.chat,
        MediaEntityType.review,
        MediaEntityType.providerDocument,
        MediaEntityType.campaign,
      ]);
    });

    test('name returns correct string values', () {
      expect(MediaEntityType.avatar.name, 'avatar');
      expect(MediaEntityType.job.name, 'job');
      expect(MediaEntityType.portfolio.name, 'portfolio');
      expect(MediaEntityType.providerDocument.name, 'providerDocument');
    });
  });
}
