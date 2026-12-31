/// Translation keys for `assets/translations/{en,ar}.json`.
///
/// Use with easy_localization: `Text(LocaleKeys.navHome.tr())`.
/// Every key must exist in BOTH files. Add keys here when a screen is built,
/// grouped by feature, so typos are caught by the compiler instead of
/// showing raw keys at runtime.
abstract final class LocaleKeys {
  static const String login = 'login';

  // splash (C01)
  /// Screen-reader announcement: "Tut Care, loading".
  static const String splashSemanticLabel = 'splash.semanticLabel';

  // welcome (C02)
  static const String welcomeTitle = 'welcome.title';
  static const String welcomeDescription = 'welcome.description';
  static const String welcomeChooseLanguage = 'welcome.chooseLanguage';
  static const String welcomeEnglish = 'welcome.english';
  static const String welcomeArabic = 'welcome.arabic';
  static const String welcomeArabicDescription = 'welcome.arabicDescription';
  static const String welcomeMoreLanguages = 'welcome.moreLanguages';
  static const String welcomeMoreLanguagesList = 'welcome.moreLanguagesList';

  // role (C04)
  static const String roleTitle = 'role.title';
  static const String roleNeedAssistance = 'role.needAssistance';
  static const String roleNeedAssistanceDescription =
      'role.needAssistanceDescription';
  static const String roleWantToHelp = 'role.wantToHelp';
  static const String roleWantToHelpDescription = 'role.wantToHelpDescription';

  // phone (C05)
  static const String phoneAppBarTitle = 'phone.appBarTitle';
  static const String phoneTitle = 'phone.title';
  static const String phoneDescription = 'phone.description';
  static const String phoneFieldLabel = 'phone.fieldLabel';
  static const String phoneSendCode = 'phone.sendCode';
  static const String phoneUseEmail = 'phone.useEmail';

  // verification code (C06)
  static const String verificationAppBarTitle = 'verification.appBarTitle';

  /// Arg: the masked phone number.
  static const String verificationCodeSentTo = 'verification.codeSentTo';

  /// Screen-reader label of the six code boxes.
  static const String verificationCodeFieldLabel =
      'verification.codeFieldLabel';
  static const String verificationBannerTitle = 'verification.bannerTitle';
  static const String verificationBannerMessage = 'verification.bannerMessage';
  static const String verificationResendCode = 'verification.resendCode';
  static const String verificationChangeNumber = 'verification.changeNumber';
  static const String verificationVerify = 'verification.verify';

  // your name (C07)
  static const String yourNameAppBarTitle = 'yourName.appBarTitle';
  static const String yourNameTitle = 'yourName.title';
  static const String yourNameDescription = 'yourName.description';
  static const String yourNameFieldLabel = 'yourName.fieldLabel';
  static const String yourNameFieldHint = 'yourName.fieldHint';
  static const String yourNameGoToHome = 'yourName.goToHome';
  static const String yourNameSkip = 'yourName.skip';

  // location permission
  static const String locationPermissionTitle = 'locationPermission.title';
  static const String locationPermissionDescription =
      'locationPermission.description';
  static const String locationPermissionAllow = 'locationPermission.allow';
  static const String locationPermissionTypeAddress =
      'locationPermission.typeAddress';

  // your request (C23)
  static const String yourRequestAppBarTitle = 'yourRequest.appBarTitle';
  static const String yourRequestSummaryTitle = 'yourRequest.summaryTitle';
  static const String yourRequestSummaryMessage = 'yourRequest.summaryMessage';
  static const String yourRequestAcceptsYourPrice =
      'yourRequest.acceptsYourPrice';
  static const String yourRequestCounterofferNotAgreed =
      'yourRequest.counterofferNotAgreed';
  static const String yourRequestCounter = 'yourRequest.counter';
  static const String yourRequestDecline = 'yourRequest.decline';
  static const String yourRequestViewProfile = 'yourRequest.viewProfile';
  static const String yourRequestCancelRequest = 'yourRequest.cancelRequest';

  // Offer content shown in the design. Real offers will come from the API.
  static const String yourRequestOffer1Name = 'yourRequest.offer1Name';
  static const String yourRequestOffer1Initials = 'yourRequest.offer1Initials';
  static const String yourRequestOffer1Meta = 'yourRequest.offer1Meta';
  static const String yourRequestOffer1Price = 'yourRequest.offer1Price';
  static const String yourRequestOffer1Accept = 'yourRequest.offer1Accept';
  static const String yourRequestOffer2Name = 'yourRequest.offer2Name';
  static const String yourRequestOffer2FirstName =
      'yourRequest.offer2FirstName';
  static const String yourRequestOffer2Initials = 'yourRequest.offer2Initials';
  static const String yourRequestOffer2Meta = 'yourRequest.offer2Meta';
  static const String yourRequestOffer2Counter = 'yourRequest.offer2Counter';
  static const String yourRequestOffer2Accept = 'yourRequest.offer2Accept';

  // request a person (C20)
  static const String requestPersonAppBarTitle = 'requestPerson.appBarTitle';
  static const String requestPersonTitle = 'requestPerson.title';

  /// The sample request text shown in the design's filled state.
  static const String requestPersonDescriptionSample =
      'requestPerson.descriptionSample';
  static const String requestPersonSpeak = 'requestPerson.speak';
  static const String requestPersonListening = 'requestPerson.listening';
  static const String requestPersonStopVoiceInput =
      'requestPerson.stopVoiceInput';
  static const String requestPersonWhereTitle = 'requestPerson.whereTitle';

  /// Arg: the area, e.g. "Dokki, Giza".
  static const String requestPersonWhereLocation =
      'requestPerson.whereLocation';

  /// The area the design shows before the real location is known.
  static const String requestPersonWhereSampleArea =
      'requestPerson.whereSampleArea';
  static const String requestPersonChangeLocation =
      'requestPerson.changeLocation';
  static const String requestPersonAddressHint = 'requestPerson.addressHint';
  static const String requestPersonUseCurrentLocation =
      'requestPerson.useCurrentLocation';
  static const String requestPersonFindingLocation =
      'requestPerson.findingLocation';

