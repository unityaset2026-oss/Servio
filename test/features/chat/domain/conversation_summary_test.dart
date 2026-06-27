import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/chat/domain/conversation_summary.dart';

void main() {
  group('ConversationSummary', () {
    final fullJson = {
      'id': 'conv-1',
      'job_id': 'job-1',
      'customer_id': 'cust-1',
      'provider_id': 'prov-1',
      'other_party_name': 'Ahmet Usta',
      'other_party_avatar_url': 'https://example.com/avatar.jpg',
      'last_message_text': 'Merhaba, müsait misiniz?',
      'last_message_at': '2026-06-10T12:00:00Z',
      'unread_count': 3,
      'created_at': '2026-06-09T12:00:00Z',
      'job_title': 'Kombi Tamiri',
      'job_status': 'offered',
      'job_city': 'İstanbul',
      'job_district': 'Kadıköy',
      'job_latitude': 41.0082,
      'job_longitude': 28.9784,
      'accepted_offer_id': 'offer-1',
      'latest_offer_id': 'offer-2',
      'latest_offer_status': 'pending',
      'latest_offer_price': 1500.0,
      'appointment_start_at': '2026-06-15T10:00:00Z',
      'appointment_status': 'scheduled',
      'payment_status': 'held',
    };

    test('fromJson parses full conversation summary with enriched fields', () {
      final summary = ConversationSummary.fromJson(fullJson);

      expect(summary.id, 'conv-1');
      expect(summary.jobId, 'job-1');
      expect(summary.customerId, 'cust-1');
      expect(summary.providerId, 'prov-1');
      expect(summary.otherPartyName, 'Ahmet Usta');
      expect(summary.otherPartyAvatarUrl, 'https://example.com/avatar.jpg');
      expect(summary.lastMessageText, 'Merhaba, müsait misiniz?');
      expect(summary.lastMessageAt, DateTime.utc(2026, 6, 10, 12));
      expect(summary.unreadCount, 3);
      expect(summary.createdAt, DateTime.utc(2026, 6, 9, 12));

      // Enriched fields
      expect(summary.jobTitle, 'Kombi Tamiri');
      expect(summary.jobStatus, 'offered');
      expect(summary.jobCity, 'İstanbul');
      expect(summary.jobDistrict, 'Kadıköy');
      expect(summary.jobLatitude, 41.0082);
      expect(summary.jobLongitude, 28.9784);
      expect(summary.acceptedOfferId, 'offer-1');
      expect(summary.latestOfferId, 'offer-2');
      expect(summary.latestOfferStatus, 'pending');
      expect(summary.latestOfferPrice, 1500.0);
      expect(summary.appointmentStartAt, DateTime.utc(2026, 6, 15, 10));
      expect(summary.appointmentStatus, 'scheduled');
      expect(summary.paymentStatus, 'held');
    });

    test('fromJson handles null enriched fields', () {
      final minimalJson = {
        'id': 'conv-2',
        'customer_id': 'cust-2',
        'provider_id': 'prov-2',
      };

      final summary = ConversationSummary.fromJson(minimalJson);

      expect(summary.jobId, isNull);
      expect(summary.jobTitle, isNull);
      expect(summary.jobStatus, isNull);
      expect(summary.jobCity, isNull);
      expect(summary.jobDistrict, isNull);
      expect(summary.jobLatitude, isNull);
      expect(summary.jobLongitude, isNull);
      expect(summary.acceptedOfferId, isNull);
      expect(summary.latestOfferId, isNull);
      expect(summary.latestOfferStatus, isNull);
      expect(summary.latestOfferPrice, isNull);
      expect(summary.appointmentStartAt, isNull);
      expect(summary.appointmentStatus, isNull);
      expect(summary.paymentStatus, isNull);
    });

    test('fromJson maps snake_case keys for enriched fields', () {
      final summary = ConversationSummary.fromJson(fullJson);

      expect(summary.jobTitle, 'Kombi Tamiri');
      expect(summary.jobStatus, 'offered');
      expect(summary.jobCity, 'İstanbul');
      expect(summary.jobDistrict, 'Kadıköy');
      expect(summary.acceptedOfferId, 'offer-1');
      expect(summary.latestOfferId, 'offer-2');
      expect(summary.latestOfferStatus, 'pending');
      expect(summary.latestOfferPrice, 1500.0);
      expect(summary.appointmentStatus, 'scheduled');
      expect(summary.paymentStatus, 'held');
    });

    test('toJson includes enriched fields', () {
      final summary = ConversationSummary(
        id: 'conv-3',
        customerId: 'cust-3',
        providerId: 'prov-3',
        jobTitle: 'Elektrik Arızası',
        jobStatus: 'pending',
        jobCity: 'Ankara',
        paymentStatus: 'pending',
      );

      final json = summary.toJson();

      expect(json['id'], 'conv-3');
      expect(json['job_title'], 'Elektrik Arızası');
      expect(json['job_status'], 'pending');
      expect(json['job_city'], 'Ankara');
      expect(json['payment_status'], 'pending');
    });
  });
}
