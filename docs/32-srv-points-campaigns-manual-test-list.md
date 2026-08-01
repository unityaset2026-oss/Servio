# SRV Points and Campaigns Manual Test List

Bu liste SRV puan, indirim, sadakat, provider promotion ve kampanya akışlarını uçtan uca manuel test etmek için hazırlanmıştır.

## Hazırlık

- [ ] Müşteri hesabı ile giriş yapılabiliyor.
- [ ] Provider hesabı ile giriş yapılabiliyor ve provider profili tamamlanmış durumda.
- [ ] Provider'ın aktif kategori, şehir ve ilçe bilgileri dolu.
- [ ] Müşteri cüzdanında en az 40 SRV var.
- [ ] Provider cüzdanında en az 20 SRV var.
- [ ] Test için müşteri tarafından oluşturulmuş bir iş ve provider tarafından verilmiş bir teklif var.
- [ ] Admin paneline erişilebiliyor: `/admin/srv`, `/admin/srv/wallets`, `/admin/srv/campaigns`, `/admin/srv/promotions`, `/admin/srv/suspicious`.

## 1. SRV Cüzdan ve Geçmiş

### Müşteri cüzdanı

- [ ] Müşteri profilinden SRV cüzdan ekranı açılır.
- [ ] Toplam, kullanılabilir, bekleyen ve harcanan SRV değerleri görünür.
- [ ] Cüzdan boşsa uygun boş durum mesajı görünür.
- [ ] "SRV nakde çevrilemez" bilgilendirmesi görünür.
- [ ] SRV geçmiş ekranı açılır.
- [ ] Kazanılan, gönderilen, harcanan ve bekleyen filtreleri doğru kayıtları gösterir.

### Provider cüzdanı

- [ ] Provider profilinden SRV cüzdan ekranı açılır.
- [ ] Provider cüzdanı müşteri cüzdanı yerine `provider_profiles.id` üzerinden yüklenir.
- [ ] Promotion veya kampanya harcamaları provider geçmişinde görünür.
- [ ] Provider cüzdanı boşsa provider'a uygun boş durum mesajı görünür.

## 2. Hizmet Tamamlama ve SRV Kazanımı

- [ ] Müşteri bir işi kabul edilmiş teklif ve randevu ile tamamlanabilir duruma getirir.
- [ ] Müşteri hizmet tamamlama/onay ekranını açar.
- [ ] Memnuniyet seçimi yapılmadan onay butonu hatalı ilerlemez.
- [ ] Memnuniyet olumlu seçilip onaylanır.
- [ ] Müşteri cüzdanına +10 SRV yansır.
- [ ] Provider memnuniyete göre +5 SRV kazanır.
- [ ] İş/randevu tamamlandı statüsüne geçer.
- [ ] Müşteri geçmişinde `service_reward` kaydı görünür.
- [ ] Provider geçmişinde `provider_satisfaction_bonus` kaydı görünür.
- [ ] Aynı randevu ikinci kez onaylanamaz veya ikinci kez puan yazmaz.
- [ ] Memnuniyetsiz senaryoda provider için -5 SRV kesinti kaydı oluşur.
- [ ] Admin `/admin/srv` ekranında oluşan transaction kayıtlarını görür.

## 3. 40 SRV ile İndirim Talebi

### Talep oluşturma

- [ ] Müşteri, uygun bir teklif detayında "SRV ile indirim" aksiyonunu görür.
- [ ] Müşteri cüzdanında 40 SRV yoksa talep oluşturamaz ve açıklayıcı hata görür.
- [ ] Müşteri cüzdanında 40 SRV varsa indirim talebi oluşturur.
- [ ] Talep sonrası müşteri kullanılabilir SRV değeri 40 azalır.
- [ ] Müşteri bekleyen SRV değeri 40 artar.
- [ ] Müşteri geçmişinde `discount_transfer_hold` ve `pending` kayıt görünür.
- [ ] Aynı teklif için ikinci aktif indirim talebi oluşturulamaz.

### Provider kabul

- [ ] Provider "Gelen SRV İndirimleri" ekranını açar.
- [ ] Yeni talep; müşteri adı, iş başlığı, teklif tutarı, 40 SRV ve %10 indirim bilgisiyle görünür.
- [ ] Provider talebi kabul eder.
- [ ] Talep status değeri `accepted` olur.
- [ ] Müşteri tarafında talep kabul edildi olarak görünür.
- [ ] Hizmet tamamlanana kadar SRV provider kullanılabilir bakiyesine geçmez.
- [ ] Hizmet tamamlanınca 40 SRV provider cüzdanına aktarılır.
- [ ] Müşteri bekleyen SRV değeri 40 azalır.
- [ ] Provider geçmişinde `discount_transfer_release` görünür.

