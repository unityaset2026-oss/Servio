# Servio Admin Paneli Kullanım Kılavuzu

Bu doküman, Servio operasyon ekibinin admin panelini güvenli ve doğru biçimde
kullanabilmesi için hazırlanmıştır. Panel; kullanıcıları, hizmet veren
başvurularını, işleri, kategorileri, teklifleri, randevuları, yorumları,
finansal kayıtları ve SRV puan hareketlerini yönetmek için kullanılır.

## 1. Panel Erişimi

Panel adresi ve admin hesabı proje yöneticisi tarafından yetkili kişiye özel
olarak paylaşılır.

| Bilgi | Değer |
|---|---|
| Production panel adresi | Proje yöneticisinden alınır |
| Kullanıcı adı | Admin hesabının e-posta adresi |
| Şifre | Hesap sahibine özel |
| Destek iletişimi | Proje yöneticisinden alınır |

Panel yalnızca `admin` rolüne sahip hesaplar tarafından kullanılabilir. Normal
müşteri veya hizmet veren hesabıyla giriş yapılırsa erişim reddedilir.

### Giriş Yapma

1. Admin panel adresini tarayıcıda açın.
2. Admin e-posta adresini girin.
3. Şifrenizi girin.
4. `Admin girişi` butonuna basın.
5. Başarılı girişten sonra Dashboard ekranının açıldığını doğrulayın.

### Giriş Sorunları

- `Bu hesap admin yetkisine sahip değil` mesajı görünüyorsa hesabın rolü admin
  değildir. Proje yöneticisine başvurun.
- E-posta veya şifre hatasında bilgileri kontrol edip tekrar deneyin.
- Şifrenizi paylaşmayın veya ortak tarayıcıya kaydetmeyin.
- Panel yapılandırması eksik uyarısı görünürse işlem yapmayın; teknik ekibe
  bildirin.

### Çıkış Yapma

Sol menünün altındaki `Çıkış yap` butonunu kullanın. Ortak veya size ait
olmayan bir cihazda tarayıcıyı kapatmak tek başına yeterli değildir.

## 2. Genel Ekran Yapısı

Panelin sol tarafında ana navigasyon menüsü bulunur:

| Menü | Amaç |
|---|---|
| Dashboard | Operasyon özetini ve bekleyen işleri görüntüler |
| Kullanıcılar | Kayıtlı kullanıcıları inceler ve hesap durumunu yönetir |
| Başvurular | Hizmet veren başvurularını ve belgelerini değerlendirir |
| İş Yönetimi | Servis işlerini ve durumlarını takip eder |
| Kategoriler | Hizmet kategorilerini oluşturur ve düzenler |
| Teklifler | Hizmet veren tekliflerini görüntüler |
| Randevular | Randevu kayıtlarını görüntüler |
| Yorumlar | Müşteri ve hizmet veren yorumlarını yönetir |
| Finans | Ödeme ve komisyon kayıtlarını görüntüler |
| SRV | SRV puan işlemleri, cüzdanlar, kampanyalar ve reklamları yönetir |
| Audit Log | Adminler tarafından yapılan işlemleri denetler |

Tablolarda genel kullanım:

- Satıra tıklamak detay ekranını veya detay penceresini açar.
- Arama kutusu görünen kayıtları isim, e-posta, ID veya ilgili alanlara göre
  filtreler.
- Sayfa numaraları kayıtlar arasında ilerlemek için kullanılır.
- Durum sekmeleri yalnızca belirli statüdeki kayıtları gösterir.
- İşlem sırasında buton pasifleşirse ikinci kez tıklamayın ve sonucu bekleyin.

## 3. Dashboard

Dashboard, panel açıldığında görülen operasyon özetidir.

Başlıca göstergeler:

- Toplam kullanıcı
- İnceleme bekleyen hizmet veren başvuruları
- Aktif işler
- Toplam komisyon
- Bugün oluşturulan işler
- Bugünkü teklifler
- Bugünkü randevular
- İş durum dağılımı
- Hizmet veren onboarding dağılımı
- Kategori dağılımı
- Son aktiviteler

Dashboard verileri karar desteği içindir. Bir kaydın ayrıntısını ve güncel
durumunu işlem yapmadan önce ilgili modülden ayrıca doğrulayın.

## 4. Kullanıcı Yönetimi

`Kullanıcılar` ekranı müşteri, hizmet veren ve admin hesaplarını listeler.

### Kullanıcı Arama ve İnceleme

1. Sol menüden `Kullanıcılar` seçin.
2. İsim, e-posta veya şehir ile arama yapın.
3. İlgili kullanıcı satırına tıklayın.
4. Profil ve hesap bilgilerini inceleyin.

Detay penceresinde görülebilen bilgiler:

- Ad soyad
- E-posta ve telefon
- Şehir
- Rol
- Hesap durumu
- Kayıt tarihi ve son giriş
- Toplam iş ve harcama bilgisi

### Kullanıcıyı Askıya Alma

1. Kullanıcı detayını açın.
2. `Admin Notu` alanına açık ve denetlenebilir bir gerekçe yazın.
3. `Askıda` butonuna basın.
4. Başarı mesajını bekleyin.
5. Durumun listede güncellendiğini doğrulayın.

### Kullanıcıyı Yeniden Aktif Etme

Aynı detay ekranında gerekçe girip `Aktif Et` butonunu kullanın.

Kullanıcı durumu yalnızca doğrulanmış bir operasyon, güvenlik veya sözleşme
gerekçesiyle değiştirilmelidir. Kişisel yorum içeren veya belirsiz admin notu
yazılmamalıdır.

## 5. Hizmet Veren Başvuruları

`Başvurular` ekranında aşağıdaki filtreler bulunur:

- Tümü
- Beklemede
- Revizyon
- Onaylandı
- Reddedildi

### Başvuru İnceleme

1. `Beklemede` filtresini açın.
2. İncelenecek hizmet veren satırına tıklayın.
3. Profil bilgilerini kontrol edin.
4. Eksik belge uyarısını kontrol edin.
5. `Belgeler` bölümündeki her dosyayı açıp inceleyin.
6. Belge türü, kişi/şirket bilgisi ve başvuru bilgilerinin uyumunu doğrulayın.
7. Uygun kararı seçin.

### Onaylama

Belgeler ve profil eksiksizse `Onayla` butonuna basın. İşlem sonucunda hizmet
verene durum bildirimi gönderilir. Başvurunun `Onaylandı` filtresine geçtiğini
kontrol edin.

### Revizyon İsteme

Eksik veya düzeltilmesi gereken bilgi varsa:

1. `Revizyon iste` butonuna basın.
2. Revizyon notuna hangi belgenin veya bilginin neden düzeltilmesi gerektiğini
   açıkça yazın.
3. İşlemi onaylayın.
4. Başvurunun `Revizyon` durumuna geçtiğini doğrulayın.

İyi revizyon notu örneği:

```text
Kimlik belgesinin ön yüzü okunamıyor. Belgenin tamamının göründüğü, net ve
yansımasız yeni bir fotoğraf yükleyin.
```

### Reddetme

Başvuru Servio kabul şartlarını karşılamıyorsa:

1. `Reddet` butonuna basın.
2. Red sebebini somut ve tarafsız biçimde yazın.
3. İşlemi onaylayın.
4. Başvurunun `Reddedildi` durumuna geçtiğini doğrulayın.

Red işlemi öncesinde yanlış kullanıcı veya belge üzerinde olmadığınızı ikinci
kez kontrol edin.

## 6. İş Yönetimi

`İş Yönetimi` ekranı aşağıdaki durumları gösterir:

- Beklemede
- Devam Ediyor
- Tamamlandı
- İptal