  /// Arg: the amount, e.g. "80".
  static const String requestPersonPrice = 'requestPerson.price';
  static const String requestPersonOfferCaption = 'requestPerson.offerCaption';
  static const String requestPersonIncreaseOffer =
      'requestPerson.increaseOffer';
  static const String requestPersonDecreaseOffer =
      'requestPerson.decreaseOffer';

  /// Arg: the formatted price, e.g. "80 EGP".
  static const String requestPersonSendRequest = 'requestPerson.sendRequest';
  static const String requestPersonSettings = 'requestPerson.settings';

  // Map overlay cards (the design shows the same English text in Arabic).
  static const String requestPersonMapDropoff = 'requestPerson.mapDropoff';
  static const String requestPersonMapDropoffTime =
      'requestPerson.mapDropoffTime';
  static const String requestPersonMapTimeSuffix =
      'requestPerson.mapTimeSuffix';
  static const String requestPersonMapPickup = 'requestPerson.mapPickup';
  static const String requestPersonMapPickupMinutes =
      'requestPerson.mapPickupMinutes';
  static const String requestPersonMapMinutesUnit =
      'requestPerson.mapMinutesUnit';
  static const String requestPersonMapOptions = 'requestPerson.mapOptions';

  // Messages for voice input and the current location.
  static const String requestPersonMicPermissionDenied =
      'requestPerson.messages.micPermissionDenied';
  static const String requestPersonSpeechUnavailable =
      'requestPerson.messages.speechUnavailable';
  static const String requestPersonSpeechLanguageUnavailable =
      'requestPerson.messages.speechLanguageUnavailable';
  static const String requestPersonSpeechNoMatch =
      'requestPerson.messages.speechNoMatch';
  static const String requestPersonSpeechError =
      'requestPerson.messages.speechError';
  static const String requestPersonLocationServiceDisabled =
      'requestPerson.messages.locationServiceDisabled';
  static const String requestPersonLocationPermissionDenied =
      'requestPerson.messages.locationPermissionDenied';
  static const String requestPersonLocationPermissionDeniedForever =
      'requestPerson.messages.locationPermissionDeniedForever';
  static const String requestPersonLocationAddressNotFound =
      'requestPerson.messages.locationAddressNotFound';
  static const String requestPersonLocationError =
      'requestPerson.messages.locationError';

  // counteroffer sheet (C26)
  /// Arg: the other person's first name.
  static const String counterofferTitle = 'counteroffer.title';

  /// Args: first name, their price, your price (formatted).
  static const String counterofferSummary = 'counteroffer.summary';

  /// Arg: the amount, e.g. "90".
  static const String counterofferPrice = 'counteroffer.price';
  static const String counterofferNewOfferCaption =
      'counteroffer.newOfferCaption';
  static const String counterofferBannerTitle = 'counteroffer.bannerTitle';

  /// Arg: the other person's first name.
  static const String counterofferBannerMessage = 'counteroffer.bannerMessage';

  /// Arg: the new price (formatted).
  static const String counterofferSend = 'counteroffer.send';
  static const String counterofferCancel = 'counteroffer.cancel';

  // assistant profile (C25). Content is the design's sample; real profiles
  // will come from the API.
  static const String assistantProfileAppBarTitle =
      'assistantProfile.appBarTitle';
  static const String assistantProfileRating = 'assistantProfile.rating';
  static const String assistantProfileVerified = 'assistantProfile.verified';
  static const String assistantProfileAreaLabel = 'assistantProfile.areaLabel';
  static const String assistantProfileArea = 'assistantProfile.area';
  static const String assistantProfileExperienceLabel =
      'assistantProfile.experienceLabel';
  static const String assistantProfileExperience =
      'assistantProfile.experience';
  static const String assistantProfileLanguagesLabel =
      'assistantProfile.languagesLabel';
  static const String assistantProfileLanguages = 'assistantProfile.languages';
  static const String assistantProfileCarLabel = 'assistantProfile.carLabel';
  static const String assistantProfileCar = 'assistantProfile.car';
  static const String assistantProfileSkillsTitle =
      'assistantProfile.skillsTitle';

  /// The skills in the order the design shows them for each language.
  static const String assistantProfileSkill1 = 'assistantProfile.skill1';
  static const String assistantProfileSkill2 = 'assistantProfile.skill2';
  static const String assistantProfileSkill3 = 'assistantProfile.skill3';
  static const String assistantProfileSkill4 = 'assistantProfile.skill4';
  static const String assistantProfileAboutTitle =
      'assistantProfile.aboutTitle';
  static const String assistantProfileAbout = 'assistantProfile.about';
  static const String assistantProfileReviewsTitle =
      'assistantProfile.reviewsTitle';
  static const String assistantProfileReview1Name =
      'assistantProfile.review1Name';
  static const String assistantProfileReview1Text =
      'assistantProfile.review1Text';
  static const String assistantProfileReview2Name =
      'assistantProfile.review2Name';
  static const String assistantProfileReview2Text =
      'assistantProfile.review2Text';

  /// Screen-reader value of a row of stars, e.g. "5 out of 5 stars". Arg: the
  /// number.
  static const String assistantProfileStarsValue =
      'assistantProfile.starsValue';
  static const String assistantProfileOfferLabel =
      'assistantProfile.offerLabel';
  static const String assistantProfileOfferValue =
      'assistantProfile.offerValue';
  static const String assistantProfileAccept = 'assistantProfile.accept';

  // booking status (C28). Content is the design's sample; real bookings will
  // come from the API.
  static const String bookingStatusAppBarTitle = 'bookingStatus.appBarTitle';
  static const String bookingStatusAssistantMeta =
      'bookingStatus.assistantMeta';
  static const String bookingStatusCall = 'bookingStatus.call';

  /// Screen-reader label of the chat button. Not shown in the design.
  static const String bookingStatusMessage = 'bookingStatus.message';
  static const String bookingStatusStatusTitle = 'bookingStatus.statusTitle';
  static const String bookingStatusStatusMessage =
      'bookingStatus.statusMessage';
  static const String bookingStatusMeetingLabel = 'bookingStatus.meetingLabel';
  static const String bookingStatusMeetingValue = 'bookingStatus.meetingValue';
  static const String bookingStatusShareTitle = 'bookingStatus.shareTitle';
  static const String bookingStatusShareSubtitle =
      'bookingStatus.shareSubtitle';
  static const String bookingStatusReportTitle = 'bookingStatus.reportTitle';
  static const String bookingStatusReportSubtitle =
      'bookingStatus.reportSubtitle';
  static const String bookingStatusCancel = 'bookingStatus.cancel';

