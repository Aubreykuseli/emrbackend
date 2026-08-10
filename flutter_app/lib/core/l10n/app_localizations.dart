// lib/core/l10n/app_localizations.dart
// ─────────────────────────────────────────────────────────────────────────────
// AgentWanga — English localizations (Chichewa disabled for now).
// Add new strings at the bottom of each _Strings implementation.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/widgets.dart';

// ── Public accessor ───────────────────────────────────────────────────────────
class S {
  S._();

  /// Returns the localizations for the nearest [AppLocalizationsWidget] ancestor.
  /// Falls back to English if none is found.
  static _Strings of(BuildContext context) {
    return context
            .dependOnInheritedWidgetOfExactType<_LocalizationsScope>()
            ?._strings ??
        _EnStrings();
  }
}

// ── InheritedWidget scope ─────────────────────────────────────────────────────
class _LocalizationsScope extends InheritedWidget {
  final _Strings _strings;
  const _LocalizationsScope({
    super.key,
    required _Strings strings,
    required super.child,
  }) : _strings = strings;

  @override
  bool updateShouldNotify(_LocalizationsScope old) => _strings != old._strings;
}

/// Wrap the widget tree with this to provide localizations.
class AppLocalizationsWidget extends StatelessWidget {
  final Locale locale;
  final Widget child;
  const AppLocalizationsWidget(
      {super.key, required this.locale, required this.child});

  @override
  Widget build(BuildContext context) {
    final strings = locale.languageCode == 'ny' ? _NyStrings() : _EnStrings();
    return _LocalizationsScope(strings: strings, child: child);
  }
}

// ── Abstract string set ───────────────────────────────────────────────────────
abstract class _Strings {
  // ── Welcome ────────────────────────────────────────────────────────────────
  String get welcomeTitle;
  String get welcomeSubtitle;
  String get findServices;
  String get findServicesSubtitle;
  String get listYourService;
  String get listYourServiceSubtitle;
  String get alreadyHaveAccount;
  String get signIn;
  String get getStarted;
  // Welcome hero v8 strings
  String get welcomeHeroHeadline;
  String get welcomeEyebrow;
  String get welcomeTagVerified;
  String get welcomeTagAcrossMalawi;
  String get welcomeTagChat;
  String get welcomeOfferService;
  String get welcomeBrowse;

  // ── Auth ───────────────────────────────────────────────────────────────────
  String get createAccount;
  String get signInTitle;
  String get email;
  String get password;
  String get fullName;
  String get continueText;
  String get orContinueWith;
  String get forgotPassword;
  String get noAccount;
  String get haveAccount;

  // ── Shell nav ──────────────────────────────────────────────────────────────
  String get navFeed;
  String get navRequests;
  String get navCreate;
  String get navChats;
  String get navProfile;

  // ── Feed ───────────────────────────────────────────────────────────────────
  String get feedGreetingMorning;
  String get feedGreetingAfternoon;
  String get feedGreetingEvening;
  String get popularServices;
  String get recentServices;
  String get trendingNow;
  String get topProviders;
  String get seeAll;
  String get browseAll;
  String get searchHint;
  String get exploreMap;
  String get savedByPeople;

  // ── Requests ───────────────────────────────────────────────────────────────
  String get noOpenRequests;
  String get noOpenRequestsSub;
  String get postServiceRequest;
  String get noOpenRequestsAgent;
  String get noOpenRequestsAgentSub;
  String get listAService;
  String get browseClientRequests;

  // ── Listing detail ─────────────────────────────────────────────────────────
  String get category;
  String get tags;
  String get location;
  String get description;
  String get message;
  String get howPaymentsWork;
  String get howPaymentsWorkBody;

  // ── Messages ───────────────────────────────────────────────────────────────
  String get messages;
  String get searchConversations;
  String get send;
  String get whatDoYouNeed;
  String get whatDoYouNeedHint;

  // ── Settings ───────────────────────────────────────────────────────────────
  String get settings;
  String get appearance;
  String get language;
  String get english;
  String get chichewa;
  String get account;
  String get notifications;
  String get helpAndSupport;
  String get signOut;
  String get darkMode;

  // ── Create ─────────────────────────────────────────────────────────────────
  String get createSheet;
  String get listService;
  String get listServiceSub;
  String get requestService;
  String get requestServiceSub;

  // ── Language toggle ────────────────────────────────────────────────────────
  String get languageToggleTooltip;

