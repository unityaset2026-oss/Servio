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
  String get phoneHint => 'Enter phone with country code';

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
      'Organize your work into collections.\nAdd multiple images to each collection,\nreorder them by dragging.';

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
  String get locationPermissionDenied => 'Location permission denied.';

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
  String get phoneOrEmailHint => 'Enter phone with country code or email';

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
    return 'Enter the 6-digit code sent to $phoneNumber.';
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
  String get noOffersYet => 'No offers received yet.';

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

  @override
  String get operationFailed =>
      'The operation could not be completed. Please try again.';

  @override
  String get recordNotFound => 'Record not found.';

  @override
  String get permissionDenied => 'You do not have permission for this action.';

  @override
  String get dataValidationFailed =>
      'The submitted information could not be verified.';

  @override
  String get databaseError => 'Database operation could not be completed.';

  @override
  String get fileTooLarge => 'File size cannot exceed 10 MB';

  @override
  String get analyzingRequest => 'Analyzing request...';

  @override
  String get recordingInProgress => 'Recording...';

  @override
  String get voiceRequest => 'Create Voice Request';

  @override
  String get stop => 'Stop';

  @override
  String get gpsFetching => 'Fetching GPS location...';

  @override
  String get selectCategory => 'Select Category';

  @override
  String get categoryUnclear => 'Category not clearly detected, please check.';

  @override
  String get emergencyHelpArea => 'In which area do you need emergency help?';

  @override
  String get selectCategoryTitle => 'Select Category';

  @override
  String get emergencyHeaderInfo =>
      'Emergency service requests are instantly forwarded to the nearest providers. Please make sure you have selected the correct location.';

  @override
  String get sessionNotFound => 'Session not found.';

  @override
  String get sessionExpired => 'Your session has expired. Please log in again.';

  @override
  String get recordingTooLong =>
      'The recording is too long. Please keep it shorter.';

  @override
  String get tooManyAttempts => 'Too many attempts. Please wait a moment.';

  @override
  String get voiceAnalysisFailed =>
      'Request could not be analyzed. Please fill in manually.';

  @override
  String get offerAmount => 'Offer Amount';

  @override
  String get enterValidAmount => 'Please enter a valid amount.';

  @override
  String get jobScopeHint => 'Scope of work, included services and notes...';

  @override
  String get estimatedDuration => 'Estimated Duration';

  @override
  String get enterValidDuration => 'Please enter a valid duration.';

  @override
  String get unit => 'Unit';

  @override
  String get dayUnit => 'day';

  @override
  String get weekUnit => 'week';

  @override
  String get monthUnit => 'month';

  @override
  String get acceptOffer => 'Accept';

  @override
  String get appointmentScheduled => 'Scheduled';

  @override
  String get appointmentEnRoute => 'En Route';

  @override
  String get appointmentInProgress => 'In Progress';

  @override
  String get appointmentCompleted => 'Completed';

  @override
  String get appointmentCancelled => 'Cancelled';

  @override
  String get paymentPending => 'Pending';

  @override
  String get paymentPaid => 'Paid';

  @override
  String get paymentTransferred => 'Transferred';

  @override
  String get paymentRefunded => 'Refunded';

  @override
  String get paymentPartiallyRefunded => 'Partially Refunded';

  @override
  String get paymentFailed => 'Failed';

  @override
  String get paymentInfo => 'Payment Info';

  @override
  String get noPaymentYet => 'No payment has been made yet.';

  @override
  String get paidAmount => 'Amount Paid';

  @override
  String get paymentStatus => 'Payment Status';

  @override
  String get reviewThanks => 'Thank you for your review!';

  @override
  String get reviewSubmitFailed => 'Review could not be submitted.';

  @override
  String reviewFor(Object name) {
    return 'Your review for $name';
  }

  @override
  String get yourRating => 'Your Rating';

  @override
  String get describeExperience =>
      'Briefly describe your experience (optional)';

  @override
  String get submitReview => 'Submit Review';

  @override
  String get ratingPoor => 'Poor';

  @override
  String get ratingFair => 'Fair';

  @override
  String get ratingAverage => 'Average';

  @override
  String get ratingGood => 'Good';

  @override
  String get ratingExcellent => 'Excellent';

  @override
  String get anonymousUser => 'Anonymous User';

  @override
  String get alreadyReviewed =>
      'You have already submitted a review for this job.';

  @override
  String get reviewProvider => 'Review the provider';

  @override
  String get reviewCustomer => 'Review the customer';

  @override
  String get couldNotCheck => 'Could not check.';

  @override
  String get deleteCollection => 'Delete Collection';

  @override
  String deleteCollectionConfirmation(Object title) {
    return '\"$title\" collection and all its images will be permanently deleted. Do you want to continue?';
  }

  @override
  String get deleteImage => 'Delete Image';

  @override
  String get deleteImageConfirmation =>
      'This image will be permanently deleted.';

  @override
  String get delete => 'Delete';

  @override
  String get portfolioTitle => 'Portfolio';

  @override
  String collectionCountSummary(Object collections, Object images) {
    return '$collections collections · $images images';
  }

  @override
  String get newCollectionButton => 'New Collection';

  @override
  String get editCollectionTitle => 'Edit Collection';

  @override
  String get newCollectionTitle => 'New Collection';

  @override
  String get editCollectionHint => 'Update the title and description';

  @override
  String get newCollectionHint => 'Give your work a title';

  @override
  String get title => 'Title';

  @override
  String get titleExample => 'e.g. Living room renovation';

  @override
  String get descriptionLabel => 'Description';

  @override
  String get optionalShortDescription => 'Optional short description';

  @override
  String get titleRequired => 'Title is required';

  @override
  String get updateButton => 'Update';

  @override
  String get createCollectionButton => 'Create Collection';

  @override
  String imageCounter(Object count) {
    return '$count images';
  }

  @override
  String imageNumber(Object number) {
    return 'Image $number';
  }

  @override
  String orderFormat(Object current, Object total) {
    return 'Order: $current/$total';
  }

  @override
  String get uploading => 'Uploading...';

  @override
  String get addImageButton => 'Add Image';

  @override
  String get creatingYourPortfolio => 'Create Your Portfolio';

  @override
  String get createFirstCollection => 'Create First Collection';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get notificationsLoadFailed => 'Notifications could not be loaded';

  @override
  String get noNotificationsYet => 'You have no notifications yet.';

  @override
  String get urgentLabel => 'URGENT';

  @override
  String get featuredLabel => 'Featured';

  @override
  String get promotionActive => 'Active';

  @override
  String get promotionExpired => 'Expired';

  @override
  String get promotionCancelled => 'Cancelled';

  @override
  String get promotionUnderReview => 'Under Review';

  @override
  String get txnApproved => 'Approved';

  @override
  String get txnPending => 'Pending';

  @override
  String get txnUnderReview => 'Under Review';

  @override
  String get txnCancelled => 'Cancelled';

  @override
  String get txnRefunded => 'Refunded';

  @override
  String get txnTypeServiceReward => 'Service Reward';

  @override
  String get txnTypeSatisfactionBonus => 'Satisfaction Bonus';

  @override
  String get txnTypeDissatisfactionPenalty => 'Dissatisfaction Penalty';

  @override
  String get txnTypeDiscountHold => 'Discount Transfer Pending';

  @override
  String get txnTypeDiscountRelease => 'Discount Transfer Released';

  @override
  String get txnTypeDiscountRefund => 'Discount Transfer Refund';

  @override
  String get txnTypeAdSpend => 'Ad Spend';

  @override
  String get txnTypeCampaignBoost => 'Campaign Boost';

  @override
  String get txnTypeRefund => 'Refund';

  @override
  String get txnTypeAdminAdjustment => 'Admin Adjustment';

  @override
  String get campaigns => 'Campaigns';

  @override
  String get featuredCampaigns => 'Featured Campaigns';

  @override
  String get allCampaigns => 'All Campaigns';

  @override
  String get campaignNotFound => 'Campaign not found.';

  @override
  String get noActiveCampaign => 'No active campaigns at the moment.';

  @override
  String get campaignDates => 'Campaign Dates';

  @override
  String get cityLabel => 'City';

  @override
  String get serviceRegionsLabel => 'Service Regions';

  @override
  String get createRequestWithCampaign => 'Create request with this campaign';

  @override
  String get campaignImage => 'Campaign Image';

  @override
  String get campaignConditions => 'Campaign Conditions';

  @override
  String get serviceProviderLabel => 'Service Provider';

  @override
  String get goToProfile => 'Go to Profile';

  @override
  String get allLabel => 'All';

  @override
  String discountPercent(Object rate) {
    return '%$rate Discount';
  }

  @override
  String get createCampaign => 'Create Campaign';

  @override
  String get editCampaign => 'Edit';

  @override
  String get addImage => 'Add Image';

  @override
  String get changeImage => 'Change image';

  @override
  String get currentImage => 'Current Image';

  @override
  String get campaignTitle => 'Campaign Title';

  @override
  String get discountRate => 'Discount Rate';

  @override
  String get startDate => 'Start Date';

  @override
  String get endDate => 'End Date';

  @override
  String get publishCampaign => 'Publish Campaign';

  @override
  String get saveButton => 'Save';

  @override
  String get noneSelected => 'Not Selected';

  @override
  String get selectDates => 'Please select start and end dates.';

  @override
  String get campaignCreated => 'Your campaign has been created successfully.';

  @override
  String get campaignCreatedImageError =>
      'Campaign created, but the image could not be uploaded';

  @override
  String get campaignUpdated => 'Campaign updated.';

  @override
  String get campaignPaused => 'Campaign paused.';

  @override
  String get campaignBoosted => 'Campaign boosted.';

  @override
  String get noCampaignsYet => 'No campaigns yet';

  @override
  String get createCampaignHint =>
      'Create campaigns with your SRV points to attract customers.';

  @override
  String get editButton => 'Edit';

  @override
  String get pauseButton => 'Pause';

  @override
  String get boostButton => 'Boost';

  @override
  String get howManyDaysBoost => 'How many days would you like to boost?';

  @override
  String get days => 'days';

  @override
  String get profilePromotion => 'Profile Promotion';

  @override
  String get startPromotion => 'Start Promotion';

  @override
  String get promotionStarted => 'Promotion Started!';

  @override
  String get profileCurrentlyPromoted => 'Your profile is currently promoted.';

  @override
  String get ok => 'OK';

  @override
  String get srvBalance => 'Your SRV Balance';

  @override
  String get available => 'Available';

  @override
  String get srvRate => '20 SRV = 1 day profile promotion';

  @override
  String get promotionBenefit1 => 'Rank higher on the category page';

  @override
  String get promotionBenefit2 => 'Stand out in city-based listings';

  @override
  String get promotionBenefit3 => 'Display a promoted badge on your profile';

  @override
  String get advantages => 'Benefits';

  @override
  String get activePromotion => 'Active Promotion';

  @override
  String get promotionPackage => 'Package';

  @override
  String get promotionAmount => 'Amount';

  @override
  String get irreversibleAction => 'This action cannot be undone.';

  @override
  String get promotionHistory => 'Promotion History';

  @override
  String get historyEmpty => 'No previous promotions found.';

  @override
  String get noPromotionYet => 'No promotions yet';

  @override
  String get promotionHint =>
      'Promote your profile with SRV points and reach more customers.';

  @override
  String hoursLeft(Object hours) {
    return '$hours hours left';
  }

  @override
  String daysHoursLeft(Object days, Object hours) {
    return '$days days $hours hours left';
  }

  @override
  String get noIncomingDiscounts => 'No incoming SRV discount requests yet.';

  @override
  String get customerLabel => 'Customer';

  @override
  String requestLabel(Object title) {
    return 'Request: $title';
  }

  @override
  String srvDiscountAmount(Object points, Object rate) {
    return '$points SRV = %$rate discount';
  }

  @override
  String get waitingAcceptance => 'Will be transferred upon service completion';

  @override
  String get refundedStatus => 'Refunded';

  @override
  String get acceptButton => 'Accept';

  @override
  String get rejectButton => 'Reject';

  @override
  String get serviceCompletion => 'Service Confirmation';

  @override
  String get confirming => 'Confirming...';

  @override
  String get jobSummary => 'Job Summary';

  @override
  String get serviceCompletedMessage =>
      'Service has been completed. Please indicate your satisfaction level.';

  @override
  String get serviceConfirmed => 'Service Confirmed';

  @override
  String congratulationsPoints(Object earned) {
    return 'Congratulations! You earned $earned SRV Points.';
  }

  @override
  String totalSrvBalance(Object total) {
    return 'Total SRV Balance: $total';
  }

  @override
  String get serviceEarnSrv =>
      'When you confirm the service, you earn 10 SRV Points.';

  @override
  String get satisfied => 'Satisfied';

  @override
  String get satisfiedDesc => 'I am satisfied with the service.';

  @override
  String get providerEarnSrv => 'Provider earns +5 SRV';

  @override
  String get neutral => 'Neutral / Undecided';

  @override
  String get neutralDesc => 'The service was average.';

  @override
  String get providerNoSrv => 'Provider earns 0 SRV';

  @override
  String get dissatisfied => 'Dissatisfied';

  @override
  String get dissatisfiedDesc => 'I am not satisfied with the service.';

  @override
  String get providerLoseSrv => 'Provider loses -5 SRV';

  @override
  String get reportIssue => 'Report an Issue';

  @override
  String get reportIssueDesc =>
      'Contact our support team to report your issue. The issue you report will be reviewed and you will be contacted.';

  @override
  String get close => 'Close';

  @override
  String get issueReported => 'Report sent to the support team.';

  @override
  String get report => 'Report';

  @override
  String get discountRequest => 'SRV Discount';

  @override
  String get discountRequestSent => 'Discount request sent successfully.';

  @override
  String get requestDiscount => 'Request Discount';

  @override
  String discountRequiredInfo(Object balance) {
    return '40 SRV required for a discount request. Your current balance: $balance SRV.';
  }

  @override
  String get offerDetail => 'Offer Detail';

  @override
  String get sendSrvGetDiscount => 'Send 40 SRV, get 10% discount';

  @override
  String get selectedOfferDiscount => '10% discount on the selected offer';

  @override
  String get srvHoldInfo =>
      'Your 40 SRV Points will be held and transferred to the provider upon service completion if they accept.';

  @override
  String get loyaltyStatus => 'My Loyalty Status';

  @override
  String get loyaltyLoadFailed => 'Loyalty information could not be loaded.';

  @override
  String get noLoyaltyRecord => 'No loyalty record found yet.';

  @override
  String get loyaltyDescription =>
      'When you get 6 services from the same provider, you earn a 10% discount on your next service.';

  @override
  String get noActiveLoyalty => 'No active loyalty record.';

  @override
  String get loyaltyDetail => 'Loyalty Details';

  @override
  String get loyaltyProgram => 'Loyalty Program';

  @override
  String get loyaltyProgress => 'Loyalty Progress';

  @override
  String completedServices(Object completed, Object target) {
    return 'Completed services: $completed/$target';
  }

  @override
  String get rewardUnlocked => 'Reward Unlocked!';

  @override
  String get rewardDescription =>
      'You earned: 10% discount on your 6th service';

  @override
  String get rewardValid => 'Valid for your next service request.';

  @override
  String get rewardLocked => 'Reward Still Locked';

  @override
  String rewardLockedDesc(Object target) {
    return 'Complete $target services to earn a 10% discount.';
  }

  @override
  String remainingServices(Object remaining) {
    return 'Remaining: $remaining services';
  }

  @override
  String get howLoyaltyWorks => 'How Does the Loyalty Program Work?';

  @override
  String get loyaltyStep1 => 'Keep getting services from the same provider.';

  @override
  String get loyaltyStep2 => 'Earn a 10% discount after completing 5 services.';

  @override
  String get loyaltyStep3 => 'Use your reward on the next offer.';

  @override
  String get loyaltyStep4 =>
      'The cycle restarts — loyalty rewards are continuous.';

  @override
  String get loyaltyDiscountInfo =>
      'Your loyalty discount automatically appears on offers from this provider. You can apply it via the \"Use Loyalty Discount\" option in the offer details.';

  @override
  String get transactionHistory => 'SRV Point History';

  @override
  String get transactionHistoryFailed =>
      'Transaction history could not be loaded.';

  @override
  String get noTransactionsYet => 'No SRV transactions yet.';

  @override
  String get walletLoadFailed => 'Wallet information could not be loaded.';

  @override
  String get noWalletMsg =>
      'You do not have an SRV wallet yet. Your wallet becomes active as your services are completed and approved.';

  @override
  String get noWalletShortMsg => 'No SRV wallet yet.';

  @override
  String get availableSrv => 'Available SRV Points';

  @override
  String get spent => 'Spent';

  @override
  String get frozen => 'Frozen';

  @override
  String get sentSpent => 'Sent / Spent';

  @override
  String get pointsHistory => 'Point History';

  @override
  String get loyaltyStatusNav => 'My Loyalty';

  @override
  String get mySrvWallet => 'My SRV Wallet';

  @override
  String get goToOffers => 'Go to My Offers';

  @override
  String get promotionStartFailed => 'Promotion could not be started';

  @override
  String get requestSendFailed => 'Request could not be sent';

  @override
  String get loyaltyDiscountFailed => 'Loyalty discount could not be applied';

  @override
  String get campaignCreateFailed => 'Campaign could not be created';

  @override
  String get campaignUpdateFailed => 'Campaign could not be updated';

  @override
  String get campaignPauseFailed => 'Campaign could not be paused';

  @override
  String get campaignBoostFailed => 'Campaign could not be boosted';

  @override
  String get imageUploadFailed => 'Image could not be uploaded';

  @override
  String get srvWalletNav => 'SRV Wallet';

  @override
  String get srvTransactionsNav => 'SRV Point History';

  @override
  String get selectCategoryPrompt => 'Select category';

  @override
  String get fileTypeRestriction => 'Only JPEG, PNG and WEBP are accepted.';

  @override
  String offerNumber(Object offerId) {
    return 'Offer No: $offerId';
  }

  @override
  String jobNumber(Object jobId) {
    return 'Job No: $jobId';
  }

  @override
  String get providerEarnSrvBonus => 'Provider earns +5 SRV';

  @override
  String get messageFromOtpError => 'Recording could not be stopped';

  @override
  String get messageFromLocationUpdateError => 'Location could not be updated';

  @override
  String get messageFromLiveLocationError => 'Live location error';

  @override
  String get recordingStartFailed => 'Recording could not be started';

  @override
  String get recordingStopFailed => 'Recording could not be stopped';

  @override
  String get recordingFetchFailed =>
      'Recording could not be retrieved. Please try again.';

  @override
  String get microphoneRequired =>
      'Voice request cannot be created without microphone permission.';

  @override
  String get emergencyCallFailed => 'Emergency call could not be created';

  @override
  String validationRequired(Object label) {
    return '$label is required';
  }

  @override
  String validationMinLength(Object label, Object min) {
    return '$label must be at least $min characters';
  }

  @override
  String validationMaxLength(Object label, Object max) {
    return '$label can be at most $max characters';
  }

  @override
  String get validationPhone =>
      'Please enter a valid phone number. Use the country code for non-Turkish numbers.';

  @override
  String get validationEmail => 'Please enter a valid email address';

  @override
  String get validationPasswordRequired => 'Password is required';

  @override
  String get validationPasswordMinLength =>
      'Password must be at least 8 characters';

  @override
  String get validationPasswordLetter =>
      'Password must contain at least one letter';

  @override
  String get validationPasswordDigit =>
      'Password must contain at least one digit';

  @override
  String get validationTcknLength => 'Turkish ID Number must be 11 digits';

  @override
  String get validationTcknInvalid => 'Please enter a valid Turkish ID Number';

  @override
  String get validationIbanFormat =>
      'Please enter a valid IBAN (must start with TR, 26 characters)';

  @override
  String get validationIbanInvalid => 'Please enter a valid IBAN';

  @override
  String get validationTaxNumberLength => 'Tax number must be 10 digits';

  @override
  String get validationTaxNumberInvalid => 'Please enter a valid tax number';

  @override
  String validationNumber(Object label) {
    return '$label must be a valid number';
  }

  @override
  String validationPositive(Object label) {
    return '$label must be greater than zero';
  }

  @override
  String validationMin(Object label, Object min) {
    return '$label must be at least $min';
  }

  @override
  String validationMax(Object label, Object max) {
    return '$label can be at most $max';
  }

  @override
  String validationInteger(Object label) {
    return '$label must be an integer';
  }

  @override
  String get validationRatingNumber => 'Rating must be a valid number';

  @override
  String get validationRatingRange => 'Rating must be between 1 and 5';

  @override
  String validationFutureDate(Object label) {
    return '$label must be a future date';
  }

  @override
  String get validationBudgetRange =>
      'Minimum budget cannot be greater than maximum budget';

  @override
  String daysLeftShort(Object days, Object hours) {
    return '$days days $hours hours left';
  }

  @override
  String hoursLeftShort(Object hours) {
    return '$hours hours left';
  }

  @override
  String get campaignRemovedOrExpired =>
      'This campaign may have been removed or expired.';

  @override
  String get promotionHistoryTitle => 'Past Promotions';

  @override
  String get noPromotionHistory => 'No past promotions found.';

  @override
  String get noTransactionsFound => 'No SRV transactions yet.';

  @override
  String get noLoyaltyRecordFound => 'No loyalty record found yet.';

  @override
  String get promotionError => 'An error occurred';

  @override
  String balanceLoadFailed(Object err) {
    return 'Balance could not be loaded: $err';
  }

  @override
  String get discountRequestSuccess =>
      'Your discount request was sent successfully.';

  @override
  String get loyaltyInfoLoadFailed =>
      'Loyalty information could not be loaded.';

  @override
  String get waitingLabel => 'Pending';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get sendImage => 'Send image';

  @override
  String get writeMessage => 'Write a message...';

  @override
  String get imageLoadFailed => 'Image could not be loaded';

  @override
  String get editMessage => 'Edit';

  @override
  String get deleteMessage => 'Delete Message';

  @override
  String get deleteMessageConfirm =>
      'This message will be deleted. This action cannot be undone.';

  @override
  String get editedSuffix => 'edited ';

  @override
  String get locationUnavailable => 'Location is unavailable.';

  @override
  String get locationShared => 'Location shared';

  @override
  String get openInMap => 'Open in map';

  @override
  String get noMessagesYet => 'No messages yet.';

  @override
  String get sendFirstMessage =>
      'Send the first message to clarify the details.';

  @override
  String get conversationEmptyProvider =>
      'You can chat with customers from your accepted jobs here.';

  @override
  String get conversationEmptyCustomer =>
      'Conversations appear here after an offer is accepted.';

  @override
  String get noConversationsYet => 'No conversations yet.';

  @override
  String get removeConversation => 'This chat will be removed from your list.';

  @override
  String get searchMessageOrPerson => 'Search messages or people...';

  @override
  String get noResultsFound => 'No results found.';

  @override
  String get unknownUser => 'Unknown User';

  @override
  String get messageFromChat => 'Could not start chat.';

  @override
  String get appointmentNotCreated => 'No appointment created yet.';

  @override
  String get appointmentAfterApproval =>
      'Appointment will appear after customer approval.';

  @override
  String get jobInfoNotFound => 'Job information not found.';

  @override
  String get offerInfoNotFound => 'Offer information not found.';

  @override
  String get locationInfoNotFound => 'Location information not found.';

  @override
  String get chatLoadFailed => 'Chat information could not be loaded.';

  @override
  String get customer => 'Customer';

  @override
  String get customerPhone => 'Customer phone';

  @override
  String get noCustomerReviews => 'No reviews for this customer yet.';

  @override
  String get customerReviewsFailed => 'Customer reviews could not be loaded.';

  @override
  String get profileInfoNotFound => 'Profile information not found.';

  @override
  String get customerInfoNotLoaded => 'Customer information not loaded yet.';

  @override
  String get messageProvider => 'Message Provider';

  @override
  String get messageCustomer => 'Message Customer';

  @override
  String get messaging => 'Messaging';

  @override
  String get opening => 'Opening...';

  @override
  String get messagingFailed => 'Messaging could not be started.';

  @override
  String get srvDiscountTitle => 'SRV Point Discount';

  @override
  String get srvDiscountDescription =>
      'You can request a 10% discount on this service with 40 SRV points.';

  @override
  String get srvDiscountUnavailable =>
      'A discount cannot be requested for this offer at this time.';

  @override
  String srvDiscountNotEnough(Object balance) {
    return '40 SRV points required for a discount request. Your balance: $balance SRV';
  }

  @override
  String get srvDiscountRequestButton => 'Request Discount with SRV';

  @override
  String get discountTransferRelease =>
      'Will be transferred upon service completion';

  @override
  String get discountTransferRefund => 'Refunded';

  @override
  String get offerClosedForOffers => 'This job is closed for offers.';

  @override
  String get offerNeedApplication =>
      'Your application must be approved before you can send offers.';

  @override
  String get offerCategoryMismatch =>
      'This job does not match your service category.';

  @override
  String get offerProviderInfoNotFound => 'Provider information not found.';

  @override
  String get offerSentSuccessfully => 'Your offer has been sent successfully.';

  @override
  String get providerInfoNotFound => 'Provider information not found.';

  @override
  String get allFilter => 'All';

  @override
  String get cityFilter => 'City';

  @override
  String get cityExample => 'e.g. Istanbul';

  @override
  String get districtFilter => 'District';

  @override
  String get districtExample => 'e.g. Kadikoy';

  @override
  String get sortBy => 'Sort By';

  @override
  String get sortByRating => 'By rating';

  @override
  String get sortByReviews => 'By review count';

  @override
  String get sortByJobs => 'By job count';

  @override
  String get noResultsForFilters => 'No results matching the filters';

  @override
  String get noResultsFoundCatalog => 'No results found';

  @override
  String get tryChangingFilters => 'Try changing the filters.';

  @override
  String get noProviderFoundForSearch => 'No providers found for your search.';

  @override
  String get unnamedProvider => 'Unnamed';

  @override
  String get removeFromFavorites => 'Remove from Favorites';

  @override
  String get addToFavorites => 'Add to Favorites';

  @override
  String get loadingFailed => 'Failed to load';

  @override
  String get providerNotFoundShort => 'Provider not found.';

  @override
  String get myFavoriteProviders => 'My Favorite Providers';

  @override
  String get featureOnlyForCustomers => 'This feature is only for customers.';

  @override
  String get noFavoriteProviders => 'No favorite providers yet.';

  @override
  String get dragMapToSetLocation =>
      'Drag the pin on the map to set the exact location.';

  @override
  String get noCategoriesYet => 'No categories yet.';

  @override
  String get categoriesLoadFailedShort => 'Categories could not be loaded.';

  @override
  String get selectCategoryToContinue => 'Select a category to continue.';

  @override
  String get jobDetailsTitle => 'Job Details';

  @override
  String get titleField => 'Title';

  @override
  String get titleExampleJob => 'e.g. AC installation needed';

  @override
  String get descriptionField => 'Description';

  @override
  String get descriptionHintJob => 'Describe your issue or need in detail...';

  @override
  String get emergencyCallTitle => 'Emergency Service Call';

  @override
  String get needEmergencyService => 'I need emergency service';

  @override
  String get emergencyRequestNote =>
      'Emergency requests are prioritized and get faster responses.';

  @override
  String get nearbyProviders => 'Nearby';

  @override
  String get viewAllTitle => 'View All';

  @override
  String get needEmergencyServiceTitle => 'Need emergency service?';

  @override
  String get callNearestProvider => 'Call the nearest provider instantly.';

  @override
  String get noProvidersNearby => 'No providers found nearby.';

  @override
  String get discoverCampaigns => 'Discover active campaigns, grab a discount';

  @override
  String get authInvalidCredentials =>
      'Incorrect email or password. Please check your information.';

  @override
  String get authNetworkError =>
      'Connection error. Please check your internet connection and try again.';

  @override
  String get authOtpExpired =>
      'Verification code has expired. Request a new code and try again.';

  @override
  String get authOtpInvalid =>
      'Verification code is incorrect. Check the code and try again.';

  @override
  String get authEmailInUse =>
      'An account already exists with this email. You can log in or reset your password.';

  @override
  String get authPhoneInUse =>
      'This phone number is already in use. Try logging in or enter a different number.';

  @override
  String get orDivider => 'or';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get phoneMethod => 'Phone';

  @override
  String get emailMethod => 'Email';

  @override
  String get searchProvider => 'Find a Provider';

  @override
  String get searchHintCatalog => 'Search for service or provider...';

  @override
  String get filtersActive => 'Filters active';

  @override
  String get clearFilters => 'Clear';

  @override
  String get myWallet => 'My SRV Wallet';

  @override
  String get walletEmptyProvider =>
      'You don\'t have an SRV wallet yet. It will be activated as your services are completed and confirmed.';

  @override
  String get walletEmptyCustomer => 'You don\'t have an SRV wallet yet.';

  @override
  String get availableSrvPoints => 'Available SRV Points';

  @override
  String get frozenLabel => 'Frozen';

  @override
  String get sentSpentLabel => 'Sent / Spent';

  @override
  String get spentLabel => 'Spent';

  @override
  String get pointHistory => 'Point History';

  @override
  String get transactionHistoryLoadFailed =>
      'Transaction history could not be loaded.';

  @override
  String get myLoyaltyStatus => 'My Loyalty Status';

  @override
  String get noLoyaltyYet => 'No loyalty records yet.';

  @override
  String get loyaltyProgramTitle => 'Loyalty Program';

  @override
  String get rewardEarned => 'Reward Earned!';

  @override
  String get rewardValidNextService => 'Valid for your next service request.';

  @override
  String rewardLockedDescription(Object target) {
    return 'Complete $target services to earn a 10% discount.';
  }

  @override
  String get loyaltyAutoDiscount =>
      'Your loyalty discount automatically appears on offers from this provider. No extra action needed to use your discount.';

  @override
  String get promotionTitle => 'Profile Promotion';

  @override
  String get boostTitle => 'Boost';

  @override
  String boostError(Object err) {
    return 'An error occurred: $err';
  }

  @override
  String get startBoost => 'Start Promotion';

  @override
  String get boostStarted => 'Promotion Started!';

  @override
  String get boostActiveStatus => 'Your profile is currently being promoted.';

  @override
  String boostRemaining(Object days, Object hours, Object minutes) {
    return '$days days $hours hours $minutes min remaining';
  }

  @override
  String boostRemainingShort(Object days, Object hours) {
    return '$days days $hours hours remaining';
  }

  @override
  String get okAction => 'OK';

  @override
  String get srvBalanceTitle => 'Your SRV Balance';

  @override
  String get currentStatus => 'Current';

  @override
  String get packageTitle => '20 SRV = 1 day profile promotion';

  @override
  String get benefitsTitle => 'Benefits';

  @override
  String get benefitVisibility => 'Appear at the top of category listings';

  @override
  String get benefitCityBoost => 'Stand out in city-based listings';

  @override
  String get benefitBadge => 'Featured badge on your profile';

  @override
  String get activeBoost => 'Active Promotion';

  @override
  String purchaseTitle(Object title) {
    return 'Purchase $title';
  }

  @override
  String get packageLabel => 'Package';

  @override
  String get amountLabel => 'Amount';

  @override
  String pointCost(Object points) {
    return '$points SRV';
  }

  @override
  String get irreversibleWarning => 'This action cannot be undone.';

  @override
  String get confirmAction => 'Confirm';

  @override
  String daysUnit(Object days) {
    return '$days days';
  }

  @override
  String get purchaseButton => 'Buy';

  @override
  String get boostActive => 'Promotion Active';

  @override
  String get timeExpired => 'Expired';

  @override
  String get remainingTime => 'remaining time';

  @override
  String get serviceConfirmationTitle => 'Service Confirmation';

  @override
  String get serviceCompletePrompt =>
      'Service completed. Please rate your satisfaction.';

  @override
  String get srvPointsInfo => 'Verify the service to earn 10 SRV Points.';

  @override
  String get confirmButton => 'Confirm';

  @override
  String get satisfiedOption => 'Satisfied';

  @override
  String get satisfiedSrvImpact => 'Provider earns +5 SRV';

  @override
  String get neutralOption => 'Neutral / Undecided';

  @override
  String get neutralSrvImpact => 'Provider earns 0 SRV';

  @override
  String get dissatisfiedOption => 'Dissatisfied';

  @override
  String get dissatisfiedSrvImpact => 'Provider loses -5 SRV';

  @override
  String get serviceConfirmedTitle => 'Service Confirmed';

  @override
  String srvPointsEarned(Object earned, Object total) {
    return 'Congratulations! You earned $earned SRV Points.';
  }

  @override
  String get reportIssueDescription =>
      'You can contact our support team to report the issue you experienced. It will be reviewed and we will get back to you.';

  @override
  String get closeAction => 'Close';

  @override
  String get reportButton => 'Report';

  @override
  String get supportNotified => 'Support team has been notified.';

  @override
  String get noCampaignsDesc =>
      'Create campaigns with your SRV points to attract customers.';

  @override
  String get pauseCampaign => 'Pause';

  @override
  String get boostCampaign => 'Boost';

  @override
  String get boostCampaignTitle => 'Boost Campaign';

  @override
  String get boostCampaignDesc =>
      'Reach more users by promoting your campaign.';

  @override
  String get oneDay => '1 Day';

  @override
  String get threeDays => '3 Days';

  @override
  String get sevenDays => '7 Days';

  @override
  String get boostDaysQuestion => 'How many days would you like to boost?';

  @override
  String get dayUnitLabel => 'days';

  @override
  String get newCampaignTitle => 'Create Campaign';

  @override
  String get editCampaignTitle => 'Edit Campaign';

  @override
  String get campaignCreatedSuccess => 'Campaign created successfully.';

  @override
  String campaignImageUploadFailed(Object error) {
    return 'Campaign created, image upload failed: $error';
  }

  @override
  String get imageTooBig10MB => 'File size cannot exceed 10 MB.';

  @override
  String get onlyImageAccepted => 'Only JPEG, PNG and WEBP are accepted.';

  @override
  String imagePickFailed(Object error) {
    return 'Image could not be selected: $error';
  }

  @override
  String get addImageTooltip => 'Add image';

  @override
  String get campaignTitleLabel => 'Campaign Title';

  @override
  String get campaignTitleRequired => 'Title is required';

  @override
  String get campaignDescriptionLabel => 'Description';

  @override
  String get campaignDescriptionHint => 'Write campaign details';

  @override
  String get discountRateLabel => 'Discount Rate';

  @override
  String discountRateHint(Object rate) {
    return 'e.g. $rate';
  }

  @override
  String get discountRateRequired => 'Discount rate is required';

  @override
  String get discountRateRange => 'Enter a valid rate (1-100)';

  @override
  String get startDateLabel => 'Start Date';

  @override
  String get endDateLabel => 'End Date';

  @override
  String get categorySelectHint => 'Select category';

  @override
  String get campaignTermsLabel => 'Campaign Terms';

  @override
  String get campaignTermsHint => 'Write campaign terms';

  @override
  String get saveCampaign => 'Save';

  @override
  String get notSelected => 'Not selected';

  @override
  String get campaignsViewTitle => 'Campaigns';

  @override
  String get noActiveCampaigns => 'No active campaigns at the moment.';

  @override
  String get campaignRemoved =>
      'This campaign may have been removed or expired.';

  @override
  String get backToCampaigns => 'Go Back';

  @override
  String get serviceAreasLabel => 'Service Areas';

  @override
  String get featuredBadge => 'Featured';

  @override
  String get createJobWithCampaign => 'Create a request with this campaign';

  @override
  String get campaignTermsSection => 'Campaign Terms';

  @override
  String get viewProfileButton => 'View Profile';

  @override
  String get providerFallback => 'Provider';

  @override
  String get customerFallback => 'Customer';

  @override
  String campaignDiscountApplied(Object rate) {
    return '%$rate discount will be applied';
  }

  @override
  String campaignLabel(Object name) {
    return 'Campaign: $name';
  }

  @override
  String get srvDiscountWithPoints => 'Discount with SRV';

  @override
  String get requestDiscountButton => 'Request Discount';

  @override
  String discountRequestDesc(Object balance) {
    return '40 SRV required for discount. Your balance: $balance SRV.';
  }

  @override
  String get offerDetailTitle => 'Offer Detail';

  @override
  String get offerInfo => 'Offer Information';

  @override
  String get offerDate => 'Offer Date';

  @override
  String get offerDescription => 'Description';

  @override
  String get relatedRequest => 'Related Request';

  @override
  String get viewRequestDetails => 'View Request Details';

  @override
  String get offerStatusLabel => 'Offer Status';

  @override
  String discountAppliedInfo(Object rate) {
    return '%$rate discount applied';
  }

  @override
  String get loyaltyRewardAvailable => 'You have a 10% loyalty discount';

  @override
  String loyaltyRewardDescription(Object count) {
    return 'You have completed $count services. You can use it on this offer.';
  }

  @override
  String get useLoyaltyDiscount => 'Use Loyalty Discount';

  @override
  String get loyaltyApplied => 'Loyalty discount applied. 10% discount earned.';

  @override
  String get sendOffer => 'Send Offer';

  @override
  String get resendOffer => 'Send New Offer';

  @override
  String get offerNotSent => 'Offer could not be sent.';

  @override
  String get offerGuidance =>
      'Submit a clear and feasible offer for the customer to evaluate.';

  @override
  String get offerCancelledStatus => 'Cancelled';

  @override
  String get alreadyOfferedTitle =>
      'You already sent an offer for this request';

  @override
  String get offerAmountLabel => 'Offer Amount';

  @override
  String get offerStatusSection => 'Status';

  @override
  String get needCancelExistingOffer =>
      'You must cancel your existing offer before sending a new one.';

  @override
  String get goBackButton => 'Go Back';

  @override
  String get reofferBanner =>
      'Your previous offer was cancelled. You can submit a new offer.';

  @override
  String get submitOfferButton => 'Submit Offer';

  @override
  String get myOffersTitle => 'My Offers';

  @override
  String get sessionNotFoundShort => 'Session not found.';

  @override
  String get providerInfoLoadFailedShort =>
      'Provider information could not be loaded.';

  @override
  String get noFilteredOffers => 'No offers matching the filter';

  @override
  String get noOffersYetTitle => 'No offers yet';

  @override
  String get noOffersDescFilter =>
      'No offers matching your selected filter. Try a different filter.';

  @override
  String get noOffersDescFirst =>
      'Browse available job listings and send your first offer.';

  @override
  String get viewJobListings => 'View Job Listings';

  @override
  String get pendingFilter => 'Pending';

  @override
  String get acceptedFilter => 'Accepted';

  @override
  String get rejectedFilter => 'Rejected';

  @override
  String get cancelledFilter => 'Cancelled';

  @override
  String get myProfileLabel => 'My Profile';

  @override
  String get planAppointment => 'Schedule Appointment';

  @override
  String get serviceProviderSection => 'Service Provider';

  @override
  String get dateAndTime => 'Date and Time';

  @override
  String get selectDateButton => 'Select Date';

  @override
  String get selectTimeButton => 'Select Time';

  @override
  String get addressSection => 'Address';

  @override
  String get serviceAddress => 'Service Address';

  @override
  String get serviceAddressHint =>
      'Enter the full address where the service will be provided';

  @override
  String get notesOptional => 'Notes (Optional)';

  @override
  String get noteForProvider => 'Note for Provider';

  @override
  String get noteHint => 'Add any special notes here';

  @override
  String get confirmAppointment => 'Confirm Appointment';

  @override
  String get selectAppointmentDate => 'Select Appointment Date';

  @override
  String get selectAppointmentTime => 'Select Appointment Time';

  @override
  String get selectDateTimeWarning => 'Please select a date and time.';

  @override
  String get appointmentFutureWarning =>
      'Appointment time must be in the future.';

  @override
  String get appointmentPlanned => 'Appointment scheduled.';

  @override
  String get appointmentPlanFailed => 'Appointment could not be scheduled.';

  @override
  String get appointmentDetailTitle => 'Appointment Detail';

  @override
  String appointmentStatusUpdated(Object status) {
    return 'Appointment status updated: $status';
  }

  @override
  String get appointmentStatusUpdateFail =>
      'Appointment status could not be updated. Please try again.';

  @override
  String get cancelAppointmentTitle => 'Cancel Appointment';

  @override
  String get cancelAppointmentConfirm =>
      'Are you sure you want to cancel this appointment? This action cannot be undone.';

  @override
  String get cancelAppointmentButton => 'Cancel';

  @override
  String get timeSection => 'Time';

  @override
  String get locationSectionShort => 'Location';

  @override
  String get addressNotSpecified => 'Address not specified';

  @override
  String get customerNote => 'Customer Note';

  @override
  String get appointmentStatusSection => 'Appointment Status';

  @override
  String get customerContact => 'Customer Contact';

  @override
  String get customerPhoneNotFound => 'Customer phone not found.';

  @override
  String get providerContact => 'Provider Contact';

  @override
  String get providerPhoneNotFound => 'Provider phone not found.';

  @override
  String get onTheWay => 'On the Way';

  @override
  String get workStarted => 'Work Started';

  @override
  String get completeWork => 'Complete Work';

  @override
  String get cancelAppointmentAction => 'Cancel Appointment';

  @override
  String get providerStatusUpdateNote =>
      'You can track here when the provider updates the appointment status.';

  @override
  String get rateProviderPrompt =>
      'Job completed! Would you like to rate the provider?';

  @override
  String get rateCustomerPrompt =>
      'Job completed! Would you like to rate the customer?';

  @override
  String get rateProvider => 'Rate Provider';

  @override
  String get rateCustomer => 'Rate Customer';

  @override
  String get earnSrvPoints => 'Earn SRV Points';

  @override
  String get earnSrvPointsDesc => 'Verify the service to earn 10 SRV Points.';

  @override
  String get verifyService => 'Verify Service';

  @override
  String get appointmentsTitle => 'Appointments';

  @override
  String get myRequestsTitle => 'My Requests';

  @override
  String get newRequestTooltip => 'New Request';

  @override
  String get categorySelection => 'Category Selection';

  @override
  String get jobDetailsStep => 'Job Details';

  @override
  String get locationInfoStep => 'Location Info';

  @override
  String get addPhotosStep => 'Add Photos';

  @override
  String get budgetDateStep => 'Budget & Date';

  @override
  String get summaryConfirmStep => 'Summary & Confirm';

  @override
  String get categoryStepSubtitle => 'What area do you need service in?';

  @override
  String get detailsStepSubtitle => 'Enter the title and details of your job.';

  @override
  String get locationStepSubtitle =>
      'Specify where the service will be provided.';

  @override
  String get mediaStepSubtitle => 'You can add photos related to the job.';

  @override
  String get budgetStepSubtitle =>
      'Enter your budget range and preferred date.';

  @override
  String get summaryStepSubtitle =>
      'Review your information before submitting.';

  @override
  String get createRequestButton => 'Create Request';

  @override
  String get sessionNotFoundLogin => 'Session not found. Please log in again.';

  @override
  String get requestCreatedSuccess =>
      'Your request has been created successfully.';

  @override
  String get requestDetailTitle => 'Request Detail';

  @override
  String get requestNotFoundShort => 'Request not found.';

  @override
  String get changesNotSaved => 'Changes could not be saved.';

  @override
  String get requestDeleted => 'Request deleted.';

  @override
  String get deleteFailed => 'Delete operation failed.';

  @override
  String get offerAcceptedMsg => 'Offer accepted.';

  @override
  String get offerAcceptFailed => 'Offer could not be accepted.';

  @override
  String get offerRejectedMsg => 'Offer rejected.';

  @override
  String get offerRejectFailed => 'Offer could not be rejected.';

  @override
  String get jobInfoSection => 'Job Info';

  @override
  String get photosSection => 'Photos';

  @override
  String get detailsSection => 'Details';

  @override
  String get statusLabel => 'Status';

  @override
  String get emergencyStatusLabel => 'Emergency';

  @override
  String get urgentBadge => 'Urgent';

  @override
  String get normalLabel => 'Normal';

  @override
  String get categoryLabel => 'Category';

  @override
  String get createdDateLabel => 'Created Date';

  @override
  String get locationSection => 'Location';

  @override
  String get cityDistrictLabel => 'City / District';

  @override
  String get addressLabel => 'Address';

  @override
  String get budgetDateSection => 'Budget & Date';

  @override
  String get budgetLabel => 'Budget';

  @override
  String get preferredDateLabel => 'Preferred Date';

  @override
  String get notSpecified => 'Not Specified';

  @override
  String get offersSection => 'Offers';

  @override
  String get deleteRequestTitle => 'Delete Request';

  @override
  String get deleteRequestConfirm =>
      'Are you sure you want to permanently delete this request? This action cannot be undone.';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get addPhotoButton => 'Add Photo';

  @override
  String photosSelectedCount(Object count) {
    return '$count photos selected';
  }

  @override
  String get photosHint => 'Photos showing the job condition';

  @override
  String get fileTooBig10MB => 'File size cannot exceed 10MB.';

  @override
  String unsupportedFileType(Object type) {
    return 'Unsupported file type: $type. Only JPEG, PNG and WEBP are accepted.';
  }

  @override
  String photoPickError(Object error) {
    return 'Error selecting photo: $error';
  }

  @override
  String get selectingPhotos => 'Selecting photos...';

  @override
  String get maxPhotosReached => 'Maximum number of photos reached.';

  @override
  String get clearAction => 'Clear';

  @override
  String morePhotosHint(Object remaining) {
    return '$remaining more photos can be added.';
  }

  @override
  String get addMorePhotos => 'Add More Photos';

  @override
  String get pickPhoto => 'Pick Photo';

  @override
  String get photoFormatInfo => 'PNG, JPG or WEBP - max 10MB';

  @override
  String get newBadge => 'NEW';

  @override
  String get budgetRangeTitle => 'Budget Range';

  @override
  String get minBudgetLabel => 'Min Budget';

  @override
  String get maxBudgetLabel => 'Max Budget';

  @override
  String get minBudgetRequired => 'Min budget is required';

  @override
  String get enterMaxBudget => 'Enter max budget';

  @override
  String get maxBudgetRequired => 'Max budget is required';

  @override
  String get enterMinBudget => 'Enter min budget';

  @override
  String get preferredDateTitle => 'Preferred Date';

  @override
  String get selectDateHint => 'Select date';

  @override
  String get preferredDateRequired => 'Preferred date is required.';

  @override
  String get selectPreferredDate => 'Select preferred date';

  @override
  String get selectAction => 'Select';

  @override
  String get requiredField => 'Required';

  @override
  String get jobSummarySection => 'Summary';

  @override
  String get summaryConfirmed => 'I confirm the accuracy of the information.';

  @override
  String get editAction => 'Edit';

  @override
  String get offerInfoTitle => 'Offer Information';

  @override
  String get offerAcceptedPanel => 'Offer Accepted';

  @override
  String get offerYourAccepted => 'Your Offer Accepted';

  @override
  String get acceptedAmount => 'Amount';

  @override
  String get appointmentSection => 'Appointment';

  @override
  String get notPlanned => 'Not Planned';

  @override
  String get appointmentDate => 'Date';

  @override
  String get providerContactShort => 'Provider Contact';

  @override
  String get jobCompletedMessage =>
      'Job completed. You can help other users by rating your experience.';

  @override
  String get newJobButton => 'Create New Job';

  @override
  String get offerAcceptedMessage =>
      'Offer accepted. Now you can schedule an appointment to start the process.';

  @override
  String get planAppointmentButton => 'Schedule Appointment';

  @override
  String get appointmentDetailButton => 'Appointment Details';

  @override
  String get jobCompletedProviderMsg =>
      'Job completed. Rate the customer to increase profile credibility.';

  @override
  String get waitingCustomerPlanning =>
      'Waiting for the customer to schedule. You can track here once planned.';

  @override
  String get rateProviderButton => 'Rate Provider';

  @override
  String get rateCustomerButton => 'Rate Customer';

  @override
  String get customerName => 'Customer';

  @override
  String get jobRequestsTitle => 'Job Requests';

  @override
  String get providerProfileNotFound => 'Provider profile not found.';

  @override
  String get needApprovalForOffer =>
      'Your application must be approved before you can send offers.';

  @override
  String get noAvailableJobs => 'No suitable requests at the moment.';

  @override
  String get yourOffer => 'Your Offer:';

  @override
  String get sendOfferButton => 'Send Offer';

  @override
  String get offerStatusLoadFailed => 'Offer status could not be loaded.';

  @override
  String get noRequestsYet => 'No requests yet';

  @override
  String get noRequestsDesc =>
      'Create your first request, our providers will send you offers.';

  @override
  String get createRequest => 'Create Request';

  @override
  String get tryAgainLabel => 'Try Again';

  @override
  String get locationNotSpecified => 'Location not specified';

  @override
  String get noBudget => 'No budget';

  @override
  String get pendingJobsStatus => 'Awaiting offers';

  @override
  String get offeredJobsStatus => 'Offers received';

  @override
  String get acceptedJobsStatus => 'Provider assigned';

  @override
  String get inProgressJobsStatus => 'In progress';

  @override
  String get completedJobsStatus => 'Completed';

  @override
  String get cancelledJobsStatus => 'Cancelled';

  @override
  String get pendingShort => 'Pending';

  @override
  String get hasOfferShort => 'Has offer';

  @override
  String get acceptedShort => 'Approved';

  @override
  String get inProgressShort => 'In progress';

  @override
  String get completedShort => 'Completed';

  @override
  String get cancelledShort => 'Cancelled';

  @override
  String get offerPendingWaiting => 'Awaiting Offers';

  @override
  String get offersReceivedStatus => 'Offers Received';

  @override
  String get plannedStatus => 'Scheduled';

  @override
  String get enRouteStatus => 'On the Way';

  @override
  String get inProgressStatus => 'In Progress';

  @override
  String get completedStatus => 'Completed';

  @override
  String get cancelledStatus => 'Cancelled';

  @override
  String get startedStatus => 'Started';

  @override
  String get emergencyCallSent =>
      'Your emergency call has been created, the nearest providers are being notified.';

  @override
  String get whatIsTheProblem => 'What is the problem?';

  @override
  String get problemHint => 'e.g. Water pipe burst';

  @override
  String get descriptionOptionalLabel => 'Description (optional)';

  @override
  String get addShortDescription => 'Add a short description';

  @override
  String get budgetTl => 'Budget (TL)';

  @override
  String get budgetHint => 'e.g. 2500';

  @override
  String get sending => 'Sending...';

  @override
  String get startEmergencyCall => 'Start Emergency Call';

  @override
  String get locationManualPickHint =>
      'Location could not be retrieved. You can manually select from the map.';

  @override
  String get selectYourLocation => 'Select Your Location';

  @override
  String get emergencyCallsTitle => 'Emergency Calls';

  @override
  String get noEmergencyNearby => 'No emergency calls nearby';

  @override
  String loadFailedError(Object error) {
    return 'Failed to load: $error';
  }

  @override
  String get acceptEmergencyCall => 'Accept Emergency Call';

  @override
  String get priceTl => 'Price (₺)';

  @override
  String get emergencyAccepted => 'Emergency call accepted!';

  @override
  String get sendOfferAction => 'Send Offer';

  @override
  String get liveTrackingTitle => 'Live Tracking';

  @override
  String get locationServiceOff => 'Location service is off.';

  @override
  String get waitingForLocation => 'Waiting for location...';

  @override
  String estimatedDistance(Object distance) {
    return 'Estimated Distance: $distance km';
  }

  @override
  String lastUpdateLabel(Object time) {
    return 'Last update: $time';
  }

  @override
  String get craftsmanLabel => 'Craftsman';

  @override
  String radiusLabel(Object radius) {
    return 'Provider Search Radius: $radius km';
  }

  @override
  String get quickOfferChip => 'My Offer';

  @override
  String get quickOffersChip => 'Offers';

  @override
  String get quickLocationChip => 'Location';

  @override
  String get quickMapChip => 'Map';

  @override
  String get quickAppointmentChip => 'Appointment';

  @override
  String srpPointsLabel(Object points) {
    return '$points SRV';
  }

  @override
  String discountPointsRate(Object points, Object rate) {
    return '$points SRV = %$rate discount';
  }

  @override
  String customerPrefix(Object name) {
    return 'Customer: $name';
  }

  @override
  String requestPrefix(Object name) {
    return 'Request: $name';
  }

  @override
  String get rejectAction => 'Reject';

  @override
  String get acceptAction => 'Accept';

  @override
  String get discountRequestPending => 'Pending';

  @override
  String get discountRequestAccepted => 'Accepted';

  @override
  String get discountRequestRejected => 'Rejected';

  @override
  String get walletSummaryTotal => 'Total';

  @override
  String get walletSummaryAvailable => 'Available';

  @override
  String get walletSummaryPending => 'Pending';

  @override
  String get walletSummarySpent => 'Spent';

  @override
  String get discountInfoTitle => 'Discount Request';

  @override
  String customerDiscountRequest(Object rate) {
    return 'Customer requests %$rate discount.';
  }

  @override
  String srvDiscountBanner(Object points, Object rate) {
    return '$points SRV for %$rate discount';
  }

  @override
  String get discountPendingApproval => 'Subject to provider approval.';

  @override
  String get discountRequestButtonShort => 'Request';

  @override
  String get discountStatusTransferred => 'Transferred';

  @override
  String get profileEditAddress => 'Address';

  @override
  String get srvDiscountPageTitle => 'Discount with SRV';

  @override
  String get fortySrvTenPercent => 'Send 40 SRV, get 10% discount';

  @override
  String get discountForSelectedOffer => '10% discount on selected offer';

  @override
  String get srvPendingInfo =>
      'Your 40 SRV will be held pending and transferred when the provider accepts and the service is completed.';

  @override
  String get boostHistoryTitle => 'Past Promotions';

  @override
  String get boostHistoryEmpty => 'No past promotions found.';

  @override
  String get noBoostYet => 'No promotions yet';

  @override
  String get noBoostYetDesc =>
      'Promote your profile with SRV points and reach more customers.';

  @override
  String get pastSection => 'Past';

  @override
  String get boostHistoryInfo => 'Profile Promotion';

  @override
  String get featuredJobLabel => 'Featured Listing';

  @override
  String get featuredCampaignLabel => 'Featured Campaign';

  @override
  String get featuredProviderLabel => 'Featured Provider';

  @override
  String get rewardReady => 'Reward Ready';

  @override
  String get srvPointsEarnedLabel => 'Points Earned';

  @override
  String get citySelectHint => 'Select city';

  @override
  String get districtSelectHint => 'Service Areas';

  @override
  String get districtSelectEmpty =>
      'Select a city first to choose service districts.';

  @override
  String get noDistrictsForCity => 'No service districts found for this city.';

  @override
  String get discountRequestTitle => 'Discount Request';

  @override
  String discountPercentRequest(Object rate) {
    return '%$rate discount request';
  }

  @override
  String srvDiscountNotEnoughShort(Object required, Object balance) {
    return '$required SRV required for discount. Your balance: $balance SRV.';
  }

  @override
  String get noAppointmentsYet => 'No appointments yet.';

  @override
  String get chatOfferInfoNotFound => 'Offer information not found.';

  @override
  String get chatAppointmentInfoNotFound =>
      'Appointment information not found.';

  @override
  String get chatInfoLoadFailed => 'Chat information could not be loaded.';

  @override
  String get chatStartFailed => 'Chat could not be started.';

  @override
  String chatImageSendFailed(Object error) {
    return 'Image could not be sent: $error';
  }

  @override
  String get customerNotPlanned =>
      'Customer has not scheduled an appointment yet.';

  @override
  String get goToAppointmentDetail => 'Go to Appointment Details';

  @override
  String get reviewCompleted => 'Review completed';

  @override
  String get reviewTheJob => 'Review the job';

  @override
  String get messageDeleted => 'This message was deleted.';

  @override
  String get deleteConversation => 'Delete Conversation';

  @override
  String deleteConversationFailed(Object error) {
    return 'Could not delete conversation: $error';
  }

  @override
  String get send => 'Send';

  @override
  String get filterTitle => 'Filter';

  @override
  String get minRatingFilter => 'Minimum Rating';

  @override
  String get applyFilter => 'Apply';

  @override
  String get campaignTitleHint => 'e.g. Summer Sale';

  @override
  String get campaignCityHint => 'e.g. Istanbul';

  @override
  String errorWithMessage(Object message) {
    return 'Error: $message';
  }

  @override
  String get offerStatusPendingLabel => 'Offer Pending';

  @override
  String get offerStatusAcceptedLabel => 'Offer Accepted';

  @override
  String get offerStatusRejectedLabel => 'Offer Rejected';

  @override
  String get locationSharePrefix => 'Location shared';

  @override
  String get offerAcceptedNotificationTitle => 'Offer Accepted';

  @override
  String get offerAcceptedNotificationBody =>
      'Your offer was accepted by the customer.';

  @override
  String get awaitingPriceOffer => 'Awaiting Price Offer';

  @override
  String get campaignDiscountTitle => 'Campaign Discount';

  @override
  String get loyaltyDiscountTitle => 'Loyalty Discount';

  @override
  String get reviewCustomerPrompt =>
      'Review the customer to contribute to profile reliability.';

  @override
  String get reviewProviderPrompt => 'Review the provider to help other users.';

  @override
  String get srvNonCashNotice =>
      'SRV Points cannot be exchanged for cash; they are used only for discounts and benefits within Servio.';

  @override
  String get srvHoldNotice =>
      'Your SRV points are on hold until the provider confirms. They will be added to your available balance after confirmation.';

  @override
  String get boostedBadge => 'Boosted';

  @override
  String get categoryNotFoundLabel => 'Category not found';

  @override
  String get loyaltyDiscountSixthService =>
      'Earn 10% discount on your 6th service.';

  @override
  String get providerCategoryNotFound =>
      'Your service category could not be found';

  @override
  String get campaignCategoryRequired => 'Campaign category is required';

  @override
  String get campaignTermPlaceholder => 'Add campaign term';

  @override
  String get addTermTooltip => 'Add term';

  @override
  String get removeTermTooltip => 'Remove term';

  @override
  String get mVPFixedLabel => 'MVP Fixed';

  @override
  String get activePromotionLabel => 'Active Promotion';

  @override
  String get customerProfileTitle => 'Customer Profile';

  @override
  String appointmentStatusUpdatedBody(Object status) {
    return 'Appointment status updated to \"$status\".';
  }

  @override
  String get statusScheduled => 'scheduled';

  @override
  String get statusEnRoute => 'on the way';

  @override
  String get statusInProgress => 'in progress';

  @override
  String get statusCompleted => 'completed';

  @override
  String get statusCancelled => 'cancelled';

  @override
  String profileLoadFailedWithError(Object err) {
    return 'Profile could not be loaded: $err';
  }

  @override
  String durationExample(Object count) {
    return 'e.g. $count';
  }

  @override
  String get earnedLabel => 'Earned';

  @override
  String get sentLabel => 'Sent';

  @override
  String get spendLabel => 'Spending';

  @override
  String get draftLabel => 'Draft';

  @override
  String get pendingApprovalLabel => 'Pending Approval';

  @override
  String get pausedLabel => 'Paused';

  @override
  String get expiredLabel => 'Expired';

  @override
  String get removedLabel => 'Removed';

  @override
  String get pendingReviewLabel => 'Under Review';

  @override
  String get approvedLabel => 'Approved';

  @override
  String get revisionRequiredLabel => 'Revision Required';

  @override
  String get rejectedLabel => 'Rejected';

  @override
  String get newOfferNotificationTitle => 'New Offer';

  @override
  String get newOfferNotificationBody =>
      'You received a new offer for your job.';

  @override
  String get newAppointmentNotificationTitle => 'New Appointment';

  @override
  String get newAppointmentNotificationBody =>
      'A new appointment has been created.';

  @override
  String get newMessageNotificationTitle => 'New Message';

  @override
  String get imageSentNotification => 'Image sent';

  @override
  String get alreadyReviewedSubtitle => 'You have already reviewed this job.';

  @override
  String get maxPhotosReachedDetail => 'You can add a maximum of 5 photos.';
}