  // common
  static const String commonContinue = 'common.continue';

  /// Screen-reader label of the app bar's back button.
  static const String commonBack = 'common.back';

  /// Screen-reader position, e.g. "1 of 2". Args: position, total.
  static const String commonPositionOf = 'common.positionOf';
  static const String commonStartVoiceInput = 'common.startVoiceInput';

  /// Screen-reader value, e.g. "130 percent". Arg: the number.
  static const String commonPercentValue = 'common.percentValue';

  // sizeControl
  static const String sizeControlTitle = 'sizeControl.title';
  static const String sizeControlReset = 'sizeControl.reset';
  static const String sizeControlDecrease = 'sizeControl.decrease';
  static const String sizeControlIncrease = 'sizeControl.increase';

  // nav (client bottom navigation)
  static const String navLive = 'nav.live';
  static const String navSmartScan = 'nav.smartScan';
  static const String navHome = 'nav.home';
  static const String navBookings = 'nav.bookings';
  static const String navProfile = 'nav.profile';

  /// Screen-reader hint, e.g. "Tab 3 of 5". Args: position, total.
  static const String navTabPosition = 'nav.tabPosition';

  // I08 · Follow-up conversation.
  static const String followUpAppBarTitle = 'followUp.appBarTitle';
  static const String followUpInputHint = 'followUp.inputHint';
  static const String followUpPlayVoice = 'followUp.playVoice';
  static const String followUpVoiceDuration = 'followUp.voiceDuration';
  static const String followUpVoiceMeta = 'followUp.voiceMeta';
  static const String followUpAnswer1Text = 'followUp.answer1Text';
  static const String followUpAnswer1Meta = 'followUp.answer1Meta';
  static const String followUpQuestion2Text = 'followUp.question2Text';
  static const String followUpQuestion2Meta = 'followUp.question2Meta';
  static const String followUpAnswer2Text = 'followUp.answer2Text';
  static const String followUpAnswer2Meta = 'followUp.answer2Meta';
  static const String followUpFromYou = 'followUp.fromYou';
  static const String followUpFromAssistant = 'followUp.fromAssistant';

  // Notifications.
  static const String notificationsAppBarTitle = 'notifications.appBarTitle';
  static const String notificationsItem1Title = 'notifications.item1Title';
  static const String notificationsItem1Meta = 'notifications.item1Meta';
  static const String notificationsItem2Title = 'notifications.item2Title';
  static const String notificationsItem2Meta = 'notifications.item2Meta';
  static const String notificationsItem3Title = 'notifications.item3Title';
  static const String notificationsItem3Meta = 'notifications.item3Meta';
  static const String notificationsItem4Title = 'notifications.item4Title';
  static const String notificationsItem4Meta = 'notifications.item4Meta';

  // C30 · Service complete · pay & rate.
  static const String serviceCompleteAppBarTitle =
      'serviceComplete.appBarTitle';
  static const String serviceCompleteChip = 'serviceComplete.chip';
  static const String serviceCompleteTitle = 'serviceComplete.title';
  static const String serviceCompletePriceLabel = 'serviceComplete.priceLabel';
  static const String serviceCompletePriceValue = 'serviceComplete.priceValue';
  static const String serviceCompleteTimeLabel = 'serviceComplete.timeLabel';
  static const String serviceCompleteTimeValue = 'serviceComplete.timeValue';
  static const String serviceCompleteRatingQuestion =
      'serviceComplete.ratingQuestion';
  static const String serviceCompleteRatingValue =
      'serviceComplete.ratingValue';
  static const String serviceCompleteContinueToPayment =
      'serviceComplete.continueToPayment';
  static const String serviceCompleteReport = 'serviceComplete.report';

  // No one available yet.
  static const String noOneAvailableAppBarTitle = 'noOneAvailable.appBarTitle';
  static const String noOneAvailableTitle = 'noOneAvailable.title';
  static const String noOneAvailableMessage = 'noOneAvailable.message';
  static const String noOneAvailableKeepWaiting = 'noOneAvailable.keepWaiting';
  static const String noOneAvailableRaisePrice = 'noOneAvailable.raisePrice';
  static const String noOneAvailableSchedule = 'noOneAvailable.schedule';
  static const String noOneAvailableCancel = 'noOneAvailable.cancel';

  // Request cancelled.
  static const String requestCancelledTitle = 'requestCancelled.title';
  static const String requestCancelledMessage = 'requestCancelled.message';
  static const String requestCancelledNewRequest =
      'requestCancelled.newRequest';
  static const String requestCancelledBackHome = 'requestCancelled.backHome';

  // Booking cancelled by the assistant.
  static const String bookingCancelledAppBarTitle =
      'bookingCancelled.appBarTitle';
  static const String bookingCancelledChip = 'bookingCancelled.chip';
  static const String bookingCancelledTitle = 'bookingCancelled.title';
  static const String bookingCancelledMessage = 'bookingCancelled.message';
  static const String bookingCancelledSendAgain = 'bookingCancelled.sendAgain';
  static const String bookingCancelledBackHome = 'bookingCancelled.backHome';

  // Account unavailable (role or account status this app has no screens for).
  static const String accountUnavailableTitle = 'accountUnavailable.title';
  static const String accountUnavailableMessage = 'accountUnavailable.message';
  static const String accountUnavailableAction = 'accountUnavailable.action';

  // Offline.
  static const String offlineTitle = 'offline.title';
  static const String offlineMessage = 'offline.message';
  static const String offlineTryAgain = 'offline.tryAgain';

  // C36 · Report or block sheet.
  static const String reportSheetSampleName = 'reportSheet.sampleName';
  static const String reportSheetTitle = 'reportSheet.title';
  static const String reportSheetReasonNoShow = 'reportSheet.reasonNoShow';
  static const String reportSheetReasonMoreMoney =
      'reportSheet.reasonMoreMoney';
  static const String reportSheetReasonUnsafe = 'reportSheet.reasonUnsafe';
  static const String reportSheetReasonOther = 'reportSheet.reasonOther';
  static const String reportSheetBlockTitle = 'reportSheet.blockTitle';
  static const String reportSheetBlockSubtitle = 'reportSheet.blockSubtitle';
  static const String reportSheetCallSupport = 'reportSheet.callSupport';
  static const String reportSheetCancel = 'reportSheet.cancel';