Bir işe tıklandığında iş ID, kategori, tutar, tarih, şehir, adres, müşteri,
hizmet veren, açıklama ve süreç geçmişi görüntülenir.

### İşi Tamamlama

1. İş detayını açın.
2. İşin gerçekten tamamlandığını operasyon kayıtlarından doğrulayın.
3. Admin notuna kararın dayanağını yazın.
4. Tamamlama işlemini onaylayın.
5. Durum ve finansal yansımaları kontrol edin.

### İşi İptal Etme

1. Müşteri/hizmet veren iletişimini ve iş durumunu doğrulayın.
2. Admin notuna açık iptal gerekçesi yazın.
3. İptal işlemini onaylayın.
4. İlgili randevu, ödeme ve SRV hareketlerini ayrıca kontrol edin.

Tamamlama veya iptal gibi geri dönüşü mali/operasyonel sonuç doğurabilecek
işlemler teyitsiz yapılmamalıdır.

## 7. Kategori Yönetimi

`Kategoriler` ekranından kategori eklenebilir, düzenlenebilir ve aktif/pasif
yapılabilir.

Kategori alanları:

- Kategori adı
- Slug
- İkon
- Açıklama
- Sıra numarası
- Aktiflik durumu

### Yeni Kategori Oluşturma

1. `Yeni Kategori` butonuna basın.
2. Kullanıcıya gösterilecek kategori adını yazın.
3. Slug alanını küçük harfli, boşluksuz ve tireli girin.
4. Uygun ikon ve kısa açıklama ekleyin.
5. Menüdeki yerini belirleyen sıra numarasını girin.
6. Kaydedin ve mobil uygulamada görüntülendiğini kontrol edin.

Örnek:

| Alan | Değer |
|---|---|
| Kategori adı | Ev Temizliği |
| Slug | `ev-temizligi` |
| Açıklama | Ev ve daire temizlik hizmetleri |
| Sıra numarası | 10 |

### Kategori Düzenleme

Kategori satırına tıklayın, gerekli alanı değiştirin ve kaydedin. Slug değeri
mobil filtreler veya mevcut kayıtlarla ilişkili olabileceği için teknik teyit
olmadan değiştirilmemelidir.

### Aktif/Pasif Yapma

Pasif kategori yeni seçimlerde görünmeyebilir ancak eski kayıtlarla ilişkisi
devam edebilir. Silme yerine pasif yapma tercih edilmelidir.

## 8. Teklifler

`Teklifler` ekranı görüntüleme ve operasyon takibi içindir.

Görüntülenebilen bilgiler:

- Teklif ve iş bilgisi
- Hizmet veren
- Teklif tutarı
- Teklif durumu
- Oluşturulma tarihi
- Kabul edilen, bekleyen ve toplam teklif istatistikleri

Arama kutusuyla ID, iş veya hizmet veren aranabilir. Satıra tıklandığında teklif
detayı açılır. Bu ekranda teklif durumu değiştirilmez.

## 9. Randevular

`Randevular` ekranı tüm randevuları ve durumlarını görüntüler.

Başlıca göstergeler:

- Toplam randevu
- Planlanan
- Devam eden
- Tamamlanan

ID, iş veya kişiyle arama yapılabilir. Randevu satırına tıklayarak detaylar
incelenir. Bu ekran operasyonel takip içindir; doğrudan durum değiştirme işlemi
yapılmaz.

## 10. Yorum Moderasyonu

`Yorumlar` ekranı müşteriye ve hizmet verene yapılan değerlendirmeleri yönetir.

Filtreler:

- Görünenler
- Hizmet veren yorumları
- Müşteri yorumları
- Gizlenenler

### Yorum Gizleme

1. Yorum satırına tıklayın.
2. İş, yazan kişi, hedef kişi, puan ve yorum metnini inceleyin.
3. Moderasyon notuna gizleme gerekçesini yazın.
4. `Gizle` butonuna basın.
5. Yorumun `Gizlenenler` filtresine geçtiğini doğrulayın.

