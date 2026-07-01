import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/data/page_request.dart';

void main() {
  group('PageRequest', () {
    test('default pageSize is 20', () {
      expect(PageRequest.defaultPageSize, 20);
    });

    test('maxPageSize is 100', () {
      expect(PageRequest.maxPageSize, 100);
    });

    test('creates with default values', () {
      const request = PageRequest();
      expect(request.page, 0);
      expect(request.pageSize, PageRequest.defaultPageSize);
    });

    test('creates with custom values', () {
      const request = PageRequest(page: 2, pageSize: 10);
      expect(request.page, 2);
      expect(request.pageSize, 10);
    });

    test('from and to are calculated correctly for page 0', () {
      const request = PageRequest(page: 0, pageSize: 20);
      expect(request.from, 0);
      expect(request.to, 19);
    });

    test('from and to are calculated correctly for page 1', () {
      const request = PageRequest(page: 1, pageSize: 20);
      expect(request.from, 20);
      expect(request.to, 39);
    });

    test('from and to are calculated correctly for page 3', () {
      const request = PageRequest(page: 3, pageSize: 10);
      expect(request.from, 30);
      expect(request.to, 39);
    });

    test('effectivePageSize clamps to maxPageSize', () {
      const request = PageRequest(page: 0, pageSize: 200);
      expect(request.effectivePageSize, PageRequest.maxPageSize);
    });

    test('effectivePageSize uses pageSize when under max', () {
      const request = PageRequest(page: 0, pageSize: 50);
      expect(request.effectivePageSize, 50);
    });

    test('from and to use effectivePageSize when pageSize exceeds max', () {
      const request = PageRequest(page: 1, pageSize: 200);
      expect(request.from, 100);
      expect(request.to, 199);
    });

    test('assert fails for negative page', () {
      expect(() => PageRequest(page: -1), throwsA(isA<AssertionError>()));
    });

    test('assert fails for zero pageSize', () {
      expect(() => PageRequest(pageSize: 0), throwsA(isA<AssertionError>()));
    });

    test('assert fails for negative pageSize', () {
      expect(() => PageRequest(pageSize: -5), throwsA(isA<AssertionError>()));
    });
  });
}
