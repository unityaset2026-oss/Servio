# PRD Uyum Notları

Bu doküman, müşteri tarafından gönderilen `docs/prd.pdf` şartnamesindeki kapsamın proje
dokümantasyonuna nasıl yansıtıldığını özetler. PRD, ürün kapsamı için kaynak dokümandır;
teknik detayların uygulanabilir hali bu klasördeki diğer dokümanlarda tutulur.

## PRD'den Gelen Ana Kararlar

- Ürün yalnızca ev içi teknik servis değil; bireysel, araç/yol yardım ve endüstriyel servis
  ihtiyaçlarını kapsayan hibrit pazaryeridir.
- Kullanıcı segmentleri Bireysel Kullanıcı, Kurumsal Kullanıcı, Hizmet Veren ve Admin olarak
  ele alınır.
- Auth kapsamı SMS OTP ile sınırlı değildir; e-posta, Google Sign-In, Apple Sign-In, KVKK ve
  Kullanıcı Sözleşmesi onayları dahildir.
- Ana ekranda Bireysel/Kurumsal ayrımı net olmalıdır.
- Kategoriler admin tarafından dinamik yönetilebilir olmalı; ikon/görsel ve alt kategori
  desteği bulunmalıdır.
- Talep oluşturma fotoğraf/video ve konum desteklemelidir.
- Acil servis/yol yardım akışı yakındaki hizmet verenlere hızlı bildirim göndermeli ve canlı
  konum/mesafe takibini desteklemelidir.
- Ödeme modeli escrow/split payment yapısındadır; 3D Secure zorunlu kabul edilir.
- Komisyon oranları kategori veya kullanıcı bazlı admin panelden yönetilebilir olmalıdır.
- Admin panel kullanıcı, evrak/onay, kategori, finans, iade ve dispute süreçlerini yönetmelidir.
- Hizmet veren başvurusu admin onayı tamamlanmadan pazaryerinde aktif olmamalıdır.
- Beta/UAT onayı alınmadan proje tamamlanmış sayılmaz.
- Apple App Store ve Google Play yayın süreci, mağaza redlerinin giderilmesi dahil teslimat
  kapsamındadır.

## Dokümana Yansıtılan Değişiklikler

| PRD Konusu | Güncellenen Doküman |
|---|---|
| Rol/segment ayrımı | `README.md`, `06-mvp-requirements.md`, `01-database-schema.md` |
| E-posta + Google/Apple auth, KVKK | `04-setup-guide.md`, `06-mvp-requirements.md`, `08-api-specifications.md` |
| Acil servis ve canlı konum | `06-mvp-requirements.md`, `01-database-schema.md`, `07-edge-functions.md`, `08-api-specifications.md` |
| Kurumsal profil | `06-mvp-requirements.md`, `01-database-schema.md`, `08-api-specifications.md` |
| Hizmet veren evrak/onboarding | `06-mvp-requirements.md`, `01-database-schema.md`, `08-api-specifications.md` |
| Hizmet veren başvuru/onay yaşam döngüsü | `06-mvp-requirements.md`, `08-api-specifications.md` |
| Dinamik komisyon | `01-database-schema.md`, `08-api-specifications.md`, `09-iyzico-payment.md` |
| Dispute/itiraz | `01-database-schema.md`, `02-rls-policies.md`, `08-api-specifications.md`, `09-iyzico-payment.md` |
| UAT ve mağaza yayın sorumluluğu | `04-setup-guide.md`, `06-mvp-requirements.md`, `34-closed-test-manual-checklist.md` |
| Tasarım referansları | `README.md`, `docs/design/` |

## Açık Teknik Etkiler

- Mevcut migration ve domain modelleri PRD revizyonundaki yeni tablolar/alanlar için ayrıca
  güncellenmelidir.
- `role = customer/provider/admin` modeli korunabilir; bireysel/kurumsal ayrımı için
  `customer_type = individual/corporate` alanı kullanılabilir.
- Acil servis dispatch, komisyon hesaplama ve dispute çözümleme client tarafında yapılmamalı;
  Supabase Edge Function veya güvenli RPC üzerinden yürütülmelidir.
- Hizmet veren başvuru süreci için `is_verified` tek başına yeterli değildir. Admin revizyonu,
  red gerekçesi ve karar geçmişi için `verification_status`, `verification_note`, `verified_at`
  ve `verified_by` alanlarını ekleyen migration planlanmalıdır.
- Store yayın ve UAT maddeleri geliştirme dışı operasyonel bağımlılıklar içerir; hesap, API ve
  üçüncü parti ücretleri müşteri/şirket tarafından sağlanmalıdır.
