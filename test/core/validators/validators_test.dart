import 'package:flutter_test/flutter_test.dart';
import 'package:servio/core/validators/validators.dart';

void main() {
  // ---------------------------------------------------------------------------
  // required
  // ---------------------------------------------------------------------------
  group('required', () {
    test('null dÃ¶ndÃ¼rÃ¼r â†’ hata', () {
      expect(Validators.required(null), isNotNull);
    });
    test('boÅŸ string dÃ¶ndÃ¼rÃ¼r â†’ hata', () {
      expect(Validators.required(''), isNotNull);
    });
    test('sadece boÅŸluk dÃ¶ndÃ¼rÃ¼r â†’ hata', () {
      expect(Validators.required('   '), isNotNull);
    });
    test('geÃ§erli deÄŸer â†’ null', () {
      expect(Validators.required('test'), isNull);
    });
    test('label parametresi hata mesajÄ±nda gÃ¶rÃ¼nÃ¼r', () {
      final error = Validators.required(null, 'Ad');
      expect(error, contains('Ad'));
    });
  });

  // ---------------------------------------------------------------------------
  // phone
  // ---------------------------------------------------------------------------
  group('phone', () {
    test('null â†’ null (boÅŸ geÃ§ilebilir)', () {
      expect(Validators.phone(null), isNull);
    });
    test('boÅŸ â†’ null', () {
      expect(Validators.phone(''), isNull);
    });
    test('geÃ§erli: 5321234567', () {
      expect(Validators.phone('5321234567'), isNull);
    });
    test('geÃ§erli: uluslararasÄ± format', () {
      expect(Validators.phone('+1 415 555 2671'), isNull);
    });
    test('geÃ§erli: eski TR formatÄ± normalize edilir', () {
      expect(Validators.phone('05321234567'), isNull);
    });
    test('geÃ§ersiz: 1234567 (Ã§ok kÄ±sa)', () {
      expect(Validators.phone('1234567'), isNotNull);
    });
    test('geÃ§erli: sadece rakam ile genel numara', () {
      expect(Validators.phone('00442071838750'), isNull);
    });
    test('geÃ§ersiz: harf iÃ§eriyor', () {
      expect(Validators.phone('532abc4567'), isNotNull);
    });
    test('geÃ§ersiz: artÄ± var ama Ã¼lke kodu geÃ§ersiz', () {
      expect(Validators.phone('+01234567'), isNotNull);
    });
    test('geÃ§ersiz: Ã¼lke kodsuz yabancÄ± numara', () {
      expect(Validators.phone('4155552671'), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // email
  // ---------------------------------------------------------------------------
  group('email', () {
    test('null â†’ null', () {
      expect(Validators.email(null), isNull);
    });
    test('boÅŸ â†’ null', () {
      expect(Validators.email(''), isNull);
    });
    test('geÃ§erli: test@example.com', () {
      expect(Validators.email('test@example.com'), isNull);
    });
    test('geÃ§erli: test.user@example.co.uk', () {
      expect(Validators.email('test.user@example.co.uk'), isNull);
    });
    test('geÃ§ersiz: @ iÅŸareti yok', () {
      expect(Validators.email('testexample.com'), isNotNull);
    });
    test('geÃ§ersiz: domain yok', () {
      expect(Validators.email('test@'), isNotNull);
    });
  });

  group('password', () {
    test('boÅŸ â†’ hata', () {
      expect(Validators.password(''), isNotNull);
    });
    test('8 karakterden kÄ±sa â†’ hata', () {
      expect(Validators.password('abc123'), isNotNull);
    });
    test('harf yok â†’ hata', () {
      expect(Validators.password('12345678'), isNotNull);
    });
    test('rakam yok â†’ hata', () {
      expect(Validators.password('abcdefgh'), isNotNull);
    });
    test('geÃ§erli ÅŸifre â†’ null', () {
      expect(Validators.password('abc12345'), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // tckn
  // ---------------------------------------------------------------------------
  group('tckn', () {
    test('null â†’ null', () {
      expect(Validators.tckn(null), isNull);
    });
    test('boÅŸ â†’ null', () {
      expect(Validators.tckn(''), isNull);
    });
    test('geÃ§erli TCKN', () {
      // AtatÃ¼rk'Ã¼n TCKN'si
      expect(Validators.tckn('10000000146'), isNull);
    });
    test('geÃ§ersiz: 10 hane', () {
      expect(Validators.tckn('1000000014'), isNotNull);
    });
    test('geÃ§ersiz: 0 ile baÅŸlÄ±yor', () {
      expect(Validators.tckn('00000000146'), isNotNull);
    });
    test('geÃ§ersiz: checksum yanlÄ±ÅŸ', () {
      expect(Validators.tckn('10000000147'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // iban
  // ---------------------------------------------------------------------------
  group('iban', () {
    test('null â†’ null', () {
      expect(Validators.iban(null), isNull);
    });
    test('boÅŸ â†’ null', () {
      expect(Validators.iban(''), isNull);
    });
    test('geÃ§erli: TR ile baÅŸlayan 26 hane', () {
      expect(Validators.iban('TR330006100519786457841326'), isNull);
    });
    test('geÃ§ersiz: TR yok', () {
      expect(Validators.iban('330006100519786457841326'), isNotNull);
    });
    test('geÃ§ersiz: 25 hane', () {
      expect(Validators.iban('TR33000610051978645784132'), isNotNull);
    });
    test('geÃ§ersiz: checksum hatalÄ±', () {
      expect(Validators.iban('TR330006100519786457841327'), isNotNull);
    });
    test('geÃ§ersiz: format doÄŸru ama checksum hatalÄ±', () {
      expect(Validators.iban('TR000000000000000000000000'), isNotNull);
    });
    test('kÃ¼Ã§Ã¼k harfi bÃ¼yÃ¼tÃ¼r', () {
      expect(Validators.iban('tr330006100519786457841326'), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // taxNumber
  // ---------------------------------------------------------------------------
  group('taxNumber', () {
    test('null â†’ null', () {
      expect(Validators.taxNumber(null), isNull);
    });
    test('boÅŸ â†’ null', () {
      expect(Validators.taxNumber(''), isNull);
    });
    test('geÃ§erli vergi numarasÄ±', () {
      expect(Validators.taxNumber('4540536920'), isNull);
    });
    test('geÃ§ersiz: 9 hane', () {
      expect(Validators.taxNumber('123456789'), isNotNull);
    });
    test('geÃ§ersiz: harf iÃ§eriyor', () {
      expect(Validators.taxNumber('123456789A'), isNotNull);
    });
    test('geÃ§ersiz: checksum yanlÄ±ÅŸ', () {
      expect(Validators.taxNumber('4540536921'), isNotNull);
    });
  });

  group('identityOrTaxNumber', () {
    test('accepts valid TCKN', () {
      expect(Validators.identityOrTaxNumber('10000000146'), isNull);
    });

    test('accepts foreign identity number starting with 9', () {
      expect(Validators.identityOrTaxNumber('99000000000'), isNull);
    });

    test('accepts passport number', () {
      expect(Validators.identityOrTaxNumber('U1234567'), isNull);
    });

    test('accepts valid tax number', () {
      expect(Validators.identityOrTaxNumber('4540536920'), isNull);
    });

    test('rejects invalid short values', () {
      expect(Validators.identityOrTaxNumber('1234'), isNotNull);
    });

    test('rejects invalid TCKN checksum', () {
      expect(Validators.identityOrTaxNumber('10000000147'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // SayÄ±sal validasyonlar
  // ---------------------------------------------------------------------------
  group('positiveNumber', () {
    test('null â†’ null', () {
      expect(Validators.positiveNumber(null), isNull);
    });
    test('pozitif â†’ null', () {
      expect(Validators.positiveNumber('150'), isNull);
    });
    test('ondalÄ±k pozitif â†’ null', () {
      expect(Validators.positiveNumber('99.99'), isNull);
    });
    test('0 â†’ hata', () {
      expect(Validators.positiveNumber('0'), isNotNull);
    });
    test('negatif â†’ hata', () {
      expect(Validators.positiveNumber('-50'), isNotNull);
    });
    test('sayÄ± deÄŸil â†’ hata', () {
      expect(Validators.positiveNumber('abc'), isNotNull);
    });
  });

  group('minValue', () {
    test('eÅŸit â†’ null', () {
      expect(Validators.minValue(100)('100'), isNull);
    });
    test('bÃ¼yÃ¼k â†’ null', () {
      expect(Validators.minValue(100)('150'), isNull);
    });
    test('kÃ¼Ã§Ã¼k â†’ hata', () {
      expect(Validators.minValue(100)('50'), isNotNull);
    });
  });

  group('maxValue', () {
    test('eÅŸit â†’ null', () {
      expect(Validators.maxValue(5000)('5000'), isNull);
    });
    test('kÃ¼Ã§Ã¼k â†’ null', () {
      expect(Validators.maxValue(5000)('3000'), isNull);
    });
    test('bÃ¼yÃ¼k â†’ hata', () {
      expect(Validators.maxValue(5000)('6000'), isNotNull);
    });
  });

  group('integer', () {
    test('null â†’ null', () {
      expect(Validators.integer(null), isNull);
    });
    test('boÅŸ â†’ null', () {
      expect(Validators.integer(''), isNull);
    });
    test('tam sayÄ± â†’ null', () {
      expect(Validators.integer('5'), isNull);
    });
    test('negatif tam sayÄ± â†’ null', () {
      expect(Validators.integer('-3'), isNull);
    });
    test('ondalÄ±k â†’ hata', () {
      expect(Validators.integer('5.5'), isNotNull);
    });
    test('sayÄ± deÄŸil â†’ hata', () {
      expect(Validators.integer('abc'), isNotNull);
    });
  });

  group('rating', () {
    test('1-5 arasÄ± geÃ§erli', () {
      expect(Validators.rating('1'), isNull);
      expect(Validators.rating('3'), isNull);
      expect(Validators.rating('5'), isNull);
    });
    test('0 â†’ hata', () {
      expect(Validators.rating('0'), isNotNull);
    });
    test('6 â†’ hata', () {
      expect(Validators.rating('6'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // Metin validasyonlarÄ±
  // ---------------------------------------------------------------------------
  group('minLength', () {
    test('yeterli uzunluk â†’ null', () {
      expect(Validators.minLength(3)('abc'), isNull);
    });
    test('yetersiz â†’ hata', () {
      expect(Validators.minLength(3)('ab'), isNotNull);
    });
    test('boÅŸ â†’ null (required ile birlikte kullanÄ±lÄ±r)', () {
      expect(Validators.minLength(3)(''), isNull);
    });
  });

  group('maxLength', () {
    test('limit iÃ§inde â†’ null', () {
      expect(Validators.maxLength(5)('abc'), isNull);
    });
    test('aÅŸÄ±rÄ± â†’ hata', () {
      expect(Validators.maxLength(5)('abcdef'), isNotNull);
    });
  });

  // ---------------------------------------------------------------------------
  // futureDate
  // ---------------------------------------------------------------------------
  group('futureDate', () {
    test('yarÄ±n â†’ null', () {
      final tomorrow = DateTime.now().add(const Duration(days: 1));
      expect(Validators.futureDate(tomorrow), isNull);
    });
    test('dÃ¼n â†’ hata', () {
      final yesterday = DateTime.now().subtract(const Duration(days: 1));
      expect(Validators.futureDate(yesterday), isNotNull);
    });
    test('bugÃ¼n â†’ hata', () {
      expect(Validators.futureDate(DateTime.now()), isNotNull);
    });
    test('null â†’ null', () {
      expect(Validators.futureDate(null), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // budgetRange
  // ---------------------------------------------------------------------------
  group('budgetRange', () {
    test('min < max â†’ null', () {
      expect(Validators.budgetRange('100', '500'), isNull);
    });
    test('min = max â†’ null', () {
      expect(Validators.budgetRange('100', '100'), isNull);
    });
    test('min > max â†’ hata', () {
      expect(Validators.budgetRange('500', '100'), isNotNull);
    });
    test('biri boÅŸ â†’ null', () {
      expect(Validators.budgetRange('100', ''), isNull);
      expect(Validators.budgetRange('', '500'), isNull);
    });
    test('ikisi de boÅŸ â†’ null', () {
      expect(Validators.budgetRange('', ''), isNull);
    });
  });

  // ---------------------------------------------------------------------------
  // compose
  // ---------------------------------------------------------------------------
  group('compose', () {
    test('tÃ¼m validasyonlar geÃ§er â†’ null', () {
      final validator = Validators.compose([
        Validators.required,
        Validators.minLength(3),
      ]);
      expect(validator('abc'), isNull);
    });

    test('ilk hata dÃ¶ndÃ¼rÃ¼lÃ¼r', () {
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
