import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/utils/media_url_resolver.dart';

void main() {
  group('MediaUrlResolver', () {
    test('rewrites r2.dev URLs to Supabase media proxy URLs', () {
      final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
        'https://pub-example.r2.dev/job-images/user/job/image.png',
        supabaseUrl: 'https://project.supabase.co',
      );

      expect(
        resolved,
        'https://project.supabase.co/functions/v1/r2-public-object/job-images/user/job/image.png',
      );
    });

    test('keeps custom media domain URLs unchanged', () {
      final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
        'https://media.servio.example.com/job-images/user/job/image.png',
        supabaseUrl: 'https://project.supabase.co',
      );

      expect(
        resolved,
        'https://media.servio.example.com/job-images/user/job/image.png',
      );
    });
  });
}
