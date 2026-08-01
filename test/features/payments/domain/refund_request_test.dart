import 'package:flutter_test/flutter_test.dart';
import 'package:servio/features/payments/domain/refund_request.dart';
import 'package:servio/features/payments/domain/refund_status.dart';

void main() {
  group('RefundRequest', () {
    final fullJson = {
      'id': 'rf-1',
      'transaction_id': 'tx-1',
      'job_id': 'job-1',
      'requested_by': 'cust-1',
      'reason': 'Wrong service',
      'amount': 500.0,
      'status': 'approved',
      'admin_note': 'Approved by admin',
      'iyzico_refund_id': 'iyz-refund-1',
      'processed_at': '2026-06-12T12:00:00Z',
      'created_at': '2026-06-11T12:00:00Z',
    };

    test('fromJson parses full refund request', () {
      final rr = RefundRequest.fromJson(fullJson);

      expect(rr.id, 'rf-1');
      expect(rr.transactionId, 'tx-1');
      expect(rr.jobId, 'job-1');
      expect(rr.requestedBy, 'cust-1');
      expect(rr.reason, 'Wrong service');
      expect(rr.amount, 500.0);
      expect(rr.status, RefundStatus.approved);
      expect(rr.adminNote, 'Approved by admin');
      expect(rr.iyzicoRefundId, 'iyz-refund-1');
    });

    test('fromJson handles null optional fields', () {
      final minimalJson = {
        'id': 'rf-2',
        'transaction_id': 'tx-2',
        'job_id': 'job-2',
        'requested_by': 'cust-2',
        'reason': 'Reason',
        'amount': 100.0,
      };

      final rr = RefundRequest.fromJson(minimalJson);

      expect(rr.status, RefundStatus.pending);
      expect(rr.adminNote, isNull);
      expect(rr.iyzicoRefundId, isNull);
      expect(rr.processedAt, isNull);
    });

    test('fromJson maps snake_case keys', () {
      final rr = RefundRequest.fromJson(fullJson);

      expect(rr.transactionId, 'tx-1');
      expect(rr.jobId, 'job-1');
      expect(rr.requestedBy, 'cust-1');
      expect(rr.iyzicoRefundId, 'iyz-refund-1');
    });

    test('toJson uses status.value', () {
      final rr = RefundRequest(
        id: 'rf-1',
        transactionId: 'tx-1',
        jobId: 'job-1',
        requestedBy: 'cust-1',
        reason: 'Reason',
        amount: 500.0,
        status: RefundStatus.processed,
      );

      final json = rr.toJson();

      expect(json['status'], 'processed');
    });
  });
}
