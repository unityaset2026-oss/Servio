import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/jobs/presentation/widgets/job_image_gallery.dart';

void main() {
  group('JobImageGallery', () {
    testWidgets('renders images from url list', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobImageGallery(
              imageUrls: [
                'https://example.com/img1.jpg',
                'https://example.com/img2.jpg',
              ],
            ),
          ),
        ),
      );

      expect(find.byType(JobImageGallery), findsOneWidget);
    });

    testWidgets('renders empty list silently', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(body: JobImageGallery(imageUrls: [])),
        ),
      );

      expect(find.byType(JobImageGallery), findsOneWidget);
    });

    testWidgets('renders single image', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: JobImageGallery(
              imageUrls: ['https://example.com/single.jpg'],
            ),
          ),
        ),
      );

      expect(find.byType(JobImageGallery), findsOneWidget);
    });
  });
}