  // ── App-wide UI strings ────────────────────────────────────────────────────
  String get browsingAsGuest;
  String get signInToAccess;
  String get createAccountLabel;
  String get theme;
  String get proLabel;
  String get retry;
  String get tryAgain;
  String get cancel;
  String get save;
  String get saveChanges;
  String get editLabel;
  String get deleteLabel;
  String get back;
  String get closeLabel;
  String get submitLabel;
  String get updateLabel;
  String get addLabel;
  String get postLabel;
  String get viewLabel;
  String get clearLabel;
  String get refreshLabel;
  String get upgradeLabel;
  String get skipForNow;
  String get loadMore;
  String get reanalyse;
  String get regenerate;
  String get applyAIVersion;
  String get useThis;
  String get redo;
  String get withdraw;
  String get promote;
  String get promoted;
  String get reply;
  String get replyingTo;
  String get replyingToMsg;
  String get sendLabel;
  String get sendingDots;
  String get sendingEllipsis;
  String get sentExclaim;
  String get copied;
  String get verifyNow;
  String get continueSetup;
  String get skipSetup;
  String get somethingWentWrong;
  String get noInternetConnection;
  String get offlineShowingCached;
  String get showingCachedData;
  String get showingCachedReconnect;
  String get connectToLoad;
  String get checkConnectionRetry;
  String get checkConnectionDot;
  String get profileNotFound;
  String get profileNotFoundDot;
  String get serviceNotFound;
  String get conversationNotFound;
  String get requestNotFoundDot;
  String get postNotFound;
  String get dealNotFound;
  String get errorLoadingProfile;
  String get failedLoadProfile;
  String get errorLoadingServices;
  String get errorLoadingReviews;
  String get couldNotLoadProfiles;
  String get couldNotLoadDeals;
  String get couldNotLoadRequests;
  String get couldNotLoadServices;
  String get couldNotLoadSaved;
  String get couldNotLoadReviews;
  String get couldNotLoadReviewsDot;
  String get couldNotLoadNotifs;
  String get couldNotLoadConvo;
  String get couldNotOpenChat;
  String get couldNotUpdate;
  String get couldNotUpdateDeal;
  String get couldNotPostRequest;
  String get couldNotLoadCategories;
  String get failedUpdatePost;
  String get failedDeletePost;
  String get failedPostComment;
  String get failedSend;
  String get actionFailed;
  String get myMessages;
  String get myDeals;
  String get myRequests;
  String get myServices;
  String get notificationsTitle;
  String get serviceRequestsTitle;
  String get browseServicesLabel;
  String get browseAllLabel;
  String get allServicesLabel;
  String get allProvidersLabel;
  String get savedTitle;
  String get dealDetailsTitle;
  String get proposalsTitle;
  String get myProposalsTitle;
  String get reviewsTitle;
  String get leaveReviewTitle;
  String get agentWangaPro;
  String get postServiceRequestBtn;
  String get editProfileTitle;
  String get getVerifiedTitle;
  String get verificationStatusTitle;
  String get trustedBadgeTitle;
  String get reportAccountLabel;
  String get reportThisService;
  String get reportAccountTitle;
  String get submitReportBtn;
  String get submitDisputeBtn;
  String get raiseDisputeTitle;
  String get viewProfileLabel;
  String get viewProviderProfile;
  String get viewLinkedService;
  String get viewDealLabel;
  String get viewProPlans;
  String get openChatLabel;
  String get manageLabel;
  String get trackDealLabel;
  String get sendProposalBtn;
  String get sendAProposalBtn;
  String get acceptProposalTitle;
  String get declineLabel;
  String get withdrawProposalTitle;
  String get sendTipLabel;
  String get tipSentLabel;
  String get tipSentExclaim;
  String get startVerification;
  String get proFeatureLabel;
  String get unlockEveryFeature;
  String get cancelAnytime;
  String get upgradeToSeeProfile;
  String get upgradeToProBtn;
  String get analyticsProFeature;
  String get priorityPlacement;
  String get profileCompletenessLabel;
  String get profileViewsLabel;
  String get seeProfileViewers;
  String get badgePendingLabel;
  String get proTagLabel;
  String get verifiedProviderLabel;
  String get noServicesYet;
  String get noReviewsYet;
  String get reviewsAfterDeals;
  String get noSavedServices;
  String get saveBrowseHint;
  String get yourMessagesHere;
  String get noMessagesYet;
  String get sendMessageToStart;
  String get allCaughtUp;
  String get markAllRead;
  String get filterByDealStage;
  String get camera;
  String get gallery;
  String get chooseFromGallery;
  String get takePhoto;
  String get removePhoto;
  String get addPhotosFree2Pro8;
  String get addUpTo10Photos;
  String get addNewImages;
  String get tapToAddPhotos;
  String get tapToRetry;
  String get setAgreedPrice;
  String get describeOfferFree5;
  String get describeOffer;
  String get proposalMin50Chars;
  String get proposalSentNotified;
  String get proposalDeclinedNotified;
  String get proposalAcceptedOpenChat;
  String get proposalNotSelected;
  String get youWithdrewProposal;
  String get requestClosed;
  String get hiredTag;
  String get aiChatAssistant;
  String get aiListingOptimiser;
  String get aiProposalAnalysis;
  String get aiProposalWriter;
  String get aiReplyLabel;
  String get aiRequestWriter;
  String get aiReviewReply;
  String get aiServiceOptimiser;
  String get smartAgentMatcher;
  String get rewriteListingHint;
  String get readingAllProposals;
  String get writingProposal;
  String get typeRoughIdeaRewrite;
  String get typeRoughIdeaWrite;
  String get whatNeedHelpWriting;
  String get tapQuickPrompt;
  String get aboutThePlatform;
  String get aboutThisProvider;
  String get budgetRange;
  String get findExistingProviders;
  String get whyReporting;
  String get reasonForReport;
  String get reportSubmitted;
  String get submitReportToTeam;
  String get uploadNationalId;
  String get takeSelfieWithId;
  String get bothDocsRequired;
  String get previousRejected;
  String get tipsForApproval;
  String get freeTakesLess2Min;
  String get noPaymentRequired;
  String get verificationInProgress;
  String get verifiedBadgeActive;
  String get verificationOnlyProviders;
  String get proOnlyProviders;
  String get onlyProvidersCanList;
  String get providersCannotBook;
  String get providersCannotPost;
  String get serviceProvidersCannotManage;
  String get requestDeleted;
  String get requestRenewed30;
  String get requestUpdated;
  String get postDeleted;
  String get postUpdated;
  String get profileUpdatedSuccess;
  String get reviewSubmittedThanks;
  String get leaveReviewBtn;
  String get maybeLater;
  String get yesCompleteDeal;
  String get noRaiseIssue;
  String get refCopied;
  String get preferencesSaved;
  String get photoPostsProFeature;
  String get beFirstToComment;
  String get wouldRecommend;
  String get wouldHireAgain;
  String get selectStarRating;
  String get ratingTrendData;
  String get clientRetentionRate;
  String get completeDealsTopServices;
  String get topServicesUnlocked;
  String get browseRequestsSendProposal;
  String get sendCoinsKudos;
  String get nearestFirst;
  String get priceLowHigh;
  String get priceHighLow;
  String get tryZoomingOut;
  String get loadingServices;
  String get findingLocation;
  String get locationRequired;
  String get locationHelp;
  String get signInToFollow;
  String get signInToConnect;
  String get goBack;
  String get goToDeals;
  String get recommendedLabel;
  String get clearSearch;
  String get renew30d;
  String get liveLabel;
  String get healthDetails;
  String get aiOptimise;
  String get listingNeedsWork;
  String get gotIt;
  String get selectProvider;
  String get upgradeFor100km;
  String get responseRateProFeature;
  String get verifiedOnlyProFeature;
  String get backToProfile;
  String get changePassword;
  String get chatTitle;
  String get messageLabel;
  String get offlineReadOnly;
  String get getYourTrustedBadge;
  String get verifyIdentityFree;
  String get amountMinCoins;
  String get signInToAccessFeatures;
  String get connect;
  String get postAReq;
  // Deal action labels (dashboard pending row)
  String get acceptDealLabel;
  String get startWorkLabel;
  String get markDeliveredLabel;
  String get viewDeal;
  String get dealsNeedAttention;
  String get dealNeedsAttention;
  String get directDealLabel;

  // Shell drawer & navigation extras
  String get navMenu;
  String get drawerActivity;
  String get savedServicesLabel;
  String get paymentsLabel;
  String get providerToolsSection;
  String get dashboardLabel;
  String get verificationBadgeLabel;
  String get pendingLabel;
  String get settingsSection;
  String get privacySecurityLabel;
  String get blockedUsersLabel;
  String get supportSection;
  String get helpCenterLabel;
  String get aboutAgentWangaLabel;
  String get signOutConfirmTitle;
  String get signOutConfirmBody;
  String get providerRoleLabel;
  String get clientRoleLabel;
  String get themeLight;
  String get themeDark;
  String get themeSystem;
  String get feedFindServicesNearYou;
  String get coinsLabel;
  String get serviceSaved;
  String get removedFromSaves;
  String get drawerLoadError;
  String get signInToPrefix;
  String get guestAuthBody;
  String get registerLabel;
  String get browseServicesPrimary;
  String get searchServicesLabel;
  String get continueBrowsingGuest;
}

// ─────────────────────────────────────────────────────────────────────────────
// ENGLISH
// ─────────────────────────────────────────────────────────────────────────────
class _EnStrings extends _Strings {
  // Welcome
  @override String get welcomeTitle        => 'AgentWanga';
  @override String get welcomeSubtitle     => 'Find services • Offer expertise • Secure deals • Get paid safely';
  @override String get findServices        => 'Find a Service';
  @override String get findServicesSubtitle => 'Browse trusted local providers near you';
  @override String get listYourService     => 'List your Service';
  @override String get listYourServiceSubtitle => 'Reach clients across Malawi';
  @override String get alreadyHaveAccount  => 'Already have an account?';
  @override String get signIn              => 'Sign In';
  @override String get getStarted          => 'Get Started';
  @override String get welcomeHeroHeadline => 'Find the Right\nPerson for\nAny Job.';
  @override String get welcomeEyebrow      => 'TRUSTED IN MALAWI';
  @override String get welcomeTagVerified  => 'Verified providers';
  @override String get welcomeTagAcrossMalawi => 'Across Malawi';
  @override String get welcomeTagChat      => 'Chat before you hire';
  @override String get welcomeOfferService => 'Offer a Service';
  @override String get welcomeBrowse       => 'Browse';

  // Auth
  @override String get createAccount   => 'Create Account';
  @override String get signInTitle     => 'Sign In';
  @override String get email           => 'Email';
  @override String get password        => 'Password';
  @override String get fullName        => 'Full Name';
  @override String get continueText    => 'Continue';
  @override String get orContinueWith  => 'or continue with';
  @override String get forgotPassword  => 'Forgot password?';
  @override String get noAccount       => 'Don\'t have an account?';
  @override String get haveAccount     => 'Already have an account?';

  // Shell nav
  @override String get navFeed      => 'Home';
  @override String get navRequests  => 'Requests';
  @override String get navCreate    => 'Create';
  @override String get navChats     => 'Chats';
  @override String get navProfile   => 'Profile';

  // Feed
  @override String get feedGreetingMorning   => 'Good morning';
  @override String get feedGreetingAfternoon => 'Good afternoon';
  @override String get feedGreetingEvening   => 'Good evening';
  @override String get popularServices  => 'Popular Services';
  @override String get recentServices   => 'Recent Services';
  @override String get trendingNow      => 'Trending Now';
  @override String get topProviders     => 'Top Providers';
  @override String get seeAll           => 'See all';
  @override String get browseAll        => 'Browse all';
  @override String get searchHint       => 'Search services...';
  @override String get exploreMap       => 'Explore map';
  @override String get savedByPeople    => 'Saved by People Like You';

  // Requests
  @override String get noOpenRequests       => 'No open service requests';
  @override String get noOpenRequestsSub    => 'Post a request and let providers come to you';
  @override String get postServiceRequest   => 'Post a Service Request';
  @override String get noOpenRequestsAgent  => 'No open requests yet';
  @override String get noOpenRequestsAgentSub => 'Client requests will appear here. List your services so clients can find you.';
  @override String get listAService         => 'List a Service';
  @override String get browseClientRequests => 'Requests';

