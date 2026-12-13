// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get about => 'About';

  @override
  String get aboutThisItem => 'About this item';

  @override
  String get academicLevelHint => 'Select your year or degree level';

  @override
  String get academicLevelLabel => 'ACADEMIC LEVEL';

  @override
  String get acceptAndCreate => 'Accept and create account';

  @override
  String get acceptOffer => 'Accept offer';

  @override
  String get acceptOfferFailed =>
      'Couldn\'t accept the offer. Please try again.';

  @override
  String get acceptTermsFirst => 'Please accept the terms of use';

  @override
  String get account => 'Account';

  @override
  String get accountBannedPermanent =>
      'This account is permanently suspended. If you think this is a mistake, please contact us.';

  @override
  String get accountDeleted => 'Your account was deleted';

  @override
  String get accountNotCreatedTerms =>
      'Your account wasn\'t created. You need to accept the terms to use the app.';

  @override
  String get accountSuspended => 'Your account is suspended';

  @override
  String get activeNegotiations => 'ACTIVE NEGOTIATIONS';

  @override
  String get activeTradesBlockDelete =>
      'You still have agreed trades that aren\'t finished. Hand them over or cancel them before deleting your account.';

  @override
  String activeTradesBlockDeleteCount(int count) {
    return 'You still have $count agreed trades that aren\'t finished. Hand them over or cancel them before deleting your account.';
  }

  @override
  String get add => 'Add';

  @override
  String get addCoins => 'Add Coins';

  @override
  String get addFailedRetry => 'Couldn\'t add. Please try again.';

  @override
  String get addItem => 'Add item';

  @override
  String get addItemPhoto => 'Add item photo';

  @override
  String get addPhotoFirst => 'Please add at least 1 photo';

  @override
  String get addPhotoForAi => 'Add photos so AI can help fill in details';

  @override
  String get addWishEmpty =>
      'Add something you want and we\'ll look for matches';

  @override
  String get aiEstimateFailed =>
      'The AI assistant couldn\'t estimate. Please try again.';

  @override
  String get aiFilled =>
      'AI filled in the details. Check and edit them before posting.';

  @override
  String get aiHelpFill => 'Let AI fill in details and estimate value';

  @override
  String get aiNoEstimate => 'AI couldn\'t estimate the value';

  @override
  String aiSuggests(int coins, int min, int max) {
    return 'AI suggests $coins Coins ($min–$max)';
  }

  @override
  String get aiWorking =>
      'AI is looking at the photos and estimating… this may take a moment';

  @override
  String get allChatsRead => 'All caught up';

  @override
  String get allNotificationsRead => 'All notifications marked as read';

  @override
  String get alreadyReviewed => 'You reviewed this deal';

  @override
  String get alwaysSentNote =>
      'Report results and account notices are always sent';

  @override
  String get and => ' and ';

  @override
  String get andTheyWant => '\nand they want ';

  @override
  String get androidNotifPath =>
      'Turn it on in phone Settings › Apps › Give & Take › Notifications';

  @override
  String appVersion(String version) {
    return 'Give & Take · version $version';
  }

  @override
  String get appleUserFallback => 'Apple user';

  @override
  String get approxLocationNote =>
      'Others only see a rough distance (~1 km), never your exact location';

  @override
  String get askCoins => 'Ask for Coins';

  @override
  String get balanceTrade => 'BALANCE THE TRADE';

  @override
  String get bannedByAdmin => 'Suspended by an admin';

  @override
  String get bannerGiveawayChip => 'Giveaway';

  @override
  String get bannerGiveawayHeadline =>
      'A place for giving\nWhat you don\'t use may be what someone needs';

  @override
  String get bannerMatchChip => 'Match';

  @override
  String get bannerMatchHeadline =>
      'Trade by wishes\nSay what you want, we find a match';

  @override
  String get bannerStudentChip => 'Student';

  @override
  String get bannerStudentHeadline =>
      'Student market\nTrade only with fellow students';

  @override
  String get bioHint => 'Tell others about yourself or what you like to trade';

  @override
  String get bioLabel => 'BIO / ABOUT ME';

  @override
  String get camera => 'Camera';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelDeal => 'Cancel this deal';

  @override
  String get cancelTradeFailed =>
      'Couldn\'t cancel the trade. Please try again.';

  @override
  String get cannotAcceptOffer => 'This offer can\'t be accepted';

  @override
  String get catBooks => 'Books & Stationery';

  @override
  String get catFashion => 'Fashion & Clothing';

  @override
  String get catGames => 'Games & Toys';

  @override
  String get catGeneral => 'General';

  @override
  String get catHealth => 'Health & Beauty';

  @override
  String get catHome => 'Home & Furniture';

  @override
  String get catIt => 'IT & Gadgets';

  @override
  String get catMusic => 'Music & Art';

  @override
  String get catOther => 'Others';

  @override
  String get catPets => 'Pet Supplies';

  @override
  String get catSports => 'Sports & Outdoors';

  @override
  String get catVehicles => 'Vehicles & Parts';

  @override
  String get catWishlist => 'Favorites';

  @override
  String get categories => 'Categories';

  @override
  String get category => 'Category';

  @override
  String get changePassword => 'Change password';

  @override
  String get changePasswordSubtitle => 'We\'ll email you a reset link';

  @override
  String get changedMindReason => 'Changed my mind';

  @override
  String get chat => 'Chat';

  @override
  String get chatGone => 'This chat wasn\'t found. It may have been deleted.';

  @override
  String get chatNotFound => 'Chat (not found)';

  @override
  String get chatPartner => 'Chat partner';

  @override
  String get chatRead => 'Read';

  @override
  String get chooseCategories => 'Choose categories';

  @override
  String get chooseCategory => 'Choose a category';

  @override
  String get chooseCategoryFirst => 'Please choose a category';

  @override
  String get chooseConditionFirst => 'Please choose the condition';

  @override
  String get chooseManyCategories => 'You can pick more than one';

  @override
  String get close => 'Close';

  @override
  String get closeSearch => 'Close search';

  @override
  String get coinEntry => 'Coin transaction';

  @override
  String get coinEscrowLock => 'Coins held in escrow';

  @override
  String get coinHistory => 'Coin history';

  @override
  String get coinReceived => 'Coins received';

  @override
  String get coinRefund => 'Coins refunded';

  @override
  String get coinValue => 'Coin value';

  @override
  String coinsCount(String n) {
    return '$n Coins';
  }

  @override
  String get coinsUnit => 'Coins';

  @override
  String get condGood => 'Used – good';

  @override
  String get condLikeNew => 'Used – like new';

  @override
  String get condNew => 'Brand new';

  @override
  String get condWorn => 'Used – minor flaws';

  @override
  String get condition => 'Condition';

  @override
  String get conditionTip =>
      'Describing the condition honestly makes trading smoother';

  @override
  String get conditionUnknown => 'Condition not given';

  @override
  String get confidenceHigh => 'High confidence';

  @override
  String get confidenceLow => 'Low confidence — please check';

  @override
  String get confidenceMedium => 'Medium confidence';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmAppleDelete => 'Confirm with Apple and delete';

  @override
  String get confirmGoogleDelete => 'Confirm with Google and delete';

  @override
  String get confirmPasswordLabel => 'CONFIRM PASSWORD';

  @override
  String get confirmStartChat => 'Confirm & start chat';

  @override
  String get contactTeam => 'Contact us';

  @override
  String get continueWithApple => 'Continue with Apple';

  @override
  String get continueWithGoogle => 'Continue with Google';

  @override
  String get counter => 'Counter';

  @override
  String get counterOfferFailed =>
      'Couldn\'t send the counter offer. Please try again.';

  @override
  String get counterOfferSubtitle => 'Change your offer';

  @override
  String get counterOfferTitle => 'Counter offer';

  @override
  String get counterSent => 'Counter offer sent';

  @override
  String get cover => 'Cover';

  @override
  String get coverPhoto => 'Cover photo';

  @override
  String get createAccount => 'Create an account';

  @override
  String get createAccountSubtitle =>
      'Join the marketplace. Trade what you have.';

  @override
  String get createOfferFailed => 'Couldn\'t make the offer. Please try again.';

  @override
  String get cropPhoto => 'Crop photo';

  @override
  String get cropProfilePhoto => 'Crop profile photo';

  @override
  String get currentLocation => 'Current location';

  @override
  String get currentPassword => 'Current password';

  @override
  String daysAgo(int n) {
    return '${n}d ago';
  }

  @override
  String get dealAgreed => 'Deal agreed';

  @override
  String get dealStatusInvalid => 'This deal is not in the right state';

  @override
  String get dealUpdated => 'There\'s an update in this deal';

  @override
  String get decline => 'Decline';

  @override
  String get defaultUserName => 'User';

  @override
  String get delCoins => 'All remaining Coins';

  @override
  String get delListings => 'Listings not yet traded, with their photos';

  @override
  String get delOffers =>
      'Pending offers (cancelled, with a note to the other person in chat)';

  @override
  String get delPersonal =>
      'Personal info: name, email, phone, profile photo and bio';

  @override
  String get delWants => 'Your wishes and the matches found for them';

  @override
  String get delete => 'Delete';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountFailed =>
      'Couldn\'t delete your account. Please try again.';

  @override
  String get deleteChat => 'Delete chat';

  @override
  String get deleteChatFailed => 'Couldn\'t delete this chat';

  @override
  String get deleteChatMessage =>
      'All messages in this chat will be gone for good.';

  @override
  String get deleteChatTitle => 'Delete this chat?';

  @override
  String get deleteConfirmWord => 'DELETE';

  @override
  String get deleteDraft => 'Delete draft';

  @override
  String get deleteDraftMessage =>
      'The draft and its photos will be removed from this phone.';

  @override
  String get deleteDraftTitle => 'Delete this draft?';

  @override
  String get deleteFailedRetry => 'Couldn\'t delete. Please try again.';

  @override
  String get deleteIrreversible => 'Deleting your account can\'t be undone';

  @override
  String get deleteItem => 'Delete item';

  @override
  String get deleteItemMessage =>
      'All related offers will be cancelled too. This can\'t be undone.';

  @override
  String get deleteItemTitle => 'Delete this item?';

  @override
  String get deleteNotes =>
      'Agreed trades that aren\'t handed over yet must be finished or cancelled first.\nSigning up again with the same email won\'t give you starting Coins again.';

  @override
  String get deletePermanently => 'Delete permanently';

  @override
  String get deletedItem => 'Deleted item';

  @override
  String get deletedShort => 'Deleted';

  @override
  String get describeItemHint => 'Describe your item, e.g. brand, age, flaws…';

  @override
  String get details => 'Details';

  @override
  String get deviceNotifications => 'Phone notifications';

  @override
  String get directTradeNoCoins => 'A straight item swap, no Coins';

  @override
  String get discard => 'Discard';

  @override
  String get discardChanges => 'Discard changes';

  @override
  String get displayNameLabel => 'DISPLAY NAME';

  @override
  String distanceKm(String km) {
    return '~$km km';
  }

  @override
  String get distanceUnder1 => '< 1 km';

  @override
  String get done => 'Done';

  @override
  String get draft => 'Draft';

  @override
  String get draftSaveFailed => 'Couldn\'t save the draft. Please try again.';

  @override
  String get draftSaved => 'Draft saved. Find it in My Listings > Draft';

  @override
  String draftWithCount(int n) {
    return 'Draft ($n)';
  }

  @override
  String get editItem => 'Edit item';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get editProfileSubtitle => 'Name, photo, bio, phone';

  @override
  String get email => 'Email';

  @override
  String get emailAddress => 'Email address';

  @override
  String get emailHint => 'email@example.com';

  @override
  String get emailInUse => 'This email is already in use';

  @override
  String get emailLabel => 'EMAIL ADDRESS';

  @override
  String get emailTooOften => 'Too many emails sent. Please wait a moment.';

  @override
  String get emailUsesOtherMethod =>
      'This email was registered another way. Please sign in the way you used before.';

  @override
  String get enterOtherCode => 'Enter their code';

  @override
  String errorNewline(String detail) {
    return 'Something went wrong:\n$detail';
  }

  @override
  String errorWithDetail(String detail) {
    return 'Something went wrong: $detail';
  }

  @override
  String errorWithDetailShort(String detail) {
    return 'Something went wrong: $detail';
  }

  @override
  String get escrowNotFound => 'Escrow record not found';

  @override
  String get estimatedValue => 'Estimated value';

  @override
  String get estimatedValueCoins => 'Estimated value (Coins)';

  @override
  String get estimatedValueHint =>
      'Helps others work out Coins to make up any difference';

  @override
  String get facDentistry => 'Dentistry';

  @override
  String get facEngineering => 'Engineering';

  @override
  String get facLiberalArts => 'Liberal Arts';

  @override
  String get facManagement => 'Management Sciences';

  @override
  String get facMedicine => 'Medicine';

  @override
  String get facNaturalResources => 'Natural Resources';

  @override
  String get facNursing => 'Nursing';

  @override
  String get facPharmacy => 'Pharmaceutical Sciences';

  @override
  String get facScience => 'Science';

  @override
  String get facultyHint => 'Select your faculty';

  @override
  String get facultyLabel => 'FACULTY';

  @override
  String get faq => 'FAQ';

  @override
  String get faq1A =>
      'In-app virtual Coins, not real money. They make up the difference when two items aren\'t worth the same.';

  @override
  String get faq1Q => 'What are Coins?';

  @override
  String get faq2A =>
      'If it\'s cancelled before the handover is confirmed, held Coins go back to their owner in full.';

  @override
  String get faq2Q => 'What happens to Coins if a deal is cancelled?';

  @override
  String get faq3A =>
      'Items in a trade are locked until the deal finishes or is cancelled.';

  @override
  String get faq3Q => 'Why can\'t I edit or delete some items?';

  @override
  String get faq4A =>
      'Add your faculty and year in Edit profile to see the student market and get the cap badge.';

  @override
  String get faq4Q => 'How do I get the student badge?';

  @override
  String get favoriteSaveFailed =>
      'Couldn\'t save to favorites. Please try again.';

  @override
  String get fetchError => 'Couldn\'t load data';

  @override
  String get fillAllFields => 'Please fill in every field';

  @override
  String get fillAllInfo => 'Please fill in all the details';

  @override
  String get fillEmailPassword => 'Please enter your email and password';

  @override
  String get filterAccepted => 'Accepted';

  @override
  String get filterActiveTrades => 'Active';

  @override
  String get filterAll => 'All';

  @override
  String get filterCancelled => 'Cancelled';

  @override
  String get filterCompleted => 'Completed';

  @override
  String get filterPending => 'Pending';

  @override
  String get filterRejected => 'Declined';

  @override
  String get filterUnread => 'Unread';

  @override
  String get firstLoginTermsIntro =>
      'This is the first sign-in for this account. Please read the Terms of Service and Privacy Policy to the end, then accept to create your account.';

  @override
  String forItem(String item) {
    return 'For: $item';
  }

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String foundMatches(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n matches',
      one: '1 match',
    );
    return '$_temp0';
  }

  @override
  String get free => 'Free';

  @override
  String fromReviews(int n) {
    return 'from $n reviews';
  }

  @override
  String get fullNameHint => 'John Doe';

  @override
  String get fullNameLabel => 'FULL NAME';

  @override
  String get gallery => 'Gallery';

  @override
  String get getStarted => 'Get started';

  @override
  String get giveCoins => 'Give Coins';

  @override
  String get giveToThisPerson => 'Give to this person';

  @override
  String get giveawayChosen => 'You were chosen. Arrange the pickup';

  @override
  String get giveawayHandedOver => 'Handed over';

  @override
  String get giveawayItems => 'Free items';

  @override
  String get giveawayPostHint =>
      'No coins needed. People send a request with a reason, and you choose who gets it';

  @override
  String get giveawayRequest => 'Free item request';

  @override
  String get giveawayTag => 'Free request';

  @override
  String get giveawayValueNote => 'This item is free';

  @override
  String get gotIt => 'Got it';

  @override
  String get gpsOff => 'Please turn on location (GPS) on your phone';

  @override
  String get handoverMessage =>
      'Ask the other person for their 6-digit code once you have the item';

  @override
  String get handoverTitle => 'Confirm you got the item';

  @override
  String get haveAccount => 'Already have an account? ';

  @override
  String get help => 'Help';

  @override
  String get hiddenWhileBanned => 'Hidden while your account is suspended';

  @override
  String hoursAgo(int n) {
    return '${n}h ago';
  }

  @override
  String get howToUse => 'How to use';

  @override
  String get howToUseSubtitle => 'See the intro and page tours again';

  @override
  String get iAgreeTo => 'I agree to the ';

  @override
  String get inTradeLocked => 'In a trade — can\'t edit or delete';

  @override
  String get inTradeNow => 'In a trade';

  @override
  String get invalidEmail => 'That email address isn\'t valid';

  @override
  String get itemDeleted => 'Item was deleted';

  @override
  String get itemDeletedOffersCancelled =>
      'Item deleted and related offers cancelled';

  @override
  String get itemDetails => 'Item details';

  @override
  String get itemForItem => 'Item for item';

  @override
  String get itemInTradeMessage =>
      'You have an open offer on this item. Follow it in the chat.';

  @override
  String get itemInTradeTitle => 'This item is in a trade';

  @override
  String get itemName => 'Item name';

  @override
  String get itemUnavailable => 'Item unavailable';

  @override
  String itemsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String get itemsOnly => 'Items only';

  @override
  String get justNow => 'Just now';

  @override
  String get keepAsDraftMessage =>
      'This item isn\'t posted yet. Keep it as a draft and post it later, or throw it away.';

  @override
  String get keepAsDraftTitle => 'Keep it as a draft?';

  @override
  String get keepEditing => 'Keep editing';

  @override
  String get keptChats =>
      'Chats, reviews and trade history the other people still need, shown as \"Deleted user\"';

  @override
  String get language => 'Language';

  @override
  String lastEdited(String date) {
    return 'Last edited $date';
  }

  @override
  String get later => 'Later';

  @override
  String get loadError => 'Couldn\'t load data';

  @override
  String get loadFailedRetry => 'Couldn\'t load. Please try again.';

  @override
  String get loadingDeal => 'Loading deal…';

  @override
  String get locationDenied =>
      'Can\'t update because location access was denied';

  @override
  String get locationDeniedForever =>
      'Location access is blocked. Please turn it on in your phone settings.';

  @override
  String get locationFailed =>
      'Couldn\'t find your location. Please try again.';

  @override
  String get locationFailedCheckGps =>
      'Couldn\'t find your location. Check that GPS is on and location access is allowed.';

  @override
  String get login => 'Log in';

  @override
  String get loginFailed => 'Couldn\'t sign in';

  @override
  String get logout => 'Log out';

  @override
  String get logoutConfirmMessage =>
      'You\'ll be signed out on this phone. You can sign back in any time.';

  @override
  String get logoutConfirmTitle => 'Log out?';

  @override
  String get makeOffer => 'Make an offer';

  @override
  String get makeOfferSubtitle => 'Propose a fair trade for this item';

  @override
  String get manageReview => 'Rate / review';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get matchesFound => 'Matches found';

  @override
  String get matchesYourWish => 'Matches your wish ';

  @override
  String get matchingOn => 'Looking for matches';

  @override
  String get matchingOnHint =>
      'We\'ll notify you as soon as someone has what you want and wants what you have';

  @override
  String get matchingPaused => 'Paused';

  @override
  String get matchingPausedEmpty =>
      'Matching is paused. Turn on the switch above to keep looking.';

  @override
  String get matchingPausedHint =>
      'Turn it back on when you want us to keep looking';

  @override
  String get messages => 'Messages';

  @override
  String minutesAgo(int n) {
    return '${n}m ago';
  }

  @override
  String get moveToCurrentLocation => 'Move to\ncurrent location';

  @override
  String get myItem => 'My item';

  @override
  String get myListings => 'My Listings';

  @override
  String get myWishes => 'What I want';

  @override
  String get navChat => 'Chat';

  @override
  String get navHome => 'Home';

  @override
  String get navMine => 'My items';

  @override
  String get navProfile => 'Profile';

  @override
  String get needLocationFirst => 'Turn on location first';

  @override
  String get negotiation => 'Negotiation';

  @override
  String get newBadge => 'New';

  @override
  String newMatches(int n) {
    return '$n new matches';
  }

  @override
  String get next => 'Next';

  @override
  String get noAccountForEmail => 'No account uses this email';

  @override
  String get noAccountYet => 'Don\'t have an account? ';

  @override
  String get noActiveDeals => 'No deals in progress';

  @override
  String get noActiveDealsHint =>
      'Make an offer on something you like and the chat will show up here';

  @override
  String get noActiveListings => 'No active listings';

  @override
  String get noActiveListingsHint => 'Items waiting for a trade will be here';

  @override
  String get noActiveListingsMine => 'You have no active listings';

  @override
  String get noBioYet => 'You haven\'t added a bio yet';

  @override
  String get noChatSearchHint => 'Try a name, an item or a message';

  @override
  String get noChatSearchResults => 'No chats found';

  @override
  String get noChats => 'No chats yet';

  @override
  String get noChatsHint =>
      'When you make an offer or someone is interested in your item, the chat will show up here';

  @override
  String get noCoinHistory => 'No coin history yet';

  @override
  String get noCoinHistoryHint =>
      'Coins you receive or spend when trading will show up here';

  @override
  String get noCoinsInOffer => 'No Coins in this offer';

  @override
  String get noCompletedDeals => 'No completed deals yet';

  @override
  String get noCompletedDealsHint =>
      'Deals where items were handed over will be here';

  @override
  String get noDraftFound => 'No drafts found';

  @override
  String noDraftNamed(String query) {
    return 'No draft matches \"$query\"';
  }

  @override
  String get noDrafts => 'No drafts yet';

  @override
  String get noDraftsHint =>
      'When posting, go back and choose \"Save draft\" to keep it here';

  @override
  String noEmailApp(String email) {
    return 'No email app found. Write to us at $email';
  }

  @override
  String get noGiveawayItems =>
      'No free items right now. Got something you don\'t use? Give it away';

  @override
  String get noGoogleCredential => 'Google didn\'t return sign-in details';

  @override
  String get noInProgress => 'Nothing in a trade yet';

  @override
  String get noInProgressHint =>
      'Once you accept an offer, the item moves here';

  @override
  String get noInternet =>
      'No internet connection. Please check your connection.';

  @override
  String noItemNamed(String query) {
    return 'No item matches \"$query\"';
  }

  @override
  String get noItemsInCategory => 'Nothing in this category';

  @override
  String get noItemsInCategoryHint =>
      'Try another category or change the filters';

  @override
  String get noItemsInSystem => 'No items found';

  @override
  String get noItemsToTrade => 'You don\'t have any items to trade';

  @override
  String get noItemsYet => 'Nothing to trade yet';

  @override
  String get noItemsYetHint =>
      'Be the first — post something you no longer use';

  @override
  String get noListingsYet => 'No items posted yet';

  @override
  String get noListingsYetHint =>
      'Post things you no longer use to trade for what you want';

  @override
  String get noMatchYet =>
      'No match yet. We keep looking in the background and will notify you.\nDon\'t forget to post the items you want to trade.';

  @override
  String get noNotifications => 'No notifications yet';

  @override
  String get noNotificationsHint =>
      'New offers, replies and deal updates will show up here';

  @override
  String get noPermission => 'You don\'t have permission to do this';

  @override
  String noResultsFor(String query) {
    return 'No results for \"$query\"';
  }

  @override
  String get noReviewsYet => 'No reviews yet';

  @override
  String get noSearchItems => 'No items found';

  @override
  String get noStudentItems => 'No items from verified students yet';

  @override
  String get noTradeHistory => 'No trade history yet';

  @override
  String get noTradeHistoryMine => 'You have no trade history yet';

  @override
  String get noUnreadMessages => 'No unread messages';

  @override
  String get notAllowedAcceptOffer => 'You can\'t accept this offer';

  @override
  String get notAllowedConfirmDeal => 'You can\'t confirm this deal';

  @override
  String get notSpecified => 'Not set';

  @override
  String get notVerified => 'Not verified';

  @override
  String get nothingToSave => 'Nothing to save yet';

  @override
  String get notiCounterOffer => 'Counter offer';

  @override
  String get notiDealCancelled => 'Deal cancelled';

  @override
  String get notiOfferPending => 'Offer pending';

  @override
  String get notiOfferRejected => 'Offer declined';

  @override
  String get notiReview => 'Review';

  @override
  String get notiReviewOffer => 'Review offer';

  @override
  String get notiSystemUpdate => 'Update';

  @override
  String get notiTradeAccepted => 'Trade accepted!';

  @override
  String get notiView => 'View';

  @override
  String get notiViewDetails => 'View details';

  @override
  String get notifNotAsked => 'Not allowed yet — tap to turn on';

  @override
  String get notifOffTap => 'Off — tap to turn on';

  @override
  String get notifOn => 'On';

  @override
  String get notifications => 'Notifications';

  @override
  String get notifyChatsSubtitle => 'When someone sends you a message';

  @override
  String get notifyChatsTitle => 'Chat messages';

  @override
  String get notifyMatchesSubtitle =>
      'When we find someone who wants to trade with you';

  @override
  String get notifyMatchesTitle => 'Matches';

  @override
  String get notifyOffersSubtitle => 'When someone makes an offer on your item';

  @override
  String get notifyOffersTitle => 'New offers';

  @override
  String get offerAcceptedDone => 'Offer accepted!';

  @override
  String get offerCancelled => 'Cancelled';

  @override
  String get offerDeclined => 'Declined';

  @override
  String get offerItemForItemNoCoins => 'Item for item (no Coins)';

  @override
  String get offerNotFound => 'The related offer wasn\'t found';

  @override
  String get offerRejectedDone => 'Offer declined';

  @override
  String offerTheyAsk(int amount) {
    return 'They ask for $amount Coins extra';
  }

  @override
  String offerTheyPay(int amount) {
    return 'They offer $amount Coins extra';
  }

  @override
  String get offerWithdrawn => 'Offer withdrawn';

  @override
  String offerYouAsk(int amount) {
    return 'You ask for $amount Coins extra';
  }

  @override
  String offerYouPay(int amount) {
    return 'You offer $amount Coins extra';
  }

  @override
  String get ok => 'Got it';

  @override
  String get openSourceLicenses => 'Open-source licenses';

  @override
  String get openWebFailed => 'Couldn\'t open the page. Please try again.';

  @override
  String get optOther => 'Other';

  @override
  String get orContinueWith => 'or continue with';

  @override
  String get orContinueWithCaps => 'OR CONTINUE WITH';

  @override
  String get otpConfirmFailed =>
      'Couldn\'t confirm the code. Please try again.';

  @override
  String get otpDealDone => 'Code confirmed. The deal is complete!';

  @override
  String get otpWaitOther => 'Code confirmed. Waiting for the other person.';

  @override
  String get ownItemMessage =>
      'You can\'t make an offer on your own item. Have a look at other items.';

  @override
  String get ownItemTitle => 'This is your item';

  @override
  String get ownerItem => 'Owner\'s item';

  @override
  String get partnerItem => 'Their item';

  @override
  String get partnerNotFound => 'The other person in this deal wasn\'t found';

  @override
  String get password => 'Password';

  @override
  String get passwordLabel => 'PASSWORD';

  @override
  String passwordResetSentTo(String email) {
    return 'We sent a password reset link to $email';
  }

  @override
  String get passwordsDontMatch => 'The passwords don\'t match';

  @override
  String get phoneLabel => 'PHONE NUMBER';

  @override
  String get photoFromCamera => 'Camera';

  @override
  String photoLimitHint(int max) {
    return 'Up to $max photos · Hold a photo to reorder · The first one is the cover';
  }

  @override
  String get photoPickFailed => 'Couldn\'t pick that photo';

  @override
  String get photos => 'Photos';

  @override
  String get pickFromGallery => 'Choose from gallery';

  @override
  String get pickYourItemFirst => 'Please choose one of your items first';

  @override
  String get pickupLocation => 'Pickup location';

  @override
  String pickupMoved(String place) {
    return 'Pickup moved to $place. Tap save to confirm.';
  }

  @override
  String get pickupNotSet => 'No pickup point yet';

  @override
  String get pleaseLogIn => 'Please sign in';

  @override
  String get pleaseSignIn => 'Please sign in first';

  @override
  String get postFirstItem => 'Post your first item';

  @override
  String get postItem => 'Post an item';

  @override
  String get postItemButton => 'Post item';

  @override
  String get postMode => 'Type';

  @override
  String get postModeGiveaway => 'Give away';

  @override
  String get postModeTrade => 'Trade';

  @override
  String postedDaysAgo(int days) {
    return 'Posted $days days ago';
  }

  @override
  String get postedRecently => 'Posted recently';

  @override
  String get postedSuccess => 'Item posted!';

  @override
  String get postedToday => 'Posted today';

  @override
  String get privacyPolicy => 'Privacy policy';

  @override
  String get privacySafety => 'Privacy & safety';

  @override
  String get privateChat => 'Private chat';

  @override
  String get profile => 'Profile';

  @override
  String get profilePhotoUpdated => 'Profile photo updated';

  @override
  String get profilePhotoUploadFailed =>
      'Couldn\'t upload the profile photo. Please try again.';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get profileUpdateFailed =>
      'Couldn\'t update your profile. Please try again.';

  @override
  String get rateTradeMessage => 'How was your trading partner in this deal?';

  @override
  String get rateTradeTitle => 'Rate this trade';

  @override
  String get reEstimate => 'Estimate again';

  @override
  String get readDoneAccept => 'All read — accept to create your account';

  @override
  String get readDoneClose => 'All read — you can close it';

  @override
  String get readTermsFirst =>
      'Please open and read the Terms of Service and Privacy Policy before accepting';

  @override
  String get reason => 'REASON';

  @override
  String reasonWithText(String reason) {
    return 'Reason: $reason';
  }

  @override
  String reauthFailed(String code) {
    return 'Couldn\'t confirm it\'s you ($code)';
  }

  @override
  String get reauthTimeout =>
      'Confirming it\'s you timed out. Please try again.';

  @override
  String get receiverNotFound => 'The Coin receiver\'s account wasn\'t found';

  @override
  String get reject => 'Decline';

  @override
  String get rejectOfferFailed =>
      'Couldn\'t decline the offer. Please try again.';

  @override
  String get repFake => 'Counterfeit / copyright';

  @override
  String get repFakeAccount => 'Fake account / impersonation';

  @override
  String get repHarassment => 'Harassment / abusive language';

  @override
  String get repIllegal => 'Illegal or banned item';

  @override
  String get repInappropriate => 'Inappropriate content';

  @override
  String get repMismatch => 'Photos or details don\'t match the item';

  @override
  String get repNoShow => 'No-show or backed out of a deal';

  @override
  String get repOffApp => 'Asks to pay or deal outside the app';

  @override
  String get repScamListing => 'Scam / asks for payment outside the app';

  @override
  String get repScamUser => 'Cheating / scam';

  @override
  String get repSpam => 'Spam';

  @override
  String get repSpamListing => 'Spam / duplicate';

  @override
  String get reportAlreadyBody =>
      'Our team is looking into it and will let you know when done.';

  @override
  String get reportAlreadyTitle => 'You already reported this';

  @override
  String get reportAnonymous => 'The person you report won\'t know it was you';

  @override
  String get reportChatTitle => 'Report this chat';

  @override
  String get reportDetailHint => 'More details (optional)';

  @override
  String get reportListingTitle => 'Report this listing';

  @override
  String get reportOwner => 'Report the owner';

  @override
  String get reportSendFailed => 'Couldn\'t send the report. Please try again.';

  @override
  String get reportSentBody =>
      'Thanks for helping keep Give & Take safe. Our team will review it and let you know.';

  @override
  String get reportSentTitle => 'Report sent';

  @override
  String get reportUserTitle => 'Report this user';

  @override
  String get reportWhat => 'What do you want to report?';

  @override
  String get requestFailed => 'Couldn\'t send the request. Please try again';

  @override
  String get requestItem => 'Request';

  @override
  String get requestLimitNote => 'You can have up to 3 open requests';

  @override
  String get requestNotChosen => 'Not chosen';

  @override
  String get requestReason => 'Reason';

  @override
  String get requestReasonHint =>
      'e.g. I\'ve been looking for one, I need it for class';

  @override
  String get requestReasonTooShort => 'Write at least 5 characters';

  @override
  String get requestSentMessage =>
      'You\'ve requested this item. The owner will reply in chat';

  @override
  String get requestSentTitle => 'Request sent';

  @override
  String get requestSheetSubtitle =>
      'Tell the owner why you\'d like it. They read requests before choosing';

  @override
  String get requestSheetTitle => 'Request this item';

  @override
  String get requested => 'Requested';

  @override
  String rescanWait(int minutes) {
    return 'We already look for matches automatically. You can search again in $minutes min.';
  }

  @override
  String get resendVerifyEmail => 'Resend verification email';

  @override
  String get resetEmailFailed => 'Couldn\'t send the reset email';

  @override
  String resetLinkSent(String email) {
    return 'We sent a reset link to $email. Please check your email.';
  }

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetPasswordMessage =>
      'Enter the email you signed up with and we\'ll send you a reset link';

  @override
  String get reviewHint => 'Write a short review (optional)';

  @override
  String get reviewSendFailed => 'Couldn\'t send the review. Please try again.';

  @override
  String get reviewSent => 'Review sent. Thanks for your feedback!';

  @override
  String get reviewsAfterTrade => 'Reviews show up after a completed trade';

  @override
  String get save => 'Save';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get saveDraftChangesMessage =>
      'If you don\'t save, the draft goes back to how it was';

  @override
  String get saveDraftChangesTitle => 'Save changes to this draft?';

  @override
  String get saveDraftShort => 'Save draft';

  @override
  String get saveFailedRetry => 'Couldn\'t save. Please try again.';

  @override
  String get savedSuccess => 'Saved';

  @override
  String get scrollToEndToAccept => 'Scroll to the end before accepting';

  @override
  String get scrollToEndToClose => 'Scroll to the end before closing';

  @override
  String get search => 'Search';

  @override
  String get searchConversations => 'Search conversations…';

  @override
  String get searchFailedRetry => 'Search failed. Please try again.';

  @override
  String get searchFieldLabel => 'Search by name or details';

  @override
  String get searchHint => 'Search by name, category or details';

  @override
  String get searchItems => 'Search items…';

  @override
  String get searchMyItems => 'Search my items';

  @override
  String get searching => 'Searching…';

  @override
  String get seeAll => 'See all';

  @override
  String get sendCounterOffer => 'Send counter offer';

  @override
  String get sendEmailFailed => 'Couldn\'t send the email. Please try again.';

  @override
  String get sendMessageFailed =>
      'Couldn\'t send the message. Please try again.';

  @override
  String get sendReport => 'Send report';

  @override
  String get sendRequest => 'Send request';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get sending => 'Sending…';

  @override
  String get sendingOffer => 'Sending offer…';

  @override
  String get serverUnreachable =>
      'Couldn\'t reach the server. Please try again.';

  @override
  String get settings => 'Settings';

  @override
  String signInWithFailed(String provider, String code) {
    return 'Couldn\'t sign in with $provider ($code)';
  }

  @override
  String get signUp => 'Sign up';

  @override
  String get signUpFailed => 'Couldn\'t sign up';

  @override
  String get signUpWithApple => 'Sign up with Apple';

  @override
  String get signUpWithGoogle => 'Sign up with Google';

  @override
  String get skipAll => 'Skip all';

  @override
  String get skipForNow => 'Skip for now';

  @override
  String get skipGuide => 'Skip guide';

  @override
  String get somethingWrong => 'Something went wrong';

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortNearest => 'Nearest';

  @override
  String get sortNewest => 'Newest';

  @override
  String get sortValueAsc => 'Value: low to high';

  @override
  String get sortValueDesc => 'Value: high to low';

  @override
  String get startConversation => 'Start the conversation';

  @override
  String get startTour => 'Start the tour';

  @override
  String get statusActive => 'Active';

  @override
  String get statusBanned => 'Suspended';

  @override
  String get statusDraft => 'Draft';

  @override
  String get statusInProgress => 'In progress';

  @override
  String get studentDialogMessage =>
      'Tell us your faculty and year to unlock the student market';

  @override
  String get studentDialogTitle => 'Student status';

  @override
  String get studentItems => 'Student items';

  @override
  String get studentStatus => 'Student status';

  @override
  String get studentVerified => 'Verified student';

  @override
  String get submitRating => 'Submit rating';

  @override
  String successfulTrades(int n) {
    return '$n successful trades';
  }

  @override
  String get supportSubject => 'Give & Take: question / problem';

  @override
  String get suspendedExplain =>
      'Until then you can\'t post, make offers or send messages. Your listings are hidden and come back when the suspension ends.\nIf you think this is a mistake, please contact us.';

  @override
  String get suspendedPermanent => 'Permanently suspended';

  @override
  String suspendedUntil(String date) {
    return 'You can use the app again after $date';
  }

  @override
  String get switchModeBlocked =>
      'There are still open offers or requests. Decline or finish them before changing the type';

  @override
  String get sysAccountDeleted =>
      'The other person deleted their account. This offer was cancelled.';

  @override
  String sysCounterAsk(String name, String amount) {
    return '$name countered: asks for $amount Coins extra';
  }

  @override
  String sysCounterPay(String name, String amount) {
    return '$name countered: will add $amount Coins';
  }

  @override
  String sysGiveawayChosen(String name) {
    return '$name agreed to give this item. Arrange the handover.';
  }

  @override
  String get sysGiveawayTaken =>
      'The owner chose someone else. Thanks for your interest';

  @override
  String get sysItemDeleted => 'An item in this offer was deleted';

  @override
  String get sysNewOffer => 'New trade offer';

  @override
  String get sysNewRequest => 'Asked for a free item';

  @override
  String sysOfferAccepted(String name) {
    return '$name accepted the trade offer';
  }

  @override
  String sysOfferCancelled(String name) {
    return '$name withdrew this offer';
  }

  @override
  String sysOfferDeclined(String name) {
    return '$name declined this offer';
  }

  @override
  String sysTradeCancelled(String name) {
    return '$name cancelled the trade. Items and Coins have been returned.';
  }

  @override
  String get tabActive => 'Active';

  @override
  String get tabReviews => 'Reviews';

  @override
  String get tabTraded => 'Traded';

  @override
  String get tagline => 'Trade what you have for what you want';

  @override
  String get takePhoto => 'Take a photo';

  @override
  String get tapToAddPhoto => 'Tap to upload or take a photo';

  @override
  String get tapToSendVerifyEmail => 'Tap here to send a verification email';

  @override
  String get tapToUseLocation => 'Tap to use your location';

  @override
  String get tellUsWhatYouWant => 'Tell us what you want';

  @override
  String get termsBeforeAccount => 'Terms before creating your account';

  @override
  String get termsOfService => 'Terms of Service';

  @override
  String get termsOfUse => 'Terms of use';

  @override
  String get theirs => 'Theirs';

  @override
  String get tip1Body =>
      'Pick a busy spot like a faculty building, canteen or café, and meet during the day';

  @override
  String get tip1Title => 'Meet in public';

  @override
  String get tip2Body =>
      'Look it over and try it before you give your handover code';

  @override
  String get tip2Title => 'Check before you confirm';

  @override
  String get tip3Body =>
      'Only share your code once you have the right item. Coins move when the code is confirmed.';

  @override
  String get tip3Title => 'The 6-digit code means \"I got it\"';

  @override
  String get tip4Body =>
      'Chat messages are your record. If something goes wrong, our team checks the chat.';

  @override
  String get tip4Title => 'Keep it in the app chat';

  @override
  String get tip5Body =>
      'Use the menu on a listing or chat to report. They won\'t know it was you.';

  @override
  String get tip5Title => 'Report anything odd';

  @override
  String get tipHandoverBody =>
      'Any Coins are now held in escrow. When you meet, check the item, tell them your code and enter theirs. The deal finishes once both sides confirm. Cancel before that and the Coins are refunded in full.';

  @override
  String get tipHandoverTitle => 'Deal agreed — now meet up';

  @override
  String get tipOfferCoinsBody =>
      'If your item is worth less, choose \"Add Coins\" to cover the difference. If it\'s worth more, choose \"Ask for Coins\". If they\'re about even, choose \"Items only\".';

  @override
  String get tipOfferCoinsTitle => 'Which one to pick?';

  @override
  String get tooManyAttempts =>
      'Too many attempts. Please wait a moment and try again.';

  @override
  String get tooManyLogins =>
      'Too many sign-in attempts. Please try again later.';

  @override
  String get tourChatsFiltersBody =>
      'Unread: new messages.\nActive: deals still going.\nCompleted: finished deals.';

  @override
  String get tourChatsFiltersTitle => 'Filter chats';

  @override
  String get tourChatsRoomBody =>
      'Tap to open it. The offer card inside lets you accept, counter or decline. Swipe left to delete a chat.';

  @override
  String get tourChatsRoomTitle => 'A deal\'s chat';

  @override
  String get tourDone => 'Done';

  @override
  String get tourHomeCategoriesBody =>
      'Tap to filter; you can pick more than one. \"Favorites\" are items you\'ve hearted. \"See all\" lists every category.';

  @override
  String get tourHomeCategoriesTitle => 'Categories';

  @override
  String get tourHomeItemBody =>
      'The numbers show its value in Coins and the distance. Tap a card for details and to make an offer. Tap the heart to save it for later.';

  @override
  String get tourHomeItemTitle => 'Listings';

  @override
  String get tourHomeSearchBody =>
      'Type what you\'re looking for to search every listing.';

  @override
  String get tourHomeSearchTitle => 'Search';

  @override
  String get tourHomeSortBody =>
      'Sort by newest, nearest to you, or estimated value low to high or high to low.';

  @override
  String get tourHomeSortTitle => 'Sort';

  @override
  String get tourItemMoreBody =>
      'Does a listing or user look unsafe?\nReport it here. We don\'t say who reported.';

  @override
  String get tourItemMoreTitle => 'Report';

  @override
  String get tourItemOfferBody =>
      'Pick one of your items to offer, balance it with Coins if needed, and a chat with the owner opens.';

  @override
  String get tourItemOfferTitle => 'Make an offer';

  @override
  String get tourItemValueBody =>
      'Its value in Coins. Compare it with your item to see whether to add or ask for Coins.';

  @override
  String get tourItemValueTitle => 'What it\'s worth';

  @override
  String get tourListingsFiltersBody =>
      'Active: others can see it and make offers.\nIn progress: agreed, waiting for handover.\nDraft: saved but not posted.';

  @override
  String get tourListingsFiltersTitle => 'Filter by status';

  @override
  String get tourListingsItemBody =>
      'Tap a card to change its photos, details or value, or to delete it.';

  @override
  String get tourListingsItemTitle => 'Edit a listing';

  @override
  String get tourNavAddBody =>
      'Tap + to post something you\'d like to trade. Take a photo and let AI fill in the rest.';

  @override
  String get tourNavAddTitle => 'Post an item';

  @override
  String get tourPostAiBody =>
      'Add a photo and tap here. AI fills in the name, details, category and condition and estimates its value. You can change anything.';

  @override
  String get tourPostAiTitle => 'Let AI fill it in';

  @override
  String get tourPostPhotosBody =>
      'Add up to 6 photos from the camera or your gallery. Press and drag to reorder; the first one is the cover.';

  @override
  String get tourPostPhotosTitle => 'Photos';

  @override
  String get tourPostValueBody =>
      'About 1 Coin per baht of the second-hand price. It\'s used to check that a trade is fair.';

  @override
  String get tourPostValueTitle => 'Value (Coins)';

  @override
  String get tourProfileCoinsBody =>
      'Used to cover the difference in a trade. Tap to see when Coins came in or went out.';

  @override
  String get tourProfileCoinsTitle => 'Your Coins';

  @override
  String get tourProfileRatingBody =>
      'After a trade, both sides can review each other. A good rating makes people keen to trade with you.';

  @override
  String get tourProfileRatingTitle => 'Your rating';

  @override
  String get tourProfileSettingsBody =>
      'Edit your profile, change language, set notifications, see this guide again and contact us.';

  @override
  String get tourProfileSettingsTitle => 'Settings';

  @override
  String get trade => 'Trade';

  @override
  String get tradeByWishes => 'Trade by wishes';

  @override
  String get tradeCancelledDone => 'Trade cancelled';

  @override
  String get tradeCompleted => 'Trade completed';

  @override
  String get tradeItemFallback => 'Trade item';

  @override
  String get tradeLoadFailed => 'Couldn\'t load this trade';

  @override
  String get tradeOffer => 'Trade offer';

  @override
  String get tradeOnly => 'Trade only';

  @override
  String get tradeSafely => 'Trade safely';

  @override
  String get tradeSafelySubtitle => 'Tips and FAQ';

  @override
  String get tradedDone => 'Traded';

  @override
  String tradedWith(String name) {
    return 'Traded with $name';
  }

  @override
  String tradesCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n trades',
      one: '1 trade',
    );
    return '$_temp0';
  }

  @override
  String get trading => 'Trading';

  @override
  String get tryAgain => 'Try again';

  @override
  String get typeMessage => 'Type a message…';

  @override
  String typeToConfirm(String word) {
    return 'Type \"$word\" to confirm';
  }

  @override
  String get unnamed => 'Untitled';

  @override
  String get untitledDraft => 'Untitled';

  @override
  String get untitledItem => 'Untitled item';

  @override
  String get untitledListing => 'Untitled item';

  @override
  String get update => 'Update';

  @override
  String get useLocation => 'Use location';

  @override
  String get userNoBio => 'No bio yet';

  @override
  String get userNoItems => 'No items yet';

  @override
  String get userNotFound => 'User not found';

  @override
  String get valueMustBeNumber => 'Please enter the value as a number';

  @override
  String get verified => 'Verified';

  @override
  String get verifyEmailResent => 'Verification email sent again';

  @override
  String get verifyEmailSentCheckInbox =>
      'Verification email sent. Please check your inbox.';

  @override
  String get verifyEmailTitle => 'Verify your email';

  @override
  String get verifyEmailToOffer =>
      'Please verify your email before making offers. Check your inbox.';

  @override
  String get verifyEmailToPost =>
      'Please verify your email before posting items. Check your inbox.';

  @override
  String verifyLinkSentTo(String email) {
    return 'We sent a link to $email. Please check your email.';
  }

  @override
  String viewAndOffer(String name) {
    return '$name · View and make an offer';
  }

  @override
  String get viewMatches => 'View matches';

  @override
  String get violatedTerms => 'Violated the terms of use';

  @override
  String get waitingForOther => 'Waiting for the other person…';

  @override
  String get waitingOwnerDecision => 'Waiting for the owner...';

  @override
  String get walletEntryDefault => 'Transaction';

  @override
  String get walletEscrowHold => 'Coins held in escrow for a trade offer';

  @override
  String get walletEscrowReceived =>
      'Coins received from escrow (trade completed)';

  @override
  String get walletEscrowRefund =>
      'Coins refunded from escrow (trade cancelled)';

  @override
  String wantLimit(int max) {
    return 'You can add up to $max. Remove an old one first.';
  }

  @override
  String get wantTooLong => 'Up to 120 characters';

  @override
  String get weakPassword => 'Password is too weak (at least 6 characters)';

  @override
  String get welcomeMeetBody =>
      'Once you agree, any Coins are held in escrow. When you meet, swap 6-digit codes to finish the deal and release the Coins.';

  @override
  String get welcomeMeetTitle => 'Meet up, confirm with a code';

  @override
  String get welcomeOfferBody =>
      'Offer one of your items for one you like. If the values differ, add or ask for Coins. Or say what you want and we\'ll find you a match.';

  @override
  String get welcomeOfferTitle => 'Make a trade offer';

  @override
  String get welcomePostBody =>
      'Snap a photo of something you no longer use. AI fills in the details and estimates its value in Coins.';

  @override
  String get welcomePostTitle => 'Post what you don\'t use';

  @override
  String get whatDoYouWant => 'What do you want?';

  @override
  String get willBeDeleted => 'WHAT WILL BE DELETED';

  @override
  String get willBeKept => 'WHAT IS KEPT';

  @override
  String get wishExamples =>
      'e.g. \"Bluetooth earbuds for workouts\" or \"TOEIC prep book\"';

  @override
  String get wishInputHint => 'Bluetooth earbuds for workouts';

  @override
  String get wishSheetHint =>
      'Describe it briefly — add a model or use. We\'ll find similar items.';

  @override
  String get withdrawOffer => 'Withdraw offer';

  @override
  String get withdrawOfferFailed =>
      'Couldn\'t withdraw the offer. Please try again.';

  @override
  String get withdrawRequest => 'Withdraw request';

  @override
  String get wrongCode => 'Wrong code';

  @override
  String get wrongEmailOrPassword => 'Wrong email or password';

  @override
  String get wrongGoogleAccount =>
      'Please choose the same Google account you are signed in with';

  @override
  String get wrongPassword => 'Wrong password';

  @override
  String get year1 => 'Year 1';

  @override
  String get year2 => 'Year 2';

  @override
  String get year3 => 'Year 3';

  @override
  String get year4 => 'Year 4';

  @override
  String get year5 => 'Year 5+';

  @override
  String get yearMaster => 'Master\'s';

  @override
  String get yearPhd => 'PhD';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get youChoseThisPerson =>
      'You chose this person. Arrange the handover';

  @override
  String get yourCodeForOther => 'Your code (for the other person to enter)';

  @override
  String get yourLocation => 'Your location';

  @override
  String get yourLocationNote =>
      'Others only see a rough distance (~1 km), never your exact location';

  @override
  String get yourName => 'Your name';

  @override
  String get yourOfferItem => 'YOUR OFFER ITEM';

  @override
  String get yours => 'Yours';
}
