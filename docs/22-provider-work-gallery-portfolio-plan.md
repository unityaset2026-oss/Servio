# Hizmet Veren Çalışma Galerisi ve Portfolyo Geliştirme Planı

## Amaç
Hizmet veren profilinde yer alan çalışma galerisi ve portfolyo bölümünü daha güçlü, daha güvenilir ve daha satış odaklı hale getirmek. Mevcut yapı tekil görsel listesi ve temel düzenleme akışını sağlıyor; bu plan, içeriğin daha düzenli sunulmasını, daha fazla medya yönetimi seçeneğini ve müşteri tarafında daha etkili bir görünüm oluşturulmasını hedefler.

## Mevcut Durum
- Portfolyo görselleri `portfolio_items` tablosu üzerinden tutuluyor.
- Yükleme ve silme akışı `PortfolioController` ve `PortfolioRepository` ile çalışıyor.
- Medya upload `MediaRepository` üzerinden R2 signed URL yaklaşımıyla yapılıyor.
- Profil ekranında çalışma galerisi şu an sınırlı sayıda küçük thumbnail ile gösteriliyor.
- Portfolyo düzenleme ekranı mevcut, ancak içerik sunumu ve yönetimi sınırlı.

## Hedefler
- Hizmet verenin yaptığı işleri daha net sergilemek.
- Portfolyoyu sadece görsel değil, açıklama ve kategori bazlı bir vitrin haline getirmek.
- Galeriyi profil içinde daha dikkat çekici ve daha kullanılabilir yapmak.
- Portfolyo ekleme, sıralama, silme ve düzenleme işlemlerini sadeleştirmek.
- Müşteri tarafında güven artıran bir sunum elde etmek.

## Kapsam

### 1. Veri Modeli ve İçerik
- Portfolyo öğelerine açıklama alanı eklenmesi.
- Gerekirse kategori, etiket veya iş türü bilgisinin eklenmesi.
- Görseller için sıralama desteğinin netleştirilmesi.
- Bir portfolyo öğesine birden fazla görsel bağlama ihtiyacının değerlendirilmesi.
- Boş durum, eksik görsel ve silinmiş içerik senaryolarının netleştirilmesi.

### 2. Yönetim Akışı
- Portfolyo öğesi ekleme ekranının genişletilmesi.
- Görsel seçimi sonrası başlık ve kısa açıklama girme akışının eklenmesi.
- Bir öğeyi düzenleme ekranının oluşturulması veya mevcut ekranın genişletilmesi.
- Sıralama değiştirme için sürükle-bırak ya da yukarı/aşağı taşıma desteği.
- Toplu silme veya tek tek silme akışının netleştirilmesi.

### 3. Profil Sunumu
- Profil sayfasındaki çalışma galerisi alanının daha güçlü bir vitrin haline getirilmesi.
- Thumbnail sayısını ve yerleşimini ekran boyutuna göre iyileştirme.
- Bir görsele dokununca tam ekran galeri veya detay açılması.
- Portfolyo öğeleri için kısa başlık ve açıklama gösterimi.
- Müşteri tarafında “son çalışmalar” algısını güçlendirecek düzen.

### 4. Müşteri Görünümü
- Portfolyo içeriğinin kategorilere göre taranabilir hale getirilmesi.
- Güven artırıcı küçük işaretlerin eklenmesi.
- Görsel kalitesi düşük veya eksik içeriklerin görünümünü kontrollü tutma.
- Portfolyo ile yorumlar ve hizmet geçmişi arasında daha iyi bağ kurma.

### 5. Medya ve Depolama
- `portfolio` entity için upload akışının doğrulanması.
- R2 object key yapısının düzenli kalması.
- Silinen portfolyo öğeleri için R2 cleanup davranışının korunması.
- İleride ek görsel desteği gelirse veri modeli ve upload akışının genişletilebilir kalması.

### 6. Yetki ve Güvenlik
- Sadece ilgili hizmet verenin kendi portfolyosunu düzenleyebilmesi.
- Herkese açık okuma politikasının korunması.
- Upload ve delete işlemlerinin RLS ve repository katmanında doğru sınırlandırılması.
- Admin panelinin gerektiğinde içerik denetimi yapabilmesi.

## Uygulama Aşamaları

### Faz 1 - Tasarım ve Veri Kararı
- Portfolyo öğesi yapısı netleştirilir.
- Başlık, açıklama, kategori ve sıralama kararları verilir.
- Profil ekranında yeni gösterim düzeni belirlenir.
- Boş durum ve hata durumları tasarlanır.

### Faz 2 - Veri Katmanı
- Gerekirse `portfolio_items` şeması güncellenir.
- Repository ve domain modelleri yeni alanları destekleyecek şekilde genişletilir.
- Upload ve delete akışı yeni modele uyarlanır.
- RLS ve gerekli grant’ler kontrol edilir.

### Faz 3 - UI Geliştirme
- Portfolyo ekleme/düzenleme ekranı tamamlanır.
- Profil ekranındaki galeri alanı yeniden düzenlenir.
- Tam ekran görüntüleme veya detay modalı eklenir.
- Boş durum, loading ve hata durumları netleştirilir.

### Faz 4 - Kullanım Kalitesi
- Sıralama ve yeniden düzenleme akışı eklenir.
- Portfolyo öğesi için metadata görünümü eklenir.
- Performans ve görsel yükleme davranışı iyileştirilir.

### Faz 5 - Test ve Doğrulama
- Repository testleri güncellenir.
- Controller testleri genişletilir.
- Profil ekranı için temel widget testleri eklenir.
- Gerçek cihazda medya yükleme ve görüntüleme testi yapılır.

## Teknik Notlar
- Portfolyo şu an `provider_portfolio` feature’ı üzerinden yönetiliyor.
- Medya için R2 signed URL akışı kullanılmaya devam etmeli.
- Aynı görsel için tekrar tekrar metadata oluşturulması önlenmeli.
- Profil ekranındaki çalışma galerisi, `profile_tab_provider_body.dart` içindeki mevcut yerleşime uyumlu kalmalı.

## Başarı Kriterleri
- Hizmet veren portfolyo öğesi ekleyebiliyor, düzenleyebiliyor ve silebiliyor.
- Profilde çalışma galerisi daha okunur ve daha güçlü görünür.
- Müşteri, hizmet verenin örnek işlerini hızlıca anlayabiliyor.
- Medya ve DB tarafında tutarsız kayıt kalmıyor.
- Tüm akışlar test edilebilir ve sürdürülebilir kalıyor.

## Sıra Önerisi
1. Veri modeli ve ekran kapsamını netleştir.
2. Portfolyo öğesi düzenleme akışını iyileştir.
3. Profilde galeri sunumunu büyüt.
4. Sıralama ve tam ekran görüntüleme ekle.
5. Testleri ve cleanup davranışını tamamla.