  // Listing detail
  @override String get category    => 'Category';
  @override String get tags        => 'Tags';
  @override String get location    => 'Location';
  @override String get description => 'Description';
  @override String get message     => 'Message';
  @override String get howPaymentsWork => 'How payments work';
  @override String get howPaymentsWorkBody =>
      'Payment terms are agreed directly between client and provider. '
      'AgentWanga does not process client-to-provider payments. '
      'If you have a dispute after a job is marked complete, report it to '
      'AgentWanga support within 48 hours via Settings › Help & Disputes.';

  // Messages
  @override String get messages              => 'Messages';
  @override String get searchConversations   => 'Search conversations...';
  @override String get send                  => 'Send';
  @override String get whatDoYouNeed         => 'What do you need?';
  @override String get whatDoYouNeedHint     =>
      'Tell the provider what you need, your timeline, and any special requirements...';

  // Settings
  @override String get settings       => 'Settings';
  @override String get appearance     => 'Appearance';
  @override String get language       => 'Language';
  @override String get english        => 'English';
  @override String get chichewa       => 'Chichewa';
  @override String get account        => 'Account';
  @override String get notifications  => 'Notifications';
  @override String get helpAndSupport => 'Help & Support';
  @override String get signOut        => 'Sign Out';
  @override String get darkMode       => 'Dark Mode';

  // Create
  @override String get createSheet       => 'What would you like to do?';
  @override String get listService       => 'List a Service';
  @override String get listServiceSub    => 'Advertise your service and attract clients';
  @override String get requestService    => 'Request a Service';
  @override String get requestServiceSub => 'Post a service request and receive proposals';

  // Language toggle
  @override String get languageToggleTooltip => 'Change language / Sinthani chinenero';