  // Payment failed.
  static const String paymentFailedAppBarTitle = 'paymentFailed.appBarTitle';
  static const String paymentFailedChip = 'paymentFailed.chip';
  static const String paymentFailedBannerTitle = 'paymentFailed.bannerTitle';
  static const String paymentFailedBannerMessage =
      'paymentFailed.bannerMessage';
  static const String paymentFailedAmountLabel = 'paymentFailed.amountLabel';
  static const String paymentFailedAmountValue = 'paymentFailed.amountValue';
  static const String paymentFailedMethodLabel = 'paymentFailed.methodLabel';
  static const String paymentFailedMethodValue = 'paymentFailed.methodValue';
  static const String paymentFailedMethodCard = 'paymentFailed.methodCard';
  static const String paymentFailedTryAgain = 'paymentFailed.tryAgain';
  static const String paymentFailedChooseMethod = 'paymentFailed.chooseMethod';
  static const String paymentFailedPayCash = 'paymentFailed.payCash';
  static const String paymentAppBarTitle = 'payment.appBarTitle';
  static const String paymentTotalLabel = 'payment.totalLabel';
  static const String paymentTotalAmount = 'payment.totalAmount';
  static const String paymentCurrency = 'payment.currency';
  static const String paymentTripFare = 'payment.tripFare';
  static const String paymentOnlineSection = 'payment.onlineSection';
  static const String paymentCardTitle = 'payment.cardTitle';
  static const String paymentVisaSubtitle = 'payment.visaSubtitle';
  static const String paymentAddVisa = 'payment.addVisa';
  static const String paymentDeleteCardNamed = 'payment.deleteCardNamed';
  static const String paymentInstaPayTitle = 'payment.instaPayTitle';
  static const String paymentInstaPaySubtitle = 'payment.instaPaySubtitle';
  static const String paymentFawryTitle = 'payment.fawryTitle';
  static const String paymentFawrySubtitle = 'payment.fawrySubtitle';
  static const String paymentCashSection = 'payment.cashSection';
  static const String paymentCashTitle = 'payment.cashTitle';
  static const String paymentCashSubtitle = 'payment.cashSubtitle';
  static const String paymentPay = 'payment.pay';
  static const String paymentSecuredBy = 'payment.securedBy';
  static const String paymentFawryCodeLabel = 'payment.fawryCodeLabel';
  static const String paymentFawryCodeValue = 'payment.fawryCodeValue';
  static const String paymentFawryAmountLabel = 'payment.fawryAmountLabel';
  static const String paymentFawryInstructions = 'payment.fawryInstructions';
  static const String paymentDone = 'payment.done';
  static const String paymentFailedTitle = 'payment.failedTitle';
  static const String paymentFailedMessage = 'payment.failedMessage';
  static const String paymentInstaPayBankLabel = 'payment.instaPayBankLabel';
  static const String paymentInstaPayBankValue = 'payment.instaPayBankValue';
  static const String paymentInstaPayAccountNameLabel =
      'payment.instaPayAccountNameLabel';
  static const String paymentInstaPayAccountNameValue =
      'payment.instaPayAccountNameValue';
  static const String paymentInstaPayAccountNumberLabel =
      'payment.instaPayAccountNumberLabel';
  static const String paymentInstaPayAccountNumberValue =
      'payment.instaPayAccountNumberValue';
  static const String paymentInstaPayAddressLabel =
      'payment.instaPayAddressLabel';
  static const String paymentInstaPayAddressValue =
      'payment.instaPayAddressValue';
  static const String paymentInstaPayInstructions =
      'payment.instaPayInstructions';
  static const String paymentSent = 'payment.sent';
  static const String addCardTitle = 'addCard.title';
  static const String addCardCardNumber = 'addCard.cardNumber';
  static const String addCardCardNumberHint = 'addCard.cardNumberHint';
  static const String addCardName = 'addCard.name';
  static const String addCardNameHint = 'addCard.nameHint';
  static const String addCardExpiry = 'addCard.expiry';
  static const String addCardExpiryHint = 'addCard.expiryHint';
  static const String addCardCvv = 'addCard.cvv';
  static const String addCardCvvHint = 'addCard.cvvHint';
  static const String addCardSave = 'addCard.save';
  static const String addCardCancel = 'addCard.cancel';
  static const String removeCardTitle = 'removeCard.title';
  static const String removeCardMessage = 'removeCard.message';
  static const String removeCardRemove = 'removeCard.remove';
  static const String removeCardCancel = 'removeCard.cancel';
  static const String paymentDoneTitle = 'paymentDone.title';
  static const String paymentDoneMessage = 'paymentDone.message';
  static const String paymentDoneAmountLabel = 'paymentDone.amountLabel';
  static const String paymentDoneMethodLabel = 'paymentDone.methodLabel';
  static const String paymentDoneMethodValue = 'paymentDone.methodValue';
  static const String paymentDoneDateLabel = 'paymentDone.dateLabel';
  static const String paymentDoneDateValue = 'paymentDone.dateValue';
  static const String paymentDoneReferenceLabel = 'paymentDone.referenceLabel';
  static const String paymentDoneReferenceValue = 'paymentDone.referenceValue';
  static const String paymentDoneViewReceipt = 'paymentDone.viewReceipt';

  // Home.
  static const String homeGreeting = 'home.greeting';
  static const String homeSampleName = 'home.sampleName';
  static const String homeSubtitle = 'home.subtitle';
  static const String homeRequestPerson = 'home.requestPerson';
  static const String homeAskAi = 'home.askAi';
  static const String homeShareScreen = 'home.shareScreen';

