import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('tr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In tr, this message translates to:
  /// **'Servio'**
  String get appTitle;

  /// No description provided for @appSettings.
  ///
  /// In tr, this message translates to:
  /// **'Uygulama'**
  String get appSettings;

  /// No description provided for @language.
  ///
  /// In tr, this message translates to:
  /// **'Dil'**
  String get language;

  /// No description provided for @selectLanguage.
  ///
  /// In tr, this message translates to:
  /// **'Dil seçimi'**
  String get selectLanguage;

  /// No description provided for @turkish.
  ///
  /// In tr, this message translates to:
  /// **'Türkçe'**
  String get turkish;

  /// No description provided for @english.
  ///
  /// In tr, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @languageUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Dil tercihi güncellendi.'**
  String get languageUpdated;

  /// No description provided for @languageUpdateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Dil tercihi güncellenemedi.'**
  String get languageUpdateFailed;

  /// No description provided for @welcomeToServio.
  ///
  /// In tr, this message translates to:
  /// **'Servio\'ya\nhoş geldiniz'**
  String get welcomeToServio;

  /// No description provided for @chooseAccountTypeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Size en uygun deneyimi hazırlayabilmemiz için\nhesap tipinizi seçin.'**
  String get chooseAccountTypeSubtitle;

  /// No description provided for @chooseAccountTypeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesap Tipi Seçin'**
  String get chooseAccountTypeTitle;

  /// No description provided for @individualUser.
  ///
  /// In tr, this message translates to:
  /// **'Bireysel Kullanıcı'**
  String get individualUser;

  /// No description provided for @individualUserDescription.
  ///
  /// In tr, this message translates to:
  /// **'Ev, araç, elektronik, tesisat ve günlük teknik servis ihtiyaçlarım için hizmet almak istiyorum.'**
  String get individualUserDescription;

  /// No description provided for @serviceProvider.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Veren'**
  String get serviceProvider;

  /// No description provided for @serviceProviderDescription.
  ///
  /// In tr, this message translates to:
  /// **'Servio üzerinden talep almak, teklif vermek ve hizmet sunmak istiyorum.'**
  String get serviceProviderDescription;

  /// No description provided for @kvkkConsent.
  ///
  /// In tr, this message translates to:
  /// **'KVKK Aydınlatma Metni\'ni okudum ve kabul ediyorum'**
  String get kvkkConsent;

  /// No description provided for @userAgreementConsent.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı Sözleşmesi\'ni kabul ediyorum'**
  String get userAgreementConsent;

  /// No description provided for @continueAction.
  ///
  /// In tr, this message translates to:
  /// **'Devam Et'**
  String get continueAction;

  /// No description provided for @completeProfileTitle.
  ///
  /// In tr, this message translates to:
  /// **'Profilini Tamamla'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Size en uygun hizmetleri sunabilmemiz için\nbilgilerinizi tamamlayın.'**
  String get completeProfileSubtitle;

  /// No description provided for @personalInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kişisel Bilgiler'**
  String get personalInfo;

  /// No description provided for @fullName.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad'**
  String get fullName;

  /// No description provided for @fullNameHint.
  ///
  /// In tr, this message translates to:
  /// **'Adınız Soyadınız'**
  String get fullNameHint;

  /// No description provided for @fullNameValidationLabel.
  ///
  /// In tr, this message translates to:
  /// **'Ad soyad'**
  String get fullNameValidationLabel;

  /// No description provided for @phone.
  ///
  /// In tr, this message translates to:
  /// **'Telefon'**
  String get phone;

  /// No description provided for @phoneHint.
  ///
  /// In tr, this message translates to:
  /// **'5XX XXX XX XX'**
  String get phoneHint;

  /// No description provided for @email.
  ///
  /// In tr, this message translates to:
  /// **'E-posta'**
  String get email;

  /// No description provided for @emailHint.
  ///
  /// In tr, this message translates to:
  /// **'ornek@email.com'**
  String get emailHint;

  /// No description provided for @addressAndLocation.
  ///
  /// In tr, this message translates to:
  /// **'Adres & Konum'**
  String get addressAndLocation;

  /// No description provided for @preferredServiceAreas.
  ///
  /// In tr, this message translates to:
  /// **'Tercih ettiğiniz hizmet alanları'**
  String get preferredServiceAreas;

  /// No description provided for @preferredServiceAreasDescription.
  ///
  /// In tr, this message translates to:
  /// **'İlgilendiğiniz kategorileri seçerek size özel teklifler alabilirsiniz.'**
  String get preferredServiceAreasDescription;

  /// No description provided for @noServiceAreasFound.
  ///
  /// In tr, this message translates to:
  /// **'Gösterilecek hizmet alanı bulunamadı.'**
  String get noServiceAreasFound;

  /// No description provided for @categoriesLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler yüklenemedi. Daha sonra tekrar deneyin.'**
  String get categoriesLoadFailed;

  /// No description provided for @saveProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profili Kaydet'**
  String get saveProfile;

  /// No description provided for @laterAction.
  ///
  /// In tr, this message translates to:
  /// **'Daha Sonra'**
  String get laterAction;

  /// No description provided for @basicInfo.
  ///
  /// In tr, this message translates to:
  /// **'Temel Bilgiler'**
  String get basicInfo;

  /// No description provided for @providerBasicInfoSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Müşterilerinize güven vermek için profilinizi eksiksiz doldurun.'**
  String get providerBasicInfoSubtitle;

  /// No description provided for @profilePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Profil Fotoğrafı'**
  String get profilePhoto;

  /// No description provided for @profilePhotoHelp.
  ///
  /// In tr, this message translates to:
  /// **'Net, aydınlık ve profesyonel bir fotoğraf yükleyin.'**
  String get profilePhotoHelp;

  /// No description provided for @maxPhotoSize.
  ///
  /// In tr, this message translates to:
  /// **'Maksimum 5MB (JPG, PNG)'**
  String get maxPhotoSize;

  /// No description provided for @changePhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğrafı Değiştir'**
  String get changePhoto;

  /// No description provided for @uploadPhoto.
  ///
  /// In tr, this message translates to:
  /// **'Fotoğraf Yükle'**
  String get uploadPhoto;

  /// No description provided for @identityInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kimlik Bilgileri'**
  String get identityInfo;

  /// No description provided for @fullNameOrCompany.
  ///
  /// In tr, this message translates to:
  /// **'Ad Soyad veya Firma Adı'**
  String get fullNameOrCompany;

  /// No description provided for @fullNameOrCompanyHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Ahmet Yılmaz veya ABC Tesisat'**
  String get fullNameOrCompanyHint;

  /// No description provided for @professionalTitle.
  ///
  /// In tr, this message translates to:
  /// **'Unvan'**
  String get professionalTitle;

  /// No description provided for @professionalTitleHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Kombi Ustası, Çekici'**
  String get professionalTitleHint;

  /// No description provided for @professionalTitleValidationLabel.
  ///
  /// In tr, this message translates to:
  /// **'Unvan'**
  String get professionalTitleValidationLabel;

  /// No description provided for @experienceYears.
  ///
  /// In tr, this message translates to:
  /// **'Tecrübe (Yıl)'**
  String get experienceYears;

  /// No description provided for @experienceYearsHint.
  ///
  /// In tr, this message translates to:
  /// **'Örn: 5'**
  String get experienceYearsHint;

  /// No description provided for @experienceYearsIntegerError.
  ///
  /// In tr, this message translates to:
  /// **'Tecrübe yılı tam sayı olmalıdır'**
  String get experienceYearsIntegerError;

  /// No description provided for @experienceYearsNegativeError.
  ///
  /// In tr, this message translates to:
  /// **'Tecrübe yılı negatif olamaz'**
  String get experienceYearsNegativeError;

  /// No description provided for @shortDescription.
  ///
  /// In tr, this message translates to:
  /// **'Kısa Tanıtım / Açıklama'**
  String get shortDescription;

  /// No description provided for @shortDescriptionHint.
  ///
  /// In tr, this message translates to:
  /// **'Kendinizden, uzmanlık alanlarınızdan ve sunduğunuz hizmetlerden kısaca bahsedin.'**
  String get shortDescriptionHint;

  /// No description provided for @descriptionMaxLengthError.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama en fazla 500 karakter olabilir'**
  String get descriptionMaxLengthError;

  /// No description provided for @serviceAreasAndRegion.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Alanları\nve Bölge'**
  String get serviceAreasAndRegion;

  /// No description provided for @providerServiceAreasSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Müşterilerin size ulaşabilmesi için uzmanlık alanlarınızı ve hizmet verdiğiniz bölgeleri belirleyin.'**
  String get providerServiceAreasSubtitle;

  /// No description provided for @serviceAreas.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Alanları'**
  String get serviceAreas;

  /// No description provided for @multipleSelectionHint.
  ///
  /// In tr, this message translates to:
  /// **'Birden fazla alan seçebilirsiniz.'**
  String get multipleSelectionHint;

  /// No description provided for @serviceRegion.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Bölgesi'**
  String get serviceRegion;

  /// No description provided for @serviceCityLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet şehri listesi yüklenemedi.'**
  String get serviceCityLoadFailed;

  /// No description provided for @serviceCity.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Şehri'**
  String get serviceCity;

  /// No description provided for @serviceCitiesLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet şehirleri yüklenemedi. Daha sonra tekrar deneyin.'**
  String get serviceCitiesLoadFailed;

  /// No description provided for @serviceDistricts.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet İlçeleri'**
  String get serviceDistricts;

  /// No description provided for @serviceDistrictsWithCount.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet İlçeleri ({count})'**
  String serviceDistrictsWithCount(Object count);

  /// No description provided for @serviceDistrictsDescription.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet verdiğiniz ilçeleri seçin. Birden fazla seçebilirsiniz.'**
  String get serviceDistrictsDescription;

  /// No description provided for @searchDistrictHint.
  ///
  /// In tr, this message translates to:
  /// **'İlçe ara...'**
  String get searchDistrictHint;

  /// No description provided for @noActiveServiceRegionForCity.
  ///
  /// In tr, this message translates to:
  /// **'Bu şehir için aktif hizmet bölgesi bulunamadı.'**
  String get noActiveServiceRegionForCity;

  /// No description provided for @serviceRegionsLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet bölgeleri yüklenemedi. Daha sonra tekrar deneyin.'**
  String get serviceRegionsLoadFailed;

  /// No description provided for @emergencyServiceStatus.
  ///
  /// In tr, this message translates to:
  /// **'Acil Hizmet Durumu'**
  String get emergencyServiceStatus;

  /// No description provided for @emergencyServiceEnabled.
  ///
  /// In tr, this message translates to:
  /// **'Acil Hizmet Veriyorum'**
  String get emergencyServiceEnabled;

  /// No description provided for @emergencyServiceDisabled.
  ///
  /// In tr, this message translates to:
  /// **'Acil Hizmet Vermiyorum'**
  String get emergencyServiceDisabled;

  /// No description provided for @emergencyServiceQuestion.
  ///
  /// In tr, this message translates to:
  /// **'Acil durumlarda 7/24 hizmet veriyor musunuz?'**
  String get emergencyServiceQuestion;

  /// No description provided for @emergencyServiceRadius.
  ///
  /// In tr, this message translates to:
  /// **'Acil Hizmet Yarıçapı'**
  String get emergencyServiceRadius;

  /// No description provided for @backAction.
  ///
  /// In tr, this message translates to:
  /// **'Geri'**
  String get backAction;

  /// No description provided for @serviceAreaRequired.
  ///
  /// In tr, this message translates to:
  /// **'En az bir hizmet alanı seçiniz'**
  String get serviceAreaRequired;

  /// No description provided for @serviceCityRequired.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet şehri seçiniz'**
  String get serviceCityRequired;

  /// No description provided for @serviceDistrictRequired.
  ///
  /// In tr, this message translates to:
  /// **'En az bir hizmet ilçesi seçiniz'**
  String get serviceDistrictRequired;

  /// No description provided for @stepCounter.
  ///
  /// In tr, this message translates to:
  /// **'Adım {currentStep} / {totalSteps}'**
  String stepCounter(Object currentStep, Object totalSteps);

  /// No description provided for @documentsUploadTitle.
  ///
  /// In tr, this message translates to:
  /// **'Belge ve Evrak\nYükleme'**
  String get documentsUploadTitle;

  /// No description provided for @documentsUploadSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Profesyonel hesabınızı doğrulamak için gerekli belgeleri yükleyin.'**
  String get documentsUploadSubtitle;

  /// No description provided for @documentsReadabilityNotice.
  ///
  /// In tr, this message translates to:
  /// **'Belgelerinizin aslına uygun ve okunabilir olduğundan emin olun. Onay süreci genellikle 24 saat sürmektedir.'**
  String get documentsReadabilityNotice;

  /// No description provided for @profileInfoLoadFailedRefresh.
  ///
  /// In tr, this message translates to:
  /// **'Profil bilgileri yüklenemedi. Lütfen sayfayı yenileyin.'**
  String get profileInfoLoadFailedRefresh;

  /// No description provided for @documentTypesLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Belge türleri yüklenemedi.'**
  String get documentTypesLoadFailed;

  /// No description provided for @documentTypesLoadFailedRetry.
  ///
  /// In tr, this message translates to:
  /// **'Belge türleri yüklenemedi. Daha sonra tekrar deneyin.'**
  String get documentTypesLoadFailedRetry;

  /// No description provided for @optionalLabel.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe Bağlı'**
  String get optionalLabel;

  /// No description provided for @documentNotUploaded.
  ///
  /// In tr, this message translates to:
  /// **'Yüklenmedi'**
  String get documentNotUploaded;

  /// No description provided for @documentUploaded.
  ///
  /// In tr, this message translates to:
  /// **'Yüklendi'**
  String get documentUploaded;

  /// No description provided for @documentApproved.
  ///
  /// In tr, this message translates to:
  /// **'Onaylandı'**
  String get documentApproved;

  /// No description provided for @documentRejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedildi'**
  String get documentRejected;

  /// No description provided for @paymentBankInfoTitle.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme ve Banka\nBilgileri'**
  String get paymentBankInfoTitle;

  /// No description provided for @paymentBankInfoSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Başvuruyu tamamlamak için ödeme bilgilerinizi girin.'**
  String get paymentBankInfoSubtitle;

  /// No description provided for @bankAccountInfo.
  ///
  /// In tr, this message translates to:
  /// **'Banka Hesap Bilgileri'**
  String get bankAccountInfo;

  /// No description provided for @accountHolderName.
  ///
  /// In tr, this message translates to:
  /// **'Hesap Sahibi Adı Soyadı'**
  String get accountHolderName;

  /// No description provided for @accountHolderNameValidationLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hesap sahibi adı'**
  String get accountHolderNameValidationLabel;

  /// No description provided for @paymentInfoUsageNotice.
  ///
  /// In tr, this message translates to:
  /// **'Bu bilgiler ödeme ve doğrulama akışında kullanılacaktır.'**
  String get paymentInfoUsageNotice;

  /// No description provided for @ibanNumber.
  ///
  /// In tr, this message translates to:
  /// **'IBAN Numarası'**
  String get ibanNumber;

  /// No description provided for @ibanHint.
  ///
  /// In tr, this message translates to:
  /// **'TR00 0000 0000 0000 0000 0000 00'**
  String get ibanHint;

  /// No description provided for @identityOrTaxNumber.
  ///
  /// In tr, this message translates to:
  /// **'TCKN veya Vergi Numarası'**
  String get identityOrTaxNumber;

  /// No description provided for @identityOrTaxNumberHint.
  ///
  /// In tr, this message translates to:
  /// **'11 Haneli TCKN veya Vergi No'**
  String get identityOrTaxNumberHint;

  /// No description provided for @identityOrTaxNumberRequired.
  ///
  /// In tr, this message translates to:
  /// **'TCKN veya vergi numarası zorunludur'**
  String get identityOrTaxNumberRequired;

  /// No description provided for @identityOrTaxNumberLengthError.
  ///
  /// In tr, this message translates to:
  /// **'TCKN 11 haneli, vergi numarası 10 haneli olmalıdır'**
  String get identityOrTaxNumberLengthError;

  /// No description provided for @iyzicoVerificationNotice.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme ve alt işletme bilgileri bu başvurudan sonra Iyzico tarafında ayrıca doğrulanacaktır.'**
  String get iyzicoVerificationNotice;

  /// No description provided for @submitApplication.
  ///
  /// In tr, this message translates to:
  /// **'Başvuruyu Gönder'**
  String get submitApplication;

  /// No description provided for @goToApplicationStatus.
  ///
  /// In tr, this message translates to:
  /// **'Başvuru Durumuna Git'**
  String get goToApplicationStatus;

  /// No description provided for @applicationReceived.
  ///
  /// In tr, this message translates to:
  /// **'Başvurunuz alındı'**
  String get applicationReceived;

  /// No description provided for @applicationReceivedDescription.
  ///
  /// In tr, this message translates to:
  /// **'Bilgileriniz inceleme kuyruğuna eklendi. Süreç tamamlandığında hesabınızın durumu güncellenecek.'**
  String get applicationReceivedDescription;

  /// No description provided for @reviewStarted.
  ///
  /// In tr, this message translates to:
  /// **'İnceleme başladı'**
  String get reviewStarted;

  /// No description provided for @reviewStartedDescription.
  ///
  /// In tr, this message translates to:
  /// **'Evraklar ve profil bilgileri kontrol ediliyor.'**
  String get reviewStartedDescription;

  /// No description provided for @estimatedTime.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini süre'**
  String get estimatedTime;

  /// No description provided for @estimatedReviewTimeDescription.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama değerlendirme süresi 24-48 saattir.'**
  String get estimatedReviewTimeDescription;

  /// No description provided for @youWillBeNotified.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim alacaksınız'**
  String get youWillBeNotified;

  /// No description provided for @youWillBeNotifiedDescription.
  ///
  /// In tr, this message translates to:
  /// **'Onaylandığında hizmet vermeye başlayabilirsiniz.'**
  String get youWillBeNotifiedDescription;

  /// No description provided for @startProvidingService.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Vermeye Başla'**
  String get startProvidingService;

  /// No description provided for @updateApplication.
  ///
  /// In tr, this message translates to:
  /// **'Başvuruyu Güncelle'**
  String get updateApplication;

  /// No description provided for @contactSupport.
  ///
  /// In tr, this message translates to:
  /// **'Destekle İletişime Geç'**
  String get contactSupport;

  /// No description provided for @backToHome.
  ///
  /// In tr, this message translates to:
  /// **'Ana Sayfaya Dön'**
  String get backToHome;

  /// No description provided for @refreshStatus.
  ///
  /// In tr, this message translates to:
  /// **'Durumu Yenile'**
  String get refreshStatus;

  /// No description provided for @applicationStatusCurrent.
  ///
  /// In tr, this message translates to:
  /// **'Başvuru durumunuz güncel. İnceleme devam ediyor.'**
  String get applicationStatusCurrent;

  /// No description provided for @adminNote.
  ///
  /// In tr, this message translates to:
  /// **'Admin Notu'**
  String get adminNote;

  /// No description provided for @applicationPendingTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başvurunuz İncelemede'**
  String get applicationPendingTitle;

  /// No description provided for @applicationPendingDescription.
  ///
  /// In tr, this message translates to:
  /// **'Bilgileriniz ve evraklarınız admin ekibimiz tarafından inceleniyor. Onay tamamlanmadan teklif verme, acil çağrı kabulü ve public profil görünürlüğü kapalı kalır.'**
  String get applicationPendingDescription;

  /// No description provided for @applicationPendingBadge.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama değerlendirme süresi: 24-48 saat'**
  String get applicationPendingBadge;

  /// No description provided for @applicationApprovedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başvurunuz Onaylandı'**
  String get applicationApprovedTitle;

  /// No description provided for @applicationApprovedDescription.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren hesabınız aktif. Artık uygun talepleri görebilir, teklif verebilir ve hizmet vermeye başlayabilirsiniz.'**
  String get applicationApprovedDescription;

  /// No description provided for @applicationApprovedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınız aktif'**
  String get applicationApprovedBadge;

  /// No description provided for @applicationNeedsRevisionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Revizyon Gerekli'**
  String get applicationNeedsRevisionTitle;

  /// No description provided for @applicationNeedsRevisionDescription.
  ///
  /// In tr, this message translates to:
  /// **'Başvurunuzda güncellenmesi gereken bilgiler var. Admin notunu kontrol edip bilgilerinizi düzenleyerek tekrar incelemeye gönderebilirsiniz.'**
  String get applicationNeedsRevisionDescription;

  /// No description provided for @applicationNeedsRevisionBadge.
  ///
  /// In tr, this message translates to:
  /// **'Güncelleme bekleniyor'**
  String get applicationNeedsRevisionBadge;

  /// No description provided for @applicationRejectedTitle.
  ///
  /// In tr, this message translates to:
  /// **'Başvuru Reddedildi'**
  String get applicationRejectedTitle;

  /// No description provided for @applicationRejectedDescription.
  ///
  /// In tr, this message translates to:
  /// **'Başvurunuz onaylanmadı. Yeniden başvuru şu anda mümkün değil.\nAşağıdaki admin notunu inceleyip destek ekibimizle iletişime geçin.'**
  String get applicationRejectedDescription;

  /// No description provided for @applicationRejectedBadge.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren işlevleri kapalı'**
  String get applicationRejectedBadge;

  /// No description provided for @requests.
  ///
  /// In tr, this message translates to:
  /// **'Talepler'**
  String get requests;

  /// No description provided for @completed.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan'**
  String get completed;

  /// No description provided for @active.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get active;

  /// No description provided for @rating.
  ///
  /// In tr, this message translates to:
  /// **'Puan'**
  String get rating;

  /// No description provided for @jobs.
  ///
  /// In tr, this message translates to:
  /// **'İş'**
  String get jobs;

  /// No description provided for @reviews.
  ///
  /// In tr, this message translates to:
  /// **'Yorum'**
  String get reviews;

  /// No description provided for @review.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirme'**
  String get review;

  /// No description provided for @customerRating.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri puanı'**
  String get customerRating;

  /// No description provided for @reviewCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} yorum'**
  String reviewCount(Object count);

  /// No description provided for @noneYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yok'**
  String get noneYet;

  /// No description provided for @myAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabım'**
  String get myAccount;

  /// No description provided for @myRequests.
  ///
  /// In tr, this message translates to:
  /// **'Taleplerim'**
  String get myRequests;

  /// No description provided for @myPayments.
  ///
  /// In tr, this message translates to:
  /// **'Ödemelerim'**
  String get myPayments;

  /// No description provided for @myFavorites.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerim'**
  String get myFavorites;

  /// No description provided for @srvWallet.
  ///
  /// In tr, this message translates to:
  /// **'SRV Cüzdanım'**
  String get srvWallet;

  /// No description provided for @notificationSettings.
  ///
  /// In tr, this message translates to:
  /// **'Bildirim Ayarları'**
  String get notificationSettings;

  /// No description provided for @agreements.
  ///
  /// In tr, this message translates to:
  /// **'Sözleşmeler'**
  String get agreements;

  /// No description provided for @helpAndSupport.
  ///
  /// In tr, this message translates to:
  /// **'Yardım & Destek'**
  String get helpAndSupport;

  /// No description provided for @editProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profili Düzenle'**
  String get editProfile;

  /// No description provided for @deleteAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı Sil'**
  String get deleteAccount;

  /// No description provided for @logout.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış Yap'**
  String get logout;

  /// No description provided for @logoutTitle.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yapmak üzeresiniz'**
  String get logoutTitle;

  /// No description provided for @logoutDescription.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınızdan çıktığınızda bildirimleriniz ve aktif teklifleriniz etkilenmez. Tekrar giriş yaparak hesabınıza dönebilirsiniz.'**
  String get logoutDescription;

  /// No description provided for @cancel.
  ///
  /// In tr, this message translates to:
  /// **'Vazgeç'**
  String get cancel;

  /// No description provided for @logoutFailed.
  ///
  /// In tr, this message translates to:
  /// **'Çıkış yapılırken bir hata oluştu. Tekrar deneyin.'**
  String get logoutFailed;

  /// No description provided for @deleteAccountTitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınızı silmek üzeresiniz'**
  String get deleteAccountTitle;

  /// No description provided for @deleteAccountDescription.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem hesabınızı kapatır ve kişisel profil, bildirim, belge ve ödeme bilgilerinizi siler veya anonimleştirir. İşlem geri alınamaz.'**
  String get deleteAccountDescription;

  /// No description provided for @deleteAccountPermanent.
  ///
  /// In tr, this message translates to:
  /// **'Hesabımı Kalıcı Olarak Sil'**
  String get deleteAccountPermanent;

  /// No description provided for @deleteAccountFailed.
  ///
  /// In tr, this message translates to:
  /// **'Hesap silinirken bir hata oluştu. Tekrar deneyin.'**
  String get deleteAccountFailed;

  /// No description provided for @ibanNotProvided.
  ///
  /// In tr, this message translates to:
  /// **'IBAN belirtilmemiş'**
  String get ibanNotProvided;

  /// No description provided for @businessAndExpertise.
  ///
  /// In tr, this message translates to:
  /// **'İşletme & Yetkinlik'**
  String get businessAndExpertise;

  /// No description provided for @categories.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler'**
  String get categories;

  /// No description provided for @categoryNotProvided.
  ///
  /// In tr, this message translates to:
  /// **'Kategori belirtilmemiş'**
  String get categoryNotProvided;

  /// No description provided for @serviceArea.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Bölgesi'**
  String get serviceArea;

  /// No description provided for @locationNotProvided.
  ///
  /// In tr, this message translates to:
  /// **'Konum belirtilmemiş'**
  String get locationNotProvided;

  /// No description provided for @emergencyServiceRadiusWithKm.
  ///
  /// In tr, this message translates to:
  /// **'Acil Servis Yarıçapı: {km} km'**
  String emergencyServiceRadiusWithKm(Object km);

  /// No description provided for @emergencyServiceClosed.
  ///
  /// In tr, this message translates to:
  /// **'Acil servis kapalı'**
  String get emergencyServiceClosed;

  /// No description provided for @financialInfo.
  ///
  /// In tr, this message translates to:
  /// **'Finansal Bilgiler'**
  String get financialInfo;

  /// No description provided for @subMerchant.
  ///
  /// In tr, this message translates to:
  /// **'Alt Üye İşyeri'**
  String get subMerchant;

  /// No description provided for @approved.
  ///
  /// In tr, this message translates to:
  /// **'Onaylı'**
  String get approved;

  /// No description provided for @underReview.
  ///
  /// In tr, this message translates to:
  /// **'İncelemede'**
  String get underReview;

  /// No description provided for @portfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portfolyo'**
  String get portfolio;

  /// No description provided for @srvAndVisibility.
  ///
  /// In tr, this message translates to:
  /// **'SRV & Görünürlük'**
  String get srvAndVisibility;

  /// No description provided for @promoteMyProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profilimi Öne Çıkar'**
  String get promoteMyProfile;

  /// No description provided for @myCampaigns.
  ///
  /// In tr, this message translates to:
  /// **'Kampanyalarım'**
  String get myCampaigns;

  /// No description provided for @incomingSrvDiscounts.
  ///
  /// In tr, this message translates to:
  /// **'Gelen SRV İndirimleri'**
  String get incomingSrvDiscounts;

  /// No description provided for @verifiedProvider.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulanmış Usta'**
  String get verifiedProvider;

  /// No description provided for @noApplication.
  ///
  /// In tr, this message translates to:
  /// **'Başvuru yok'**
  String get noApplication;

  /// No description provided for @revisionRequired.
  ///
  /// In tr, this message translates to:
  /// **'Revizyon gerekli'**
  String get revisionRequired;

  /// No description provided for @rejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedildi'**
  String get rejected;

  /// No description provided for @cancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edildi'**
  String get cancelled;

  /// No description provided for @serviceStatus.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Durumu'**
  String get serviceStatus;

  /// No description provided for @availableForRequests.
  ///
  /// In tr, this message translates to:
  /// **'Taleplere açıksınız'**
  String get availableForRequests;

  /// No description provided for @closedForRequests.
  ///
  /// In tr, this message translates to:
  /// **'Taleplere kapalısınız'**
  String get closedForRequests;

  /// No description provided for @pageInPreparation.
  ///
  /// In tr, this message translates to:
  /// **'Bu sayfa henüz hazırlanıyor.'**
  String get pageInPreparation;

  /// No description provided for @comingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Çok yakında burada!'**
  String get comingSoon;

  /// No description provided for @goBack.
  ///
  /// In tr, this message translates to:
  /// **'Geri Dön'**
  String get goBack;

  /// No description provided for @managePortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portfolyoyu Yönet'**
  String get managePortfolio;

  /// No description provided for @noPortfolioYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz portfolyo eklenmemiş'**
  String get noPortfolioYet;

  /// No description provided for @portfolioEmptyDescription.
  ///
  /// In tr, this message translates to:
  /// **'Yaptığınız işleri görsellerle sergileyerek\nmüşterilerinize güven verin.'**
  String get portfolioEmptyDescription;

  /// No description provided for @createPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portfolyo Oluştur'**
  String get createPortfolio;

  /// No description provided for @category.
  ///
  /// In tr, this message translates to:
  /// **'Kategori'**
  String get category;

  /// No description provided for @providerPhone.
  ///
  /// In tr, this message translates to:
  /// **'Usta telefonu'**
  String get providerPhone;

  /// No description provided for @callProvider.
  ///
  /// In tr, this message translates to:
  /// **'Ustayı ara'**
  String get callProvider;

  /// No description provided for @experience.
  ///
  /// In tr, this message translates to:
  /// **'Deneyim'**
  String get experience;

  /// No description provided for @experienceYearsValue.
  ///
  /// In tr, this message translates to:
  /// **'{years} yıl'**
  String experienceYearsValue(Object years);

  /// No description provided for @newProvider.
  ///
  /// In tr, this message translates to:
  /// **'Yeni başlıyor'**
  String get newProvider;

  /// No description provided for @region.
  ///
  /// In tr, this message translates to:
  /// **'Bölge'**
  String get region;

  /// No description provided for @serviceRegions.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Bölgeleri'**
  String get serviceRegions;

  /// No description provided for @emergencyService.
  ///
  /// In tr, this message translates to:
  /// **'Acil Servis'**
  String get emergencyService;

  /// No description provided for @openWithKm.
  ///
  /// In tr, this message translates to:
  /// **'Açık ({km} km)'**
  String openWithKm(Object km);

  /// No description provided for @closed.
  ///
  /// In tr, this message translates to:
  /// **'Kapalı'**
  String get closed;

  /// No description provided for @openForRequests.
  ///
  /// In tr, this message translates to:
  /// **'Taleplere Açık'**
  String get openForRequests;

  /// No description provided for @chatStartFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet başlatılamadı.'**
  String get chatStartFailed;

  /// No description provided for @sendMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj Gönder'**
  String get sendMessage;

  /// No description provided for @showOnMap.
  ///
  /// In tr, this message translates to:
  /// **'Haritada Gör'**
  String get showOnMap;

  /// No description provided for @viewOnMap.
  ///
  /// In tr, this message translates to:
  /// **'Haritada Görüntüle'**
  String get viewOnMap;

  /// No description provided for @phoneAppOpenFailed.
  ///
  /// In tr, this message translates to:
  /// **'Telefon uygulaması açılamadı.'**
  String get phoneAppOpenFailed;

  /// No description provided for @locationSelected.
  ///
  /// In tr, this message translates to:
  /// **'Konum Seçildi'**
  String get locationSelected;

  /// No description provided for @selectLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konum Seç'**
  String get selectLocation;

  /// No description provided for @selectLocationRequired.
  ///
  /// In tr, this message translates to:
  /// **'Konum Seç (Zorunlu)'**
  String get selectLocationRequired;

  /// No description provided for @tapToChangeLocation.
  ///
  /// In tr, this message translates to:
  /// **'Haritadan konumu değiştirmek için dokunun'**
  String get tapToChangeLocation;

  /// No description provided for @selectLocationFromMap.
  ///
  /// In tr, this message translates to:
  /// **'Haritadan konumunuzu seçin'**
  String get selectLocationFromMap;

  /// No description provided for @saveChanges.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri Kaydet'**
  String get saveChanges;

  /// No description provided for @profileUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Profil güncellendi.'**
  String get profileUpdated;

  /// No description provided for @preferredCategories.
  ///
  /// In tr, this message translates to:
  /// **'Tercih Edilen Kategoriler'**
  String get preferredCategories;

  /// No description provided for @location.
  ///
  /// In tr, this message translates to:
  /// **'Konum'**
  String get location;

  /// No description provided for @chooseYourLocation.
  ///
  /// In tr, this message translates to:
  /// **'Konumunu Seç'**
  String get chooseYourLocation;

  /// No description provided for @locationServiceDisabled.
  ///
  /// In tr, this message translates to:
  /// **'Konum servisi kapalı. Lütfen cihaz ayarlarından açınız.'**
  String get locationServiceDisabled;

  /// No description provided for @locationPermissionDenied.
  ///
  /// In tr, this message translates to:
  /// **'Konum izni reddedildi. Lütfen ayarlardan izin veriniz.'**
  String get locationPermissionDenied;

  /// No description provided for @locationPermissionPermanentlyDenied.
  ///
  /// In tr, this message translates to:
  /// **'Konum izni kalıcı olarak reddedilmiş. Ayarlardan açabilirsiniz.'**
  String get locationPermissionPermanentlyDenied;

  /// No description provided for @locationCouldNotBeRetrieved.
  ///
  /// In tr, this message translates to:
  /// **'Konum alınamadı: {error}'**
  String locationCouldNotBeRetrieved(Object error);

  /// No description provided for @addressCouldNotBeRetrieved.
  ///
  /// In tr, this message translates to:
  /// **'Adres alınamadı'**
  String get addressCouldNotBeRetrieved;

  /// No description provided for @unsavedChangesTitle.
  ///
  /// In tr, this message translates to:
  /// **'Değişiklikleri kaydetmediniz'**
  String get unsavedChangesTitle;

  /// No description provided for @unsavedLocationChangesDescription.
  ///
  /// In tr, this message translates to:
  /// **'Konumu değiştirdiniz. Kaydetmeden çıkmak istediğinize emin misiniz?'**
  String get unsavedLocationChangesDescription;

  /// No description provided for @exitAction.
  ///
  /// In tr, this message translates to:
  /// **'Çık'**
  String get exitAction;

  /// No description provided for @confirm.
  ///
  /// In tr, this message translates to:
  /// **'Onayla'**
  String get confirm;

  /// No description provided for @tryAgain.
  ///
  /// In tr, this message translates to:
  /// **'Tekrar Dene'**
  String get tryAgain;

  /// No description provided for @continueManualSelection.
  ///
  /// In tr, this message translates to:
  /// **'Manuel Seçime Devam Et'**
  String get continueManualSelection;

  /// No description provided for @locationDragHint.
  ///
  /// In tr, this message translates to:
  /// **'Haritaya dokunarak veya iğneyi sürükleyerek konumu değiştirebilirsiniz.'**
  String get locationDragHint;

  /// No description provided for @useThisLocation.
  ///
  /// In tr, this message translates to:
  /// **'Bu Konumu Kullan'**
  String get useThisLocation;

  /// No description provided for @returnToGpsLocation.
  ///
  /// In tr, this message translates to:
  /// **'GPS Konumuna Dön'**
  String get returnToGpsLocation;

  /// No description provided for @home.
  ///
  /// In tr, this message translates to:
  /// **'Anasayfa'**
  String get home;

  /// No description provided for @discover.
  ///
  /// In tr, this message translates to:
  /// **'Keşfet'**
  String get discover;

  /// No description provided for @myJobs.
  ///
  /// In tr, this message translates to:
  /// **'İşlerim'**
  String get myJobs;

  /// No description provided for @appointments.
  ///
  /// In tr, this message translates to:
  /// **'Randevu'**
  String get appointments;

  /// No description provided for @messages.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlar'**
  String get messages;

  /// No description provided for @profile.
  ///
  /// In tr, this message translates to:
  /// **'Profil'**
  String get profile;

  /// No description provided for @dashboard.
  ///
  /// In tr, this message translates to:
  /// **'Panel'**
  String get dashboard;

  /// No description provided for @offers.
  ///
  /// In tr, this message translates to:
  /// **'Teklifler'**
  String get offers;

  /// No description provided for @providerReviewRestriction.
  ///
  /// In tr, this message translates to:
  /// **'Onay tamamlanmadan talep ve teklif işlemleri kapalıdır.'**
  String get providerReviewRestriction;

  /// No description provided for @pageCouldNotOpen.
  ///
  /// In tr, this message translates to:
  /// **'Sayfa açılamadı'**
  String get pageCouldNotOpen;

  /// No description provided for @returnToSafeStart.
  ///
  /// In tr, this message translates to:
  /// **'Güvenli başlangıç ekranına dönebilirsiniz.'**
  String get returnToSafeStart;

  /// No description provided for @jobNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Talep bulunamadı.'**
  String get jobNotFound;

  /// No description provided for @offerNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Teklif bulunamadı.'**
  String get offerNotFound;

  /// No description provided for @chatNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet bulunamadı.'**
  String get chatNotFound;

  /// No description provided for @reviewNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirme bulunamadı.'**
  String get reviewNotFound;

  /// No description provided for @missing.
  ///
  /// In tr, this message translates to:
  /// **'Eksik'**
  String get missing;

  /// No description provided for @approvedCount.
  ///
  /// In tr, this message translates to:
  /// **'{approvedCount}/{totalCount} Onaylı'**
  String approvedCount(Object approvedCount, Object totalCount);

  /// No description provided for @providerProfile.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Veren Profili'**
  String get providerProfile;

  /// No description provided for @profileLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Profil yüklenemedi.'**
  String get profileLoadFailed;

  /// No description provided for @providerNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren bulunamadı.'**
  String get providerNotFound;

  /// No description provided for @unnamed.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz'**
  String get unnamed;

  /// No description provided for @commentsWithCount.
  ///
  /// In tr, this message translates to:
  /// **'Yorumlar ({count})'**
  String commentsWithCount(Object count);

  /// No description provided for @noReviewsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz yorum yapılmamış.'**
  String get noReviewsYet;

  /// No description provided for @user.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı'**
  String get user;

  /// No description provided for @about.
  ///
  /// In tr, this message translates to:
  /// **'Hakkında'**
  String get about;

  /// No description provided for @workGallery.
  ///
  /// In tr, this message translates to:
  /// **'Çalışma Galerisi'**
  String get workGallery;

  /// No description provided for @login.
  ///
  /// In tr, this message translates to:
  /// **'Giriş Yap'**
  String get login;

  /// No description provided for @loginSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Talep oluşturmak ve tekliflerinizi takip etmek için hesabınıza erişin.'**
  String get loginSubtitle;

  /// No description provided for @phoneOrEmail.
  ///
  /// In tr, this message translates to:
  /// **'Telefon veya e-posta'**
  String get phoneOrEmail;

  /// No description provided for @phoneOrEmailHint.
  ///
  /// In tr, this message translates to:
  /// **'5XX XXX XX XX veya ornek@servio.com'**
  String get phoneOrEmailHint;

  /// No description provided for @password.
  ///
  /// In tr, this message translates to:
  /// **'Şifre'**
  String get password;

  /// No description provided for @passwordHint.
  ///
  /// In tr, this message translates to:
  /// **'Şifrenizi girin'**
  String get passwordHint;

  /// No description provided for @forgotPassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifremi Unuttum'**
  String get forgotPassword;

  /// No description provided for @noAccountCreate.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınız yok mu? Hesap Oluştur'**
  String get noAccountCreate;

  /// No description provided for @createAccount.
  ///
  /// In tr, this message translates to:
  /// **'Hesap Oluştur'**
  String get createAccount;

  /// No description provided for @registerSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Servio hesabınızı oluşturun.'**
  String get registerSubtitle;

  /// No description provided for @passwordMinHint.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter'**
  String get passwordMinHint;

  /// No description provided for @accountCreatedVerifyEmail.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınız oluşturuldu. Devam etmek için e-posta doğrulamasını tamamlayın.'**
  String get accountCreatedVerifyEmail;

  /// No description provided for @alreadyHaveAccountLogin.
  ///
  /// In tr, this message translates to:
  /// **'Zaten hesabınız var mı? Giriş Yap'**
  String get alreadyHaveAccountLogin;

  /// No description provided for @welcomeHeroLabel.
  ///
  /// In tr, this message translates to:
  /// **'Doğru hizmet veren, güvenli ödeme, hızlı çözüm'**
  String get welcomeHeroLabel;

  /// No description provided for @welcomeTitle.
  ///
  /// In tr, this message translates to:
  /// **'Servio\'ya Hoş Geldiniz'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Bireysel, kurumsal ve acil teknik servis ihtiyaçlarınız için güvenli pazaryeri.'**
  String get welcomeSubtitle;

  /// No description provided for @splashSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet ihtiyaçlarınız için güvenli pazaryeri'**
  String get splashSubtitle;

  /// No description provided for @start.
  ///
  /// In tr, this message translates to:
  /// **'Başla'**
  String get start;

  /// No description provided for @skip.
  ///
  /// In tr, this message translates to:
  /// **'Atla'**
  String get skip;

  /// No description provided for @next.
  ///
  /// In tr, this message translates to:
  /// **'İleri'**
  String get next;

  /// No description provided for @letsStart.
  ///
  /// In tr, this message translates to:
  /// **'Başlayalım'**
  String get letsStart;

  /// No description provided for @onboardingTitle1.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet almak artık'**
  String get onboardingTitle1;

  /// No description provided for @onboardingTitleAccent1.
  ///
  /// In tr, this message translates to:
  /// **' daha kolay'**
  String get onboardingTitleAccent1;

  /// No description provided for @onboardingDescription1.
  ///
  /// In tr, this message translates to:
  /// **'Ev, araç, elektronik ve endüstriyel servis ihtiyaçlarınız için doğru hizmet verene hızlıca ulaşın.'**
  String get onboardingDescription1;

  /// No description provided for @onboardingLabel1.
  ///
  /// In tr, this message translates to:
  /// **'Kategorini seç, talebini oluştur'**
  String get onboardingLabel1;

  /// No description provided for @onboardingTitle2.
  ///
  /// In tr, this message translates to:
  /// **'Yakındaki hizmet verenlerden'**
  String get onboardingTitle2;

  /// No description provided for @onboardingTitleAccent2.
  ///
  /// In tr, this message translates to:
  /// **' teklif alın'**
  String get onboardingTitleAccent2;

  /// No description provided for @onboardingDescription2.
  ///
  /// In tr, this message translates to:
  /// **'Konumunuza ve ihtiyacınıza uygun doğrulanmış hizmet verenlerden teklifleri karşılaştırın.'**
  String get onboardingDescription2;

  /// No description provided for @onboardingLabel2.
  ///
  /// In tr, this message translates to:
  /// **'Yakındaki doğrulanmış hizmet verenler'**
  String get onboardingLabel2;

  /// No description provided for @onboardingTitle3.
  ///
  /// In tr, this message translates to:
  /// **'Acil durumlarda'**
  String get onboardingTitle3;

  /// No description provided for @onboardingTitleAccent3.
  ///
  /// In tr, this message translates to:
  /// **' hızlı çağrı'**
  String get onboardingTitleAccent3;

  /// No description provided for @onboardingDescription3.
  ///
  /// In tr, this message translates to:
  /// **'Yol yardım, çekici veya acil teknik müdahale için uygun hizmet verenlere anında bildirim gönderin.'**
  String get onboardingDescription3;

  /// No description provided for @onboardingLabel3.
  ///
  /// In tr, this message translates to:
  /// **'Acil servis çağrısı ve canlı konum'**
  String get onboardingLabel3;

  /// No description provided for @verifyPhoneTitle.
  ///
  /// In tr, this message translates to:
  /// **'Telefonunu Doğrula'**
  String get verifyPhoneTitle;

  /// No description provided for @verifyPhoneSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'+90 {phoneNumber} numarasına gönderilen 6 haneli kodu girin.'**
  String verifyPhoneSubtitle(Object phoneNumber);

  /// No description provided for @requestNewCodeAvailable.
  ///
  /// In tr, this message translates to:
  /// **'Yeni kod isteyebilirsiniz'**
  String get requestNewCodeAvailable;

  /// No description provided for @resendCodeWithTime.
  ///
  /// In tr, this message translates to:
  /// **'Kodu tekrar gönder: {time}'**
  String resendCodeWithTime(Object time);

  /// No description provided for @sendingCode.
  ///
  /// In tr, this message translates to:
  /// **'Kod gönderiliyor...'**
  String get sendingCode;

  /// No description provided for @resendCode.
  ///
  /// In tr, this message translates to:
  /// **'Kodu Tekrar Gönder'**
  String get resendCode;

  /// No description provided for @otpInfo.
  ///
  /// In tr, this message translates to:
  /// **'Kod hatalıysa süre dolduktan sonra yeni kod isteyebilirsiniz.'**
  String get otpInfo;

  /// No description provided for @verify.
  ///
  /// In tr, this message translates to:
  /// **'Doğrula'**
  String get verify;

  /// No description provided for @changePhoneNumber.
  ///
  /// In tr, this message translates to:
  /// **'Telefon numarasını değiştir'**
  String get changePhoneNumber;

  /// No description provided for @forgotPasswordSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'E-posta adresinizi girin, şifre sıfırlama bağlantısını gönderelim.'**
  String get forgotPasswordSubtitle;

  /// No description provided for @sendResetLink.
  ///
  /// In tr, this message translates to:
  /// **'Sıfırlama Bağlantısı Gönder'**
  String get sendResetLink;

  /// No description provided for @backToLogin.
  ///
  /// In tr, this message translates to:
  /// **'Giriş ekranına dön'**
  String get backToLogin;

  /// No description provided for @resetLinkSentInfo.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı gönderildiğinde gelen kutunuzu ve spam klasörünüzü kontrol edin.'**
  String get resetLinkSentInfo;

  /// No description provided for @newPasswordTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Şifre Belirle'**
  String get newPasswordTitle;

  /// No description provided for @newPasswordSubtitle.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınız için güvenli bir şifre oluşturun.'**
  String get newPasswordSubtitle;

  /// No description provided for @newPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre'**
  String get newPassword;

  /// No description provided for @repeatNewPassword.
  ///
  /// In tr, this message translates to:
  /// **'Yeni şifre tekrar'**
  String get repeatNewPassword;

  /// No description provided for @weak.
  ///
  /// In tr, this message translates to:
  /// **'Zayıf'**
  String get weak;

  /// No description provided for @medium.
  ///
  /// In tr, this message translates to:
  /// **'Orta'**
  String get medium;

  /// No description provided for @strong.
  ///
  /// In tr, this message translates to:
  /// **'Güçlü'**
  String get strong;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In tr, this message translates to:
  /// **'Şifreler eşleşmiyor'**
  String get passwordsDoNotMatch;

  /// No description provided for @passwordUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Şifreniz başarıyla güncellendi'**
  String get passwordUpdated;

  /// No description provided for @updatePassword.
  ///
  /// In tr, this message translates to:
  /// **'Şifreyi Güncelle'**
  String get updatePassword;

  /// No description provided for @continueByAcceptingPrefix.
  ///
  /// In tr, this message translates to:
  /// **'Devam ederek '**
  String get continueByAcceptingPrefix;

  /// No description provided for @kvkkClarificationText.
  ///
  /// In tr, this message translates to:
  /// **'KVKK Aydınlatma Metni'**
  String get kvkkClarificationText;

  /// No description provided for @kvkkComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'KVKK metni yakında eklenecek'**
  String get kvkkComingSoon;

  /// No description provided for @andText.
  ///
  /// In tr, this message translates to:
  /// **' ve '**
  String get andText;

  /// No description provided for @userAgreement.
  ///
  /// In tr, this message translates to:
  /// **'Kullanıcı Sözleşmesi'**
  String get userAgreement;

  /// No description provided for @agreementComingSoon.
  ///
  /// In tr, this message translates to:
  /// **'Sözleşme yakında eklenecek'**
  String get agreementComingSoon;

  /// No description provided for @continueByAcceptingSuffix.
  ///
  /// In tr, this message translates to:
  /// **'\'ni kabul etmiş olursunuz.'**
  String get continueByAcceptingSuffix;

  /// No description provided for @passwordStrengthLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şifre gücü: {label}'**
  String passwordStrengthLabel(Object label);

  /// No description provided for @passwordRuleHint.
  ///
  /// In tr, this message translates to:
  /// **'En az 8 karakter, bir harf ve bir rakam içermelidir.'**
  String get passwordRuleHint;

  /// No description provided for @loginHint.
  ///
  /// In tr, this message translates to:
  /// **'Hesabınıza giriş yaparak taleplerinizi ve tekliflerinizi yönetebilirsiniz.'**
  String get loginHint;

  /// No description provided for @activeJobs.
  ///
  /// In tr, this message translates to:
  /// **'Aktif İşler'**
  String get activeJobs;

  /// No description provided for @recentOffers.
  ///
  /// In tr, this message translates to:
  /// **'Son Teklifler'**
  String get recentOffers;

  /// No description provided for @nearbyRequests.
  ///
  /// In tr, this message translates to:
  /// **'Yakındaki Talepler'**
  String get nearbyRequests;

  /// No description provided for @viewAll.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Gör'**
  String get viewAll;

  /// No description provided for @providerReviewBanner.
  ///
  /// In tr, this message translates to:
  /// **'Başvurunuz incelemede. Onay tamamlanmadan talep ve teklif işlemleri kapalı kalır.'**
  String get providerReviewBanner;

  /// No description provided for @notifications.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler'**
  String get notifications;

  /// No description provided for @helloNamePrefix.
  ///
  /// In tr, this message translates to:
  /// **'Merhaba, '**
  String get helloNamePrefix;

  /// No description provided for @activeJob.
  ///
  /// In tr, this message translates to:
  /// **'Aktif iş'**
  String get activeJob;

  /// No description provided for @newRequest.
  ///
  /// In tr, this message translates to:
  /// **'Yeni talep'**
  String get newRequest;

  /// No description provided for @noActiveJobs.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda aktif işiniz yok.'**
  String get noActiveJobs;

  /// No description provided for @noSuitableRequests.
  ///
  /// In tr, this message translates to:
  /// **'Uygun talep bulunmuyor.'**
  String get noSuitableRequests;

  /// No description provided for @noOffersYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz teklif vermediniz.'**
  String get noOffersYet;

  /// No description provided for @budgetNotSpecified.
  ///
  /// In tr, this message translates to:
  /// **'Bütçe belirtilmedi'**
  String get budgetNotSpecified;

  /// No description provided for @offerSent.
  ///
  /// In tr, this message translates to:
  /// **'Teklif Verildi'**
  String get offerSent;

  /// No description provided for @offerAccepted.
  ///
  /// In tr, this message translates to:
  /// **'Kabul Edildi'**
  String get offerAccepted;

  /// No description provided for @offerRejected.
  ///
  /// In tr, this message translates to:
  /// **'Reddedildi'**
  String get offerRejected;

  /// No description provided for @newRequestStatus.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Talep'**
  String get newRequestStatus;

  /// No description provided for @receivingOffers.
  ///
  /// In tr, this message translates to:
  /// **'Teklif Alıyor'**
  String get receivingOffers;

  /// No description provided for @inProgress.
  ///
  /// In tr, this message translates to:
  /// **'Devam Ediyor'**
  String get inProgress;

  /// No description provided for @emergencyCalls.
  ///
  /// In tr, this message translates to:
  /// **'Acil Çağrılar'**
  String get emergencyCalls;

  /// No description provided for @emergencyCallCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} acil çağrı mevcut'**
  String emergencyCallCount(Object count);

  /// No description provided for @nearbyEmergencyRequests.
  ///
  /// In tr, this message translates to:
  /// **'Yakındaki acil talepleri gör'**
  String get nearbyEmergencyRequests;

  /// No description provided for @pendingDiscountRequestCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} bekleyen indirim talebi'**
  String pendingDiscountRequestCount(Object count);

  /// No description provided for @noDiscountRequests.
  ///
  /// In tr, this message translates to:
  /// **'İndirim talebi bulunmuyor'**
  String get noDiscountRequests;

  /// No description provided for @activeCampaignCount.
  ///
  /// In tr, this message translates to:
  /// **'{count} aktif kampanya'**
  String activeCampaignCount(Object count);

  /// No description provided for @createCampaignAttractCustomers.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya oluşturun, müşteri çekin'**
  String get createCampaignAttractCustomers;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