  // App-wide UI strings
  @override String get browsingAsGuest => 'Browsing as guest';
  @override String get signInToAccess => 'Sign in to access all features';
  @override String get createAccountLabel => 'Create Account';
  @override String get theme => 'Theme';
  @override String get proLabel => 'Pro';
  @override String get retry => 'Retry';
  @override String get tryAgain => 'Try Again';
  @override String get cancel => 'Cancel';
  @override String get save => 'Save';
  @override String get saveChanges => 'Save Changes';
  @override String get editLabel => 'Edit';
  @override String get deleteLabel => 'Delete';
  @override String get back => 'Back';
  @override String get closeLabel => 'Close';
  @override String get submitLabel => 'Submit';
  @override String get updateLabel => 'Update';
  @override String get addLabel => 'Add';
  @override String get postLabel => 'Post';
  @override String get viewLabel => 'View';
  @override String get clearLabel => 'Clear';
  @override String get refreshLabel => 'Refresh';
  @override String get upgradeLabel => 'Upgrade';
  @override String get skipForNow => 'Skip for now';
  @override String get loadMore => 'Load more';
  @override String get reanalyse => 'Re-analyse';
  @override String get regenerate => 'Redo';
  @override String get applyAIVersion => 'Apply AI Version';
  @override String get useThis => 'Use This';
  @override String get redo => 'Redo';
  @override String get withdraw => 'Withdraw';
  @override String get promote => 'Promote';
  @override String get promoted => 'Promoted';
  @override String get reply => 'Reply';
  @override String get replyingTo => 'Replying to';
  @override String get replyingToMsg => 'Replying to message';
  @override String get sendLabel => 'Send';
  @override String get sendingDots => 'Sending...';
  @override String get sendingEllipsis => 'Sending…';
  @override String get sentExclaim => 'Sent!';
  @override String get copied => 'Copied';
  @override String get verifyNow => 'Verify now';
  @override String get continueSetup => 'Continue setup';
  @override String get skipSetup => 'Skip setup?';
  @override String get somethingWentWrong => 'Something went wrong';
  @override String get noInternetConnection => 'No internet connection';
  @override String get offlineShowingCached => 'Offline — showing cached chats';
  @override String get showingCachedData => 'Showing cached data';
  @override String get showingCachedReconnect => 'Showing cached data — reconnect to refresh';
  @override String get connectToLoad => 'Connect to load this profile';
  @override String get checkConnectionRetry => 'Check your connection and try again';
  @override String get checkConnectionDot => 'Check your connection and try again.';
  @override String get profileNotFound => 'Profile not found';
  @override String get profileNotFoundDot => 'Profile not found.';
  @override String get serviceNotFound => 'Service not found';
  @override String get conversationNotFound => 'Conversation not found';
  @override String get requestNotFoundDot => 'Request not found.';
  @override String get postNotFound => 'Post not found';
  @override String get dealNotFound => 'Deal not found';
  @override String get errorLoadingProfile => 'Error loading profile';
  @override String get failedLoadProfile => 'Failed to load profile.';
  @override String get errorLoadingServices => 'Error loading services';
  @override String get errorLoadingReviews => 'Error loading reviews';
  @override String get couldNotLoadProfiles => 'Could not load profiles';
  @override String get couldNotLoadDeals => 'Could not load deals';
  @override String get couldNotLoadRequests => 'Could not load your requests. Please try again.';
  @override String get couldNotLoadServices => 'Could not load your services. Please try again.';
  @override String get couldNotLoadSaved => 'Could not load saved services';
  @override String get couldNotLoadReviews => 'Could not load reviews';
  @override String get couldNotLoadReviewsDot => 'Could not load reviews. Please try again.';
  @override String get couldNotLoadNotifs => 'Could not load notifications';
  @override String get couldNotLoadConvo => 'Could not load conversation. Please try again.';
  @override String get couldNotOpenChat => 'Could not open chat. Please try again.';
  @override String get couldNotUpdate => 'Could not update. Try again.';
  @override String get couldNotUpdateDeal => 'Could not update deal. Please try again.';
  @override String get couldNotPostRequest => 'Could not post request. Please try again.';
  @override String get couldNotLoadCategories => 'Could not load categories';
  @override String get failedUpdatePost => 'Failed to update post';
  @override String get failedDeletePost => 'Failed to delete post';
  @override String get failedPostComment => 'Failed to post comment';
  @override String get failedSend => 'Failed to send. Please try again.';
  @override String get actionFailed => 'Action failed. Please try again.';
  @override String get myMessages => 'Messages';
  @override String get myDeals => 'Deals';
  @override String get myRequests => 'Requests';
  @override String get myServices => 'Services';
  @override String get notificationsTitle => 'Notifications';
  @override String get serviceRequestsTitle => 'Service Requests';
  @override String get browseServicesLabel => 'Browse Services';
  @override String get browseAllLabel => 'Browse All';
  @override String get allServicesLabel => 'All Services';
  @override String get allProvidersLabel => 'All Providers';
  @override String get savedTitle => 'Saved';
  @override String get dealDetailsTitle => 'Deal Details';
  @override String get proposalsTitle => 'Proposals';
  @override String get myProposalsTitle => 'Proposals';
  @override String get reviewsTitle => 'Reviews';
  @override String get leaveReviewTitle => 'Leave a Service Review';
  @override String get agentWangaPro => 'AgentWanga Pro';
  @override String get postServiceRequestBtn => 'Post a Service Request';
  @override String get editProfileTitle => 'Edit Profile';
  @override String get getVerifiedTitle => 'Get Verified';
  @override String get verificationStatusTitle => 'Verification Status';
  @override String get trustedBadgeTitle => 'Trusted Badge';
  @override String get reportAccountLabel => 'Report account';
  @override String get reportThisService => 'Report this service';
  @override String get reportAccountTitle => 'Report Account';
  @override String get submitReportBtn => 'Submit Report';
  @override String get submitDisputeBtn => 'Submit Dispute';
  @override String get raiseDisputeTitle => 'Raise a Service Dispute';
  @override String get viewProfileLabel => 'View Profile';
  @override String get viewProviderProfile => 'View Provider Profile →';
  @override String get viewLinkedService => 'View linked service';
  @override String get viewDealLabel => 'View Deal';
  @override String get viewProPlans => 'View Pro Plans';
  @override String get openChatLabel => 'Open Chat';
  @override String get manageLabel => 'Manage';
  @override String get trackDealLabel => 'Track the Deal';
  @override String get sendProposalBtn => 'Send Proposal';
  @override String get sendAProposalBtn => 'Send a Proposal';
  @override String get acceptProposalTitle => 'Accept Proposal?';
  @override String get declineLabel => 'Decline';
  @override String get withdrawProposalTitle => 'Withdraw Proposal?';
  @override String get sendTipLabel => 'Send tip';
  @override String get tipSentLabel => 'Tip sent';
  @override String get tipSentExclaim => 'Tip sent!';
  @override String get startVerification => 'Start Verification';
  @override String get proFeatureLabel => 'Pro Feature';
  @override String get unlockEveryFeature => 'Unlock every feature and grow your business faster';
  @override String get cancelAnytime => 'Cancel anytime · No hidden fees';
  @override String get upgradeToSeeProfile => 'Upgrade to see who views your profile';
  @override String get upgradeToProBtn => 'Upgrade to Pro';
  @override String get analyticsProFeature => 'Analytics is a Pro Feature';
  @override String get priorityPlacement => 'Priority placement, promotion credits & more.';
  @override String get profileCompletenessLabel => 'Profile Completeness';
  @override String get profileViewsLabel => 'Profile Views';
  @override String get seeProfileViewers => 'See who viewed your profile in the last 30 days';
  @override String get badgePendingLabel => 'Badge pending';
  @override String get proTagLabel => 'PRO';
  @override String get verifiedProviderLabel => 'Verified service provider';
  @override String get noServicesYet => 'No services yet';
  @override String get noReviewsYet => 'No reviews yet';
  @override String get reviewsAfterDeals => 'Reviews will appear here after completed deals';
  @override String get noSavedServices => 'No saved services yet — start exploring!';
  @override String get saveBrowseHint => 'Save services and providers to find them here';
  @override String get yourMessagesHere => 'Your messages live here';
  @override String get noMessagesYet => 'No messages yet';
  @override String get sendMessageToStart => 'Send a message to start the conversation';
  @override String get allCaughtUp => "You're all caught up!";
  @override String get markAllRead => 'Mark all read';
  @override String get filterByDealStage => 'Filter by deal stage';
  @override String get camera => 'Camera';
  @override String get gallery => 'Gallery';
  @override String get chooseFromGallery => 'Choose from gallery';
  @override String get takePhoto => 'Take a photo';
  @override String get removePhoto => 'Remove photo';
  @override String get addPhotosFree2Pro8 => 'Add photos (free: 2, Pro: 8)';
  @override String get addUpTo10Photos => 'Add up to 10 photos';
  @override String get addNewImages => 'Add New Images';
  @override String get tapToAddPhotos => 'Tap to add more photos';
  @override String get tapToRetry => 'Tap to retry';
  @override String get setAgreedPrice => 'Set agreed price (required)';
  @override String get describeOfferFree5 => 'Describe your offer. Up to 5 free proposals per month.';
  @override String get describeOffer => 'Describe your offer.';
  @override String get proposalMin50Chars => 'Please write at least 50 characters. Tell the client more about your offer.';
  @override String get proposalSentNotified => 'Proposal sent! The client has been notified.';
  @override String get proposalDeclinedNotified => 'Proposal declined. The provider has been notified.';
  @override String get proposalAcceptedOpenChat => 'Your proposal was accepted! Open the chat to get started.';
  @override String get proposalNotSelected => 'Your proposal was not selected for this request.';
  @override String get youWithdrewProposal => 'You withdrew this proposal.';
  @override String get requestClosed => 'This request is closed and no longer accepting proposals.';
  @override String get hiredTag => 'Hired';
  @override String get aiChatAssistant => 'AI Chat Assistant';
  @override String get aiListingOptimiser => 'AI Listing Optimiser';
  @override String get aiProposalAnalysis => 'AI Proposal Analysis';
  @override String get aiProposalWriter => 'AI Proposal Writer';
  @override String get aiReplyLabel => 'AI Reply';
  @override String get aiRequestWriter => 'AI Request Writer';
  @override String get aiReviewReply => 'AI Review Reply';
  @override String get aiServiceOptimiser => 'AI Service Optimiser';
  @override String get smartAgentMatcher => 'Smart Agent Matcher';
  @override String get rewriteListingHint => 'Rewrite your listing to attract more clients · Pro · 20 coins';
  @override String get readingAllProposals => 'Reading all proposals…';
  @override String get writingProposal => 'Writing your proposal…';
  @override String get typeRoughIdeaRewrite => 'Type a rough idea — AI rewrites your full request';
  @override String get typeRoughIdeaWrite => 'Type a rough idea — AI writes your full request';
  @override String get whatNeedHelpWriting => 'What do you need help writing?';
  @override String get tapQuickPrompt => 'Tap a quick prompt or type below.';
  @override String get aboutThePlatform => 'About the Platform';
  @override String get aboutThisProvider => 'About this service provider';
  @override String get budgetRange => 'Budget range (MWK)';
  @override String get findExistingProviders => 'Find existing providers for this';
  @override String get whyReporting => 'Why are you reporting this?';
  @override String get reasonForReport => 'Reason for report';
  @override String get reportSubmitted => 'Report submitted. Thank you.';
  @override String get submitReportToTeam => 'Submit a report to our safety team';
  @override String get uploadNationalId => 'Please upload your National ID';
  @override String get takeSelfieWithId => 'Please take a selfie holding your ID';
  @override String get bothDocsRequired => 'Both documents are required to verify your identity.';
  @override String get previousRejected => 'Previous verification rejected';
  @override String get tipsForApproval => 'Tips for approval';
  @override String get freeTakesLess2Min => 'Free · Takes less than 2 minutes';
  @override String get noPaymentRequired => '100% Free — No payment required';
  @override String get verificationInProgress => 'Verification in progress';
  @override String get verifiedBadgeActive => 'Your Trusted badge is now active on your profile. Clients can see you are a verified provider.';
  @override String get verificationOnlyProviders => 'Verification is only available for service providers.';
  @override String get proOnlyProviders => 'Pro subscription is only available for service providers.';
  @override String get onlyProvidersCanList => 'Only service providers can list services.';
  @override String get providersCannotBook => "You can't book your own listing.";
  @override String get providersCannotPost => 'Providers cannot post service requests.';
  @override String get serviceProvidersCannotManage => 'Service providers cannot manage client requests.';
  @override String get requestDeleted => 'Request deleted';
  @override String get requestRenewed30 => 'Request renewed for 30 days!';
  @override String get requestUpdated => 'Request updated successfully.';
  @override String get postDeleted => 'Post deleted';
  @override String get postUpdated => 'Post updated';
  @override String get profileUpdatedSuccess => 'Profile updated successfully';
  @override String get reviewSubmittedThanks => 'Review submitted — thank you!';
  @override String get leaveReviewBtn => 'Leave a Review';
  @override String get maybeLater => 'Maybe Later';
  @override String get yesCompleteDeal => 'Yes — complete the deal';
  @override String get noRaiseIssue => 'No — raise an issue';
  @override String get refCopied => 'Reference copied to clipboard';
  @override String get preferencesSaved => 'Preferences saved';
  @override String get photoPostsProFeature => 'Photo posts are a Pro feature. Upgrade to add images.';
  @override String get beFirstToComment => 'Be the first to comment';
  @override String get wouldRecommend => 'Would you recommend this provider?';
  @override String get wouldHireAgain => 'Would you hire this provider again?';
  @override String get selectStarRating => 'Please select a star rating';
  @override String get ratingTrendData => 'Rating trend data';
  @override String get clientRetentionRate => 'Client Retention Rate';
  @override String get completeDealsTopServices => 'Complete deals to see your top services';
  @override String get topServicesUnlocked => 'Top services data available once unlocked';
  @override String get browseRequestsSendProposal => 'Browse requests and send your proposal';
  @override String get sendCoinsKudos => 'Send coins + a public kudos on their profile.';
  @override String get nearestFirst => 'Nearest first';
  @override String get priceLowHigh => 'Price: Low → High';
  @override String get priceHighLow => 'Price: High → Low';
  @override String get tryZoomingOut => 'Try zooming out or changing filters';
  @override String get loadingServices => 'Loading services…';
  @override String get findingLocation => 'Finding your location…';
  @override String get locationRequired => 'Location Access Required';
  @override String get locationHelp => 'This helps us show service providers near you';
  @override String get signInToFollow => 'Sign in to follow service providers';
  @override String get signInToConnect => 'Sign in to connect with clients';
  @override String get goBack => 'Go Back';
  @override String get goToDeals => 'Go to Deals';
  @override String get recommendedLabel => 'Recommended';
  @override String get clearSearch => 'Clear search';
  @override String get renew30d => 'Renew 30d';
  @override String get liveLabel => 'LIVE';
  @override String get healthDetails => 'Health Details';
  @override String get aiOptimise => 'Optimise';
  @override String get listingNeedsWork => 'Listing Needs Work';
  @override String get gotIt => 'Got it';
  @override String get selectProvider => 'Select provider';
  @override String get upgradeFor100km => 'Upgrade for 100 km';
  @override String get responseRateProFeature => 'Response rate filter is a Pro feature';
  @override String get verifiedOnlyProFeature => 'Verified-only filter is a Pro feature';
  @override String get backToProfile => 'Back to profile';
  @override String get changePassword => 'Change Password';
  @override String get chatTitle => 'Chat';
  @override String get messageLabel => 'Message';
  @override String get offlineReadOnly => 'Chat is read-only while offline';
  @override String get getYourTrustedBadge => 'Get your Trusted badge';
  @override String get verifyIdentityFree => 'Verify your identity — free, takes 2 minutes';
  @override String get amountMinCoins => 'Amount (min 10 coins)';
  @override String get signInToAccessFeatures => 'Sign in to access all features';
  @override String get connect => 'Connect with businesses, share insights & grow your professional network.';
  @override String get postAReq => 'Post a Service Request';
  @override String get acceptDealLabel => 'Accept deal';
  @override String get startWorkLabel => 'Start work';
  @override String get markDeliveredLabel => 'Mark delivered';
  @override String get viewDeal => 'View';
  @override String get dealsNeedAttention => 'deals need your attention';
  @override String get dealNeedsAttention => 'deal needs your attention';
  @override String get directDealLabel => 'Direct deal';