  // Profile (client).
  static const String profileName = 'profile.name';
  static const String profileInitials = 'profile.initials';
  static const String profilePhone = 'profile.phone';
  static const String profileEditProfile = 'profile.editProfile';
  static const String profilePreferences = 'profile.preferences';
  static const String profileAccessibility = 'profile.accessibility';
  static const String profileAccessibilitySubtitle =
      'profile.accessibilitySubtitle';
  static const String profileAppearance = 'profile.appearance';
  static const String profileAppearanceValue = 'profile.appearanceValue';
  static const String profileLanguage = 'profile.language';
  static const String profileLanguageValue = 'profile.languageValue';
  static const String profileNotifications = 'profile.notifications';
  static const String profileAiSettings = 'profile.aiSettings';
  static const String profileAssistant = 'profile.assistant';
  static const String profileAssistantValue = 'profile.assistantValue';
  static const String profileSpeakingSpeed = 'profile.speakingSpeed';
  static const String profileSpeakingSpeedValue = 'profile.speakingSpeedValue';
  static const String profileReadAloud = 'profile.readAloud';
  static const String profileAccount = 'profile.account';
  static const String profilePrivacy = 'profile.privacy';
  static const String profileSubscription = 'profile.subscription';
  static const String profileSubscriptionSubtitle =
      'profile.subscriptionSubtitle';
  static const String profileHelp = 'profile.help';
  static const String profileHelpSubtitle = 'profile.helpSubtitle';
  static const String profileTerms = 'profile.terms';
  static const String profileLogOut = 'profile.logOut';

  // smartScan (C · Smart Scan)
  static const String smartScanTitle = 'smartScan.title';
  static const String smartScanDropHint = 'smartScan.dropHint';
  static const String smartScanAddPhotos = 'smartScan.addPhotos';
  static const String smartScanAddFiles = 'smartScan.addFiles';
  static const String smartScanAddPowerpoint = 'smartScan.addPowerpoint';
  static const String smartScanAddExcel = 'smartScan.addExcel';
  static const String smartScanAddWord = 'smartScan.addWord';

  // editProfile (C · Edit profile)
  static const String editProfileTitle = 'editProfile.title';
  static const String editProfileChangePhoto = 'editProfile.changePhoto';
  static const String editProfileName = 'editProfile.name';
  static const String editProfileSampleName = 'editProfile.sampleName';
  static const String editProfileMobile = 'editProfile.mobile';
  static const String editProfileSamplePhone = 'editProfile.samplePhone';
  static const String editProfileHomeArea = 'editProfile.homeArea';
  static const String editProfileSampleArea = 'editProfile.sampleArea';
  static const String editProfileSave = 'editProfile.save';

  // accessibility (S03 · Accessibility)
  static const String accessibilityTitle = 'accessibility.title';
  static const String accessibilityTextSize = 'accessibility.textSize';
  static const String accessibilitySmallA = 'accessibility.smallA';
  static const String accessibilityLargeA = 'accessibility.largeA';
  static const String accessibilityPercent = 'accessibility.percent';
  static const String accessibilityPreview = 'accessibility.preview';
  static const String accessibilityPhoneTextSize =
      'accessibility.phoneTextSize';
  static const String accessibilityPhoneTextSizeSubtitle =
      'accessibility.phoneTextSizeSubtitle';
  static const String accessibilityHighContrast = 'accessibility.highContrast';
  static const String accessibilityHighContrastSubtitle =
      'accessibility.highContrastSubtitle';
  static const String accessibilityBoldText = 'accessibility.boldText';
  static const String accessibilityReduceMotion = 'accessibility.reduceMotion';
  static const String accessibilityReduceMotionSubtitle =
      'accessibility.reduceMotionSubtitle';
  static const String accessibilityFeedback = 'accessibility.feedback';
  static const String accessibilityReadAloud = 'accessibility.readAloud';
  static const String accessibilityReadAloudSubtitle =
      'accessibility.readAloudSubtitle';
  static const String accessibilityProcessingSound =
      'accessibility.processingSound';
  static const String accessibilityProcessingSoundSubtitle =
      'accessibility.processingSoundSubtitle';
  static const String accessibilityVibration = 'accessibility.vibration';

  // notificationSettings (Profile → Notifications)
  static const String notificationSettingsTitle = 'notificationSettings.title';
  static const String notificationSettingsBookings =
      'notificationSettings.bookings';
  static const String notificationSettingsOffers =
      'notificationSettings.offers';
  static const String notificationSettingsBookingUpdates =
      'notificationSettings.bookingUpdates';
  static const String notificationSettingsBookingUpdatesSubtitle =
      'notificationSettings.bookingUpdatesSubtitle';
  static const String notificationSettingsReminders =
      'notificationSettings.reminders';
  static const String notificationSettingsRemindersSubtitle =
      'notificationSettings.remindersSubtitle';
  static const String notificationSettingsOther = 'notificationSettings.other';
  static const String notificationSettingsNews = 'notificationSettings.news';
  static const String notificationSettingsHow = 'notificationSettings.how';
  static const String notificationSettingsSound = 'notificationSettings.sound';
  static const String notificationSettingsVibration =
      'notificationSettings.vibration';

  // appearance (S05 · Appearance)
  static const String appearanceTitle = 'appearance.title';
  static const String appearanceSystem = 'appearance.system';
  static const String appearanceSystemSubtitle = 'appearance.systemSubtitle';
  static const String appearanceLight = 'appearance.light';
  static const String appearanceDark = 'appearance.dark';
  static const String appearanceDarkSubtitle = 'appearance.darkSubtitle';

  // privacy (Profile → Privacy & permissions)
  static const String privacyTitle = 'privacy.title';
  static const String privacyPermissions = 'privacy.permissions';
  static const String privacyLocation = 'privacy.location';
  static const String privacyCamera = 'privacy.camera';
  static const String privacyMicrophone = 'privacy.microphone';
  static const String privacyNotifications = 'privacy.notifications';
  static const String privacyWhileUsing = 'privacy.whileUsing';
  static const String privacyAllowed = 'privacy.allowed';
  static const String privacyNotAllowed = 'privacy.notAllowed';
  static const String privacyDeleteAccount = 'privacy.deleteAccount';

  // deleteAccount (Privacy & permissions → Delete account)
  static const String deleteAccountAppBarTitle = 'deleteAccount.appBarTitle';
  static const String deleteAccountTitle = 'deleteAccount.title';
  static const String deleteAccountWhatHappens = 'deleteAccount.whatHappens';
  static const String deleteAccountDataDeleted = 'deleteAccount.dataDeleted';
  static const String deleteAccountNoSignIn = 'deleteAccount.noSignIn';
  static const String deleteAccountDataKept = 'deleteAccount.dataKept';
  static const String deleteAccountSubscription = 'deleteAccount.subscription';
  static const String deleteAccountOpenStore = 'deleteAccount.openStore';
  static const String deleteAccountUnderstood = 'deleteAccount.understood';
  static const String deleteAccountConfirm = 'deleteAccount.confirm';

