import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'bs_words_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of BsWords
/// returned by `BsWords.of(context)`.
///
/// Applications need to include `BsWords.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/bs_words.dart';
///
/// return MaterialApp(
///   localizationsDelegates: BsWords.localizationsDelegates,
///   supportedLocales: BsWords.supportedLocales,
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
/// be consistent with the languages listed in the BsWords.supportedLocales
/// property.
abstract class BsWords {
  BsWords(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static BsWords of(BuildContext context) {
    return Localizations.of<BsWords>(context, BsWords)!;
  }

  static const LocalizationsDelegate<BsWords> delegate = _BsWordsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en')];

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'That page doesn\'t exist'**
  String get routerThatPageDoesntExist;

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'The link may be old or incomplete.'**
  String get routerTheLinkMayBeOld;

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get routerGoToHome;

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get routerHome;

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get routerExplore;

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get routerTickets;

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get routerConnect;

  /// Shown in core/router.dart.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get routerProfile;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Someone may be in danger'**
  String get reportSomeoneMayBeInDanger;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Harassment or hate'**
  String get reportHarassmentOrHate;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Scam or fake event'**
  String get reportScamOrFakeEvent;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Spam'**
  String get reportSpam;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Nudity or sexual content'**
  String get reportNudityOrSexualContent;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get reportSomethingElse;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Thanks. Our moderators will take a look.'**
  String get reportThanksOurModeratorsWillTake;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'They won\'t know it was you.'**
  String get reportTheyWontKnowItWas;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Anything that helps us (optional)'**
  String get reportAnythingThatHelpsUsOptional;

  /// Shown in core/widgets/report_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Send report'**
  String get reportSendReport;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get onboardingDateOfBirth;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add your date of birth'**
  String get onboardingAddYourDateOfBirth;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR is for people aged 18 and over.'**
  String get onboardingBigshorIsForPeopleAged;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'That username is taken'**
  String get onboardingThatUsernameIsTaken;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get onboardingSignOut;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile'**
  String get onboardingSetUpYourProfile;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Four things, about a minute. You can change your name and city later.'**
  String get onboardingFourThingsAboutAMinute;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get onboardingFullName;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get onboardingEnterYourName;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get onboardingUsername;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get onboardingAvailable;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Letters, numbers, dots and underscores'**
  String get onboardingLettersNumbersDotsAndUnderscores;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Username ideas'**
  String get onboardingUsernameIdeas;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get onboardingCity;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Home shows events here first'**
  String get onboardingHomeShowsEventsHereFirst;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Only you can see your birthday. We ask because BIGSHOR is for adults.'**
  String get onboardingOnlyYouCanSeeYour;

  /// Shown in features/auth/onboarding_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get onboardingContinue;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter your username'**
  String get signInEnterYourUsername;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get signInEnterYourPassword;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address'**
  String get signInEnterAValidEmailAddress;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Please confirm you are 18 or older and accept the terms'**
  String get signInPleaseConfirmYouAre18;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter a 10-digit Indian mobile number'**
  String get signInEnterA10DigitIndian;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter the whole code'**
  String get signInEnterTheWholeCode;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Life, Connected.'**
  String get signInLifeConnected;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get signInUsername;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get signInPhone;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get signInEmail;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get signInPassword;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get signInShowPassword;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get signInHidePassword;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signInSignIn;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get signInEmailAddress;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get signInMobileNumber;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Did you mean {fixed}?'**
  String signInDidYouMean(Object fixed);

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'I am 18 or older and accept the Terms, Privacy Policy and Community Guidelines'**
  String get signInIAm18OrOlder;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get signInSendCode;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter the code sent to {sentTo}'**
  String signInEnterTheCodeSentTo(Object? sentTo);

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get signInCode;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get signInContinue;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Send a new code in {resendIn} s'**
  String signInSendANewCodeIn(Object resendIn);

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get signInSendANewCode;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Use a different email'**
  String get signInUseADifferentEmail;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Use a different number'**
  String get signInUseADifferentNumber;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Need help signing in?'**
  String get signInNeedHelpSigningIn;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get signInTerms;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get signInPrivacy;

  /// Shown in features/auth/sign_in_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Guidelines'**
  String get signInGuidelines;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Latest message'**
  String get chatLatestMessage;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Sent {date}'**
  String chatSent(Object date);

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy text'**
  String get chatCopyText;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete for everyone'**
  String get chatDeleteForEveryone;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Report message'**
  String get chatReportMessage;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Message copied.'**
  String get chatMessageCopied;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Report this message'**
  String get chatReportThisMessage;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Say hello'**
  String get chatSayHello;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Tap a line to start with, then make it yours.'**
  String get chatTapALineToStart;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Attendee'**
  String get chatAttendee;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'This chat is closed.'**
  String get chatThisChatIsClosed;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Hide quick replies'**
  String get chatHideQuickReplies;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Quick replies'**
  String get chatQuickReplies;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get chatMessage;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get chatSend;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Message deleted'**
  String get chatMessageDeleted;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Take care. Never share codes, PINs or card details, and don\'t pay people you haven\'t met.'**
  String get chatTakeCareNeverShareCodes;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Search this chat'**
  String get chatSearchThisChat;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get chatClear;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Looks through the last 100 messages.'**
  String get chatLooksThroughTheLast100;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'No messages match that'**
  String get chatNoMessagesMatchThat;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'You · '**
  String get chatYou;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connectConnect;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'People you\'ve met at events.'**
  String get connectPeopleYouveMetAtEvents;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'My code'**
  String get connectMyCode;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Meet people at events'**
  String get connectMeetPeopleAtEvents;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Open an event you\'re going to and tap People, or scan the code on someone\'s phone.'**
  String get connectOpenAnEventYoureGoing;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get connectScanACode;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Requests'**
  String get connectRequests;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get connectChats;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Unread · {unread}'**
  String connectUnread(Object unread);

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get connectConnections;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No connections yet. Accepted requests show up here.'**
  String get connectNoConnectionsYetAcceptedRequests;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Name, headline or your note'**
  String get connectNameHeadlineOrYourNote;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Newest'**
  String get connectNewest;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody matches that'**
  String get connectNobodyMatchesThat;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get connectSent;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get connectPending;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Withdraw request'**
  String get connectWithdrawRequest;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Request withdrawn.'**
  String get connectRequestWithdrawn;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get connectSomeone;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get connectDecline;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get connectAccept;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'this person'**
  String get connectThisPerson;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Block {value}?'**
  String connectBlock(Object? value);

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'They won\'t be able to see you at events or message you. They aren\'t told. You can unblock them in Settings.'**
  String get connectTheyWontBeAbleTo;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get connectBlock2;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get connectCancel;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Blocked.'**
  String get connectBlocked;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get connectChat;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'this connection'**
  String get connectThisConnection;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {value}?'**
  String connectRemove(Object? value);

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You won\'t be able to message each other unless you connect again. They aren\'t told.'**
  String get connectYouWontBeAbleTo;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get connectRemove2;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Connection removed.'**
  String get connectConnectionRemoved;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Note: {note}'**
  String connectNote(Object? note);

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get connectMessage;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get connectMore;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove connection'**
  String get connectRemoveConnection;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event page'**
  String get connectEventPage;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String connectReport(Object name);

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'View profile'**
  String get connectViewProfile;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get connectReport2;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Search this chat'**
  String get connectSearchThisChat;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'My code'**
  String get myCodeMyCode;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile first'**
  String get myCodeSetUpYourProfileFirst;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'QR code for your profile'**
  String get myCodeQrCodeForYourProfile;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ask them to open My code, tap Scan a code and point their phone here.'**
  String get myCodeAskThemToOpenMy;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Scan a code'**
  String get myCodeScanACode;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{fullName} on BIGSHOR\n{link}'**
  String myCodeOnBigshor(Object? fullName, Object link);

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share my profile'**
  String get myCodeShareMyProfile;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get myCodeLinkCopied;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get myCodeCopyLink;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'That isn\'t a BIGSHOR code. Ask them to open Profile, then My code.'**
  String get myCodeThatIsntABigshorCode;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get myCodeTorch;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR needs the camera to read codes. Allow it in your phone\'s settings, then come back.'**
  String get myCodeBigshorNeedsTheCameraTo;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'The camera couldn\'t start. Close other apps that use it and try again.'**
  String get myCodeTheCameraCouldntStartClose;

  /// Shown in features/connect/my_code_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Point your phone at someone\'s My code screen.'**
  String get myCodePointYourPhoneAtSomeones;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'them'**
  String get personThem;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Request sent.'**
  String get personRequestSent;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get personConnect;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get personMessage;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re connected.'**
  String get personYoureConnected;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get personAccept;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get personPending;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Connect with {name}'**
  String personConnectWith(Object name);

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a note, such as where you met (optional)'**
  String get personAddANoteSuchAs;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'We met at the event.'**
  String get personWeMetAtTheEvent;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'I liked your question.'**
  String get personILikedYourQuestion;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'I\'d love to hear more about your work.'**
  String get personIdLoveToHearMore;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Send request'**
  String get personSendRequest;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get personMore;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{fullName} on BIGSHOR\n{profile}'**
  String personOnBigshor(Object? fullName, Object profile);

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Username copied.'**
  String get personUsernameCopied;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report {fullName}'**
  String personReport(Object? fullName);

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share profile'**
  String get personShareProfile;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy username'**
  String get personCopyUsername;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Meeting safely'**
  String get personMeetingSafely;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get personReport2;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get personBlock;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'This profile isn\'t available'**
  String get personThisProfileIsntAvailable;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'It may be private or no longer exist.'**
  String get personItMayBePrivateOr;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get personVerified;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a private note'**
  String get personAddAPrivateNote;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get personYourNote;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone. They never see it.'**
  String get personOnlyOnThisPhoneThey;

  /// Shown in features/connect/person_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Met at the mixer, building a payments app'**
  String get personMetAtTheMixerBuilding;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Concerts'**
  String get categoriesConcerts;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Comedy'**
  String get categoriesComedy;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get categoriesBusiness;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Workshops'**
  String get categoriesWorkshops;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Meetups'**
  String get categoriesMeetups;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Sports'**
  String get categoriesSports;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Outdoors'**
  String get categoriesOutdoors;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Exhibitions'**
  String get categoriesExhibitions;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Technology'**
  String get categoriesTechnology;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get categoriesFood;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Theatre'**
  String get categoriesTheatre;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Wellness'**
  String get categoriesWellness;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Festivals'**
  String get categoriesFestivals;

  /// Shown in features/events/categories.dart.
  ///
  /// In en, this message translates to:
  /// **'Books'**
  String get categoriesBooks;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Close checkout'**
  String get checkoutCloseCheckout;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Payment cancelled. Your tickets are still held, so you can try again.'**
  String get checkoutPaymentCancelledYourTicketsAre;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'The connection dropped. If money left your account, your tickets will appear by themselves. If not, try again.'**
  String get checkoutTheConnectionDroppedIfMoney;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Payment didn\'t go through. Your tickets are still held, so you can try again.'**
  String get checkoutPaymentDidntGoThroughYour;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'your wallet app'**
  String get checkoutYourWalletApp;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Finish paying in {value}. Your tickets appear here once it goes through.'**
  String checkoutFinishPayingInYourTickets(Object value);

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open the payment page. Please try again.'**
  String get checkoutCouldntOpenThePaymentPage;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re going! Your tickets will appear in a moment.'**
  String get checkoutYoureGoingYourTicketsWill;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutCheckout;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Review and pay'**
  String get checkoutReviewAndPay;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Promo code (optional)'**
  String get checkoutPromoCodeOptional;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'No payment needed.'**
  String get checkoutNoPaymentNeeded;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Fees and GST are added on the next step, before you pay.'**
  String get checkoutFeesAndGstAreAdded;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Get free tickets'**
  String get checkoutGetFreeTickets;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Reserve · {amount}'**
  String checkoutReserve(Object amount);

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get checkoutTickets;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get checkoutDiscount;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking fee'**
  String get checkoutBookingFee;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'GST on fee'**
  String get checkoutGstOnFee;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get checkoutTotal;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Reserve again'**
  String get checkoutReserveAgain;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String checkoutPay(Object amount);

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Secure payment by Razorpay. UPI, cards and netbanking.'**
  String get checkoutSecurePaymentByRazorpayUpi;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Hold expired. Reserve again to pay.'**
  String get checkoutHoldExpiredReserveAgainTo;

  /// Shown in features/events/checkout_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets held for {mm}:{ss}'**
  String checkoutTicketsHeldFor(Object mm, Object ss);

  /// Shown in features/events/community_repository.dart.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get communityRepositoryOther;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'This event was cancelled. {value}Everyone who booked gets a full refund automatically.'**
  String eventAboutTabThisEventWasCancelledEveryone(Object value);

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Online event'**
  String get eventAboutTabOnlineEvent;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Lasts {durationLabel}'**
  String eventAboutTabLasts(Object durationLabel);

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Times are shown in your phone\'s time zone.'**
  String get eventAboutTabTimesAreShownInYour;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get eventAboutTabAddToCalendar;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Directions'**
  String get eventAboutTabDirections;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy address'**
  String get eventAboutTabCopyAddress;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Address copied.'**
  String get eventAboutTabAddressCopied;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Agenda'**
  String get eventAboutTabAgenda;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Speakers'**
  String get eventAboutTabSpeakers;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get eventAboutTabRefunds;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'the full ticket price'**
  String get eventAboutTabTheFullTicketPrice;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel by {date} to get {value} back.'**
  String eventAboutTabCancelByToGetBack(Object date, Object value);

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'You may also like'**
  String get eventAboutTabYouMayAlsoLike;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'The link opens 30 minutes before the start, at {time}.'**
  String eventAboutTabTheLinkOpens30Minutes(Object time);

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re going. Join from here when it starts.'**
  String get eventAboutTabYoureGoingJoinFromHere;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get eventAboutTabJoin;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove from my plan'**
  String get eventAboutTabRemoveFromMyPlan;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Add to my plan'**
  String get eventAboutTabAddToMyPlan;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Reviews'**
  String get eventAboutTabReviews;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'You were there. How was it?'**
  String get eventAboutTabYouWereThereHowWas;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet.'**
  String get eventAboutTabNoReviewsYet;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Lowest first'**
  String get eventAboutTabLowestFirst;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Newest first'**
  String get eventAboutTabNewestFirst;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Write a review'**
  String get eventAboutTabWriteAReview;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Edit your review'**
  String get eventAboutTabEditYourReview;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Attendee'**
  String get eventAboutTabAttendee;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Report review'**
  String get eventAboutTabReportReview;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Report this review'**
  String get eventAboutTabReportThisReview;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'{rating} out of 5 stars'**
  String eventAboutTabOutOf5Stars(Object rating);

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Thanks for the review.'**
  String get eventAboutTabThanksForTheReview;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'How was it?'**
  String get eventAboutTabHowWasIt;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'{i, plural, one{{i} star} other{{i} stars}}'**
  String eventAboutTabStars(int i);

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'What should others know? (optional)'**
  String get eventAboutTabWhatShouldOthersKnowOptional;

  /// Shown in features/events/event_about_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Post review'**
  String get eventAboutTabPostReview;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get eventCardOnline;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'{title}, {date}, {priceLabel}'**
  String eventCardText(Object title, Object date, Object priceLabel);

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get eventCardSeeAll;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'See all, {title}'**
  String eventCardSeeAll2(Object title);

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get eventCardCancelled;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get eventCardEnded;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get eventCardSoldOut;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking closed'**
  String get eventCardBookingClosed;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'On sale soon'**
  String get eventCardOnSaleSoon;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get eventCardFree;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'From free'**
  String get eventCardFromFree;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'From {amount}'**
  String eventCardFrom(Object amount);

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get eventCardHappeningNow;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Only {count, plural, one{{countText} ticket} other{{countText} tickets}} left'**
  String eventCardOnlyTicketsLeft(int count, String countText);

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get eventCardNew;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get eventCardRemoveFromSaved;

  /// Shown in features/events/event_card.dart.
  ///
  /// In en, this message translates to:
  /// **'Save event'**
  String get eventCardSaveEvent;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'The organizer turned off the attendee list'**
  String get eventCommunityTabsTheOrganizerTurnedOffThe;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Name or what they do · {count, plural, one{{countText} person} other{{countText} people}}'**
  String eventCommunityTabsNameOrWhatTheyDo(int count, String countText);

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody matches that'**
  String get eventCommunityTabsNobodyMatchesThat;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody else is visible yet'**
  String get eventCommunityTabsNobodyElseIsVisibleYet;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'People who choose to be seen show up here.'**
  String get eventCommunityTabsPeopleWhoChooseToBe;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Book a ticket to meet other attendees'**
  String get eventCommunityTabsBookATicketToMeet;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Once you have a ticket, you can see people who chose to be visible, and choose whether to show yourself.'**
  String get eventCommunityTabsOnceYouHaveATicket;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Show me in the attendee list'**
  String get eventCommunityTabsShowMeInTheAttendee;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Others see your name, photo and headline. Change this any time.'**
  String get eventCommunityTabsOthersSeeYourNamePhoto;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get eventCommunityTabsNoPostsYet;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Say hello, or ask who else is coming.'**
  String get eventCommunityTabsSayHelloOrAskWho;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket holders can post updates here.'**
  String get eventCommunityTabsTicketHoldersCanPostUpdates;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete this post?'**
  String get eventCommunityTabsDeleteThisPost;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'It disappears for everyone.'**
  String get eventCommunityTabsItDisappearsForEveryone;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get eventCommunityTabsDelete;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get eventCommunityTabsKeepIt;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Attendee'**
  String get eventCommunityTabsAttendee;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get eventCommunityTabsMore;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Report this post'**
  String get eventCommunityTabsReportThisPost;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get eventCommunityTabsReport;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Share something with everyone going'**
  String get eventCommunityTabsShareSomethingWithEveryoneGoing;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Post'**
  String get eventCommunityTabsPost;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Book a ticket to join the event chat'**
  String get eventCommunityTabsBookATicketToJoin;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get eventExtrasHappeningNow;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Starts {soon}'**
  String eventExtrasStarts(Object soon);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} ticket} other{{countText} tickets}} left'**
  String eventExtrasTicketsLeft(int count, String countText);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get eventExtrasNew;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Picked by BIGSHOR'**
  String get eventExtrasPickedByBigshor;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Enlarge the cover photo'**
  String get eventExtrasEnlargeTheCoverPhoto;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Cover photo of {title}'**
  String eventExtrasCoverPhotoOf(Object title);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'This photo couldn\'t be loaded.'**
  String get eventExtrasThisPhotoCouldntBeLoaded;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Meeting Asha at the metro at 6'**
  String get eventExtrasMeetingAshaAtTheMetro;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get eventExtrasYourNote;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Everything'**
  String get eventExtrasEverything;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'My plan · {count}'**
  String eventExtrasMyPlan(Object count);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{value} stars: {count, plural, one{{countText} review} other{{countText} reviews}}'**
  String eventExtrasStarsReviews(Object value, int count, String countText);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get eventExtrasLanguage;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get eventExtrasAge;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{minAge} and over'**
  String eventExtrasAndOver(Object? minAge);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Doors'**
  String get eventExtrasDoors;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{doorsOpenMinutes} min before the start'**
  String eventExtrasMinBeforeTheStart(Object? doorsOpenMinutes);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Bring'**
  String get eventExtrasBring;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Wear'**
  String get eventExtrasWear;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Food and drink'**
  String get eventExtrasFoodAndDrink;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get eventExtrasParking;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get eventExtrasGettingThere;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Accessibility'**
  String get eventExtrasAccessibility;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'House rules'**
  String get eventExtrasHouseRules;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get eventExtrasGoodToKnow;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get eventExtrasCommonQuestions;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Hosted by'**
  String get eventExtrasHostedBy;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{organizerRating} out of 5'**
  String eventExtrasOutOf5(Object? organizerRating);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} follower} other{{countText} followers}}'**
  String eventExtrasFollowers(int count, String countText);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'No other events right now'**
  String get eventExtrasNoOtherEventsRightNow;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} more event} other{{countText} more events}} coming up'**
  String eventExtrasMoreEventsComingUp(int count, String countText);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'You don\'t follow {name} any more.'**
  String eventExtrasYouDontFollowAnyMore(Object name);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'You hear about new events from {name}.'**
  String eventExtrasYouHearAboutNewEvents(Object name);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get eventExtrasFollowing;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get eventExtrasFollow;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Questions'**
  String get eventExtrasQuestions;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody has asked anything yet.'**
  String get eventExtrasNobodyHasAskedAnythingYet;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Asked by {askedBy} · waiting for an answer'**
  String eventExtrasAskedByWaitingForAn(Object? askedBy);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Answer: {answer}'**
  String eventExtrasAnswer(Object? answer);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'{value} want to know this too'**
  String eventExtrasWantToKnowThisToo(Object? value);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Ask the organizer'**
  String get eventExtrasAskTheOrganizer;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Question sent. You\'re told when it is answered.'**
  String get eventExtrasQuestionSentYoureToldWhen;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Everyone looking at this event can see your question and your first name.'**
  String get eventExtrasEveryoneLookingAtThisEvent;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Is there step-free entry?'**
  String get eventExtrasIsThereStepFreeEntry;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Send question'**
  String get eventExtrasSendQuestion;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get eventExtrasBeforeYouGo;

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Handy to bring: {name}.'**
  String eventExtrasHandyToBring(Object name);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'First time? {firstTime}'**
  String eventExtrasFirstTime(Object firstTime);

  /// Shown in features/events/event_extras.dart.
  ///
  /// In en, this message translates to:
  /// **'Safety tips'**
  String get eventExtrasSafetyTips;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Any date'**
  String get eventFilterAnyDate;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get eventFilterToday;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get eventFilterTomorrow;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get eventFilterThisWeekend;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Next 7 days'**
  String get eventFilterNext7Days;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get eventFilterThisMonth;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get eventFilterChooseDates;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Morning'**
  String get eventFilterMorning;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Afternoon'**
  String get eventFilterAfternoon;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Evening'**
  String get eventFilterEvening;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Soonest first'**
  String get eventFilterSoonestFirst;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Lowest price'**
  String get eventFilterLowestPrice;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Highest price'**
  String get eventFilterHighestPrice;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Newly added'**
  String get eventFilterNewlyAdded;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get eventFilterThisWeek;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get eventFilterLater;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find this event'**
  String get eventWeCouldntFindThisEvent;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'It may have been removed, or the link is wrong.'**
  String get eventItMayHaveBeenRemoved;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Find events'**
  String get eventFindEvents;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get eventLinkCopied;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report this event'**
  String get eventReportThisEvent;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get eventShare;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get eventMore;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy link'**
  String get eventCopyLink;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get eventAddToCalendar;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Private note'**
  String get eventPrivateNote;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report event'**
  String get eventReportEvent;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Online event'**
  String get eventOnlineEvent;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'by {organizerName}'**
  String eventBy(Object? organizerName);

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get eventAbout;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get eventTickets;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get eventPeople;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get eventFeed;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get eventChat;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re going'**
  String get eventYoureGoing;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your tickets are in the wallet'**
  String get eventYourTicketsAreInThe;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Only {count, plural, one{{countText} ticket} other{{countText} tickets}} left'**
  String eventOnlyTicketsLeft(int count, String countText);

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get eventCancelled;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Everyone who booked gets a full refund'**
  String get eventEveryoneWhoBookedGetsA;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'This event has ended'**
  String get eventThisEventHasEnded;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sold out'**
  String get eventSoldOut;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Save it in case tickets come back'**
  String get eventSaveItInCaseTickets;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking closed'**
  String get eventBookingClosed;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket sales have ended'**
  String get eventTicketSalesHaveEnded;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'On sale soon'**
  String get eventOnSaleSoon;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'From {date}'**
  String eventFrom(Object date);

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'My tickets'**
  String get eventMyTickets;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Book'**
  String get eventBook;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{amount} to {amount2}'**
  String eventTo(Object amount, Object amount2);

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking closes {date}'**
  String eventBookingCloses(Object date);

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Plus a booking fee'**
  String get eventPlusABookingFee;

  /// Shown in features/events/event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No booking fee'**
  String get eventNoBookingFee;

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'{price} · Sold out'**
  String eventTicketsTabSoldOut(Object price);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'{price} · On sale {date}'**
  String eventTicketsTabOnSale(Object price, Object date);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'{price} · Sales closed'**
  String eventTicketsTabSalesClosed(Object price);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Only {remaining} left'**
  String eventTicketsTabOnlyLeft(Object remaining);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String eventTicketsTabUntil(Object date);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get eventTicketsTabNoTicketsYet;

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'The organizer hasn\'t added tickets.'**
  String get eventTicketsTabTheOrganizerHasntAddedTickets;

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'{maxPerOrder} is the most for one order'**
  String eventTicketsTabIsTheMostForOne(Object maxPerOrder);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove one {name}'**
  String eventTicketsTabRemoveOne(Object name);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Add one {name}'**
  String eventTicketsTabAddOne(Object name);

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose tickets'**
  String get eventTicketsTabChooseTickets;

  /// Shown in features/events/event_tickets_tab.dart.
  ///
  /// In en, this message translates to:
  /// **'Continue · {amount}'**
  String eventTicketsTabContinue(Object amount);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get exploreExplore;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show big cards'**
  String get exploreShowBigCards;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show a compact list'**
  String get exploreShowACompactList;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Comedy, startups, trekking…'**
  String get exploreComedyStartupsTrekking;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get exploreClearSearch;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Recent searches'**
  String get exploreRecentSearches;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get exploreClear;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {q}'**
  String exploreRemove(Object q);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Try'**
  String get exploreTry;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove this saved search'**
  String get exploreRemoveThisSavedSearch;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} event} other{{countText} events}}'**
  String exploreEvents(int count, String countText);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Save this search'**
  String get exploreSaveThisSearch;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Search saved on this phone.'**
  String get exploreSearchSavedOnThisPhone;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No matching events'**
  String get exploreNoMatchingEvents;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You have {count, plural, one{{countText} filter} other{{countText} filters}} on. Remove one, or try a different word.'**
  String exploreYouHaveFiltersOnRemove(int count, String countText);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Try a different word.'**
  String get exploreTryADifferentWord;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show all events'**
  String get exploreShowAllEvents;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events yet'**
  String get exploreNoUpcomingEventsYet;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New events are added every week.'**
  String get exploreNewEventsAreAddedEvery;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Live music'**
  String get exploreLiveMusic;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Stand-up'**
  String get exploreStandUp;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Pottery'**
  String get explorePottery;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Startups'**
  String get exploreStartups;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Football'**
  String get exploreFootball;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Trek'**
  String get exploreTrek;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get exploreFood;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Open mic'**
  String get exploreOpenMic;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New to {name}?'**
  String exploreNewTo(Object name);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Bring'**
  String get exploreBring;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'First time?'**
  String get exploreFirstTime;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String exploreUpTo(Object amount);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get exploreInPerson;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets left'**
  String get exploreTicketsLeft;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get exploreFilters;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Filters · {number}'**
  String exploreFilters2(Object number);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Filters, {number} on'**
  String exploreFiltersOn(Object number);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get exploreSort;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {label}'**
  String exploreRemove2(Object label);

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get exploreFree;

  /// Shown in features/events/explore_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get exploreOnline;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Free only'**
  String get filterFreeOnly;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Any price'**
  String get filterAnyPrice;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount}'**
  String filterUpTo(Object amount);

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose dates'**
  String get filterChooseDates;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get filterDone;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get filterFilters;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get filterClearAll;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'When'**
  String get filterWhen;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Time of day'**
  String get filterTimeOfDay;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get filterPrice;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Where'**
  String get filterWhere;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get filterInPerson;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get filterOnline;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get filterCategory;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Only events with tickets left'**
  String get filterOnlyEventsWithTicketsLeft;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Show events · {count, plural, one{{countText} filter} other{{countText} filters}}'**
  String filterShowEventsFilters(int count, String countText);

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Show all events'**
  String get filterShowAllEvents;

  /// Shown in features/events/filter_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'{short} to {short2}'**
  String filterTo(Object short, Object short2);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No upcoming events yet'**
  String get homeNoUpcomingEventsYet;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New events are added every week. Pull down to check again.'**
  String get homeNewEventsAreAddedEvery;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing in {city} yet'**
  String homeNothingInYet(Object? city);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'There is 1 event in another city.'**
  String get homeThereIs1EventIn;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'There are {count} events in other cities.'**
  String homeThereAreEventsInOther(Object count);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show all cities'**
  String get homeShowAllCities;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'On now'**
  String get homeOnNow;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Recently viewed'**
  String get homeRecentlyViewed;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'This weekend'**
  String get homeThisWeekend;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Free to join'**
  String get homeFreeToJoin;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'From your sofa'**
  String get homeFromYourSofa;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Just added'**
  String get homeJustAdded;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get homeComingUp;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Happening near you'**
  String get homeHappeningNearYou;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'See all {count} events'**
  String homeSeeAllEvents(Object count);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR News'**
  String get homeBigshorNews;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get homeHappeningNow;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Starts {when} · {date}'**
  String homeStarts(Object when, Object date);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get homeToday;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get homeTomorrow;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get homeFree;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get homeOnline;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Going out in {name}'**
  String homeGoingOutIn(Object name);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Good morning'**
  String get homeGoodMorning;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Good afternoon'**
  String get homeGoodAfternoon;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Good evening'**
  String get homeGoodEvening;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved events'**
  String get homeSavedEvents;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get homeNotifications;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Notifications, {unread} unread'**
  String homeNotificationsUnread(Object unread);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{greeting}, {name}'**
  String homeText(Object greeting, Object name);

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Search events'**
  String get homeSearchEvents;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Comedy, gigs, meetups…'**
  String get homeComedyGigsMeetups;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose a city'**
  String get homeChooseACity;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'All cities'**
  String get homeAllCities;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'from {amount}'**
  String homeFrom(Object amount);

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Soonest'**
  String get savedSoonest;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cheapest'**
  String get savedCheapest;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Events I want to go to:'**
  String get savedEventsIWantToGo;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved events'**
  String get savedSavedEvents;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share this list'**
  String get savedShareThisList;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedNothingSavedYet;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tap the heart on an event to keep it here.'**
  String get savedTapTheHeartOnAn;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Find events'**
  String get savedFindEvents;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Already happened'**
  String get savedAlreadyHappened;

  /// Shown in features/events/saved_searches.dart.
  ///
  /// In en, this message translates to:
  /// **'free'**
  String get savedSearchesFree;

  /// Shown in features/events/saved_searches.dart.
  ///
  /// In en, this message translates to:
  /// **'up to ₹{value}'**
  String savedSearchesUpTo(Object value);

  /// Shown in features/events/saved_searches.dart.
  ///
  /// In en, this message translates to:
  /// **'online'**
  String get savedSearchesOnline;

  /// Shown in features/events/saved_searches.dart.
  ///
  /// In en, this message translates to:
  /// **'in person'**
  String get savedSearchesInPerson;

  /// Shown in features/events/saved_searches.dart.
  ///
  /// In en, this message translates to:
  /// **'with tickets left'**
  String get savedSearchesWithTicketsLeft;

  /// Shown in features/events/saved_searches.dart.
  ///
  /// In en, this message translates to:
  /// **'All events'**
  String get savedSearchesAllEvents;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get helpHelp;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Refund, QR code, password…'**
  String get helpRefundQrCodePassword;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get helpClear;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'No answer found'**
  String get helpNoAnswerFound;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Try one simpler word, such as \"refund\" or \"ticket\".'**
  String get helpTryOneSimplerWordSuch;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Topics'**
  String get helpTopics;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{count} answers'**
  String helpAnswers(Object count);

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Asked most often'**
  String get helpAskedMostOften;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Staying safe'**
  String get helpStayingSafe;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Safety tips and helplines'**
  String get helpSafetyTipsAndHelplines;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Community guidelines'**
  String get helpCommunityGuidelines;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Your information'**
  String get helpYourInformation;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Words we use'**
  String get helpWordsWeUse;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'That answer has moved'**
  String get helpThatAnswerHasMoved;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'All help'**
  String get helpAllHelp;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Did this help?'**
  String get helpDidThisHelp;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get helpYes;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get helpNo;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Sorry. One of the answers below may be closer.'**
  String get helpSorryOneOfTheAnswers;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Related'**
  String get helpRelated;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR works because people feel fine about meeting each other. These rules apply everywhere: profiles, chats, feeds, reviews and at events.'**
  String get helpBigshorWorksBecausePeopleFeel;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{value}. {title}'**
  String helpText(Object value, Object title);

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Break a rule and we may remove what you posted, limit your account or close it. Serious harm goes straight to closing.'**
  String get helpBreakARuleAndWe;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Before you go'**
  String get helpBeforeYouGo;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'At the event'**
  String get helpAtTheEvent;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Afterwards'**
  String get helpAfterwards;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'In danger now? Call'**
  String get helpInDangerNowCall;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Call {list}'**
  String helpCall(Object list);

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'This device can\'t make calls. The number is {number}.'**
  String helpThisDeviceCantMakeCalls(Object number);

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'This page describes how the app works today, in plain words. It isn\'t the privacy policy.'**
  String get helpThisPageDescribesHowThe;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get helpWhatsNew;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Version {value}, this one'**
  String helpVersionThisOne(Object value);

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Version {value}'**
  String helpVersion(Object value);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'your event'**
  String get notificationsYourEvent;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Someone'**
  String get notificationsSomeone;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking confirmed'**
  String get notificationsBookingConfirmed;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your tickets are ready.'**
  String get notificationsYourTicketsAreReady;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{eventTitle} was cancelled'**
  String notificationsWasCancelled(Object eventTitle);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You get a full refund automatically. {value}'**
  String notificationsYouGetAFullRefund(Object? value);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{eventTitle} has changed'**
  String notificationsHasChanged(Object eventTitle);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New time: {date}.'**
  String notificationsNewTime(Object date);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'The place has changed.'**
  String get notificationsThePlaceHasChanged;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Refund sent'**
  String get notificationsRefundSent;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{amount} is on its way to you.'**
  String notificationsIsOnItsWayTo(Object amount);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{name} wants to connect'**
  String notificationsWantsToConnect(Object name);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{name} accepted your request'**
  String notificationsAcceptedYourRequest(Object name);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You can message each other now.'**
  String get notificationsYouCanMessageEachOther;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your organizer page is verified'**
  String get notificationsYourOrganizerPageIsVerified;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Payouts are on.'**
  String get notificationsPayoutsAreOn;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your organizer details need a fix'**
  String get notificationsYourOrganizerDetailsNeedA;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{eventTitle} is live'**
  String notificationsIsLive(Object eventTitle);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{eventTitle} needs changes'**
  String notificationsNeedsChanges(Object eventTitle);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New question about {eventTitle}'**
  String notificationsNewQuestionAbout(Object eventTitle);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your question about {eventTitle} was answered'**
  String notificationsYourQuestionAboutWasAnswered(Object eventTitle);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New event: {eventTitle}'**
  String notificationsNewEvent(Object eventTitle);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'From an organizer you follow.'**
  String get notificationsFromAnOrganizerYouFollow;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'News from BIGSHOR'**
  String get notificationsNewsFromBigshor;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get notificationsPeople;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Hosting'**
  String get notificationsHosting;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get notificationsEvents;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get notificationsToday;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get notificationsYesterday;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get notificationsThisWeek;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Earlier'**
  String get notificationsEarlier;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notificationsNotifications;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get notificationsYoureAllCaughtUp;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Bookings, event changes and connection requests show up here.'**
  String get notificationsBookingsEventChangesAndConnection;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Flexible: full refund until a day before'**
  String get eventEditorFlexibleFullRefundUntilA;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Standard: full refund until 7 days before, half until a day before'**
  String get eventEditorStandardFullRefundUntil7;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Strict: half back until 7 days before'**
  String get eventEditorStrictHalfBackUntil7;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No refunds, unless you cancel the event'**
  String get eventEditorNoRefundsUnlessYouCancel;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get eventEditorNewEvent;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Edit event'**
  String get eventEditorEditEvent;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Starts'**
  String get eventEditorStarts;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose when it starts and ends'**
  String get eventEditorChooseWhenItStartsAnd;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'The end has to be after the start'**
  String get eventEditorTheEndHasToBe;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add the link people join with'**
  String get eventEditorAddTheLinkPeopleJoin;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Draft saved. Add tickets next.'**
  String get eventEditorDraftSavedAddTicketsNext;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get eventEditorSaved;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get eventEditorLeaveWithoutSaving;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get eventEditorYourChangesWillBeLost;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get eventEditorLeave;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get eventEditorKeepEditing;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get eventEditorTitle;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Phones cut titles off after about 60 letters'**
  String get eventEditorPhonesCutTitlesOffAfter;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Say what it is, such as \"Beginner pottery class\"'**
  String get eventEditorSayWhatItIsSuch;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Use at least 3 letters'**
  String get eventEditorUseAtLeast3Letters;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'One-line summary'**
  String get eventEditorOneLineSummary;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Shows on cards and in shared links'**
  String get eventEditorShowsOnCardsAndIn;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get eventEditorCategory;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'People who come to these expect: {expect}'**
  String eventEditorPeopleWhoComeToThese(Object expect);

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'In person'**
  String get eventEditorInPerson;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get eventEditorOnline;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Link to join'**
  String get eventEditorLinkToJoin;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Only ticket holders get it, 30 minutes before the start'**
  String get eventEditorOnlyTicketHoldersGetIt;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave empty to keep the link you saved'**
  String get eventEditorLeaveEmptyToKeepThe;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Use a link that starts with https://'**
  String get eventEditorUseALinkThatStarts;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose a venue'**
  String get eventEditorChooseAVenue;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ends'**
  String get eventEditorEnds;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Lasts {durationLabel}'**
  String eventEditorLasts(Object durationLabel);

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Start the description from a template:'**
  String get eventEditorStartTheDescriptionFromA;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Description templates'**
  String get eventEditorDescriptionTemplates;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get eventEditorDescription;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Link to a cover photo (optional)'**
  String get eventEditorLinkToACoverPhoto;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Without one, we draw artwork for your event. Use a photo you may share.'**
  String get eventEditorWithoutOneWeDrawArtwork;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Refunds'**
  String get eventEditorRefunds;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get eventEditorSaveDraft;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get eventEditorSave;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Only your team can see a draft.'**
  String get eventEditorOnlyYourTeamCanSee;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a venue'**
  String get eventEditorAddAVenue;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get eventEditorName;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get eventEditorAddress;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get eventEditorCity;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'How many people fit (optional)'**
  String get eventEditorHowManyPeopleFitOptional;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Steps, lifts and toilets (optional)'**
  String get eventEditorStepsLiftsAndToiletsOptional;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Helps people who use a wheelchair decide'**
  String get eventEditorHelpsPeopleWhoUseA;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add venue'**
  String get eventEditorAddVenue;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Back to the list'**
  String get eventEditorBackToTheList;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Name or city'**
  String get eventEditorNameOrCity;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No venue with that name yet.'**
  String get eventEditorNoVenueWithThatName;

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{address}, {city}'**
  String eventEditorText(Object? address, Object? city);

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Fits {capacity}'**
  String eventEditorFits(Object? capacity);

  /// Shown in features/organizer/event_editor_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a new venue'**
  String get eventEditorAddANewVenue;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your event is live.'**
  String get hostEventYourEventIsLive;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sent for review. You\'re told when it goes live.'**
  String get hostEventSentForReviewYoureTold;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event cancelled. Ticket holders are being told.'**
  String get hostEventEventCancelledTicketHoldersAre;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Manage event'**
  String get hostEventManageEvent;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Our team is looking at it. You can still change it while you wait.'**
  String get hostEventOurTeamIsLookingAt;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancelled. {value}'**
  String hostEventCancelled(Object value);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ready to send for review'**
  String get hostEventReadyToSendForReview;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Before you can publish'**
  String get hostEventBeforeYouCanPublish;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Send for review'**
  String get hostEventSendForReview;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Make it better'**
  String get hostEventMakeItBetter;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Manage'**
  String get hostEventManage;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Edit details'**
  String get hostEventEditDetails;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'See the event page'**
  String get hostEventSeeTheEventPage;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get hostEventShare;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Scan tickets'**
  String get hostEventScanTickets;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Message ticket holders'**
  String get hostEventMessageTicketHolders;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Planning checklist'**
  String get hostEventPlanningChecklist;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{done} of {count} done'**
  String hostEventOfDone(Object done, Object count);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Make a copy'**
  String get hostEventMakeACopy;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Keeps the words and settings, without the date or tickets'**
  String get hostEventKeepsTheWordsAndSettings;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get hostEventTickets;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{amount} · {sold} of {quantity} booked'**
  String hostEventOfBooked(Object amount, Object? sold, Object? quantity);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a ticket type'**
  String get hostEventAddATicketType;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel this event'**
  String get hostEventCancelThisEvent;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket saved.'**
  String get hostEventTicketSaved;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{count} of {count2} booked'**
  String hostEventOfBooked2(Object count, Object count2);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets booked'**
  String get hostEventTicketsBooked;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share the page to get your first bookings.'**
  String get hostEventShareThePageToGet;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking opens when the event is live.'**
  String get hostEventBookingOpensWhenTheEvent;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{amount} in ticket prices, before promo codes, refunds and fees. Includes tickets on hold.'**
  String hostEventInTicketPricesBeforePromo(Object amount);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Give it a name'**
  String get hostEventGiveItAName;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter the price in rupees'**
  String get hostEventEnterThePriceInRupees;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Say how many there are'**
  String get hostEventSayHowManyThereAre;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{sold} are already booked, so it can\'t be fewer'**
  String hostEventAreAlreadyBookedSoIt(Object sold);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'One order can have 1 to 50 tickets'**
  String get hostEventOneOrderCanHave1;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New ticket type'**
  String get hostEventNewTicketType;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Edit ticket type'**
  String get hostEventEditTicketType;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get hostEventGeneral;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Early bird'**
  String get hostEventEarlyBird;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get hostEventStudent;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Free entry'**
  String get hostEventFreeEntry;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get hostEventName;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'What it includes (optional)'**
  String get hostEventWhatItIncludesOptional;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get hostEventPrice;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave empty for a free ticket'**
  String get hostEventLeaveEmptyForAFree;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'The price can\'t change once someone has booked'**
  String get hostEventThePriceCantChangeOnce;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'How many'**
  String get hostEventHowMany;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Most per order'**
  String get hostEventMostPerOrder;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'On sale until the event ends'**
  String get hostEventOnSaleUntilTheEvent;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'On sale until {date}'**
  String hostEventOnSaleUntil(Object date);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Last day on sale'**
  String get hostEventLastDayOnSale;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get hostEventChange;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove the end date'**
  String get hostEventRemoveTheEndDate;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get hostEventSave;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String hostEventOff(Object amount);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'used {count, plural, one{{countText} time} other{{countText} times}}'**
  String hostEventUsedTimes(int count, String countText);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'used {used} of {max}'**
  String hostEventUsedOf(Object used, Object max);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'all used'**
  String get hostEventAllUsed;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String hostEventUntil(Object date);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Questions from guests'**
  String get hostEventQuestionsFromGuests;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'From {askedBy}. Tap to answer.'**
  String hostEventFromTapToAnswer(Object? askedBy);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Answered: {answer}'**
  String hostEventAnswered(Object? answer);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Hide this question'**
  String get hostEventHideThisQuestion;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Hide this question?'**
  String get hostEventHideThisQuestion2;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody will see it on the event page any more.'**
  String get hostEventNobodyWillSeeItOn;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get hostEventHide;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get hostEventKeepIt;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Question hidden.'**
  String get hostEventQuestionHidden;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Yes, there is parking behind the hall.'**
  String get hostEventYesThereIsParkingBehind;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get hostEventYourAnswer;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Everyone looking at the event can read it.'**
  String get hostEventEveryoneLookingAtTheEvent;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Send answer'**
  String get hostEventSendAnswer;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Answer sent.'**
  String get hostEventAnswerSent;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Promo codes'**
  String get hostEventPromoCodes;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get hostEventCodeCopied;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Code stopped.'**
  String get hostEventCodeStopped;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get hostEventStop;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a promo code'**
  String get hostEventAddAPromoCode;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Code added.'**
  String get hostEventCodeAdded;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New promo code'**
  String get hostEventNewPromoCode;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get hostEventCode;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Letters and numbers. Capitals don\'t matter.'**
  String get hostEventLettersAndNumbersCapitalsDont;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Percent off'**
  String get hostEventPercentOff;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Rupees off'**
  String get hostEventRupeesOff;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'How much off'**
  String get hostEventHowMuchOff;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'How many orders can use it (optional)'**
  String get hostEventHowManyOrdersCanUse;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add code'**
  String get hostEventAddCode;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {what}'**
  String hostEventRemove(Object what);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Speakers and agenda'**
  String get hostEventSpeakersAndAgenda;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a speaker or artist'**
  String get hostEventAddASpeakerOrArtist;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add to the agenda'**
  String get hostEventAddToTheAgenda;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'What they do (optional)'**
  String get hostEventWhatTheyDoOptional;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'About them (optional)'**
  String get hostEventAboutThemOptional;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get hostEventAdd;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'What happens'**
  String get hostEventWhatHappens;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String hostEventMin(Object minutes);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Where in the venue (optional)'**
  String get hostEventWhereInTheVenueOptional;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel {title}?'**
  String hostEventCancel(Object title);

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Every ticket stops working and everyone gets their money back. This can\'t be undone.'**
  String get hostEventEveryTicketStopsWorkingAnd;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get hostEventReason;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket holders see this'**
  String get hostEventTicketHoldersSeeThis;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'I understand this can\'t be undone'**
  String get hostEventIUnderstandThisCantBe;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel the event'**
  String get hostEventCancelTheEvent;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose a start time in the future'**
  String get hostMathChooseAStartTimeIn;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a venue'**
  String get hostMathAddAVenue;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a ticket type'**
  String get hostMathAddATicketType;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Get verified, or make the tickets free'**
  String get hostMathGetVerifiedOrMakeThe;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Shorten the title to 60 letters, so phones show all of it'**
  String get hostMathShortenTheTitleTo60;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Write a one-line summary. It shows on cards and in shared links'**
  String get hostMathWriteAOneLineSummary;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Say more in the description: what happens, who it\'s for, what to bring'**
  String get hostMathSayMoreInTheDescription;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Replace the parts still in [brackets]'**
  String get hostMathReplaceThePartsStillIn;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a cover photo'**
  String get hostMathAddACoverPhoto;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Pick a category, so people browsing can find it'**
  String get hostMathPickACategorySoPeople;

  /// Shown in features/organizer/host_math.dart.
  ///
  /// In en, this message translates to:
  /// **'Use four ticket types at most. More makes people stop and think'**
  String get hostMathUseFourTicketTypesAt;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get hostDraft;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'In review'**
  String get hostInReview;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get hostEnded;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Live'**
  String get hostLive;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get hostCancelled;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Host events'**
  String get hostHostEvents;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New event'**
  String get hostNewEvent;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Run your own event'**
  String get hostRunYourOwnEvent;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Make an organizer page first. Then add your event, choose the tickets and send it for review.'**
  String get hostMakeAnOrganizerPageFirst;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Make an organizer page'**
  String get hostMakeAnOrganizerPage;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your pages'**
  String get hostYourPages;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Not verified: free events only'**
  String get hostNotVerifiedFreeEventsOnly;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Make another page'**
  String get hostMakeAnotherPage;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Planning tools'**
  String get hostPlanningTools;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Payout estimator'**
  String get hostPayoutEstimator;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'What you earn from a ticket price'**
  String get hostWhatYouEarnFromA;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Door planner'**
  String get hostDoorPlanner;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'How many phones you need to scan'**
  String get hostHowManyPhonesYouNeed;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Planning checklist'**
  String get hostPlanningChecklist;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{count} things to do, from two months before to two weeks after'**
  String hostThingsToDoFromTwo(Object count);

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Guides for organizers'**
  String get hostGuidesForOrganizers;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You own this'**
  String get hostYouOwnThis;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You manage this'**
  String get hostYouManageThis;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You scan tickets here'**
  String get hostYouScanTicketsHere;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your events'**
  String get hostYourEvents;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get hostNoTicketsYet;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{sold} of {capacity} booked'**
  String hostOfBooked(Object sold, Object capacity);

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Just me'**
  String get hostJustMe;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get hostCompany;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get hostVenue;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Community or club'**
  String get hostCommunityOrClub;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your page is ready.'**
  String get hostYourPageIsReady;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Name people will see'**
  String get hostNamePeopleWillSee;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'At least 3 letters'**
  String get hostAtLeast3Letters;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Page address: {slug}'**
  String hostPageAddress(Object slug);

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You can run free events straight away. Selling tickets needs a verified page, which our team checks by hand.'**
  String get hostYouCanRunFreeEvents;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Make page'**
  String get hostMakePage;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Payout estimator'**
  String get hostToolsPayoutEstimator;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket price'**
  String get hostToolsTicketPrice;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets sold'**
  String get hostToolsTicketsSold;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter a price and a number of tickets.'**
  String get hostToolsEnterAPriceAndA;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket sales'**
  String get hostToolsTicketSales;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Tax deducted at source ({percent})'**
  String hostToolsTaxDeductedAtSource(Object percent);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'You receive'**
  String get hostToolsYouReceive;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Each buyer pays, with the booking fee'**
  String get hostToolsEachBuyerPaysWithThe;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'What the event costs you (optional)'**
  String get hostToolsWhatTheEventCostsYou;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Free tickets can\'t cover costs.'**
  String get hostToolsFreeTicketsCantCoverCosts;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} ticket} other{{countText} tickets}} at this price cover your costs.'**
  String hostToolsTicketsAtThisPriceCover(int count, String countText);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'This is an estimate. Refunds and promo codes lower it, and fees or taxes can change. Ask your accountant about GST.'**
  String get hostToolsThisIsAnEstimateRefunds;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Door planner'**
  String get hostToolsDoorPlanner;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Guests you expect'**
  String get hostToolsGuestsYouExpect;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Most of them arrive within {number} minutes'**
  String hostToolsMostOfThemArriveWithin(Object number);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{number} min'**
  String hostToolsMin(Object number);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Use {count, plural, one{{countText} phone} other{{countText} phones}} to scan'**
  String hostToolsUsePhonesToScan(int count, String countText);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **' With one phone fewer it takes {minutesToClear}.'**
  String hostToolsWithOnePhoneFewerIt(Object minutesToClear);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'The queue clears in about {minutesToClear} minutes.{value}'**
  String hostToolsTheQueueClearsInAbout(Object minutesToClear, Object value);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'This counts on ten people a minute for each phone, with tickets open and ready. Bring a power bank for every phone, and put one extra person beside the queue for ticket problems.'**
  String get hostToolsThisCountsOnTenPeople;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{days} days before'**
  String hostToolsDaysBefore(Object days);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'The day before'**
  String get hostToolsTheDayBefore;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'On the day'**
  String get hostToolsOnTheDay;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} day} other{{countText} days}} after'**
  String hostToolsDaysAfter(int count, String countText);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Planning checklist'**
  String get hostToolsPlanningChecklist;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Share the list'**
  String get hostToolsShareTheList;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Event checklist'**
  String get hostToolsEventChecklist;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{count} of {count2} done'**
  String hostToolsOfDone(Object count, Object count2);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{value} late'**
  String hostToolsLate(Object value);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Checklist progress'**
  String get hostToolsChecklistProgress;

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Late'**
  String get hostToolsLate2;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Welcome in'**
  String get scannerWelcomeIn;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Already checked in'**
  String get scannerAlreadyCheckedIn;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket is for another event'**
  String get scannerTicketIsForAnotherEvent;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket was cancelled'**
  String get scannerTicketWasCancelled;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'That code isn\'t complete. It looks like BS-1A2B-3C4D.'**
  String get scannerThatCodeIsntCompleteIt;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Two tickets share that code. Scan the QR instead.'**
  String get scannerTwoTicketsShareThatCode;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Not a BIGSHOR ticket'**
  String get scannerNotABigshorTicket;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket not found'**
  String get scannerTicketNotFound;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Not checked in. {friendlyError}'**
  String scannerNotCheckedIn(Object friendlyError);

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Close scanner'**
  String get scannerCloseScanner;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Torch'**
  String get scannerTorch;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get scannerCheckIn;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{checkedIn} of {total} in'**
  String scannerOfIn(Object checkedIn, Object total);

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'1 admitted on this device'**
  String get scanner1AdmittedOnThisDevice;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{admitted} admitted on this device'**
  String scannerAdmittedOnThisDevice(Object admitted);

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Type a code'**
  String get scannerTypeACode;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Camera access is off. Turn it on for BIGSHOR in your phone\'s settings, or type ticket codes.'**
  String get scannerCameraAccessIsOffTurn;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'The camera isn\'t available. You can type ticket codes instead.'**
  String get scannerTheCameraIsntAvailableYou;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Type the ticket code'**
  String get scannerTypeTheTicketCode;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get scannerCheckIn2;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Point the camera at a ticket QR code.'**
  String get scannerPointTheCameraAtA;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **' · scanned {date}'**
  String scannerScanned(Object date);

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Sent to everyone with a ticket.'**
  String get announceSentToEveryoneWithA;

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Message ticket holders'**
  String get announceMessageTicketHolders;

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Goes to everyone with a ticket for {title}.'**
  String announceGoesToEveryoneWithA(Object? title);

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get announceTitle;

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Doors open at 6'**
  String get announceDoorsOpenAt6;

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get announceMessage;

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Fill in the parts in [brackets] before you send.'**
  String get announceFillInThePartsIn;

  /// Shown in features/profile/announce_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get announceSend;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfileEditProfile;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave without saving?'**
  String get editProfileLeaveWithoutSaving;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your changes will be lost.'**
  String get editProfileYourChangesWillBeLost;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get editProfileLeave;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep editing'**
  String get editProfileKeepEditing;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Profile saved.'**
  String get editProfileProfileSaved;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get editProfileFullName;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get editProfileEnterYourName;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Headline'**
  String get editProfileHeadline;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Founder, BIGSHOR'**
  String get editProfileFounderBigshor;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get editProfileIdeas;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get editProfileCity;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get editProfileAboutYou;

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get editProfileSave;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Who sees what'**
  String get profileWhoSeesWhat;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get profilePrivacy;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show me in attendee lists'**
  String get profileShowMeInAttendeeLists;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your default for new events. You can change it for each event.'**
  String get profileYourDefaultForNewEvents;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Let people find my profile'**
  String get profileLetPeopleFindMyProfile;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Off means only connections and people at your events can open it.'**
  String get profileOffMeansOnlyConnectionsAnd;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'News and offers'**
  String get profileNewsAndOffers;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event tips from BIGSHOR. Booking updates are always sent.'**
  String get profileEventTipsFromBigshorBooking;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Organizer check-in'**
  String get profileOrganizerCheckIn;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Organizers'**
  String get profileOrganizers;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Host events'**
  String get profileHostEvents;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Make an event, sell tickets and plan the day'**
  String get profileMakeAnEventSellTickets;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get profileSignOut;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'My code'**
  String get profileMyCode;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get profilePreview;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileProfile;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get profileSettings;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get profileEdit;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get profileVerified;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Message ticket holders'**
  String get profileMessageTicketHolders;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tap to add'**
  String get profileTapToAdd;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{title} and {value} more'**
  String profileAndMore(Object? title, Object value);

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Who can see {value}'**
  String profileWhoCanSee(Object? value);

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Personal'**
  String get profileSectionsPersonal;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get profileSectionsWork;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get profileSectionsEducation;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Skills'**
  String get profileSectionsSkills;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Achievements'**
  String get profileSectionsAchievements;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get profileSectionsEveryone;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get profileSectionsConnections;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'People at my events'**
  String get profileSectionsPeopleAtMyEvents;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Only me'**
  String get profileSectionsOnlyMe;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Something about you'**
  String get profileSectionsSomethingAboutYou;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Languages, interests, or what you do for fun.'**
  String get profileSectionsLanguagesInterestsOrWhatYou;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Job title'**
  String get profileSectionsJobTitle;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get profileSectionsCompany;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Years, such as 2021 to now'**
  String get profileSectionsYearsSuchAs2021To;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Where you work now, and before.'**
  String get profileSectionsWhereYouWorkNowAnd;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Course or degree'**
  String get profileSectionsCourseOrDegree;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'School or college'**
  String get profileSectionsSchoolOrCollege;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Years, such as 2016 to 2020'**
  String get profileSectionsYearsSuchAs2016To;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'What you studied, and where.'**
  String get profileSectionsWhatYouStudiedAndWhere;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Skill'**
  String get profileSectionsSkill;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'What people can come to you for.'**
  String get profileSectionsWhatPeopleCanComeTo;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Achievement'**
  String get profileSectionsAchievement;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Given by'**
  String get profileSectionsGivenBy;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Year'**
  String get profileSectionsYear;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Awards, talks, races, anything you\'re proud of.'**
  String get profileSectionsAwardsTalksRacesAnythingYoure;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get profileSectionsNow;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'{from} to {value}'**
  String profileSectionsTo(Object from, Object value);

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get profileSectionsSection;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get profileSectionsAdd;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get profileSectionsNothingHereYet;

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {title}'**
  String profileSectionsRemove(Object? title);

  /// Shown in features/profile/profile_sections.dart.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get profileSectionsSave;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Write a headline'**
  String get profileToolsWriteAHeadline;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add your city'**
  String get profileToolsAddYourCity;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Say something about you'**
  String get profileToolsSaySomethingAboutYou;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add an interest or a language'**
  String get profileToolsAddAnInterestOrA;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add your work or your studies'**
  String get profileToolsAddYourWorkOrYour;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a skill'**
  String get profileToolsAddASkill;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Your profile is {done} of {count} done'**
  String profileToolsYourProfileIsOfDone(Object done, Object count);

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Profile progress'**
  String get profileToolsProfileProgress;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Next: {name}'**
  String profileToolsNext(Object name);

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Anyone'**
  String get profileToolsAnyone;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'People at my events'**
  String get profileToolsPeopleAtMyEvents;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Connections'**
  String get profileToolsConnections;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'How others see you'**
  String get profileToolsHowOthersSeeYou;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Set up your profile first'**
  String get profileToolsSetUpYourProfileFirst;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'They can\'t open your profile'**
  String get profileToolsTheyCantOpenYourProfile;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'You turned off \"Let people find my profile\".'**
  String get profileToolsYouTurnedOffLetPeople;

  /// Shown in features/profile/profile_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Never shown to anyone: your email, phone number and birthday.'**
  String get profileToolsNeverShownToAnyoneYour;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sign out?'**
  String get settingsSignOut;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your tickets won\'t open on this phone until you sign in again.'**
  String get settingsYourTicketsWontOpenOn;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get settingsSignOut2;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get settingsStay;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsSettings;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settingsAppearance;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get settingsAutomatic;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get settingsLight;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get settingsDark;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Reading and movement'**
  String get settingsReadingAndMovement;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get settingsTextSize;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Stronger contrast'**
  String get settingsStrongerContrast;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Black and white text, and clearer edges'**
  String get settingsBlackAndWhiteTextAnd;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Turn off animations'**
  String get settingsTurnOffAnimations;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Screens and buttons change without moving'**
  String get settingsScreensAndButtonsChangeWithout;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'24-hour clock'**
  String get settings24HourClock;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Shows 19:00 instead of 7:00 pm'**
  String get settingsShows1900InsteadOf;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'On this phone'**
  String get settingsOnThisPhone;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Open the app on'**
  String get settingsOpenTheAppOn;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Data saver'**
  String get settingsDataSaver;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Shows colours instead of downloading pictures'**
  String get settingsShowsColoursInsteadOfDownloading;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get settingsVibration;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Small taps you can feel'**
  String get settingsSmallTapsYouCanFeel;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear searches and recently viewed'**
  String get settingsClearSearchesAndRecentlyViewed;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your tickets and saved events stay'**
  String get settingsYourTicketsAndSavedEvents;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear your history?'**
  String get settingsClearYourHistory;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Recent searches and recently viewed events are removed from this phone.'**
  String get settingsRecentSearchesAndRecentlyViewed;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get settingsClear;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get settingsKeepIt;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'History cleared.'**
  String get settingsHistoryCleared;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsAccount;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Orders and refunds'**
  String get settingsOrdersAndRefunds;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved events'**
  String get settingsSavedEvents;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Blocked people'**
  String get settingsBlockedPeople;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get settingsChangePassword;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Help and about'**
  String get settingsHelpAndAbout;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Help'**
  String get settingsHelp;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Safety tips and helplines'**
  String get settingsSafetyTipsAndHelplines;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Community guidelines'**
  String get settingsCommunityGuidelines;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your information'**
  String get settingsYourInformation;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Terms'**
  String get settingsTerms;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Privacy policy'**
  String get settingsPrivacyPolicy;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'What\'s new'**
  String get settingsWhatsNew;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Open-source licences'**
  String get settingsOpenSourceLicences;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get settingsDeleteAccount;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR {version}, {name}'**
  String settingsBigshor(Object version, Object name);

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Version copied.'**
  String get settingsVersionCopied;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Password changed.'**
  String get settingsPasswordChanged;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get settingsNewPassword;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'At least 10 characters'**
  String get settingsAtLeast10Characters;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get settingsShowPassword;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get settingsHidePassword;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Type it again'**
  String get settingsTypeItAgain;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Save password'**
  String get settingsSavePassword;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete your account?'**
  String get settingsDeleteYourAccount;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your profile, connections, posts and messages are removed for good. This can\'t be undone.\n\nWe keep a record of payments, without your profile, because tax law asks for it.'**
  String get settingsYourProfileConnectionsPostsAnd;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Type {username} to confirm'**
  String settingsTypeToConfirm(Object username);

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{fullName} is unblocked. You aren\'t connected any more.'**
  String settingsIsUnblockedYouArentConnected(Object? fullName);

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t blocked anyone'**
  String get settingsYouHaventBlockedAnyone;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'@{username} · blocked {when}'**
  String settingsBlocked(Object? username, Object when);

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Unblock'**
  String get settingsUnblock;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get ordersPaid;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get ordersRefunded;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Part refunded'**
  String get ordersPartRefunded;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Refund on its way'**
  String get ordersRefundOnItsWay;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Not completed'**
  String get ordersNotCompleted;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sent to your bank or UPI. It can take 5 to 7 working days to show.'**
  String get ordersSentToYourBankOr;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Delayed. We\'re retrying, and support can help.'**
  String get ordersDelayedWereRetryingAndSupport;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Being processed.'**
  String get ordersBeingProcessed;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Order {toUpperCase}'**
  String ordersOrder(Object toUpperCase);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Paid {date}'**
  String ordersPaid2(Object date);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get ordersEvent;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get ordersTicket;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Discount: −{money}'**
  String ordersDiscount(Object money);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking fee: {money}'**
  String ordersBookingFee(Object money);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'GST on fee: {money}'**
  String ordersGstOnFee(Object money);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Total: {money}'**
  String ordersTotal(Object money);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Refund: {money}'**
  String ordersRefund(Object money);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'This is a payment summary, not a tax invoice.'**
  String get ordersThisIsAPaymentSummary;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Orders and refunds'**
  String get ordersOrdersAndRefunds;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No orders yet'**
  String get ordersNoOrdersYet;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Receipts and refunds for your bookings show up here.'**
  String get ordersReceiptsAndRefundsForYour;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} order} other{{countText} orders}} · {amount} spent after refunds'**
  String ordersOrdersSpentAfterRefunds(
    int count,
    String countText,
    Object amount,
  );

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event or order number'**
  String get ordersEventOrOrderNumber;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'With a refund · {refunded}'**
  String ordersWithARefund(Object refunded);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No orders match that'**
  String get ordersNoOrdersMatchThat;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Help with refunds'**
  String get ordersHelpWithRefunds;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get ordersDiscount2;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking fee'**
  String get ordersBookingFee2;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'GST on fee'**
  String get ordersGstOnFee2;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get ordersTotal2;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Refund {amount}'**
  String ordersRefund2(Object amount);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Order {reference}'**
  String ordersOrder2(Object reference);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy the order number'**
  String get ordersCopyTheOrderNumber;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Order number copied.'**
  String get ordersOrderNumberCopied;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share receipt'**
  String get ordersShareReceipt;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR receipt {reference}'**
  String ordersBigshorReceipt(Object reference);

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Split the cost'**
  String get ordersSplitTheCost;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'the event'**
  String get ordersTheEvent;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event page'**
  String get ordersEventPage;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Happening now'**
  String get ticketsHappeningNow;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ended'**
  String get ticketsEnded;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Doors in {inMinutes}m'**
  String ticketsDoorsInM(Object inMinutes);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Doors in {inHours}h {value}m'**
  String ticketsDoorsInHM(Object inHours, Object value);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ticketsToday;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tomorrow'**
  String get ticketsTomorrow;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'In {days} days'**
  String ticketsInDays(Object days);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get ticketsTicket;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{tier} · {number} of {count}'**
  String ticketsOf(Object tier, Object number, Object count);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event'**
  String get ticketsEvent;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **' with {count, plural, one{{countText} other} other{{countText} others}}'**
  String ticketsWithOthers(int count, String countText);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'I\'m going to {title}{value}.'**
  String ticketsImGoingTo(Object title, Object value);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get ticketsTickets;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Orders and refunds'**
  String get ticketsOrdersAndRefunds;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Getting your new tickets. This takes a few seconds.'**
  String get ticketsGettingYourNewTicketsThis;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. These tickets are saved on this phone and still work.'**
  String get ticketsYoureOfflineTheseTicketsAre;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Upcoming'**
  String get ticketsUpcoming;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Upcoming · {upcoming}'**
  String ticketsUpcoming2(Object upcoming);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Past'**
  String get ticketsPast;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event, venue or ticket code'**
  String get ticketsEventVenueOrTicketCode;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No tickets match that'**
  String get ticketsNoTicketsMatchThat;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No tickets yet'**
  String get ticketsNoTicketsYet;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets you book show up here, and work offline at the venue.'**
  String get ticketsTicketsYouBookShowUp;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Find events'**
  String get ticketsFindEvents;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get ticketsNothingHereYet;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Events you\'ve been to will be kept here.'**
  String get ticketsEventsYouveBeenToWill;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get ticketsCancelled;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get ticketsCheckedIn;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{title}, {tierLine}, {when}, {pill}'**
  String ticketsText(Object title, Object tierLine, Object when, Object pill);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show QR'**
  String get ticketsShowQr;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your ticket is'**
  String get ticketsYourTicketIs;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'All {count} tickets in this booking are'**
  String ticketsAllTicketsInThisBooking(Object count);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'This booking can\'t be refunded now'**
  String get ticketsThisBookingCantBeRefunded;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get ticketsOk;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get ticketsClose;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel this booking?'**
  String get ticketsCancelThisBooking;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{all} cancelled. The refund follows the event\'s policy, and the booking fee isn\'t refunded.'**
  String ticketsCancelledTheRefundFollowsThe(Object all);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{all} cancelled, and someone else can take the place.'**
  String ticketsCancelledAndSomeoneElseCan(Object all);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{all} cancelled. You get back {amount} ({percent}% of the ticket price). The booking fee isn\'t refunded.'**
  String ticketsCancelledYouGetBackOf(
    Object all,
    Object amount,
    Object percent,
  );

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel booking'**
  String get ticketsCancelBooking;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep tickets'**
  String get ticketsKeepTickets;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled.'**
  String get ticketsBookingCancelled;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Booking cancelled. {amount} will be refunded in 5 to 7 working days.'**
  String ticketsBookingCancelledWillBeRefunded(Object amount);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re checked in. Enjoy the event!'**
  String get ticketsYoureCheckedInEnjoyThe;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket QR code'**
  String get ticketsTicketQrCode;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy ticket code {ticketCode}'**
  String ticketsCopyTicketCode(Object ticketCode);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket code copied.'**
  String get ticketsTicketCodeCopied;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Each person needs their own QR code. Staff can also type the code under it.'**
  String get ticketsEachPersonNeedsTheirOwn;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Show this at the entrance. If it won\'t scan, staff can type the code under it.'**
  String get ticketsShowThisAtTheEntrance;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event page, people and chat'**
  String get ticketsEventPagePeopleAndChat;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Full screen'**
  String get ticketsFullScreen;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Add to calendar'**
  String get ticketsAddToCalendar;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend'**
  String get ticketsTellAFriend;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Split the cost'**
  String get ticketsSplitTheCost;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your ticket'**
  String get ticketsYourTicket;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket {value} of {count}'**
  String ticketsTicketOf(Object value, Object count);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Turn your screen brightness up if it won\'t scan.'**
  String get ticketsTurnYourScreenBrightnessUp;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Swipe for the next ticket.'**
  String get ticketsSwipeForTheNextTicket;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your share for {title} is {amount} ({amount2} between {people}).'**
  String ticketsYourShareForIsBetween(
    Object title,
    Object amount,
    Object amount2,
    Object people,
  );

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{amount} for the tickets, without the booking fee.'**
  String ticketsForTheTicketsWithoutThe(Object amount);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'People, with you'**
  String get ticketsPeopleWithYou;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get ticketsOneFewer;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get ticketsOneMore;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{amount} each'**
  String ticketsEach(Object amount);

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Send the message'**
  String get ticketsSendTheMessage;

  /// Shown in features/tickets/tickets_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR doesn\'t collect this money. Your friends pay you directly.'**
  String get ticketsBigshorDoesntCollectThisMoney;

  /// Shown in main.dart.
  ///
  /// In en, this message translates to:
  /// **'This part couldn\'t be shown. Go back and try again.'**
  String get mainThisPartCouldntBeShown;

  /// Shown in main.dart.
  ///
  /// In en, this message translates to:
  /// **'This build is not connected to a server yet.'**
  String get mainThisBuildIsNotConnected;

  /// Shown in main.dart.
  ///
  /// In en, this message translates to:
  /// **'Set SUPABASE_URL and SUPABASE_ANON_KEY for the build, then install the new version.'**
  String get mainSetSupabaseUrlAndSupabase;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline. Check your connection and try again.'**
  String get errorsYoureOfflineCheckYourConnection;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'This needs a server update that isn\'t live yet. Please try again later.'**
  String get errorsThisNeedsAServerUpdate;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That already exists.'**
  String get errorsThatAlreadyExists;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'One of the answers is too long, too short or not allowed. Check it and try again.'**
  String get errorsOneOfTheAnswersIs;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have permission to do that.'**
  String get errorsYouDontHavePermissionTo;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Sorry, those tickets just sold out.'**
  String get errorsSorryThoseTicketsJustSold;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That promo code isn\'t valid for this event.'**
  String get errorsThatPromoCodeIsntValid;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That\'s more tickets than one order allows.'**
  String get errorsThatsMoreTicketsThanOne;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That order is too large to pay online. Try fewer tickets.'**
  String get errorsThatOrderIsTooLarge;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You have several unpaid bookings open. Finish one, or wait 10 minutes.'**
  String get errorsYouHaveSeveralUnpaidBookings;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets aren\'t on sale right now.'**
  String get errorsTicketsArentOnSaleRight;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets for this aren\'t on sale yet.'**
  String get errorsTicketsForThisArentOn;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'This event has ended.'**
  String get errorsThisEventHasEnded;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'The event has started, so this booking can\'t be cancelled any more.'**
  String get errorsTheEventHasStartedSo;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Your account is suspended. Contact support to find out more.'**
  String get errorsYourAccountIsSuspendedContact;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'ve sent a lot of requests today. Try again tomorrow.'**
  String get errorsYouveSentALotOf;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re already connected or have a request pending.'**
  String get errorsYoureAlreadyConnectedOrHave;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That note is too long. Keep it under 300 characters.'**
  String get errorsThatNoteIsTooLong;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That\'s a lot in a short time. Wait a minute and try again.'**
  String get errorsThatsALotInA;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'This booking can\'t be refunded any more under the event\'s policy.'**
  String get errorsThisBookingCantBeRefunded;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'This booking is already cancelled or refunded.'**
  String get errorsThisBookingIsAlreadyCancelled;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'A ticket in this booking was already used, so it can\'t be cancelled.'**
  String get errorsATicketInThisBooking;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Payments are having trouble. Please try again in a minute.'**
  String get errorsPaymentsAreHavingTroublePlease;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You have tickets for an upcoming event. Cancel them, or wait until it\'s over.'**
  String get errorsYouHaveTicketsForAn;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You own an organizer page. Hand it to someone else first, or contact support.'**
  String get errorsYouOwnAnOrganizerPage;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Admin accounts can\'t be deleted from the app.'**
  String get errorsAdminAccountsCantBeDeleted;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'A poll needs a question and 2 to 6 different answers.'**
  String get errorsAPollNeedsAQuestion;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'This poll has closed.'**
  String get errorsThisPollHasClosed;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets are available right now, so there\'s no need to wait.'**
  String get errorsTicketsAreAvailableRightNow;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody has that username. Check the spelling.'**
  String get errorsNobodyHasThatUsernameCheck;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'An organizer page needs at least one owner. Make someone else an owner first.'**
  String get errorsAnOrganizerPageNeedsAt;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Pick a role from the list.'**
  String get errorsPickARoleFromThe;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'The start time has already passed. Choose a later one.'**
  String get errorsTheStartTimeHasAlready;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a venue, or make this an online event.'**
  String get errorsAddAVenueOrMake;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Add at least one ticket type first. It can be free.'**
  String get errorsAddAtLeastOneTicket;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Paid tickets need a verified organizer. Contact support to verify, or make the tickets free.'**
  String get errorsPaidTicketsNeedAVerified;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'This event was already sent for review.'**
  String get errorsThisEventWasAlreadySent;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That page address is taken. Try another.'**
  String get errorsThatPageAddressIsTaken;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You aren\'t on this event\'s team.'**
  String get errorsYouArentOnThisEvents;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Please sign in again.'**
  String get errorsPleaseSignInAgain;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'You can\'t do that.'**
  String get errorsYouCantDoThat;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'We couldn\'t find that. It may have been removed.'**
  String get errorsWeCouldntFindThatIt;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorsSomethingWentWrongPleaseTry;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Wrong username or password'**
  String get errorsWrongUsernameOrPassword;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That code is wrong or has expired. Check it, or send a new one.'**
  String get errorsThatCodeIsWrongOr;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Too many tries. Wait a minute, then try again.'**
  String get errorsTooManyTriesWaitA;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Choose a password you haven\'t used before.'**
  String get errorsChooseAPasswordYouHavent;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'That password is too easy to guess. Try a longer one.'**
  String get errorsThatPasswordIsTooEasy;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Phone codes aren\'t available yet. Use your email or username.'**
  String get errorsPhoneCodesArentAvailableYet;

  /// Shown in errors.dart.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign you in. Please try again.'**
  String get errorsCouldntSignYouInPlease;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get formatFree;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{date} to {value}'**
  String formatTo(Object date, Object value);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get formatJustNow;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{inMinutes} min ago'**
  String formatMinAgo(Object inMinutes);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{inHours} h ago'**
  String formatHAgo(Object inHours);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get formatYesterday;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get formatToday;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets for this event can\'t be refunded, unless the event is cancelled.'**
  String get formatTicketsForThisEventCant;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Full refund'**
  String get formatFullRefund;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{value} up to {before} the start'**
  String formatUpToTheStart(Object value, Object before);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'No refund after that. The booking fee isn\'t refunded.'**
  String get formatNoRefundAfterThatThe;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'If the event is cancelled, you get everything back.'**
  String get formatIfTheEventIsCancelled;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'right before'**
  String get formatRightBefore;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'1 hour before'**
  String get format1HourBefore;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{hours} hours before'**
  String formatHoursBefore(Object hours);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'1 day before'**
  String get format1DayBefore;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{value} days before'**
  String formatDaysBefore(Object value);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Use 3 to 30 letters, numbers, dots or underscores'**
  String get formatUse3To30Letters;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'Use at least 10 characters'**
  String get formatUseAtLeast10Characters;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'The two passwords don\'t match'**
  String get formatTheTwoPasswordsDontMatch;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'in less than a minute'**
  String get formatInLessThanAMinute;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'in {inMinutes} min'**
  String formatInMin(Object inMinutes);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'in {count, plural, one{{countText} hour} other{{countText} hours}}'**
  String formatInHours(int count, String countText);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'tomorrow'**
  String get formatTomorrow;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'in {days} days'**
  String formatInDays(Object days);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'in {value} weeks'**
  String formatInWeeks(Object value);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'in {value} months'**
  String formatInMonths(Object value);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} day} other{{countText} days}}'**
  String formatDays(int count, String countText);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{hours} h'**
  String formatH(Object hours);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String formatMin(Object minutes);

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{cut}Cr'**
  String formatCr(Object cut);

  /// Shown in links.dart.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open that link.'**
  String get linksCouldntOpenThatLink;

  /// Shown in links.dart.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get linksOnline;

  /// Shown in links.dart.
  ///
  /// In en, this message translates to:
  /// **'Google Calendar'**
  String get linksGoogleCalendar;

  /// Shown in links.dart.
  ///
  /// In en, this message translates to:
  /// **'Calendar file'**
  String get linksCalendarFile;

  /// Shown in links.dart.
  ///
  /// In en, this message translates to:
  /// **'For Apple Calendar, Outlook and others'**
  String get linksForAppleCalendarOutlookAnd;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get prefsNormal;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get prefsLarge;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Larger'**
  String get prefsLarger;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Largest'**
  String get prefsLargest;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get prefsHome;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Explore'**
  String get prefsExplore;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets'**
  String get prefsTickets;

  /// Shown in prefs.dart.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get prefsConnect;

  /// Shown in widgets/async_view.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re offline'**
  String get asyncYoureOffline;

  /// Shown in widgets/async_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load this'**
  String get asyncCouldntLoadThis;

  /// Shown in widgets/async_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get asyncTryAgain;

  /// Shown in widgets/linked_text.dart.
  ///
  /// In en, this message translates to:
  /// **'Show less'**
  String get linkedTextShowLess;

  /// Shown in widgets/linked_text.dart.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get linkedTextReadMore;

  /// Shown in widgets/note_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Private note'**
  String get notePrivateNote;

  /// Shown in widgets/note_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Only you can see it. It stays on this phone.'**
  String get noteOnlyYouCanSeeIt;

  /// Shown in widgets/note_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Save note'**
  String get noteSaveNote;

  /// Shown in widgets/note_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete note'**
  String get noteDeleteNote;

  /// Shown in widgets/screen_header.dart.
  ///
  /// In en, this message translates to:
  /// **'Not now'**
  String get screenHeaderNotNow;

  /// Shown in widgets/suggestion_chips.dart.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get suggestionChipsCities;

  /// Shown in event_models.dart.
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get eventModelsOnline;

  /// Shown in features/events/event_filter.dart.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get eventFilterAToZ;

  /// Shown in features/events/saved_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get savedAToZ;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'A to Z'**
  String get connectAToZ;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'VIP'**
  String get hostEventVip;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String hostEventPercentDiscount(Object? percent);

  /// Shown in features/organizer/host_tools_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR fee ({percent})'**
  String hostToolsBigshorFee(Object percent);

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'VALID'**
  String get scannerValid;

  /// Shown in features/organizer/scanner_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'NOT ADMITTED'**
  String get scannerNotAdmitted;

  /// Shown in features/tickets/orders_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR receipt'**
  String get ordersReceiptHeading;

  /// Shown in format.dart.
  ///
  /// In en, this message translates to:
  /// **'{percent}% refund'**
  String formatPercentRefund(int percent);

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Send comment'**
  String get commentsSendComment;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get commentsWriteAComment;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Report this comment'**
  String get commentsReportThisComment;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete my comment'**
  String get commentsDeleteMyComment;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Be the first to reply.'**
  String get commentsBeTheFirstToReply;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'No comments yet'**
  String get commentsNoCommentsYet;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get commentsComments;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get commentsKeepIt;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get commentsDelete;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'It disappears for everyone.'**
  String get commentsItDisappearsForEveryone;

  /// Shown in features/events/comments_sheet.dart.
  ///
  /// In en, this message translates to:
  /// **'Delete this comment?'**
  String get commentsDeleteThisComment;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'the organizer'**
  String get eventTogetherTheOrganizer;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Reply from {organizer}'**
  String eventTogetherReplyFrom(Object organizer);

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Send in private'**
  String get eventTogetherSendInPrivate;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'What should change?'**
  String get eventTogetherWhatShouldChange;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'What was best?'**
  String get eventTogetherWhatWasBest;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'10: definitely'**
  String get eventTogether10Definitely;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'0: no'**
  String get eventTogether0No;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'{score} out of 10'**
  String eventTogetherOutOf10(Object score);

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Would you tell a friend to come next time?'**
  String get eventTogetherWouldYouTellAFriendTo;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Private feedback'**
  String get eventTogetherPrivateFeedback;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Thank you. The organizer sees this without your name.'**
  String get eventTogetherThankYouTheOrganizerSeesThis;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Three quick questions. Your name isn\'t shown.'**
  String get eventTogetherThreeQuickQuestionsYourNameIsnt;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Tell the organizer in private'**
  String get eventTogetherTellTheOrganizerInPrivate;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the list. We\'ll tell you when a ticket is free.'**
  String get eventTogetherYoureOnTheListWellTell;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re off the waiting list.'**
  String get eventTogetherYoureOffTheWaitingList;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Join the waiting list'**
  String get eventTogetherJoinTheWaitingList;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave the waiting list'**
  String get eventTogetherLeaveTheWaitingList;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Join the waiting list. It\'s free, and you can leave at any time.'**
  String get eventTogetherJoinTheWaitingListItsFree;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'We tell you when a ticket is free. It isn\'t held for you, so book quickly.'**
  String get eventTogetherWeTellYouWhenATicket;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Want to know when a ticket comes back?'**
  String get eventTogetherWantToKnowWhenATicket;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the waiting list'**
  String get eventTogetherYoureOnTheWaitingList;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} person saved this} other{{countText} people saved this}}'**
  String eventTogetherPeopleSavedThis(int count, String countText);

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} person going} other{{countText} people going}}'**
  String eventTogetherPeopleGoing(int count, String countText);

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} person went} other{{countText} people went}}'**
  String eventTogetherPeopleWent(int count, String countText);

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} comment} other{{countText} comments}}'**
  String eventTogetherComments(int count, String countText);

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get eventTogetherComment;

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} like} other{{countText} likes}}. Tap to like'**
  String eventTogetherLikesTapToLike(int count, String countText);

  /// Shown in features/events/event_together.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} like} other{{countText} likes}}. You like this'**
  String eventTogetherLikesYouLikeThis(int count, String countText);

  /// Shown in features/events/polls.dart.
  ///
  /// In en, this message translates to:
  /// **'{answer}, {percent} percent'**
  String pollsPercent(Object answer, Object percent);

  /// Shown in features/events/polls.dart.
  ///
  /// In en, this message translates to:
  /// **'Close this poll'**
  String get pollsCloseThisPoll;

  /// Shown in features/events/polls.dart.
  ///
  /// In en, this message translates to:
  /// **'Results show after you vote'**
  String get pollsResultsShowAfterYouVote;

  /// Shown in features/events/polls.dart.
  ///
  /// In en, this message translates to:
  /// **'Tap another answer to change yours'**
  String get pollsTapAnotherAnswerToChangeYours;

  /// Shown in features/events/polls.dart.
  ///
  /// In en, this message translates to:
  /// **'Closes {when}'**
  String pollsCloses(Object when);

  /// Shown in features/events/polls.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} vote} other{{countText} votes}}'**
  String pollsVotes(int count, String countText);

  /// Shown in features/events/polls.dart.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get pollsClosed;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get eventCommunityTabsOrganizer;

  /// Shown in features/events/event_community_tabs.dart.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get eventCommunityTabsPinned;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Unfollowed.'**
  String get organizerPageUnfollowed;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Unfollow {name}'**
  String organizerPageUnfollow(Object name);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} event coming up} other{{countText} events coming up}}'**
  String organizerPageEventsComingUp(int count, String countText);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing coming up'**
  String get organizerPageNothingComingUp;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Find events'**
  String get organizerPageFindEvents;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tap Follow on an event or organizer page. We tell you when they publish something new.'**
  String get organizerPageTapFollowOnAnEventOr;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You don\'t follow anyone yet'**
  String get organizerPageYouDontFollowAnyoneYet;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Organizers you follow'**
  String get organizerPageOrganizersYouFollow;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing on sale right now. Follow them to hear about the next one.'**
  String get organizerPageNothingOnSaleRightNowFollow;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Coming up'**
  String get organizerPageComingUp;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'From {count, plural, one{{countText} review} other{{countText} reviews}} by people who were there'**
  String organizerPageFromReviewsByPeopleWhoWere(int count, String countText);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{rating} out of 5'**
  String organizerPageOutOf5(Object rating);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get organizerPageNoReviewsYet;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} follower} other{{countText} followers}}'**
  String organizerPageFollowers(int count, String countText);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} event held} other{{countText} events held}}'**
  String organizerPageEventsHeld(int count, String countText);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Their record'**
  String get organizerPageTheirRecord;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'On BIGSHOR since {date}'**
  String organizerPageOnBIGSHORSince(Object date);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Verified organizer'**
  String get organizerPageVerifiedOrganizer;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'They may have left BIGSHOR.'**
  String get organizerPageTheyMayHaveLeftBIGSHOR;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'This organizer isn\'t available'**
  String get organizerPageThisOrganizerIsntAvailable;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report'**
  String get organizerPageReport;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Share this page'**
  String get organizerPageShareThisPage;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Report {name}'**
  String organizerPageReport2(Object name);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{name} on BIGSHOR: {link}'**
  String organizerPageOnBIGSHOR(Object name, Object link);

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get organizerPageMore;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Follow'**
  String get organizerPageFollow;

  /// Shown in features/events/organizer_page_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get organizerPageFollowing;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Waiting for an answer'**
  String get goingOutWaitingForAnAnswer;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get goingOutClosed;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR: {reply}'**
  String goingOutBIGSHOR(Object reply);

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'What you asked before'**
  String get goingOutWhatYouAskedBefore;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'We add your app version ({version}) so we can find the problem.'**
  String goingOutWeAddYourAppVersionSo(Object version);

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get goingOutSend;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave out codes and card numbers. We never need them.'**
  String get goingOutLeaveOutCodesAndCardNumbers;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Don\'t send passwords, card numbers or codes.'**
  String get goingOutDontSendPasswordsCardNumbersOr;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'What happened?'**
  String get goingOutWhatHappened;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'None of these'**
  String get goingOutNoneOfThese;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Which order?'**
  String get goingOutWhichOrder;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'What\'s it about?'**
  String get goingOutWhatsItAbout;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get goingOutCall;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'In danger right now? Don\'t wait for us. Call 112.'**
  String get goingOutInDangerRightNowDontWait;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get goingOutContactUs;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Account help'**
  String get goingOutAccountHelp;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Can\'t sign in? The help pages about your account may have the answer.'**
  String get goingOutCantSignInTheHelpPages;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Sign in to write to us'**
  String get goingOutSignInToWriteToUs;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Sent. The answer shows up on this page and in your notifications.'**
  String get goingOutSentTheAnswerShowsUpOn;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Something else'**
  String get goingOutSomethingElse;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Something is broken'**
  String get goingOutSomethingIsBroken;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Hosting events'**
  String get goingOutHostingEvents;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Safety'**
  String get goingOutSafety;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'My account'**
  String get goingOutMyAccount;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'A refund'**
  String get goingOutARefund;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'A booking or ticket'**
  String get goingOutABookingOrTicket;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'In danger? Call 112 first.'**
  String get goingOutInDangerCall112First;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'What to do if'**
  String get goingOutWhatToDoIf;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Events in {city}'**
  String goingOutEventsIn(Object city);

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Weather'**
  String get goingOutWeather;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Getting around'**
  String get goingOutGettingAround;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'No guide for that city yet'**
  String get goingOutNoGuideForThatCityYet;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Find a city'**
  String get goingOutFindACity;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'City guides'**
  String get goingOutCityGuides;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Read next'**
  String get goingOutReadNext;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Going out'**
  String get goingOutGoingOut;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'All guides'**
  String get goingOutAllGuides;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'That guide isn\'t here'**
  String get goingOutThatGuideIsntHere;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Good manners'**
  String get goingOutGoodManners;

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} minute} other{{countText} minutes}} to read'**
  String goingOutMinutesToRead(int count, String countText);

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get mySave;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Instagram name'**
  String get myInstagramName;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn name'**
  String get myLinkedInName;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get myWebsite;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Product design, public speaking'**
  String get myProductDesignPublicSpeaking;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Can help with'**
  String get myCanHelpWith;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'A co-founder, a trekking group'**
  String get myACoFounderATrekkingGroup;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Looking for'**
  String get myLookingFor;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Film photography, moving cities'**
  String get myFilmPhotographyMovingCities;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Ask me about'**
  String get myAskMeAbout;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Hindi, Kannada, English'**
  String get myHindiKannadaEnglish;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Languages you speak'**
  String get myLanguagesYouSpeak;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Pronouns'**
  String get myPronouns;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'All of this is optional. People who can open your profile see it.'**
  String get myAllOfThisIsOptionalPeople;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'That doesn\'t look right. Check it, or leave it empty.'**
  String get myThatDoesntLookRightCheckIt;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get mySaved;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'More about you'**
  String get myMoreAboutYou;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} connection} other{{countText} connections}} you share'**
  String myConnectionsYouShare(int count, String countText);

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} shared interest} other{{countText} shared interests}}'**
  String mySharedInterests(int count, String countText);

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} event} other{{countText} events}} you both know'**
  String myEventsYouBothKnow(int count, String countText);

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'In common'**
  String get myInCommon;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'More about them'**
  String get myMoreAboutThem;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Instagram: @{name}'**
  String myInstagram(Object name);

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'LinkedIn: {name}'**
  String myLinkedIn(Object name);

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Speaks'**
  String get mySpeaks;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Save or share the file'**
  String get mySaveOrShareTheFile;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Ready. The file holds:'**
  String get myReadyTheFileHolds;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Collect my data'**
  String get myCollectMyData;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Collecting…'**
  String get myCollecting;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'The file is private. Only share it with someone you trust.'**
  String get myTheFileIsPrivateOnlyShare;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'One file with what BIGSHOR keeps about you: your profile, bookings, connections, posts and settings.'**
  String get myOneFileWithWhatBIGSHORKeeps;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get myDownloadMyData;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Bookings, refunds, changed times and cancelled events always reach you.'**
  String get myBookingsRefundsChangedTimesAndCancelled;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'When a ticket comes back for a sold-out event.'**
  String get myWhenATicketComesBackFor;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Waiting lists'**
  String get myWaitingLists;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'When they publish a new event.'**
  String get myWhenTheyPublishANewEvent;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Organizers you follow'**
  String get myOrganizersYouFollow;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Comments, answers and connection requests.'**
  String get myCommentsAnswersAndConnectionRequests;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get myPeople;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'The day before, shortly before the start, and when a saved event is close.'**
  String get myTheDayBeforeShortlyBeforeThe;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get myReminders;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'News about events you have a ticket for.'**
  String get myNewsAboutEventsYouHaveA;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Messages from organizers'**
  String get myMessagesFromOrganizers;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get myNotifications;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Only you can see this page. An event counts once your ticket was scanned at the door.'**
  String get myOnlyYouCanSeeThisPage;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Reviews you wrote'**
  String get myReviewsYouWrote;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'People you connected with'**
  String get myPeopleYouConnectedWith;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Cities you went out in'**
  String get myCitiesYouWentOutIn;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Events coming up'**
  String get myEventsComingUp;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Events you went to'**
  String get myEventsYouWentTo;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Go to an event and it shows up here.'**
  String get myGoToAnEventAndIt;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing to count yet'**
  String get myNothingToCountYet;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Your numbers'**
  String get myYourNumbers;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Save {count, plural, one{{countText} interest} other{{countText} interests}}'**
  String mySaveInterests(int count, String countText);

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing matches that'**
  String get myNothingMatchesThat;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Find an interest'**
  String get myFindAnInterest;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Pick what you enjoy. We use it to suggest events, and people you connect with see what you share.'**
  String get myPickWhatYouEnjoyWeUse;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'No interests to choose from yet'**
  String get myNoInterestsToChooseFromYet;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get myInterests;

  /// Shown in features/profile/my_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Interests saved.'**
  String get myInterestsSaved;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Helplines'**
  String get toolsHelplines;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get toolsChange;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Call {number}'**
  String toolsCall(Object number);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Save on this phone'**
  String get toolsSaveOnThisPhone;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Only on this phone. BIGSHOR never sees it, and it is wiped when you sign out.'**
  String get toolsOnlyOnThisPhoneBIGSHORNever;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Emergency card'**
  String get toolsEmergencyCard;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Anything else that helps'**
  String get toolsAnythingElseThatHelps;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Conditions to know about'**
  String get toolsConditionsToKnowAbout;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Medicine you take'**
  String get toolsMedicineYouTake;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Allergies'**
  String get toolsAllergies;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Blood group'**
  String get toolsBloodGroup;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Second phone number'**
  String get toolsSecondPhoneNumber;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Second person'**
  String get toolsSecondPerson;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Their phone number'**
  String get toolsTheirPhoneNumber;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Who to call'**
  String get toolsWhoToCall;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'At the same time as another event'**
  String get toolsAtTheSameTimeAsAnother;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get toolsSaved;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Booked'**
  String get toolsBooked;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Find events'**
  String get toolsFindEvents;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Events you book or save show up here by day.'**
  String get toolsEventsYouBookOrSaveShow;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Nothing planned yet'**
  String get toolsNothingPlannedYet;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'My calendar'**
  String get toolsMyCalendar;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove from favourites'**
  String get toolsRemoveFromFavourites;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Your favourites'**
  String get toolsYourFavourites;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Next question'**
  String get toolsNextQuestion;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep'**
  String get toolsKeep;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Kept'**
  String get toolsKept;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Conversation cards'**
  String get toolsConversationCards;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Start a new split'**
  String get toolsStartANewSplit;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'{name} paid {amount}'**
  String toolsPaid(Object name, Object amount);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get toolsCost;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Share with the group'**
  String get toolsShareWithTheGroup;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'{total} in all, shared equally. BIGSHOR only does the sums and moves no money.'**
  String toolsInAllSharedEquallyBIGSHOROnly(Object total);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re all even'**
  String get toolsYoureAllEven;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'To settle up'**
  String get toolsToSettleUp;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove this cost'**
  String get toolsRemoveThisCost;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add this cost'**
  String get toolsAddThisCost;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get toolsAmount;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Dinner'**
  String get toolsDinner;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'What for'**
  String get toolsWhatFor;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Who paid what'**
  String get toolsWhoPaidWhat;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add a name'**
  String get toolsAddAName;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String toolsRemove(Object name);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Who was there'**
  String get toolsWhoWasThere;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Split the cost'**
  String get toolsSplitTheCost;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'{from} pays {to} {amount}'**
  String toolsPays(Object from, Object to, Object amount);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Empty all fields'**
  String get toolsEmptyAllFields;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Per person'**
  String get toolsPerPerson;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'The evening costs'**
  String get toolsTheEveningCosts;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'One more'**
  String get toolsOneMore;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'One fewer'**
  String get toolsOneFewer;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} person} other{{countText} people}}'**
  String toolsPeople(int count, String countText);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Put in what you expect to spend per person.'**
  String get toolsPutInWhatYouExpectTo;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Evening budget'**
  String get toolsEveningBudget;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Parking, a T-shirt, a gift'**
  String get toolsParkingATShirtAGift;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Anything else'**
  String get toolsAnythingElse;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Drinks'**
  String get toolsDrinks;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get toolsFood;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Late rides often cost more'**
  String get toolsLateRidesOftenCostMore;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Getting home'**
  String get toolsGettingHome;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get toolsGettingThere;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket'**
  String get toolsTicket;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Use numbers, such as 250'**
  String get toolsUseNumbersSuchAs250;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'I\'m leaving at {leave} and get there around {arrive}.'**
  String toolsImLeavingAtAndGetThere(Object leave, Object arrive);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Tell a friend'**
  String get toolsTellAFriend;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'This doesn\'t look at live traffic. Check your map app before you go.'**
  String get toolsThisDoesntLookAtLiveTraffic;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Rain, a weekday evening or a match: adds a quarter to the trip'**
  String get toolsRainAWeekdayEveningOrA;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Busy roads'**
  String get toolsBusyRoads;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Be there {minutes} minutes early'**
  String toolsBeThereMinutesEarly(Object minutes);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'The trip takes {minutes} minutes'**
  String toolsTheTripTakesMinutes(Object minutes);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String toolsStartsAt(Object time);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'You arrive at {time}, {minutes} minutes before it starts.'**
  String toolsYouArriveAtMinutesBeforeIt(Object time, Object minutes);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave at'**
  String get toolsLeaveAt;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'When to leave'**
  String get toolsWhenToLeave;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get toolsAdd;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get toolsStartAgain;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add your own'**
  String get toolsAddYourOwn;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {item}'**
  String toolsRemove2(Object item);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'{done} of {all} packed'**
  String toolsOfPacked(Object done, Object all);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'All packed. Have a good time.'**
  String get toolsAllPackedHaveAGoodTime;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Share this list'**
  String get toolsShareThisList;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'That list isn\'t here'**
  String get toolsThatListIsntHere;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Packing lists'**
  String get toolsPackingLists;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} thing} other{{countText} things}} packed'**
  String toolsThingsPacked(int count, String countText);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} thing} other{{countText} things}} to bring'**
  String toolsThingsToBring(int count, String countText);

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'What you enter stays on this phone and is wiped when you sign out.'**
  String get toolsWhatYouEnterStaysOnThis;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Who to call and what to know about you'**
  String get toolsWhoToCallAndWhatTo;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Questions to get people talking'**
  String get toolsQuestionsToGetPeopleTalking;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Who owes whom after a night out'**
  String get toolsWhoOwesWhomAfterANight;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Add up the night before you go'**
  String get toolsAddUpTheNightBeforeYou;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Be there on time, traffic included'**
  String get toolsBeThereOnTimeTrafficIncluded;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'What to bring, for each kind of event'**
  String get toolsWhatToBringForEachKind;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Your tickets and saved events by day'**
  String get toolsYourTicketsAndSavedEventsBy;

  /// Shown in features/tools/going_out_tools.dart.
  ///
  /// In en, this message translates to:
  /// **'Tools for going out'**
  String get toolsToolsForGoingOut;

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'{emoji} from {count, plural, one{{countText} person} other{{countText} people}}'**
  String chatViewFromPeople(Object emoji, int count, String countText);

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'React with {emoji}'**
  String chatViewReactWith(Object emoji);

  /// Shown in features/connect/chat_view.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {emoji}'**
  String chatViewRemove(Object emoji);

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Quiet. Messages still arrive, but don\'t count on the Connect tab.'**
  String get connectQuietMessagesStillArriveWithoutA;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'New messages count on the Connect tab again.'**
  String get connectYoureToldAboutNewMessagesAgain;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Quieten this chat'**
  String get connectQuietenThisChat;

  /// Shown in features/connect/connect_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Unquieten this chat'**
  String get connectUnquietenThisChat;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tools for going out'**
  String get homeToolsForGoingOut;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Another tip'**
  String get homeAnotherTip;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Change your interests'**
  String get homeChangeYourInterests;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Picked for you'**
  String get homePickedForYou;

  /// Shown in features/events/home_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get homeOpen;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Ask us'**
  String get helpAskUs;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'City guides'**
  String get helpCityGuides;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Going out'**
  String get helpGoingOut;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'What to do if'**
  String get helpWhatToDoIf;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get helpContactUs;

  /// Shown in features/help/help_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'More help'**
  String get helpMoreHelp;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You can manage their events.'**
  String get notificationsYouCanManageTheirEvents;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You can check tickets at the door.'**
  String get notificationsYouCanCheckTicketsAtThe;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the team of {organizer}'**
  String notificationsYoureOnTheTeamOf(Object organizer);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'BIGSHOR answered your question'**
  String get notificationsBIGSHORAnsweredYourQuestion;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'The organizer replied to your review'**
  String get notificationsTheOrganizerRepliedToYourReview;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'A short review helps the next person.'**
  String get notificationsAShortReviewHelpsTheNext;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'How was {event}?'**
  String notificationsHowWas(Object event);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You saved it but don\'t have a ticket yet.'**
  String get notificationsYouSavedItButDontHave;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{event} is coming up'**
  String notificationsIsComingUp(Object event);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Have your code ready at the door.'**
  String get notificationsHaveYourCodeReadyAtThe;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{event} starts soon'**
  String notificationsStartsSoon(Object event);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Check your ticket opens before you leave.'**
  String get notificationsCheckYourTicketOpensBeforeYou;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{event} is tomorrow'**
  String notificationsIsTomorrow(Object event);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'It isn\'t held for you, so book quickly.'**
  String get notificationsItIsntHeldForYouSo;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'A ticket is free for {event}'**
  String notificationsATicketIsFreeFor(Object event);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'{name} replied to your post'**
  String notificationsRepliedToYourPost(Object name);

  /// Shown in features/profile/edit_profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Pronouns, languages and links'**
  String get editProfilePronounsLanguagesAndLinks;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tools for going out'**
  String get profileToolsForGoingOut;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Your numbers'**
  String get profileYourNumbers;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Following'**
  String get profileFollowing;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'More about you'**
  String get profileMoreAboutYou;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Interests'**
  String get profileInterests;

  /// Shown in features/profile/profile_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'You and going out'**
  String get profileYouAndGoingOut;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Contact us'**
  String get settingsContactUs;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Download my data'**
  String get settingsDownloadMyData;

  /// Shown in features/profile/settings_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get settingsNotifications;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Take a screenshot to print it or send it to the venue.'**
  String get hostPagesTakeAScreenshotToPrintIt;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Scan to book on BIGSHOR'**
  String get hostPagesScanToBookOnBIGSHOR;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Code that opens the event page'**
  String get hostPagesCodeThatOpensTheEventPage;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'The code works once the event is live.'**
  String get hostPagesTheCodeWorksOnceTheEvent;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Link copied.'**
  String get hostPagesLinkCopied;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy the link'**
  String get hostPagesCopyTheLink;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Poster'**
  String get hostPagesPoster;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Reply published.'**
  String get hostPagesReplyPublished;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Fill in the parts in [brackets] first.'**
  String get hostPagesFillInThePartsInBrackets;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Publish reply'**
  String get hostPagesPublishReply;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Everyone who reads the review sees this. Fill in anything in [brackets].'**
  String get hostPagesEveryoneWhoReadsTheReviewSees;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Your reply'**
  String get hostPagesYourReply;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Thank you for coming'**
  String get hostPagesThankYouForComing;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'An empty page'**
  String get hostPagesAnEmptyPage;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Start from'**
  String get hostPagesStartFrom;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Your reply: {text}'**
  String hostPagesYourReply2(Object text);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'No words, just stars'**
  String get hostPagesNoWordsJustStars;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{name}, {rating} out of 5'**
  String hostPagesOutOf5(Object name, Object rating);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'People can write one once the event is over.'**
  String get hostPagesPeopleCanWriteOneOnceThe;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'No reviews yet'**
  String get hostPagesNoReviewsYet;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Reviews and replies'**
  String get hostPagesReviewsAndReplies;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Pin to the top'**
  String get hostPagesPinToTheTop;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get hostPagesUnpin;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} comment} other{{countText} comments}}'**
  String hostPagesComments(int count, String countText);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} like} other{{countText} likes}}'**
  String hostPagesLikes(int count, String countText);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Open the event page'**
  String get hostPagesOpenTheEventPage;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Post first on the event page. Guests often follow.'**
  String get hostPagesPostFirstOnTheEventPage;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get hostPagesNoPostsYet;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get hostPagesPosts;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Open the poll'**
  String get hostPagesOpenThePoll;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'When I close it'**
  String get hostPagesWhenICloseIt;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'In a week'**
  String get hostPagesInAWeek;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'In 3 days'**
  String get hostPagesIn3Days;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'In 1 day'**
  String get hostPagesIn1Day;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Closes'**
  String get hostPagesCloses;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Another answer'**
  String get hostPagesAnotherAnswer;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Answer {number}'**
  String hostPagesAnswer(Object number);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get hostPagesQuestion;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'New poll'**
  String get hostPagesNewPoll;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Ideas'**
  String get hostPagesIdeas;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Ask your guests before you decide. Ticket holders vote on the event page.'**
  String get hostPagesAskYourGuestsBeforeYouDecide;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Polls'**
  String get hostPagesPolls;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Poll closed.'**
  String get hostPagesPollClosed;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep it open'**
  String get hostPagesKeepItOpen;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Close it'**
  String get hostPagesCloseIt;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody can vote after this, and it can\'t be opened again.'**
  String get hostPagesNobodyCanVoteAfterThisAnd;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Close this poll?'**
  String get hostPagesCloseThisPoll;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Your poll is open.'**
  String get hostPagesYourPollIsOpen;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get hostPagesSave;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Answer'**
  String get hostPagesAnswer2;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Question and answer'**
  String get hostPagesQuestionAndAnswer;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Write a question'**
  String get hostPagesWriteAQuestion;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get hostPagesKeepIt;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get hostPagesRemove;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove this question?'**
  String get hostPagesRemoveThisQuestion;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove this question'**
  String get hostPagesRemoveThisQuestion2;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get hostPagesCommonQuestions;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved.'**
  String get hostPagesSaved;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Hindi, English'**
  String get hostPagesHindiEnglish;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Languages on stage'**
  String get hostPagesLanguagesOnStage;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Youngest age'**
  String get hostPagesYoungestAge;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'At most 600'**
  String get hostPagesAtMost600;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Doors open, minutes before the start'**
  String get hostPagesDoorsOpenMinutesBeforeTheStart;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Fill in what applies. What you leave empty isn\'t shown.'**
  String get hostPagesFillInWhatAppliesWhatYou;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved. Guests see it on the event page.'**
  String get hostPagesSavedGuestsSeeItOnThe;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'No re-entry after 9 pm'**
  String get hostPagesNoReEntryAfter9Pm;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'House rules'**
  String get hostPagesHouseRules;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Step-free entrance on the left, accessible toilet on the ground floor'**
  String get hostPagesStepFreeEntranceOnTheLeft;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Access'**
  String get hostPagesAccess;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Five minutes on foot from Indiranagar metro'**
  String get hostPagesFiveMinutesOnFootFromIndiranagar;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Getting there'**
  String get hostPagesGettingThere;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Free for two-wheelers, ₹100 for cars'**
  String get hostPagesFreeForTwoWheelers100For;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Parking'**
  String get hostPagesParking;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Food trucks from 6 pm, vegetarian and vegan'**
  String get hostPagesFoodTrucksFrom6PmVegetarian;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Food and drink'**
  String get hostPagesFoodAndDrink;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Come as you are'**
  String get hostPagesComeAsYouAre;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Dress code'**
  String get hostPagesDressCode;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'A photo ID and a light jacket'**
  String get hostPagesAPhotoIDAndALight;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'What to bring'**
  String get hostPagesWhatToBring;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get hostPagesGoodToKnow;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Copied as a draft. Check it, then publish.'**
  String get hostPagesCopiedAsADraftCheckIt;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'New start'**
  String get hostPagesNewStart;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'New date'**
  String get hostPagesNewDate;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Nobody matches that.'**
  String get hostPagesNobodyMatchesThat;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Not here yet'**
  String get hostPagesNotHereYet;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Arrived'**
  String get hostPagesArrived;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get hostPagesEveryone;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Find a name'**
  String get hostPagesFindAName;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{here} of {all} are here'**
  String hostPagesOfAreHere(Object here, Object all);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'in at {time}'**
  String hostPagesInAt(Object time);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get hostPagesGuest;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Names show up here as people book.'**
  String get hostPagesNamesShowUpHereAsPeople;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'No guests yet'**
  String get hostPagesNoGuestsYet;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get hostPagesShare;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'It has the names of your guests. Only give it to people who work at the event, and delete it afterwards.'**
  String get hostPagesItHasTheNamesOfYour;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Share the guest list?'**
  String get hostPagesShareTheGuestList;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Share as a file'**
  String get hostPagesShareAsAFile;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Guest list'**
  String get hostPagesGuestList;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'To change: {text}'**
  String hostPagesToChange(Object text);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Best: {text}'**
  String hostPagesBest(Object text);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Would tell a friend: {score} out of 10'**
  String hostPagesWouldTellAFriendOutOf(Object score);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Private feedback'**
  String get hostPagesPrivateFeedback;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'{sold} of {all}'**
  String hostPagesOf(Object sold, Object all);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets booked'**
  String get hostPagesTicketsBooked;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'By ticket type'**
  String get hostPagesByTicketType;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets, last {days} days'**
  String hostPagesTicketsLastDays(Object days);

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets per 100 visits'**
  String get hostPagesTicketsPer100Visits;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Given as discounts'**
  String get hostPagesGivenAsDiscounts;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket sales'**
  String get hostPagesTicketSales;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get hostPagesCancelled;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Checked in'**
  String get hostPagesCheckedIn;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'On the waiting list'**
  String get hostPagesOnTheWaitingList;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Saved by'**
  String get hostPagesSavedBy;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Page visits'**
  String get hostPagesPageVisits;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'No numbers yet'**
  String get hostPagesNoNumbersYet;

  /// Shown in features/organizer/host_event_pages.dart.
  ///
  /// In en, this message translates to:
  /// **'Sales and visits'**
  String get hostPagesSalesAndVisits;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Add to the team'**
  String get planningAddToTheTeam;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Their BIGSHOR username'**
  String get planningTheirBIGSHORUsername;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Add someone'**
  String get planningAddSomeone;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Managers edit events, see sales and write to guests. Ticket scanners can only check people in. Only owners change the team.'**
  String get planningManagersEditEventsSeeSalesAnd;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get planningCancel;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get planningRemove;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get planningLeave;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'They lose access to its events right away.'**
  String get planningTheyLoseAccessToItsEvents;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}?'**
  String planningRemove2(Object name);

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave this team?'**
  String get planningLeaveThisTeam;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Remove {name}'**
  String planningRemove3(Object name);

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Leave this team'**
  String get planningLeaveThisTeam2;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'No team to show'**
  String get planningNoTeamToShow;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Added. They\'re told right away.'**
  String get planningAddedTheyreToldRightAway;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get planningTeam;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket scanner'**
  String get planningTicketScanner;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Manager'**
  String get planningManager;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get planningOwner;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Send this role'**
  String get planningSendThisRole;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Who does what'**
  String get planningWhoDoesWhat;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get planningCopy;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Copied.'**
  String get planningCopied;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy one, then fill in the parts in [brackets].'**
  String get planningCopyOneThenFillInThe;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Letters and messages'**
  String get planningLettersAndMessages;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Start again'**
  String get planningStartAgain;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'{group}, {done} of {all}'**
  String planningOf(Object group, Object done, Object all);

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Safety, access and welcome'**
  String get planningSafetyAccessAndWelcome;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'A first guess only. The number on the venue\'s licence and the exits decide, and it may be lower.'**
  String get planningAFirstGuessOnlyTheNumber;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of the floor is free for guests. The rest is stage, bar and aisles.'**
  String planningOfTheFloorIsFreeFor(Object percent);

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get planningWidth;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get planningLength;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Feet'**
  String get planningFeet;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Metres'**
  String get planningMetres;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Room size'**
  String get planningRoomSize;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'A plan, not accounts. It stays on this phone and leaves out taxes.'**
  String get planningAPlanNotAccountsItStays;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Empty all fields'**
  String get planningEmptyAllFields;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Money coming in'**
  String get planningMoneyComingIn;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Costs for every guest'**
  String get planningCostsForEveryGuest;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Costs that stay the same'**
  String get planningCostsThatStayTheSame;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Guests who pay'**
  String get planningGuestsWhoPay;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} ticket covers} other{{countText} tickets cover}} your costs'**
  String planningTicketsCoverYourCosts(int count, String countText);

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Your costs are covered before the first ticket.'**
  String get planningYourCostsAreCoveredBeforeThe;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Each guest costs as much as the ticket or more, so tickets alone never cover it.'**
  String get planningEachGuestCostsAsMuchAs;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'You keep'**
  String get planningYouKeep;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'You lose'**
  String get planningYouLose;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Event budget'**
  String get planningEventBudget;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Stalls and sales'**
  String get planningStallsAndSales;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Sponsors'**
  String get planningSponsors;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'What reaches you after fees, from the payout estimator'**
  String get planningWhatReachesYouAfterFeesFrom;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Ticket price'**
  String get planningTicketPrice;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Badge, print or gift per guest'**
  String get planningBadgePrintOrGiftPerGuest;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Food and drink per guest'**
  String get planningFoodAndDrinkPerGuest;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep a tenth of the total for surprises'**
  String get planningKeepATenthOfTheTotal;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Anything else'**
  String get planningAnythingElse;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Posters and advertising'**
  String get planningPostersAndAdvertising;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Permits and insurance'**
  String get planningPermitsAndInsurance;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Staff and security'**
  String get planningStaffAndSecurity;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Artists or speakers'**
  String get planningArtistsOrSpeakers;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Sound, light and screen'**
  String get planningSoundLightAndScreen;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Venue'**
  String get planningVenue;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Send to the team'**
  String get planningSendToTheTeam;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'The plan'**
  String get planningThePlan;

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Starts at {time}'**
  String planningStartsAt(Object time);

  /// Shown in features/organizer/host_planning.dart.
  ///
  /// In en, this message translates to:
  /// **'Run sheet'**
  String get planningRunSheet;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Tickets and agenda come along'**
  String get hostEventTicketsAndAgendaComeAlong;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Copy to a new date'**
  String get hostEventCopyToANewDate;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Safety, access and welcome'**
  String get hostEventSafetyAccessAndWelcome;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Poster'**
  String get hostEventPoster;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Reviews and replies'**
  String get hostEventReviewsAndReplies;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Posts'**
  String get hostEventPosts;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Polls'**
  String get hostEventPolls;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Common questions'**
  String get hostEventCommonQuestions;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Good to know'**
  String get hostEventGoodToKnow;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Guest list'**
  String get hostEventGuestList;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Sales and visits'**
  String get hostEventSalesAndVisits;

  /// Shown in features/organizer/host_event_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Guests and numbers'**
  String get hostEventGuestsAndNumbers;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'To venues, speakers and sponsors'**
  String get hostToVenuesSpeakersAndSponsors;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Letters and messages'**
  String get hostLettersAndMessages;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Jobs to give out on the day'**
  String get hostJobsToGiveOutOnThe;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Who does what'**
  String get hostWhoDoesWhat;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Checks before the doors open'**
  String get hostChecksBeforeTheDoorsOpen;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Safety, access and welcome'**
  String get hostSafetyAccessAndWelcome;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'How many people fit, by seating'**
  String get hostHowManyPeopleFitBySeating;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Room size'**
  String get hostRoomSize;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Costs, income and tickets to break even'**
  String get hostCostsIncomeAndTicketsToBreak;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Event budget'**
  String get hostEventBudget;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'The whole evening with clock times'**
  String get hostTheWholeEveningWithClockTimes;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Run sheet'**
  String get hostRunSheet;

  /// Shown in features/organizer/host_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Team of {page}'**
  String hostTeamOf(Object page);

  /// Shown in features/help/going_out_screens.dart.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{{countText} event} other{{countText} events}} coming up'**
  String goingOutEventsComingUp(int count, String countText);

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear notifications'**
  String get notificationsClearNotifications;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Notifications cleared.'**
  String get notificationsNotificationsCleared;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Keep them'**
  String get notificationsKeepThem;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get notificationsClear;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'They are removed for good. Your tickets, bookings and chats stay.'**
  String get notificationsTheyAreRemovedForGoodYour;

  /// Shown in features/notifications/notifications_screen.dart.
  ///
  /// In en, this message translates to:
  /// **'Clear these notifications?'**
  String get notificationsClearTheseNotifications;
}

class _BsWordsDelegate extends LocalizationsDelegate<BsWords> {
  const _BsWordsDelegate();

  @override
  Future<BsWords> load(Locale locale) {
    return SynchronousFuture<BsWords>(lookupBsWords(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_BsWordsDelegate old) => false;
}

BsWords lookupBsWords(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return BsWordsEn();
  }

  throw FlutterError(
    'BsWords.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