  @override String get navMenu => 'Menu';
  @override String get drawerActivity => 'Activity';
  @override String get savedServicesLabel => 'Saved';
  @override String get paymentsLabel => 'Payments';
  @override String get providerToolsSection => 'Provider Tools';
  @override String get dashboardLabel => 'Dashboard';
  @override String get verificationBadgeLabel => 'Verification Badge';
  @override String get pendingLabel => 'Pending';
  @override String get settingsSection => 'Settings';
  @override String get privacySecurityLabel => 'Privacy & Security';
  @override String get blockedUsersLabel => 'Blocked Users';
  @override String get supportSection => 'Support';
  @override String get helpCenterLabel => 'Help Center';
  @override String get aboutAgentWangaLabel => 'About';
  @override String get signOutConfirmTitle => 'Sign out?';
  @override String get signOutConfirmBody =>
      'You will be returned to the welcome screen and need to sign in again.';
  @override String get providerRoleLabel => 'Provider';
  @override String get clientRoleLabel => 'Client';
  @override String get themeLight => 'Light';
  @override String get themeDark => 'Dark';
  @override String get themeSystem => 'System';
  @override String get feedFindServicesNearYou => 'Find services near you';
  @override String get coinsLabel => 'Coins';
  @override String get serviceSaved => 'Saved';
  @override String get removedFromSaves => 'Removed from saves';
  @override String get drawerLoadError => 'Could not load your profile';
  @override String get signInToPrefix => 'Sign in to';
  @override String get guestAuthBody =>
      'Create a free account or sign in to access this feature.';
  @override String get registerLabel => 'Create Account';
  @override String get browseServicesPrimary => 'Browse Services';
  @override String get searchServicesLabel => 'Search services';
  @override String get continueBrowsingGuest => 'Continue browsing as guest';
}

// ─────────────────────────────────────────────────────────────────────────────
// CHICHEWA (Nyanja)
// ─────────────────────────────────────────────────────────────────────────────
class _NyStrings extends _Strings {
  // Welcome
  @override String get welcomeTitle        => 'AgentWanga';
  @override String get welcomeSubtitle     => 'Peza ntchito • Pereka luso • Konzekani makolo • Lipani mwadzipatulamo';
  @override String get findServices        => 'Peza Ntchito';
  @override String get findServicesSubtitle => 'Onani ogwiritsa ntchito ozindikika pafupi nanu';
  @override String get listYourService     => 'Lembetsa Ntchito Yako';
  @override String get listYourServiceSubtitle => 'Fika kwa ogula padziko lonse la Malawi';
  @override String get alreadyHaveAccount  => 'Kale muli ndi akaunti?';
  @override String get signIn              => 'Lowani';
  @override String get getStarted          => 'Yambani';
  @override String get welcomeHeroHeadline => 'Pezani Munthu\nWoyenera\nNtchito Iliyonse.';
  @override String get welcomeEyebrow      => 'OKHULUPIRIKA KU MALAWI';
  @override String get welcomeTagVerified  => 'Ogwiritsa ntchito ozindikika';
  @override String get welcomeTagAcrossMalawi => 'Padziko lonse la Malawi';
  @override String get welcomeTagChat      => 'Yankhulani musanagule';
  @override String get welcomeOfferService => 'Pereka Ntchito';
  @override String get welcomeBrowse       => 'Onani';

  // Auth
  @override String get createAccount   => 'Pangani Akaunti';
  @override String get signInTitle     => 'Lowani';
  @override String get email           => 'Imelo';
  @override String get password        => 'Chinsinsi';
  @override String get fullName        => 'Dzina Lonse';
  @override String get continueText    => 'Pitilizani';
  @override String get orContinueWith  => 'kapena pitilizani ndi';
  @override String get forgotPassword  => 'Mwayiwala chinsinsi?';
  @override String get noAccount       => 'Mulibe akaunti?';
  @override String get haveAccount     => 'Kale muli ndi akaunti?';

  // Shell nav
  @override String get navFeed      => 'Kunyumba';
  @override String get navRequests  => 'Zopempha';
  @override String get navCreate    => 'Panga';
  @override String get navChats     => 'Meseji';
  @override String get navProfile   => 'Mbiri';

  // Feed
  @override String get feedGreetingMorning   => 'Mwauka bwanji';
  @override String get feedGreetingAfternoon => 'Mwasuka bwanji';
  @override String get feedGreetingEvening   => 'Mwachiswe bwanji';
  @override String get popularServices  => 'Ntchito Zodziwika';
  @override String get recentServices   => 'Ntchito Zatsopano';
  @override String get trendingNow      => 'Zotchuka Tsopano';
  @override String get topProviders     => 'Ogwiritsa Ntchito Oyamba';
  @override String get seeAll           => 'Onani zonse';
  @override String get browseAll        => 'Onani zonse';
  @override String get searchHint       => 'Sakani ntchito...';
  @override String get exploreMap       => 'Onani mapu';
  @override String get savedByPeople    => 'Zosungidwa ndi Anthu Monga Inu';

  // Requests
  @override String get noOpenRequests       => 'Palibe zopempha za ntchito';
  @override String get noOpenRequestsSub    => 'Pemphani ntchito ndipo ogwiritsa ntchito adzabwere kwa inu';
  @override String get postServiceRequest   => 'Pempha Ntchito';
  @override String get noOpenRequestsAgent  => 'Palibe zopempha';
  @override String get noOpenRequestsAgentSub => 'Zopempha za ogula zidzawonekera pano. Lembetsani ntchito yanu kuti ogula akupeze.';
  @override String get listAService         => 'Lembetsa Ntchito';
  @override String get browseClientRequests => 'Onani Zopempha za Ogula';

  // Listing detail
  @override String get category    => 'Gulu';
  @override String get tags        => 'Mawu Ofananira';
  @override String get location    => 'Malo';
  @override String get description => 'Mfotokozero';
  @override String get message     => 'Meseji';
  @override String get howPaymentsWork => 'Malo amagwirira bwanji';
  @override String get howPaymentsWorkBody =>
      'Ndondomeko ya malipiro imagonjezedwa pakati pa ogula ndi wogwiritsa ntchito. '
      'AgentWanga sikupereka malipiro pakati pawo. '
      'Ngati muli ndi chikwangwani pambuyo pa ntchito, tchalani kwa AgentWanga mu maola 48 kudzera mu Zikhazikiko › Thandizo.';

  // Messages
  @override String get messages              => 'Meseji';
  @override String get searchConversations   => 'Sakani zokambirana...';
  @override String get send                  => 'Tumizani';
  @override String get whatDoYouNeed         => 'Mufuna chiyani?';
  @override String get whatDoYouNeedHint     =>
      'Uzani wogwiritsa ntchito chimene mufuna, nthawi yanu, ndi zosankha zapadera...';

