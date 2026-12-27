// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'bs_words.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class BsWordsEn extends BsWords {
  BsWordsEn([String locale = 'en']) : super(locale);

  @override
  String get routerThatPageDoesntExist => 'That page doesn\'t exist';

  @override
  String get routerTheLinkMayBeOld => 'The link may be old or incomplete.';

  @override
  String get routerGoToHome => 'Go to Home';

  @override
  String get routerHome => 'Home';

  @override
  String get routerExplore => 'Explore';

  @override
  String get routerTickets => 'Tickets';

  @override
  String get routerConnect => 'Connect';

  @override
  String get routerProfile => 'Profile';

  @override
  String get reportSomeoneMayBeInDanger => 'Someone may be in danger';

  @override
  String get reportHarassmentOrHate => 'Harassment or hate';

  @override
  String get reportScamOrFakeEvent => 'Scam or fake event';

  @override
  String get reportSpam => 'Spam';

  @override
  String get reportNudityOrSexualContent => 'Nudity or sexual content';

  @override
  String get reportSomethingElse => 'Something else';

  @override
  String get reportThanksOurModeratorsWillTake =>
      'Thanks. Our moderators will take a look.';

  @override
  String get reportTheyWontKnowItWas => 'They won\'t know it was you.';

  @override
  String get reportAnythingThatHelpsUsOptional =>
      'Anything that helps us (optional)';

  @override
  String get reportSendReport => 'Send report';

  @override
  String get onboardingDateOfBirth => 'Date of birth';

  @override
  String get onboardingAddYourDateOfBirth => 'Add your date of birth';

  @override
  String get onboardingBigshorIsForPeopleAged =>
      'BIGSHOR is for people aged 18 and over.';

  @override
  String get onboardingThatUsernameIsTaken => 'That username is taken';

  @override
  String get onboardingSignOut => 'Sign out';

  @override
  String get onboardingSetUpYourProfile => 'Set up your profile';

  @override
  String get onboardingFourThingsAboutAMinute =>
      'Four things, about a minute. You can change your name and city later.';

  @override
  String get onboardingFullName => 'Full name';

  @override
  String get onboardingEnterYourName => 'Enter your name';

  @override
  String get onboardingUsername => 'Username';

  @override
  String get onboardingAvailable => 'Available';

  @override
  String get onboardingLettersNumbersDotsAndUnderscores =>
      'Letters, numbers, dots and underscores';

  @override
  String get onboardingUsernameIdeas => 'Username ideas';

  @override
  String get onboardingCity => 'City';

  @override
  String get onboardingHomeShowsEventsHereFirst =>
      'Home shows events here first';

  @override
  String get onboardingOnlyYouCanSeeYour =>
      'Only you can see your birthday. We ask because BIGSHOR is for adults.';

  @override
  String get onboardingContinue => 'Continue';

  @override
  String get signInEnterYourUsername => 'Enter your username';

  @override
  String get signInEnterYourPassword => 'Enter your password';

  @override
  String get signInEnterAValidEmailAddress => 'Enter a valid email address';

  @override
  String get signInPleaseConfirmYouAre18 =>
      'Please confirm you are 18 or older and accept the terms';

  @override
  String get signInEnterA10DigitIndian =>
      'Enter a 10-digit Indian mobile number';

  @override
  String get signInEnterTheWholeCode => 'Enter the whole code';

  @override
  String get signInLifeConnected => 'Life, Connected.';

  @override
  String get signInUsername => 'Username';

  @override
  String get signInPhone => 'Phone';

  @override
  String get signInEmail => 'Email';

  @override
  String get signInPassword => 'Password';

  @override
  String get signInShowPassword => 'Show password';

  @override
  String get signInHidePassword => 'Hide password';

  @override
  String get signInSignIn => 'Sign in';

  @override
  String get signInEmailAddress => 'Email address';

  @override
  String get signInMobileNumber => 'Mobile number';

  @override
  String signInDidYouMean(Object fixed) {
    return 'Did you mean $fixed?';
  }

  @override
  String get signInIAm18OrOlder =>
      'I am 18 or older and accept the Terms, Privacy Policy and Community Guidelines';

  @override
  String get signInSendCode => 'Send code';

  @override
  String signInEnterTheCodeSentTo(Object? sentTo) {
    return 'Enter the code sent to $sentTo';
  }

  @override
  String get signInCode => 'Code';

  @override
  String get signInContinue => 'Continue';

  @override
  String signInSendANewCodeIn(Object resendIn) {
    return 'Send a new code in $resendIn s';
  }

  @override
  String get signInSendANewCode => 'Send a new code';

  @override
  String get signInUseADifferentEmail => 'Use a different email';

  @override
  String get signInUseADifferentNumber => 'Use a different number';

  @override
  String get signInNeedHelpSigningIn => 'Need help signing in?';

  @override
  String get signInTerms => 'Terms';

  @override
  String get signInPrivacy => 'Privacy';

  @override
  String get signInGuidelines => 'Guidelines';

  @override
  String get chatLatestMessage => 'Latest message';

  @override
  String chatSent(Object date) {
    return 'Sent $date';
  }

  @override
  String get chatCopyText => 'Copy text';

  @override
  String get chatDeleteForEveryone => 'Delete for everyone';

  @override
  String get chatReportMessage => 'Report message';

  @override
  String get chatMessageCopied => 'Message copied.';

  @override
  String get chatReportThisMessage => 'Report this message';

  @override
  String get chatSayHello => 'Say hello';

  @override
  String get chatTapALineToStart =>
      'Tap a line to start with, then make it yours.';

  @override
  String get chatAttendee => 'Attendee';

  @override
  String get chatThisChatIsClosed => 'This chat is closed.';

  @override
  String get chatHideQuickReplies => 'Hide quick replies';

  @override
  String get chatQuickReplies => 'Quick replies';

  @override
  String get chatMessage => 'Message';

  @override
  String get chatSend => 'Send';

  @override
  String get chatMessageDeleted => 'Message deleted';

  @override
  String get chatTakeCareNeverShareCodes =>
      'Take care. Never share codes, PINs or card details, and don\'t pay people you haven\'t met.';

  @override
  String get chatSearchThisChat => 'Search this chat';

  @override
  String get chatClear => 'Clear';

  @override
  String get chatLooksThroughTheLast100 =>
      'Looks through the last 100 messages.';

  @override
  String get chatNoMessagesMatchThat => 'No messages match that';

  @override
  String get chatYou => 'You · ';

  @override
  String get connectConnect => 'Connect';

  @override
  String get connectPeopleYouveMetAtEvents => 'People you\'ve met at events.';

  @override
  String get connectMyCode => 'My code';

  @override
  String get connectMeetPeopleAtEvents => 'Meet people at events';

  @override
  String get connectOpenAnEventYoureGoing =>
      'Open an event you\'re going to and tap People, or scan the code on someone\'s phone.';

  @override
  String get connectScanACode => 'Scan a code';

  @override
  String get connectRequests => 'Requests';

  @override
  String get connectChats => 'Chats';

  @override
  String connectUnread(Object unread) {
    return 'Unread · $unread';
  }

  @override
  String get connectConnections => 'Connections';

  @override
  String get connectNoConnectionsYetAcceptedRequests =>
      'No connections yet. Accepted requests show up here.';

  @override
  String get connectNameHeadlineOrYourNote => 'Name, headline or your note';

  @override
  String get connectNewest => 'Newest';

  @override
  String get connectNobodyMatchesThat => 'Nobody matches that';

  @override
  String get connectSent => 'Sent';

  @override
  String get connectPending => 'Pending';

  @override
  String get connectWithdrawRequest => 'Withdraw request';

  @override
  String get connectRequestWithdrawn => 'Request withdrawn.';

  @override
  String get connectSomeone => 'Someone';

  @override
  String get connectDecline => 'Decline';

  @override
  String get connectAccept => 'Accept';

  @override
  String get connectThisPerson => 'this person';

  @override
  String connectBlock(Object? value) {
    return 'Block $value?';
  }

  @override
  String get connectTheyWontBeAbleTo =>
      'They won\'t be able to see you at events or message you. They aren\'t told. You can unblock them in Settings.';

  @override
  String get connectBlock2 => 'Block';

  @override
  String get connectCancel => 'Cancel';

  @override
  String get connectBlocked => 'Blocked.';

  @override
  String get connectChat => 'Chat';

  @override
  String get connectThisConnection => 'this connection';

  @override
  String connectRemove(Object? value) {
    return 'Remove $value?';
  }

  @override
  String get connectYouWontBeAbleTo =>
      'You won\'t be able to message each other unless you connect again. They aren\'t told.';

  @override
  String get connectRemove2 => 'Remove';

  @override
  String get connectConnectionRemoved => 'Connection removed.';

  @override
  String connectNote(Object? note) {
    return 'Note: $note';
  }

  @override
  String get connectMessage => 'Message';

  @override
  String get connectMore => 'More';

  @override
  String get connectRemoveConnection => 'Remove connection';

  @override
  String get connectEventPage => 'Event page';

  @override
  String connectReport(Object name) {
    return 'Report $name';
  }

  @override
  String get connectViewProfile => 'View profile';

  @override
  String get connectReport2 => 'Report';

  @override
  String get connectSearchThisChat => 'Search this chat';

  @override
  String get myCodeMyCode => 'My code';

  @override
  String get myCodeSetUpYourProfileFirst => 'Set up your profile first';

  @override
  String get myCodeQrCodeForYourProfile => 'QR code for your profile';

  @override
  String get myCodeAskThemToOpenMy =>
      'Ask them to open My code, tap Scan a code and point their phone here.';

  @override
  String get myCodeScanACode => 'Scan a code';

  @override
  String myCodeOnBigshor(Object? fullName, Object link) {
    return '$fullName on BIGSHOR\n$link';
  }

  @override
  String get myCodeShareMyProfile => 'Share my profile';

  @override
  String get myCodeLinkCopied => 'Link copied.';

  @override
  String get myCodeCopyLink => 'Copy link';

  @override
  String get myCodeThatIsntABigshorCode =>
      'That isn\'t a BIGSHOR code. Ask them to open Profile, then My code.';

  @override
  String get myCodeTorch => 'Torch';

  @override
  String get myCodeBigshorNeedsTheCameraTo =>
      'BIGSHOR needs the camera to read codes. Allow it in your phone\'s settings, then come back.';

  @override
  String get myCodeTheCameraCouldntStartClose =>
      'The camera couldn\'t start. Close other apps that use it and try again.';

  @override
  String get myCodePointYourPhoneAtSomeones =>
      'Point your phone at someone\'s My code screen.';

  @override
  String get personThem => 'them';

  @override
  String get personRequestSent => 'Request sent.';

  @override
  String get personConnect => 'Connect';

  @override
  String get personMessage => 'Message';

  @override
  String get personYoureConnected => 'You\'re connected.';

  @override
  String get personAccept => 'Accept';

  @override
  String get personPending => 'Pending';

  @override
  String personConnectWith(Object name) {
    return 'Connect with $name';
  }

  @override
  String get personAddANoteSuchAs =>
      'Add a note, such as where you met (optional)';

  @override
  String get personWeMetAtTheEvent => 'We met at the event.';

  @override
  String get personILikedYourQuestion => 'I liked your question.';

  @override
  String get personIdLoveToHearMore =>
      'I\'d love to hear more about your work.';

  @override
  String get personSendRequest => 'Send request';

  @override
  String get personMore => 'More';

  @override
  String personOnBigshor(Object? fullName, Object profile) {
    return '$fullName on BIGSHOR\n$profile';
  }

  @override
  String get personUsernameCopied => 'Username copied.';

  @override
  String personReport(Object? fullName) {
    return 'Report $fullName';
  }

  @override
  String get personShareProfile => 'Share profile';

  @override
  String get personCopyUsername => 'Copy username';

  @override
  String get personMeetingSafely => 'Meeting safely';

  @override
  String get personReport2 => 'Report';

  @override
  String get personBlock => 'Block';

  @override
  String get personThisProfileIsntAvailable => 'This profile isn\'t available';

  @override
  String get personItMayBePrivateOr => 'It may be private or no longer exist.';

  @override
  String get personVerified => 'Verified';

  @override
  String get personAddAPrivateNote => 'Add a private note';

  @override
  String get personYourNote => 'Your note';

  @override
  String get personOnlyOnThisPhoneThey =>
      'Only on this phone. They never see it.';

  @override
  String get personMetAtTheMixerBuilding =>
      'Met at the mixer, building a payments app';

  @override
  String get categoriesConcerts => 'Concerts';

  @override
  String get categoriesComedy => 'Comedy';

  @override
  String get categoriesBusiness => 'Business';

  @override
  String get categoriesWorkshops => 'Workshops';

  @override
  String get categoriesMeetups => 'Meetups';

  @override
  String get categoriesSports => 'Sports';

  @override
  String get categoriesOutdoors => 'Outdoors';

  @override
  String get categoriesExhibitions => 'Exhibitions';

  @override
  String get categoriesTechnology => 'Technology';

  @override
  String get categoriesFood => 'Food';

  @override
  String get categoriesTheatre => 'Theatre';

  @override
  String get categoriesWellness => 'Wellness';

  @override
  String get categoriesFestivals => 'Festivals';

  @override
  String get categoriesBooks => 'Books';

  @override
  String get checkoutCloseCheckout => 'Close checkout';

  @override
  String get checkoutPaymentCancelledYourTicketsAre =>
      'Payment cancelled. Your tickets are still held, so you can try again.';

  @override
  String get checkoutTheConnectionDroppedIfMoney =>
      'The connection dropped. If money left your account, your tickets will appear by themselves. If not, try again.';

  @override
  String get checkoutPaymentDidntGoThroughYour =>
      'Payment didn\'t go through. Your tickets are still held, so you can try again.';

  @override
  String get checkoutYourWalletApp => 'your wallet app';

  @override
  String checkoutFinishPayingInYourTickets(Object value) {
    return 'Finish paying in $value. Your tickets appear here once it goes through.';
  }

  @override
  String get checkoutCouldntOpenThePaymentPage =>
      'Couldn\'t open the payment page. Please try again.';

  @override
  String get checkoutYoureGoingYourTicketsWill =>
      'You\'re going! Your tickets will appear in a moment.';

  @override
  String get checkoutCheckout => 'Checkout';

  @override
  String get checkoutReviewAndPay => 'Review and pay';

  @override
  String get checkoutPromoCodeOptional => 'Promo code (optional)';

  @override
  String get checkoutNoPaymentNeeded => 'No payment needed.';

  @override
  String get checkoutFeesAndGstAreAdded =>
      'Fees and GST are added on the next step, before you pay.';

  @override
  String get checkoutGetFreeTickets => 'Get free tickets';

  @override
  String checkoutReserve(Object amount) {
    return 'Reserve · $amount';
  }

  @override
  String get checkoutTickets => 'Tickets';

  @override
  String get checkoutDiscount => 'Discount';

  @override
  String get checkoutBookingFee => 'Booking fee';

  @override
  String get checkoutGstOnFee => 'GST on fee';

  @override
  String get checkoutTotal => 'Total';

  @override
  String get checkoutReserveAgain => 'Reserve again';

  @override
  String checkoutPay(Object amount) {
    return 'Pay $amount';
  }

  @override
  String get checkoutSecurePaymentByRazorpayUpi =>
      'Secure payment by Razorpay. UPI, cards and netbanking.';

  @override
  String get checkoutHoldExpiredReserveAgainTo =>
      'Hold expired. Reserve again to pay.';

  @override
  String checkoutTicketsHeldFor(Object mm, Object ss) {
    return 'Tickets held for $mm:$ss';
  }

  @override
  String get communityRepositoryOther => 'Other';

  @override
  String eventAboutTabThisEventWasCancelledEveryone(Object value) {
    return 'This event was cancelled. ${value}Everyone who booked gets a full refund automatically.';
  }

  @override
  String get eventAboutTabOnlineEvent => 'Online event';

  @override
  String eventAboutTabLasts(Object durationLabel) {
    return 'Lasts $durationLabel';
  }

  @override
  String get eventAboutTabTimesAreShownInYour =>
      'Times are shown in your phone\'s time zone.';

  @override
  String get eventAboutTabAddToCalendar => 'Add to calendar';

  @override
  String get eventAboutTabDirections => 'Directions';

  @override
  String get eventAboutTabCopyAddress => 'Copy address';

  @override
  String get eventAboutTabAddressCopied => 'Address copied.';

  @override
  String get eventAboutTabAgenda => 'Agenda';

  @override
  String get eventAboutTabSpeakers => 'Speakers';

  @override
  String get eventAboutTabRefunds => 'Refunds';

  @override
  String get eventAboutTabTheFullTicketPrice => 'the full ticket price';

  @override
  String eventAboutTabCancelByToGetBack(Object date, Object value) {
    return 'Cancel by $date to get $value back.';
  }

  @override
  String get eventAboutTabYouMayAlsoLike => 'You may also like';

  @override
  String eventAboutTabTheLinkOpens30Minutes(Object time) {
    return 'The link opens 30 minutes before the start, at $time.';
  }

  @override
  String get eventAboutTabYoureGoingJoinFromHere =>
      'You\'re going. Join from here when it starts.';

  @override
  String get eventAboutTabJoin => 'Join';

  @override
  String get eventAboutTabRemoveFromMyPlan => 'Remove from my plan';

  @override
  String get eventAboutTabAddToMyPlan => 'Add to my plan';

  @override
  String get eventAboutTabReviews => 'Reviews';

  @override
  String get eventAboutTabYouWereThereHowWas => 'You were there. How was it?';

  @override
  String get eventAboutTabNoReviewsYet => 'No reviews yet.';

  @override
  String get eventAboutTabLowestFirst => 'Lowest first';

  @override
  String get eventAboutTabNewestFirst => 'Newest first';

  @override
  String get eventAboutTabWriteAReview => 'Write a review';

  @override
  String get eventAboutTabEditYourReview => 'Edit your review';

  @override
  String get eventAboutTabAttendee => 'Attendee';

  @override
  String get eventAboutTabReportReview => 'Report review';

  @override
  String get eventAboutTabReportThisReview => 'Report this review';

  @override
  String eventAboutTabOutOf5Stars(Object rating) {
    return '$rating out of 5 stars';
  }

  @override
  String get eventAboutTabThanksForTheReview => 'Thanks for the review.';

  @override
  String get eventAboutTabHowWasIt => 'How was it?';

  @override
  String eventAboutTabStars(int i) {
    String _temp0 = intl.Intl.pluralLogic(
      i,
      locale: localeName,
      other: '$i stars',
      one: '$i star',
    );
    return '$_temp0';
  }

  @override
  String get eventAboutTabWhatShouldOthersKnowOptional =>
      'What should others know? (optional)';

  @override
  String get eventAboutTabPostReview => 'Post review';

  @override
  String get eventCardOnline => 'Online';

  @override
  String eventCardText(Object title, Object date, Object priceLabel) {
    return '$title, $date, $priceLabel';
  }

  @override
  String get eventCardSeeAll => 'See all';

  @override
  String eventCardSeeAll2(Object title) {
    return 'See all, $title';
  }

  @override
  String get eventCardCancelled => 'Cancelled';

  @override
  String get eventCardEnded => 'Ended';

  @override
  String get eventCardSoldOut => 'Sold out';

  @override
  String get eventCardBookingClosed => 'Booking closed';

  @override
  String get eventCardOnSaleSoon => 'On sale soon';

  @override
  String get eventCardFree => 'Free';

  @override
  String get eventCardFromFree => 'From free';

  @override
  String eventCardFrom(Object amount) {
    return 'From $amount';
  }

  @override
  String get eventCardHappeningNow => 'Happening now';

  @override
  String eventCardOnlyTicketsLeft(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText tickets',
      one: '$countText ticket',
    );
    return 'Only $_temp0 left';
  }

  @override
  String get eventCardNew => 'New';

  @override
  String get eventCardRemoveFromSaved => 'Remove from saved';

  @override
  String get eventCardSaveEvent => 'Save event';

  @override
  String get eventCommunityTabsTheOrganizerTurnedOffThe =>
      'The organizer turned off the attendee list';

  @override
  String eventCommunityTabsNameOrWhatTheyDo(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText people',
      one: '$countText person',
    );
    return 'Name or what they do · $_temp0';
  }

  @override
  String get eventCommunityTabsNobodyMatchesThat => 'Nobody matches that';

  @override
  String get eventCommunityTabsNobodyElseIsVisibleYet =>
      'Nobody else is visible yet';

  @override
  String get eventCommunityTabsPeopleWhoChooseToBe =>
      'People who choose to be seen show up here.';

  @override
  String get eventCommunityTabsBookATicketToMeet =>
      'Book a ticket to meet other attendees';

  @override
  String get eventCommunityTabsOnceYouHaveATicket =>
      'Once you have a ticket, you can see people who chose to be visible, and choose whether to show yourself.';

  @override
  String get eventCommunityTabsShowMeInTheAttendee =>
      'Show me in the attendee list';

  @override
  String get eventCommunityTabsOthersSeeYourNamePhoto =>
      'Others see your name, photo and headline. Change this any time.';

  @override
  String get eventCommunityTabsNoPostsYet => 'No posts yet';

  @override
  String get eventCommunityTabsSayHelloOrAskWho =>
      'Say hello, or ask who else is coming.';

  @override
  String get eventCommunityTabsTicketHoldersCanPostUpdates =>
      'Ticket holders can post updates here.';

  @override
  String get eventCommunityTabsDeleteThisPost => 'Delete this post?';

  @override
  String get eventCommunityTabsItDisappearsForEveryone =>
      'It disappears for everyone.';

  @override
  String get eventCommunityTabsDelete => 'Delete';

  @override
  String get eventCommunityTabsKeepIt => 'Keep it';

  @override
  String get eventCommunityTabsAttendee => 'Attendee';

  @override
  String get eventCommunityTabsMore => 'More';

  @override
  String get eventCommunityTabsReportThisPost => 'Report this post';

  @override
  String get eventCommunityTabsReport => 'Report';

  @override
  String get eventCommunityTabsShareSomethingWithEveryoneGoing =>
      'Share something with everyone going';

  @override
  String get eventCommunityTabsPost => 'Post';

  @override
  String get eventCommunityTabsBookATicketToJoin =>
      'Book a ticket to join the event chat';

  @override
  String get eventExtrasHappeningNow => 'Happening now';

  @override
  String eventExtrasStarts(Object soon) {
    return 'Starts $soon';
  }

  @override
  String eventExtrasTicketsLeft(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText tickets',
      one: '$countText ticket',
    );
    return '$_temp0 left';
  }

  @override
  String get eventExtrasNew => 'New';

  @override
  String get eventExtrasPickedByBigshor => 'Picked by BIGSHOR';

  @override
  String get eventExtrasEnlargeTheCoverPhoto => 'Enlarge the cover photo';

  @override
  String eventExtrasCoverPhotoOf(Object title) {
    return 'Cover photo of $title';
  }

  @override
  String get eventExtrasThisPhotoCouldntBeLoaded =>
      'This photo couldn\'t be loaded.';

  @override
  String get eventExtrasMeetingAshaAtTheMetro =>
      'Meeting Asha at the metro at 6';

  @override
  String get eventExtrasYourNote => 'Your note';

  @override
  String get eventExtrasEverything => 'Everything';

  @override
  String eventExtrasMyPlan(Object count) {
    return 'My plan · $count';
  }

  @override
  String eventExtrasStarsReviews(Object value, int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText reviews',
      one: '$countText review',
    );
    return '$value stars: $_temp0';
  }

  @override
  String get eventExtrasLanguage => 'Language';

  @override
  String get eventExtrasAge => 'Age';

  @override
  String eventExtrasAndOver(Object? minAge) {
    return '$minAge and over';
  }

  @override
  String get eventExtrasDoors => 'Doors';

  @override
  String eventExtrasMinBeforeTheStart(Object? doorsOpenMinutes) {
    return '$doorsOpenMinutes min before the start';
  }

  @override
  String get eventExtrasBring => 'Bring';

  @override
  String get eventExtrasWear => 'Wear';

  @override
  String get eventExtrasFoodAndDrink => 'Food and drink';

  @override
  String get eventExtrasParking => 'Parking';

  @override
  String get eventExtrasGettingThere => 'Getting there';

  @override
  String get eventExtrasAccessibility => 'Accessibility';

  @override
  String get eventExtrasHouseRules => 'House rules';

  @override
  String get eventExtrasGoodToKnow => 'Good to know';

  @override
  String get eventExtrasCommonQuestions => 'Common questions';

  @override
  String get eventExtrasHostedBy => 'Hosted by';

  @override
  String eventExtrasOutOf5(Object? organizerRating) {
    return '$organizerRating out of 5';
  }

  @override
  String eventExtrasFollowers(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText followers',
      one: '$countText follower',
    );
    return '$_temp0';
  }

  @override
  String get eventExtrasNoOtherEventsRightNow => 'No other events right now';

  @override
  String eventExtrasMoreEventsComingUp(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText more events',
      one: '$countText more event',
    );
    return '$_temp0 coming up';
  }

  @override
  String eventExtrasYouDontFollowAnyMore(Object name) {
    return 'You don\'t follow $name any more.';
  }

  @override
  String eventExtrasYouHearAboutNewEvents(Object name) {
    return 'You hear about new events from $name.';
  }

  @override
  String get eventExtrasFollowing => 'Following';

  @override
  String get eventExtrasFollow => 'Follow';

  @override
  String get eventExtrasQuestions => 'Questions';

  @override
  String get eventExtrasNobodyHasAskedAnythingYet =>
      'Nobody has asked anything yet.';

  @override
  String eventExtrasAskedByWaitingForAn(Object? askedBy) {
    return 'Asked by $askedBy · waiting for an answer';
  }

  @override
  String eventExtrasAnswer(Object? answer) {
    return 'Answer: $answer';
  }

  @override
  String eventExtrasWantToKnowThisToo(Object? value) {
    return '$value want to know this too';
  }

  @override
  String get eventExtrasAskTheOrganizer => 'Ask the organizer';

  @override
  String get eventExtrasQuestionSentYoureToldWhen =>
      'Question sent. You\'re told when it is answered.';

  @override
  String get eventExtrasEveryoneLookingAtThisEvent =>
      'Everyone looking at this event can see your question and your first name.';

  @override
  String get eventExtrasIsThereStepFreeEntry => 'Is there step-free entry?';

  @override
  String get eventExtrasSendQuestion => 'Send question';

  @override
  String get eventExtrasBeforeYouGo => 'Before you go';

  @override
  String eventExtrasHandyToBring(Object name) {
    return 'Handy to bring: $name.';
  }

  @override
  String eventExtrasFirstTime(Object firstTime) {
    return 'First time? $firstTime';
  }

  @override
  String get eventExtrasSafetyTips => 'Safety tips';

  @override
  String get eventFilterAnyDate => 'Any date';

  @override
  String get eventFilterToday => 'Today';

  @override
  String get eventFilterTomorrow => 'Tomorrow';

  @override
  String get eventFilterThisWeekend => 'This weekend';

  @override
  String get eventFilterNext7Days => 'Next 7 days';

  @override
  String get eventFilterThisMonth => 'This month';

  @override
  String get eventFilterChooseDates => 'Choose dates';

  @override
  String get eventFilterMorning => 'Morning';

  @override
  String get eventFilterAfternoon => 'Afternoon';

  @override
  String get eventFilterEvening => 'Evening';

  @override
  String get eventFilterSoonestFirst => 'Soonest first';

  @override
  String get eventFilterLowestPrice => 'Lowest price';

  @override
  String get eventFilterHighestPrice => 'Highest price';

  @override
  String get eventFilterNewlyAdded => 'Newly added';

  @override
  String get eventFilterThisWeek => 'This week';

  @override
  String get eventFilterLater => 'Later';

  @override
  String get eventWeCouldntFindThisEvent => 'We couldn\'t find this event';

  @override
  String get eventItMayHaveBeenRemoved =>
      'It may have been removed, or the link is wrong.';

  @override
  String get eventFindEvents => 'Find events';

  @override
  String get eventLinkCopied => 'Link copied.';

  @override
  String get eventReportThisEvent => 'Report this event';

  @override
  String get eventShare => 'Share';

  @override
  String get eventMore => 'More';

  @override
  String get eventCopyLink => 'Copy link';

  @override
  String get eventAddToCalendar => 'Add to calendar';

  @override
  String get eventPrivateNote => 'Private note';

  @override
  String get eventReportEvent => 'Report event';

  @override
  String get eventOnlineEvent => 'Online event';

  @override
  String eventBy(Object? organizerName) {
    return 'by $organizerName';
  }

  @override
  String get eventAbout => 'About';

  @override
  String get eventTickets => 'Tickets';

  @override
  String get eventPeople => 'People';

  @override
  String get eventFeed => 'Feed';

  @override
  String get eventChat => 'Chat';

  @override
  String get eventYoureGoing => 'You\'re going';

  @override
  String get eventYourTicketsAreInThe => 'Your tickets are in the wallet';

  @override
  String eventOnlyTicketsLeft(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText tickets',
      one: '$countText ticket',
    );
    return 'Only $_temp0 left';
  }

  @override
  String get eventCancelled => 'Cancelled';

  @override
  String get eventEveryoneWhoBookedGetsA =>
      'Everyone who booked gets a full refund';

  @override
  String get eventThisEventHasEnded => 'This event has ended';

  @override
  String get eventSoldOut => 'Sold out';

  @override
  String get eventSaveItInCaseTickets => 'Save it in case tickets come back';

  @override
  String get eventBookingClosed => 'Booking closed';

  @override
  String get eventTicketSalesHaveEnded => 'Ticket sales have ended';

  @override
  String get eventOnSaleSoon => 'On sale soon';

  @override
  String eventFrom(Object date) {
    return 'From $date';
  }

  @override
  String get eventMyTickets => 'My tickets';

  @override
  String get eventBook => 'Book';

  @override
  String eventTo(Object amount, Object amount2) {
    return '$amount to $amount2';
  }

  @override
  String eventBookingCloses(Object date) {
    return 'Booking closes $date';
  }

  @override
  String get eventPlusABookingFee => 'Plus a booking fee';

  @override
  String get eventNoBookingFee => 'No booking fee';

  @override
  String eventTicketsTabSoldOut(Object price) {
    return '$price · Sold out';
  }

  @override
  String eventTicketsTabOnSale(Object price, Object date) {
    return '$price · On sale $date';
  }

  @override
  String eventTicketsTabSalesClosed(Object price) {
    return '$price · Sales closed';
  }

  @override
  String eventTicketsTabOnlyLeft(Object remaining) {
    return 'Only $remaining left';
  }

  @override
  String eventTicketsTabUntil(Object date) {
    return 'until $date';
  }

  @override
  String get eventTicketsTabNoTicketsYet => 'No tickets yet';

  @override
  String get eventTicketsTabTheOrganizerHasntAddedTickets =>
      'The organizer hasn\'t added tickets.';

  @override
  String eventTicketsTabIsTheMostForOne(Object maxPerOrder) {
    return '$maxPerOrder is the most for one order';
  }

  @override
  String eventTicketsTabRemoveOne(Object name) {
    return 'Remove one $name';
  }

  @override
  String eventTicketsTabAddOne(Object name) {
    return 'Add one $name';
  }

  @override
  String get eventTicketsTabChooseTickets => 'Choose tickets';

  @override
  String eventTicketsTabContinue(Object amount) {
    return 'Continue · $amount';
  }

  @override
  String get exploreExplore => 'Explore';

  @override
  String get exploreShowBigCards => 'Show big cards';

  @override
  String get exploreShowACompactList => 'Show a compact list';

  @override
  String get exploreComedyStartupsTrekking => 'Comedy, startups, trekking…';

  @override
  String get exploreClearSearch => 'Clear search';

  @override
  String get exploreRecentSearches => 'Recent searches';

  @override
  String get exploreClear => 'Clear';

  @override
  String exploreRemove(Object q) {
    return 'Remove $q';
  }

  @override
  String get exploreTry => 'Try';

  @override
  String get exploreRemoveThisSavedSearch => 'Remove this saved search';

  @override
  String exploreEvents(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText events',
      one: '$countText event',
    );
    return '$_temp0';
  }

  @override
  String get exploreSaveThisSearch => 'Save this search';

  @override
  String get exploreSearchSavedOnThisPhone => 'Search saved on this phone.';

  @override
  String get exploreNoMatchingEvents => 'No matching events';

  @override
  String exploreYouHaveFiltersOnRemove(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText filters',
      one: '$countText filter',
    );
    return 'You have $_temp0 on. Remove one, or try a different word.';
  }

  @override
  String get exploreTryADifferentWord => 'Try a different word.';

  @override
  String get exploreShowAllEvents => 'Show all events';

  @override
  String get exploreNoUpcomingEventsYet => 'No upcoming events yet';

  @override
  String get exploreNewEventsAreAddedEvery =>
      'New events are added every week.';

  @override
  String get exploreLiveMusic => 'Live music';

  @override
  String get exploreStandUp => 'Stand-up';

  @override
  String get explorePottery => 'Pottery';

  @override
  String get exploreStartups => 'Startups';

  @override
  String get exploreFootball => 'Football';

  @override
  String get exploreTrek => 'Trek';

  @override
  String get exploreFood => 'Food';

  @override
  String get exploreOpenMic => 'Open mic';

  @override
  String exploreNewTo(Object name) {
    return 'New to $name?';
  }

  @override
  String get exploreBring => 'Bring';

  @override
  String get exploreFirstTime => 'First time?';

  @override
  String exploreUpTo(Object amount) {
    return 'Up to $amount';
  }

  @override
  String get exploreInPerson => 'In person';

  @override
  String get exploreTicketsLeft => 'Tickets left';

  @override
  String get exploreFilters => 'Filters';

  @override
  String exploreFilters2(Object number) {
    return 'Filters · $number';
  }

  @override
  String exploreFiltersOn(Object number) {
    return 'Filters, $number on';
  }

  @override
  String get exploreSort => 'Sort';

  @override
  String exploreRemove2(Object label) {
    return 'Remove $label';
  }

  @override
  String get exploreFree => 'Free';

  @override
  String get exploreOnline => 'Online';

  @override
  String get filterFreeOnly => 'Free only';

  @override
  String get filterAnyPrice => 'Any price';

  @override
  String filterUpTo(Object amount) {
    return 'Up to $amount';
  }

  @override
  String get filterChooseDates => 'Choose dates';

  @override
  String get filterDone => 'Done';

  @override
  String get filterFilters => 'Filters';

  @override
  String get filterClearAll => 'Clear all';

  @override
  String get filterWhen => 'When';

  @override
  String get filterTimeOfDay => 'Time of day';

  @override
  String get filterPrice => 'Price';

  @override
  String get filterWhere => 'Where';

  @override
  String get filterInPerson => 'In person';

  @override
  String get filterOnline => 'Online';

  @override
  String get filterCategory => 'Category';

  @override
  String get filterOnlyEventsWithTicketsLeft => 'Only events with tickets left';

  @override
  String filterShowEventsFilters(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText filters',
      one: '$countText filter',
    );
    return 'Show events · $_temp0';
  }

  @override
  String get filterShowAllEvents => 'Show all events';

  @override
  String filterTo(Object short, Object short2) {
    return '$short to $short2';
  }

  @override
  String get homeNoUpcomingEventsYet => 'No upcoming events yet';

  @override
  String get homeNewEventsAreAddedEvery =>
      'New events are added every week. Pull down to check again.';

  @override
  String homeNothingInYet(Object? city) {
    return 'Nothing in $city yet';
  }

  @override
  String get homeThereIs1EventIn => 'There is 1 event in another city.';

  @override
  String homeThereAreEventsInOther(Object count) {
    return 'There are $count events in other cities.';
  }

  @override
  String get homeShowAllCities => 'Show all cities';

  @override
  String get homeOnNow => 'On now';

  @override
  String get homeRecentlyViewed => 'Recently viewed';

  @override
  String get homeThisWeekend => 'This weekend';

  @override
  String get homeFreeToJoin => 'Free to join';

  @override
  String get homeFromYourSofa => 'From your sofa';

  @override
  String get homeJustAdded => 'Just added';

  @override
  String get homeComingUp => 'Coming up';

  @override
  String get homeHappeningNearYou => 'Happening near you';

  @override
  String homeSeeAllEvents(Object count) {
    return 'See all $count events';
  }

  @override
  String get homeBigshorNews => 'BIGSHOR News';

  @override
  String get homeHappeningNow => 'Happening now';

  @override
  String homeStarts(Object when, Object date) {
    return 'Starts $when · $date';
  }

  @override
  String get homeToday => 'Today';

  @override
  String get homeTomorrow => 'Tomorrow';

  @override
  String get homeFree => 'Free';

  @override
  String get homeOnline => 'Online';

  @override
  String homeGoingOutIn(Object name) {
    return 'Going out in $name';
  }

  @override
  String get homeGoodMorning => 'Good morning';

  @override
  String get homeGoodAfternoon => 'Good afternoon';

  @override
  String get homeGoodEvening => 'Good evening';

  @override
  String get homeSavedEvents => 'Saved events';

  @override
  String get homeNotifications => 'Notifications';

  @override
  String homeNotificationsUnread(Object unread) {
    return 'Notifications, $unread unread';
  }

  @override
  String homeText(Object greeting, Object name) {
    return '$greeting, $name';
  }

  @override
  String get homeSearchEvents => 'Search events';

  @override
  String get homeComedyGigsMeetups => 'Comedy, gigs, meetups…';

  @override
  String get homeChooseACity => 'Choose a city';

  @override
  String get homeAllCities => 'All cities';

  @override
  String homeFrom(Object amount) {
    return 'from $amount';
  }

  @override
  String get savedSoonest => 'Soonest';

  @override
  String get savedCheapest => 'Cheapest';

  @override
  String get savedEventsIWantToGo => 'Events I want to go to:';

  @override
  String get savedSavedEvents => 'Saved events';

  @override
  String get savedShareThisList => 'Share this list';

  @override
  String get savedNothingSavedYet => 'Nothing saved yet';

  @override
  String get savedTapTheHeartOnAn =>
      'Tap the heart on an event to keep it here.';

  @override
  String get savedFindEvents => 'Find events';

  @override
  String get savedAlreadyHappened => 'Already happened';

  @override
  String get savedSearchesFree => 'free';

  @override
  String savedSearchesUpTo(Object value) {
    return 'up to ₹$value';
  }

  @override
  String get savedSearchesOnline => 'online';

  @override
  String get savedSearchesInPerson => 'in person';

  @override
  String get savedSearchesWithTicketsLeft => 'with tickets left';

  @override
  String get savedSearchesAllEvents => 'All events';

  @override
  String get helpHelp => 'Help';

  @override
  String get helpRefundQrCodePassword => 'Refund, QR code, password…';

  @override
  String get helpClear => 'Clear';

  @override
  String get helpNoAnswerFound => 'No answer found';

  @override
  String get helpTryOneSimplerWordSuch =>
      'Try one simpler word, such as \"refund\" or \"ticket\".';

  @override
  String get helpTopics => 'Topics';

  @override
  String helpAnswers(Object count) {
    return '$count answers';
  }

  @override
  String get helpAskedMostOften => 'Asked most often';

  @override
  String get helpStayingSafe => 'Staying safe';

  @override
  String get helpSafetyTipsAndHelplines => 'Safety tips and helplines';

  @override
  String get helpCommunityGuidelines => 'Community guidelines';

  @override
  String get helpYourInformation => 'Your information';

  @override
  String get helpWordsWeUse => 'Words we use';

  @override
  String get helpThatAnswerHasMoved => 'That answer has moved';

  @override
  String get helpAllHelp => 'All help';

  @override
  String get helpDidThisHelp => 'Did this help?';

  @override
  String get helpYes => 'Yes';

  @override
  String get helpNo => 'No';

  @override
  String get helpSorryOneOfTheAnswers =>
      'Sorry. One of the answers below may be closer.';

  @override
  String get helpRelated => 'Related';

  @override
  String get helpBigshorWorksBecausePeopleFeel =>
      'BIGSHOR works because people feel fine about meeting each other. These rules apply everywhere: profiles, chats, feeds, reviews and at events.';

  @override
  String helpText(Object value, Object title) {
    return '$value. $title';
  }

  @override
  String get helpBreakARuleAndWe =>
      'Break a rule and we may remove what you posted, limit your account or close it. Serious harm goes straight to closing.';

  @override
  String get helpBeforeYouGo => 'Before you go';

  @override
  String get helpAtTheEvent => 'At the event';

  @override
  String get helpAfterwards => 'Afterwards';

  @override
  String get helpInDangerNowCall => 'In danger now? Call';

  @override
  String helpCall(Object list) {
    return 'Call $list';
  }

  @override
  String helpThisDeviceCantMakeCalls(Object number) {
    return 'This device can\'t make calls. The number is $number.';
  }

  @override
  String get helpThisPageDescribesHowThe =>
      'This page describes how the app works today, in plain words. It isn\'t the privacy policy.';

  @override
  String get helpWhatsNew => 'What\'s new';

  @override
  String helpVersionThisOne(Object value) {
    return 'Version $value, this one';
  }

  @override
  String helpVersion(Object value) {
    return 'Version $value';
  }

  @override
  String get notificationsYourEvent => 'your event';

  @override
  String get notificationsSomeone => 'Someone';

  @override
  String get notificationsBookingConfirmed => 'Booking confirmed';

  @override
  String get notificationsYourTicketsAreReady => 'Your tickets are ready.';

  @override
  String notificationsWasCancelled(Object eventTitle) {
    return '$eventTitle was cancelled';
  }

  @override
  String notificationsYouGetAFullRefund(Object? value) {
    return 'You get a full refund automatically. $value';
  }

  @override
  String notificationsHasChanged(Object eventTitle) {
    return '$eventTitle has changed';
  }

  @override
  String notificationsNewTime(Object date) {
    return 'New time: $date.';
  }

  @override
  String get notificationsThePlaceHasChanged => 'The place has changed.';

  @override
  String get notificationsRefundSent => 'Refund sent';

  @override
  String notificationsIsOnItsWayTo(Object amount) {
    return '$amount is on its way to you.';
  }

  @override
  String notificationsWantsToConnect(Object name) {
    return '$name wants to connect';
  }

  @override
  String notificationsAcceptedYourRequest(Object name) {
    return '$name accepted your request';
  }

  @override
  String get notificationsYouCanMessageEachOther =>
      'You can message each other now.';

  @override
  String get notificationsYourOrganizerPageIsVerified =>
      'Your organizer page is verified';

  @override
  String get notificationsPayoutsAreOn => 'Payouts are on.';

  @override
  String get notificationsYourOrganizerDetailsNeedA =>
      'Your organizer details need a fix';

  @override
  String notificationsIsLive(Object eventTitle) {
    return '$eventTitle is live';
  }

  @override
  String notificationsNeedsChanges(Object eventTitle) {
    return '$eventTitle needs changes';
  }

  @override
  String notificationsNewQuestionAbout(Object eventTitle) {
    return 'New question about $eventTitle';
  }

  @override
  String notificationsYourQuestionAboutWasAnswered(Object eventTitle) {
    return 'Your question about $eventTitle was answered';
  }

  @override
  String notificationsNewEvent(Object eventTitle) {
    return 'New event: $eventTitle';
  }

  @override
  String get notificationsFromAnOrganizerYouFollow =>
      'From an organizer you follow.';

  @override
  String get notificationsNewsFromBigshor => 'News from BIGSHOR';

  @override
  String get notificationsPeople => 'People';

  @override
  String get notificationsHosting => 'Hosting';

  @override
  String get notificationsEvents => 'Events';

  @override
  String get notificationsToday => 'Today';

  @override
  String get notificationsYesterday => 'Yesterday';

  @override
  String get notificationsThisWeek => 'This week';

  @override
  String get notificationsEarlier => 'Earlier';

  @override
  String get notificationsNotifications => 'Notifications';

  @override
  String get notificationsYoureAllCaughtUp => 'You\'re all caught up';

  @override
  String get notificationsBookingsEventChangesAndConnection =>
      'Bookings, event changes and connection requests show up here.';

  @override
  String get eventEditorFlexibleFullRefundUntilA =>
      'Flexible: full refund until a day before';

  @override
  String get eventEditorStandardFullRefundUntil7 =>
      'Standard: full refund until 7 days before, half until a day before';

  @override
  String get eventEditorStrictHalfBackUntil7 =>
      'Strict: half back until 7 days before';

  @override
  String get eventEditorNoRefundsUnlessYouCancel =>
      'No refunds, unless you cancel the event';

  @override
  String get eventEditorNewEvent => 'New event';

  @override
  String get eventEditorEditEvent => 'Edit event';

  @override
  String get eventEditorStarts => 'Starts';

  @override
  String get eventEditorChooseWhenItStartsAnd =>
      'Choose when it starts and ends';

  @override
  String get eventEditorTheEndHasToBe => 'The end has to be after the start';

  @override
  String get eventEditorAddTheLinkPeopleJoin => 'Add the link people join with';

  @override
  String get eventEditorDraftSavedAddTicketsNext =>
      'Draft saved. Add tickets next.';

  @override
  String get eventEditorSaved => 'Saved.';

  @override
  String get eventEditorLeaveWithoutSaving => 'Leave without saving?';

  @override
  String get eventEditorYourChangesWillBeLost => 'Your changes will be lost.';

  @override
  String get eventEditorLeave => 'Leave';

  @override
  String get eventEditorKeepEditing => 'Keep editing';

  @override
  String get eventEditorTitle => 'Title';

  @override
  String get eventEditorPhonesCutTitlesOffAfter =>
      'Phones cut titles off after about 60 letters';

  @override
  String get eventEditorSayWhatItIsSuch =>
      'Say what it is, such as \"Beginner pottery class\"';

  @override
  String get eventEditorUseAtLeast3Letters => 'Use at least 3 letters';

  @override
  String get eventEditorOneLineSummary => 'One-line summary';

  @override
  String get eventEditorShowsOnCardsAndIn =>
      'Shows on cards and in shared links';

  @override
  String get eventEditorCategory => 'Category';

  @override
  String eventEditorPeopleWhoComeToThese(Object expect) {
    return 'People who come to these expect: $expect';
  }

  @override
  String get eventEditorInPerson => 'In person';

  @override
  String get eventEditorOnline => 'Online';

  @override
  String get eventEditorLinkToJoin => 'Link to join';

  @override
  String get eventEditorOnlyTicketHoldersGetIt =>
      'Only ticket holders get it, 30 minutes before the start';

  @override
  String get eventEditorLeaveEmptyToKeepThe =>
      'Leave empty to keep the link you saved';

  @override
  String get eventEditorUseALinkThatStarts =>
      'Use a link that starts with https://';

  @override
  String get eventEditorChooseAVenue => 'Choose a venue';

  @override
  String get eventEditorEnds => 'Ends';

  @override
  String eventEditorLasts(Object durationLabel) {
    return 'Lasts $durationLabel';
  }

  @override
  String get eventEditorStartTheDescriptionFromA =>
      'Start the description from a template:';

  @override
  String get eventEditorDescriptionTemplates => 'Description templates';

  @override
  String get eventEditorDescription => 'Description';

  @override
  String get eventEditorLinkToACoverPhoto => 'Link to a cover photo (optional)';

  @override
  String get eventEditorWithoutOneWeDrawArtwork =>
      'Without one, we draw artwork for your event. Use a photo you may share.';

  @override
  String get eventEditorRefunds => 'Refunds';

  @override
  String get eventEditorSaveDraft => 'Save draft';

  @override
  String get eventEditorSave => 'Save';

  @override
  String get eventEditorOnlyYourTeamCanSee => 'Only your team can see a draft.';

  @override
  String get eventEditorAddAVenue => 'Add a venue';

  @override
  String get eventEditorName => 'Name';

  @override
  String get eventEditorAddress => 'Address';

  @override
  String get eventEditorCity => 'City';

  @override
  String get eventEditorHowManyPeopleFitOptional =>
      'How many people fit (optional)';

  @override
  String get eventEditorStepsLiftsAndToiletsOptional =>
      'Steps, lifts and toilets (optional)';

  @override
  String get eventEditorHelpsPeopleWhoUseA =>
      'Helps people who use a wheelchair decide';

  @override
  String get eventEditorAddVenue => 'Add venue';

  @override
  String get eventEditorBackToTheList => 'Back to the list';

  @override
  String get eventEditorNameOrCity => 'Name or city';

  @override
  String get eventEditorNoVenueWithThatName => 'No venue with that name yet.';

  @override
  String eventEditorText(Object? address, Object? city) {
    return '$address, $city';
  }

  @override
  String eventEditorFits(Object? capacity) {
    return 'Fits $capacity';
  }

  @override
  String get eventEditorAddANewVenue => 'Add a new venue';

  @override
  String get hostEventYourEventIsLive => 'Your event is live.';

  @override
  String get hostEventSentForReviewYoureTold =>
      'Sent for review. You\'re told when it goes live.';

  @override
  String get hostEventEventCancelledTicketHoldersAre =>
      'Event cancelled. Ticket holders are being told.';

  @override
  String get hostEventManageEvent => 'Manage event';

  @override
  String get hostEventOurTeamIsLookingAt =>
      'Our team is looking at it. You can still change it while you wait.';

  @override
  String hostEventCancelled(Object value) {
    return 'Cancelled. $value';
  }

  @override
  String get hostEventReadyToSendForReview => 'Ready to send for review';

  @override
  String get hostEventBeforeYouCanPublish => 'Before you can publish';

  @override
  String get hostEventSendForReview => 'Send for review';

  @override
  String get hostEventMakeItBetter => 'Make it better';

  @override
  String get hostEventManage => 'Manage';

  @override
  String get hostEventEditDetails => 'Edit details';

  @override
  String get hostEventSeeTheEventPage => 'See the event page';

  @override
  String get hostEventShare => 'Share';

  @override
  String get hostEventScanTickets => 'Scan tickets';

  @override
  String get hostEventMessageTicketHolders => 'Message ticket holders';

  @override
  String get hostEventPlanningChecklist => 'Planning checklist';

  @override
  String hostEventOfDone(Object done, Object count) {
    return '$done of $count done';
  }

  @override
  String get hostEventMakeACopy => 'Make a copy';

  @override
  String get hostEventKeepsTheWordsAndSettings =>
      'Keeps the words and settings, without the date or tickets';

  @override
  String get hostEventTickets => 'Tickets';

  @override
  String hostEventOfBooked(Object amount, Object? sold, Object? quantity) {
    return '$amount · $sold of $quantity booked';
  }

  @override
  String get hostEventAddATicketType => 'Add a ticket type';

  @override
  String get hostEventCancelThisEvent => 'Cancel this event';

  @override
  String get hostEventTicketSaved => 'Ticket saved.';

  @override
  String hostEventOfBooked2(Object count, Object count2) {
    return '$count of $count2 booked';
  }

  @override
  String get hostEventTicketsBooked => 'Tickets booked';

  @override
  String get hostEventShareThePageToGet =>
      'Share the page to get your first bookings.';

  @override
  String get hostEventBookingOpensWhenTheEvent =>
      'Booking opens when the event is live.';

  @override
  String hostEventInTicketPricesBeforePromo(Object amount) {
    return '$amount in ticket prices, before promo codes, refunds and fees. Includes tickets on hold.';
  }

  @override
  String get hostEventGiveItAName => 'Give it a name';

  @override
  String get hostEventEnterThePriceInRupees => 'Enter the price in rupees';

  @override
  String get hostEventSayHowManyThereAre => 'Say how many there are';

  @override
  String hostEventAreAlreadyBookedSoIt(Object sold) {
    return '$sold are already booked, so it can\'t be fewer';
  }

  @override
  String get hostEventOneOrderCanHave1 => 'One order can have 1 to 50 tickets';

  @override
  String get hostEventNewTicketType => 'New ticket type';

  @override
  String get hostEventEditTicketType => 'Edit ticket type';

  @override
  String get hostEventGeneral => 'General';

  @override
  String get hostEventEarlyBird => 'Early bird';

  @override
  String get hostEventStudent => 'Student';

  @override
  String get hostEventFreeEntry => 'Free entry';

  @override
  String get hostEventName => 'Name';

  @override
  String get hostEventWhatItIncludesOptional => 'What it includes (optional)';

  @override
  String get hostEventPrice => 'Price';

  @override
  String get hostEventLeaveEmptyForAFree => 'Leave empty for a free ticket';

  @override
  String get hostEventThePriceCantChangeOnce =>
      'The price can\'t change once someone has booked';

  @override
  String get hostEventHowMany => 'How many';

  @override
  String get hostEventMostPerOrder => 'Most per order';

  @override
  String get hostEventOnSaleUntilTheEvent => 'On sale until the event ends';

  @override
  String hostEventOnSaleUntil(Object date) {
    return 'On sale until $date';
  }

  @override
  String get hostEventLastDayOnSale => 'Last day on sale';

  @override
  String get hostEventChange => 'Change';

  @override
  String get hostEventRemoveTheEndDate => 'Remove the end date';

  @override
  String get hostEventSave => 'Save';

  @override
  String hostEventOff(Object amount) {
    return '$amount off';
  }

  @override
  String hostEventUsedTimes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText times',
      one: '$countText time',
    );
    return 'used $_temp0';
  }

  @override
  String hostEventUsedOf(Object used, Object max) {
    return 'used $used of $max';
  }

  @override
  String get hostEventAllUsed => 'all used';

  @override
  String hostEventUntil(Object date) {
    return 'until $date';
  }

  @override
  String get hostEventQuestionsFromGuests => 'Questions from guests';

  @override
  String hostEventFromTapToAnswer(Object? askedBy) {
    return 'From $askedBy. Tap to answer.';
  }

  @override
  String hostEventAnswered(Object? answer) {
    return 'Answered: $answer';
  }

  @override
  String get hostEventHideThisQuestion => 'Hide this question';

  @override
  String get hostEventHideThisQuestion2 => 'Hide this question?';

  @override
  String get hostEventNobodyWillSeeItOn =>
      'Nobody will see it on the event page any more.';

  @override
  String get hostEventHide => 'Hide';

  @override
  String get hostEventKeepIt => 'Keep it';

  @override
  String get hostEventQuestionHidden => 'Question hidden.';

  @override
  String get hostEventYesThereIsParkingBehind =>
      'Yes, there is parking behind the hall.';

  @override
  String get hostEventYourAnswer => 'Your answer';

  @override
  String get hostEventEveryoneLookingAtTheEvent =>
      'Everyone looking at the event can read it.';

  @override
  String get hostEventSendAnswer => 'Send answer';

  @override
  String get hostEventAnswerSent => 'Answer sent.';

  @override
  String get hostEventPromoCodes => 'Promo codes';

  @override
  String get hostEventCodeCopied => 'Code copied.';

  @override
  String get hostEventCodeStopped => 'Code stopped.';

  @override
  String get hostEventStop => 'Stop';

  @override
  String get hostEventAddAPromoCode => 'Add a promo code';

  @override
  String get hostEventCodeAdded => 'Code added.';

  @override
  String get hostEventNewPromoCode => 'New promo code';

  @override
  String get hostEventCode => 'Code';

  @override
  String get hostEventLettersAndNumbersCapitalsDont =>
      'Letters and numbers. Capitals don\'t matter.';

  @override
  String get hostEventPercentOff => 'Percent off';

  @override
  String get hostEventRupeesOff => 'Rupees off';

  @override
  String get hostEventHowMuchOff => 'How much off';

  @override
  String get hostEventHowManyOrdersCanUse =>
      'How many orders can use it (optional)';

  @override
  String get hostEventAddCode => 'Add code';

  @override
  String hostEventRemove(Object what) {
    return 'Remove $what';
  }

  @override
  String get hostEventSpeakersAndAgenda => 'Speakers and agenda';

  @override
  String get hostEventAddASpeakerOrArtist => 'Add a speaker or artist';

  @override
  String get hostEventAddToTheAgenda => 'Add to the agenda';

  @override
  String get hostEventWhatTheyDoOptional => 'What they do (optional)';

  @override
  String get hostEventAboutThemOptional => 'About them (optional)';

  @override
  String get hostEventAdd => 'Add';

  @override
  String get hostEventWhatHappens => 'What happens';

  @override
  String hostEventMin(Object minutes) {
    return '$minutes min';
  }

  @override
  String get hostEventWhereInTheVenueOptional =>
      'Where in the venue (optional)';

  @override
  String hostEventCancel(Object title) {
    return 'Cancel $title?';
  }

  @override
  String get hostEventEveryTicketStopsWorkingAnd =>
      'Every ticket stops working and everyone gets their money back. This can\'t be undone.';

  @override
  String get hostEventReason => 'Reason';

  @override
  String get hostEventTicketHoldersSeeThis => 'Ticket holders see this';

  @override
  String get hostEventIUnderstandThisCantBe =>
      'I understand this can\'t be undone';

  @override
  String get hostEventCancelTheEvent => 'Cancel the event';

  @override
  String get hostMathChooseAStartTimeIn => 'Choose a start time in the future';

  @override
  String get hostMathAddAVenue => 'Add a venue';

  @override
  String get hostMathAddATicketType => 'Add a ticket type';

  @override
  String get hostMathGetVerifiedOrMakeThe =>
      'Get verified, or make the tickets free';

  @override
  String get hostMathShortenTheTitleTo60 =>
      'Shorten the title to 60 letters, so phones show all of it';

  @override
  String get hostMathWriteAOneLineSummary =>
      'Write a one-line summary. It shows on cards and in shared links';

  @override
  String get hostMathSayMoreInTheDescription =>
      'Say more in the description: what happens, who it\'s for, what to bring';

  @override
  String get hostMathReplaceThePartsStillIn =>
      'Replace the parts still in [brackets]';

  @override
  String get hostMathAddACoverPhoto => 'Add a cover photo';

  @override
  String get hostMathPickACategorySoPeople =>
      'Pick a category, so people browsing can find it';

  @override
  String get hostMathUseFourTicketTypesAt =>
      'Use four ticket types at most. More makes people stop and think';

  @override
  String get hostDraft => 'Draft';

  @override
  String get hostInReview => 'In review';

  @override
  String get hostEnded => 'Ended';

  @override
  String get hostLive => 'Live';

  @override
  String get hostCancelled => 'Cancelled';

  @override
  String get hostHostEvents => 'Host events';

  @override
  String get hostNewEvent => 'New event';

  @override
  String get hostRunYourOwnEvent => 'Run your own event';

  @override
  String get hostMakeAnOrganizerPageFirst =>
      'Make an organizer page first. Then add your event, choose the tickets and send it for review.';

  @override
  String get hostMakeAnOrganizerPage => 'Make an organizer page';

  @override
  String get hostYourPages => 'Your pages';

  @override
  String get hostNotVerifiedFreeEventsOnly => 'Not verified: free events only';

  @override
  String get hostMakeAnotherPage => 'Make another page';

  @override
  String get hostPlanningTools => 'Planning tools';

  @override
  String get hostPayoutEstimator => 'Payout estimator';

  @override
  String get hostWhatYouEarnFromA => 'What you earn from a ticket price';

  @override
  String get hostDoorPlanner => 'Door planner';

  @override
  String get hostHowManyPhonesYouNeed => 'How many phones you need to scan';

  @override
  String get hostPlanningChecklist => 'Planning checklist';

  @override
  String hostThingsToDoFromTwo(Object count) {
    return '$count things to do, from two months before to two weeks after';
  }

  @override
  String get hostGuidesForOrganizers => 'Guides for organizers';

  @override
  String get hostYouOwnThis => 'You own this';

  @override
  String get hostYouManageThis => 'You manage this';

  @override
  String get hostYouScanTicketsHere => 'You scan tickets here';

  @override
  String get hostYourEvents => 'Your events';

  @override
  String get hostNoTicketsYet => 'No tickets yet';

  @override
  String hostOfBooked(Object sold, Object capacity) {
    return '$sold of $capacity booked';
  }

  @override
  String get hostJustMe => 'Just me';

  @override
  String get hostCompany => 'Company';

  @override
  String get hostVenue => 'Venue';

  @override
  String get hostCommunityOrClub => 'Community or club';

  @override
  String get hostYourPageIsReady => 'Your page is ready.';

  @override
  String get hostNamePeopleWillSee => 'Name people will see';

  @override
  String get hostAtLeast3Letters => 'At least 3 letters';

  @override
  String hostPageAddress(Object slug) {
    return 'Page address: $slug';
  }

  @override
  String get hostYouCanRunFreeEvents =>
      'You can run free events straight away. Selling tickets needs a verified page, which our team checks by hand.';

  @override
  String get hostMakePage => 'Make page';

  @override
  String get hostToolsPayoutEstimator => 'Payout estimator';

  @override
  String get hostToolsTicketPrice => 'Ticket price';

  @override
  String get hostToolsTicketsSold => 'Tickets sold';

  @override
  String get hostToolsEnterAPriceAndA =>
      'Enter a price and a number of tickets.';

  @override
  String get hostToolsTicketSales => 'Ticket sales';

  @override
  String hostToolsTaxDeductedAtSource(Object percent) {
    return 'Tax deducted at source ($percent)';
  }

  @override
  String get hostToolsYouReceive => 'You receive';

  @override
  String get hostToolsEachBuyerPaysWithThe =>
      'Each buyer pays, with the booking fee';

  @override
  String get hostToolsWhatTheEventCostsYou =>
      'What the event costs you (optional)';

  @override
  String get hostToolsFreeTicketsCantCoverCosts =>
      'Free tickets can\'t cover costs.';

  @override
  String hostToolsTicketsAtThisPriceCover(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText tickets',
      one: '$countText ticket',
    );
    return '$_temp0 at this price cover your costs.';
  }

  @override
  String get hostToolsThisIsAnEstimateRefunds =>
      'This is an estimate. Refunds and promo codes lower it, and fees or taxes can change. Ask your accountant about GST.';

  @override
  String get hostToolsDoorPlanner => 'Door planner';

  @override
  String get hostToolsGuestsYouExpect => 'Guests you expect';

  @override
  String hostToolsMostOfThemArriveWithin(Object number) {
    return 'Most of them arrive within $number minutes';
  }

  @override
  String hostToolsMin(Object number) {
    return '$number min';
  }

  @override
  String hostToolsUsePhonesToScan(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText phones',
      one: '$countText phone',
    );
    return 'Use $_temp0 to scan';
  }

  @override
  String hostToolsWithOnePhoneFewerIt(Object minutesToClear) {
    return ' With one phone fewer it takes $minutesToClear.';
  }

  @override
  String hostToolsTheQueueClearsInAbout(Object minutesToClear, Object value) {
    return 'The queue clears in about $minutesToClear minutes.$value';
  }

  @override
  String get hostToolsThisCountsOnTenPeople =>
      'This counts on ten people a minute for each phone, with tickets open and ready. Bring a power bank for every phone, and put one extra person beside the queue for ticket problems.';

  @override
  String hostToolsDaysBefore(Object days) {
    return '$days days before';
  }

  @override
  String get hostToolsTheDayBefore => 'The day before';

  @override
  String get hostToolsOnTheDay => 'On the day';

  @override
  String hostToolsDaysAfter(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText days',
      one: '$countText day',
    );
    return '$_temp0 after';
  }

  @override
  String get hostToolsPlanningChecklist => 'Planning checklist';

  @override
  String get hostToolsShareTheList => 'Share the list';

  @override
  String get hostToolsEventChecklist => 'Event checklist';

  @override
  String hostToolsOfDone(Object count, Object count2) {
    return '$count of $count2 done';
  }

  @override
  String hostToolsLate(Object value) {
    return '$value late';
  }

  @override
  String get hostToolsChecklistProgress => 'Checklist progress';

  @override
  String get hostToolsLate2 => 'Late';

  @override
  String get scannerWelcomeIn => 'Welcome in';

  @override
  String get scannerAlreadyCheckedIn => 'Already checked in';

  @override
  String get scannerTicketIsForAnotherEvent => 'Ticket is for another event';

  @override
  String get scannerTicketWasCancelled => 'Ticket was cancelled';

  @override
  String get scannerThatCodeIsntCompleteIt =>
      'That code isn\'t complete. It looks like BS-1A2B-3C4D.';

  @override
  String get scannerTwoTicketsShareThatCode =>
      'Two tickets share that code. Scan the QR instead.';

  @override
  String get scannerNotABigshorTicket => 'Not a BIGSHOR ticket';

  @override
  String get scannerTicketNotFound => 'Ticket not found';

  @override
  String scannerNotCheckedIn(Object friendlyError) {
    return 'Not checked in. $friendlyError';
  }

  @override
  String get scannerCloseScanner => 'Close scanner';

  @override
  String get scannerTorch => 'Torch';

  @override
  String get scannerCheckIn => 'Check-in';

  @override
  String scannerOfIn(Object checkedIn, Object total) {
    return '$checkedIn of $total in';
  }

  @override
  String get scanner1AdmittedOnThisDevice => '1 admitted on this device';

  @override
  String scannerAdmittedOnThisDevice(Object admitted) {
    return '$admitted admitted on this device';
  }

  @override
  String get scannerTypeACode => 'Type a code';

  @override
  String get scannerCameraAccessIsOffTurn =>
      'Camera access is off. Turn it on for BIGSHOR in your phone\'s settings, or type ticket codes.';

  @override
  String get scannerTheCameraIsntAvailableYou =>
      'The camera isn\'t available. You can type ticket codes instead.';

  @override
  String get scannerTypeTheTicketCode => 'Type the ticket code';

  @override
  String get scannerCheckIn2 => 'Check in';

  @override
  String get scannerPointTheCameraAtA =>
      'Point the camera at a ticket QR code.';

  @override
  String scannerScanned(Object date) {
    return ' · scanned $date';
  }

  @override
  String get announceSentToEveryoneWithA => 'Sent to everyone with a ticket.';

  @override
  String get announceMessageTicketHolders => 'Message ticket holders';

  @override
  String announceGoesToEveryoneWithA(Object? title) {
    return 'Goes to everyone with a ticket for $title.';
  }

  @override
  String get announceTitle => 'Title';

  @override
  String get announceDoorsOpenAt6 => 'Doors open at 6';

  @override
  String get announceMessage => 'Message';

  @override
  String get announceFillInThePartsIn =>
      'Fill in the parts in [brackets] before you send.';

  @override
  String get announceSend => 'Send';

  @override
  String get editProfileEditProfile => 'Edit profile';

  @override
  String get editProfileLeaveWithoutSaving => 'Leave without saving?';

  @override
  String get editProfileYourChangesWillBeLost => 'Your changes will be lost.';

  @override
  String get editProfileLeave => 'Leave';

  @override
  String get editProfileKeepEditing => 'Keep editing';

  @override
  String get editProfileProfileSaved => 'Profile saved.';

  @override
  String get editProfileFullName => 'Full name';

  @override
  String get editProfileEnterYourName => 'Enter your name';

  @override
  String get editProfileHeadline => 'Headline';

  @override
  String get editProfileFounderBigshor => 'Founder, BIGSHOR';

  @override
  String get editProfileIdeas => 'Ideas';

  @override
  String get editProfileCity => 'City';

  @override
  String get editProfileAboutYou => 'About you';

  @override
  String get editProfileSave => 'Save';

  @override
  String get profileWhoSeesWhat => 'Who sees what';

  @override
  String get profilePrivacy => 'Privacy';

  @override
  String get profileShowMeInAttendeeLists => 'Show me in attendee lists';

  @override
  String get profileYourDefaultForNewEvents =>
      'Your default for new events. You can change it for each event.';

  @override
  String get profileLetPeopleFindMyProfile => 'Let people find my profile';

  @override
  String get profileOffMeansOnlyConnectionsAnd =>
      'Off means only connections and people at your events can open it.';

  @override
  String get profileNewsAndOffers => 'News and offers';

  @override
  String get profileEventTipsFromBigshorBooking =>
      'Event tips from BIGSHOR. Booking updates are always sent.';

  @override
  String get profileOrganizerCheckIn => 'Organizer check-in';

  @override
  String get profileOrganizers => 'Organizers';

  @override
  String get profileHostEvents => 'Host events';

  @override
  String get profileMakeAnEventSellTickets =>
      'Make an event, sell tickets and plan the day';

  @override
  String get profileSignOut => 'Sign out';

  @override
  String get profileMyCode => 'My code';

  @override
  String get profilePreview => 'Preview';

  @override
  String get profileProfile => 'Profile';

  @override
  String get profileSettings => 'Settings';

  @override
  String get profileEdit => 'Edit';

  @override
  String get profileVerified => 'Verified';

  @override
  String get profileMessageTicketHolders => 'Message ticket holders';

  @override
  String get profileTapToAdd => 'Tap to add';

  @override
  String profileAndMore(Object? title, Object value) {
    return '$title and $value more';
  }

  @override
  String profileWhoCanSee(Object? value) {
    return 'Who can see $value';
  }

  @override
  String get profileSectionsPersonal => 'Personal';

  @override
  String get profileSectionsWork => 'Work';

  @override
  String get profileSectionsEducation => 'Education';

  @override
  String get profileSectionsSkills => 'Skills';

  @override
  String get profileSectionsAchievements => 'Achievements';

  @override
  String get profileSectionsEveryone => 'Everyone';

  @override
  String get profileSectionsConnections => 'Connections';

  @override
  String get profileSectionsPeopleAtMyEvents => 'People at my events';

  @override
  String get profileSectionsOnlyMe => 'Only me';

  @override
  String get profileSectionsSomethingAboutYou => 'Something about you';

  @override
  String get profileSectionsLanguagesInterestsOrWhatYou =>
      'Languages, interests, or what you do for fun.';

  @override
  String get profileSectionsJobTitle => 'Job title';

  @override
  String get profileSectionsCompany => 'Company';

  @override
  String get profileSectionsYearsSuchAs2021To => 'Years, such as 2021 to now';

  @override
  String get profileSectionsWhereYouWorkNowAnd =>
      'Where you work now, and before.';

  @override
  String get profileSectionsCourseOrDegree => 'Course or degree';

  @override
  String get profileSectionsSchoolOrCollege => 'School or college';

  @override
  String get profileSectionsYearsSuchAs2016To => 'Years, such as 2016 to 2020';

  @override
  String get profileSectionsWhatYouStudiedAndWhere =>
      'What you studied, and where.';

  @override
  String get profileSectionsSkill => 'Skill';

  @override
  String get profileSectionsWhatPeopleCanComeTo =>
      'What people can come to you for.';

  @override
  String get profileSectionsAchievement => 'Achievement';

  @override
  String get profileSectionsGivenBy => 'Given by';

  @override
  String get profileSectionsYear => 'Year';

  @override
  String get profileSectionsAwardsTalksRacesAnythingYoure =>
      'Awards, talks, races, anything you\'re proud of.';

  @override
  String get profileSectionsNow => 'now';

  @override
  String profileSectionsTo(Object from, Object value) {
    return '$from to $value';
  }

  @override
  String get profileSectionsSection => 'Section';

  @override
  String get profileSectionsAdd => 'Add';

  @override
  String get profileSectionsNothingHereYet => 'Nothing here yet';

  @override
  String profileSectionsRemove(Object? title) {
    return 'Remove $title';
  }

  @override
  String get profileSectionsSave => 'Save';

  @override
  String get profileToolsWriteAHeadline => 'Write a headline';

  @override
  String get profileToolsAddYourCity => 'Add your city';

  @override
  String get profileToolsSaySomethingAboutYou => 'Say something about you';

  @override
  String get profileToolsAddAnInterestOrA => 'Add an interest or a language';

  @override
  String get profileToolsAddYourWorkOrYour => 'Add your work or your studies';

  @override
  String get profileToolsAddASkill => 'Add a skill';

  @override
  String profileToolsYourProfileIsOfDone(Object done, Object count) {
    return 'Your profile is $done of $count done';
  }

  @override
  String get profileToolsProfileProgress => 'Profile progress';

  @override
  String profileToolsNext(Object name) {
    return 'Next: $name';
  }

  @override
  String get profileToolsAnyone => 'Anyone';

  @override
  String get profileToolsPeopleAtMyEvents => 'People at my events';

  @override
  String get profileToolsConnections => 'Connections';

  @override
  String get profileToolsHowOthersSeeYou => 'How others see you';

  @override
  String get profileToolsSetUpYourProfileFirst => 'Set up your profile first';

  @override
  String get profileToolsTheyCantOpenYourProfile =>
      'They can\'t open your profile';

  @override
  String get profileToolsYouTurnedOffLetPeople =>
      'You turned off \"Let people find my profile\".';

  @override
  String get profileToolsNeverShownToAnyoneYour =>
      'Never shown to anyone: your email, phone number and birthday.';

  @override
  String get settingsSignOut => 'Sign out?';

  @override
  String get settingsYourTicketsWontOpenOn =>
      'Your tickets won\'t open on this phone until you sign in again.';

  @override
  String get settingsSignOut2 => 'Sign out';

  @override
  String get settingsStay => 'Stay';

  @override
  String get settingsSettings => 'Settings';

  @override
  String get settingsAppearance => 'Appearance';

  @override
  String get settingsAutomatic => 'Automatic';

  @override
  String get settingsLight => 'Light';

  @override
  String get settingsDark => 'Dark';

  @override
  String get settingsReadingAndMovement => 'Reading and movement';

  @override
  String get settingsTextSize => 'Text size';

  @override
  String get settingsStrongerContrast => 'Stronger contrast';

  @override
  String get settingsBlackAndWhiteTextAnd =>
      'Black and white text, and clearer edges';

  @override
  String get settingsTurnOffAnimations => 'Turn off animations';

  @override
  String get settingsScreensAndButtonsChangeWithout =>
      'Screens and buttons change without moving';

  @override
  String get settings24HourClock => '24-hour clock';

  @override
  String get settingsShows1900InsteadOf => 'Shows 19:00 instead of 7:00 pm';

  @override
  String get settingsOnThisPhone => 'On this phone';

  @override
  String get settingsOpenTheAppOn => 'Open the app on';

  @override
  String get settingsDataSaver => 'Data saver';

  @override
  String get settingsShowsColoursInsteadOfDownloading =>
      'Shows colours instead of downloading pictures';

  @override
  String get settingsVibration => 'Vibration';

  @override
  String get settingsSmallTapsYouCanFeel => 'Small taps you can feel';

  @override
  String get settingsClearSearchesAndRecentlyViewed =>
      'Clear searches and recently viewed';

  @override
  String get settingsYourTicketsAndSavedEvents =>
      'Your tickets and saved events stay';

  @override
  String get settingsClearYourHistory => 'Clear your history?';

  @override
  String get settingsRecentSearchesAndRecentlyViewed =>
      'Recent searches and recently viewed events are removed from this phone.';

  @override
  String get settingsClear => 'Clear';

  @override
  String get settingsKeepIt => 'Keep it';

  @override
  String get settingsHistoryCleared => 'History cleared.';

  @override
  String get settingsAccount => 'Account';

  @override
  String get settingsOrdersAndRefunds => 'Orders and refunds';

  @override
  String get settingsSavedEvents => 'Saved events';

  @override
  String get settingsBlockedPeople => 'Blocked people';

  @override
  String get settingsChangePassword => 'Change password';

  @override
  String get settingsHelpAndAbout => 'Help and about';

  @override
  String get settingsHelp => 'Help';

  @override
  String get settingsSafetyTipsAndHelplines => 'Safety tips and helplines';

  @override
  String get settingsCommunityGuidelines => 'Community guidelines';

  @override
  String get settingsYourInformation => 'Your information';

  @override
  String get settingsTerms => 'Terms';

  @override
  String get settingsPrivacyPolicy => 'Privacy policy';

  @override
  String get settingsWhatsNew => 'What\'s new';

  @override
  String get settingsOpenSourceLicences => 'Open-source licences';

  @override
  String get settingsDeleteAccount => 'Delete account';

  @override
  String settingsBigshor(Object version, Object name) {
    return 'BIGSHOR $version, $name';
  }

  @override
  String get settingsVersionCopied => 'Version copied.';

  @override
  String get settingsPasswordChanged => 'Password changed.';

  @override
  String get settingsNewPassword => 'New password';

  @override
  String get settingsAtLeast10Characters => 'At least 10 characters';

  @override
  String get settingsShowPassword => 'Show password';

  @override
  String get settingsHidePassword => 'Hide password';

  @override
  String get settingsTypeItAgain => 'Type it again';

  @override
  String get settingsSavePassword => 'Save password';

  @override
  String get settingsDeleteYourAccount => 'Delete your account?';

  @override
  String get settingsYourProfileConnectionsPostsAnd =>
      'Your profile, connections, posts and messages are removed for good. This can\'t be undone.\n\nWe keep a record of payments, without your profile, because tax law asks for it.';

  @override
  String settingsTypeToConfirm(Object username) {
    return 'Type $username to confirm';
  }

  @override
  String settingsIsUnblockedYouArentConnected(Object? fullName) {
    return '$fullName is unblocked. You aren\'t connected any more.';
  }

  @override
  String get settingsYouHaventBlockedAnyone => 'You haven\'t blocked anyone';

  @override
  String settingsBlocked(Object? username, Object when) {
    return '@$username · blocked $when';
  }

  @override
  String get settingsUnblock => 'Unblock';

  @override
  String get ordersPaid => 'Paid';

  @override
  String get ordersRefunded => 'Refunded';

  @override
  String get ordersPartRefunded => 'Part refunded';

  @override
  String get ordersRefundOnItsWay => 'Refund on its way';

  @override
  String get ordersNotCompleted => 'Not completed';

  @override
  String get ordersSentToYourBankOr =>
      'Sent to your bank or UPI. It can take 5 to 7 working days to show.';

  @override
  String get ordersDelayedWereRetryingAndSupport =>
      'Delayed. We\'re retrying, and support can help.';

  @override
  String get ordersBeingProcessed => 'Being processed.';

  @override
  String ordersOrder(Object toUpperCase) {
    return 'Order $toUpperCase';
  }

  @override
  String ordersPaid2(Object date) {
    return 'Paid $date';
  }

  @override
  String get ordersEvent => 'Event';

  @override
  String get ordersTicket => 'Ticket';

  @override
  String ordersDiscount(Object money) {
    return 'Discount: −$money';
  }

  @override
  String ordersBookingFee(Object money) {
    return 'Booking fee: $money';
  }

  @override
  String ordersGstOnFee(Object money) {
    return 'GST on fee: $money';
  }

  @override
  String ordersTotal(Object money) {
    return 'Total: $money';
  }

  @override
  String ordersRefund(Object money) {
    return 'Refund: $money';
  }

  @override
  String get ordersThisIsAPaymentSummary =>
      'This is a payment summary, not a tax invoice.';

  @override
  String get ordersOrdersAndRefunds => 'Orders and refunds';

  @override
  String get ordersNoOrdersYet => 'No orders yet';

  @override
  String get ordersReceiptsAndRefundsForYour =>
      'Receipts and refunds for your bookings show up here.';

  @override
  String ordersOrdersSpentAfterRefunds(
    int count,
    String countText,
    Object amount,
  ) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText orders',
      one: '$countText order',
    );
    return '$_temp0 · $amount spent after refunds';
  }

  @override
  String get ordersEventOrOrderNumber => 'Event or order number';

  @override
  String ordersWithARefund(Object refunded) {
    return 'With a refund · $refunded';
  }

  @override
  String get ordersNoOrdersMatchThat => 'No orders match that';

  @override
  String get ordersHelpWithRefunds => 'Help with refunds';

  @override
  String get ordersDiscount2 => 'Discount';

  @override
  String get ordersBookingFee2 => 'Booking fee';

  @override
  String get ordersGstOnFee2 => 'GST on fee';

  @override
  String get ordersTotal2 => 'Total';

  @override
  String ordersRefund2(Object amount) {
    return 'Refund $amount';
  }

  @override
  String ordersOrder2(Object reference) {
    return 'Order $reference';
  }

  @override
  String get ordersCopyTheOrderNumber => 'Copy the order number';

  @override
  String get ordersOrderNumberCopied => 'Order number copied.';

  @override
  String get ordersShareReceipt => 'Share receipt';

  @override
  String ordersBigshorReceipt(Object reference) {
    return 'BIGSHOR receipt $reference';
  }

  @override
  String get ordersSplitTheCost => 'Split the cost';

  @override
  String get ordersTheEvent => 'the event';

  @override
  String get ordersEventPage => 'Event page';

  @override
  String get ticketsHappeningNow => 'Happening now';

  @override
  String get ticketsEnded => 'Ended';

  @override
  String ticketsDoorsInM(Object inMinutes) {
    return 'Doors in ${inMinutes}m';
  }

  @override
  String ticketsDoorsInHM(Object inHours, Object value) {
    return 'Doors in ${inHours}h ${value}m';
  }

  @override
  String get ticketsToday => 'Today';

  @override
  String get ticketsTomorrow => 'Tomorrow';

  @override
  String ticketsInDays(Object days) {
    return 'In $days days';
  }

  @override
  String get ticketsTicket => 'Ticket';

  @override
  String ticketsOf(Object tier, Object number, Object count) {
    return '$tier · $number of $count';
  }

  @override
  String get ticketsEvent => 'Event';

  @override
  String ticketsWithOthers(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText others',
      one: '$countText other',
    );
    return ' with $_temp0';
  }

  @override
  String ticketsImGoingTo(Object title, Object value) {
    return 'I\'m going to $title$value.';
  }

  @override
  String get ticketsTickets => 'Tickets';

  @override
  String get ticketsOrdersAndRefunds => 'Orders and refunds';

  @override
  String get ticketsGettingYourNewTicketsThis =>
      'Getting your new tickets. This takes a few seconds.';

  @override
  String get ticketsYoureOfflineTheseTicketsAre =>
      'You\'re offline. These tickets are saved on this phone and still work.';

  @override
  String get ticketsUpcoming => 'Upcoming';

  @override
  String ticketsUpcoming2(Object upcoming) {
    return 'Upcoming · $upcoming';
  }

  @override
  String get ticketsPast => 'Past';

  @override
  String get ticketsEventVenueOrTicketCode => 'Event, venue or ticket code';

  @override
  String get ticketsNoTicketsMatchThat => 'No tickets match that';

  @override
  String get ticketsNoTicketsYet => 'No tickets yet';

  @override
  String get ticketsTicketsYouBookShowUp =>
      'Tickets you book show up here, and work offline at the venue.';

  @override
  String get ticketsFindEvents => 'Find events';

  @override
  String get ticketsNothingHereYet => 'Nothing here yet';

  @override
  String get ticketsEventsYouveBeenToWill =>
      'Events you\'ve been to will be kept here.';

  @override
  String get ticketsCancelled => 'Cancelled';

  @override
  String get ticketsCheckedIn => 'Checked in';

  @override
  String ticketsText(Object title, Object tierLine, Object when, Object pill) {
    return '$title, $tierLine, $when, $pill';
  }

  @override
  String get ticketsShowQr => 'Show QR';

  @override
  String get ticketsYourTicketIs => 'Your ticket is';

  @override
  String ticketsAllTicketsInThisBooking(Object count) {
    return 'All $count tickets in this booking are';
  }

  @override
  String get ticketsThisBookingCantBeRefunded =>
      'This booking can\'t be refunded now';

  @override
  String get ticketsOk => 'OK';

  @override
  String get ticketsClose => 'Close';

  @override
  String get ticketsCancelThisBooking => 'Cancel this booking?';

  @override
  String ticketsCancelledTheRefundFollowsThe(Object all) {
    return '$all cancelled. The refund follows the event\'s policy, and the booking fee isn\'t refunded.';
  }

  @override
  String ticketsCancelledAndSomeoneElseCan(Object all) {
    return '$all cancelled, and someone else can take the place.';
  }

  @override
  String ticketsCancelledYouGetBackOf(
    Object all,
    Object amount,
    Object percent,
  ) {
    return '$all cancelled. You get back $amount ($percent% of the ticket price). The booking fee isn\'t refunded.';
  }

  @override
  String get ticketsCancelBooking => 'Cancel booking';

  @override
  String get ticketsKeepTickets => 'Keep tickets';

  @override
  String get ticketsBookingCancelled => 'Booking cancelled.';

  @override
  String ticketsBookingCancelledWillBeRefunded(Object amount) {
    return 'Booking cancelled. $amount will be refunded in 5 to 7 working days.';
  }

  @override
  String get ticketsYoureCheckedInEnjoyThe =>
      'You\'re checked in. Enjoy the event!';

  @override
  String get ticketsTicketQrCode => 'Ticket QR code';

  @override
  String ticketsCopyTicketCode(Object ticketCode) {
    return 'Copy ticket code $ticketCode';
  }

  @override
  String get ticketsTicketCodeCopied => 'Ticket code copied.';

  @override
  String get ticketsEachPersonNeedsTheirOwn =>
      'Each person needs their own QR code. Staff can also type the code under it.';

  @override
  String get ticketsShowThisAtTheEntrance =>
      'Show this at the entrance. If it won\'t scan, staff can type the code under it.';

  @override
  String get ticketsEventPagePeopleAndChat => 'Event page, people and chat';

  @override
  String get ticketsFullScreen => 'Full screen';

  @override
  String get ticketsAddToCalendar => 'Add to calendar';

  @override
  String get ticketsTellAFriend => 'Tell a friend';

  @override
  String get ticketsSplitTheCost => 'Split the cost';

  @override
  String get ticketsYourTicket => 'Your ticket';

  @override
  String ticketsTicketOf(Object value, Object count) {
    return 'Ticket $value of $count';
  }

  @override
  String get ticketsTurnYourScreenBrightnessUp =>
      'Turn your screen brightness up if it won\'t scan.';

  @override
  String get ticketsSwipeForTheNextTicket => 'Swipe for the next ticket.';

  @override
  String ticketsYourShareForIsBetween(
    Object title,
    Object amount,
    Object amount2,
    Object people,
  ) {
    return 'Your share for $title is $amount ($amount2 between $people).';
  }

  @override
  String ticketsForTheTicketsWithoutThe(Object amount) {
    return '$amount for the tickets, without the booking fee.';
  }

  @override
  String get ticketsPeopleWithYou => 'People, with you';

  @override
  String get ticketsOneFewer => 'One fewer';

  @override
  String get ticketsOneMore => 'One more';

  @override
  String ticketsEach(Object amount) {
    return '$amount each';
  }

  @override
  String get ticketsSendTheMessage => 'Send the message';

  @override
  String get ticketsBigshorDoesntCollectThisMoney =>
      'BIGSHOR doesn\'t collect this money. Your friends pay you directly.';

  @override
  String get mainThisPartCouldntBeShown =>
      'This part couldn\'t be shown. Go back and try again.';

  @override
  String get mainThisBuildIsNotConnected =>
      'This build is not connected to a server yet.';

  @override
  String get mainSetSupabaseUrlAndSupabase =>
      'Set SUPABASE_URL and SUPABASE_ANON_KEY for the build, then install the new version.';

  @override
  String get errorsYoureOfflineCheckYourConnection =>
      'You\'re offline. Check your connection and try again.';

  @override
  String get errorsThisNeedsAServerUpdate =>
      'This needs a server update that isn\'t live yet. Please try again later.';

  @override
  String get errorsThatAlreadyExists => 'That already exists.';

  @override
  String get errorsOneOfTheAnswersIs =>
      'One of the answers is too long, too short or not allowed. Check it and try again.';

  @override
  String get errorsYouDontHavePermissionTo =>
      'You don\'t have permission to do that.';

  @override
  String get errorsSorryThoseTicketsJustSold =>
      'Sorry, those tickets just sold out.';

  @override
  String get errorsThatPromoCodeIsntValid =>
      'That promo code isn\'t valid for this event.';

  @override
  String get errorsThatsMoreTicketsThanOne =>
      'That\'s more tickets than one order allows.';

  @override
  String get errorsThatOrderIsTooLarge =>
      'That order is too large to pay online. Try fewer tickets.';

  @override
  String get errorsYouHaveSeveralUnpaidBookings =>
      'You have several unpaid bookings open. Finish one, or wait 10 minutes.';

  @override
  String get errorsTicketsArentOnSaleRight =>
      'Tickets aren\'t on sale right now.';

  @override
  String get errorsTicketsForThisArentOn =>
      'Tickets for this aren\'t on sale yet.';

  @override
  String get errorsThisEventHasEnded => 'This event has ended.';

  @override
  String get errorsTheEventHasStartedSo =>
      'The event has started, so this booking can\'t be cancelled any more.';

  @override
  String get errorsYourAccountIsSuspendedContact =>
      'Your account is suspended. Contact support to find out more.';

  @override
  String get errorsYouveSentALotOf =>
      'You\'ve sent a lot of requests today. Try again tomorrow.';

  @override
  String get errorsYoureAlreadyConnectedOrHave =>
      'You\'re already connected or have a request pending.';

  @override
  String get errorsThatNoteIsTooLong =>
      'That note is too long. Keep it under 300 characters.';

  @override
  String get errorsThatsALotInA =>
      'That\'s a lot in a short time. Wait a minute and try again.';

  @override
  String get errorsThisBookingCantBeRefunded =>
      'This booking can\'t be refunded any more under the event\'s policy.';

  @override
  String get errorsThisBookingIsAlreadyCancelled =>
      'This booking is already cancelled or refunded.';

  @override
  String get errorsATicketInThisBooking =>
      'A ticket in this booking was already used, so it can\'t be cancelled.';

  @override
  String get errorsPaymentsAreHavingTroublePlease =>
      'Payments are having trouble. Please try again in a minute.';

  @override
  String get errorsYouHaveTicketsForAn =>
      'You have tickets for an upcoming event. Cancel them, or wait until it\'s over.';

  @override
  String get errorsYouOwnAnOrganizerPage =>
      'You own an organizer page. Hand it to someone else first, or contact support.';

  @override
  String get errorsAdminAccountsCantBeDeleted =>
      'Admin accounts can\'t be deleted from the app.';

  @override
  String get errorsAPollNeedsAQuestion =>
      'A poll needs a question and 2 to 6 different answers.';

  @override
  String get errorsThisPollHasClosed => 'This poll has closed.';

  @override
  String get errorsTicketsAreAvailableRightNow =>
      'Tickets are available right now, so there\'s no need to wait.';

  @override
  String get errorsNobodyHasThatUsernameCheck =>
      'Nobody has that username. Check the spelling.';

  @override
  String get errorsAnOrganizerPageNeedsAt =>
      'An organizer page needs at least one owner. Make someone else an owner first.';

  @override
  String get errorsPickARoleFromThe => 'Pick a role from the list.';

  @override
  String get errorsTheStartTimeHasAlready =>
      'The start time has already passed. Choose a later one.';

  @override
  String get errorsAddAVenueOrMake =>
      'Add a venue, or make this an online event.';

  @override
  String get errorsAddAtLeastOneTicket =>
      'Add at least one ticket type first. It can be free.';

  @override
  String get errorsPaidTicketsNeedAVerified =>
      'Paid tickets need a verified organizer. Contact support to verify, or make the tickets free.';

  @override
  String get errorsThisEventWasAlreadySent =>
      'This event was already sent for review.';

  @override
  String get errorsThatPageAddressIsTaken =>
      'That page address is taken. Try another.';

  @override
  String get errorsYouArentOnThisEvents => 'You aren\'t on this event\'s team.';

  @override
  String get errorsPleaseSignInAgain => 'Please sign in again.';

  @override
  String get errorsYouCantDoThat => 'You can\'t do that.';

  @override
  String get errorsWeCouldntFindThatIt =>
      'We couldn\'t find that. It may have been removed.';

  @override
  String get errorsSomethingWentWrongPleaseTry =>
      'Something went wrong. Please try again.';

  @override
  String get errorsWrongUsernameOrPassword => 'Wrong username or password';

  @override
  String get errorsThatCodeIsWrongOr =>
      'That code is wrong or has expired. Check it, or send a new one.';

  @override
  String get errorsTooManyTriesWaitA =>
      'Too many tries. Wait a minute, then try again.';

  @override
  String get errorsChooseAPasswordYouHavent =>
      'Choose a password you haven\'t used before.';

  @override
  String get errorsThatPasswordIsTooEasy =>
      'That password is too easy to guess. Try a longer one.';

  @override
  String get errorsPhoneCodesArentAvailableYet =>
      'Phone codes aren\'t available yet. Use your email or username.';

  @override
  String get errorsCouldntSignYouInPlease =>
      'Couldn\'t sign you in. Please try again.';

  @override
  String get formatFree => 'Free';

  @override
  String formatTo(Object date, Object value) {
    return '$date to $value';
  }

  @override
  String get formatJustNow => 'Just now';

  @override
  String formatMinAgo(Object inMinutes) {
    return '$inMinutes min ago';
  }

  @override
  String formatHAgo(Object inHours) {
    return '$inHours h ago';
  }

  @override
  String get formatYesterday => 'Yesterday';

  @override
  String get formatToday => 'Today';

  @override
  String get formatTicketsForThisEventCant =>
      'Tickets for this event can\'t be refunded, unless the event is cancelled.';

  @override
  String get formatFullRefund => 'Full refund';

  @override
  String formatUpToTheStart(Object value, Object before) {
    return '$value up to $before the start';
  }

  @override
  String get formatNoRefundAfterThatThe =>
      'No refund after that. The booking fee isn\'t refunded.';

  @override
  String get formatIfTheEventIsCancelled =>
      'If the event is cancelled, you get everything back.';

  @override
  String get formatRightBefore => 'right before';

  @override
  String get format1HourBefore => '1 hour before';

  @override
  String formatHoursBefore(Object hours) {
    return '$hours hours before';
  }

  @override
  String get format1DayBefore => '1 day before';

  @override
  String formatDaysBefore(Object value) {
    return '$value days before';
  }

  @override
  String get formatUse3To30Letters =>
      'Use 3 to 30 letters, numbers, dots or underscores';

  @override
  String get formatUseAtLeast10Characters => 'Use at least 10 characters';

  @override
  String get formatTheTwoPasswordsDontMatch => 'The two passwords don\'t match';

  @override
  String get formatInLessThanAMinute => 'in less than a minute';

  @override
  String formatInMin(Object inMinutes) {
    return 'in $inMinutes min';
  }

  @override
  String formatInHours(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText hours',
      one: '$countText hour',
    );
    return 'in $_temp0';
  }

  @override
  String get formatTomorrow => 'tomorrow';

  @override
  String formatInDays(Object days) {
    return 'in $days days';
  }

  @override
  String formatInWeeks(Object value) {
    return 'in $value weeks';
  }

  @override
  String formatInMonths(Object value) {
    return 'in $value months';
  }

  @override
  String formatDays(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText days',
      one: '$countText day',
    );
    return '$_temp0';
  }

  @override
  String formatH(Object hours) {
    return '$hours h';
  }

  @override
  String formatMin(Object minutes) {
    return '$minutes min';
  }

  @override
  String formatCr(Object cut) {
    return '${cut}Cr';
  }

  @override
  String get linksCouldntOpenThatLink => 'Couldn\'t open that link.';

  @override
  String get linksOnline => 'Online';

  @override
  String get linksGoogleCalendar => 'Google Calendar';

  @override
  String get linksCalendarFile => 'Calendar file';

  @override
  String get linksForAppleCalendarOutlookAnd =>
      'For Apple Calendar, Outlook and others';

  @override
  String get prefsNormal => 'Normal';

  @override
  String get prefsLarge => 'Large';

  @override
  String get prefsLarger => 'Larger';

  @override
  String get prefsLargest => 'Largest';

  @override
  String get prefsHome => 'Home';

  @override
  String get prefsExplore => 'Explore';

  @override
  String get prefsTickets => 'Tickets';

  @override
  String get prefsConnect => 'Connect';

  @override
  String get asyncYoureOffline => 'You\'re offline';

  @override
  String get asyncCouldntLoadThis => 'Couldn\'t load this';

  @override
  String get asyncTryAgain => 'Try again';

  @override
  String get linkedTextShowLess => 'Show less';

  @override
  String get linkedTextReadMore => 'Read more';

  @override
  String get notePrivateNote => 'Private note';

  @override
  String get noteOnlyYouCanSeeIt =>
      'Only you can see it. It stays on this phone.';

  @override
  String get noteSaveNote => 'Save note';

  @override
  String get noteDeleteNote => 'Delete note';

  @override
  String get screenHeaderNotNow => 'Not now';

  @override
  String get suggestionChipsCities => 'Cities';

  @override
  String get eventModelsOnline => 'Online';

  @override
  String get eventFilterAToZ => 'A to Z';

  @override
  String get savedAToZ => 'A to Z';

  @override
  String get connectAToZ => 'A to Z';

  @override
  String get hostEventVip => 'VIP';

  @override
  String hostEventPercentDiscount(Object? percent) {
    return '$percent% off';
  }

  @override
  String hostToolsBigshorFee(Object percent) {
    return 'BIGSHOR fee ($percent)';
  }

  @override
  String get scannerValid => 'VALID';

  @override
  String get scannerNotAdmitted => 'NOT ADMITTED';

  @override
  String get ordersReceiptHeading => 'BIGSHOR receipt';

  @override
  String formatPercentRefund(int percent) {
    return '$percent% refund';
  }

  @override
  String get commentsSendComment => 'Send comment';

  @override
  String get commentsWriteAComment => 'Write a comment';

  @override
  String get commentsReportThisComment => 'Report this comment';

  @override
  String get commentsDeleteMyComment => 'Delete my comment';

  @override
  String get commentsBeTheFirstToReply => 'Be the first to reply.';

  @override
  String get commentsNoCommentsYet => 'No comments yet';

  @override
  String get commentsComments => 'Comments';

  @override
  String get commentsKeepIt => 'Keep it';

  @override
  String get commentsDelete => 'Delete';

  @override
  String get commentsItDisappearsForEveryone => 'It disappears for everyone.';

  @override
  String get commentsDeleteThisComment => 'Delete this comment?';

  @override
  String get eventTogetherTheOrganizer => 'the organizer';

  @override
  String eventTogetherReplyFrom(Object organizer) {
    return 'Reply from $organizer';
  }

  @override
  String get eventTogetherSendInPrivate => 'Send in private';

  @override
  String get eventTogetherWhatShouldChange => 'What should change?';

  @override
  String get eventTogetherWhatWasBest => 'What was best?';

  @override
  String get eventTogether10Definitely => '10: definitely';

  @override
  String get eventTogether0No => '0: no';

  @override
  String eventTogetherOutOf10(Object score) {
    return '$score out of 10';
  }

  @override
  String get eventTogetherWouldYouTellAFriendTo =>
      'Would you tell a friend to come next time?';

  @override
  String get eventTogetherPrivateFeedback => 'Private feedback';

  @override
  String get eventTogetherThankYouTheOrganizerSeesThis =>
      'Thank you. The organizer sees this without your name.';

  @override
  String get eventTogetherThreeQuickQuestionsYourNameIsnt =>
      'Three quick questions. Your name isn\'t shown.';

  @override
  String get eventTogetherTellTheOrganizerInPrivate =>
      'Tell the organizer in private';

  @override
  String get eventTogetherYoureOnTheListWellTell =>
      'You\'re on the list. We\'ll tell you when a ticket is free.';

  @override
  String get eventTogetherYoureOffTheWaitingList =>
      'You\'re off the waiting list.';

  @override
  String get eventTogetherJoinTheWaitingList => 'Join the waiting list';

  @override
  String get eventTogetherLeaveTheWaitingList => 'Leave the waiting list';

  @override
  String get eventTogetherJoinTheWaitingListItsFree =>
      'Join the waiting list. It\'s free, and you can leave at any time.';

  @override
  String get eventTogetherWeTellYouWhenATicket =>
      'We tell you when a ticket is free. It isn\'t held for you, so book quickly.';

  @override
  String get eventTogetherWantToKnowWhenATicket =>
      'Want to know when a ticket comes back?';

  @override
  String get eventTogetherYoureOnTheWaitingList =>
      'You\'re on the waiting list';

  @override
  String eventTogetherPeopleSavedThis(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText people saved this',
      one: '$countText person saved this',
    );
    return '$_temp0';
  }

  @override
  String eventTogetherPeopleGoing(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText people going',
      one: '$countText person going',
    );
    return '$_temp0';
  }

  @override
  String eventTogetherPeopleWent(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText people went',
      one: '$countText person went',
    );
    return '$_temp0';
  }

  @override
  String eventTogetherComments(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText comments',
      one: '$countText comment',
    );
    return '$_temp0';
  }

  @override
  String get eventTogetherComment => 'Comment';

  @override
  String eventTogetherLikesTapToLike(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText likes',
      one: '$countText like',
    );
    return '$_temp0. Tap to like';
  }

  @override
  String eventTogetherLikesYouLikeThis(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText likes',
      one: '$countText like',
    );
    return '$_temp0. You like this';
  }

  @override
  String pollsPercent(Object answer, Object percent) {
    return '$answer, $percent percent';
  }

  @override
  String get pollsCloseThisPoll => 'Close this poll';

  @override
  String get pollsResultsShowAfterYouVote => 'Results show after you vote';

  @override
  String get pollsTapAnotherAnswerToChangeYours =>
      'Tap another answer to change yours';

  @override
  String pollsCloses(Object when) {
    return 'Closes $when';
  }

  @override
  String pollsVotes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText votes',
      one: '$countText vote',
    );
    return '$_temp0';
  }

  @override
  String get pollsClosed => 'Closed';

  @override
  String get eventCommunityTabsOrganizer => 'Organizer';

  @override
  String get eventCommunityTabsPinned => 'Pinned';

  @override
  String get organizerPageUnfollowed => 'Unfollowed.';

  @override
  String organizerPageUnfollow(Object name) {
    return 'Unfollow $name';
  }

  @override
  String organizerPageEventsComingUp(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText events coming up',
      one: '$countText event coming up',
    );
    return '$_temp0';
  }

  @override
  String get organizerPageNothingComingUp => 'Nothing coming up';

  @override
  String get organizerPageFindEvents => 'Find events';

  @override
  String get organizerPageTapFollowOnAnEventOr =>
      'Tap Follow on an event or organizer page. We tell you when they publish something new.';

  @override
  String get organizerPageYouDontFollowAnyoneYet =>
      'You don\'t follow anyone yet';

  @override
  String get organizerPageOrganizersYouFollow => 'Organizers you follow';

  @override
  String get organizerPageNothingOnSaleRightNowFollow =>
      'Nothing on sale right now. Follow them to hear about the next one.';

  @override
  String get organizerPageComingUp => 'Coming up';

  @override
  String organizerPageFromReviewsByPeopleWhoWere(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText reviews',
      one: '$countText review',
    );
    return 'From $_temp0 by people who were there';
  }

  @override
  String organizerPageOutOf5(Object rating) {
    return '$rating out of 5';
  }

  @override
  String get organizerPageNoReviewsYet => 'No reviews yet';

  @override
  String organizerPageFollowers(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText followers',
      one: '$countText follower',
    );
    return '$_temp0';
  }

  @override
  String organizerPageEventsHeld(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText events held',
      one: '$countText event held',
    );
    return '$_temp0';
  }

  @override
  String get organizerPageTheirRecord => 'Their record';

  @override
  String organizerPageOnBIGSHORSince(Object date) {
    return 'On BIGSHOR since $date';
  }

  @override
  String get organizerPageVerifiedOrganizer => 'Verified organizer';

  @override
  String get organizerPageTheyMayHaveLeftBIGSHOR =>
      'They may have left BIGSHOR.';

  @override
  String get organizerPageThisOrganizerIsntAvailable =>
      'This organizer isn\'t available';

  @override
  String get organizerPageReport => 'Report';

  @override
  String get organizerPageShareThisPage => 'Share this page';

  @override
  String organizerPageReport2(Object name) {
    return 'Report $name';
  }

  @override
  String organizerPageOnBIGSHOR(Object name, Object link) {
    return '$name on BIGSHOR: $link';
  }

  @override
  String get organizerPageMore => 'More';

  @override
  String get organizerPageFollow => 'Follow';

  @override
  String get organizerPageFollowing => 'Following';

  @override
  String get goingOutWaitingForAnAnswer => 'Waiting for an answer';

  @override
  String get goingOutClosed => 'Closed';

  @override
  String goingOutBIGSHOR(Object reply) {
    return 'BIGSHOR: $reply';
  }

  @override
  String get goingOutWhatYouAskedBefore => 'What you asked before';

  @override
  String goingOutWeAddYourAppVersionSo(Object version) {
    return 'We add your app version ($version) so we can find the problem.';
  }

  @override
  String get goingOutSend => 'Send';

  @override
  String get goingOutLeaveOutCodesAndCardNumbers =>
      'Leave out codes and card numbers. We never need them.';

  @override
  String get goingOutDontSendPasswordsCardNumbersOr =>
      'Don\'t send passwords, card numbers or codes.';

  @override
  String get goingOutWhatHappened => 'What happened?';

  @override
  String get goingOutNoneOfThese => 'None of these';

  @override
  String get goingOutWhichOrder => 'Which order?';

  @override
  String get goingOutWhatsItAbout => 'What\'s it about?';

  @override
  String get goingOutCall => 'Call';

  @override
  String get goingOutInDangerRightNowDontWait =>
      'In danger right now? Don\'t wait for us. Call 112.';

  @override
  String get goingOutContactUs => 'Contact us';

  @override
  String get goingOutAccountHelp => 'Account help';

  @override
  String get goingOutCantSignInTheHelpPages =>
      'Can\'t sign in? The help pages about your account may have the answer.';

  @override
  String get goingOutSignInToWriteToUs => 'Sign in to write to us';

  @override
  String get goingOutSentTheAnswerShowsUpOn =>
      'Sent. The answer shows up on this page and in your notifications.';

  @override
  String get goingOutSomethingElse => 'Something else';

  @override
  String get goingOutSomethingIsBroken => 'Something is broken';

  @override
  String get goingOutHostingEvents => 'Hosting events';

  @override
  String get goingOutSafety => 'Safety';

  @override
  String get goingOutMyAccount => 'My account';

  @override
  String get goingOutARefund => 'A refund';

  @override
  String get goingOutABookingOrTicket => 'A booking or ticket';

  @override
  String get goingOutInDangerCall112First => 'In danger? Call 112 first.';

  @override
  String get goingOutWhatToDoIf => 'What to do if';

  @override
  String goingOutEventsIn(Object city) {
    return 'Events in $city';
  }

  @override
  String get goingOutWeather => 'Weather';

  @override
  String get goingOutGettingAround => 'Getting around';

  @override
  String get goingOutNoGuideForThatCityYet => 'No guide for that city yet';

  @override
  String get goingOutFindACity => 'Find a city';

  @override
  String get goingOutCityGuides => 'City guides';

  @override
  String get goingOutReadNext => 'Read next';

  @override
  String get goingOutGoingOut => 'Going out';

  @override
  String get goingOutAllGuides => 'All guides';

  @override
  String get goingOutThatGuideIsntHere => 'That guide isn\'t here';

  @override
  String get goingOutGoodManners => 'Good manners';

  @override
  String goingOutMinutesToRead(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText minutes',
      one: '$countText minute',
    );
    return '$_temp0 to read';
  }

  @override
  String get mySave => 'Save';

  @override
  String get myInstagramName => 'Instagram name';

  @override
  String get myLinkedInName => 'LinkedIn name';

  @override
  String get myWebsite => 'Website';

  @override
  String get myProductDesignPublicSpeaking => 'Product design, public speaking';

  @override
  String get myCanHelpWith => 'Can help with';

  @override
  String get myACoFounderATrekkingGroup => 'A co-founder, a trekking group';

  @override
  String get myLookingFor => 'Looking for';

  @override
  String get myFilmPhotographyMovingCities => 'Film photography, moving cities';

  @override
  String get myAskMeAbout => 'Ask me about';

  @override
  String get myHindiKannadaEnglish => 'Hindi, Kannada, English';

  @override
  String get myLanguagesYouSpeak => 'Languages you speak';

  @override
  String get myPronouns => 'Pronouns';

  @override
  String get myAllOfThisIsOptionalPeople =>
      'All of this is optional. People who can open your profile see it.';

  @override
  String get myThatDoesntLookRightCheckIt =>
      'That doesn\'t look right. Check it, or leave it empty.';

  @override
  String get mySaved => 'Saved.';

  @override
  String get myMoreAboutYou => 'More about you';

  @override
  String myConnectionsYouShare(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText connections',
      one: '$countText connection',
    );
    return '$_temp0 you share';
  }

  @override
  String mySharedInterests(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText shared interests',
      one: '$countText shared interest',
    );
    return '$_temp0';
  }

  @override
  String myEventsYouBothKnow(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText events',
      one: '$countText event',
    );
    return '$_temp0 you both know';
  }

  @override
  String get myInCommon => 'In common';

  @override
  String get myMoreAboutThem => 'More about them';

  @override
  String myInstagram(Object name) {
    return 'Instagram: @$name';
  }

  @override
  String myLinkedIn(Object name) {
    return 'LinkedIn: $name';
  }

  @override
  String get mySpeaks => 'Speaks';

  @override
  String get mySaveOrShareTheFile => 'Save or share the file';

  @override
  String get myReadyTheFileHolds => 'Ready. The file holds:';

  @override
  String get myCollectMyData => 'Collect my data';

  @override
  String get myCollecting => 'Collecting…';

  @override
  String get myTheFileIsPrivateOnlyShare =>
      'The file is private. Only share it with someone you trust.';

  @override
  String get myOneFileWithWhatBIGSHORKeeps =>
      'One file with what BIGSHOR keeps about you: your profile, bookings, connections, posts and settings.';

  @override
  String get myDownloadMyData => 'Download my data';

  @override
  String get myBookingsRefundsChangedTimesAndCancelled =>
      'Bookings, refunds, changed times and cancelled events always reach you.';

  @override
  String get myWhenATicketComesBackFor =>
      'When a ticket comes back for a sold-out event.';

  @override
  String get myWaitingLists => 'Waiting lists';

  @override
  String get myWhenTheyPublishANewEvent => 'When they publish a new event.';

  @override
  String get myOrganizersYouFollow => 'Organizers you follow';

  @override
  String get myCommentsAnswersAndConnectionRequests =>
      'Comments, answers and connection requests.';

  @override
  String get myPeople => 'People';

  @override
  String get myTheDayBeforeShortlyBeforeThe =>
      'The day before, shortly before the start, and when a saved event is close.';

  @override
  String get myReminders => 'Reminders';

  @override
  String get myNewsAboutEventsYouHaveA =>
      'News about events you have a ticket for.';

  @override
  String get myMessagesFromOrganizers => 'Messages from organizers';

  @override
  String get myNotifications => 'Notifications';

  @override
  String get myOnlyYouCanSeeThisPage =>
      'Only you can see this page. An event counts once your ticket was scanned at the door.';

  @override
  String get myReviewsYouWrote => 'Reviews you wrote';

  @override
  String get myPeopleYouConnectedWith => 'People you connected with';

  @override
  String get myCitiesYouWentOutIn => 'Cities you went out in';

  @override
  String get myEventsComingUp => 'Events coming up';

  @override
  String get myEventsYouWentTo => 'Events you went to';

  @override
  String get myGoToAnEventAndIt => 'Go to an event and it shows up here.';

  @override
  String get myNothingToCountYet => 'Nothing to count yet';

  @override
  String get myYourNumbers => 'Your numbers';

  @override
  String mySaveInterests(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText interests',
      one: '$countText interest',
    );
    return 'Save $_temp0';
  }

  @override
  String get myNothingMatchesThat => 'Nothing matches that';

  @override
  String get myFindAnInterest => 'Find an interest';

  @override
  String get myPickWhatYouEnjoyWeUse =>
      'Pick what you enjoy. We use it to suggest events, and people you connect with see what you share.';

  @override
  String get myNoInterestsToChooseFromYet => 'No interests to choose from yet';

  @override
  String get myInterests => 'Interests';

  @override
  String get myInterestsSaved => 'Interests saved.';

  @override
  String get toolsHelplines => 'Helplines';

  @override
  String get toolsChange => 'Change';

  @override
  String toolsCall(Object number) {
    return 'Call $number';
  }

  @override
  String get toolsSaveOnThisPhone => 'Save on this phone';

  @override
  String get toolsOnlyOnThisPhoneBIGSHORNever =>
      'Only on this phone. BIGSHOR never sees it, and it is wiped when you sign out.';

  @override
  String get toolsEmergencyCard => 'Emergency card';

  @override
  String get toolsAnythingElseThatHelps => 'Anything else that helps';

  @override
  String get toolsConditionsToKnowAbout => 'Conditions to know about';

  @override
  String get toolsMedicineYouTake => 'Medicine you take';

  @override
  String get toolsAllergies => 'Allergies';

  @override
  String get toolsBloodGroup => 'Blood group';

  @override
  String get toolsSecondPhoneNumber => 'Second phone number';

  @override
  String get toolsSecondPerson => 'Second person';

  @override
  String get toolsTheirPhoneNumber => 'Their phone number';

  @override
  String get toolsWhoToCall => 'Who to call';

  @override
  String get toolsAtTheSameTimeAsAnother => 'At the same time as another event';

  @override
  String get toolsSaved => 'Saved';

  @override
  String get toolsBooked => 'Booked';

  @override
  String get toolsFindEvents => 'Find events';

  @override
  String get toolsEventsYouBookOrSaveShow =>
      'Events you book or save show up here by day.';

  @override
  String get toolsNothingPlannedYet => 'Nothing planned yet';

  @override
  String get toolsMyCalendar => 'My calendar';

  @override
  String get toolsRemoveFromFavourites => 'Remove from favourites';

  @override
  String get toolsYourFavourites => 'Your favourites';

  @override
  String get toolsNextQuestion => 'Next question';

  @override
  String get toolsKeep => 'Keep';

  @override
  String get toolsKept => 'Kept';

  @override
  String get toolsConversationCards => 'Conversation cards';

  @override
  String get toolsStartANewSplit => 'Start a new split';

  @override
  String toolsPaid(Object name, Object amount) {
    return '$name paid $amount';
  }

  @override
  String get toolsCost => 'Cost';

  @override
  String get toolsShareWithTheGroup => 'Share with the group';

  @override
  String toolsInAllSharedEquallyBIGSHOROnly(Object total) {
    return '$total in all, shared equally. BIGSHOR only does the sums and moves no money.';
  }

  @override
  String get toolsYoureAllEven => 'You\'re all even';

  @override
  String get toolsToSettleUp => 'To settle up';

  @override
  String get toolsRemoveThisCost => 'Remove this cost';

  @override
  String get toolsAddThisCost => 'Add this cost';

  @override
  String get toolsAmount => 'Amount';

  @override
  String get toolsDinner => 'Dinner';

  @override
  String get toolsWhatFor => 'What for';

  @override
  String get toolsWhoPaidWhat => 'Who paid what';

  @override
  String get toolsAddAName => 'Add a name';

  @override
  String toolsRemove(Object name) {
    return 'Remove $name';
  }

  @override
  String get toolsWhoWasThere => 'Who was there';

  @override
  String get toolsSplitTheCost => 'Split the cost';

  @override
  String toolsPays(Object from, Object to, Object amount) {
    return '$from pays $to $amount';
  }

  @override
  String get toolsEmptyAllFields => 'Empty all fields';

  @override
  String get toolsPerPerson => 'Per person';

  @override
  String get toolsTheEveningCosts => 'The evening costs';

  @override
  String get toolsOneMore => 'One more';

  @override
  String get toolsOneFewer => 'One fewer';

  @override
  String toolsPeople(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText people',
      one: '$countText person',
    );
    return '$_temp0';
  }

  @override
  String get toolsPutInWhatYouExpectTo =>
      'Put in what you expect to spend per person.';

  @override
  String get toolsEveningBudget => 'Evening budget';

  @override
  String get toolsParkingATShirtAGift => 'Parking, a T-shirt, a gift';

  @override
  String get toolsAnythingElse => 'Anything else';

  @override
  String get toolsDrinks => 'Drinks';

  @override
  String get toolsFood => 'Food';

  @override
  String get toolsLateRidesOftenCostMore => 'Late rides often cost more';

  @override
  String get toolsGettingHome => 'Getting home';

  @override
  String get toolsGettingThere => 'Getting there';

  @override
  String get toolsTicket => 'Ticket';

  @override
  String get toolsUseNumbersSuchAs250 => 'Use numbers, such as 250';

  @override
  String toolsImLeavingAtAndGetThere(Object leave, Object arrive) {
    return 'I\'m leaving at $leave and get there around $arrive.';
  }

  @override
  String get toolsTellAFriend => 'Tell a friend';

  @override
  String get toolsThisDoesntLookAtLiveTraffic =>
      'This doesn\'t look at live traffic. Check your map app before you go.';

  @override
  String get toolsRainAWeekdayEveningOrA =>
      'Rain, a weekday evening or a match: adds a quarter to the trip';

  @override
  String get toolsBusyRoads => 'Busy roads';

  @override
  String toolsBeThereMinutesEarly(Object minutes) {
    return 'Be there $minutes minutes early';
  }

  @override
  String toolsTheTripTakesMinutes(Object minutes) {
    return 'The trip takes $minutes minutes';
  }

  @override
  String toolsStartsAt(Object time) {
    return 'Starts at $time';
  }

  @override
  String toolsYouArriveAtMinutesBeforeIt(Object time, Object minutes) {
    return 'You arrive at $time, $minutes minutes before it starts.';
  }

  @override
  String get toolsLeaveAt => 'Leave at';

  @override
  String get toolsWhenToLeave => 'When to leave';

  @override
  String get toolsAdd => 'Add';

  @override
  String get toolsStartAgain => 'Start again';

  @override
  String get toolsAddYourOwn => 'Add your own';

  @override
  String toolsRemove2(Object item) {
    return 'Remove $item';
  }

  @override
  String toolsOfPacked(Object done, Object all) {
    return '$done of $all packed';
  }

  @override
  String get toolsAllPackedHaveAGoodTime => 'All packed. Have a good time.';

  @override
  String get toolsShareThisList => 'Share this list';

  @override
  String get toolsThatListIsntHere => 'That list isn\'t here';

  @override
  String get toolsPackingLists => 'Packing lists';

  @override
  String toolsThingsPacked(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText things',
      one: '$countText thing',
    );
    return '$_temp0 packed';
  }

  @override
  String toolsThingsToBring(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText things',
      one: '$countText thing',
    );
    return '$_temp0 to bring';
  }

  @override
  String get toolsWhatYouEnterStaysOnThis =>
      'What you enter stays on this phone and is wiped when you sign out.';

  @override
  String get toolsWhoToCallAndWhatTo =>
      'Who to call and what to know about you';

  @override
  String get toolsQuestionsToGetPeopleTalking =>
      'Questions to get people talking';

  @override
  String get toolsWhoOwesWhomAfterANight => 'Who owes whom after a night out';

  @override
  String get toolsAddUpTheNightBeforeYou => 'Add up the night before you go';

  @override
  String get toolsBeThereOnTimeTrafficIncluded =>
      'Be there on time, traffic included';

  @override
  String get toolsWhatToBringForEachKind =>
      'What to bring, for each kind of event';

  @override
  String get toolsYourTicketsAndSavedEventsBy =>
      'Your tickets and saved events by day';

  @override
  String get toolsToolsForGoingOut => 'Tools for going out';

  @override
  String chatViewFromPeople(Object emoji, int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText people',
      one: '$countText person',
    );
    return '$emoji from $_temp0';
  }

  @override
  String chatViewReactWith(Object emoji) {
    return 'React with $emoji';
  }

  @override
  String chatViewRemove(Object emoji) {
    return 'Remove $emoji';
  }

  @override
  String get connectQuietMessagesStillArriveWithoutA =>
      'Quiet. Messages still arrive, but don\'t count on the Connect tab.';

  @override
  String get connectYoureToldAboutNewMessagesAgain =>
      'New messages count on the Connect tab again.';

  @override
  String get connectQuietenThisChat => 'Quieten this chat';

  @override
  String get connectUnquietenThisChat => 'Unquieten this chat';

  @override
  String get homeToolsForGoingOut => 'Tools for going out';

  @override
  String get homeAnotherTip => 'Another tip';

  @override
  String get homeChangeYourInterests => 'Change your interests';

  @override
  String get homePickedForYou => 'Picked for you';

  @override
  String get homeOpen => 'Open';

  @override
  String get helpAskUs => 'Ask us';

  @override
  String get helpCityGuides => 'City guides';

  @override
  String get helpGoingOut => 'Going out';

  @override
  String get helpWhatToDoIf => 'What to do if';

  @override
  String get helpContactUs => 'Contact us';

  @override
  String get helpMoreHelp => 'More help';

  @override
  String get notificationsYouCanManageTheirEvents =>
      'You can manage their events.';

  @override
  String get notificationsYouCanCheckTicketsAtThe =>
      'You can check tickets at the door.';

  @override
  String notificationsYoureOnTheTeamOf(Object organizer) {
    return 'You\'re on the team of $organizer';
  }

  @override
  String get notificationsBIGSHORAnsweredYourQuestion =>
      'BIGSHOR answered your question';

  @override
  String get notificationsTheOrganizerRepliedToYourReview =>
      'The organizer replied to your review';

  @override
  String get notificationsAShortReviewHelpsTheNext =>
      'A short review helps the next person.';

  @override
  String notificationsHowWas(Object event) {
    return 'How was $event?';
  }

  @override
  String get notificationsYouSavedItButDontHave =>
      'You saved it but don\'t have a ticket yet.';

  @override
  String notificationsIsComingUp(Object event) {
    return '$event is coming up';
  }

  @override
  String get notificationsHaveYourCodeReadyAtThe =>
      'Have your code ready at the door.';

  @override
  String notificationsStartsSoon(Object event) {
    return '$event starts soon';
  }

  @override
  String get notificationsCheckYourTicketOpensBeforeYou =>
      'Check your ticket opens before you leave.';

  @override
  String notificationsIsTomorrow(Object event) {
    return '$event is tomorrow';
  }

  @override
  String get notificationsItIsntHeldForYouSo =>
      'It isn\'t held for you, so book quickly.';

  @override
  String notificationsATicketIsFreeFor(Object event) {
    return 'A ticket is free for $event';
  }

  @override
  String notificationsRepliedToYourPost(Object name) {
    return '$name replied to your post';
  }

  @override
  String get editProfilePronounsLanguagesAndLinks =>
      'Pronouns, languages and links';

  @override
  String get profileToolsForGoingOut => 'Tools for going out';

  @override
  String get profileYourNumbers => 'Your numbers';

  @override
  String get profileFollowing => 'Following';

  @override
  String get profileMoreAboutYou => 'More about you';

  @override
  String get profileInterests => 'Interests';

  @override
  String get profileYouAndGoingOut => 'You and going out';

  @override
  String get settingsContactUs => 'Contact us';

  @override
  String get settingsDownloadMyData => 'Download my data';

  @override
  String get settingsNotifications => 'Notifications';

  @override
  String get hostPagesTakeAScreenshotToPrintIt =>
      'Take a screenshot to print it or send it to the venue.';

  @override
  String get hostPagesScanToBookOnBIGSHOR => 'Scan to book on BIGSHOR';

  @override
  String get hostPagesCodeThatOpensTheEventPage =>
      'Code that opens the event page';

  @override
  String get hostPagesTheCodeWorksOnceTheEvent =>
      'The code works once the event is live.';

  @override
  String get hostPagesLinkCopied => 'Link copied.';

  @override
  String get hostPagesCopyTheLink => 'Copy the link';

  @override
  String get hostPagesPoster => 'Poster';

  @override
  String get hostPagesReplyPublished => 'Reply published.';

  @override
  String get hostPagesFillInThePartsInBrackets =>
      'Fill in the parts in [brackets] first.';

  @override
  String get hostPagesPublishReply => 'Publish reply';

  @override
  String get hostPagesEveryoneWhoReadsTheReviewSees =>
      'Everyone who reads the review sees this. Fill in anything in [brackets].';

  @override
  String get hostPagesYourReply => 'Your reply';

  @override
  String get hostPagesThankYouForComing => 'Thank you for coming';

  @override
  String get hostPagesAnEmptyPage => 'An empty page';

  @override
  String get hostPagesStartFrom => 'Start from';

  @override
  String hostPagesYourReply2(Object text) {
    return 'Your reply: $text';
  }

  @override
  String get hostPagesNoWordsJustStars => 'No words, just stars';

  @override
  String hostPagesOutOf5(Object name, Object rating) {
    return '$name, $rating out of 5';
  }

  @override
  String get hostPagesPeopleCanWriteOneOnceThe =>
      'People can write one once the event is over.';

  @override
  String get hostPagesNoReviewsYet => 'No reviews yet';

  @override
  String get hostPagesReviewsAndReplies => 'Reviews and replies';

  @override
  String get hostPagesPinToTheTop => 'Pin to the top';

  @override
  String get hostPagesUnpin => 'Unpin';

  @override
  String hostPagesComments(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText comments',
      one: '$countText comment',
    );
    return '$_temp0';
  }

  @override
  String hostPagesLikes(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText likes',
      one: '$countText like',
    );
    return '$_temp0';
  }

  @override
  String get hostPagesOpenTheEventPage => 'Open the event page';

  @override
  String get hostPagesPostFirstOnTheEventPage =>
      'Post first on the event page. Guests often follow.';

  @override
  String get hostPagesNoPostsYet => 'No posts yet';

  @override
  String get hostPagesPosts => 'Posts';

  @override
  String get hostPagesOpenThePoll => 'Open the poll';

  @override
  String get hostPagesWhenICloseIt => 'When I close it';

  @override
  String get hostPagesInAWeek => 'In a week';

  @override
  String get hostPagesIn3Days => 'In 3 days';

  @override
  String get hostPagesIn1Day => 'In 1 day';

  @override
  String get hostPagesCloses => 'Closes';

  @override
  String get hostPagesAnotherAnswer => 'Another answer';

  @override
  String hostPagesAnswer(Object number) {
    return 'Answer $number';
  }

  @override
  String get hostPagesQuestion => 'Question';

  @override
  String get hostPagesNewPoll => 'New poll';

  @override
  String get hostPagesIdeas => 'Ideas';

  @override
  String get hostPagesAskYourGuestsBeforeYouDecide =>
      'Ask your guests before you decide. Ticket holders vote on the event page.';

  @override
  String get hostPagesPolls => 'Polls';

  @override
  String get hostPagesPollClosed => 'Poll closed.';

  @override
  String get hostPagesKeepItOpen => 'Keep it open';

  @override
  String get hostPagesCloseIt => 'Close it';

  @override
  String get hostPagesNobodyCanVoteAfterThisAnd =>
      'Nobody can vote after this, and it can\'t be opened again.';

  @override
  String get hostPagesCloseThisPoll => 'Close this poll?';

  @override
  String get hostPagesYourPollIsOpen => 'Your poll is open.';

  @override
  String get hostPagesSave => 'Save';

  @override
  String get hostPagesAnswer2 => 'Answer';

  @override
  String get hostPagesQuestionAndAnswer => 'Question and answer';

  @override
  String get hostPagesWriteAQuestion => 'Write a question';

  @override
  String get hostPagesKeepIt => 'Keep it';

  @override
  String get hostPagesRemove => 'Remove';

  @override
  String get hostPagesRemoveThisQuestion => 'Remove this question?';

  @override
  String get hostPagesRemoveThisQuestion2 => 'Remove this question';

  @override
  String get hostPagesCommonQuestions => 'Common questions';

  @override
  String get hostPagesSaved => 'Saved.';

  @override
  String get hostPagesHindiEnglish => 'Hindi, English';

  @override
  String get hostPagesLanguagesOnStage => 'Languages on stage';

  @override
  String get hostPagesYoungestAge => 'Youngest age';

  @override
  String get hostPagesAtMost600 => 'At most 600';

  @override
  String get hostPagesDoorsOpenMinutesBeforeTheStart =>
      'Doors open, minutes before the start';

  @override
  String get hostPagesFillInWhatAppliesWhatYou =>
      'Fill in what applies. What you leave empty isn\'t shown.';

  @override
  String get hostPagesSavedGuestsSeeItOnThe =>
      'Saved. Guests see it on the event page.';

  @override
  String get hostPagesNoReEntryAfter9Pm => 'No re-entry after 9 pm';

  @override
  String get hostPagesHouseRules => 'House rules';

  @override
  String get hostPagesStepFreeEntranceOnTheLeft =>
      'Step-free entrance on the left, accessible toilet on the ground floor';

  @override
  String get hostPagesAccess => 'Access';

  @override
  String get hostPagesFiveMinutesOnFootFromIndiranagar =>
      'Five minutes on foot from Indiranagar metro';

  @override
  String get hostPagesGettingThere => 'Getting there';

  @override
  String get hostPagesFreeForTwoWheelers100For =>
      'Free for two-wheelers, ₹100 for cars';

  @override
  String get hostPagesParking => 'Parking';

  @override
  String get hostPagesFoodTrucksFrom6PmVegetarian =>
      'Food trucks from 6 pm, vegetarian and vegan';

  @override
  String get hostPagesFoodAndDrink => 'Food and drink';

  @override
  String get hostPagesComeAsYouAre => 'Come as you are';

  @override
  String get hostPagesDressCode => 'Dress code';

  @override
  String get hostPagesAPhotoIDAndALight => 'A photo ID and a light jacket';

  @override
  String get hostPagesWhatToBring => 'What to bring';

  @override
  String get hostPagesGoodToKnow => 'Good to know';

  @override
  String get hostPagesCopiedAsADraftCheckIt =>
      'Copied as a draft. Check it, then publish.';

  @override
  String get hostPagesNewStart => 'New start';

  @override
  String get hostPagesNewDate => 'New date';

  @override
  String get hostPagesNobodyMatchesThat => 'Nobody matches that.';

  @override
  String get hostPagesNotHereYet => 'Not here yet';

  @override
  String get hostPagesArrived => 'Arrived';

  @override
  String get hostPagesEveryone => 'Everyone';

  @override
  String get hostPagesFindAName => 'Find a name';

  @override
  String hostPagesOfAreHere(Object here, Object all) {
    return '$here of $all are here';
  }

  @override
  String hostPagesInAt(Object time) {
    return 'in at $time';
  }

  @override
  String get hostPagesGuest => 'Guest';

  @override
  String get hostPagesNamesShowUpHereAsPeople =>
      'Names show up here as people book.';

  @override
  String get hostPagesNoGuestsYet => 'No guests yet';

  @override
  String get hostPagesShare => 'Share';

  @override
  String get hostPagesItHasTheNamesOfYour =>
      'It has the names of your guests. Only give it to people who work at the event, and delete it afterwards.';

  @override
  String get hostPagesShareTheGuestList => 'Share the guest list?';

  @override
  String get hostPagesShareAsAFile => 'Share as a file';

  @override
  String get hostPagesGuestList => 'Guest list';

  @override
  String hostPagesToChange(Object text) {
    return 'To change: $text';
  }

  @override
  String hostPagesBest(Object text) {
    return 'Best: $text';
  }

  @override
  String hostPagesWouldTellAFriendOutOf(Object score) {
    return 'Would tell a friend: $score out of 10';
  }

  @override
  String get hostPagesPrivateFeedback => 'Private feedback';

  @override
  String hostPagesOf(Object sold, Object all) {
    return '$sold of $all';
  }

  @override
  String get hostPagesTicketsBooked => 'Tickets booked';

  @override
  String get hostPagesByTicketType => 'By ticket type';

  @override
  String hostPagesTicketsLastDays(Object days) {
    return 'Tickets, last $days days';
  }

  @override
  String get hostPagesTicketsPer100Visits => 'Tickets per 100 visits';

  @override
  String get hostPagesGivenAsDiscounts => 'Given as discounts';

  @override
  String get hostPagesTicketSales => 'Ticket sales';

  @override
  String get hostPagesCancelled => 'Cancelled';

  @override
  String get hostPagesCheckedIn => 'Checked in';

  @override
  String get hostPagesOnTheWaitingList => 'On the waiting list';

  @override
  String get hostPagesSavedBy => 'Saved by';

  @override
  String get hostPagesPageVisits => 'Page visits';

  @override
  String get hostPagesNoNumbersYet => 'No numbers yet';

  @override
  String get hostPagesSalesAndVisits => 'Sales and visits';

  @override
  String get planningAddToTheTeam => 'Add to the team';

  @override
  String get planningTheirBIGSHORUsername => 'Their BIGSHOR username';

  @override
  String get planningAddSomeone => 'Add someone';

  @override
  String get planningManagersEditEventsSeeSalesAnd =>
      'Managers edit events, see sales and write to guests. Ticket scanners can only check people in. Only owners change the team.';

  @override
  String get planningCancel => 'Cancel';

  @override
  String get planningRemove => 'Remove';

  @override
  String get planningLeave => 'Leave';

  @override
  String get planningTheyLoseAccessToItsEvents =>
      'They lose access to its events right away.';

  @override
  String planningRemove2(Object name) {
    return 'Remove $name?';
  }

  @override
  String get planningLeaveThisTeam => 'Leave this team?';

  @override
  String planningRemove3(Object name) {
    return 'Remove $name';
  }

  @override
  String get planningLeaveThisTeam2 => 'Leave this team';

  @override
  String get planningNoTeamToShow => 'No team to show';

  @override
  String get planningAddedTheyreToldRightAway =>
      'Added. They\'re told right away.';

  @override
  String get planningTeam => 'Team';

  @override
  String get planningTicketScanner => 'Ticket scanner';

  @override
  String get planningManager => 'Manager';

  @override
  String get planningOwner => 'Owner';

  @override
  String get planningSendThisRole => 'Send this role';

  @override
  String get planningWhoDoesWhat => 'Who does what';

  @override
  String get planningCopy => 'Copy';

  @override
  String get planningCopied => 'Copied.';

  @override
  String get planningCopyOneThenFillInThe =>
      'Copy one, then fill in the parts in [brackets].';

  @override
  String get planningLettersAndMessages => 'Letters and messages';

  @override
  String get planningStartAgain => 'Start again';

  @override
  String planningOf(Object group, Object done, Object all) {
    return '$group, $done of $all';
  }

  @override
  String get planningSafetyAccessAndWelcome => 'Safety, access and welcome';

  @override
  String get planningAFirstGuessOnlyTheNumber =>
      'A first guess only. The number on the venue\'s licence and the exits decide, and it may be lower.';

  @override
  String planningOfTheFloorIsFreeFor(Object percent) {
    return '$percent% of the floor is free for guests. The rest is stage, bar and aisles.';
  }

  @override
  String get planningWidth => 'Width';

  @override
  String get planningLength => 'Length';

  @override
  String get planningFeet => 'Feet';

  @override
  String get planningMetres => 'Metres';

  @override
  String get planningRoomSize => 'Room size';

  @override
  String get planningAPlanNotAccountsItStays =>
      'A plan, not accounts. It stays on this phone and leaves out taxes.';

  @override
  String get planningEmptyAllFields => 'Empty all fields';

  @override
  String get planningMoneyComingIn => 'Money coming in';

  @override
  String get planningCostsForEveryGuest => 'Costs for every guest';

  @override
  String get planningCostsThatStayTheSame => 'Costs that stay the same';

  @override
  String get planningGuestsWhoPay => 'Guests who pay';

  @override
  String planningTicketsCoverYourCosts(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText tickets cover',
      one: '$countText ticket covers',
    );
    return '$_temp0 your costs';
  }

  @override
  String get planningYourCostsAreCoveredBeforeThe =>
      'Your costs are covered before the first ticket.';

  @override
  String get planningEachGuestCostsAsMuchAs =>
      'Each guest costs as much as the ticket or more, so tickets alone never cover it.';

  @override
  String get planningYouKeep => 'You keep';

  @override
  String get planningYouLose => 'You lose';

  @override
  String get planningEventBudget => 'Event budget';

  @override
  String get planningStallsAndSales => 'Stalls and sales';

  @override
  String get planningSponsors => 'Sponsors';

  @override
  String get planningWhatReachesYouAfterFeesFrom =>
      'What reaches you after fees, from the payout estimator';

  @override
  String get planningTicketPrice => 'Ticket price';

  @override
  String get planningBadgePrintOrGiftPerGuest =>
      'Badge, print or gift per guest';

  @override
  String get planningFoodAndDrinkPerGuest => 'Food and drink per guest';

  @override
  String get planningKeepATenthOfTheTotal =>
      'Keep a tenth of the total for surprises';

  @override
  String get planningAnythingElse => 'Anything else';

  @override
  String get planningPostersAndAdvertising => 'Posters and advertising';

  @override
  String get planningPermitsAndInsurance => 'Permits and insurance';

  @override
  String get planningStaffAndSecurity => 'Staff and security';

  @override
  String get planningArtistsOrSpeakers => 'Artists or speakers';

  @override
  String get planningSoundLightAndScreen => 'Sound, light and screen';

  @override
  String get planningVenue => 'Venue';

  @override
  String get planningSendToTheTeam => 'Send to the team';

  @override
  String get planningThePlan => 'The plan';

  @override
  String planningStartsAt(Object time) {
    return 'Starts at $time';
  }

  @override
  String get planningRunSheet => 'Run sheet';

  @override
  String get hostEventTicketsAndAgendaComeAlong =>
      'Tickets and agenda come along';

  @override
  String get hostEventCopyToANewDate => 'Copy to a new date';

  @override
  String get hostEventSafetyAccessAndWelcome => 'Safety, access and welcome';

  @override
  String get hostEventPoster => 'Poster';

  @override
  String get hostEventReviewsAndReplies => 'Reviews and replies';

  @override
  String get hostEventPosts => 'Posts';

  @override
  String get hostEventPolls => 'Polls';

  @override
  String get hostEventCommonQuestions => 'Common questions';

  @override
  String get hostEventGoodToKnow => 'Good to know';

  @override
  String get hostEventGuestList => 'Guest list';

  @override
  String get hostEventSalesAndVisits => 'Sales and visits';

  @override
  String get hostEventGuestsAndNumbers => 'Guests and numbers';

  @override
  String get hostToVenuesSpeakersAndSponsors =>
      'To venues, speakers and sponsors';

  @override
  String get hostLettersAndMessages => 'Letters and messages';

  @override
  String get hostJobsToGiveOutOnThe => 'Jobs to give out on the day';

  @override
  String get hostWhoDoesWhat => 'Who does what';

  @override
  String get hostChecksBeforeTheDoorsOpen => 'Checks before the doors open';

  @override
  String get hostSafetyAccessAndWelcome => 'Safety, access and welcome';

  @override
  String get hostHowManyPeopleFitBySeating => 'How many people fit, by seating';

  @override
  String get hostRoomSize => 'Room size';

  @override
  String get hostCostsIncomeAndTicketsToBreak =>
      'Costs, income and tickets to break even';

  @override
  String get hostEventBudget => 'Event budget';

  @override
  String get hostTheWholeEveningWithClockTimes =>
      'The whole evening with clock times';

  @override
  String get hostRunSheet => 'Run sheet';

  @override
  String hostTeamOf(Object page) {
    return 'Team of $page';
  }

  @override
  String goingOutEventsComingUp(int count, String countText) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$countText events',
      one: '$countText event',
    );
    return '$_temp0 coming up';
  }

  @override
  String get notificationsClearNotifications => 'Clear notifications';

  @override
  String get notificationsNotificationsCleared => 'Notifications cleared.';

  @override
  String get notificationsKeepThem => 'Keep them';

  @override
  String get notificationsClear => 'Clear';

  @override
  String get notificationsTheyAreRemovedForGoodYour =>
      'They are removed for good. Your tickets, bookings and chats stay.';

  @override
  String get notificationsClearTheseNotifications =>
      'Clear these notifications?';
}
