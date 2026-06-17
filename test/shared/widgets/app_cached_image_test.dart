import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:servio/shared/widgets/app_cached_image.dart';
import 'package:servio/core/utils/media_url_resolver.dart';

void main() {
  group('AppCachedImage', () {
    testWidgets('renders default error widget when imageUrl is null', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppCachedImage(imageUrl: null),
        ),
      );

      expect(find.byIcon(Icons.broken_image_outlined), findsOneWidget);
    });

    testWidgets('renders custom errorWidget when imageUrl is null', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppCachedImage(
            imageUrl: null,
            errorWidget: (context, url, error) => const Text('Custom Error'),
          ),
        ),
      );

      expect(find.text('Custom Error'), findsOneWidget);
    });

    testWidgets('renders custom placeholder when imageUrl is null and no errorWidget', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: AppCachedImage(
            imageUrl: null,
            placeholder: (context, url) => const Text('Custom Placeholder'),
          ),
        ),
      );

      expect(find.text('Custom Placeholder'), findsOneWidget);
    });

    testWidgets('renders CachedNetworkImage with resolved R2 URL', (tester) async {
      const rawUrl = 'https://my-bucket.r2.dev/test.png';
      final expectedUrl = MediaUrlResolver.resolve(rawUrl);

      await tester.pumpWidget(
        const MaterialApp(
          home: AppCachedImage(imageUrl: rawUrl),
        ),
      );

      final cachedImage = tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
      expect(cachedImage.imageUrl, equals(expectedUrl));
    });

    testWidgets('applies borderRadius when provided', (tester) async {
      final borderRadius = BorderRadius.circular(10);
      
      await tester.pumpWidget(
        MaterialApp(
          home: AppCachedImage(
            imageUrl: 'https://example.com/image.png',
            borderRadius: borderRadius,
          ),
        ),
      );

      final clipRRect = tester.widget<ClipRRect>(find.byType(ClipRRect));
      expect(clipRRect.borderRadius, equals(borderRadius));
    });

    testWidgets('shows loading indicator as default placeholder', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppCachedImage(imageUrl: 'https://example.com/image.png'),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
    });

    testWidgets('disables placeholder when usePlaceholder is false', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: AppCachedImage(
            imageUrl: 'https://example.com/image.png',
            usePlaceholder: false,
          ),
        ),
      );

      final cachedImage = tester.widget<CachedNetworkImage>(find.byType(CachedNetworkImage));
      expect(cachedImage.placeholder, isNull);
    });
  });
}
