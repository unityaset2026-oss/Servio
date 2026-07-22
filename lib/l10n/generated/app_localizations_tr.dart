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
  String get phoneHint => 'Telefonu ülke koduyla girin';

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
      'Çalışmalarınızı koleksiyonlar halinde düzenleyin.\nHer koleksiyona birden fazla görsel ekleyebilir,\nsürükleyerek sıralayabilirsiniz.';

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
  String get locationPermissionDenied => 'Konum izni verilmedi.';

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
  String get phoneOrEmailHint =>
      'Telefonu ülke koduyla veya e-posta adresinizi girin';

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
    return '$phoneNumber numarasına gönderilen 6 haneli kodu girin.';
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
  String get noOffersYet => 'Henüz teklif gelmedi.';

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

  @override
  String get operationFailed => 'İşlem tamamlanamadı. Lütfen tekrar deneyin.';

  @override
  String get recordNotFound => 'Kayıt bulunamadı.';

  @override
  String get permissionDenied => 'Bu işlem için yetkiniz yok.';

  @override
  String get dataValidationFailed => 'Gönderilen bilgiler doğrulanamadı.';

  @override
  String get databaseError => 'Veritabanı işlemi tamamlanamadı.';

  @override
  String get fileTooLarge => 'Dosya boyutu 10 MB\'dan büyük olamaz';

  @override
  String get analyzingRequest => 'Talep analiz ediliyor...';

  @override
  String get recordingInProgress => 'Kayıt yapılıyor...';

  @override
  String get voiceRequest => 'Sesli Talep Oluştur';

  @override
  String get stop => 'Durdur';

  @override
  String get gpsFetching => 'GPS konumu alınıyor...';

  @override
  String get selectCategory => 'Kategori Seçin';

  @override
  String get categoryUnclear =>
      'Kategori net algılanamadı, lütfen kontrol edin.';

  @override
  String get emergencyHelpArea => 'Hangi alanda acil yardıma ihtiyacınız var?';

  @override
  String get selectCategoryTitle => 'Kategori Seç';

  @override
  String get emergencyHeaderInfo =>
      'Acil servis çağrısı en yakın ustalara anında iletilir. Lütfen doğru konum seçtiğinizden emin olun.';

  @override
  String get sessionNotFound => 'Oturum bulunamadı.';

  @override
  String get sessionExpired =>
      'Oturum süreniz dolmuş. Lütfen tekrar giriş yapın.';

  @override
  String get recordingTooLong =>
      'Ses kaydı çok uzun. Lütfen daha kısa anlatın.';

  @override
  String get tooManyAttempts =>
      'Çok fazla deneme yaptınız. Lütfen biraz bekleyin.';

  @override
  String get voiceAnalysisFailed =>
      'Talep analiz edilemedi. Lütfen manuel doldurun.';

  @override
  String get offerAmount => 'Teklif Tutarı';

  @override
  String get enterValidAmount => 'Lütfen geçerli bir tutar giriniz.';

  @override
  String get jobScopeHint => 'İş kapsamı, dahil olan hizmetler ve notlar...';

  @override
  String get estimatedDuration => 'Tahmini Süre';

  @override
  String get enterValidDuration => 'Geçerli bir süre girin.';

  @override
  String get unit => 'Birim';

  @override
  String get dayUnit => 'gün';

  @override
  String get weekUnit => 'hafta';

  @override
  String get monthUnit => 'ay';

  @override
  String get acceptOffer => 'Kabul Et';

  @override
  String get appointmentScheduled => 'Planlandı';

  @override
  String get appointmentEnRoute => 'Yolda';

  @override
  String get appointmentInProgress => 'Devam Ediyor';

  @override
  String get appointmentCompleted => 'Tamamlandı';

  @override
  String get appointmentCancelled => 'İptal Edildi';

  @override
  String get paymentPending => 'Beklemede';

  @override
  String get paymentPaid => 'Ödendi';

  @override
  String get paymentTransferred => 'Aktarıldı';

  @override
  String get paymentRefunded => 'İade Edildi';

  @override
  String get paymentPartiallyRefunded => 'Kısmen İade Edildi';

  @override
  String get paymentFailed => 'Başarısız';

  @override
  String get paymentInfo => 'Ödeme Bilgisi';

  @override
  String get noPaymentYet => 'Henüz ödeme yapılmadı.';

  @override
  String get paidAmount => 'Ödenen Tutar';

  @override
  String get paymentStatus => 'Ödeme Durumu';

  @override
  String get reviewThanks => 'Değerlendirmeniz için teşekkürler!';

  @override
  String get reviewSubmitFailed => 'Değerlendirme gönderilemedi.';

  @override
  String reviewFor(Object name) {
    return '$name için değerlendirmeniz';
  }

  @override
  String get yourRating => 'Puanınız';

  @override
  String get describeExperience => 'Deneyiminizi kısaca anlatın (opsiyonel)';

  @override
  String get submitReview => 'Değerlendir';

  @override
  String get ratingPoor => 'Kötü';

  @override
  String get ratingFair => 'İdare Eder';

  @override
  String get ratingAverage => 'Ortalama';

  @override
  String get ratingGood => 'İyi';

  @override
  String get ratingExcellent => 'Harika';

  @override
  String get anonymousUser => 'İsimsiz Kullanıcı';

  @override
  String get alreadyReviewed => 'Bu iş için değerlendirmenizi zaten yaptınız.';

  @override
  String get reviewProvider => 'Hizmet vereni değerlendir';

  @override
  String get reviewCustomer => 'Müşteriyi değerlendir';

  @override
  String get couldNotCheck => 'Kontrol edilemedi.';

  @override
  String get deleteCollection => 'Koleksiyonu Sil';

  @override
  String deleteCollectionConfirmation(Object title) {
    return '\"$title\" koleksiyonu ve içindeki tüm görseller kalıcı olarak silinecek. Devam etmek istiyor musunuz?';
  }

  @override
  String get deleteImage => 'Görseli Sil';

  @override
  String get deleteImageConfirmation => 'Bu görsel kalıcı olarak silinecek.';

  @override
  String get delete => 'Sil';

  @override
  String get portfolioTitle => 'Portfolyo';

  @override
  String collectionCountSummary(Object collections, Object images) {
    return '$collections koleksiyon · $images görsel';
  }

  @override
  String get newCollectionButton => 'Yeni Koleksiyon';

  @override
  String get editCollectionTitle => 'Koleksiyonu Düzenle';

  @override
  String get newCollectionTitle => 'Yeni Koleksiyon';

  @override
  String get editCollectionHint => 'Başlık ve açıklamayı güncelleyin';

  @override
  String get newCollectionHint => 'Çalışmanıza bir başlık verin';

  @override
  String get title => 'Başlık';

  @override
  String get titleExample => 'örn. Salon tadilatı';

  @override
  String get descriptionLabel => 'Açıklama';

  @override
  String get optionalShortDescription => 'İsteğe bağlı kısa açıklama';

  @override
  String get titleRequired => 'Başlık zorunludur';

  @override
  String get updateButton => 'Güncelle';

  @override
  String get createCollectionButton => 'Koleksiyon Oluştur';

  @override
  String imageCounter(Object count) {
    return '$count görsel';
  }

  @override
  String imageNumber(Object number) {
    return 'Görsel $number';
  }

  @override
  String orderFormat(Object current, Object total) {
    return 'Sıra: $current/$total';
  }

  @override
  String get uploading => 'Yükleniyor...';

  @override
  String get addImageButton => 'Görsel Ekle';

  @override
  String get creatingYourPortfolio => 'Portfolyonuzu oluşturun';

  @override
  String get createFirstCollection => 'İlk Koleksiyonu Oluştur';

  @override
  String get markAllAsRead => 'Tümünü okundu yap';

  @override
  String get notificationsLoadFailed => 'Bildirimler yüklenemedi';

  @override
  String get noNotificationsYet => 'Henüz bildiriminiz yok.';

  @override
  String get urgentLabel => 'ACİL';

  @override
  String get featuredLabel => 'Öne Çıkan';

  @override
  String get promotionActive => 'Aktif';

  @override
  String get promotionExpired => 'Süresi Doldu';

  @override
  String get promotionCancelled => 'İptal Edildi';

  @override
  String get promotionUnderReview => 'İncelemede';

  @override
  String get txnApproved => 'Onaylandı';

  @override
  String get txnPending => 'Bekliyor';

  @override
  String get txnUnderReview => 'İncelemede';

  @override
  String get txnCancelled => 'İptal Edildi';

  @override
  String get txnRefunded => 'İade Edildi';

  @override
  String get txnTypeServiceReward => 'Hizmet Ödülü';

  @override
  String get txnTypeSatisfactionBonus => 'Memnuniyet Bonusu';

  @override
  String get txnTypeDissatisfactionPenalty => 'Memnuniyetsizlik Cezası';

  @override
  String get txnTypeDiscountHold => 'İndirim Transfer Beklemede';

  @override
  String get txnTypeDiscountRelease => 'İndirim Transfer Aktarıldı';

  @override
  String get txnTypeDiscountRefund => 'İndirim Transfer İade';

  @override
  String get txnTypeAdSpend => 'Reklam Harcaması';

  @override
  String get txnTypeCampaignBoost => 'Kampanya Öne Çıkarma';

  @override
  String get txnTypeRefund => 'İade';

  @override
  String get txnTypeAdminAdjustment => 'Admin Düzenlemesi';

  @override
  String get campaigns => 'Kampanyalar';

  @override
  String get featuredCampaigns => 'Öne Çıkan Kampanyalar';

  @override
  String get allCampaigns => 'Tüm Kampanyalar';

  @override
  String get campaignNotFound => 'Kampanya bulunamadı.';

  @override
  String get noActiveCampaign => 'Şu anda aktif kampanya bulunmuyor.';

  @override
  String get campaignDates => 'Kampanya Tarihleri';

  @override
  String get cityLabel => 'Şehir';

  @override
  String get serviceRegionsLabel => 'Hizmet Bölgeleri';

  @override
  String get createRequestWithCampaign => 'Bu kampanyayla talep oluştur';

  @override
  String get campaignImage => 'Kampanya Görseli';

  @override
  String get campaignConditions => 'Kampanya Şartları';

  @override
  String get serviceProviderLabel => 'Hizmet Veren';

  @override
  String get goToProfile => 'Profile Git';

  @override
  String get allLabel => 'Tümü';

  @override
  String discountPercent(Object rate) {
    return '%$rate İndirim';
  }

  @override
  String get createCampaign => 'Kampanya Oluştur';

  @override
  String get editCampaign => 'Düzenle';

  @override
  String get addImage => 'Görsel ekle';

  @override
  String get changeImage => 'Görsel değiştir';

  @override
  String get currentImage => 'Mevcut Görsel';

  @override
  String get campaignTitle => 'Kampanya Başlığı';

  @override
  String get discountRate => 'İndirim Oranı';

  @override
  String get startDate => 'Başlangıç Tarihi';

  @override
  String get endDate => 'Bitiş Tarihi';

  @override
  String get publishCampaign => 'Kampanyayı Yayınla';

  @override
  String get saveButton => 'Kaydet';

  @override
  String get noneSelected => 'Seçilmedi';

  @override
  String get selectDates => 'Lütfen başlangıç ve bitiş tarihlerini seçin.';

  @override
  String get campaignCreated => 'Kampanyanız başarıyla oluşturuldu.';

  @override
  String get campaignCreatedImageError =>
      'Kampanya oluşturuldu, görsel yüklenemedi';

  @override
  String get campaignUpdated => 'Kampanya güncellendi.';

  @override
  String get campaignPaused => 'Kampanya duraklatıldı.';

  @override
  String get campaignBoosted => 'Kampanya öne çıkarıldı.';

  @override
  String get noCampaignsYet => 'Henüz kampanyanız yok';

  @override
  String get createCampaignHint =>
      'SRV puanlarınızla kampanya oluşturun, müşteri çekin.';

  @override
  String get editButton => 'Düzenle';

  @override
  String get pauseButton => 'Duraklat';

  @override
  String get boostButton => 'Öne Çıkar';

  @override
  String get howManyDaysBoost => 'Kaç gün öne çıkarmak istersiniz?';

  @override
  String get days => 'gün';

  @override
  String get profilePromotion => 'Profil Öne Çıkarma';

  @override
  String get startPromotion => 'Öne Çıkmayı Başlat';

  @override
  String get promotionStarted => 'Öne Çıkarma Başlatıldı!';

  @override
  String get profileCurrentlyPromoted =>
      'Profiliniz şu anda öne çıkarılmış durumda.';

  @override
  String get ok => 'Tamam';

  @override
  String get srvBalance => 'SRV Bakiyeniz';

  @override
  String get available => 'Mevcut';

  @override
  String get srvRate => '20 SRV = 1 günlük profil öne çıkarma';

  @override
  String get promotionBenefit1 => 'Kategori sayfasında üst sıralarda görünün';

  @override
  String get promotionBenefit2 => 'Şehir bazlı listede öne çıkın';

  @override
  String get promotionBenefit3 => 'Profilinizde öne çıkan rozeti görünsün';

  @override
  String get advantages => 'Avantajlar';

  @override
  String get activePromotion => 'Aktif Öne Çıkarma';

  @override
  String get promotionPackage => 'Paket';

  @override
  String get promotionAmount => 'Tutar';

  @override
  String get irreversibleAction => 'Bu işlem geri alınamaz.';

  @override
  String get promotionHistory => 'Geçmiş Öne Çıkmalar';

  @override
  String get historyEmpty => 'Geçmiş öne çıkarma bulunmuyor.';

  @override
  String get noPromotionYet => 'Henüz öne çıkarma yok';

  @override
  String get promotionHint =>
      'SRV puanlarınızla profilinizi öne çıkarın, daha fazla müşteriye ulaşın.';

  @override
  String hoursLeft(Object hours) {
    return '$hours saat kaldı';
  }

  @override
  String daysHoursLeft(Object days, Object hours) {
    return '$days gün $hours saat kaldı';
  }

  @override
  String get noIncomingDiscounts =>
      'Henüz gelen bir SRV indirim talebi bulunmuyor.';

  @override
  String get customerLabel => 'Müşteri';

  @override
  String requestLabel(Object title) {
    return 'Talep: $title';
  }

  @override
  String srvDiscountAmount(Object points, Object rate) {
    return '$points SRV = %$rate indirim';
  }

  @override
  String get waitingAcceptance => 'Hizmet tamamlanınca aktarılacak';

  @override
  String get refundedStatus => 'İade edildi';

  @override
  String get acceptButton => 'Kabul Et';

  @override
  String get rejectButton => 'Reddet';

  @override
  String get serviceCompletion => 'Hizmet Onayı';

  @override
  String get confirming => 'Onaylanıyor...';

  @override
  String get jobSummary => 'İş Özeti';

  @override
  String get serviceCompletedMessage =>
      'Hizmet tamamlandı. Lütfen memnuniyet durumunuzu belirtin.';

  @override
  String get serviceConfirmed => 'Hizmet Onaylandı';

  @override
  String congratulationsPoints(Object earned) {
    return 'Tebrikler! $earned SRV Puan kazandınız.';
  }

  @override
  String totalSrvBalance(Object total) {
    return 'Toplam SRV Bakiyeniz: $total';
  }

  @override
  String get serviceEarnSrv =>
      'Hizmeti doğruladığınızda 10 SRV Puan kazanırsınız.';

  @override
  String get satisfied => 'Memnun kaldım';

  @override
  String get satisfiedDesc => 'Hizmetten memnun kaldım.';

  @override
  String get providerEarnSrv => 'Hizmet veren +5 SRV kazanır';

  @override
  String get neutral => 'Orta / Kararsızım';

  @override
  String get neutralDesc => 'Hizmet orta seviyedeydi.';

  @override
  String get providerNoSrv => 'Hizmet veren 0 SRV kazanır';

  @override
  String get dissatisfied => 'Memnun kalmadım';

  @override
  String get dissatisfiedDesc => 'Hizmetten memnun kalmadım.';

  @override
  String get providerLoseSrv => 'Hizmet veren -5 SRV kaybeder';

  @override
  String get reportIssue => 'Sorun Bildir';

  @override
  String get reportIssueDesc =>
      'Yaşadığınız sorunu destek ekibimize bildirmek için iletişime geçebilirsiniz. Bildirdiğiniz sorun incelenecek ve size dönüş yapılacaktır.';

  @override
  String get close => 'Kapat';

  @override
  String get issueReported => 'Destek ekibine bildirim gönderildi.';

  @override
  String get report => 'Bildir';

  @override
  String get discountRequest => 'SRV ile İndirim';

  @override
  String get discountRequestSent => 'İndirim talebiniz başarıyla gönderildi.';

  @override
  String get requestDiscount => 'İndirim Talep Et';

  @override
  String discountRequiredInfo(Object balance) {
    return 'İndirim talebi için 40 SRV gerekir. Mevcut bakiyeniz: $balance SRV.';
  }

  @override
  String get offerDetail => 'Teklif Detayı';

  @override
  String get sendSrvGetDiscount => '40 SRV gönder, %10 indirim kazan';

  @override
  String get selectedOfferDiscount => 'Seçili teklif için %10 indirim';

  @override
  String get srvHoldInfo =>
      '40 SRV Puanınız beklemeye alınır, hizmet veren kabul ederse hizmet tamamlandığında aktarılır.';

  @override
  String get loyaltyStatus => 'Sadakat Durumum';

  @override
  String get loyaltyLoadFailed => 'Sadakat bilgisi yüklenemedi.';

  @override
  String get noLoyaltyRecord => 'Henüz bir sadakat kaydınız bulunmuyor.';

  @override
  String get loyaltyDescription =>
      'Aynı hizmet verenden 6 hizmet aldığınızda bir sonraki hizmetinizde %10 indirim kazanırsınız.';

  @override
  String get noActiveLoyalty => 'Aktif sadakat kaydınız bulunmuyor.';

  @override
  String get loyaltyDetail => 'Sadakat Detayı';

  @override
  String get loyaltyProgram => 'Sadakat Programı';

  @override
  String get loyaltyProgress => 'Sadakat İlerlemesi';

  @override
  String completedServices(Object completed, Object target) {
    return 'Tamamlanan hizmet: $completed/$target';
  }

  @override
  String get rewardUnlocked => 'Ödül Kazandınız!';

  @override
  String get rewardDescription => 'Kazandığınız hak: 6. hizmette %10 indirim';

  @override
  String get rewardValid => 'Bir sonraki hizmet talebinizde geçerlidir.';

  @override
  String get rewardLocked => 'Ödül Henüz Kilitli';

  @override
  String rewardLockedDesc(Object target) {
    return '$target hizmet tamamladığınızda %10 indirim hakkı kazanacaksınız.';
  }

  @override
  String remainingServices(Object remaining) {
    return 'Kalan: $remaining hizmet';
  }

  @override
  String get howLoyaltyWorks => 'Sadakat Programı Nasıl Çalışır?';

  @override
  String get loyaltyStep1 => 'Aynı hizmet verenden hizmet almaya devam edin.';

  @override
  String get loyaltyStep2 =>
      '5 hizmet tamamlandığında %10 indirim hakkı kazanın.';

  @override
  String get loyaltyStep3 => 'Hakkınızı bir sonraki teklifte kullanın.';

  @override
  String get loyaltyStep4 =>
      'Döngü yeniden başlar, sadakat ödülleri süreklidir.';

  @override
  String get loyaltyDiscountInfo =>
      'Sadakat indiriminiz, bu hizmet verenden aldiginiz tekliflerde otomatik olarak gorunur. Teklif detayinda \"Sadakat Indirimini Kullan\" secenegi ile uygulayabilirsiniz.';

  @override
  String get transactionHistory => 'SRV Puan Geçmişi';

  @override
  String get transactionHistoryFailed => 'İşlem geçmişi yüklenemedi.';

  @override
  String get noTransactionsYet => 'Henüz bir SRV işleminiz bulunmuyor.';

  @override
  String get walletLoadFailed => 'Cüzdan bilgisi yüklenemedi.';

  @override
  String get noWalletMsg =>
      'Henüz bir SRV cüzdanınız bulunmuyor. Hizmetleriniz tamamlanıp onaylandıkça cüzdanınız aktifleşir.';

  @override
  String get noWalletShortMsg => 'Henüz bir SRV cüzdanınız bulunmuyor.';

  @override
  String get availableSrv => 'Kullanılabilir SRV Puan';

  @override
  String get spent => 'Harcanan';

  @override
  String get frozen => 'Dondurulan';

  @override
  String get sentSpent => 'Gönderilen / Harcanan';

  @override
  String get pointsHistory => 'Puan Geçmişi';

  @override
  String get loyaltyStatusNav => 'Sadakat Durumum';

  @override
  String get mySrvWallet => 'SRV Cüzdanım';

  @override
  String get goToOffers => 'Tekliflerime Git';

  @override
  String get promotionStartFailed => 'Öne çıkarma başlatılamadı';

  @override
  String get requestSendFailed => 'Talep gönderilemedi';

  @override
  String get loyaltyDiscountFailed => 'Sadakat indirimi uygulanamadı';

  @override
  String get campaignCreateFailed => 'Kampanya oluşturulamadı';

  @override
  String get campaignUpdateFailed => 'Kampanya güncellenemedi';

  @override
  String get campaignPauseFailed => 'Kampanya duraklatılamadı';

  @override
  String get campaignBoostFailed => 'Kampanya öne çıkarılamadı';

  @override
  String get imageUploadFailed => 'Görsel yüklenemedi';

  @override
  String get srvWalletNav => 'SRV Cüzdanım';

  @override
  String get srvTransactionsNav => 'SRV Puan Geçmişi';

  @override
  String get selectCategoryPrompt => 'Kategori seçin';

  @override
  String get fileTypeRestriction => 'Sadece JPEG, PNG ve WEBP kabul edilir.';

  @override
  String offerNumber(Object offerId) {
    return 'Teklif No: $offerId';
  }

  @override
  String jobNumber(Object jobId) {
    return 'İş No: $jobId';
  }

  @override
  String get providerEarnSrvBonus => 'Hizmet veren +5 SRV kazanır';

  @override
  String get messageFromOtpError => 'Ses kaydı durdurulamadı';

  @override
  String get messageFromLocationUpdateError => 'Konum güncellenemedi';

  @override
  String get messageFromLiveLocationError => 'Canlı konum hatası';

  @override
  String get recordingStartFailed => 'Ses kaydı başlatılamadı';

  @override
  String get recordingStopFailed => 'Ses kaydı durdurulamadı';

  @override
  String get recordingFetchFailed =>
      'Ses kaydı alınamadı. Lütfen tekrar deneyin.';

  @override
  String get microphoneRequired =>
      'Mikrofon izni olmadan sesli talep oluşturulamaz.';

  @override
  String get emergencyCallFailed => 'Acil çağrı oluşturulamadı';

  @override
  String validationRequired(Object label) {
    return '$label zorunludur';
  }

  @override
  String validationMinLength(Object label, Object min) {
    return '$label en az $min karakter olmalıdır';
  }

  @override
  String validationMaxLength(Object label, Object max) {
    return '$label en fazla $max karakter olabilir';
  }

  @override
  String get validationPhone =>
      'Geçerli bir telefon numarası giriniz. Türkiye dışı numaralarda ülke kodu kullanın.';

  @override
  String get validationEmail => 'Geçerli bir e-posta adresi giriniz';

  @override
  String get validationPasswordRequired => 'Şifre zorunludur';

  @override
  String get validationPasswordMinLength => 'Şifre en az 8 karakter olmalıdır';

  @override
  String get validationPasswordLetter => 'Şifre en az bir harf içermelidir';

  @override
  String get validationPasswordDigit => 'Şifre en az bir rakam içermelidir';

  @override
  String get validationTcknLength => 'TC Kimlik Numarası 11 haneli olmalıdır';

  @override
  String get validationTcknInvalid => 'Geçerli bir TC Kimlik Numarası giriniz';

  @override
  String get validationIbanFormat =>
      'Geçerli bir IBAN giriniz (TR ile başlamalı, 26 haneli)';

  @override
  String get validationIbanInvalid => 'Geçerli bir IBAN giriniz';

  @override
  String get validationTaxNumberLength => 'Vergi numarası 10 haneli olmalıdır';

  @override
  String get validationTaxNumberInvalid => 'Geçerli bir vergi numarası giriniz';

  @override
  String validationNumber(Object label) {
    return '$label geçerli bir sayı olmalıdır';
  }

  @override
  String validationPositive(Object label) {
    return '$label sıfırdan büyük olmalıdır';
  }

  @override
  String validationMin(Object label, Object min) {
    return '$label en az $min olmalıdır';
  }

  @override
  String validationMax(Object label, Object max) {
    return '$label en fazla $max olabilir';
  }

  @override
  String validationInteger(Object label) {
    return '$label tam sayı olmalıdır';
  }

  @override
  String get validationRatingNumber => 'Puan geçerli bir sayı olmalıdır';

  @override
  String get validationRatingRange => 'Puan 1 ile 5 arasında olmalıdır';

  @override
  String validationFutureDate(Object label) {
    return '$label bugünden sonraki bir tarih olmalıdır';
  }

  @override
  String get validationBudgetRange =>
      'Minimum bütçe maksimum bütçeden büyük olamaz';

  @override
  String daysLeftShort(Object days, Object hours) {
    return '$days gün $hours saat kaldı';
  }

  @override
  String hoursLeftShort(Object hours) {
    return '$hours saat kaldı';
  }

  @override
  String get campaignRemovedOrExpired =>
      'Bu kampanya kaldırılmış veya süresi dolmuş olabilir.';

  @override
  String get promotionHistoryTitle => 'Geçmiş Öne Çıkmalar';

  @override
  String get noPromotionHistory => 'Geçmiş öne çıkarma bulunmuyor.';

  @override
  String get noTransactionsFound => 'Henüz bir SRV işleminiz bulunmuyor.';

  @override
  String get noLoyaltyRecordFound => 'Henüz bir sadakat kaydınız bulunmuyor.';

  @override
  String get promotionError => 'Bir hata oluştu';

  @override
  String balanceLoadFailed(Object err) {
    return 'Bakiye yüklenemedi: $err';
  }

  @override
  String get discountRequestSuccess =>
      'İndirim talebiniz başarıyla gönderildi.';

  @override
  String get loyaltyInfoLoadFailed => 'Sadakat bilgisi yüklenemedi.';

  @override
  String get waitingLabel => 'Beklemede';

  @override
  String get today => 'Bugün';

  @override
  String get yesterday => 'Dün';

  @override
  String get sendImage => 'Görsel ekle';

  @override
  String get writeMessage => 'Mesaj yazın...';

  @override
  String get imageLoadFailed => 'Görsel yüklenemedi';

  @override
  String get editMessage => 'Düzenle';

  @override
  String get deleteMessage => 'Mesajı Sil';

  @override
  String get deleteMessageConfirm =>
      'Bu mesaj silinecek. Bu işlem geri alınamaz.';

  @override
  String get editedSuffix => 'düzenlendi ';

  @override
  String get locationUnavailable => 'Konum açılamadı.';

  @override
  String get locationShared => 'Konum paylaşıldı';

  @override
  String get openInMap => 'Haritada aç';

  @override
  String get noMessagesYet => 'Henüz mesaj yok.';

  @override
  String get sendFirstMessage => 'İlk mesajı göndererek detayları netleştirin.';

  @override
  String get conversationEmptyProvider =>
      'Kabul edilen işlerinizde müşterilerle buradan yazışabilirsiniz.';

  @override
  String get conversationEmptyCustomer =>
      'Teklif kabul edildiğinde sohbetler burada görünür.';

  @override
  String get noConversationsYet => 'Henüz mesajlaşmanız bulunmuyor.';

  @override
  String get removeConversation =>
      'Bu sohbet mesajlar listenizden kaldırılacak.';

  @override
  String get searchMessageOrPerson => 'Mesaj veya kişi ara...';

  @override
  String get noResultsFound => 'Sonuç bulunamadı.';

  @override
  String get unknownUser => 'Bilinmeyen Kullanıcı';

  @override
  String get messageFromChat => 'Sohbet başlatılamadı.';

  @override
  String get appointmentNotCreated => 'Henüz randevu oluşturulmadı.';

  @override
  String get appointmentAfterApproval =>
      'Randevu müşteri onayı sonrası görünür.';

  @override
  String get jobInfoNotFound => 'İş bilgisi bulunamadı.';

  @override
  String get offerInfoNotFound => 'Teklif bilgisi bulunamadı.';

  @override
  String get locationInfoNotFound => 'Konum bilgisi bulunamadı.';

  @override
  String get chatLoadFailed => 'Sohbet bilgisi yüklenemedi.';

  @override
  String get customer => 'Müşteri';

  @override
  String get customerPhone => 'Müşteri telefonu';

  @override
  String get noCustomerReviews => 'Bu müşteri için henüz yorum yok.';

  @override
  String get customerReviewsFailed => 'Müşteri yorumları yüklenemedi.';

  @override
  String get profileInfoNotFound => 'Profil bilgisi bulunamadı.';

  @override
  String get customerInfoNotLoaded => 'Müşteri bilgisi henüz yüklenmedi.';

  @override
  String get messageProvider => 'Ustaya Mesaj At';

  @override
  String get messageCustomer => 'Müşteriye Mesaj At';

  @override
  String get messaging => 'Mesajlaşma';

  @override
  String get opening => 'Açılıyor...';

  @override
  String get messagingFailed => 'Mesajlaşma başlatılamadı.';

  @override
  String get srvDiscountTitle => 'SRV Puan ile İndirim';

  @override
  String get srvDiscountDescription =>
      '40 SRV puanınızla bu hizmetten %10 indirim talep edebilirsiniz.';

  @override
  String get srvDiscountUnavailable =>
      'Bu teklif için indirim talebi şu anda yapılamaz.';

  @override
  String srvDiscountNotEnough(Object balance) {
    return 'İndirim talebi için 40 SRV puan gerekiyor. Bakiyeniz: $balance SRV';
  }

  @override
  String get srvDiscountRequestButton => 'SRV ile İndirim Talep Et';

  @override
  String get discountTransferRelease => 'Hizmet tamamlanınca aktarılacak';

  @override
  String get discountTransferRefund => 'İade edildi';

  @override
  String get offerClosedForOffers => 'Bu talep teklif almaya kapalı.';

  @override
  String get offerNeedApplication =>
      'Teklif verebilmek için başvurunuzun onaylanması gerekiyor.';

  @override
  String get offerCategoryMismatch =>
      'Bu talep hizmet kategorinizle eşleşmiyor.';

  @override
  String get offerProviderInfoNotFound => 'Hizmet veren bilgisi bulunamadı.';

  @override
  String get offerSentSuccessfully => 'Teklifiniz başarıyla gönderildi.';

  @override
  String get providerInfoNotFound => 'Hizmet veren bilgisi bulunamadı.';

  @override
  String get allFilter => 'Tümü';

  @override
  String get cityFilter => 'Şehir';

  @override
  String get cityExample => 'Örn: İstanbul';

  @override
  String get districtFilter => 'İlçe';

  @override
  String get districtExample => 'Örn: Kadıköy';

  @override
  String get sortBy => 'Sıralama';

  @override
  String get sortByRating => 'Puana göre';

  @override
  String get sortByReviews => 'Yorum sayısına göre';

  @override
  String get sortByJobs => 'İş sayısına göre';

  @override
  String get noResultsForFilters => 'Filtrelere uygun sonuç bulunamadı';

  @override
  String get noResultsFoundCatalog => 'Sonuç bulunamadı';

  @override
  String get tryChangingFilters => 'Filtreleri değiştirmeyi deneyin.';

  @override
  String get noProviderFoundForSearch =>
      'Aramanızla ilgili hizmet veren bulunamadı.';

  @override
  String get unnamedProvider => 'İsimsiz';

  @override
  String get removeFromFavorites => 'Favorilerden Çıkar';

  @override
  String get addToFavorites => 'Favorilere Ekle';

  @override
  String get loadingFailed => 'Yüklenemedi';

  @override
  String get providerNotFoundShort => 'Hizmet veren bulunamadı.';

  @override
  String get myFavoriteProviders => 'Favori Ustalarım';

  @override
  String get featureOnlyForCustomers => 'Bu özellik sadece müşteriler içindir.';

  @override
  String get noFavoriteProviders => 'Henüz favori ustanız yok.';

  @override
  String get dragMapToSetLocation =>
      'Harita üzerinde iğneyi sürükleyerek tam konumu seçin.';

  @override
  String get noCategoriesYet => 'Henüz kategori bulunmuyor.';

  @override
  String get categoriesLoadFailedShort => 'Kategoriler yüklenemedi.';

  @override
  String get selectCategoryToContinue => 'Devam etmek için bir kategori seçin.';

  @override
  String get jobDetailsTitle => 'İş Detayları';

  @override
  String get titleField => 'Başlık';

  @override
  String get titleExampleJob => 'Örn: Klima montajı yapılacak';

  @override
  String get descriptionField => 'Açıklama';

  @override
  String get descriptionHintJob =>
      'Sorununuzu veya ihtiyacınızı detaylıca açıklayın...';

  @override
  String get emergencyCallTitle => 'Acil Servis Çağrısı';

  @override
  String get needEmergencyService => 'Acil servise ihtiyacım var';

  @override
  String get emergencyRequestNote =>
      'Acil talepler öne çıkarılır ve daha hızlı yanıt alırsınız.';

  @override
  String get nearbyProviders => 'Yakınındakiler';

  @override
  String get viewAllTitle => 'Tümünü Gör';

  @override
  String get needEmergencyServiceTitle => 'Acil servise mi ihtiyacın var?';

  @override
  String get callNearestProvider => 'Anında en yakın ustayı çağır.';

  @override
  String get noProvidersNearby => 'Yakınınızda hizmet veren bulunmuyor.';

  @override
  String get discoverCampaigns => 'Aktif kampanyaları keşfet, indirim yakala';

  @override
  String get authInvalidCredentials =>
      'E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.';

  @override
  String get authNetworkError =>
      'Bağlantı sorunu oluştu. İnternet bağlantınızı kontrol edip tekrar deneyin.';

  @override
  String get authOtpExpired =>
      'Doğrulama kodunun süresi doldu. Yeni bir kod isteyip tekrar deneyin.';

  @override
  String get authOtpInvalid =>
      'Doğrulama kodu hatalı. Kodu kontrol edip tekrar deneyin.';

  @override
  String get authEmailInUse =>
      'Bu e-posta adresiyle kayıtlı bir hesap bulunuyor. Giriş yapabilir veya şifrenizi sıfırlayabilirsiniz.';

  @override
  String get authPhoneInUse =>
      'Bu telefon numarası zaten kullanımda. Giriş yapmayı deneyin veya farklı bir numara girin.';

  @override
  String get orDivider => 'veya';

  @override
  String get continueWithGoogle => 'Google ile devam et';

  @override
  String get continueWithApple => 'Apple ile devam et';

  @override
  String get phoneMethod => 'Telefon';

  @override
  String get emailMethod => 'E-posta';

  @override
  String get searchProvider => 'Hizmet Veren Ara';

  @override
  String get searchHintCatalog => 'Hizmet veya usta ara...';

  @override
  String get filtersActive => 'Filtreler aktif';

  @override
  String get clearFilters => 'Temizle';

  @override
  String get myWallet => 'SRV Cüzdanım';

  @override
  String get walletEmptyProvider =>
      'Henüz bir SRV cüzdanınız bulunmuyor. Hizmetleriniz tamamlanıp onaylandıkça cüzdanınız aktifleşir.';

  @override
  String get walletEmptyCustomer => 'Henüz bir SRV cüzdanınız bulunmuyor.';

  @override
  String get availableSrvPoints => 'Kullanılabilir SRV Puan';

  @override
  String get frozenLabel => 'Dondurulan';

  @override
  String get sentSpentLabel => 'Gönderilen / Harcanan';

  @override
  String get spentLabel => 'Harcanan';

  @override
  String get pointHistory => 'Puan Geçmişi';

  @override
  String get transactionHistoryLoadFailed => 'İşlem geçmişi yüklenemedi.';

  @override
  String get myLoyaltyStatus => 'Sadakat Durumum';

  @override
  String get noLoyaltyYet => 'Henüz bir sadakat kaydınız bulunmuyor.';

  @override
  String get loyaltyProgramTitle => 'Sadakat Programı';

  @override
  String get rewardEarned => 'Ödül Kazandınız!';

  @override
  String get rewardValidNextService =>
      'Bir sonraki hizmet talebinizde geçerlidir.';

  @override
  String rewardLockedDescription(Object target) {
    return '$target hizmet tamamladığınızda %10 indirim hakkı kazanacaksınız.';
  }

  @override
  String get loyaltyAutoDiscount =>
      'Sadakat indiriminiz, bu hizmet verenden aldığınız tekliflerde otomatik olarak görünür. İndiriminizi kullanmak için ek bir işlem yapmanıza gerek yoktur.';

  @override
  String get promotionTitle => 'Profil Öne Çıkarma';

  @override
  String get boostTitle => 'Öne Çıkma';

  @override
  String boostError(Object err) {
    return 'Bir hata oluştu: $err';
  }

  @override
  String get startBoost => 'Öne Çıkmayı Başlat';

  @override
  String get boostStarted => 'Öne Çıkarma Başlatıldı!';

  @override
  String get boostActiveStatus => 'Profiliniz şu anda öne çıkarılmış durumda.';

  @override
  String boostRemaining(Object days, Object hours, Object minutes) {
    return '$days gün $hours saat $minutes dk kaldı';
  }

  @override
  String boostRemainingShort(Object days, Object hours) {
    return '$days gün $hours saat kaldı';
  }

  @override
  String get okAction => 'Tamam';

  @override
  String get srvBalanceTitle => 'SRV Bakiyeniz';

  @override
  String get currentStatus => 'Mevcut';

  @override
  String get packageTitle => '20 SRV = 1 günlük profil öne çıkarma';

  @override
  String get benefitsTitle => 'Avantajlar';

  @override
  String get benefitVisibility => 'Kategori sayfasında üst sıralarda görünün';

  @override
  String get benefitCityBoost => 'Şehir bazlı listede öne çıkın';

  @override
  String get benefitBadge => 'Profilinizde öne çıkan rozeti görünsün';

  @override
  String get activeBoost => 'Aktif Öne Çıkarma';

  @override
  String purchaseTitle(Object title) {
    return '$title satın al';
  }

  @override
  String get packageLabel => 'Paket';

  @override
  String get amountLabel => 'Tutar';

  @override
  String pointCost(Object points) {
    return '$points SRV';
  }

  @override
  String get irreversibleWarning => 'Bu işlem geri alınamaz.';

  @override
  String get confirmAction => 'Onayla';

  @override
  String daysUnit(Object days) {
    return '$days gün';
  }

  @override
  String get purchaseButton => 'Satın Al';

  @override
  String get boostActive => 'Öne Çıkarma Aktif';

  @override
  String get timeExpired => 'Süresi doldu';

  @override
  String get remainingTime => 'kalan süre';

  @override
  String get serviceConfirmationTitle => 'Hizmet Onayı';

  @override
  String get serviceCompletePrompt =>
      'Hizmet tamamlandı. Lütfen memnuniyet durumunuzu belirtin.';

  @override
  String get srvPointsInfo =>
      'Hizmeti doğruladığınızda 10 SRV Puan kazanırsınız.';

  @override
  String get confirmButton => 'Onayla';

  @override
  String get satisfiedOption => 'Memnun kaldım';

  @override
  String get satisfiedSrvImpact => 'Hizmet veren +5 SRV kazanır';

  @override
  String get neutralOption => 'Orta / Kararsızım';

  @override
  String get neutralSrvImpact => 'Hizmet veren 0 SRV kazanır';

  @override
  String get dissatisfiedOption => 'Memnun kalmadım';

  @override
  String get dissatisfiedSrvImpact => 'Hizmet veren -5 SRV kaybeder';

  @override
  String get serviceConfirmedTitle => 'Hizmet Onaylandı';

  @override
  String srvPointsEarned(Object earned, Object total) {
    return 'Tebrikler! $earned SRV Puan kazandınız.';
  }

  @override
  String get reportIssueDescription =>
      'Yaşadığınız sorunu destek ekibimize bildirmek için iletişime geçebilirsiniz. Bildirdiğiniz sorun incelenecek ve size dönüş yapılacaktır.';

  @override
  String get closeAction => 'Kapat';

  @override
  String get reportButton => 'Bildir';

  @override
  String get supportNotified => 'Destek ekibine bildirim gönderildi.';

  @override
  String get noCampaignsDesc =>
      'SRV puanlarınızla kampanya oluşturun, müşteri çekin.';

  @override
  String get pauseCampaign => 'Duraklat';

  @override
  String get boostCampaign => 'Öne Çıkar';

  @override
  String get boostCampaignTitle => 'Kampanyayı Öne Çıkar';

  @override
  String get boostCampaignDesc =>
      'Kampanyanızı öne çıkararak daha fazla kullanıcıya ulaşın.';

  @override
  String get oneDay => '1 Gün';

  @override
  String get threeDays => '3 Gün';

  @override
  String get sevenDays => '7 Gün';

  @override
  String get boostDaysQuestion => 'Kaç gün öne çıkarmak istersiniz?';

  @override
  String get dayUnitLabel => 'gün';

  @override
  String get newCampaignTitle => 'Kampanya Oluştur';

  @override
  String get editCampaignTitle => 'Kampanya Düzenle';

  @override
  String get campaignCreatedSuccess => 'Kampanyanız başarıyla oluşturuldu.';

  @override
  String campaignImageUploadFailed(Object error) {
    return 'Kampanya oluşturuldu, görsel yüklenemedi: $error';
  }

  @override
  String get imageTooBig10MB => 'Dosya boyutu 10 MB\'dan büyük olamaz.';

  @override
  String get onlyImageAccepted => 'Sadece JPEG, PNG ve WEBP kabul edilir.';

  @override
  String imagePickFailed(Object error) {
    return 'Görsel seçilemedi: $error';
  }

  @override
  String get addImageTooltip => 'Görsel ekle';

  @override
  String get campaignTitleLabel => 'Kampanya Başlığı';

  @override
  String get campaignTitleRequired => 'Başlık zorunludur';

  @override
  String get campaignDescriptionLabel => 'Açıklama';

  @override
  String get campaignDescriptionHint => 'Kampanya detaylarını yazın';

  @override
  String get discountRateLabel => 'İndirim Oranı';

  @override
  String discountRateHint(Object rate) {
    return 'Örn: $rate';
  }

  @override
  String get discountRateRequired => 'İndirim oranı zorunludur';

  @override
  String get discountRateRange => 'Geçerli bir oran girin (1-100)';

  @override
  String get startDateLabel => 'Başlangıç Tarihi';

  @override
  String get endDateLabel => 'Bitiş Tarihi';

  @override
  String get categorySelectHint => 'Kategori seçin';

  @override
  String get campaignTermsLabel => 'Kampanya Şartları';

  @override
  String get campaignTermsHint => 'Kampanya şartlarını yazın';

  @override
  String get saveCampaign => 'Kaydet';

  @override
  String get notSelected => 'Seçilmedi';

  @override
  String get campaignsViewTitle => 'Kampanyalar';

  @override
  String get noActiveCampaigns => 'Şu anda aktif kampanya bulunmuyor.';

  @override
  String get campaignRemoved =>
      'Bu kampanya kaldırılmış veya süresi dolmuş olabilir.';

  @override
  String get backToCampaigns => 'Geri Dön';

  @override
  String get serviceAreasLabel => 'Hizmet Bölgeleri';

  @override
  String get featuredBadge => 'Öne Çıkan';

  @override
  String get createJobWithCampaign => 'Bu kampanyayla talep oluştur';

  @override
  String get campaignTermsSection => 'Kampanya Şartları';

  @override
  String get viewProfileButton => 'Profile Git';

  @override
  String get providerFallback => 'Hizmet Veren';

  @override
  String get customerFallback => 'Müşteri';

  @override
  String campaignDiscountApplied(Object rate) {
    return '%$rate indirim uygulanacak';
  }

  @override
  String campaignLabel(Object name) {
    return 'Kampanya: $name';
  }

  @override
  String get srvDiscountWithPoints => 'SRV ile İndirim';

  @override
  String get requestDiscountButton => 'İndirim Talep Et';

  @override
  String discountRequestDesc(Object balance) {
    return 'İndirim talebi için 40 SRV gerekir. Mevcut bakiyeniz: $balance SRV.';
  }

  @override
  String get offerDetailTitle => 'Teklif Detayı';

  @override
  String get offerInfo => 'Teklif Bilgileri';

  @override
  String get offerDate => 'Teklif Tarihi';

  @override
  String get offerDescription => 'Açıklama';

  @override
  String get relatedRequest => 'İlgili Talep';

  @override
  String get viewRequestDetails => 'Talep Detaylarını Gör';

  @override
  String get offerStatusLabel => 'Teklif Durumu';

  @override
  String discountAppliedInfo(Object rate) {
    return '%$rate indirim uygulanıyor';
  }

  @override
  String get loyaltyRewardAvailable => '%10 sadakat indirimi hakkınız var';

  @override
  String loyaltyRewardDescription(Object count) {
    return '$count hizmet tamamladınız. Bu teklifte kullanabilirsiniz.';
  }

  @override
  String get useLoyaltyDiscount => 'Sadakat İndirimini Kullan';

  @override
  String get loyaltyApplied =>
      'Sadakat indirimi uygulandı. %10 indirim kazanıldı.';

  @override
  String get sendOffer => 'Teklif Ver';

  @override
  String get resendOffer => 'Yeniden Teklif Ver';

  @override
  String get offerNotSent => 'Teklif gönderilemedi.';

  @override
  String get offerGuidance =>
      'Müşterinin değerlendirebilmesi için net ve uygulanabilir bir teklif girin.';

  @override
  String get offerCancelledStatus => 'İptal Edildi';

  @override
  String get alreadyOfferedTitle => 'Bu talebe zaten teklif verdiniz';

  @override
  String get offerAmountLabel => 'Teklif Tutarı';

  @override
  String get offerStatusSection => 'Durum';

  @override
  String get needCancelExistingOffer =>
      'Yeni bir teklif vermek için önce mevcut teklifinizi iptal etmelisiniz.';

  @override
  String get goBackButton => 'Geri Dön';

  @override
  String get reofferBanner =>
      'Önceki teklifiniz iptal edildi. Yeni teklif verebilirsiniz.';

  @override
  String get submitOfferButton => 'Teklifi Gönder';

  @override
  String get myOffersTitle => 'Tekliflerim';

  @override
  String get sessionNotFoundShort => 'Oturum bulunamadı.';

  @override
  String get providerInfoLoadFailedShort =>
      'Hizmet veren bilgileri yüklenemedi.';

  @override
  String get noFilteredOffers => 'Filtreye uygun teklif yok';

  @override
  String get noOffersYetTitle => 'Henüz teklifiniz yok';

  @override
  String get noOffersDescFilter =>
      'Seçtiğiniz filtreye uygun bir teklifiniz bulunmuyor. Farklı bir filtre deneyebilirsiniz.';

  @override
  String get noOffersDescFirst =>
      'Hemen uygun iş ilanlarına göz atarak ilk teklifinizi verebilirsiniz.';

  @override
  String get viewJobListings => 'İş İlanlarını Gör';

  @override
  String get pendingFilter => 'Beklemede';

  @override
  String get acceptedFilter => 'Kabul Edildi';

  @override
  String get rejectedFilter => 'Reddedildi';

  @override
  String get cancelledFilter => 'İptal';

  @override
  String get myProfileLabel => 'Profilim';

  @override
  String get planAppointment => 'Randevu Planla';

  @override
  String get serviceProviderSection => 'Hizmet Veren';

  @override
  String get dateAndTime => 'Tarih ve Saat';

  @override
  String get selectDateButton => 'Tarih Seç';

  @override
  String get selectTimeButton => 'Saat Seç';

  @override
  String get addressSection => 'Adres';

  @override
  String get serviceAddress => 'Hizmet Adresi';

  @override
  String get serviceAddressHint => 'Hizmetin verileceği tam adresi girin';

  @override
  String get notesOptional => 'Notlar (Opsiyonel)';

  @override
  String get noteForProvider => 'Hizmet Verene Not';

  @override
  String get noteHint =>
      'Eklemek istediğiniz özel bir not varsa buraya yazabilirsiniz';

  @override
  String get confirmAppointment => 'Randevuyu Kesinleştir';

  @override
  String get selectAppointmentDate => 'Randevu Tarihi Seçin';

  @override
  String get selectAppointmentTime => 'Randevu Saati Seçin';

  @override
  String get selectDateTimeWarning => 'Lütfen tarih ve saat seçin.';

  @override
  String get appointmentFutureWarning => 'Randevu zamanı gelecekte olmalıdır.';

  @override
  String get appointmentPlanned => 'Randevu planlandı.';

  @override
  String get appointmentPlanFailed => 'Randevu planlanamadı.';

  @override
  String get appointmentDetailTitle => 'Randevu Detayı';

  @override
  String appointmentStatusUpdated(Object status) {
    return 'Randevu durumu güncellendi: $status';
  }

  @override
  String get appointmentStatusUpdateFail =>
      'Randevu durumu güncellenemedi. Lütfen tekrar deneyin.';

  @override
  String get cancelAppointmentTitle => 'Randevuyu İptal Et';

  @override
  String get cancelAppointmentConfirm =>
      'Randevuyu iptal etmek istediğinize emin misiniz? Bu işlem geri alınamaz.';

  @override
  String get cancelAppointmentButton => 'İptal Et';

  @override
  String get timeSection => 'Zaman';

  @override
  String get locationSectionShort => 'Konum';

  @override
  String get addressNotSpecified => 'Adres belirtilmedi';

  @override
  String get customerNote => 'Müşteri Notu';

  @override
  String get appointmentStatusSection => 'Randevu Durumu';

  @override
  String get customerContact => 'Müşteri İletişimi';

  @override
  String get customerPhoneNotFound => 'Müşteri telefonu bulunamadı.';

  @override
  String get providerContact => 'Usta İletişimi';

  @override
  String get providerPhoneNotFound => 'Usta telefonu bulunamadı.';

  @override
  String get onTheWay => 'Yola Çıktım';

  @override
  String get workStarted => 'İşe Başladı';

  @override
  String get completeWork => 'İşi Tamamla';

  @override
  String get cancelAppointmentAction => 'Randevuyu İptal Et';

  @override
  String get providerStatusUpdateNote =>
      'Hizmet veren randevu durumunu güncellediğinde buradan takip edebilirsiniz.';

  @override
  String get rateProviderPrompt =>
      'İş tamamlandı! Hizmet vereni değerlendirmek ister misiniz?';

  @override
  String get rateCustomerPrompt =>
      'İş tamamlandı! Müşteriyi değerlendirmek ister misiniz?';

  @override
  String get rateProvider => 'Hizmet vereni değerlendir';

  @override
  String get rateCustomer => 'Müşteriyi değerlendir';

  @override
  String get earnSrvPoints => 'SRV Puan Kazan';

  @override
  String get earnSrvPointsDesc => 'Hizmeti doğrulayarak 10 SRV Puan kazanın.';

  @override
  String get verifyService => 'Hizmeti Doğrula';

  @override
  String get appointmentsTitle => 'Randevular';

  @override
  String get myRequestsTitle => 'Taleplerim';

  @override
  String get newRequestTooltip => 'Yeni Talep';

  @override
  String get categorySelection => 'Kategori Seçimi';

  @override
  String get jobDetailsStep => 'İş Detayları';

  @override
  String get locationInfoStep => 'Konum Bilgisi';

  @override
  String get addPhotosStep => 'Fotoğraf Ekle';

  @override
  String get budgetDateStep => 'Bütçe ve Tarih';

  @override
  String get summaryConfirmStep => 'Özet ve Onay';

  @override
  String get categoryStepSubtitle => 'Hangi alanda hizmete ihtiyacınız var?';

  @override
  String get detailsStepSubtitle => 'İşinizin başlığını ve detaylarını girin.';

  @override
  String get locationStepSubtitle => 'Hizmetin verileceği konumu belirtin.';

  @override
  String get mediaStepSubtitle => 'İşle ilgili fotoğraflar ekleyebilirsiniz.';

  @override
  String get budgetStepSubtitle =>
      'Bütçe aralığını ve tercih ettiğiniz tarihi girin.';

  @override
  String get summaryStepSubtitle =>
      'Göndermeden önce bilgilerinizi kontrol edin.';

  @override
  String get createRequestButton => 'Talebi Oluştur';

  @override
  String get sessionNotFoundLogin =>
      'Oturum bulunamadı. Lütfen tekrar giriş yapın.';

  @override
  String get requestCreatedSuccess => 'Talebiniz başarıyla oluşturuldu.';

  @override
  String get requestDetailTitle => 'Talep Detayı';

  @override
  String get requestNotFoundShort => 'Talep bulunamadı.';

  @override
  String get changesNotSaved => 'Değişiklikler kaydedilemedi.';

  @override
  String get requestDeleted => 'Talep silindi.';

  @override
  String get deleteFailed => 'Silme işlemi başarısız oldu.';

  @override
  String get offerAcceptedMsg => 'Teklif kabul edildi.';

  @override
  String get offerAcceptFailed => 'Teklif kabul edilemedi.';

  @override
  String get offerRejectedMsg => 'Teklif reddedildi.';

  @override
  String get offerRejectFailed => 'Teklif reddedilemedi.';

  @override
  String get jobInfoSection => 'İş Bilgileri';

  @override
  String get photosSection => 'Fotoğraflar';

  @override
  String get detailsSection => 'Detaylar';

  @override
  String get statusLabel => 'Durum';

  @override
  String get emergencyStatusLabel => 'Acil Durum';

  @override
  String get urgentBadge => 'Acil';

  @override
  String get normalLabel => 'Normal';

  @override
  String get categoryLabel => 'Kategori';

  @override
  String get createdDateLabel => 'Oluşturulma Tarihi';

  @override
  String get locationSection => 'Konum';

  @override
  String get cityDistrictLabel => 'Şehir / İlçe';

  @override
  String get addressLabel => 'Adres';

  @override
  String get budgetDateSection => 'Bütçe ve Tarih';

  @override
  String get budgetLabel => 'Bütçe';

  @override
  String get preferredDateLabel => 'Tercih Edilen Tarih';

  @override
  String get notSpecified => 'Belirtilmedi';

  @override
  String get offersSection => 'Teklifler';

  @override
  String get deleteRequestTitle => 'Talebi Sil';

  @override
  String get deleteRequestConfirm =>
      'Bu talebi kalıcı olarak silmek istediğinize emin misiniz? Bu işlem geri alınamaz.';

  @override
  String get cancelAction => 'Vazgeç';

  @override
  String get deleteAction => 'Sil';

  @override
  String get addPhotoButton => 'Fotoğraf Ekle';

  @override
  String photosSelectedCount(Object count) {
    return '$count fotoğraf seçildi';
  }

  @override
  String get photosHint => 'İşin durumunu gösteren fotoğraflar';

  @override
  String get fileTooBig10MB => 'Dosya boyutu 10MB\'dan büyük olamaz.';

  @override
  String unsupportedFileType(Object type) {
    return 'Desteklenmeyen dosya türü: $type. Sadece JPEG, PNG ve WEBP kabul edilir.';
  }

  @override
  String photoPickError(Object error) {
    return 'Fotoğraf seçilirken hata oluştu: $error';
  }

  @override
  String get selectingPhotos => 'Fotoğraflar seçiliyor...';

  @override
  String get maxPhotosReached => 'Maksimum fotoğraf sayısına ulaştınız.';

  @override
  String get clearAction => 'Temizle';

  @override
  String morePhotosHint(Object remaining) {
    return '$remaining fotoğraf daha ekleyebilirsiniz.';
  }

  @override
  String get addMorePhotos => 'Daha Fazla Fotoğraf Ekle';

  @override
  String get pickPhoto => 'Fotoğraf Seç';

  @override
  String get photoFormatInfo => 'PNG, JPG veya WEBP - en fazla 10MB';

  @override
  String get newBadge => 'YENİ';

  @override
  String get budgetRangeTitle => 'Bütçe Aralığı';

  @override
  String get minBudgetLabel => 'Min Bütçe';

  @override
  String get maxBudgetLabel => 'Max Bütçe';

  @override
  String get minBudgetRequired => 'Min bütçe zorunludur';

  @override
  String get enterMaxBudget => 'Max bütçe giriniz';

  @override
  String get maxBudgetRequired => 'Max bütçe zorunludur';

  @override
  String get enterMinBudget => 'Min bütçe giriniz';

  @override
  String get preferredDateTitle => 'Tercih Edilen Tarih';

  @override
  String get selectDateHint => 'Tarih seçin';

  @override
  String get preferredDateRequired => 'Tercih edilen tarih zorunludur.';

  @override
  String get selectPreferredDate => 'Tercih edilen tarihi seçin';

  @override
  String get selectAction => 'Seç';

  @override
  String get requiredField => 'Zorunlu';

  @override
  String get jobSummarySection => 'Özet';

  @override
  String get summaryConfirmed => 'Bilgilerin doğruluğunu onaylıyorum.';

  @override
  String get editAction => 'Düzenle';

  @override
  String get offerInfoTitle => 'Teklif Bilgileri';

  @override
  String get offerAcceptedPanel => 'Teklif Kabul Edildi';

  @override
  String get offerYourAccepted => 'Teklifiniz Kabul Edildi';

  @override
  String get acceptedAmount => 'Tutar';

  @override
  String get appointmentSection => 'Randevu';

  @override
  String get notPlanned => 'Planlanmadı';

  @override
  String get appointmentDate => 'Tarih';

  @override
  String get providerContactShort => 'Usta iletişimi';

  @override
  String get jobCompletedMessage =>
      'İş tamamlandı. Deneyiminizi değerlendirerek diğer kullanıcılara yardımcı olabilirsiniz.';

  @override
  String get newJobButton => 'Yeni İş Oluştur';

  @override
  String get offerAcceptedMessage =>
      'Teklif kabul edildi, şimdi randevu planlayarak işlemi başlatabilirsiniz.';

  @override
  String get planAppointmentButton => 'Randevu Planla';

  @override
  String get appointmentDetailButton => 'Randevu Detayı';

  @override
  String get jobCompletedProviderMsg =>
      'İş tamamlandı. Müşteriyi değerlendirerek profil güvenilirliğini artırabilirsiniz.';

  @override
  String get waitingCustomerPlanning =>
      'Müşteri randevu planlamasını bekliyor. Planlandığında buradan takip edebilirsiniz.';

  @override
  String get rateProviderButton => 'Ustayı Değerlendir';

  @override
  String get rateCustomerButton => 'Müşteriyi Değerlendir';

  @override
  String get customerName => 'Müşteri';

  @override
  String get jobRequestsTitle => 'İş Talepleri';

  @override
  String get providerProfileNotFound => 'Hizmet veren profili bulunamadı.';

  @override
  String get needApprovalForOffer =>
      'Teklif verebilmek için başvurunuzun onaylanması gerekiyor.';

  @override
  String get noAvailableJobs => 'Şu an uygun talep bulunmuyor.';

  @override
  String get yourOffer => 'Teklifiniz:';

  @override
  String get sendOfferButton => 'Teklif Ver';

  @override
  String get offerStatusLoadFailed => 'Teklif durumu yüklenemedi.';

  @override
  String get noRequestsYet => 'Henüz talebiniz yok';

  @override
  String get noRequestsDesc =>
      'İlk talebinizi oluşturun, ustalarımız size teklif versin.';

  @override
  String get createRequest => 'Talep Oluştur';

  @override
  String get tryAgainLabel => 'Tekrar Dene';

  @override
  String get locationNotSpecified => 'Konum belirtilmedi';

  @override
  String get noBudget => 'Bütçe yok';

  @override
  String get pendingJobsStatus => 'Teklif bekliyor';

  @override
  String get offeredJobsStatus => 'Teklifler alındı';

  @override
  String get acceptedJobsStatus => 'Usta atandı';

  @override
  String get inProgressJobsStatus => 'Devam ediyor';

  @override
  String get completedJobsStatus => 'Tamamlandı';

  @override
  String get cancelledJobsStatus => 'İptal edildi';

  @override
  String get pendingShort => 'Bekliyor';

  @override
  String get hasOfferShort => 'Teklif var';

  @override
  String get acceptedShort => 'Onaylandı';

  @override
  String get inProgressShort => 'Devam ediyor';

  @override
  String get completedShort => 'Tamamlandı';

  @override
  String get cancelledShort => 'İptal';

  @override
  String get offerPendingWaiting => 'Teklif Bekleniyor';

  @override
  String get offersReceivedStatus => 'Teklifler Alındı';

  @override
  String get plannedStatus => 'Planlandı';

  @override
  String get enRouteStatus => 'Yolda';

  @override
  String get inProgressStatus => 'Devam Ediyor';

  @override
  String get completedStatus => 'Tamamlandı';

  @override
  String get cancelledStatus => 'İptal Edildi';

  @override
  String get startedStatus => 'Başladı';

  @override
  String get emergencyCallSent =>
      'Acil çağrın oluşturuldu, en yakın ustalar bilgilendiriliyor.';

  @override
  String get whatIsTheProblem => 'Sorun nedir?';

  @override
  String get problemHint => 'örn: Su borusu patladı';

  @override
  String get descriptionOptionalLabel => 'Açıklama (isteğe bağlı)';

  @override
  String get addShortDescription => 'Kısa bir açıklama ekleyin';

  @override
  String get budgetTl => 'Bütçe (TL)';

  @override
  String get budgetHint => 'örn: 2500';

  @override
  String get sending => 'Gönderiliyor...';

  @override
  String get startEmergencyCall => 'Acil Çağrıyı Başlat';

  @override
  String get locationManualPickHint =>
      'Konum alınamadı. Haritadan manuel seçim yapabilirsiniz.';

  @override
  String get selectYourLocation => 'Konumunu Seç';

  @override
  String get emergencyCallsTitle => 'Acil Çağrılar';

  @override
  String get noEmergencyNearby => 'Yakınlarda acil çağrı yok';

  @override
  String loadFailedError(Object error) {
    return 'Yüklenemedi: $error';
  }

  @override
  String get acceptEmergencyCall => 'Acil Çağrıyı Kabul Et';

  @override
  String get priceTl => 'Fiyat (₺)';

  @override
  String get emergencyAccepted => 'Acil çağrı kabul edildi!';

  @override
  String get sendOfferAction => 'Teklif Ver';

  @override
  String get liveTrackingTitle => 'Canlı Takip';

  @override
  String get locationServiceOff => 'Konum servisi kapalı.';

  @override
  String get waitingForLocation => 'Konum bekleniyor...';

  @override
  String estimatedDistance(Object distance) {
    return 'Tahmini Mesafe: $distance km';
  }

  @override
  String lastUpdateLabel(Object time) {
    return 'Son güncelleme: $time';
  }

  @override
  String get craftsmanLabel => 'Usta';

  @override
  String radiusLabel(Object radius) {
    return 'Usta Arama Mesafesi: $radius km';
  }

  @override
  String get quickOfferChip => 'Teklifim';

  @override
  String get quickOffersChip => 'Teklifler';

  @override
  String get quickLocationChip => 'Konum';

  @override
  String get quickMapChip => 'Harita';

  @override
  String get quickAppointmentChip => 'Randevu';

  @override
  String srpPointsLabel(Object points) {
    return '$points SRV';
  }

  @override
  String discountPointsRate(Object points, Object rate) {
    return '$points SRV = %$rate indirim';
  }

  @override
  String customerPrefix(Object name) {
    return 'Müşteri: $name';
  }

  @override
  String requestPrefix(Object name) {
    return 'Talep: $name';
  }

  @override
  String get rejectAction => 'Reddet';

  @override
  String get acceptAction => 'Kabul Et';

  @override
  String get discountRequestPending => 'Beklemede';

  @override
  String get discountRequestAccepted => 'Kabul Edildi';

  @override
  String get discountRequestRejected => 'Reddedildi';

  @override
  String get walletSummaryTotal => 'Toplam';

  @override
  String get walletSummaryAvailable => 'Kullanılabilir';

  @override
  String get walletSummaryPending => 'Bekleyen';

  @override
  String get walletSummarySpent => 'Harcanan';

  @override
  String get discountInfoTitle => 'İndirim Talebi';

  @override
  String customerDiscountRequest(Object rate) {
    return 'Müşteri %$rate indirim istiyor.';
  }

  @override
  String srvDiscountBanner(Object points, Object rate) {
    return '$points SRV ile %$rate indirim talep et';
  }

  @override
  String get discountPendingApproval => 'Hizmet veren onayına bağlıdır.';

  @override
  String get discountRequestButtonShort => 'Talep Et';

  @override
  String get discountStatusTransferred => 'Aktarıldı';

  @override
  String get profileEditAddress => 'Adres';

  @override
  String get srvDiscountPageTitle => 'SRV ile İndirim';

  @override
  String get fortySrvTenPercent => '40 SRV gönder, %10 indirim kazan';

  @override
  String get discountForSelectedOffer => 'Seçili teklif için %10 indirim';

  @override
  String get srvPendingInfo =>
      '40 SRV Puanınız beklemeye alınır, hizmet veren kabul ederse hizmet tamamlandığında aktarılır.';

  @override
  String get boostHistoryTitle => 'Geçmiş Öne Çıkmalar';

  @override
  String get boostHistoryEmpty => 'Geçmiş öne çıkarma bulunmuyor.';

  @override
  String get noBoostYet => 'Henüz öne çıkarma yok';

  @override
  String get noBoostYetDesc =>
      'SRV puanlarınızla profilinizi öne çıkarın, daha fazla müşteriye ulaşın.';

  @override
  String get pastSection => 'Geçmiş';

  @override
  String get boostHistoryInfo => 'Profil Öne Çıkarma';

  @override
  String get featuredJobLabel => 'Öne Çıkan İlan';

  @override
  String get featuredCampaignLabel => 'Kampanya Öne Çıkarma';

  @override
  String get featuredProviderLabel => 'Öne Çıkan Hizmet Veren';

  @override
  String get rewardReady => 'Ödül Hazır';

  @override
  String get srvPointsEarnedLabel => 'Kazanılan Puan';

  @override
  String get citySelectHint => 'Şehir seçin';

  @override
  String get districtSelectHint => 'Hizmet Bölgeleri';

  @override
  String get districtSelectEmpty =>
      'Hizmet bölgelerini seçmek için önce şehir seçin.';

  @override
  String get noDistrictsForCity => 'Bu şehir için hizmet bölgesi bulunamadı.';

  @override
  String get discountRequestTitle => 'İndirim Talebi';

  @override
  String discountPercentRequest(Object rate) {
    return '%$rate indirim talebi';
  }

  @override
  String srvDiscountNotEnoughShort(Object required, Object balance) {
    return 'İndirim talebi için $required SRV gerekir. Mevcut bakiyeniz: $balance SRV.';
  }

  @override
  String get noAppointmentsYet => 'Henüz bir randevunuz bulunmuyor.';

  @override
  String get chatOfferInfoNotFound => 'Teklif bilgisi bulunamadı.';

  @override
  String get chatAppointmentInfoNotFound => 'Randevu bilgisi bulunamadı.';

  @override
  String get chatInfoLoadFailed => 'Sohbet bilgisi yüklenemedi.';

  @override
  String get chatStartFailed => 'Sohbet başlatılamadı.';

  @override
  String chatImageSendFailed(Object error) {
    return 'Görsel gönderilemedi: $error';
  }

  @override
  String get customerNotPlanned => 'Müşteri henüz randevu planlamadı.';

  @override
  String get goToAppointmentDetail => 'Randevu Detayına Git';

  @override
  String get reviewCompleted => 'Değerlendirme tamamlandı';

  @override
  String get reviewTheJob => 'İşi değerlendirin';

  @override
  String get messageDeleted => 'Bu mesaj silindi.';

  @override
  String get deleteConversation => 'Sohbeti Sil';

  @override
  String deleteConversationFailed(Object error) {
    return 'Sohbet silinemedi: $error';
  }

  @override
  String get send => 'Gönder';

  @override
  String get filterTitle => 'Filtrele';

  @override
  String get minRatingFilter => 'Minimum Puan';

  @override
  String get applyFilter => 'Uygula';

  @override
  String get campaignTitleHint => 'Örn: Yaz İndirimi';

  @override
  String get campaignCityHint => 'Örn: İstanbul';

  @override
  String errorWithMessage(Object message) {
    return 'Hata: $message';
  }

  @override
  String get offerStatusPendingLabel => 'Teklif Bekliyor';

  @override
  String get offerStatusAcceptedLabel => 'Teklif Kabul';

  @override
  String get offerStatusRejectedLabel => 'Teklif Red';

  @override
  String get locationSharePrefix => 'Konum paylaşıldı';

  @override
  String get offerAcceptedNotificationTitle => 'Teklif Kabul Edildi';

  @override
  String get offerAcceptedNotificationBody =>
      'Teklifiniz müşteri tarafından kabul edildi.';

  @override
  String get awaitingPriceOffer => 'Fiyat Teklifi Bekleniyor';

  @override
  String get campaignDiscountTitle => 'Kampanya İndirimi';

  @override
  String get loyaltyDiscountTitle => 'Sadakat İndirimi';

  @override
  String get reviewCustomerPrompt =>
      'Müşteriyi değerlendirerek profil güvenilirliğine katkı sağlayın.';

  @override
  String get reviewProviderPrompt =>
      'Hizmet vereni değerlendirerek diğer kullanıcılara yardımcı olun.';

  @override
  String get srvNonCashNotice =>
      'SRV Puan nakde çevrilemez, yalnızca Servio içinde indirim ve avantajlar için kullanılır.';

  @override
  String get srvHoldNotice =>
      'SRV puanlarınız hizmet veren onayına kadar bekletilmektedir. Hizmet veren onayladıktan sonra kullanılabilir bakiyenize eklenecektir.';

  @override
  String get boostedBadge => 'Öne Çıkarıldı';

  @override
  String get categoryNotFoundLabel => 'Kategori bulunamadı';

  @override
  String get loyaltyDiscountSixthService =>
      '6. hizmette %10 indirim kazanacaksınız.';

  @override
  String get providerCategoryNotFound => 'Hizmet kategoriniz bulunamadı';

  @override
  String get campaignCategoryRequired => 'Kampanya kategorisi zorunlu';

  @override
  String get campaignTermPlaceholder => 'Kampanya şartı ekle';

  @override
  String get addTermTooltip => 'Şart ekle';

  @override
  String get removeTermTooltip => 'Şartı kaldır';

  @override
  String get mVPFixedLabel => 'MVP Sabit';

  @override
  String get activePromotionLabel => 'Aktif Öne Çıkarma';

  @override
  String get customerProfileTitle => 'Müşteri Profili';

  @override
  String appointmentStatusUpdatedBody(Object status) {
    return 'Randevu durumu \"$status\" olarak güncellendi.';
  }

  @override
  String get statusScheduled => 'planlandı';

  @override
  String get statusEnRoute => 'yola çıktı';

  @override
  String get statusInProgress => 'devam ediyor';

  @override
  String get statusCompleted => 'tamamlandı';

  @override
  String get statusCancelled => 'iptal edildi';

  @override
  String profileLoadFailedWithError(Object err) {
    return 'Profil yüklenemedi: $err';
  }

  @override
  String durationExample(Object count) {
    return 'Örn: $count';
  }

  @override
  String get earnedLabel => 'Kazanılan';

  @override
  String get sentLabel => 'Gönderilen';

  @override
  String get spendLabel => 'Harcama';

  @override
  String get draftLabel => 'Taslak';

  @override
  String get pendingApprovalLabel => 'Onay Bekliyor';

  @override
  String get pausedLabel => 'Duraklatıldı';

  @override
  String get expiredLabel => 'Süresi Doldu';

  @override
  String get removedLabel => 'Kaldırıldı';

  @override
  String get pendingReviewLabel => 'İncelemede';

  @override
  String get approvedLabel => 'Onaylandı';

  @override
  String get revisionRequiredLabel => 'Revizyon gerekli';

  @override
  String get rejectedLabel => 'Reddedildi';

  @override
  String get newOfferNotificationTitle => 'Yeni Teklif';

  @override
  String get newOfferNotificationBody => 'İşiniz için yeni bir teklif alındı.';

  @override
  String get newAppointmentNotificationTitle => 'Yeni Randevu';

  @override
  String get newAppointmentNotificationBody => 'Yeni bir randevu oluşturuldu.';

  @override
  String get newMessageNotificationTitle => 'Yeni Mesaj';

  @override
  String get imageSentNotification => 'Görsel gönderildi';

  @override
  String get alreadyReviewedSubtitle =>
      'Bu iş için değerlendirmenizi zaten yaptınız.';

  @override
  String get maxPhotosReachedDetail => 'En fazla 5 fotoğraf ekleyebilirsiniz.';
}