  // Settings
  @override String get settings       => 'Zikhazikiko';
  @override String get appearance     => 'Maonekedwe';
  @override String get language       => 'Chinenero';
  @override String get english        => 'Chingerezi';
  @override String get chichewa       => 'Chichewa';
  @override String get account        => 'Akaunti';
  @override String get notifications  => 'Zindikirani';
  @override String get helpAndSupport => 'Thandizo';
  @override String get signOut        => 'Tulukai';
  @override String get darkMode       => 'Mdima';

  // Create
  @override String get createSheet       => 'Mufuna kuchita chiyani?';
  @override String get listService       => 'Lembetsa Ntchito';
  @override String get listServiceSub    => 'Lalikireni ntchito yanu ndikukopa ogula';
  @override String get requestService    => 'Pempha Ntchito';
  @override String get requestServiceSub => 'Pemphani ntchito ndikulandira zopempha';

  // Language toggle
  @override String get languageToggleTooltip => 'Change language / Sinthani chinenero';

  // App-wide UI strings
  @override String get browsingAsGuest => 'Kuona monga mlendo';
  @override String get signInToAccess => 'Lowani kuti mugwiritse zonse';
  @override String get createAccountLabel => 'Pangani Akaunti';
  @override String get theme => 'Maonekedwe';
  @override String get proLabel => 'Pro';
  @override String get retry => 'Yesaninso';
  @override String get tryAgain => 'Yesaninso';
  @override String get cancel => 'Lekani';
  @override String get save => 'Sungani';
  @override String get saveChanges => 'Sungani Zosintha';
  @override String get editLabel => 'Sintha';
  @override String get deleteLabel => 'Chotsani';
  @override String get back => 'Bwererani';
  @override String get closeLabel => 'Tsekani';
  @override String get submitLabel => 'Tumizani';
  @override String get updateLabel => 'Sankhulani';
  @override String get addLabel => 'Onjezani';
  @override String get postLabel => 'Tumizani';
  @override String get viewLabel => 'Onani';
  @override String get clearLabel => 'Chotsani';
  @override String get refreshLabel => 'Vomezani';
  @override String get upgradeLabel => 'Kukweza';
  @override String get skipForNow => 'Dutsani pano';
  @override String get loadMore => 'Onjezani';
  @override String get reanalyse => 'Yesaninso';
  @override String get regenerate => 'Pangani Kachiwiri';
  @override String get applyAIVersion => 'Gwiritsani Njira ya AI';
  @override String get useThis => 'Gwiritsani Ichi';
  @override String get redo => 'Bwezani';
  @override String get withdraw => 'Chotsani';
  @override String get promote => 'Kukwezani';
  @override String get promoted => 'Kukwezidwa';
  @override String get reply => 'Yankha';
  @override String get replyingTo => 'Yankha kwa';
  @override String get replyingToMsg => 'Yankha kwa meseji';
  @override String get sendLabel => 'Tumizani';
  @override String get sendingDots => 'Kutumiza...';
  @override String get sendingEllipsis => 'Kutumiza…';
  @override String get sentExclaim => 'Zatumizidwa!';
  @override String get copied => 'Kukopedwa';
  @override String get verifyNow => 'Tsimikizani tsopano';
  @override String get continueSetup => 'Pitirizani kukonza';
  @override String get skipSetup => 'Dutsani kukonza?';
  @override String get somethingWentWrong => 'Chinachake chachitika';
  @override String get noInternetConnection => 'Kulibe intaneti';
  @override String get offlineShowingCached => 'Offline — kuonetsa zokumbukidwa';
  @override String get showingCachedData => 'Kuonetsa data yokumbukidwa';
  @override String get showingCachedReconnect => 'Kuonetsa data yokumbukidwa — kumatso';
  @override String get connectToLoad => 'Kumatso kuti mutembele mbiri';
  @override String get checkConnectionRetry => 'Onani kumatso kwanu ndikuyesaninso';
  @override String get checkConnectionDot => 'Onani kumatso kwanu ndikuyesaninso.';
  @override String get profileNotFound => 'Mbiri sinapezeke';
  @override String get profileNotFoundDot => 'Mbiri sinapezeke.';
  @override String get serviceNotFound => 'Ntchito sinapezeke';
  @override String get conversationNotFound => 'Kuyankhu sikunapezeke';
  @override String get requestNotFoundDot => 'Zopempha sizinapezeke.';
  @override String get postNotFound => 'Zolemba sizinapezeke';
  @override String get dealNotFound => 'Mgwirizano supezeka';
  @override String get errorLoadingProfile => 'Cholakwa pakukonkha mbiri';
  @override String get failedLoadProfile => 'Kukonkha mbiri kwaphonya.';
  @override String get errorLoadingServices => 'Cholakwa pakukonkha ntchito';
  @override String get errorLoadingReviews => 'Cholakwa pakukonkha ndemanga';
  @override String get couldNotLoadProfiles => 'Sizinathe kukonkha mabiri';
  @override String get couldNotLoadDeals => 'Sizinathe kukonkha mgwirizano';
  @override String get couldNotLoadRequests => 'Sizinathe kukonkha zopempha zanu. Yesaninso.';
  @override String get couldNotLoadServices => 'Sizinathe kukonkha ntchito zanu. Yesaninso.';
  @override String get couldNotLoadSaved => 'Sizinathe kukonkha ntchito zosungidwa';
  @override String get couldNotLoadReviews => 'Sizinathe kukonkha ndemanga';
  @override String get couldNotLoadReviewsDot => 'Sizinathe kukonkha ndemanga. Yesaninso.';
  @override String get couldNotLoadNotifs => 'Sizinathe kukonkha zindikirani';
  @override String get couldNotLoadConvo => 'Sizinathe kukonkha kuyankhu. Yesaninso.';
  @override String get couldNotOpenChat => 'Sizinathe kutsegula chat. Yesaninso.';
  @override String get couldNotUpdate => 'Sizinathe kusinthitsa. Yesaninso.';
  @override String get couldNotUpdateDeal => 'Sizinathe kusinthitsa mgwirizano. Yesaninso.';
  @override String get couldNotPostRequest => 'Sizinathe kutumiza zopempha. Yesaninso.';
  @override String get couldNotLoadCategories => 'Sizinathe kukonkha magulu';
  @override String get failedUpdatePost => 'Kusinthitsa zolemba kwaphonya';
  @override String get failedDeletePost => 'Kuchotsa zolemba kwaphonya';
  @override String get failedPostComment => 'Kutumiza ndemanga kwaphonya';
  @override String get failedSend => 'Kutumiza kwaphonya. Yesaninso.';
  @override String get actionFailed => 'Nchito yaphonya. Yesaninso.';
  @override String get myMessages => 'Meseji';
  @override String get myDeals => 'Mgwirizano Wanga';
  @override String get myRequests => 'Zopempha Zanga za Ntchito';
  @override String get myServices => 'Ntchito Zanga';
  @override String get notificationsTitle => 'Zindikirani';
  @override String get serviceRequestsTitle => 'Zopempha za Ntchito';
  @override String get browseServicesLabel => 'Onani Ntchito';
  @override String get browseAllLabel => 'Onani Zonse';
  @override String get allServicesLabel => 'Ntchito Zonse';
  @override String get allProvidersLabel => 'Ogwiritsa Ntchito Onse';
  @override String get savedTitle => 'Zosungidwa';
  @override String get dealDetailsTitle => 'Makhalidwe a Mgwirizano';
  @override String get proposalsTitle => 'Maganizo';
  @override String get myProposalsTitle => 'Maganizo Anga';
  @override String get reviewsTitle => 'Ndemanga';
  @override String get leaveReviewTitle => 'Siyani Ndemanga ya Ntchito';
  @override String get agentWangaPro => 'AgentWanga Pro';
  @override String get postServiceRequestBtn => 'Tumizani Zopempha za Ntchito';
  @override String get editProfileTitle => 'Sintha Mbiri';
  @override String get getVerifiedTitle => 'Tsimikiziwani';
  @override String get verificationStatusTitle => 'Mkhalidwe wa Kutsimikiza';
  @override String get trustedBadgeTitle => 'Chizindikiro Chokhulupirika';
  @override String get reportAccountLabel => 'Chenjezani Akaunti';
  @override String get reportThisService => 'Chenjezani ntchito iyi';
  @override String get reportAccountTitle => 'Chenjezani Akaunti';
  @override String get submitReportBtn => 'Tumizani Mlaliki';
  @override String get submitDisputeBtn => 'Tumizani Chikwangwani';
  @override String get raiseDisputeTitle => 'Tolani Chikwangwani cha Ntchito';
  @override String get viewProfileLabel => 'Onani Mbiri';
  @override String get viewProviderProfile => 'Onani Mbiri ya Wogwiritsa →';
  @override String get viewLinkedService => 'Onani ntchito yolumikizidwa';
  @override String get viewDealLabel => 'Onani Mgwirizano';
  @override String get viewProPlans => 'Onani Mapulani a Pro';
  @override String get openChatLabel => 'Tsegulan Chat';
  @override String get manageLabel => 'Lawulani';
  @override String get trackDealLabel => 'Tsatsirani Mgwirizano';
  @override String get sendProposalBtn => 'Tumizani Ganizo';
  @override String get sendAProposalBtn => 'Tumizani Ganizo';
  @override String get acceptProposalTitle => 'Langizani Ganizo?';
  @override String get declineLabel => 'Kanani';
  @override String get withdrawProposalTitle => 'Chotsani Ganizo?';
  @override String get sendTipLabel => 'Tumizani nsanja';
  @override String get tipSentLabel => 'Nsanja yatumizidwa';
  @override String get tipSentExclaim => 'Nsanja yatumizidwa!';
  @override String get startVerification => 'Yambani Kutsimikiza';
  @override String get proFeatureLabel => 'Nkhani ya Pro';
  @override String get unlockEveryFeature => 'Masula zinthu zonse ndikukula bizinesi yanu msanga';
  @override String get cancelAnytime => 'Lekani nthawi iliyonse · Palibe ndalama zobisa';
  @override String get upgradeToSeeProfile => 'Kukweza kuti muone amene aona mbiri yanu';
  @override String get upgradeToProBtn => 'Kukweza ku Pro';
  @override String get analyticsProFeature => 'Analytics ndi ya Pro';
  @override String get priorityPlacement => 'Malo oyamba, ndalama zolalikirira & zina.';
  @override String get profileCompletenessLabel => 'Kukwanira kwa Mbiri';
  @override String get profileViewsLabel => 'Kuonedwa kwa Mbiri';
  @override String get seeProfileViewers => 'Onani amene aona mbiri yanu masiku 30 apitayo';
  @override String get badgePendingLabel => 'Chizindikiro chotchinikhirika';
  @override String get proTagLabel => 'PRO';
  @override String get verifiedProviderLabel => 'Wogwiritsa ntchito wotsimikizidwa';
  @override String get noServicesYet => 'Palibe ntchito';
  @override String get noReviewsYet => 'Palibe ndemanga';
  @override String get reviewsAfterDeals => 'Ndemanga zidzawoneka pambuyo pa mgwirizano womalizidwa';
  @override String get noSavedServices => 'Palibe ntchito zosungidwa — yambani kufunafuna!';
  @override String get saveBrowseHint => 'Sungani ntchito kuti muzipeze pano';
  @override String get yourMessagesHere => 'Meseji yanu ili pano';
  @override String get noMessagesYet => 'Palibe meseji';
  @override String get sendMessageToStart => 'Tumizani meseji kuyambisa kuyankhu';
  @override String get allCaughtUp => 'Mwafikira zonse!';
  @override String get markAllRead => 'Lemba zonse kuti zawerengwa';
  @override String get filterByDealStage => 'Sefa malinga ndi gawo la mgwirizano';
  @override String get camera => 'Kamera';
  @override String get gallery => 'Galari';
  @override String get chooseFromGallery => 'Sankhani kuchokera ku galari';
  @override String get takePhoto => 'Terani chithunzi';
  @override String get removePhoto => 'Chotsani chithunzi';
  @override String get addPhotosFree2Pro8 => 'Onjezani zithunzi (yaulere: 2, Pro: 8)';
  @override String get addUpTo10Photos => 'Onjezani mpaka zithunzi 10';
  @override String get addNewImages => 'Onjezani Zithunzi Zatsopano';
  @override String get tapToAddPhotos => 'Dinirani kwonjeza zithunzi';
  @override String get tapToRetry => 'Dinirani kuyesaninso';
  @override String get setAgreedPrice => 'Ikani mtengo wogonjeka (ofunika)';
  @override String get describeOfferFree5 => 'Fotokozani chopereka chanu. Mpaka maganizo 5 aulere pa mwezi.';
  @override String get describeOffer => 'Fotokozani chopereka chanu.';
  @override String get proposalMin50Chars => 'Lemba zinayi 50 zobwerera. Uzani wogula zambiri za chopereka chanu.';
  @override String get proposalSentNotified => 'Ganizo latumizidwa! Wogula wadziwitsidwa.';
  @override String get proposalDeclinedNotified => 'Ganizo lakaniwa. Wogwiritsa ntchito wadziwitsidwa.';
  @override String get proposalAcceptedOpenChat => 'Ganizo lanu lalangizidwa! Tsegulan chat kuyamba.';
  @override String get proposalNotSelected => 'Ganizo lanu silinasankhidwe kwa chopempha ichi.';
  @override String get youWithdrewProposal => 'Munachotsa ganizo ili.';
  @override String get requestClosed => 'Chopempha ichi tsegulani ndipo sicilangiza maganizo.';
  @override String get hiredTag => 'Alandira Ntchito';
  @override String get aiChatAssistant => 'Mthandizi wa AI Chat';
  @override String get aiListingOptimiser => 'AI Listing Optimiser';
  @override String get aiProposalAnalysis => 'Kusanthula kwa AI';
  @override String get aiProposalWriter => 'Wolemba Ganizo la AI';
  @override String get aiReplyLabel => 'Yankho la AI';
  @override String get aiRequestWriter => 'Wolemba Zopempha la AI';
  @override String get aiReviewReply => 'Yankho la Ndemanga la AI';
  @override String get aiServiceOptimiser => 'AI Service Optimiser';
  @override String get smartAgentMatcher => 'Smart Agent Matcher';
  @override String get rewriteListingHint => 'Lembaninso ntchito yanu kukopa ogula ambiri · Pro · 20 coins';
  @override String get readingAllProposals => 'Kuwerengera maganizo onse…';
  @override String get writingProposal => 'Kulemba ganizo lanu…';
  @override String get typeRoughIdeaRewrite => 'Lemba lingaliro — AI ilembera zopempha zanu';
  @override String get typeRoughIdeaWrite => 'Lemba lingaliro — AI ilemba zopempha zanu';
  @override String get whatNeedHelpWriting => 'Mukufuna thandizo la kulemba chiyani?';
  @override String get tapQuickPrompt => 'Dinani njira yosavuta kapena lembani pansipa.';
  @override String get aboutThePlatform => 'Za Nsanja';
  @override String get aboutThisProvider => 'Za wogwiritsa ntchito uyu';
  @override String get budgetRange => 'Mbali ya bajeti (MWK)';
  @override String get findExistingProviders => 'Pezani ogwiritsa ntchito a izi';
  @override String get whyReporting => 'Chifukwa chiani mukuchenjeza?';
  @override String get reasonForReport => 'Chifukwa cha mlaliki';
  @override String get reportSubmitted => 'Mlaliki watumizidwa. Zikomo.';
  @override String get submitReportToTeam => 'Tumizani mlaliki kwa gulu lathu la chitetezo';
  @override String get uploadNationalId => 'Yikaponi ID yanu ya Dziko';
  @override String get takeSelfieWithId => 'Terani chithunzi mutagwira ID yanu';
  @override String get bothDocsRequired => 'Malongosotsedwe awiri afunikira kutsimikiza inu.';
  @override String get previousRejected => 'Kutsimikiza kwakale kakaniwa';
  @override String get tipsForApproval => 'Malingaliro a kulandira';
  @override String get freeTakesLess2Min => 'Yaulere · Ingatengere mphindi zochepa 2';
  @override String get noPaymentRequired => '100% Yaulere — Palibe malipiro ofunika';
  @override String get verificationInProgress => 'Kutsimikiza kukupita';
  @override String get verifiedBadgeActive => 'Chizindikiro chanu chokhulupirika chinatsegulidwa. Ogula akhoza kuona kuti muli wogwiritsa ntchito wotsimikizidwa.';
  @override String get verificationOnlyProviders => 'Kutsimikiza kuli kwa ogwiritsa ntchito okha.';
  @override String get proOnlyProviders => 'Kupangana kwa Pro kuli kwa ogwiritsa ntchito okha.';
  @override String get onlyProvidersCanList => 'Ogwiritsa ntchito okha akhoza kulembetsa ntchito.';
  @override String get providersCannotBook => 'Simungathe kubuka ntchito yanu yeniyeni.';
  @override String get providersCannotPost => 'Ogwiritsa ntchito sakhoza kutumiza zopempha.';
  @override String get serviceProvidersCannotManage => "Ogwiritsa ntchito sakhoza kuyang'anira zopempha za ogula.";
  @override String get requestDeleted => 'Zopempha zachotsedwa';
  @override String get requestRenewed30 => 'Zopempha zatsitsidwanso kwa masiku 30!';
  @override String get requestUpdated => 'Zopempha zasinthitsidwa bwino.';
  @override String get postDeleted => 'Zolemba zachotsedwa';
  @override String get postUpdated => 'Zolemba zasinthitsidwa';
  @override String get profileUpdatedSuccess => 'Mbiri yasinthitsidwa bwino';
  @override String get reviewSubmittedThanks => 'Ndemanga yatumizidwa — zikomo!';
  @override String get leaveReviewBtn => 'Siyani Ndemanga';
  @override String get maybeLater => 'Mwina Pambuyo';
  @override String get yesCompleteDeal => 'Inde — malizani mgwirizano';
  @override String get noRaiseIssue => 'Ayi — tolani nkhani';
  @override String get refCopied => 'Mfundo yakopedwa';
  @override String get preferencesSaved => 'Zokonda zasungidwa';
  @override String get photoPostsProFeature => 'Zolemba ndi zithunzi ndi za Pro. Kukweza kwonjeza zithunzi.';
  @override String get beFirstToComment => 'Khalani woyamba kundemanga';
  @override String get wouldRecommend => 'Mungatime wogwiritsa ntchito uyu?';
  @override String get wouldHireAgain => 'Mulandira wogwiritsa ntchito uyu kachiwiri?';
  @override String get selectStarRating => 'Sankhani makilagamu a nyenyezi';
  @override String get ratingTrendData => 'Data ya kukula kwa makilagamu';
  @override String get clientRetentionRate => 'Phindu la Kusunga Ogula';
  @override String get completeDealsTopServices => 'Malizani mgwirizano kuti muone ntchito zanu zoyamba';
  @override String get topServicesUnlocked => 'Data ya ntchito zoyamba ikhoza kupezeka mukatsegulira';
  @override String get browseRequestsSendProposal => 'Onani zopempha ndikutumiza ganizo lanu';
  @override String get sendCoinsKudos => 'Tumizani ndalama + matamando pagulu pa mbiri yawo.';
  @override String get nearestFirst => 'Pafupi kwambiri poyamba';
  @override String get priceLowHigh => 'Mtengo: Wochepa → Wochuluka';
  @override String get priceHighLow => 'Mtengo: Wochuluka → Wochepa';
  @override String get tryZoomingOut => 'Yesani kutulutsa kapena kusintha ma filter';
  @override String get loadingServices => 'Kukonkha ntchito…';
  @override String get findingLocation => 'Kupeza malo anu…';
  @override String get locationRequired => 'Kulola Malo Kufunika';
  @override String get locationHelp => 'Izi timathandizira kuonetsa ogwiritsa ntchito pafupi nanu';
  @override String get signInToFollow => 'Lowani kutsatira ogwiritsa ntchito';
  @override String get signInToConnect => 'Lowani kulumikizana ndi ogula';
  @override String get goBack => 'Bwererani';
  @override String get goToDeals => 'Pitani ku Mgwirizano';
  @override String get recommendedLabel => 'Wolimbikitsidwa';
  @override String get clearSearch => 'Chotsani kusaka';
  @override String get renew30d => 'Tsitsidwanso masiku 30';
  @override String get liveLabel => 'PAMOYO';
  @override String get healthDetails => 'Makhalidwe a Thanzi';
  @override String get aiOptimise => 'Sinthani';
  @override String get listingNeedsWork => 'Ntchito Yosindikizidwa Ifunika Ntchito';
  @override String get gotIt => 'Ndinaigwira';
  @override String get selectProvider => 'Sankhani wogwiritsa ntchito';
  @override String get upgradeFor100km => 'Kukweza kwa 100 km';
  @override String get responseRateProFeature => 'Kusefa kwa kukayendera ndi ya Pro';
  @override String get verifiedOnlyProFeature => 'Kusefa kwa otsimikizidwa okha ndi ya Pro';
  @override String get backToProfile => 'Bwererani ku mbiri';
  @override String get changePassword => 'Sinthani Chinsinsi';
  @override String get chatTitle => 'Chat';
  @override String get messageLabel => 'Meseji';
  @override String get offlineReadOnly => 'Chat imawerengedwa okha pa offline';
  @override String get getYourTrustedBadge => 'Pezani Chizindikiro chanu Chokhulupirika';
  @override String get verifyIdentityFree => 'Tsimikizani inu — yaulere, ingatengere mphindi 2';
  @override String get amountMinCoins => 'Kuchuluka (mochepera 10 ndalama)';
  @override String get signInToAccessFeatures => 'Lowani kuti mugwiritse zonse';
  @override String get connect => 'Lumikizanani ndi bizinesi, gawanani malingaliro & kukula mtandao wanu.';
  @override String get postAReq => 'Tumizani Zopempha za Ntchito';
  @override String get acceptDealLabel => 'Landirani mgwirizano';
  @override String get startWorkLabel => 'Yambani ntchito';
  @override String get markDeliveredLabel => 'Zapereka';
  @override String get viewDeal => 'Onani';
  @override String get dealsNeedAttention => 'mgwirizano ufuna chidwi chanu';
  @override String get dealNeedsAttention => 'mgwirizano ufuna chidwi chanu';
  @override String get directDealLabel => 'Mgwirizano wachindunji';

