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
  /// **'Çalışmalarınızı koleksiyonlar halinde düzenleyin.\nHer koleksiyona birden fazla görsel ekleyebilir,\nsürükleyerek sıralayabilirsiniz.'**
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

  /// No description provided for @operationFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem tamamlanamadı. Lütfen tekrar deneyin.'**
  String get operationFailed;

  /// No description provided for @recordNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt bulunamadı.'**
  String get recordNotFound;

  /// No description provided for @permissionDenied.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem için yetkiniz yok.'**
  String get permissionDenied;

  /// No description provided for @dataValidationFailed.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilen bilgiler doğrulanamadı.'**
  String get dataValidationFailed;

  /// No description provided for @databaseError.
  ///
  /// In tr, this message translates to:
  /// **'Veritabanı işlemi tamamlanamadı.'**
  String get databaseError;

  /// No description provided for @fileTooLarge.
  ///
  /// In tr, this message translates to:
  /// **'Dosya boyutu 10 MB\'dan büyük olamaz'**
  String get fileTooLarge;

  /// No description provided for @analyzingRequest.
  ///
  /// In tr, this message translates to:
  /// **'Talep analiz ediliyor...'**
  String get analyzingRequest;

  /// No description provided for @recordingInProgress.
  ///
  /// In tr, this message translates to:
  /// **'Kayıt yapılıyor...'**
  String get recordingInProgress;

  /// No description provided for @voiceRequest.
  ///
  /// In tr, this message translates to:
  /// **'Sesli Talep Oluştur'**
  String get voiceRequest;

  /// No description provided for @stop.
  ///
  /// In tr, this message translates to:
  /// **'Durdur'**
  String get stop;

  /// No description provided for @gpsFetching.
  ///
  /// In tr, this message translates to:
  /// **'GPS konumu alınıyor...'**
  String get gpsFetching;

  /// No description provided for @selectCategory.
  ///
  /// In tr, this message translates to:
  /// **'Kategori Seçin'**
  String get selectCategory;

  /// No description provided for @categoryUnclear.
  ///
  /// In tr, this message translates to:
  /// **'Kategori net algılanamadı, lütfen kontrol edin.'**
  String get categoryUnclear;

  /// No description provided for @emergencyHelpArea.
  ///
  /// In tr, this message translates to:
  /// **'Hangi alanda acil yardıma ihtiyacınız var?'**
  String get emergencyHelpArea;

  /// No description provided for @selectCategoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kategori Seç'**
  String get selectCategoryTitle;

  /// No description provided for @emergencyHeaderInfo.
  ///
  /// In tr, this message translates to:
  /// **'Acil servis çağrısı en yakın ustalara anında iletilir. Lütfen doğru konum seçtiğinizden emin olun.'**
  String get emergencyHeaderInfo;

  /// No description provided for @sessionNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Oturum bulunamadı.'**
  String get sessionNotFound;

  /// No description provided for @sessionExpired.
  ///
  /// In tr, this message translates to:
  /// **'Oturum süreniz dolmuş. Lütfen tekrar giriş yapın.'**
  String get sessionExpired;

  /// No description provided for @recordingTooLong.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı çok uzun. Lütfen daha kısa anlatın.'**
  String get recordingTooLong;

  /// No description provided for @tooManyAttempts.
  ///
  /// In tr, this message translates to:
  /// **'Çok fazla deneme yaptınız. Lütfen biraz bekleyin.'**
  String get tooManyAttempts;

  /// No description provided for @voiceAnalysisFailed.
  ///
  /// In tr, this message translates to:
  /// **'Talep analiz edilemedi. Lütfen manuel doldurun.'**
  String get voiceAnalysisFailed;

  /// No description provided for @offerAmount.
  ///
  /// In tr, this message translates to:
  /// **'Teklif Tutarı'**
  String get offerAmount;

  /// No description provided for @enterValidAmount.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen geçerli bir tutar giriniz.'**
  String get enterValidAmount;

  /// No description provided for @jobScopeHint.
  ///
  /// In tr, this message translates to:
  /// **'İş kapsamı, dahil olan hizmetler ve notlar...'**
  String get jobScopeHint;

  /// No description provided for @estimatedDuration.
  ///
  /// In tr, this message translates to:
  /// **'Tahmini Süre'**
  String get estimatedDuration;

  /// No description provided for @enterValidDuration.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir süre girin.'**
  String get enterValidDuration;

  /// No description provided for @unit.
  ///
  /// In tr, this message translates to:
  /// **'Birim'**
  String get unit;

  /// No description provided for @dayUnit.
  ///
  /// In tr, this message translates to:
  /// **'gün'**
  String get dayUnit;

  /// No description provided for @weekUnit.
  ///
  /// In tr, this message translates to:
  /// **'hafta'**
  String get weekUnit;

  /// No description provided for @monthUnit.
  ///
  /// In tr, this message translates to:
  /// **'ay'**
  String get monthUnit;

  /// No description provided for @acceptOffer.
  ///
  /// In tr, this message translates to:
  /// **'Kabul Et'**
  String get acceptOffer;

  /// No description provided for @appointmentScheduled.
  ///
  /// In tr, this message translates to:
  /// **'Planlandı'**
  String get appointmentScheduled;

  /// No description provided for @appointmentEnRoute.
  ///
  /// In tr, this message translates to:
  /// **'Yolda'**
  String get appointmentEnRoute;

  /// No description provided for @appointmentInProgress.
  ///
  /// In tr, this message translates to:
  /// **'Devam Ediyor'**
  String get appointmentInProgress;

  /// No description provided for @appointmentCompleted.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlandı'**
  String get appointmentCompleted;

  /// No description provided for @appointmentCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edildi'**
  String get appointmentCancelled;

  /// No description provided for @paymentPending.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get paymentPending;

  /// No description provided for @paymentPaid.
  ///
  /// In tr, this message translates to:
  /// **'Ödendi'**
  String get paymentPaid;

  /// No description provided for @paymentTransferred.
  ///
  /// In tr, this message translates to:
  /// **'Aktarıldı'**
  String get paymentTransferred;

  /// No description provided for @paymentRefunded.
  ///
  /// In tr, this message translates to:
  /// **'İade Edildi'**
  String get paymentRefunded;

  /// No description provided for @paymentPartiallyRefunded.
  ///
  /// In tr, this message translates to:
  /// **'Kısmen İade Edildi'**
  String get paymentPartiallyRefunded;

  /// No description provided for @paymentFailed.
  ///
  /// In tr, this message translates to:
  /// **'Başarısız'**
  String get paymentFailed;

  /// No description provided for @paymentInfo.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme Bilgisi'**
  String get paymentInfo;

  /// No description provided for @noPaymentYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz ödeme yapılmadı.'**
  String get noPaymentYet;

  /// No description provided for @paidAmount.
  ///
  /// In tr, this message translates to:
  /// **'Ödenen Tutar'**
  String get paidAmount;

  /// No description provided for @paymentStatus.
  ///
  /// In tr, this message translates to:
  /// **'Ödeme Durumu'**
  String get paymentStatus;

  /// No description provided for @reviewThanks.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirmeniz için teşekkürler!'**
  String get reviewThanks;

  /// No description provided for @reviewSubmitFailed.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendirme gönderilemedi.'**
  String get reviewSubmitFailed;

  /// No description provided for @reviewFor.
  ///
  /// In tr, this message translates to:
  /// **'{name} için değerlendirmeniz'**
  String reviewFor(Object name);

  /// No description provided for @yourRating.
  ///
  /// In tr, this message translates to:
  /// **'Puanınız'**
  String get yourRating;

  /// No description provided for @describeExperience.
  ///
  /// In tr, this message translates to:
  /// **'Deneyiminizi kısaca anlatın (opsiyonel)'**
  String get describeExperience;

  /// No description provided for @submitReview.
  ///
  /// In tr, this message translates to:
  /// **'Değerlendir'**
  String get submitReview;

  /// No description provided for @ratingPoor.
  ///
  /// In tr, this message translates to:
  /// **'Kötü'**
  String get ratingPoor;

  /// No description provided for @ratingFair.
  ///
  /// In tr, this message translates to:
  /// **'İdare Eder'**
  String get ratingFair;

  /// No description provided for @ratingAverage.
  ///
  /// In tr, this message translates to:
  /// **'Ortalama'**
  String get ratingAverage;

  /// No description provided for @ratingGood.
  ///
  /// In tr, this message translates to:
  /// **'İyi'**
  String get ratingGood;

  /// No description provided for @ratingExcellent.
  ///
  /// In tr, this message translates to:
  /// **'Harika'**
  String get ratingExcellent;

  /// No description provided for @anonymousUser.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz Kullanıcı'**
  String get anonymousUser;

  /// No description provided for @alreadyReviewed.
  ///
  /// In tr, this message translates to:
  /// **'Bu iş için zaten değerlendirme yaptınız.'**
  String get alreadyReviewed;

  /// No description provided for @reviewProvider.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet vereni değerlendir'**
  String get reviewProvider;

  /// No description provided for @reviewCustomer.
  ///
  /// In tr, this message translates to:
  /// **'Müşteriyi değerlendir'**
  String get reviewCustomer;

  /// No description provided for @couldNotCheck.
  ///
  /// In tr, this message translates to:
  /// **'Kontrol edilemedi.'**
  String get couldNotCheck;

  /// No description provided for @deleteCollection.
  ///
  /// In tr, this message translates to:
  /// **'Koleksiyonu Sil'**
  String get deleteCollection;

  /// No description provided for @deleteCollectionConfirmation.
  ///
  /// In tr, this message translates to:
  /// **'\"{title}\" koleksiyonu ve içindeki tüm görseller kalıcı olarak silinecek. Devam etmek istiyor musunuz?'**
  String deleteCollectionConfirmation(Object title);

  /// No description provided for @deleteImage.
  ///
  /// In tr, this message translates to:
  /// **'Görseli Sil'**
  String get deleteImage;

  /// No description provided for @deleteImageConfirmation.
  ///
  /// In tr, this message translates to:
  /// **'Bu görsel kalıcı olarak silinecek.'**
  String get deleteImageConfirmation;

  /// No description provided for @delete.
  ///
  /// In tr, this message translates to:
  /// **'Sil'**
  String get delete;

  /// No description provided for @portfolioTitle.
  ///
  /// In tr, this message translates to:
  /// **'Portfolyo'**
  String get portfolioTitle;

  /// No description provided for @collectionCountSummary.
  ///
  /// In tr, this message translates to:
  /// **'{collections} koleksiyon · {images} görsel'**
  String collectionCountSummary(Object collections, Object images);

  /// No description provided for @newCollectionButton.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Koleksiyon'**
  String get newCollectionButton;

  /// No description provided for @editCollectionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Koleksiyonu Düzenle'**
  String get editCollectionTitle;

  /// No description provided for @newCollectionTitle.
  ///
  /// In tr, this message translates to:
  /// **'Yeni Koleksiyon'**
  String get newCollectionTitle;

  /// No description provided for @editCollectionHint.
  ///
  /// In tr, this message translates to:
  /// **'Başlık ve açıklamayı güncelleyin'**
  String get editCollectionHint;

  /// No description provided for @newCollectionHint.
  ///
  /// In tr, this message translates to:
  /// **'Çalışmanıza bir başlık verin'**
  String get newCollectionHint;

  /// No description provided for @title.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get title;

  /// No description provided for @titleExample.
  ///
  /// In tr, this message translates to:
  /// **'örn. Salon tadilatı'**
  String get titleExample;

  /// No description provided for @descriptionLabel.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get descriptionLabel;

  /// No description provided for @optionalShortDescription.
  ///
  /// In tr, this message translates to:
  /// **'İsteğe bağlı kısa açıklama'**
  String get optionalShortDescription;

  /// No description provided for @titleRequired.
  ///
  /// In tr, this message translates to:
  /// **'Başlık zorunludur'**
  String get titleRequired;

  /// No description provided for @updateButton.
  ///
  /// In tr, this message translates to:
  /// **'Güncelle'**
  String get updateButton;

  /// No description provided for @createCollectionButton.
  ///
  /// In tr, this message translates to:
  /// **'Koleksiyon Oluştur'**
  String get createCollectionButton;

  /// No description provided for @imageCounter.
  ///
  /// In tr, this message translates to:
  /// **'{count} görsel'**
  String imageCounter(Object count);

  /// No description provided for @imageNumber.
  ///
  /// In tr, this message translates to:
  /// **'Görsel {number}'**
  String imageNumber(Object number);

  /// No description provided for @orderFormat.
  ///
  /// In tr, this message translates to:
  /// **'Sıra: {current}/{total}'**
  String orderFormat(Object current, Object total);

  /// No description provided for @uploading.
  ///
  /// In tr, this message translates to:
  /// **'Yükleniyor...'**
  String get uploading;

  /// No description provided for @addImageButton.
  ///
  /// In tr, this message translates to:
  /// **'Görsel Ekle'**
  String get addImageButton;

  /// No description provided for @creatingYourPortfolio.
  ///
  /// In tr, this message translates to:
  /// **'Portfolyonuzu oluşturun'**
  String get creatingYourPortfolio;

  /// No description provided for @createFirstCollection.
  ///
  /// In tr, this message translates to:
  /// **'İlk Koleksiyonu Oluştur'**
  String get createFirstCollection;

  /// No description provided for @markAllAsRead.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü okundu yap'**
  String get markAllAsRead;

  /// No description provided for @notificationsLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bildirimler yüklenemedi'**
  String get notificationsLoadFailed;

  /// No description provided for @noNotificationsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bildiriminiz yok.'**
  String get noNotificationsYet;

  /// No description provided for @urgentLabel.
  ///
  /// In tr, this message translates to:
  /// **'ACİL'**
  String get urgentLabel;

  /// No description provided for @featuredLabel.
  ///
  /// In tr, this message translates to:
  /// **'Öne Çıkan'**
  String get featuredLabel;

  /// No description provided for @promotionActive.
  ///
  /// In tr, this message translates to:
  /// **'Aktif'**
  String get promotionActive;

  /// No description provided for @promotionExpired.
  ///
  /// In tr, this message translates to:
  /// **'Süresi Doldu'**
  String get promotionExpired;

  /// No description provided for @promotionCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edildi'**
  String get promotionCancelled;

  /// No description provided for @promotionUnderReview.
  ///
  /// In tr, this message translates to:
  /// **'İncelemede'**
  String get promotionUnderReview;

  /// No description provided for @txnApproved.
  ///
  /// In tr, this message translates to:
  /// **'Onaylandı'**
  String get txnApproved;

  /// No description provided for @txnPending.
  ///
  /// In tr, this message translates to:
  /// **'Bekliyor'**
  String get txnPending;

  /// No description provided for @txnUnderReview.
  ///
  /// In tr, this message translates to:
  /// **'İncelemede'**
  String get txnUnderReview;

  /// No description provided for @txnCancelled.
  ///
  /// In tr, this message translates to:
  /// **'İptal Edildi'**
  String get txnCancelled;

  /// No description provided for @txnRefunded.
  ///
  /// In tr, this message translates to:
  /// **'İade Edildi'**
  String get txnRefunded;

  /// No description provided for @txnTypeServiceReward.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Ödülü'**
  String get txnTypeServiceReward;

  /// No description provided for @txnTypeSatisfactionBonus.
  ///
  /// In tr, this message translates to:
  /// **'Memnuniyet Bonusu'**
  String get txnTypeSatisfactionBonus;

  /// No description provided for @txnTypeDissatisfactionPenalty.
  ///
  /// In tr, this message translates to:
  /// **'Memnuniyetsizlik Cezası'**
  String get txnTypeDissatisfactionPenalty;

  /// No description provided for @txnTypeDiscountHold.
  ///
  /// In tr, this message translates to:
  /// **'İndirim Transfer Beklemede'**
  String get txnTypeDiscountHold;

  /// No description provided for @txnTypeDiscountRelease.
  ///
  /// In tr, this message translates to:
  /// **'İndirim Transfer Aktarıldı'**
  String get txnTypeDiscountRelease;

  /// No description provided for @txnTypeDiscountRefund.
  ///
  /// In tr, this message translates to:
  /// **'İndirim Transfer İade'**
  String get txnTypeDiscountRefund;

  /// No description provided for @txnTypeAdSpend.
  ///
  /// In tr, this message translates to:
  /// **'Reklam Harcaması'**
  String get txnTypeAdSpend;

  /// No description provided for @txnTypeCampaignBoost.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya Öne Çıkarma'**
  String get txnTypeCampaignBoost;

  /// No description provided for @txnTypeRefund.
  ///
  /// In tr, this message translates to:
  /// **'İade'**
  String get txnTypeRefund;

  /// No description provided for @txnTypeAdminAdjustment.
  ///
  /// In tr, this message translates to:
  /// **'Admin Düzenlemesi'**
  String get txnTypeAdminAdjustment;

  /// No description provided for @campaigns.
  ///
  /// In tr, this message translates to:
  /// **'Kampanyalar'**
  String get campaigns;

  /// No description provided for @featuredCampaigns.
  ///
  /// In tr, this message translates to:
  /// **'Öne Çıkan Kampanyalar'**
  String get featuredCampaigns;

  /// No description provided for @allCampaigns.
  ///
  /// In tr, this message translates to:
  /// **'Tüm Kampanyalar'**
  String get allCampaigns;

  /// No description provided for @campaignNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya bulunamadı'**
  String get campaignNotFound;

  /// No description provided for @noActiveCampaign.
  ///
  /// In tr, this message translates to:
  /// **'Şu anda aktif kampanya bulunmuyor.'**
  String get noActiveCampaign;

  /// No description provided for @campaignDates.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya Tarihleri'**
  String get campaignDates;

  /// No description provided for @cityLabel.
  ///
  /// In tr, this message translates to:
  /// **'Şehir'**
  String get cityLabel;

  /// No description provided for @serviceRegionsLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Bölgeleri'**
  String get serviceRegionsLabel;

  /// No description provided for @createRequestWithCampaign.
  ///
  /// In tr, this message translates to:
  /// **'Bu kampanyayla talep oluştur'**
  String get createRequestWithCampaign;

  /// No description provided for @campaignImage.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya Görseli'**
  String get campaignImage;

  /// No description provided for @campaignConditions.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya Şartları'**
  String get campaignConditions;

  /// No description provided for @serviceProviderLabel.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Veren'**
  String get serviceProviderLabel;

  /// No description provided for @goToProfile.
  ///
  /// In tr, this message translates to:
  /// **'Profile Git'**
  String get goToProfile;

  /// No description provided for @allLabel.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get allLabel;

  /// No description provided for @discountPercent.
  ///
  /// In tr, this message translates to:
  /// **'%{rate} İndirim'**
  String discountPercent(Object rate);

  /// No description provided for @createCampaign.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya Oluştur'**
  String get createCampaign;

  /// No description provided for @editCampaign.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya Düzenle'**
  String get editCampaign;

  /// No description provided for @addImage.
  ///
  /// In tr, this message translates to:
  /// **'Görsel ekle'**
  String get addImage;

  /// No description provided for @changeImage.
  ///
  /// In tr, this message translates to:
  /// **'Görsel değiştir'**
  String get changeImage;

  /// No description provided for @currentImage.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut Görsel'**
  String get currentImage;

  /// No description provided for @campaignTitle.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya Başlığı'**
  String get campaignTitle;

  /// No description provided for @discountRate.
  ///
  /// In tr, this message translates to:
  /// **'İndirim Oranı'**
  String get discountRate;

  /// No description provided for @startDate.
  ///
  /// In tr, this message translates to:
  /// **'Başlangıç Tarihi'**
  String get startDate;

  /// No description provided for @endDate.
  ///
  /// In tr, this message translates to:
  /// **'Bitiş Tarihi'**
  String get endDate;

  /// No description provided for @publishCampaign.
  ///
  /// In tr, this message translates to:
  /// **'Kampanyayı Yayınla'**
  String get publishCampaign;

  /// No description provided for @saveButton.
  ///
  /// In tr, this message translates to:
  /// **'Kaydet'**
  String get saveButton;

  /// No description provided for @noneSelected.
  ///
  /// In tr, this message translates to:
  /// **'Seçilmedi'**
  String get noneSelected;

  /// No description provided for @selectDates.
  ///
  /// In tr, this message translates to:
  /// **'Lütfen başlangıç ve bitiş tarihlerini seçin.'**
  String get selectDates;

  /// No description provided for @campaignCreated.
  ///
  /// In tr, this message translates to:
  /// **'Kampanyanız başarıyla oluşturuldu.'**
  String get campaignCreated;

  /// No description provided for @campaignCreatedImageError.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya oluşturuldu, görsel yüklenemedi'**
  String get campaignCreatedImageError;

  /// No description provided for @campaignUpdated.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya güncellendi.'**
  String get campaignUpdated;

  /// No description provided for @campaignPaused.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya duraklatıldı.'**
  String get campaignPaused;

  /// No description provided for @campaignBoosted.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya öne çıkarıldı.'**
  String get campaignBoosted;

  /// No description provided for @noCampaignsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kampanyanız yok'**
  String get noCampaignsYet;

  /// No description provided for @createCampaignHint.
  ///
  /// In tr, this message translates to:
  /// **'SRV puanlarınızla kampanya oluşturun, müşteri çekin.'**
  String get createCampaignHint;

  /// No description provided for @editButton.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get editButton;

  /// No description provided for @pauseButton.
  ///
  /// In tr, this message translates to:
  /// **'Duraklat'**
  String get pauseButton;

  /// No description provided for @boostButton.
  ///
  /// In tr, this message translates to:
  /// **'Öne Çıkar'**
  String get boostButton;

  /// No description provided for @howManyDaysBoost.
  ///
  /// In tr, this message translates to:
  /// **'Kaç gün öne çıkarmak istersiniz?'**
  String get howManyDaysBoost;

  /// No description provided for @days.
  ///
  /// In tr, this message translates to:
  /// **'gün'**
  String get days;

  /// No description provided for @profilePromotion.
  ///
  /// In tr, this message translates to:
  /// **'Profil Öne Çıkarma'**
  String get profilePromotion;

  /// No description provided for @startPromotion.
  ///
  /// In tr, this message translates to:
  /// **'Öne Çıkmayı Başlat'**
  String get startPromotion;

  /// No description provided for @promotionStarted.
  ///
  /// In tr, this message translates to:
  /// **'Öne Çıkarma Başlatıldı!'**
  String get promotionStarted;

  /// No description provided for @profileCurrentlyPromoted.
  ///
  /// In tr, this message translates to:
  /// **'Profiliniz şu anda öne çıkarılmış durumda.'**
  String get profileCurrentlyPromoted;

  /// No description provided for @ok.
  ///
  /// In tr, this message translates to:
  /// **'Tamam'**
  String get ok;

  /// No description provided for @srvBalance.
  ///
  /// In tr, this message translates to:
  /// **'SRV Bakiyeniz'**
  String get srvBalance;

  /// No description provided for @available.
  ///
  /// In tr, this message translates to:
  /// **'Mevcut'**
  String get available;

  /// No description provided for @srvRate.
  ///
  /// In tr, this message translates to:
  /// **'20 SRV = 1 günlük profil öne çıkarma'**
  String get srvRate;

  /// No description provided for @promotionBenefit1.
  ///
  /// In tr, this message translates to:
  /// **'Kategori sayfasında üst sıralarda görünün'**
  String get promotionBenefit1;

  /// No description provided for @promotionBenefit2.
  ///
  /// In tr, this message translates to:
  /// **'Şehir bazlı listede öne çıkın'**
  String get promotionBenefit2;

  /// No description provided for @promotionBenefit3.
  ///
  /// In tr, this message translates to:
  /// **'Profilinizde öne çıkan rozeti görünsün'**
  String get promotionBenefit3;

  /// No description provided for @advantages.
  ///
  /// In tr, this message translates to:
  /// **'Avantajlar'**
  String get advantages;

  /// No description provided for @activePromotion.
  ///
  /// In tr, this message translates to:
  /// **'Aktif Öne Çıkarma'**
  String get activePromotion;

  /// No description provided for @promotionPackage.
  ///
  /// In tr, this message translates to:
  /// **'Paket'**
  String get promotionPackage;

  /// No description provided for @promotionAmount.
  ///
  /// In tr, this message translates to:
  /// **'Tutar'**
  String get promotionAmount;

  /// No description provided for @irreversibleAction.
  ///
  /// In tr, this message translates to:
  /// **'Bu işlem geri alınamaz.'**
  String get irreversibleAction;

  /// No description provided for @promotionHistory.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş Öne Çıkmalar'**
  String get promotionHistory;

  /// No description provided for @historyEmpty.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş öne çıkarma bulunmuyor.'**
  String get historyEmpty;

  /// No description provided for @noPromotionYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz öne çıkarma yok'**
  String get noPromotionYet;

  /// No description provided for @promotionHint.
  ///
  /// In tr, this message translates to:
  /// **'SRV puanlarınızla profilinizi öne çıkarın, daha fazla müşteriye ulaşın.'**
  String get promotionHint;

  /// No description provided for @hoursLeft.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saat kaldı'**
  String hoursLeft(Object hours);

  /// No description provided for @daysHoursLeft.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün {hours} saat kaldı'**
  String daysHoursLeft(Object days, Object hours);

  /// No description provided for @noIncomingDiscounts.
  ///
  /// In tr, this message translates to:
  /// **'Henüz gelen bir SRV indirim talebi bulunmuyor.'**
  String get noIncomingDiscounts;

  /// No description provided for @customerLabel.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri: {name}'**
  String customerLabel(Object name);

  /// No description provided for @requestLabel.
  ///
  /// In tr, this message translates to:
  /// **'Talep: {title}'**
  String requestLabel(Object title);

  /// No description provided for @srvDiscountAmount.
  ///
  /// In tr, this message translates to:
  /// **'{points} SRV = %{rate} indirim'**
  String srvDiscountAmount(Object points, Object rate);

  /// No description provided for @waitingAcceptance.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet tamamlanınca aktarılacak'**
  String get waitingAcceptance;

  /// No description provided for @refundedStatus.
  ///
  /// In tr, this message translates to:
  /// **'İade edildi'**
  String get refundedStatus;

  /// No description provided for @acceptButton.
  ///
  /// In tr, this message translates to:
  /// **'Kabul Et'**
  String get acceptButton;

  /// No description provided for @rejectButton.
  ///
  /// In tr, this message translates to:
  /// **'Reddet'**
  String get rejectButton;

  /// No description provided for @serviceCompletion.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Onayı'**
  String get serviceCompletion;

  /// No description provided for @confirming.
  ///
  /// In tr, this message translates to:
  /// **'Onaylanıyor...'**
  String get confirming;

  /// No description provided for @jobSummary.
  ///
  /// In tr, this message translates to:
  /// **'İş Özeti'**
  String get jobSummary;

  /// No description provided for @serviceCompletedMessage.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet tamamlandı. Lütfen memnuniyet durumunuzu belirtin.'**
  String get serviceCompletedMessage;

  /// No description provided for @serviceConfirmed.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet Onaylandı'**
  String get serviceConfirmed;

  /// No description provided for @congratulationsPoints.
  ///
  /// In tr, this message translates to:
  /// **'Tebrikler! {earned} SRV Puan kazandınız.'**
  String congratulationsPoints(Object earned);

  /// No description provided for @totalSrvBalance.
  ///
  /// In tr, this message translates to:
  /// **'Toplam SRV Bakiyeniz: {total}'**
  String totalSrvBalance(Object total);

  /// No description provided for @serviceEarnSrv.
  ///
  /// In tr, this message translates to:
  /// **'Hizmeti doğruladığınızda 10 SRV Puan kazanırsınız.'**
  String get serviceEarnSrv;

  /// No description provided for @satisfied.
  ///
  /// In tr, this message translates to:
  /// **'Memnun kaldım'**
  String get satisfied;

  /// No description provided for @satisfiedDesc.
  ///
  /// In tr, this message translates to:
  /// **'Hizmetten memnun kaldım.'**
  String get satisfiedDesc;

  /// No description provided for @providerEarnSrv.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren +5 SRV kazanır'**
  String get providerEarnSrv;

  /// No description provided for @neutral.
  ///
  /// In tr, this message translates to:
  /// **'Orta / Kararsızım'**
  String get neutral;

  /// No description provided for @neutralDesc.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet orta seviyedeydi.'**
  String get neutralDesc;

  /// No description provided for @providerNoSrv.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren 0 SRV kazanır'**
  String get providerNoSrv;

  /// No description provided for @dissatisfied.
  ///
  /// In tr, this message translates to:
  /// **'Memnun kalmadım'**
  String get dissatisfied;

  /// No description provided for @dissatisfiedDesc.
  ///
  /// In tr, this message translates to:
  /// **'Hizmetten memnun kalmadım.'**
  String get dissatisfiedDesc;

  /// No description provided for @providerLoseSrv.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren -5 SRV kaybeder'**
  String get providerLoseSrv;

  /// No description provided for @reportIssue.
  ///
  /// In tr, this message translates to:
  /// **'Sorun Bildir'**
  String get reportIssue;

  /// No description provided for @reportIssueDesc.
  ///
  /// In tr, this message translates to:
  /// **'Yaşadığınız sorunu destek ekibimize bildirmek için iletişime geçebilirsiniz. Bildirdiğiniz sorun incelenecek ve size dönüş yapılacaktır.'**
  String get reportIssueDesc;

  /// No description provided for @close.
  ///
  /// In tr, this message translates to:
  /// **'Kapat'**
  String get close;

  /// No description provided for @issueReported.
  ///
  /// In tr, this message translates to:
  /// **'Destek ekibine bildirim gönderildi.'**
  String get issueReported;

  /// No description provided for @report.
  ///
  /// In tr, this message translates to:
  /// **'Bildir'**
  String get report;

  /// No description provided for @discountRequest.
  ///
  /// In tr, this message translates to:
  /// **'SRV ile İndirim'**
  String get discountRequest;

  /// No description provided for @discountRequestSent.
  ///
  /// In tr, this message translates to:
  /// **'İndirim talebiniz başarıyla gönderildi.'**
  String get discountRequestSent;

  /// No description provided for @requestDiscount.
  ///
  /// In tr, this message translates to:
  /// **'İndirim Talep Et'**
  String get requestDiscount;

  /// No description provided for @discountRequiredInfo.
  ///
  /// In tr, this message translates to:
  /// **'İndirim talebi için 40 SRV gerekir. Mevcut bakiyeniz: {balance} SRV.'**
  String discountRequiredInfo(Object balance);

  /// No description provided for @offerDetail.
  ///
  /// In tr, this message translates to:
  /// **'Teklif Detayı'**
  String get offerDetail;

  /// No description provided for @sendSrvGetDiscount.
  ///
  /// In tr, this message translates to:
  /// **'40 SRV gönder, %10 indirim kazan'**
  String get sendSrvGetDiscount;

  /// No description provided for @selectedOfferDiscount.
  ///
  /// In tr, this message translates to:
  /// **'Seçili teklif için %10 indirim'**
  String get selectedOfferDiscount;

  /// No description provided for @srvHoldInfo.
  ///
  /// In tr, this message translates to:
  /// **'40 SRV Puanınız beklemeye alınır, hizmet veren kabul ederse hizmet tamamlandığında aktarılır.'**
  String get srvHoldInfo;

  /// No description provided for @loyaltyStatus.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat Durumum'**
  String get loyaltyStatus;

  /// No description provided for @loyaltyLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat bilgisi yüklenemedi.'**
  String get loyaltyLoadFailed;

  /// No description provided for @noLoyaltyRecord.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir sadakat kaydınız bulunmuyor.'**
  String get noLoyaltyRecord;

  /// No description provided for @loyaltyDescription.
  ///
  /// In tr, this message translates to:
  /// **'Aynı hizmet verenden 6 hizmet aldığınızda bir sonraki hizmetinizde %10 indirim kazanırsınız.'**
  String get loyaltyDescription;

  /// No description provided for @noActiveLoyalty.
  ///
  /// In tr, this message translates to:
  /// **'Aktif sadakat kaydınız bulunmuyor.'**
  String get noActiveLoyalty;

  /// No description provided for @loyaltyDetail.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat Detayı'**
  String get loyaltyDetail;

  /// No description provided for @loyaltyProgram.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat Programı'**
  String get loyaltyProgram;

  /// No description provided for @loyaltyProgress.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat İlerlemesi'**
  String get loyaltyProgress;

  /// No description provided for @completedServices.
  ///
  /// In tr, this message translates to:
  /// **'Tamamlanan hizmet: {completed}/{target}'**
  String completedServices(Object completed, Object target);

  /// No description provided for @rewardUnlocked.
  ///
  /// In tr, this message translates to:
  /// **'Ödül Kazandınız!'**
  String get rewardUnlocked;

  /// No description provided for @rewardDescription.
  ///
  /// In tr, this message translates to:
  /// **'Kazandığınız hak: 6. hizmette %10 indirim'**
  String get rewardDescription;

  /// No description provided for @rewardValid.
  ///
  /// In tr, this message translates to:
  /// **'Bir sonraki hizmet talebinizde geçerlidir.'**
  String get rewardValid;

  /// No description provided for @rewardLocked.
  ///
  /// In tr, this message translates to:
  /// **'Ödül Henüz Kilitli'**
  String get rewardLocked;

  /// No description provided for @rewardLockedDesc.
  ///
  /// In tr, this message translates to:
  /// **'{target} hizmet tamamladığınızda %10 indirim hakkı kazanacaksınız.'**
  String rewardLockedDesc(Object target);

  /// No description provided for @remainingServices.
  ///
  /// In tr, this message translates to:
  /// **'Kalan: {remaining} hizmet'**
  String remainingServices(Object remaining);

  /// No description provided for @howLoyaltyWorks.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat Programı Nasıl Çalışır?'**
  String get howLoyaltyWorks;

  /// No description provided for @loyaltyStep1.
  ///
  /// In tr, this message translates to:
  /// **'Aynı hizmet verenden hizmet almaya devam edin.'**
  String get loyaltyStep1;

  /// No description provided for @loyaltyStep2.
  ///
  /// In tr, this message translates to:
  /// **'5 hizmet tamamlandığında %10 indirim hakkı kazanın.'**
  String get loyaltyStep2;

  /// No description provided for @loyaltyStep3.
  ///
  /// In tr, this message translates to:
  /// **'Hakkınızı bir sonraki teklifte kullanın.'**
  String get loyaltyStep3;

  /// No description provided for @loyaltyStep4.
  ///
  /// In tr, this message translates to:
  /// **'Döngü yeniden başlar, sadakat ödülleri süreklidir.'**
  String get loyaltyStep4;

  /// No description provided for @loyaltyDiscountInfo.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat indiriminiz, bu hizmet verenden aldiginiz tekliflerde otomatik olarak gorunur. Teklif detayinda \"Sadakat Indirimini Kullan\" secenegi ile uygulayabilirsiniz.'**
  String get loyaltyDiscountInfo;

  /// No description provided for @transactionHistory.
  ///
  /// In tr, this message translates to:
  /// **'SRV Puan Geçmişi'**
  String get transactionHistory;

  /// No description provided for @transactionHistoryFailed.
  ///
  /// In tr, this message translates to:
  /// **'İşlem geçmişi yüklenemedi.'**
  String get transactionHistoryFailed;

  /// No description provided for @noTransactionsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir SRV işleminiz bulunmuyor.'**
  String get noTransactionsYet;

  /// No description provided for @walletLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Cüzdan bilgisi yüklenemedi.'**
  String get walletLoadFailed;

  /// No description provided for @noWalletMsg.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir SRV cüzdanınız bulunmuyor. Hizmetleriniz tamamlanıp onaylandıkça cüzdanınız aktifleşir.'**
  String get noWalletMsg;

  /// No description provided for @noWalletShortMsg.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir SRV cüzdanınız bulunmuyor.'**
  String get noWalletShortMsg;

  /// No description provided for @availableSrv.
  ///
  /// In tr, this message translates to:
  /// **'Kullanılabilir SRV Puan'**
  String get availableSrv;

  /// No description provided for @spent.
  ///
  /// In tr, this message translates to:
  /// **'Harcanan'**
  String get spent;

  /// No description provided for @frozen.
  ///
  /// In tr, this message translates to:
  /// **'Dondurulan'**
  String get frozen;

  /// No description provided for @sentSpent.
  ///
  /// In tr, this message translates to:
  /// **'Gönderilen / Harcanan'**
  String get sentSpent;

  /// No description provided for @pointsHistory.
  ///
  /// In tr, this message translates to:
  /// **'Puan Geçmişi'**
  String get pointsHistory;

  /// No description provided for @loyaltyStatusNav.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat Durumum'**
  String get loyaltyStatusNav;

  /// No description provided for @mySrvWallet.
  ///
  /// In tr, this message translates to:
  /// **'SRV Cüzdanım'**
  String get mySrvWallet;

  /// No description provided for @goToOffers.
  ///
  /// In tr, this message translates to:
  /// **'Tekliflerime Git'**
  String get goToOffers;

  /// No description provided for @promotionStartFailed.
  ///
  /// In tr, this message translates to:
  /// **'Öne çıkarma başlatılamadı'**
  String get promotionStartFailed;

  /// No description provided for @requestSendFailed.
  ///
  /// In tr, this message translates to:
  /// **'Talep gönderilemedi'**
  String get requestSendFailed;

  /// No description provided for @loyaltyDiscountFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat indirimi uygulanamadı'**
  String get loyaltyDiscountFailed;

  /// No description provided for @campaignCreateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya oluşturulamadı'**
  String get campaignCreateFailed;

  /// No description provided for @campaignUpdateFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya güncellenemedi'**
  String get campaignUpdateFailed;

  /// No description provided for @campaignPauseFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya duraklatılamadı'**
  String get campaignPauseFailed;

  /// No description provided for @campaignBoostFailed.
  ///
  /// In tr, this message translates to:
  /// **'Kampanya öne çıkarılamadı'**
  String get campaignBoostFailed;

  /// No description provided for @imageUploadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Görsel yüklenemedi'**
  String get imageUploadFailed;

  /// No description provided for @srvWalletNav.
  ///
  /// In tr, this message translates to:
  /// **'SRV Cüzdanım'**
  String get srvWalletNav;

  /// No description provided for @srvTransactionsNav.
  ///
  /// In tr, this message translates to:
  /// **'SRV Puan Geçmişi'**
  String get srvTransactionsNav;

  /// No description provided for @selectCategoryPrompt.
  ///
  /// In tr, this message translates to:
  /// **'Kategori seçin'**
  String get selectCategoryPrompt;

  /// No description provided for @fileTypeRestriction.
  ///
  /// In tr, this message translates to:
  /// **'Sadece JPEG, PNG ve WEBP kabul edilir.'**
  String get fileTypeRestriction;

  /// No description provided for @offerNumber.
  ///
  /// In tr, this message translates to:
  /// **'Teklif No: {id}'**
  String offerNumber(Object id);

  /// No description provided for @jobNumber.
  ///
  /// In tr, this message translates to:
  /// **'İş No: {id}'**
  String jobNumber(Object id);

  /// No description provided for @providerEarnSrvBonus.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren +5 SRV kazanır'**
  String get providerEarnSrvBonus;

  /// No description provided for @messageFromOtpError.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı durdurulamadı'**
  String get messageFromOtpError;

  /// No description provided for @messageFromLocationUpdateError.
  ///
  /// In tr, this message translates to:
  /// **'Konum güncellenemedi'**
  String get messageFromLocationUpdateError;

  /// No description provided for @messageFromLiveLocationError.
  ///
  /// In tr, this message translates to:
  /// **'Canlı konum hatası'**
  String get messageFromLiveLocationError;

  /// No description provided for @recordingStartFailed.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı başlatılamadı'**
  String get recordingStartFailed;

  /// No description provided for @recordingStopFailed.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı durdurulamadı'**
  String get recordingStopFailed;

  /// No description provided for @recordingFetchFailed.
  ///
  /// In tr, this message translates to:
  /// **'Ses kaydı alınamadı. Lütfen tekrar deneyin.'**
  String get recordingFetchFailed;

  /// No description provided for @microphoneRequired.
  ///
  /// In tr, this message translates to:
  /// **'Mikrofon izni olmadan sesli talep oluşturulamaz.'**
  String get microphoneRequired;

  /// No description provided for @emergencyCallFailed.
  ///
  /// In tr, this message translates to:
  /// **'Acil çağrı oluşturulamadı'**
  String get emergencyCallFailed;

  /// No description provided for @validationRequired.
  ///
  /// In tr, this message translates to:
  /// **'{label} zorunludur'**
  String validationRequired(Object label);

  /// No description provided for @validationMinLength.
  ///
  /// In tr, this message translates to:
  /// **'{label} en az {min} karakter olmalıdır'**
  String validationMinLength(Object label, Object min);

  /// No description provided for @validationMaxLength.
  ///
  /// In tr, this message translates to:
  /// **'{label} en fazla {max} karakter olabilir'**
  String validationMaxLength(Object label, Object max);

  /// No description provided for @validationPhone.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir telefon numarası giriniz (5xxxxxxxxx)'**
  String get validationPhone;

  /// No description provided for @validationEmail.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir e-posta adresi giriniz'**
  String get validationEmail;

  /// No description provided for @validationPasswordRequired.
  ///
  /// In tr, this message translates to:
  /// **'Şifre zorunludur'**
  String get validationPasswordRequired;

  /// No description provided for @validationPasswordMinLength.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az 8 karakter olmalıdır'**
  String get validationPasswordMinLength;

  /// No description provided for @validationPasswordLetter.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az bir harf içermelidir'**
  String get validationPasswordLetter;

  /// No description provided for @validationPasswordDigit.
  ///
  /// In tr, this message translates to:
  /// **'Şifre en az bir rakam içermelidir'**
  String get validationPasswordDigit;

  /// No description provided for @validationTcknLength.
  ///
  /// In tr, this message translates to:
  /// **'TC Kimlik Numarası 11 haneli olmalıdır'**
  String get validationTcknLength;

  /// No description provided for @validationTcknInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir TC Kimlik Numarası giriniz'**
  String get validationTcknInvalid;

  /// No description provided for @validationIbanFormat.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir IBAN giriniz (TR ile başlamalı, 26 haneli)'**
  String get validationIbanFormat;

  /// No description provided for @validationIbanInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir IBAN giriniz'**
  String get validationIbanInvalid;

  /// No description provided for @validationTaxNumberLength.
  ///
  /// In tr, this message translates to:
  /// **'Vergi numarası 10 haneli olmalıdır'**
  String get validationTaxNumberLength;

  /// No description provided for @validationTaxNumberInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Geçerli bir vergi numarası giriniz'**
  String get validationTaxNumberInvalid;

  /// No description provided for @validationNumber.
  ///
  /// In tr, this message translates to:
  /// **'{label} geçerli bir sayı olmalıdır'**
  String validationNumber(Object label);

  /// No description provided for @validationPositive.
  ///
  /// In tr, this message translates to:
  /// **'{label} sıfırdan büyük olmalıdır'**
  String validationPositive(Object label);

  /// No description provided for @validationMin.
  ///
  /// In tr, this message translates to:
  /// **'{label} en az {min} olmalıdır'**
  String validationMin(Object label, Object min);

  /// No description provided for @validationMax.
  ///
  /// In tr, this message translates to:
  /// **'{label} en fazla {max} olabilir'**
  String validationMax(Object label, Object max);

  /// No description provided for @validationInteger.
  ///
  /// In tr, this message translates to:
  /// **'{label} tam sayı olmalıdır'**
  String validationInteger(Object label);

  /// No description provided for @validationRatingNumber.
  ///
  /// In tr, this message translates to:
  /// **'Puan geçerli bir sayı olmalıdır'**
  String get validationRatingNumber;

  /// No description provided for @validationRatingRange.
  ///
  /// In tr, this message translates to:
  /// **'Puan 1 ile 5 arasında olmalıdır'**
  String get validationRatingRange;

  /// No description provided for @validationFutureDate.
  ///
  /// In tr, this message translates to:
  /// **'{label} bugünden sonraki bir tarih olmalıdır'**
  String validationFutureDate(Object label);

  /// No description provided for @validationBudgetRange.
  ///
  /// In tr, this message translates to:
  /// **'Minimum bütçe maksimum bütçeden büyük olamaz'**
  String get validationBudgetRange;

  /// No description provided for @daysLeftShort.
  ///
  /// In tr, this message translates to:
  /// **'{days} gün {hours} saat kaldı'**
  String daysLeftShort(Object days, Object hours);

  /// No description provided for @hoursLeftShort.
  ///
  /// In tr, this message translates to:
  /// **'{hours} saat kaldı'**
  String hoursLeftShort(Object hours);

  /// No description provided for @campaignRemovedOrExpired.
  ///
  /// In tr, this message translates to:
  /// **'Bu kampanya kaldırılmış veya süresi dolmuş olabilir.'**
  String get campaignRemovedOrExpired;

  /// No description provided for @promotionHistoryTitle.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş Öne Çıkmalar'**
  String get promotionHistoryTitle;

  /// No description provided for @noPromotionHistory.
  ///
  /// In tr, this message translates to:
  /// **'Geçmiş öne çıkarma bulunmuyor.'**
  String get noPromotionHistory;

  /// No description provided for @noTransactionsFound.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir SRV işleminiz bulunmuyor.'**
  String get noTransactionsFound;

  /// No description provided for @noLoyaltyRecordFound.
  ///
  /// In tr, this message translates to:
  /// **'Henüz bir sadakat kaydınız bulunmuyor.'**
  String get noLoyaltyRecordFound;

  /// No description provided for @promotionError.
  ///
  /// In tr, this message translates to:
  /// **'Bir hata oluştu'**
  String get promotionError;

  /// No description provided for @balanceLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Bakiye yüklenemedi'**
  String get balanceLoadFailed;

  /// No description provided for @discountRequestSuccess.
  ///
  /// In tr, this message translates to:
  /// **'İndirim talebiniz başarıyla gönderildi.'**
  String get discountRequestSuccess;

  /// No description provided for @loyaltyInfoLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sadakat bilgisi yüklenemedi.'**
  String get loyaltyInfoLoadFailed;

  /// No description provided for @waitingLabel.
  ///
  /// In tr, this message translates to:
  /// **'Beklemede'**
  String get waitingLabel;

  /// No description provided for @today.
  ///
  /// In tr, this message translates to:
  /// **'Bugün'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In tr, this message translates to:
  /// **'Dün'**
  String get yesterday;

  /// No description provided for @sendImage.
  ///
  /// In tr, this message translates to:
  /// **'Görsel ekle'**
  String get sendImage;

  /// No description provided for @writeMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj yazın...'**
  String get writeMessage;

  /// No description provided for @imageLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Görsel yüklenemedi'**
  String get imageLoadFailed;

  /// No description provided for @editMessage.
  ///
  /// In tr, this message translates to:
  /// **'Düzenle'**
  String get editMessage;

  /// No description provided for @deleteMessage.
  ///
  /// In tr, this message translates to:
  /// **'Mesajı Sil'**
  String get deleteMessage;

  /// No description provided for @deleteMessageConfirm.
  ///
  /// In tr, this message translates to:
  /// **'Bu mesaj silinecek. Bu işlem geri alınamaz.'**
  String get deleteMessageConfirm;

  /// No description provided for @editedSuffix.
  ///
  /// In tr, this message translates to:
  /// **'düzenlendi '**
  String get editedSuffix;

  /// No description provided for @locationUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Konum açılamadı.'**
  String get locationUnavailable;

  /// No description provided for @locationShared.
  ///
  /// In tr, this message translates to:
  /// **'Konum paylaşıldı'**
  String get locationShared;

  /// No description provided for @openInMap.
  ///
  /// In tr, this message translates to:
  /// **'Haritada aç'**
  String get openInMap;

  /// No description provided for @noMessagesYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mesaj yok.'**
  String get noMessagesYet;

  /// No description provided for @sendFirstMessage.
  ///
  /// In tr, this message translates to:
  /// **'İlk mesajı göndererek detayları netleştirin.'**
  String get sendFirstMessage;

  /// No description provided for @conversationEmptyProvider.
  ///
  /// In tr, this message translates to:
  /// **'Kabul edilen işlerinizde müşterilerle buradan yazışabilirsiniz.'**
  String get conversationEmptyProvider;

  /// No description provided for @conversationEmptyCustomer.
  ///
  /// In tr, this message translates to:
  /// **'Teklif kabul edildiğinde sohbetler burada görünür.'**
  String get conversationEmptyCustomer;

  /// No description provided for @noConversationsYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz mesajlaşmanız bulunmuyor.'**
  String get noConversationsYet;

  /// No description provided for @removeConversation.
  ///
  /// In tr, this message translates to:
  /// **'Bu sohbet mesajlar listenizden kaldırılacak.'**
  String get removeConversation;

  /// No description provided for @searchMessageOrPerson.
  ///
  /// In tr, this message translates to:
  /// **'Mesaj veya kişi ara...'**
  String get searchMessageOrPerson;

  /// No description provided for @noResultsFound.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı.'**
  String get noResultsFound;

  /// No description provided for @unknownUser.
  ///
  /// In tr, this message translates to:
  /// **'Bilinmeyen Kullanıcı'**
  String get unknownUser;

  /// No description provided for @messageFromChat.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet başlatılamadı.'**
  String get messageFromChat;

  /// No description provided for @appointmentNotCreated.
  ///
  /// In tr, this message translates to:
  /// **'Henüz randevu oluşturulmadı.'**
  String get appointmentNotCreated;

  /// No description provided for @appointmentAfterApproval.
  ///
  /// In tr, this message translates to:
  /// **'Randevu müşteri onayı sonrası görünür.'**
  String get appointmentAfterApproval;

  /// No description provided for @jobInfoNotFound.
  ///
  /// In tr, this message translates to:
  /// **'İş bilgisi bulunamadı.'**
  String get jobInfoNotFound;

  /// No description provided for @offerInfoNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Teklif bilgisi bulunamadı.'**
  String get offerInfoNotFound;

  /// No description provided for @locationInfoNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Konum bilgisi bulunamadı.'**
  String get locationInfoNotFound;

  /// No description provided for @chatLoadFailed.
  ///
  /// In tr, this message translates to:
  /// **'Sohbet bilgisi yüklenemedi.'**
  String get chatLoadFailed;

  /// No description provided for @customer.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri'**
  String get customer;

  /// No description provided for @customerPhone.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri telefonu'**
  String get customerPhone;

  /// No description provided for @noCustomerReviews.
  ///
  /// In tr, this message translates to:
  /// **'Bu müşteri için henüz yorum yok.'**
  String get noCustomerReviews;

  /// No description provided for @customerReviewsFailed.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri yorumları yüklenemedi.'**
  String get customerReviewsFailed;

  /// No description provided for @profileInfoNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Profil bilgisi bulunamadı.'**
  String get profileInfoNotFound;

  /// No description provided for @customerInfoNotLoaded.
  ///
  /// In tr, this message translates to:
  /// **'Müşteri bilgisi henüz yüklenmedi.'**
  String get customerInfoNotLoaded;

  /// No description provided for @messageProvider.
  ///
  /// In tr, this message translates to:
  /// **'Ustaya Mesaj At'**
  String get messageProvider;

  /// No description provided for @messageCustomer.
  ///
  /// In tr, this message translates to:
  /// **'Müşteriye Mesaj At'**
  String get messageCustomer;

  /// No description provided for @messaging.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlaşma'**
  String get messaging;

  /// No description provided for @opening.
  ///
  /// In tr, this message translates to:
  /// **'Açılıyor...'**
  String get opening;

  /// No description provided for @messagingFailed.
  ///
  /// In tr, this message translates to:
  /// **'Mesajlaşma başlatılamadı.'**
  String get messagingFailed;

  /// No description provided for @srvDiscountTitle.
  ///
  /// In tr, this message translates to:
  /// **'SRV Puan ile İndirim'**
  String get srvDiscountTitle;

  /// No description provided for @srvDiscountDescription.
  ///
  /// In tr, this message translates to:
  /// **'40 SRV puanınızla bu hizmetten %10 indirim talep edebilirsiniz.'**
  String get srvDiscountDescription;

  /// No description provided for @srvDiscountUnavailable.
  ///
  /// In tr, this message translates to:
  /// **'Bu teklif için indirim talebi şu anda yapılamaz.'**
  String get srvDiscountUnavailable;

  /// No description provided for @srvDiscountNotEnough.
  ///
  /// In tr, this message translates to:
  /// **'İndirim talebi için 40 SRV puan gerekiyor. Bakiyeniz: {balance} SRV'**
  String srvDiscountNotEnough(Object balance);

  /// No description provided for @srvDiscountRequestButton.
  ///
  /// In tr, this message translates to:
  /// **'SRV ile İndirim Talep Et'**
  String get srvDiscountRequestButton;

  /// No description provided for @discountTransferRelease.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet tamamlanınca aktarılacak'**
  String get discountTransferRelease;

  /// No description provided for @discountTransferRefund.
  ///
  /// In tr, this message translates to:
  /// **'İade edildi'**
  String get discountTransferRefund;

  /// No description provided for @offerClosedForOffers.
  ///
  /// In tr, this message translates to:
  /// **'Bu talep teklif almaya kapalı.'**
  String get offerClosedForOffers;

  /// No description provided for @offerNeedApplication.
  ///
  /// In tr, this message translates to:
  /// **'Teklif verebilmek için başvurunuzun onaylanması gerekiyor.'**
  String get offerNeedApplication;

  /// No description provided for @offerCategoryMismatch.
  ///
  /// In tr, this message translates to:
  /// **'Bu talep hizmet kategorinizle eşleşmiyor.'**
  String get offerCategoryMismatch;

  /// No description provided for @offerProviderInfoNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren bilgisi bulunamadı.'**
  String get offerProviderInfoNotFound;

  /// No description provided for @offerSentSuccessfully.
  ///
  /// In tr, this message translates to:
  /// **'Teklifiniz başarıyla gönderildi.'**
  String get offerSentSuccessfully;

  /// No description provided for @providerInfoNotFound.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren bilgisi bulunamadı.'**
  String get providerInfoNotFound;

  /// No description provided for @allFilter.
  ///
  /// In tr, this message translates to:
  /// **'Tümü'**
  String get allFilter;

  /// No description provided for @cityFilter.
  ///
  /// In tr, this message translates to:
  /// **'Şehir'**
  String get cityFilter;

  /// No description provided for @cityExample.
  ///
  /// In tr, this message translates to:
  /// **'Örn: İstanbul'**
  String get cityExample;

  /// No description provided for @districtFilter.
  ///
  /// In tr, this message translates to:
  /// **'İlçe'**
  String get districtFilter;

  /// No description provided for @districtExample.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Kadıköy'**
  String get districtExample;

  /// No description provided for @sortBy.
  ///
  /// In tr, this message translates to:
  /// **'Sıralama'**
  String get sortBy;

  /// No description provided for @sortByRating.
  ///
  /// In tr, this message translates to:
  /// **'Puana göre'**
  String get sortByRating;

  /// No description provided for @sortByReviews.
  ///
  /// In tr, this message translates to:
  /// **'Yorum sayısına göre'**
  String get sortByReviews;

  /// No description provided for @sortByJobs.
  ///
  /// In tr, this message translates to:
  /// **'İş sayısına göre'**
  String get sortByJobs;

  /// No description provided for @noResultsForFilters.
  ///
  /// In tr, this message translates to:
  /// **'Filtrelere uygun sonuç bulunamadı'**
  String get noResultsForFilters;

  /// No description provided for @noResultsFoundCatalog.
  ///
  /// In tr, this message translates to:
  /// **'Sonuç bulunamadı'**
  String get noResultsFoundCatalog;

  /// No description provided for @tryChangingFilters.
  ///
  /// In tr, this message translates to:
  /// **'Filtreleri değiştirmeyi deneyin.'**
  String get tryChangingFilters;

  /// No description provided for @noProviderFoundForSearch.
  ///
  /// In tr, this message translates to:
  /// **'Aramanızla ilgili hizmet veren bulunamadı.'**
  String get noProviderFoundForSearch;

  /// No description provided for @unnamedProvider.
  ///
  /// In tr, this message translates to:
  /// **'İsimsiz'**
  String get unnamedProvider;

  /// No description provided for @removeFromFavorites.
  ///
  /// In tr, this message translates to:
  /// **'Favorilerden Çıkar'**
  String get removeFromFavorites;

  /// No description provided for @addToFavorites.
  ///
  /// In tr, this message translates to:
  /// **'Favorilere Ekle'**
  String get addToFavorites;

  /// No description provided for @loadingFailed.
  ///
  /// In tr, this message translates to:
  /// **'Yüklenemedi'**
  String get loadingFailed;

  /// No description provided for @providerNotFoundShort.
  ///
  /// In tr, this message translates to:
  /// **'Hizmet veren bulunamadı.'**
  String get providerNotFoundShort;

  /// No description provided for @myFavoriteProviders.
  ///
  /// In tr, this message translates to:
  /// **'Favori Ustalarım'**
  String get myFavoriteProviders;

  /// No description provided for @featureOnlyForCustomers.
  ///
  /// In tr, this message translates to:
  /// **'Bu özellik sadece müşteriler içindir.'**
  String get featureOnlyForCustomers;

  /// No description provided for @noFavoriteProviders.
  ///
  /// In tr, this message translates to:
  /// **'Henüz favori ustanız yok.'**
  String get noFavoriteProviders;

  /// No description provided for @dragMapToSetLocation.
  ///
  /// In tr, this message translates to:
  /// **'Harita üzerinde iğneyi sürükleyerek tam konumu seçin.'**
  String get dragMapToSetLocation;

  /// No description provided for @noCategoriesYet.
  ///
  /// In tr, this message translates to:
  /// **'Henüz kategori bulunmuyor.'**
  String get noCategoriesYet;

  /// No description provided for @categoriesLoadFailedShort.
  ///
  /// In tr, this message translates to:
  /// **'Kategoriler yüklenemedi.'**
  String get categoriesLoadFailedShort;

  /// No description provided for @selectCategoryToContinue.
  ///
  /// In tr, this message translates to:
  /// **'Devam etmek için bir kategori seçin.'**
  String get selectCategoryToContinue;

  /// No description provided for @jobDetailsTitle.
  ///
  /// In tr, this message translates to:
  /// **'İş Detayları'**
  String get jobDetailsTitle;

  /// No description provided for @titleField.
  ///
  /// In tr, this message translates to:
  /// **'Başlık'**
  String get titleField;

  /// No description provided for @titleExampleJob.
  ///
  /// In tr, this message translates to:
  /// **'Örn: Klima montajı yapılacak'**
  String get titleExampleJob;

  /// No description provided for @descriptionField.
  ///
  /// In tr, this message translates to:
  /// **'Açıklama'**
  String get descriptionField;

  /// No description provided for @descriptionHintJob.
  ///
  /// In tr, this message translates to:
  /// **'Sorununuzu veya ihtiyacınızı detaylıca açıklayın...'**
  String get descriptionHintJob;

  /// No description provided for @emergencyCallTitle.
  ///
  /// In tr, this message translates to:
  /// **'Acil Çağrı'**
  String get emergencyCallTitle;

  /// No description provided for @needEmergencyService.
  ///
  /// In tr, this message translates to:
  /// **'Acil servise ihtiyacım var'**
  String get needEmergencyService;

  /// No description provided for @emergencyRequestNote.
  ///
  /// In tr, this message translates to:
  /// **'Acil talepler öne çıkarılır ve daha hızlı yanıt alırsınız.'**
  String get emergencyRequestNote;

  /// No description provided for @nearbyProviders.
  ///
  /// In tr, this message translates to:
  /// **'Yakınındakiler'**
  String get nearbyProviders;

  /// No description provided for @viewAllTitle.
  ///
  /// In tr, this message translates to:
  /// **'Tümünü Gör'**
  String get viewAllTitle;

  /// No description provided for @needEmergencyServiceTitle.
  ///
  /// In tr, this message translates to:
  /// **'Acil servise mi ihtiyacın var?'**
  String get needEmergencyServiceTitle;

  /// No description provided for @callNearestProvider.
  ///
  /// In tr, this message translates to:
  /// **'Anında en yakın ustayı çağır.'**
  String get callNearestProvider;

  /// No description provided for @noProvidersNearby.
  ///
  /// In tr, this message translates to:
  /// **'Yakınınızda hizmet veren bulunmuyor.'**
  String get noProvidersNearby;

  /// No description provided for @discoverCampaigns.
  ///
  /// In tr, this message translates to:
  /// **'Aktif kampanyaları keşfet, indirim yakala'**
  String get discoverCampaigns;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In tr, this message translates to:
  /// **'E-posta veya şifre hatalı. Lütfen bilgilerinizi kontrol edin.'**
  String get authInvalidCredentials;

  /// No description provided for @authNetworkError.
  ///
  /// In tr, this message translates to:
  /// **'Bağlantı sorunu oluştu. İnternet bağlantınızı kontrol edip tekrar deneyin.'**
  String get authNetworkError;

  /// No description provided for @authOtpExpired.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama kodunun süresi doldu. Yeni bir kod isteyip tekrar deneyin.'**
  String get authOtpExpired;

  /// No description provided for @authOtpInvalid.
  ///
  /// In tr, this message translates to:
  /// **'Doğrulama kodu hatalı. Kodu kontrol edip tekrar deneyin.'**
  String get authOtpInvalid;

  /// No description provided for @authEmailInUse.
  ///
  /// In tr, this message translates to:
  /// **'Bu e-posta adresiyle kayıtlı bir hesap bulunuyor. Giriş yapabilir veya şifrenizi sıfırlayabilirsiniz.'**
  String get authEmailInUse;

  /// No description provided for @authPhoneInUse.
  ///
  /// In tr, this message translates to:
  /// **'Bu telefon numarası zaten kullanımda. Giriş yapmayı deneyin veya farklı bir numara girin.'**
  String get authPhoneInUse;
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