Yorum yalnızca hakaret, kişisel veri, spam, tehdit, yanıltıcı içerik veya
platform kurallarının ihlali gibi tanımlı gerekçelerle gizlenmelidir.

### Yorumu Geri Getirme

1. `Gizlenenler` filtresini açın.
2. İlgili yoruma tıklayın.
3. Önceki moderasyon notunu kontrol edin.
4. `Geri Al` butonuna basın.

## 11. Finans

`Finans` ekranı ödeme ve komisyon kayıtlarını görüntüler.

Başlıca göstergeler:

- Toplam ciro
- Toplam komisyon
- Bekleyen işlem sayısı
- Başarılı işlem sayısı

ID veya kişiyle arama yapılabilir. Satıra tıklayarak işlem detayı açılır. Bu
ekran kayıt inceleme amaçlıdır; ödeme veya iade durumu doğrudan değiştirilmez.

Finansal uyuşmazlıklarda ekran görüntüsü yerine işlem ID, iş ID ve zaman
bilgisiyle kayıt açın. Kişisel veya ödeme verilerini yetkisiz kanallarda
paylaşmayın.

## 12. SRV Yönetimi

`SRV` modülü aşağıdaki alt sekmelerden oluşur:

| Sekme | Kullanım |
|---|---|
| Tüm İşlemler | SRV hareketlerini listeler |
| Şüpheli İşlemler | Riskli hareketleri inceleme ve karar için gösterir |
| Cüzdanlar | Kullanıcı SRV bakiyelerini ve dondurma durumunu gösterir |
| Kampanyalar | Aktif kampanyaları görüntüler ve gerektiğinde kaldırır |
| Reklamlar | Hizmet veren reklam/promosyon kayıtlarını yönetir |

### Şüpheli İşlem Onaylama veya İptal Etme

1. `Şüpheli İşlemler` sekmesini açın.
2. İşlem ID, kullanıcı ve risk bilgisini kontrol edin.
3. Gerekirse ilgili iş ve finans kaydını ayrıca açın.
4. `Onayla` veya `İptal` işlemini seçin.
5. Zorunlu admin notuna karar dayanağını yazın.
6. İşlem sonucunu ve cüzdan bakiyesini doğrulayın.

### Cüzdan Dondurma veya Çözme

1. `Cüzdanlar` sekmesini açın.
2. Kullanıcıyı arayın ve doğru profil olduğunu doğrulayın.
3. Şüpheli durum varsa `Dondur` işlemini seçin.
4. Gerekçeyi admin notuna yazın.
5. İnceleme tamamlandıysa `Çöz` işlemini kullanın.

Cüzdan işlemleri kullanıcı bakiyesini ve kampanya kullanımını etkileyebilir.
İşlem öncesi profil ID ve rol mutlaka kontrol edilmelidir.

### Kampanya Kaldırma

Kampanya kurallara aykırı, süresi geçmiş veya hatalıysa `Kampanyalar`
sekmesinden `Kaldır` işlemi yapılabilir. Admin notuna kampanya adı, gerekçe ve
varsa destek kaydı yazılmalıdır.

### Reklam İptali

`Reklamlar` sekmesinde ilgili kayıt bulunur ve `İptal Et` seçilir. İptalin
bakiye/ücret etkisi işlem öncesinde doğrulanmalıdır.

## 13. Audit Log

`Audit Log`, adminlerin yaptığı kritik işlemleri denetlemek için kullanılır.

Aranabilecek bilgiler:

- Aksiyon
- Hedef kayıt
- Admin
- İşlem notu

Bir kayda tıklandığında işlem yapan admin, hedef kayıt, zaman, önceki state ve
sonraki state görüntülenebilir.

Audit kayıtları:

- Kullanıcı itirazlarını inceleme
- Yanlış admin işlemini tespit etme
- Finansal veya operasyonel olay analizi
- Yetkisiz kullanım şüphesi
- İç denetim