  @override String get navMenu => 'Menyu';
  @override String get drawerActivity => 'Ntchito';
  @override String get savedServicesLabel => 'Ntchito Zosungidwa';
  @override String get paymentsLabel => 'Malipiro';
  @override String get providerToolsSection => 'Zida za Ogwiritsa Ntchito';
  @override String get dashboardLabel => 'Dashboard';
  @override String get verificationBadgeLabel => 'Chizindikiro Chotsimikizika';
  @override String get pendingLabel => 'Ikudikira';
  @override String get settingsSection => 'Zikhazikiko';
  @override String get privacySecurityLabel => 'Chinsinsi & Chitetezo';
  @override String get blockedUsersLabel => 'Anthu Oletsedwa';
  @override String get supportSection => 'Thandizo';
  @override String get helpCenterLabel => 'Malo a Thandizo';
  @override String get aboutAgentWangaLabel => 'Za AgentWanga';
  @override String get signOutConfirmTitle => 'Tulukani?';
  @override String get signOutConfirmBody =>
      'Mubwerera ku tsamba loyambira ndipo muyenera kulowa kachiwiri.';
  @override String get providerRoleLabel => 'Wogwiritsa Ntchito';
  @override String get clientRoleLabel => 'Wogula';
  @override String get themeLight => 'Kuwala';
  @override String get themeDark => 'Mdima';
  @override String get themeSystem => 'Dongosolo';
  @override String get feedFindServicesNearYou => 'Pezani ntchito pafupi nanu';
  @override String get coinsLabel => 'Ndalama';
  @override String get serviceSaved => 'Zasungidwa';
  @override String get removedFromSaves => 'Zachotsedwa ku zosungidwa';
  @override String get drawerLoadError => 'Sikunathe kutsitsa mbiri yanu';
  @override String get signInToPrefix => 'Lowani kuti';
  @override String get guestAuthBody =>
      'Pangani akaunti yaulere kapena lowani kuti mugwiritse ntchito iyi.';
  @override String get registerLabel => 'Pangani Akaunti';
  @override String get browseServicesPrimary => 'Onani Ntchito';
  @override String get searchServicesLabel => 'Sakani ntchito';
  @override String get continueBrowsingGuest => 'Pitirizani kuona monga mlendo';
}