  /// Only for screen readers.
  static const String deleteAccountDeleting = 'deleteAccount.deleting';
  static const String deleteAccountKeep = 'deleteAccount.keep';
  static const String deleteAccountDoneTitle = 'deleteAccount.doneTitle';
  static const String deleteAccountDoneMessage = 'deleteAccount.doneMessage';
  static const String deleteAccountDone = 'deleteAccount.done';

  // language (Profile → Language)
  static const String languageTitle = 'language.title';
  static const String languageArabicSubtitle = 'language.arabicSubtitle';
  static const String languageSave = 'language.save';
  static const String languageArabic = 'language.arabic';
  static const String languageEnglish = 'language.english';
  static const String languageGerman = 'language.german';
  static const String languageFrench = 'language.french';
  static const String languageItalian = 'language.italian';
  static const String languageSpanish = 'language.spanish';

  // helpSupport (Profile → Help & support)
  static const String helpSupportTitle = 'helpSupport.title';
  static const String helpSupportFaq = 'helpSupport.faq';
  static const String helpSupportContact = 'helpSupport.contact';
  static const String helpSupportContactSubtitle =
      'helpSupport.contactSubtitle';
  static const String helpSupportComplaints = 'helpSupport.complaints';
  static const String helpSupportComplaintsSubtitle =
      'helpSupport.complaintsSubtitle';
  static const String helpSupportSafety = 'helpSupport.safety';
  static const String helpSupportSafetySubtitle = 'helpSupport.safetySubtitle';
  static const String helpSupportSuggestionLabel =
      'helpSupport.suggestionLabel';
  static const String helpSupportSuggestionHint = 'helpSupport.suggestionHint';
  static const String helpSupportSend = 'helpSupport.send';

  // logOut (S11 · Log out, from Profile)
  static const String logOutTitle = 'logOut.title';
  static const String logOutMessage = 'logOut.message';
  static const String logOutConfirm = 'logOut.logOut';
  static const String logOutCancel = 'logOut.cancel';

  // servicesCard (Upload your Services Card)
  static const String servicesCardTitle = 'servicesCard.title';
  static const String servicesCardUpload = 'servicesCard.upload';
  static const String servicesCardScan = 'servicesCard.scan';
  static const String servicesCardContinue = 'servicesCard.continue';

  // aiSettings (Profile → Assistant / Speaking speed)
  static const String aiSettingsTitle = 'aiSettings.title';
  static const String aiSettingsAssistantHeading =
      'aiSettings.assistantHeading';
  static const String aiSettingsAssistantDescription =
      'aiSettings.assistantDescription';
  static const String aiSettingsAdel = 'aiSettings.adel';
  static const String aiSettingsAdelVoice = 'aiSettings.adelVoice';
  static const String aiSettingsSherif = 'aiSettings.sherif';
  static const String aiSettingsSherifVoice = 'aiSettings.sherifVoice';
  static const String aiSettingsHanan = 'aiSettings.hanan';
  static const String aiSettingsHananVoice = 'aiSettings.hananVoice';
  static const String aiSettingsMona = 'aiSettings.mona';
  static const String aiSettingsMonaVoice = 'aiSettings.monaVoice';
  static const String aiSettingsPlayVoice = 'aiSettings.playVoice';
  static const String aiSettingsSpeed = 'aiSettings.speed';
  static const String aiSettingsSlower = 'aiSettings.slower';
  static const String aiSettingsFaster = 'aiSettings.faster';
  static const String aiSettingsAnswers = 'aiSettings.answers';
  static const String aiSettingsShort = 'aiSettings.short';
  static const String aiSettingsDetailed = 'aiSettings.detailed';
  static const String aiSettingsReadAloud = 'aiSettings.readAloud';
  static const String aiSettingsReadAloudSubtitle =
      'aiSettings.readAloudSubtitle';
  static const String aiSettingsShareScreen = 'aiSettings.shareScreen';
  static const String aiSettingsShareScreenMale = 'aiSettings.shareScreenMale';
  static const String aiSettingsShareScreenFemale =
      'aiSettings.shareScreenFemale';
  static const String aiSettingsGlasses = 'aiSettings.glasses';
  static const String aiSettingsGlassesSubtitle = 'aiSettings.glassesSubtitle';
  static const String aiSettingsOff = 'aiSettings.off';

  // bookings (the Bookings tab)
  static const String bookingsTitle = 'bookings.title';
  static const String bookingsRequestPerson = 'bookings.requestPerson';
  static const String bookingsConfirmed = 'bookings.confirmed';
  static const String bookingsSampleTitle = 'bookings.sampleTitle';
  static const String bookingsSampleDetails = 'bookings.sampleDetails';

  // trip map (the driver's route and card)
  static const String tripMapPlate = 'tripMap.plate';
  static const String tripMapVehicle = 'tripMap.vehicle';
  static const String tripMapDriverName = 'tripMap.driverName';
  static const String tripMapRating = 'tripMap.rating';
  static const String tripMapYourBooking = 'tripMap.yourBooking';
  static const String tripMapTrafficTime = 'tripMap.trafficTime';
  static const String tripMapTrafficLabel = 'tripMap.trafficLabel';
  static const String tripMapRouteTotal = 'tripMap.routeTotal';