için referans alınmalıdır. Audit kaydı sonradan değiştirilmemeli veya
silinmemelidir.

## 14. Güvenli Operasyon Kuralları

- Her admin kendi hesabını kullanmalıdır; ortak admin hesabı kullanılmamalıdır.
- Şifreler mesajlaşma uygulamalarında paylaşılmamalıdır.
- Kullanıcı kimliği, telefon, adres, belge ve finans bilgileri yetkisiz kişilerle
  paylaşılmamalıdır.
- Durum değiştiren her işlemde açık bir admin notu yazılmalıdır.
- Kritik işlemden önce kullanıcı/işlem ID ikinci kez kontrol edilmelidir.
- Aynı butona sonuç gelmeden tekrar basılmamalıdır.
- Şüpheli ekranda işlem yapmadan önce sayfa yenilenip güncel durum kontrol
  edilmelidir.
- İşlem sonrasında başarı mesajı ve güncel durum doğrulanmalıdır.
- Beklenmeyen hata alınırsa işlemi art arda tekrarlamak yerine destek kaydı
  açılmalıdır.

## 15. Hata Bildirimi

Teknik ekibe hata bildirirken aşağıdaki bilgiler gönderilmelidir:

| Alan | Açıklama |
|---|---|
| Tarih/saat | Hatanın görüldüğü zaman |
| Admin hesabı | İşlemi yapan hesabın e-postası |
| Modül | Örneğin Başvurular veya SRV |
| Kayıt ID | Kullanıcı, iş, işlem veya başvuru ID |
| Yapılan işlem | Tıklanan buton ve girilen işlemin özeti |
| Beklenen sonuç | Ne olması gerekiyordu? |
| Gerçek sonuç | Ne oldu? |
| Hata mesajı | Ekranda görünen metin |
| Tarayıcı | Chrome/Edge ve sürümü |
| Görsel | Gizli bilgiler kapatılmış ekran görüntüsü |

Şifre, token, kimlik belgesinin tamamı veya ödeme bilgisi hata kaydına
eklenmemelidir.

## 16. Günlük Operasyon Kontrol Listesi

- [ ] Dashboard ve kritik göstergeler kontrol edildi.
- [ ] Bekleyen hizmet veren başvuruları incelendi.
- [ ] Revizyon bekleyen başvurular takip edildi.
- [ ] Askıya alınmış kullanıcılar ve açık destek kayıtları kontrol edildi.
- [ ] Bekleyen/devam eden işler kontrol edildi.
- [ ] Şüpheli SRV işlemleri incelendi.
- [ ] Gizleme bekleyen kullanıcı şikayetleri ve yorumlar kontrol edildi.
- [ ] Finansal uyuşmazlık kayıtları kontrol edildi.
- [ ] Yapılan kritik işlemler Audit Log üzerinden doğrulandı.
- [ ] Teknik hata veya güvenlik olayı varsa destek kaydı açıldı.

## 17. Kritik İşlem Öncesi Kontrol

Aşağıdaki işlemlerden önce dört göz kontrolü önerilir:

- Hizmet veren başvurusunu reddetme
- Kullanıcıyı askıya alma
- İşi iptal etme veya admin tarafından tamamlama
- Şüpheli SRV işlemini onaylama/iptal etme
- SRV cüzdanını dondurma veya çözme
- Kampanya/reklam kaldırma
- Yorumu gizleme

Kontrol soruları:

1. Doğru kullanıcı veya kayıt üzerinde miyim?
2. İşlemin gerekçesi kanıt veya kayıtla destekleniyor mu?
3. Admin notu başka bir denetçinin anlayabileceği kadar açık mı?
4. İşlemin finansal veya kullanıcı deneyimi etkisini kontrol ettim mi?
5. İşlem sonrası doğrulama adımını biliyor muyum?
