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

}
