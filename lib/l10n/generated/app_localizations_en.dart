// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Servio';

  @override
  String get appSettings => 'App';

  @override
  String get language => 'Language';

  @override
  String get selectLanguage => 'Language';

  @override
  String get turkish => 'Türkçe';

  @override
  String get english => 'English';

  @override
  String get languageUpdated => 'Language preference updated.';

  @override
  String get languageUpdateFailed =>
      'Language preference could not be updated.';

  @override
  String get welcomeToServio => 'Welcome to\nServio';

  @override
  String get chooseAccountTypeSubtitle =>
      'Choose your account type so we can prepare the right experience for you.';

  @override
  String get chooseAccountTypeTitle => 'Choose Account Type';

  @override
  String get individualUser => 'Individual User';

  @override
  String get individualUserDescription =>
      'I want to get help for home, vehicle, electronics, plumbing, and daily technical service needs.';

  @override
  String get serviceProvider => 'Service Provider';

  @override
  String get serviceProviderDescription =>
      'I want to receive requests, send offers, and provide services through Servio.';

  @override
  String get kvkkConsent =>
      'I have read and accept the KVKK Clarification Text';

  @override
  String get userAgreementConsent => 'I accept the User Agreement';

  @override
  String get continueAction => 'Continue';

  @override
  String get completeProfileTitle => 'Complete Your Profile';

  @override
  String get completeProfileSubtitle =>
      'Complete your information so we can offer services that fit your needs.';

  @override
  String get personalInfo => 'Personal Information';

  @override
  String get fullName => 'Full Name';

  @override
  String get fullNameHint => 'Your full name';

  @override
  String get fullNameValidationLabel => 'Full name';

  @override
  String get phone => 'Phone';

  @override
  String get phoneHint => '5XX XXX XX XX';

  @override
  String get email => 'Email';

  @override
  String get emailHint => 'example@email.com';

  @override
  String get addressAndLocation => 'Address & Location';

  @override
  String get preferredServiceAreas => 'Preferred Service Areas';

  @override
  String get preferredServiceAreasDescription =>
      'Select the categories you are interested in to receive tailored offers.';

  @override
  String get noServiceAreasFound => 'No service areas found.';

  @override
  String get categoriesLoadFailed =>
      'Categories could not be loaded. Please try again later.';

  @override
  String get saveProfile => 'Save Profile';

  @override
  String get laterAction => 'Later';

  @override
  String get basicInfo => 'Basic Information';

  @override
  String get providerBasicInfoSubtitle =>
      'Complete your profile to build trust with customers.';

  @override
  String get profilePhoto => 'Profile Photo';

  @override
  String get profilePhotoHelp =>
      'Upload a clear, bright, and professional photo.';

  @override
  String get maxPhotoSize => 'Maximum 5MB (JPG, PNG)';

  @override
  String get changePhoto => 'Change Photo';

  @override
  String get uploadPhoto => 'Upload Photo';

  @override
  String get identityInfo => 'Identity Information';

  @override
  String get fullNameOrCompany => 'Full Name or Company Name';

  @override
  String get fullNameOrCompanyHint => 'e.g. Ahmet Yilmaz or ABC Plumbing';

  @override
  String get professionalTitle => 'Title';

  @override
  String get professionalTitleHint => 'e.g. Boiler Technician, Towing';

  @override
  String get professionalTitleValidationLabel => 'Title';

  @override
  String get experienceYears => 'Experience (Years)';

  @override
  String get experienceYearsHint => 'e.g. 5';

  @override
  String get experienceYearsIntegerError =>
      'Experience years must be an integer';

  @override
  String get experienceYearsNegativeError =>
      'Experience years cannot be negative';

  @override
  String get shortDescription => 'Short Introduction / Description';

  @override
  String get shortDescriptionHint =>
      'Briefly describe yourself, your expertise, and the services you provide.';

  @override
  String get descriptionMaxLengthError =>
      'Description can be at most 500 characters';

  @override
  String get serviceAreasAndRegion => 'Service Areas\nand Region';

  @override
  String get providerServiceAreasSubtitle =>
      'Select your expertise and service regions so customers can reach you.';

  @override
  String get serviceAreas => 'Service Areas';

  @override
  String get multipleSelectionHint => 'You can select multiple areas.';

  @override
  String get serviceRegion => 'Service Region';

  @override
  String get serviceCityLoadFailed => 'Service city list could not be loaded.';

  @override
  String get serviceCity => 'Service City';

  @override
  String get serviceCitiesLoadFailed =>
      'Service cities could not be loaded. Please try again later.';

  @override
  String get serviceDistricts => 'Service Districts';

  @override
  String serviceDistrictsWithCount(Object count) {
    return 'Service Districts ($count)';
  }

  @override
  String get serviceDistrictsDescription =>
      'Select the districts you serve. You can select multiple.';

  @override
  String get searchDistrictHint => 'Search district...';

  @override
  String get noActiveServiceRegionForCity =>
      'No active service region found for this city.';

  @override
  String get serviceRegionsLoadFailed =>
      'Service regions could not be loaded. Please try again later.';

  @override
  String get emergencyServiceStatus => 'Emergency Service Status';

  @override
  String get emergencyServiceEnabled => 'I Provide Emergency Service';

  @override
  String get emergencyServiceDisabled => 'I Do Not Provide Emergency Service';

  @override
  String get emergencyServiceQuestion =>
      'Do you provide 24/7 service for emergencies?';

  @override
  String get emergencyServiceRadius => 'Emergency Service Radius';

  @override
  String get backAction => 'Back';

  @override
  String get serviceAreaRequired => 'Select at least one service area';

  @override
  String get serviceCityRequired => 'Select a service city';

  @override
  String get serviceDistrictRequired => 'Select at least one service district';

  @override
  String stepCounter(Object currentStep, Object totalSteps) {
    return 'Step $currentStep / $totalSteps';
  }

  @override
  String get documentsUploadTitle => 'Document\nUpload';

  @override
  String get documentsUploadSubtitle =>
      'Upload the required documents to verify your professional account.';

  @override
  String get documentsReadabilityNotice =>
      'Make sure your documents are accurate and readable. Approval usually takes 24 hours.';

  @override
  String get profileInfoLoadFailedRefresh =>
      'Profile information could not be loaded. Please refresh the page.';

  @override
  String get documentTypesLoadFailed => 'Document types could not be loaded.';

  @override
  String get documentTypesLoadFailedRetry =>
      'Document types could not be loaded. Please try again later.';

  @override
  String get optionalLabel => 'Optional';

  @override
  String get documentNotUploaded => 'Not Uploaded';

  @override
  String get documentUploaded => 'Uploaded';

  @override
  String get documentApproved => 'Approved';

  @override
  String get documentRejected => 'Rejected';

  @override
  String get paymentBankInfoTitle => 'Payment and Bank\nInformation';

  @override
  String get paymentBankInfoSubtitle =>
      'Enter your payment information to complete the application.';

  @override
  String get bankAccountInfo => 'Bank Account Information';

  @override
  String get accountHolderName => 'Account Holder Full Name';

  @override
  String get accountHolderNameValidationLabel => 'Account holder name';

  @override
  String get paymentInfoUsageNotice =>
      'This information will be used for payment and verification.';

  @override
  String get ibanNumber => 'IBAN Number';

  @override
  String get ibanHint => 'TR00 0000 0000 0000 0000 0000 00';

  @override
  String get identityOrTaxNumber => 'Turkish ID or Tax Number';

  @override
  String get identityOrTaxNumberHint => '11-digit Turkish ID or Tax Number';

  @override
  String get identityOrTaxNumberRequired =>
      'Turkish ID or tax number is required';

  @override
  String get identityOrTaxNumberLengthError =>
      'Turkish ID must be 11 digits, tax number must be 10 digits';

  @override
  String get iyzicoVerificationNotice =>
      'Payment and sub-merchant information will be verified separately by Iyzico after this application.';

  @override
  String get submitApplication => 'Submit Application';

  @override
  String get goToApplicationStatus => 'Go to Application Status';

  @override
  String get applicationReceived => 'Application received';

  @override
  String get applicationReceivedDescription =>
      'Your information has been added to the review queue. Your account status will be updated when the process is complete.';

  @override
  String get reviewStarted => 'Review started';

  @override
  String get reviewStartedDescription =>
      'Documents and profile information are being checked.';

  @override
  String get estimatedTime => 'Estimated time';

  @override
  String get estimatedReviewTimeDescription =>
      'Average review time is 24-48 hours.';

  @override
  String get youWillBeNotified => 'You will be notified';

  @override
  String get youWillBeNotifiedDescription =>
      'You can start providing services once approved.';

  @override
  String get startProvidingService => 'Start Providing Service';

  @override
  String get updateApplication => 'Update Application';

  @override
  String get contactSupport => 'Contact Support';

  @override
  String get backToHome => 'Back to Home';

  @override
  String get refreshStatus => 'Refresh Status';

  @override
  String get applicationStatusCurrent =>
      'Your application status is up to date. Review is still in progress.';

  @override
  String get adminNote => 'Admin Note';

  @override
  String get applicationPendingTitle => 'Your Application Is Under Review';

  @override
  String get applicationPendingDescription =>
      'Your information and documents are being reviewed by our admin team. Offers, emergency call acceptance, and public profile visibility remain disabled until approval is complete.';

  @override
  String get applicationPendingBadge => 'Average review time: 24-48 hours';

  @override
  String get applicationApprovedTitle => 'Your Application Was Approved';

  @override
  String get applicationApprovedDescription =>
      'Your service provider account is active. You can now view suitable requests, send offers, and start providing services.';

  @override
  String get applicationApprovedBadge => 'Your account is active';

  @override
  String get applicationNeedsRevisionTitle => 'Revision Required';

  @override
  String get applicationNeedsRevisionDescription =>
      'Some information in your application needs to be updated. Check the admin note, edit your information, and submit it for review again.';

  @override
  String get applicationNeedsRevisionBadge => 'Update required';

  @override
  String get applicationRejectedTitle => 'Application Rejected';

  @override
  String get applicationRejectedDescription =>
      'Your application was not approved. Reapplying is not currently available.\nReview the admin note below and contact our support team.';

  @override
  String get applicationRejectedBadge =>
      'Service provider features are disabled';

  @override
  String get requests => 'Jobs';

  @override
  String get completed => 'Completed';

  @override
  String get active => 'Active';

  @override
  String get rating => 'Rating';

  @override
  String get jobs => 'Jobs';

  @override
  String get reviews => 'Reviews';

  @override
  String get review => 'Review';

  @override
  String get customerRating => 'Customer rating';

  @override
  String reviewCount(Object count) {
    return '$count reviews';
  }

  @override
  String get noneYet => 'None yet';

  @override
  String get myAccount => 'My Account';

  @override
  String get myRequests => 'My Requests';

  @override
  String get myPayments => 'My Payments';

  @override
  String get myFavorites => 'My Favorites';

  @override
  String get srvWallet => 'SRV Wallet';

  @override
  String get notificationSettings => 'Notification Settings';

  @override
  String get agreements => 'Agreements';

  @override
  String get helpAndSupport => 'Help & Support';

  @override
  String get editProfile => 'Edit Profile';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get logout => 'Log Out';

  @override
  String get logoutTitle => 'You are about to log out';

  @override
  String get logoutDescription =>
      'Your notifications and active offers will not be affected when you log out. You can sign in again to return to your account.';

  @override
  String get cancel => 'Cancel';

  @override
  String get logoutFailed =>
      'An error occurred while logging out. Please try again.';

  @override
  String get deleteAccountTitle => 'You are about to delete your account';

  @override
  String get deleteAccountDescription =>
      'This will close your account and delete or anonymize your personal profile, notifications, documents, and payment information. This action cannot be undone.';

  @override
  String get deleteAccountPermanent => 'Permanently Delete My Account';

  @override
  String get deleteAccountFailed =>
      'An error occurred while deleting the account. Please try again.';

  @override
  String get ibanNotProvided => 'IBAN not provided';

  @override
  String get businessAndExpertise => 'Business & Expertise';

  @override
  String get categories => 'Categories';

  @override
  String get categoryNotProvided => 'Category not provided';

  @override
  String get serviceArea => 'Service Area';

  @override
  String get locationNotProvided => 'Location not provided';

  @override
  String emergencyServiceRadiusWithKm(Object km) {
    return 'Emergency Service Radius: $km km';
  }

  @override
  String get emergencyServiceClosed => 'Emergency service is closed';

  @override
  String get financialInfo => 'Financial Information';

  @override
  String get subMerchant => 'Sub-merchant';

  @override
  String get approved => 'Approved';

  @override
  String get underReview => 'Under Review';

  @override
  String get portfolio => 'Portfolio';

  @override
  String get srvAndVisibility => 'SRV & Visibility';

  @override
  String get promoteMyProfile => 'Promote My Profile';

  @override
  String get myCampaigns => 'My Campaigns';

  @override
  String get incomingSrvDiscounts => 'Incoming SRV Discounts';

  @override
  String get verifiedProvider => 'Verified Provider';

  @override
  String get noApplication => 'No application';

  @override
  String get revisionRequired => 'Revision required';

  @override
  String get rejected => 'Rejected';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get serviceStatus => 'Service Status';

  @override
  String get availableForRequests => 'Available for requests';

  @override
  String get closedForRequests => 'Closed for requests';

  @override
  String get pageInPreparation => 'This page is being prepared.';

  @override
  String get comingSoon => 'Coming soon!';

  @override
  String get goBack => 'Go Back';

  @override
  String get managePortfolio => 'Manage Portfolio';

  @override
  String get noPortfolioYet => 'No portfolio added yet';

  @override
  String get portfolioEmptyDescription =>
      'Showcase your work with images\nto build trust with customers.';

  @override
  String get createPortfolio => 'Create Portfolio';

  @override
  String get category => 'Category';

  @override
  String get providerPhone => 'Provider phone';

  @override
  String get callProvider => 'Call provider';

  @override
  String get experience => 'Experience';

  @override
  String experienceYearsValue(Object years) {
    return '$years years';
  }

  @override
  String get newProvider => 'New provider';

  @override
  String get region => 'Region';

  @override
  String get serviceRegions => 'Service Regions';

  @override
  String get emergencyService => 'Emergency Service';

  @override
  String openWithKm(Object km) {
    return 'Open ($km km)';
  }

  @override
  String get closed => 'Closed';

  @override
  String get openForRequests => 'Open for Requests';

  @override
  String get chatStartFailed => 'Chat could not be started.';

  @override
  String get sendMessage => 'Send Message';

  @override
  String get showOnMap => 'Show on Map';

  @override
  String get viewOnMap => 'View on Map';

  @override
  String get phoneAppOpenFailed => 'Phone app could not be opened.';

  @override
  String get locationSelected => 'Location Selected';

  @override
  String get selectLocation => 'Select Location';

  @override
  String get selectLocationRequired => 'Select Location (Required)';

  @override
  String get tapToChangeLocation => 'Tap to change the location on the map';

  @override
  String get selectLocationFromMap => 'Select your location from the map';

  @override
  String get saveChanges => 'Save Changes';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get preferredCategories => 'Preferred Categories';

  @override
  String get location => 'Location';

  @override
  String get chooseYourLocation => 'Choose Your Location';

  @override
  String get locationServiceDisabled =>
      'Location service is disabled. Please enable it in device settings.';

  @override
  String get locationPermissionDenied =>
      'Location permission was denied. Please allow it from settings.';

  @override
  String get locationPermissionPermanentlyDenied =>
      'Location permission was permanently denied. You can enable it from settings.';

  @override
  String locationCouldNotBeRetrieved(Object error) {
    return 'Location could not be retrieved: $error';
  }

  @override
  String get addressCouldNotBeRetrieved => 'Address could not be retrieved';

  @override
  String get unsavedChangesTitle => 'You have unsaved changes';

  @override
  String get unsavedLocationChangesDescription =>
      'You changed the location. Are you sure you want to leave without saving?';

  @override
  String get exitAction => 'Exit';

  @override
  String get confirm => 'Confirm';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get continueManualSelection => 'Continue Manual Selection';

  @override
  String get locationDragHint =>
      'Tap the map or drag the pin to change the location.';

  @override
  String get useThisLocation => 'Use This Location';

  @override
  String get returnToGpsLocation => 'Return to GPS Location';

  @override
  String get home => 'Home';

  @override
  String get discover => 'Discover';

  @override
  String get myJobs => 'My Jobs';

  @override
  String get appointments => 'Calendar';

  @override
  String get messages => 'Messages';

  @override
  String get profile => 'Profile';

  @override
  String get dashboard => 'Home';

  @override
  String get offers => 'Offers';

  @override
  String get providerReviewRestriction =>
      'Requests and offers are disabled until approval is complete.';

  @override
  String get pageCouldNotOpen => 'Page could not be opened';

  @override
  String get returnToSafeStart => 'You can return to the safe start screen.';

  @override
  String get jobNotFound => 'Request not found.';

  @override
  String get offerNotFound => 'Offer not found.';

  @override
  String get chatNotFound => 'Chat not found.';

  @override
  String get reviewNotFound => 'Review not found.';

  @override
  String get missing => 'Missing';

  @override
  String approvedCount(Object approvedCount, Object totalCount) {
    return '$approvedCount/$totalCount Approved';
  }

  @override
  String get providerProfile => 'Service Provider Profile';

  @override
  String get profileLoadFailed => 'Profile could not be loaded.';

  @override
  String get providerNotFound => 'Service provider not found.';

  @override
  String get unnamed => 'Unnamed';

  @override
  String commentsWithCount(Object count) {
    return 'Reviews ($count)';
  }

  @override
  String get noReviewsYet => 'No reviews yet.';

  @override
  String get user => 'User';

  @override
  String get about => 'About';

  @override
  String get workGallery => 'Work Gallery';

  @override
  String get login => 'Log In';

  @override
  String get loginSubtitle =>
      'Access your account to create requests and track your offers.';

  @override
  String get phoneOrEmail => 'Phone or email';

  @override
  String get phoneOrEmailHint => '5XX XXX XX XX or example@servio.com';

  @override
  String get password => 'Password';

  @override
  String get passwordHint => 'Enter your password';

  @override
  String get forgotPassword => 'Forgot Password';

  @override
  String get noAccountCreate => 'Don\'t have an account? Create Account';

  @override
  String get createAccount => 'Create Account';

  @override
  String get registerSubtitle => 'Create your Servio account.';

  @override
  String get passwordMinHint => 'At least 8 characters';

  @override
  String get accountCreatedVerifyEmail =>
      'Your account was created. Complete email verification to continue.';

  @override
  String get alreadyHaveAccountLogin => 'Already have an account? Log In';

  @override
  String get welcomeHeroLabel =>
      'Right provider, secure payment, fast solution';

  @override
  String get welcomeTitle => 'Welcome to Servio';

  @override
  String get welcomeSubtitle =>
      'A secure marketplace for individual, corporate, and emergency technical service needs.';

  @override
  String get splashSubtitle => 'A secure marketplace for your service needs';

  @override
  String get start => 'Start';

  @override
  String get skip => 'Skip';

  @override
  String get next => 'Next';

  @override
  String get letsStart => 'Let\'s Start';

  @override
  String get onboardingTitle1 => 'Getting service is now';

  @override
  String get onboardingTitleAccent1 => ' easier';

  @override
  String get onboardingDescription1 =>
      'Quickly reach the right service provider for home, vehicle, electronics, and industrial service needs.';

  @override
  String get onboardingLabel1 => 'Choose a category, create a request';

  @override
  String get onboardingTitle2 => 'Get offers from';

  @override
  String get onboardingTitleAccent2 => ' nearby providers';

  @override
  String get onboardingDescription2 =>
      'Compare offers from verified providers that match your location and needs.';

  @override
  String get onboardingLabel2 => 'Nearby verified service providers';

  @override
  String get onboardingTitle3 => 'Fast calls';

  @override
  String get onboardingTitleAccent3 => ' in emergencies';

  @override
  String get onboardingDescription3 =>
      'Notify available providers instantly for roadside assistance, towing, or urgent technical intervention.';

  @override
  String get onboardingLabel3 => 'Emergency service call and live location';

  @override
  String get verifyPhoneTitle => 'Verify Your Phone';

  @override
  String verifyPhoneSubtitle(Object phoneNumber) {
    return 'Enter the 6-digit code sent to +90 $phoneNumber.';
  }

  @override
  String get requestNewCodeAvailable => 'You can request a new code';

  @override
  String resendCodeWithTime(Object time) {
    return 'Resend code: $time';
  }

  @override
  String get sendingCode => 'Sending code...';

  @override
  String get resendCode => 'Resend Code';

  @override
  String get otpInfo =>
      'If the code is incorrect, you can request a new one after the timer expires.';

  @override
  String get verify => 'Verify';

  @override
  String get changePhoneNumber => 'Change phone number';

  @override
  String get forgotPasswordSubtitle =>
      'Enter your email and we will send a password reset link.';

  @override
  String get sendResetLink => 'Send Reset Link';

  @override
  String get backToLogin => 'Back to login';

  @override
  String get resetLinkSentInfo =>
      'Check your inbox and spam folder once the link is sent.';

  @override
  String get newPasswordTitle => 'Set New Password';

  @override
  String get newPasswordSubtitle =>
      'Create a secure password for your account.';

  @override
  String get newPassword => 'New password';

  @override
  String get repeatNewPassword => 'Repeat new password';

  @override
  String get weak => 'Weak';

  @override
  String get medium => 'Medium';

  @override
  String get strong => 'Strong';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get passwordUpdated => 'Your password has been updated';

  @override
  String get updatePassword => 'Update Password';

  @override
  String get continueByAcceptingPrefix => 'By continuing, you accept the ';

  @override
  String get kvkkClarificationText => 'KVKK Clarification Text';

  @override
  String get kvkkComingSoon => 'KVKK text will be added soon';

  @override
  String get andText => ' and ';

  @override
  String get userAgreement => 'User Agreement';

  @override
  String get agreementComingSoon => 'Agreement will be added soon';

  @override
  String get continueByAcceptingSuffix => '.';

  @override
  String passwordStrengthLabel(Object label) {
    return 'Password strength: $label';
  }

  @override
  String get passwordRuleHint =>
      'Must include at least 8 characters, one letter, and one number.';

  @override
  String get loginHint => 'Log in to manage your requests and offers.';

  @override
  String get activeJobs => 'Active Jobs';

  @override
  String get recentOffers => 'Recent Offers';

  @override
  String get nearbyRequests => 'Nearby Jobs';

  @override
  String get viewAll => 'View All';

  @override
  String get providerReviewBanner =>
      'Your application is under review. Requests and offers remain disabled until approval is complete.';

  @override
  String get notifications => 'Notifications';

  @override
  String get helloNamePrefix => 'Hello, ';

  @override
  String get activeJob => 'Active job';

  @override
  String get newRequest => 'New job';

  @override
  String get noActiveJobs => 'You do not have any active jobs right now.';

  @override
  String get noSuitableRequests => 'No suitable jobs found.';

  @override
  String get noOffersYet => 'You have not sent any offers yet.';

  @override
  String get budgetNotSpecified => 'Budget not specified';

  @override
  String get offerSent => 'Offer Sent';

  @override
  String get offerAccepted => 'Accepted';

  @override
  String get offerRejected => 'Rejected';

  @override
  String get newRequestStatus => 'New Job';

  @override
  String get receivingOffers => 'Receiving Offers';

  @override
  String get inProgress => 'In Progress';

  @override
  String get emergencyCalls => 'Emergency Calls';

  @override
  String emergencyCallCount(Object count) {
    return '$count emergency calls available';
  }

  @override
  String get nearbyEmergencyRequests => 'View nearby emergency jobs';

  @override
  String pendingDiscountRequestCount(Object count) {
    return '$count pending discount requests';
  }

  @override
  String get noDiscountRequests => 'No discount requests';

  @override
  String activeCampaignCount(Object count) {
    return '$count active campaigns';
  }

  @override
  String get createCampaignAttractCustomers =>
      'Create a campaign to attract customers';
}
