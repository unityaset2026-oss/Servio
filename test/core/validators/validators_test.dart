import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/validators/validators.dart';

void main() {
  // ---------------------------------------------------------------------------
  // required
  // ---------------------------------------------------------------------------
  group('required', () {
    test('null döndürür → hata', () {
      expect(Validators.required(null), isNotNull);
    });
    test('boş string döndürür → hata', () {
      expect(Validators.required(''), isNotNull);
    });
    test('sadece boşluk döndürür → hata', () {
      expect(Validators.required('   '), isNotNull);
    });
    test('geçerli değer → null', () {
      expect(Validators.required('test'), isNull);
    });
    test('label parametresi hata mesajında görünür', () {
      final error = Validators.required(null, 'Ad');
      expect(error, contains('Ad'));
    });
  });

  // ---------------------------------------------------------------------------
  // phone
  // ---------------------------------------------------------------------------
  group('phone', () {
    test('null → null (boş geçilebilir)', () {
      expect(Validators.phone(null), isNull);
    });
    test('boş → null', () {
      expect(Validators.phone(''), isNull);
    });
    test('geçerli: 5321234567', () {
      expect(Validators.phone('5321234567'), isNull);
    });
    test('geçerli: 532 123 45 67', () {
      expect(Validators.phone('532 123 45 67'), isNull);
    });
    test('geçerli: 05321234567 normalize edilir', () {
      expect(Validators.phone('05321234567'), isNull);
    });
    test('geçersiz: 532123456 (9 hane)', () {
      expect(Validators.phone('532123456'), isNotNull);
    });
    test('geçersiz: 53212345678 (11 hane)', () {
      expect(Validators.phone('53212345678'), isNotNull);
    });
    test('geçersiz: harf içeriyor', () {
      expect(Validators.phone('532abc4567'), isNotNull);
    });
    test('geçersiz: 5 ile başlamıyor', () {
      expect(Validators.phone('2321234567'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // email
  // ---------------------------------------------------------------------------
  group('email', () {
    test('null → null', () {
      expect(Validators.email(null), isNull);
    });
    test('boş → null', () {
      expect(Validators.email(''), isNull);
    });
    test('geçerli: test@example.com', () {
      expect(Validators.email('test@example.com'), isNull);
    });
    test('geçerli: test.user@example.co.uk', () {
      expect(Validators.email('test.user@example.co.uk'), isNull);
    });
    test('geçersiz: @ işareti yok', () {
      expect(Validators.email('testexample.com'), isNotNull);
    });
    test('geçersiz: domain yok', () {
      expect(Validators.email('test@'), isNotNull);
    });
  });

  group('password', () {
    test('boş → hata', () {
      expect(Validators.password(''), isNotNull);
    });
    test('8 karakterden kısa → hata', () {
      expect(Validators.password('abc123'), isNotNull);
    });
    test('harf yok → hata', () {
      expect(Validators.password('12345678'), isNotNull);
    });
    test('rakam yok → hata', () {
      expect(Validators.password('abcdefgh'), isNotNull);
    });
    test('geçerli şifre → null', () {
      expect(Validators.password('abc12345'), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // tckn
  // ---------------------------------------------------------------------------
  group('tckn', () {
    test('null → null', () {
      expect(Validators.tckn(null), isNull);
    });
    test('boş → null', () {
      expect(Validators.tckn(''), isNull);
    });
    test('geçerli TCKN', () {
      // Atatürk'ün TCKN'si
      expect(Validators.tckn('10000000146'), isNull);
    });
    test('geçersiz: 10 hane', () {
      expect(Validators.tckn('1000000014'), isNotNull);
    });
    test('geçersiz: 0 ile başlıyor', () {
      expect(Validators.tckn('00000000146'), isNotNull);
    });
    test('geçersiz: checksum yanlış', () {
      expect(Validators.tckn('10000000147'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // iban
  // ---------------------------------------------------------------------------
  group('iban', () {
    test('null → null', () {
      expect(Validators.iban(null), isNull);
    });
    test('boş → null', () {
      expect(Validators.iban(''), isNull);
    });
    test('geçerli: TR ile başlayan 26 hane', () {
      expect(Validators.iban('TR330006100519786457841326'), isNull);
    });
    test('geçersiz: TR yok', () {
      expect(Validators.iban('330006100519786457841326'), isNotNull);
    });
    test('geçersiz: 25 hane', () {
      expect(Validators.iban('TR33000610051978645784132'), isNotNull);
    });
    test('geçersiz: checksum hatalı', () {
      expect(Validators.iban('TR330006100519786457841327'), isNotNull);
    });
    test('geçersiz: format doğru ama checksum hatalı', () {
      expect(Validators.iban('TR000000000000000000000000'), isNotNull);
    });
    test('küçük harfi büyütür', () {
      expect(Validators.iban('tr330006100519786457841326'), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // taxNumber
  // ---------------------------------------------------------------------------
  group('taxNumber', () {
    test('null → null', () {
      expect(Validators.taxNumber(null), isNull);
    });
    test('boş → null', () {
      expect(Validators.taxNumber(''), isNull);
    });
    test('geçerli vergi numarası', () {
      expect(Validators.taxNumber('4540536920'), isNull);
    });
    test('geçersiz: 9 hane', () {
      expect(Validators.taxNumber('123456789'), isNotNull);
    });
    test('geçersiz: harf içeriyor', () {
      expect(Validators.taxNumber('123456789A'), isNotNull);
    });
    test('geçersiz: checksum yanlış', () {
      expect(Validators.taxNumber('4540536921'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // Sayısal validasyonlar
  // ---------------------------------------------------------------------------
  group('positiveNumber', () {
    test('null → null', () {
      expect(Validators.positiveNumber(null), isNull);
    });
    test('pozitif → null', () {
      expect(Validators.positiveNumber('150'), isNull);
    });
    test('ondalık pozitif → null', () {
      expect(Validators.positiveNumber('99.99'), isNull);
    });
    test('0 → hata', () {
      expect(Validators.positiveNumber('0'), isNotNull);
    });
    test('negatif → hata', () {
      expect(Validators.positiveNumber('-50'), isNotNull);
    });
    test('sayı değil → hata', () {
      expect(Validators.positiveNumber('abc'), isNotNull);
    });
  });

  group('minValue', () {
    test('eşit → null', () {
      expect(Validators.minValue(100)('100'), isNull);
    });
    test('büyük → null', () {
      expect(Validators.minValue(100)('150'), isNull);
    });
    test('küçük → hata', () {
      expect(Validators.minValue(100)('50'), isNotNull);
    });
  });

  group('maxValue', () {
    test('eşit → null', () {
      expect(Validators.maxValue(5000)('5000'), isNull);
    });
    test('küçük → null', () {
      expect(Validators.maxValue(5000)('3000'), isNull);
    });
    test('büyük → hata', () {
      expect(Validators.maxValue(5000)('6000'), isNotNull);
    });
  });

  group('integer', () {
    test('null → null', () {
      expect(Validators.integer(null), isNull);
    });
    test('boş → null', () {
      expect(Validators.integer(''), isNull);
    });
    test('tam sayı → null', () {
      expect(Validators.integer('5'), isNull);
    });
    test('negatif tam sayı → null', () {
      expect(Validators.integer('-3'), isNull);
    });
    test('ondalık → hata', () {
      expect(Validators.integer('5.5'), isNotNull);
    });
    test('sayı değil → hata', () {
      expect(Validators.integer('abc'), isNotNull);
    });
  });

  group('rating', () {
    test('1-5 arası geçerli', () {
      expect(Validators.rating('1'), isNull);
      expect(Validators.rating('3'), isNull);
      expect(Validators.rating('5'), isNull);
    });
    test('0 → hata', () {
      expect(Validators.rating('0'), isNotNull);
    });
    test('6 → hata', () {
      expect(Validators.rating('6'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // Metin validasyonları
  // ---------------------------------------------------------------------------
  group('minLength', () {
    test('yeterli uzunluk → null', () {
      expect(Validators.minLength(3)('abc'), isNull);
    });
    test('yetersiz → hata', () {
      expect(Validators.minLength(3)('ab'), isNotNull);
    });
    test('boş → null (required ile birlikte kullanılır)', () {
      expect(Validators.minLength(3)(''), isNull);
    });
  });

  group('maxLength', () {
    test('limit içinde → null', () {
      expect(Validators.maxLength(5)('abc'), isNull);
    });
    test('aşırı → hata', () {
      expect(Validators.maxLength(5)('abcdef'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // futureDate
  // ---------------------------------------------------------------------------
  group('futureDate', () {
    test('yarın → null', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(Validators.futureDate(tomorrow), isNull);
    });
    test('dün → hata', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(Validators.futureDate(yesterday), isNotNull);
    });
    test('bugün → hata', () {
      expect(Validators.futureDate(DateTime.now()), isNotNull);
    });
    test('null → null', () {
      expect(Validators.futureDate(null), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // budgetRange
  // ---------------------------------------------------------------------------
  group('budgetRange', () {
    test('min < max → null', () {
      expect(Validators.budgetRange('100', '500'), isNull);
    });
    test('min = max → null', () {
      expect(Validators.budgetRange('100', '100'), isNull);
    });
    test('min > max → hata', () {
      expect(Validators.budgetRange('500', '100'), isNotNull);
    });
    test('biri boş → null', () {
      expect(Validators.budgetRange('100', ''), isNull);
      expect(Validators.budgetRange('', '500'), isNull);
    });
    test('ikisi de boş → null', () {
      expect(Validators.budgetRange('', ''), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // compose
  // ---------------------------------------------------------------------------
  group('compose', () {
    test('tüm validasyonlar geçer → null', () {
      final validator = Validators.compose([
        Validators.required,
        Validators.minLength(3),
      ]);
      expect(validator('abc'), isNull);
    });

    test('ilk hata döndürülür', () {
      final validator = Validators.compose([
        Validators.required,
        Validators.minLength(3),
      ]);
      expect(validator(null), isNotNull);
    });

    test('ikinci validasyondan hata', () {
      final validator = Validators.compose([
        Validators.required,
        Validators.minLength(5),
      ]);
      expect(validator('abc'), isNotNull);
    });
  });
}