  // subscription (S12 · Subscription / Plans)
  static const String subscriptionAppBarTitle = 'subscription.appBarTitle';
  static const String subscriptionHeader = 'subscription.header';
  static const String subscriptionBillingPeriod = 'subscription.billingPeriod';
  static const String subscriptionPeriodWeekly = 'subscription.periodWeekly';
  static const String subscriptionPeriodMonthly = 'subscription.periodMonthly';
  static const String subscriptionPeriodYearly = 'subscription.periodYearly';
  static const String subscriptionMostPopular = 'subscription.mostPopular';
  static const String subscriptionPlanFree = 'subscription.planFree';
  static const String subscriptionPlanBasic = 'subscription.planBasic';
  static const String subscriptionPlanPlus = 'subscription.planPlus';
  static const String subscriptionPlanPro = 'subscription.planPro';
  static const String subscriptionTaglineFree = 'subscription.taglineFree';
  static const String subscriptionTaglineBasic = 'subscription.taglineBasic';
  static const String subscriptionTaglinePlus = 'subscription.taglinePlus';
  static const String subscriptionTaglinePro = 'subscription.taglinePro';
  static const String subscriptionPriceFree = 'subscription.priceFree';
  static const String subscriptionPriceWeekly = 'subscription.priceWeekly';
  static const String subscriptionPriceMonthly = 'subscription.priceMonthly';
  static const String subscriptionPriceYearly = 'subscription.priceYearly';
  static const String subscriptionPriceUnavailable =
      'subscription.priceUnavailable';
  static const String subscriptionPriceUnavailableSemantics =
      'subscription.priceUnavailableSemantics';
  static const String subscriptionCtaFree = 'subscription.ctaFree';
  static const String subscriptionCtaPaid = 'subscription.ctaPaid';
  static const String subscriptionCtaPaidNoPrice =
      'subscription.ctaPaidNoPrice';
  static const String subscriptionCtaWeek = 'subscription.ctaWeek';
  static const String subscriptionCtaMonth = 'subscription.ctaMonth';
  static const String subscriptionCtaYear = 'subscription.ctaYear';
  static const String subscriptionImagesPerDay = 'subscription.imagesPerDay';
  static const String subscriptionImagesPerDayMany =
      'subscription.imagesPerDayMany';
  static const String subscriptionDescriptionShort =
      'subscription.descriptionShort';
  static const String subscriptionDescriptionFull =
      'subscription.descriptionFull';
  static const String subscriptionSpeech = 'subscription.speech';
  static const String subscriptionSpeechMany = 'subscription.speechMany';
  static const String subscriptionSpeechNotIncluded =
      'subscription.speechNotIncluded';
  static const String subscriptionVoiceCommands = 'subscription.voiceCommands';
  static const String subscriptionVoiceCommandsMany =
      'subscription.voiceCommandsMany';
  static const String subscriptionReadInFull = 'subscription.readInFull';
  static const String subscriptionTrial = 'subscription.trial';
  static const String subscriptionFooter = 'subscription.footer';
  static const String toPickupEta = 'toPickup.eta';
  static const String toPickupDistance = 'toPickup.distance';
  static const String toPickupClientName = 'toPickup.clientName';
  static const String toPickupRating = 'toPickup.rating';
  static const String toPickupCancel = 'toPickup.cancel';
  static const String toPickupArrived = 'toPickup.arrived';
  static const String toPickupCallSemantics = 'toPickup.callSemantics';
  static const String toPickupMessageSemantics = 'toPickup.messageSemantics';
  static const String inTripEta = 'inTrip.eta';
  static const String inTripDistanceLeft = 'inTrip.distanceLeft';
  static const String inTripDestinationLabel = 'inTrip.destinationLabel';
  static const String inTripDestination = 'inTrip.destination';
  static const String inTripClientName = 'inTrip.clientName';
  static const String inTripStatus = 'inTrip.status';
  static const String inTripEndTrip = 'inTrip.endTrip';
  static const String endTripConfirmTitle = 'endTrip.confirmTitle';
  static const String endTripConfirmBody = 'endTrip.confirmBody';
  static const String endTripConfirmPrimary = 'endTrip.confirmPrimary';
  static const String endTripConfirmSecondary = 'endTrip.confirmSecondary';
  static const String endTripProblemTitle = 'endTrip.problemTitle';
  static const String endTripProblemBody = 'endTrip.problemBody';
  static const String endTripProblemPrimary = 'endTrip.problemPrimary';
  static const String endTripProblemSecondary = 'endTrip.problemSecondary';
  static const String endTripError = 'endTrip.error';
  static const String endTripRetry = 'endTrip.retry';

  // Account, update, sign-in errors (added with the API).
  static const String accountUnavailableTitleSuspended =
      'accountUnavailable.titleSuspended';
  static const String accountUnavailableMessageSuspended =
      'accountUnavailable.messageSuspended';
  static const String accountUnavailableTitleRole =
      'accountUnavailable.titleRole';
  static const String accountUnavailableMessageRole =
      'accountUnavailable.messageRole';
  static const String accountUnavailableReason = 'accountUnavailable.reason';
  static const String updateRequiredTitle = 'updateRequired.title';
  static const String updateRequiredMessage = 'updateRequired.message';
  static const String updateRequiredAction = 'updateRequired.action';
  static const String offlineChecking = 'offline.checking';
  static const String offlineStillOffline = 'offline.stillOffline';
  static const String roleAssistantUnavailableTitle =
      'role.assistantUnavailableTitle';
  static const String roleAssistantUnavailableMessage =
      'role.assistantUnavailableMessage';
  static const String phoneTermsNotice = 'phone.termsNotice';
  static const String phoneReadTerms = 'phone.readTerms';
  static const String phoneErrorEmpty = 'phone.errorEmpty';
  static const String phoneErrorInvalid = 'phone.errorInvalid';
  static const String termsTitle = 'terms.title';
  static const String termsVersion = 'terms.version';
  static const String termsKeyPointsTitle = 'terms.keyPointsTitle';

  /// The key points at the top of the terms, 1 to 6.
  static String termsKeyPoint(int number) => 'terms.keyPoints.$number';

  /// The title on a section's row, 1 to 22 ("1. Interpretation…").
  static String termsSection(int number) => 'terms.sections.$number';
  static const String termsConsent = 'terms.consent';
  static const String termsAgree = 'terms.agree';
  static const String termsAddressCopied = 'terms.addressCopied';
  static const String authErrorNoNetwork = 'authError.noNetwork';
  static const String authErrorTimeout = 'authError.timeout';
  static const String authErrorTermsUnavailable = 'authError.termsUnavailable';
  static const String authErrorRateLimited = 'authError.rateLimited';
  static const String authErrorRateLimitedNoWait =
      'authError.rateLimitedNoWait';
  static const String authErrorOtherRole = 'authError.otherRole';
  static const String authErrorSuspended = 'authError.suspended';
  static const String authErrorInvalidCode = 'authError.invalidCode';
  static const String authErrorValidation = 'authError.validation';
  static const String authErrorServer = 'authError.server';
  static const String authErrorNameNotSaved = 'authError.nameNotSaved';
  static const String verificationResendIn = 'verification.resendIn';
  static const String verificationResendNotYet = 'verification.resendNotYet';
  static const String verificationCodeExpired = 'verification.codeExpired';
  static const String verificationCodeSent = 'verification.codeSent';
  static const String verificationVerifying = 'verification.verifying';

