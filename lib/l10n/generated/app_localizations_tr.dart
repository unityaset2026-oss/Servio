// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Servio';

  @override
  String get appSettings => 'Uygulama';

  @override
  String get language => 'Dil';

  @override
  String get selectLanguage => 'Dil seçimi';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'English';

  @override
  String get languageUpdated => 'Dil tercihi güncellendi.';

  @override
  String get languageUpdateFailed => 'Dil tercihi güncellenemedi.';

  @override
  String get welcomeToServio => 'Servio\'ya\nhoş geldiniz';

  @override
  String get chooseAccountTypeSubtitle =>
      'Size en uygun deneyimi hazırlayabilmemiz için\nhesap tipinizi seçin.';

  @override
  String get chooseAccountTypeTitle => 'Hesap Tipi Seçin';

  @override
  String get individualUser => 'Bireysel Kullanıcı';

  @override
  String get individualUserDescription =>
      'Ev, araç, elektronik, tesisat ve günlük teknik servis ihtiyaçlarım için hizmet almak istiyorum.';

  @override
  String get serviceProvider => 'Hizmet Veren';

  @override
  String get serviceProviderDescription =>
      'Servio üzerinden talep almak, teklif vermek ve hizmet sunmak istiyorum.';

  @override
  String get kvkkConsent =>
      'KVKK Aydınlatma Metni\'ni okudum ve kabul ediyorum';

  @override
  String get userAgreementConsent => 'Kullanıcı Sözleşmesi\'ni kabul ediyorum';

  @override
  String get continueAction => 'Devam Et';

  @override
  String get completeProfileTitle => 'Profilini Tamamla';

  @override
  String get completeProfileSubtitle =>
      'Size en uygun hizmetleri sunabilmemiz için\nbilgilerinizi tamamlayın.';

  @override
  String get personalInfo => 'Kişisel Bilgiler';

  @override
  String get fullName => 'Ad Soyad';

  @override
  String get fullNameHint => 'Adınız Soyadınız';

  @override
  String get fullNameValidationLabel => 'Ad soyad';

  @override
  String get phone => 'Telefon';

  @override
  String get phoneHint => '5XX XXX XX XX';

  @override
  String get email => 'E-posta';

  @override
  String get emailHint => 'ornek@email.com';

  @override
  String get addressAndLocation => 'Adres & Konum';

  @override
  String get preferredServiceAreas => 'Tercih ettiğiniz hizmet alanları';

  @override
  String get preferredServiceAreasDescription =>
      'İlgilendiğiniz kategorileri seçerek size özel teklifler alabilirsiniz.';

  @override
  String get noServiceAreasFound => 'Gösterilecek hizmet alanı bulunamadı.';

  @override
  String get categoriesLoadFailed =>
      'Kategoriler yüklenemedi. Daha sonra tekrar deneyin.';

  @override
  String get saveProfile => 'Profili Kaydet';

  @override
  String get laterAction => 'Daha Sonra';

  @override
  String get basicInfo => 'Temel Bilgiler';

  @override
  String get providerBasicInfoSubtitle =>
      'Müşterilerinize güven vermek için profilinizi eksiksiz doldurun.';

  @override
  String get profilePhoto => 'Profil Fotoğrafı';

  @override
  String get profilePhotoHelp =>
      'Net, aydınlık ve profesyonel bir fotoğraf yükleyin.';

  @override
  String get maxPhotoSize => 'Maksimum 5MB (JPG, PNG)';

  @override
  String get changePhoto => 'Fotoğrafı Değiştir';

  @override
  String get uploadPhoto => 'Fotoğraf Yükle';

  @override
  String get identityInfo => 'Kimlik Bilgileri';

  @override
  String get fullNameOrCompany => 'Ad Soyad veya Firma Adı';

  @override
  String get fullNameOrCompanyHint => 'Örn: Ahmet Yılmaz veya ABC Tesisat';

  @override
  String get professionalTitle => 'Unvan';

  @override
  String get professionalTitleHint => 'Örn: Kombi Ustası, Çekici';

  @override
  String get professionalTitleValidationLabel => 'Unvan';

  @override
  String get experienceYears => 'Tecrübe (Yıl)';

  @override
  String get experienceYearsHint => 'Örn: 5';

  @override
  String get experienceYearsIntegerError => 'Tecrübe yılı tam sayı olmalıdır';

  @override
  String get experienceYearsNegativeError => 'Tecrübe yılı negatif olamaz';

  @override
  String get shortDescription => 'Kısa Tanıtım / Açıklama';

  @override
  String get shortDescriptionHint =>
      'Kendinizden, uzmanlık alanlarınızdan ve sunduğunuz hizmetlerden kısaca bahsedin.';

  @override
  String get descriptionMaxLengthError =>
      'Açıklama en fazla 500 karakter olabilir';

  @override
  String get serviceAreasAndRegion => 'Hizmet Alanları\nve Bölge';

  @override
  String get providerServiceAreasSubtitle =>
      'Müşterilerin size ulaşabilmesi için uzmanlık alanlarınızı ve hizmet verdiğiniz bölgeleri belirleyin.';

  @override
  String get serviceAreas => 'Hizmet Alanları';

  @override
  String get multipleSelectionHint => 'Birden fazla alan seçebilirsiniz.';

  @override
  String get serviceRegion => 'Hizmet Bölgesi';

  @override
  String get serviceCityLoadFailed => 'Hizmet şehri listesi yüklenemedi.';

  @override
  String get serviceCity => 'Hizmet Şehri';

  @override
  String get serviceCitiesLoadFailed =>
      'Hizmet şehirleri yüklenemedi. Daha sonra tekrar deneyin.';

  @override
  String get serviceDistricts => 'Hizmet İlçeleri';

  @override
  String serviceDistrictsWithCount(Object count) {
    return 'Hizmet İlçeleri ($count)';
  }

  @override
  String get serviceDistrictsDescription =>
      'Hizmet verdiğiniz ilçeleri seçin. Birden fazla seçebilirsiniz.';

  @override
  String get searchDistrictHint => 'İlçe ara...';

  @override
  String get noActiveServiceRegionForCity =>
      'Bu şehir için aktif hizmet bölgesi bulunamadı.';

  @override
  String get serviceRegionsLoadFailed =>
      'Hizmet bölgeleri yüklenemedi. Daha sonra tekrar deneyin.';

  @override
  String get emergencyServiceStatus => 'Acil Hizmet Durumu';

  @override
  String get emergencyServiceEnabled => 'Acil Hizmet Veriyorum';

  @override
  String get emergencyServiceDisabled => 'Acil Hizmet Vermiyorum';

  @override
  String get emergencyServiceQuestion =>
      'Acil durumlarda 7/24 hizmet veriyor musunuz?';

  @override
  String get emergencyServiceRadius => 'Acil Hizmet Yarıçapı';

  @override
  String get backAction => 'Geri';

  @override
  String get serviceAreaRequired => 'En az bir hizmet alanı seçiniz';

  @override
  String get serviceCityRequired => 'Hizmet şehri seçiniz';

  @override
  String get serviceDistrictRequired => 'En az bir hizmet ilçesi seçiniz';

  @override
  String stepCounter(Object currentStep, Object totalSteps) {
    return 'Adım $currentStep / $totalSteps';
  }

  @override
  String get documentsUploadTitle => 'Belge ve Evrak\nYükleme';

  @override
  String get documentsUploadSubtitle =>
      'Profesyonel hesabınızı doğrulamak için gerekli belgeleri yükleyin.';

  @override
  String get documentsReadabilityNotice =>
      'Belgelerinizin aslına uygun ve okunabilir olduğundan emin olun. Onay süreci genellikle 24 saat sürmektedir.';

  @override
  String get profileInfoLoadFailedRefresh =>
      'Profil bilgileri yüklenemedi. Lütfen sayfayı yenileyin.';

  @override
  String get documentTypesLoadFailed => 'Belge türleri yüklenemedi.';

  @override
  String get documentTypesLoadFailedRetry =>
      'Belge türleri yüklenemedi. Daha sonra tekrar deneyin.';

  @override
  String get optionalLabel => 'İsteğe Bağlı';

  @override
  String get documentNotUploaded => 'Yüklenmedi';

  @override
  String get documentUploaded => 'Yüklendi';

  @override
  String get documentApproved => 'Onaylandı';

  @override
  String get documentRejected => 'Reddedildi';

  @override
  String get paymentBankInfoTitle => 'Ödeme ve Banka\nBilgileri';

  @override
  String get paymentBankInfoSubtitle =>
      'Başvuruyu tamamlamak için ödeme bilgilerinizi girin.';

  @override
  String get bankAccountInfo => 'Banka Hesap Bilgileri';

  @override
  String get accountHolderName => 'Hesap Sahibi Adı Soyadı';

  @override
  String get accountHolderNameValidationLabel => 'Hesap sahibi adı';

  @override
  String get paymentInfoUsageNotice =>
      'Bu bilgiler ödeme ve doğrulama akışında kullanılacaktır.';

  @override
  String get ibanNumber => 'IBAN Numarası';

  @override
  String get ibanHint => 'TR00 0000 0000 0000 0000 0000 00';

  @override
  String get identityOrTaxNumber => 'TCKN veya Vergi Numarası';

  @override
  String get identityOrTaxNumberHint => '11 Haneli TCKN veya Vergi No';

  @override
  String get identityOrTaxNumberRequired =>
      'TCKN veya vergi numarası zorunludur';

  @override
  String get identityOrTaxNumberLengthError =>
      'TCKN 11 haneli, vergi numarası 10 haneli olmalıdır';

  @override
  String get iyzicoVerificationNotice =>
      'Ödeme ve alt işletme bilgileri bu başvurudan sonra Iyzico tarafında ayrıca doğrulanacaktır.';

  @override
  String get submitApplication => 'Başvuruyu Gönder';

  @override
  String get goToApplicationStatus => 'Başvuru Durumuna Git';

  @override
  String get applicationReceived => 'Başvurunuz alındı';

  @override
  String get applicationReceivedDescription =>
      'Bilgileriniz inceleme kuyruğuna eklendi. Süreç tamamlandığında hesabınızın durumu güncellenecek.';

  @override
  String get reviewStarted => 'İnceleme başladı';

  @override
  String get reviewStartedDescription =>
      'Evraklar ve profil bilgileri kontrol ediliyor.';

  @override
  String get estimatedTime => 'Tahmini süre';

  @override
  String get estimatedReviewTimeDescription =>
      'Ortalama değerlendirme süresi 24-48 saattir.';

  @override
  String get youWillBeNotified => 'Bildirim alacaksınız';

  @override
  String get youWillBeNotifiedDescription =>
      'Onaylandığında hizmet vermeye başlayabilirsiniz.';

  @override
  String get startProvidingService => 'Hizmet Vermeye Başla';

  @override
  String get updateApplication => 'Başvuruyu Güncelle';

  @override
  String get contactSupport => 'Destekle İletişime Geç';

  @override
  String get backToHome => 'Ana Sayfaya Dön';

  @override
  String get refreshStatus => 'Durumu Yenile';

  @override
  String get applicationStatusCurrent =>
      'Başvuru durumunuz güncel. İnceleme devam ediyor.';

  @override
  String get adminNote => 'Admin Notu';

  @override
  String get applicationPendingTitle => 'Başvurunuz İncelemede';

  @override
  String get applicationPendingDescription =>
      'Bilgileriniz ve evraklarınız admin ekibimiz tarafından inceleniyor. Onay tamamlanmadan teklif verme, acil çağrı kabulü ve public profil görünürlüğü kapalı kalır.';

  @override
  String get applicationPendingBadge =>
      'Ortalama değerlendirme süresi: 24-48 saat';

  @override
  String get applicationApprovedTitle => 'Başvurunuz Onaylandı';

  @override
  String get applicationApprovedDescription =>
      'Hizmet veren hesabınız aktif. Artık uygun talepleri görebilir, teklif verebilir ve hizmet vermeye başlayabilirsiniz.';

  @override
  String get applicationApprovedBadge => 'Hesabınız aktif';

  @override
  String get applicationNeedsRevisionTitle => 'Revizyon Gerekli';

  @override
  String get applicationNeedsRevisionDescription =>
      'Başvurunuzda güncellenmesi gereken bilgiler var. Admin notunu kontrol edip bilgilerinizi düzenleyerek tekrar incelemeye gönderebilirsiniz.';

  @override
  String get applicationNeedsRevisionBadge => 'Güncelleme bekleniyor';

  @override
  String get applicationRejectedTitle => 'Başvuru Reddedildi';

  @override
  String get applicationRejectedDescription =>
      'Başvurunuz onaylanmadı. Yeniden başvuru şu anda mümkün değil.\nAşağıdaki admin notunu inceleyip destek ekibimizle iletişime geçin.';

  @override
  String get applicationRejectedBadge => 'Hizmet veren işlevleri kapalı';

  @override
  String get requests => 'Talepler';

  @override
  String get completed => 'Tamamlanan';

  @override
  String get active => 'Aktif';

  @override
  String get rating => 'Puan';

  @override
  String get jobs => 'İş';

  @override
  String get reviews => 'Yorum';

  @override
  String get review => 'Değerlendirme';

  @override
  String get customerRating => 'Müşteri puanı';

  @override
  String reviewCount(Object count) {
    return '$count yorum';
  }

  @override
  String get noneYet => 'Henüz yok';

  @override
  String get myAccount => 'Hesabım';

  @override
  String get myRequests => 'Taleplerim';

  @override
  String get myPayments => 'Ödemelerim';

  @override
  String get myFavorites => 'Favorilerim';

  @override
  String get srvWallet => 'SRV Cüzdanım';

  @override
  String get notificationSettings => 'Bildirim Ayarları';

  @override
  String get agreements => 'Sözleşmeler';

  @override
  String get helpAndSupport => 'Yardım & Destek';

  @override
  String get editProfile => 'Profili Düzenle';

  @override
  String get deleteAccount => 'Hesabımı Sil';

  @override
  String get logout => 'Çıkış Yap';

  @override
  String get logoutTitle => 'Çıkış yapmak üzeresiniz';

  @override
  String get logoutDescription =>
      'Hesabınızdan çıktığınızda bildirimleriniz ve aktif teklifleriniz etkilenmez. Tekrar giriş yaparak hesabınıza dönebilirsiniz.';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get logoutFailed =>
      'Çıkış yapılırken bir hata oluştu. Tekrar deneyin.';

  @override
  String get deleteAccountTitle => 'Hesabınızı silmek üzeresiniz';

  @override
  String get deleteAccountDescription =>
      'Bu işlem hesabınızı kapatır ve kişisel profil, bildirim, belge ve ödeme bilgilerinizi siler veya anonimleştirir. İşlem geri alınamaz.';

  @override
  String get deleteAccountPermanent => 'Hesabımı Kalıcı Olarak Sil';

  @override
  String get deleteAccountFailed =>
      'Hesap silinirken bir hata oluştu. Tekrar deneyin.';

  @override
  String get ibanNotProvided => 'IBAN belirtilmemiş';

  @override
  String get businessAndExpertise => 'İşletme & Yetkinlik';

  @override
  String get categories => 'Kategoriler';

  @override
  String get categoryNotProvided => 'Kategori belirtilmemiş';

  @override
  String get serviceArea => 'Hizmet Bölgesi';

  @override
  String get locationNotProvided => 'Konum belirtilmemiş';

  @override
  String emergencyServiceRadiusWithKm(Object km) {
    return 'Acil Servis Yarıçapı: $km km';
  }

  @override
  String get emergencyServiceClosed => 'Acil servis kapalı';

  @override
  String get financialInfo => 'Finansal Bilgiler';

  @override
  String get subMerchant => 'Alt Üye İşyeri';

  @override
  String get approved => 'Onaylı';

  @override
  String get underReview => 'İncelemede';

  @override
  String get portfolio => 'Portfolyo';

  @override
  String get srvAndVisibility => 'SRV & Görünürlük';

  @override
  String get promoteMyProfile => 'Profilimi Öne Çıkar';

  @override
  String get myCampaigns => 'Kampanyalarım';

  @override
  String get incomingSrvDiscounts => 'Gelen SRV İndirimleri';

  @override
  String get verifiedProvider => 'Doğrulanmış Usta';

  @override
  String get noApplication => 'Başvuru yok';

  @override
  String get revisionRequired => 'Revizyon gerekli';

  @override
  String get rejected => 'Reddedildi';

  @override
  String get cancelled => 'İptal Edildi';

  @override
  String get serviceStatus => 'Hizmet Durumu';

  @override
  String get availableForRequests => 'Taleplere açıksınız';

  @override
  String get closedForRequests => 'Taleplere kapalısınız';

  @override
  String get pageInPreparation => 'Bu sayfa henüz hazırlanıyor.';

  @override
  String get comingSoon => 'Çok yakında burada!';

  @override
  String get goBack => 'Geri Dön';

  @override
  String get managePortfolio => 'Portfolyoyu Yönet';

  @override
  String get noPortfolioYet => 'Henüz portfolyo eklenmemiş';

  @override
  String get portfolioEmptyDescription =>
      'Yaptığınız işleri görsellerle sergileyerek\nmüşterilerinize güven verin.';

  @override
  String get createPortfolio => 'Portfolyo Oluştur';

  @override
  String get category => 'Kategori';

  @override
  String get providerPhone => 'Usta telefonu';

  @override
  String get callProvider => 'Ustayı ara';

  @override
  String get experience => 'Deneyim';

  @override
  String experienceYearsValue(Object years) {
    return '$years yıl';
  }

  @override
  String get newProvider => 'Yeni başlıyor';

  @override
  String get region => 'Bölge';

  @override
  String get serviceRegions => 'Hizmet Bölgeleri';

  @override
  String get emergencyService => 'Acil Servis';

  @override
  String openWithKm(Object km) {
    return 'Açık ($km km)';
  }

  @override
  String get closed => 'Kapalı';

  @override
  String get openForRequests => 'Taleplere Açık';

  @override
  String get chatStartFailed => 'Sohbet başlatılamadı.';

  @override
  String get sendMessage => 'Mesaj Gönder';

  @override
  String get showOnMap => 'Haritada Gör';

  @override
  String get viewOnMap => 'Haritada Görüntüle';

  @override
  String get phoneAppOpenFailed => 'Telefon uygulaması açılamadı.';

  @override
  String get locationSelected => 'Konum Seçildi';

  @override
  String get selectLocation => 'Konum Seç';

  @override
  String get selectLocationRequired => 'Konum Seç (Zorunlu)';

  @override
  String get tapToChangeLocation => 'Haritadan konumu değiştirmek için dokunun';

  @override
  String get selectLocationFromMap => 'Haritadan konumunuzu seçin';

  @override
  String get saveChanges => 'Değişiklikleri Kaydet';

  @override
  String get profileUpdated => 'Profil güncellendi.';

  @override
  String get preferredCategories => 'Tercih Edilen Kategoriler';

  @override
  String get location => 'Konum';

  @override
  String get chooseYourLocation => 'Konumunu Seç';

  @override
  String get locationServiceDisabled =>
      'Konum servisi kapalı. Lütfen cihaz ayarlarından açınız.';

  @override
  String get locationPermissionDenied =>
      'Konum izni reddedildi. Lütfen ayarlardan izin veriniz.';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Konum izni kalıcı olarak reddedilmiş. Ayarlardan açabilirsiniz.';

  @override
  String locationCouldNotBeRetrieved(Object error) {
    return 'Konum alınamadı: $error';
  }

  @override
  String get addressCouldNotBeRetrieved => 'Adres alınamadı';

  @override
  String get unsavedChangesTitle => 'Değişiklikleri kaydetmediniz';

  @override
  String get unsavedLocationChangesDescription =>
      'Konumu değiştirdiniz. Kaydetmeden çıkmak istediğinize emin misiniz?';

  @override
  String get exitAction => 'Çık';

  @override
  String get confirm => 'Onayla';

  @override
  String get tryAgain => 'Tekrar Dene';

  @override
  String get continueManualSelection => 'Manuel Seçime Devam Et';

  @override
  String get locationDragHint =>
      'Haritaya dokunarak veya iğneyi sürükleyerek konumu değiştirebilirsiniz.';

  @override
  String get useThisLocation => 'Bu Konumu Kullan';

  @override
  String get returnToGpsLocation => 'GPS Konumuna Dön';

  @override
  String get home => 'Anasayfa';

  @override
  String get discover => 'Keşfet';

  @override
  String get myJobs => 'İşlerim';

  @override
  String get appointments => 'Randevu';

  @override
  String get messages => 'Mesajlar';

  @override
  String get profile => 'Profil';

  @override
  String get dashboard => 'Panel';

  @override
  String get offers => 'Teklifler';

  @override
  String get providerReviewRestriction =>
      'Onay tamamlanmadan talep ve teklif işlemleri kapalıdır.';

  @override
  String get pageCouldNotOpen => 'Sayfa açılamadı';

  @override
  String get returnToSafeStart => 'Güvenli başlangıç ekranına dönebilirsiniz.';

  @override
  String get jobNotFound => 'Talep bulunamadı.';

  @override
  String get offerNotFound => 'Teklif bulunamadı.';

  @override
  String get chatNotFound => 'Sohbet bulunamadı.';

  @override
  String get reviewNotFound => 'Değerlendirme bulunamadı.';

  @override
  String get missing => 'Eksik';

  @override
  String approvedCount(Object approvedCount, Object totalCount) {
    return '$approvedCount/$totalCount Onaylı';
  }

  @override
  String get providerProfile => 'Hizmet Veren Profili';

  @override
  String get profileLoadFailed => 'Profil yüklenemedi.';

  @override
  String get providerNotFound => 'Hizmet veren bulunamadı.';

  @override
  String get unnamed => 'İsimsiz';

  @override
  String commentsWithCount(Object count) {
    return 'Yorumlar ($count)';
  }

  @override
  String get noReviewsYet => 'Henüz yorum yapılmamış.';

  @override
  String get user => 'Kullanıcı';

  @override
  String get about => 'Hakkında';

  @override
  String get workGallery => 'Çalışma Galerisi';

  @override
  String get login => 'Giriş Yap';

  @override
  String get loginSubtitle =>
      'Talep oluşturmak ve tekliflerinizi takip etmek için hesabınıza erişin.';

  @override
  String get phoneOrEmail => 'Telefon veya e-posta';

  @override
  String get phoneOrEmailHint => '5XX XXX XX XX veya ornek@servio.com';

  @override
  String get password => 'Şifre';

  @override
  String get passwordHint => 'Şifrenizi girin';

  @override
  String get forgotPassword => 'Şifremi Unuttum';

  @override
  String get noAccountCreate => 'Hesabınız yok mu? Hesap Oluştur';

  @override
  String get createAccount => 'Hesap Oluştur';

  @override
  String get registerSubtitle => 'Servio hesabınızı oluşturun.';

  @override
  String get passwordMinHint => 'En az 8 karakter';

  @override
  String get accountCreatedVerifyEmail =>
      'Hesabınız oluşturuldu. Devam etmek için e-posta doğrulamasını tamamlayın.';

  @override
  String get alreadyHaveAccountLogin => 'Zaten hesabınız var mı? Giriş Yap';

  @override
  String get welcomeHeroLabel =>
      'Doğru hizmet veren, güvenli ödeme, hızlı çözüm';

  @override
  String get welcomeTitle => 'Servio\'ya Hoş Geldiniz';

  @override
  String get welcomeSubtitle =>
      'Bireysel, kurumsal ve acil teknik servis ihtiyaçlarınız için güvenli pazaryeri.';

  @override
  String get splashSubtitle => 'Hizmet ihtiyaçlarınız için güvenli pazaryeri';

  @override
  String get start => 'Başla';

  @override
  String get skip => 'Atla';

  @override
  String get next => 'İleri';

  @override
  String get letsStart => 'Başlayalım';

  @override
  String get onboardingTitle1 => 'Hizmet almak artık';

  @override
  String get onboardingTitleAccent1 => ' daha kolay';

  @override
  String get onboardingDescription1 =>
      'Ev, araç, elektronik ve endüstriyel servis ihtiyaçlarınız için doğru hizmet verene hızlıca ulaşın.';

  @override
  String get onboardingLabel1 => 'Kategorini seç, talebini oluştur';

  @override
  String get onboardingTitle2 => 'Yakındaki hizmet verenlerden';

  @override
  String get onboardingTitleAccent2 => ' teklif alın';

  @override
  String get onboardingDescription2 =>
      'Konumunuza ve ihtiyacınıza uygun doğrulanmış hizmet verenlerden teklifleri karşılaştırın.';

  @override
  String get onboardingLabel2 => 'Yakındaki doğrulanmış hizmet verenler';

  @override
  String get onboardingTitle3 => 'Acil durumlarda';

  @override
  String get onboardingTitleAccent3 => ' hızlı çağrı';

  @override
  String get onboardingDescription3 =>
      'Yol yardım, çekici veya acil teknik müdahale için uygun hizmet verenlere anında bildirim gönderin.';

  @override
  String get onboardingLabel3 => 'Acil servis çağrısı ve canlı konum';

  @override
  String get verifyPhoneTitle => 'Telefonunu Doğrula';

  @override
  String verifyPhoneSubtitle(Object phoneNumber) {
    return '+90 $phoneNumber numarasına gönderilen 6 haneli kodu girin.';
  }

  @override
  String get requestNewCodeAvailable => 'Yeni kod isteyebilirsiniz';

  @override
  String resendCodeWithTime(Object time) {
    return 'Kodu tekrar gönder: $time';
  }

  @override
  String get sendingCode => 'Kod gönderiliyor...';

  @override
  String get resendCode => 'Kodu Tekrar Gönder';

  @override
  String get otpInfo =>
      'Kod hatalıysa süre dolduktan sonra yeni kod isteyebilirsiniz.';

  @override
  String get verify => 'Doğrula';

  @override
  String get changePhoneNumber => 'Telefon numarasını değiştir';

  @override
  String get forgotPasswordSubtitle =>
      'E-posta adresinizi girin, şifre sıfırlama bağlantısını gönderelim.';

  @override
  String get sendResetLink => 'Sıfırlama Bağlantısı Gönder';

  @override
  String get backToLogin => 'Giriş ekranına dön';

  @override
  String get resetLinkSentInfo =>
      'Bağlantı gönderildiğinde gelen kutunuzu ve spam klasörünüzü kontrol edin.';

  @override
  String get newPasswordTitle => 'Yeni Şifre Belirle';

  @override
  String get newPasswordSubtitle =>
      'Hesabınız için güvenli bir şifre oluşturun.';

  @override
  String get newPassword => 'Yeni şifre';

  @override
  String get repeatNewPassword => 'Yeni şifre tekrar';

  @override
  String get weak => 'Zayıf';

  @override
  String get medium => 'Orta';

  @override
  String get strong => 'Güçlü';

  @override
  String get passwordsDoNotMatch => 'Şifreler eşleşmiyor';

  @override
  String get passwordUpdated => 'Şifreniz başarıyla güncellendi';

  @override
  String get updatePassword => 'Şifreyi Güncelle';

  @override
  String get continueByAcceptingPrefix => 'Devam ederek ';

  @override
  String get kvkkClarificationText => 'KVKK Aydınlatma Metni';

  @override
  String get kvkkComingSoon => 'KVKK metni yakında eklenecek';

  @override
  String get andText => ' ve ';

  @override
  String get userAgreement => 'Kullanıcı Sözleşmesi';

  @override
  String get agreementComingSoon => 'Sözleşme yakında eklenecek';

  @override
  String get continueByAcceptingSuffix => '\'ni kabul etmiş olursunuz.';

  @override
  String passwordStrengthLabel(Object label) {
    return 'Şifre gücü: $label';
  }

  @override
  String get passwordRuleHint =>
      'En az 8 karakter, bir harf ve bir rakam içermelidir.';

  @override
  String get loginHint =>
      'Hesabınıza giriş yaparak taleplerinizi ve tekliflerinizi yönetebilirsiniz.';

  @override
  String get activeJobs => 'Aktif İşler';

  @override
  String get recentOffers => 'Son Teklifler';

  @override
  String get nearbyRequests => 'Yakındaki Talepler';

  @override
  String get viewAll => 'Tümünü Gör';

  @override
  String get providerReviewBanner =>
      'Başvurunuz incelemede. Onay tamamlanmadan talep ve teklif işlemleri kapalı kalır.';

  @override
  String get notifications => 'Bildirimler';

  @override
  String get helloNamePrefix => 'Merhaba, ';

  @override
  String get activeJob => 'Aktif iş';

  @override
  String get newRequest => 'Yeni talep';

  @override
  String get noActiveJobs => 'Şu anda aktif işiniz yok.';

  @override
  String get noSuitableRequests => 'Uygun talep bulunmuyor.';

  @override
  String get noOffersYet => 'Henüz teklif vermediniz.';

  @override
  String get budgetNotSpecified => 'Bütçe belirtilmedi';

  @override
  String get offerSent => 'Teklif Verildi';

  @override
  String get offerAccepted => 'Kabul Edildi';

  @override
  String get offerRejected => 'Reddedildi';

  @override
  String get newRequestStatus => 'Yeni Talep';

  @override
  String get receivingOffers => 'Teklif Alıyor';

  @override
  String get inProgress => 'Devam Ediyor';

  @override
  String get emergencyCalls => 'Acil Çağrılar';

  @override
  String emergencyCallCount(Object count) {
    return '$count acil çağrı mevcut';
  }

  @override
  String get nearbyEmergencyRequests => 'Yakındaki acil talepleri gör';

  @override
  String pendingDiscountRequestCount(Object count) {
    return '$count bekleyen indirim talebi';
  }

  @override
  String get noDiscountRequests => 'İndirim talebi bulunmuyor';

  @override
  String activeCampaignCount(Object count) {
    return '$count aktif kampanya';
  }

  @override
  String get createCampaignAttractCustomers =>
      'Kampanya oluşturun, müşteri çekin';
}