### Provider ret

- [ ] Yeni bir indirim talebi oluşturulur.
- [ ] Provider talebi reddeder.
- [ ] Talep status değeri `rejected` olur.
- [ ] Hold transaction `cancelled` olur.
- [ ] Müşteri kullanılabilir SRV değeri 40 geri artar.
- [ ] Müşteri bekleyen SRV değeri 40 azalır.
- [ ] Müşteri geçmişinde iade/iptal durumu anlaşılır biçimde görünür.

### İptal ve refund

- [ ] Pending indirim talebi olan teklif iptal edilir.
- [ ] Müşterinin 40 SRV'si iade edilir.
- [ ] Accepted indirim talebi olan randevu iptal edilir.
- [ ] Müşterinin 40 SRV'si iade edilir.
- [ ] Aynı iptal işlemi tekrarlandığında ikinci kez iade yapılmaz.

## 4. Sadakat Ödülü

- [ ] Müşteri aynı provider ile tamamlanan iş sayısını sadakat ekranında görür.
- [ ] 5 tamamlanan iş eşiğine yaklaşan provider için ilerleme doğru gösterilir.
- [ ] Eşik dolduğunda ödül kullanılabilir olarak işaretlenir.
- [ ] Uygun teklifte sadakat indirimi uygulanabilir.
- [ ] Sadakat indirimi SRV transfer indirimiyle çakışıyorsa sistem tek indirim kuralını uygular.
- [ ] Kullanılan ödül tekrar kullanılamaz.
- [ ] İptal edilen teklif/randevu sadakat kullanımını doğru şekilde geri alır veya kapatır.

## 5. Provider Promotion

- [ ] Provider promotion satın alma ekranını açar.
- [ ] Promotion türleri ve 20 SRV/gün maliyet bilgisi görünür.
- [ ] Provider gün sayısını artırınca toplam SRV maliyeti doğru hesaplanır.
- [ ] Provider bakiyesi yetersizse satın alma engellenir.
- [ ] Provider yeterli bakiye ile promotion satın alır.
- [ ] Provider kullanılabilir SRV değeri toplam maliyet kadar azalır.
- [ ] `provider_promotions` kaydı active oluşur.
- [ ] Provider geçmişinde `ad_spend` veya ilgili promotion transaction'ı görünür.
- [ ] Promotion geçmiş ekranında active kayıt görünür.
- [ ] Aktif promotion varsa provider keşif/listelerde boost etkisi görür.
- [ ] Süresi bitmiş promotion listede expired/inactive olarak görünür.
- [ ] Admin `/admin/srv/promotions` ekranında promotion kaydını görür.
- [ ] Admin promotion status güncellemesi yaptığında mobil listede yeni status yansır.

## 6. Kampanya Listeleme ve Detay

### Müşteri tarafı

- [ ] Müşteri kampanyalar ekranını açar.
- [ ] Aktif ve tarih aralığı geçerli kampanyalar listelenir.
- [ ] Süresi geçmiş veya paused/removed kampanyalar listelenmez.
- [ ] Boosted kampanyalar normal kampanyalardan önce gelir.
- [ ] Kampanya kartında başlık, indirim oranı, provider ve tarih bilgisi görünür.
- [ ] Kampanya detay ekranı açılır.
- [ ] Detayda açıklama, şartlar, şehir/ilçe, provider bilgisi ve tarih aralığı görünür.
- [ ] Kampanyadan provider profiline geçiş yapılabilir.
- [ ] Kampanyadan talep/iş oluşturma aksiyonu varsa doğru provider/kampanya bağlamıyla ilerler.

### Filtreler

- [ ] Kategori filtresi yalnız ilgili kampanyaları gösterir.
- [ ] Şehir filtresi yalnız ilgili şehir kampanyalarını gösterir.
- [ ] İlçe filtresi yalnız ilgili ilçe kampanyalarını gösterir.
- [ ] Boosted-only filtre veya sıralama beklenen sonucu verir.

## 7. Provider Kampanya Yönetimi

### Kampanya oluşturma

- [ ] Provider "Kampanyalarım" ekranını açar.
- [ ] Boş listede kampanya oluşturma CTA'sı görünür.
- [ ] Provider yeni kampanya oluşturma ekranını açar.
- [ ] Başlık zorunlu alan validasyonu çalışır.
- [ ] Başlangıç tarihi bitiş tarihinden sonra seçilemez.
- [ ] İndirim oranı validasyonları çalışır.
- [ ] Şehir/ilçe/kategori alanları girilebilir.
- [ ] Kampanya başarıyla oluşturulur.
- [ ] Oluşan kampanya provider kampanya listesinde görünür.
- [ ] Aktif tarih aralığındaysa müşteri kampanya listesinde görünür.