  // Account, update, sign-in errors (added with the API).
  static const String verificationIncomplete = 'verification.incomplete';

  // Account, update, sign-in errors (added with the API).
  static const String authErrorTitle = 'authError.title';

  // Upgrade / downgrade screen, and the purchase messages.
  static const String checkoutSubscribe = 'checkout.subscribe';
  static const String checkoutConfirming = 'checkout.confirming';
  static const String checkoutPending = 'checkout.pending';
  static const String checkoutFailed = 'checkout.failed';
  static const String checkoutRestored = 'checkout.restored';
  static const String subscribedTitle = 'subscribed.title';
  static const String subscribedActive = 'subscribed.active';
  static const String subscribedPlanLabel = 'subscribed.planLabel';
  static const String subscribedPlanValue = 'subscribed.planValue';
  static const String subscribedWeekly = 'subscribed.weekly';
  static const String subscribedMonthly = 'subscribed.monthly';
  static const String subscribedYearly = 'subscribed.yearly';
  static const String subscribedAmount = 'subscribed.amount';
  static const String subscribedManage = 'subscribed.manage';
  static const String subscribedNextRenewal = 'subscribed.nextRenewal';
  static const String subscribedStart = 'subscribed.start';
  static const String subscribedEndsOn = 'subscribed.endsOn';
  static const String subscribedChangesLater = 'subscribed.changesLater';
  static const String subscribedCancel = 'subscribed.cancel';
  static const String subscribedSeePlans = 'subscribed.seePlans';
  static const String cancelSubscriptionTitle = 'cancelSubscription.title';
  static const String cancelSubscriptionMessage = 'cancelSubscription.message';
  static const String cancelSubscriptionConfirm = 'cancelSubscription.confirm';
  static const String cancelSubscriptionKeep = 'cancelSubscription.keep';

  // demoStore: the debug-only stand-in for Google Play's sheet
  static const String demoStoreName = 'demoStore.name';
  static const String demoStorePlanTitle = 'demoStore.planTitle';
  static const String demoStoreApp = 'demoStore.app';
  static const String demoStoreStarts = 'demoStore.starts';
  static const String demoStoreTax = 'demoStore.tax';
  static const String demoStoreCancelAnytime = 'demoStore.cancelAnytime';
  static const String demoStoreCard = 'demoStore.card';
  static const String demoStoreCharge = 'demoStore.charge';
  static const String demoStoreEveryWeek = 'demoStore.everyWeek';
  static const String demoStoreEveryMonth = 'demoStore.everyMonth';
  static const String demoStoreEveryYear = 'demoStore.everyYear';
  static const String demoStoreLearnToCancel = 'demoStore.learnToCancel';
  static const String demoStoreNumberHint = 'demoStore.numberHint';
  static const String demoStoreNameHint = 'demoStore.nameHint';
  static const String demoStoreCvvHint = 'demoStore.cvvHint';
  static const String unitsImageOne = 'units.image.one';
  static const String unitsImageTwo = 'units.image.two';
  static const String unitsImageFew = 'units.image.few';
  static const String unitsImageMany = 'units.image.many';
  static const String unitsMinuteOne = 'units.minute.one';
  static const String unitsMinuteTwo = 'units.minute.two';
  static const String unitsMinuteFew = 'units.minute.few';
  static const String unitsMinuteMany = 'units.minute.many';
  static const String unitsCommandOne = 'units.command.one';
  static const String unitsCommandTwo = 'units.command.two';
  static const String unitsCommandFew = 'units.command.few';
  static const String unitsCommandMany = 'units.command.many';
  static const String unitsDayOne = 'units.day.one';
  static const String unitsDayTwo = 'units.day.two';
  static const String unitsDayFew = 'units.day.few';
  static const String unitsDayMany = 'units.day.many';
  static const String limitTitle = 'limit.title';
  static const String limitRenews = 'limit.renews';
  static const String limitImagesToday = 'limit.imagesToday';
  static const String limitImagesMonth = 'limit.imagesMonth';
  static const String limitSpeechMonth = 'limit.speechMonth';
  static const String limitCommandsToday = 'limit.commandsToday';
  static const String limitRenewsTomorrow = 'limit.renewsTomorrow';
  static const String limitRenewsOn = 'limit.renewsOn';
  static const String trialLeft = 'trial.left';
  static const String liveAssistEnd = 'liveAssist.end';
  static const String liveAssistPause = 'liveAssist.pause';
  static const String liveAssistResume = 'liveAssist.resume';
  static const String liveAssistAsk = 'liveAssist.ask';
  static const String liveAssistAskUnavailable = 'liveAssist.askUnavailable';
  static const String liveAssistFlashlight = 'liveAssist.flashlight';
  static const String liveAssistOn = 'liveAssist.on';
  static const String liveAssistOff = 'liveAssist.off';
  static const String liveAssistPausedState = 'liveAssist.pausedState';
  static const String liveAssistStarted = 'liveAssist.started';
  static const String liveAssistPaused = 'liveAssist.paused';
  static const String liveAssistResumed = 'liveAssist.resumed';
  static const String liveAssistEnded = 'liveAssist.ended';
  static const String cameraDenied = 'camera.denied';
  static const String cameraUnavailable = 'camera.unavailable';
  static const String cameraAccessAllowTitle = 'cameraAccess.allowTitle';
  static const String cameraAccessAllowMessage = 'cameraAccess.allowMessage';
  static const String cameraAccessAllow = 'cameraAccess.allow';
  static const String cameraAccessNotNow = 'cameraAccess.notNow';
  static const String cameraAccessUploadPhoto = 'cameraAccess.uploadPhoto';
  static const String cameraAccessOffTitle = 'cameraAccess.offTitle';
  static const String cameraAccessOffMessage = 'cameraAccess.offMessage';
  static const String cameraAccessOpenSettings = 'cameraAccess.openSettings';
}
