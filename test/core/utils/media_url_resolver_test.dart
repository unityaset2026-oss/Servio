import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/utils/media_url_resolver.dart';

void main() {
  group('MediaUrlResolver', () {
    group('resolveWithSupabaseUrl', () {
      test('rewrites r2.dev URLs to Supabase media proxy', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://pub-example.r2.dev/job-images/user/job/image.png',
          supabaseUrl: 'https://project.supabase.co',
        );
        expect(
          resolved,
          'https://project.supabase.co/functions/v1/r2-public-object/job-images/user/job/image.png',
        );
      });

      test('keeps custom domain URLs unchanged', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://media.servio.example.com/job-images/image.png',
          supabaseUrl: 'https://project.supabase.co',
        );
        expect(
          resolved,
          'https://media.servio.example.com/job-images/image.png',
        );
      });

      test('returns original URL for invalid URLs', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'not-a-valid-url',
          supabaseUrl: 'https://project.supabase.co',
        );
        expect(resolved, 'not-a-valid-url');
      });

      test('builds relative proxy URL when supabaseUrl is empty', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://pub-example.r2.dev/image.png',
          supabaseUrl: '',
        );
        expect(resolved, '/functions/v1/r2-public-object/image.png');
      });

      test('appends variant params for r2.dev with thumbnail variant', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://pub-example.r2.dev/image.png',
          supabaseUrl: 'https://project.supabase.co',
          variant: MediaImageVariant.thumbnail,
        );
        expect(resolved, contains('w=150'));
        expect(resolved, contains('h=150'));
        expect(resolved, contains('fit=cover'));
        expect(resolved, contains('format=auto'));
      });

      test('appends variant params for r2.dev with card variant', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://pub-example.r2.dev/image.png',
          supabaseUrl: 'https://project.supabase.co',
          variant: MediaImageVariant.card,
        );
        expect(resolved, contains('w=400'));
        expect(resolved, contains('h=400'));
      });

      test('appends variant params for r2.dev with medium variant', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://pub-example.r2.dev/image.png',
          supabaseUrl: 'https://project.supabase.co',
          variant: MediaImageVariant.medium,
        );
        expect(resolved, contains('w=800'));
        expect(resolved, contains('h=800'));
      });

      test('does not append variant params for full (original) variant', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://pub-example.r2.dev/image.png',
          supabaseUrl: 'https://project.supabase.co',
          variant: MediaImageVariant.full,
        );
        expect(resolved, isNot(contains('w=')));
      });

      test('applies CDN transform for custom domain with variant', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://media.servio.example.com/images/photo.jpg',
          supabaseUrl: 'https://project.supabase.co',
          variant: MediaImageVariant.card,
        );
        expect(resolved, contains('/cdn-cgi/image/'));
        expect(resolved, contains('width=400,height=400'));
        expect(resolved, contains('/images/photo.jpg'));
      });

      test('custom domain CDN URL preserves query params', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://media.servio.example.com/images/photo.jpg?v=123',
          supabaseUrl: 'https://project.supabase.co',
          variant: MediaImageVariant.thumbnail,
        );
        expect(resolved, contains('/cdn-cgi/image/'));
        expect(resolved, contains('v=123'));
      });

      test('variant separators work with existing query params', () {
        final resolved = MediaUrlResolver.resolveWithSupabaseUrl(
          'https://media.custom.com/images/photo.jpg?token=abc',
          supabaseUrl: 'https://project.supabase.co',
          variant: MediaImageVariant.thumbnail,
        );
        expect(resolved, contains('/cdn-cgi/image/'));
        expect(resolved, contains('token=abc'));
      });
    });

    group('MediaImageVariant', () {
      test('thumbnail has width and height 150', () {
        expect(MediaImageVariant.thumbnail.width, 150);
        expect(MediaImageVariant.thumbnail.height, 150);
      });

      test('card has width and height 400', () {
        expect(MediaImageVariant.card.width, 400);
        expect(MediaImageVariant.card.height, 400);
      });

      test('medium has width and height 800', () {
        expect(MediaImageVariant.medium.width, 800);
        expect(MediaImageVariant.medium.height, 800);
      });

      test('full is original (width and height 0)', () {
        expect(MediaImageVariant.full.width, 0);
        expect(MediaImageVariant.full.height, 0);
        expect(MediaImageVariant.full.isOriginal, true);
      });

      test('non-original variants return false for isOriginal', () {
        expect(MediaImageVariant.thumbnail.isOriginal, false);
        expect(MediaImageVariant.card.isOriginal, false);
        expect(MediaImageVariant.medium.isOriginal, false);
      });
    });

    group('resolveAll', () {
      test('resolves all URLs in a list', () {
        final urls = [
          'https://media.custom.com/a.jpg',
          'https://media.custom.com/b.jpg',
        ];
        final resolved = MediaUrlResolver.resolveAll(
          urls,
          variant: MediaImageVariant.card,
        );
        expect(resolved.length, 2);
        expect(resolved[0], contains('/cdn-cgi/image/'));
        expect(resolved[1], contains('/cdn-cgi/image/'));
      });
    });
  });
}