### Kampanya düzenleme ve duraklatma

- [ ] Provider mevcut kampanyayı düzenler.
- [ ] Başlık/açıklama/tarih/şehir/ilçe değişiklikleri kaydedilir.
- [ ] Değişiklikler provider listesine ve müşteri detayına yansır.
- [ ] Provider aktif kampanyayı duraklatır.
- [ ] Paused kampanya müşteri kampanya listesinde görünmez.
- [ ] Paused kampanya provider listesinde status chip ile görünür.

### Kampanya boost

- [ ] Provider aktif kampanyada boost aksiyonunu görür.
- [ ] Boost sheet gün sayısı ve 20 SRV/gün maliyetini gösterir.
- [ ] Yetersiz bakiye durumunda boost engellenir.
- [ ] Yeterli bakiye ile boost alınır.
- [ ] Provider kullanılabilir SRV değeri düşer.
- [ ] Kampanya `is_boosted` olur ve boost tarihleri görünür.
- [ ] Provider geçmişinde `campaign_boost` kaydı görünür.
- [ ] Müşteri kampanya listesinde boosted kampanya üstte görünür.
- [ ] Admin `/admin/srv/campaigns` ekranında boosted kampanya görünür.

## 8. Admin SRV Kontrolleri

- [ ] `/admin/srv` transaction listesi açılır.
- [ ] Transaction listesinde tip, status, puan, kullanıcı/provider ve tarih görünür.
- [ ] `/admin/srv/wallets` cüzdan listesi açılır.
- [ ] Müşteri ve provider cüzdanları doğru role ile ayrılır.
- [ ] Admin cüzdan bakiyesi düzenleme aksiyonu varsa transaction ve wallet değerleri tutarlı güncellenir.
- [ ] `/admin/srv/suspicious` şüpheli işlem listesi açılır.
- [ ] Riskli işlem flag/reason bilgisiyle görünür.
- [ ] Riskli işlem onay/iptal aksiyonu varsa status ve cüzdan etkisi doğru olur.
- [ ] `/admin/srv/campaigns` tüm kampanyaları gösterir.
- [ ] Admin kampanya status güncellediğinde mobil müşteri/provider ekranlarına yansır.
- [ ] `/admin/srv/promotions` tüm promotion kayıtlarını gösterir.
- [ ] Admin promotion iptal ettiğinde provider boost etkisi kalkar.

## 9. Bildirimler

- [ ] Hizmet tamamlama sonrası müşteri SRV kazanım bildirimi alır.
- [ ] Provider bonus veya kesinti bildirimi alır.
- [ ] Provider yeni SRV indirim talebi bildirimi alır.
- [ ] Müşteri indirim reddi/iadesi bildirimi alır.
- [ ] Provider indirim release bildirimi alır.
- [ ] Provider promotion veya kampanya boost harcaması bildirimi alır.
- [ ] Bildirimlere tıklanınca ilgili ekran açılır veya güvenli fallback çalışır.

## 10. Negatif ve Güvenlik Senaryoları

- [ ] Müşteri başka müşterinin SRV cüzdanını göremez.
- [ ] Provider başka provider'ın cüzdanını göremez.
- [ ] Müşteri başka müşterinin indirim talebini göremez.
- [ ] Provider başka provider'a gelen indirim taleplerini göremez.
- [ ] Provider başka provider'ın kampanyasını düzenleyemez.
- [ ] Provider başka provider'ın kampanyasını boost edemez.
- [ ] Direct Supabase/RPC çağrısında yetkisiz `provider_id` gönderilirse işlem reddedilir.
- [ ] Yetersiz bakiye ile SRV harcaması wallet değerlerini değiştirmez.
- [ ] Aynı butona hızlıca iki kez basıldığında çift transaction oluşmaz.
- [ ] Offline veya network hata durumunda kullanıcı açıklayıcı hata görür.
- [ ] Uygulama yeniden açıldığında cüzdan ve transaction değerleri DB ile tutarlı yüklenir.

## 11. Kabul Kriterleri

- [ ] Her SRV kazanım, harcama, hold, release, refund ve admin müdahalesi `srv_points_transactions` içinde izlenebilir.
- [ ] Wallet değerleri transaction toplamlarıyla tutarlıdır.
- [ ] Kullanıcı arayüzünde SRV para, coin veya nakde çevrilebilir varlık gibi sunulmaz.
- [ ] Müşteri/provider/admin ekranlarında aynı olay tutarlı status ve puan etkisiyle görünür.
- [ ] İptal, ret ve tekrar deneme senaryolarında çift puan yazımı oluşmaz.
- [ ] Kampanya ve promotion harcamaları provider bakiyesini düşürür ve görünürlük etkisi oluşturur.
