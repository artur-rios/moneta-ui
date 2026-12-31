import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('pt'),
    Locale('pt', 'BR'),
  ];

  /// The product's name, in the browser tab and the app bar.
  ///
  /// In en, this message translates to:
  /// **'Moneta'**
  String get appTitle;

  /// One line under the name on the home page.
  ///
  /// In en, this message translates to:
  /// **'Payments for small sellers'**
  String get tagline;

  /// One sentence on what Moneta does, on the public home page (IR-28).
  ///
  /// In en, this message translates to:
  /// **'Card payments, subscriptions and receipts, through your own Stripe account.'**
  String get homeIntro;

  /// The title of the page shown for an address no page has.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get notFoundTitle;

  /// The text of the page shown for an address no page has.
  ///
  /// In en, this message translates to:
  /// **'This address does not lead to any page.'**
  String get notFoundBody;

  /// The button that leaves the not-found page.
  ///
  /// In en, this message translates to:
  /// **'Go to the home page'**
  String get goHome;

  /// The sign-in page's title and button.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// The button that ends the session.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// The email field's label.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// The password field's label.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordLabel;

  /// Under the sign-in title.
  ///
  /// In en, this message translates to:
  /// **'Sign in with your email and password.'**
  String get signInIntro;

  /// The second-factor step's title.
  ///
  /// In en, this message translates to:
  /// **'Two-step verification'**
  String get twoFactorTitle;

  /// The second-factor step's instructions.
  ///
  /// In en, this message translates to:
  /// **'Enter the code from your authenticator app, or the one emailed to you.'**
  String get twoFactorIntro;

  /// The second-factor code field's label.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get codeLabel;

  /// The recovery code field's label.
  ///
  /// In en, this message translates to:
  /// **'Recovery code'**
  String get recoveryCodeLabel;

  /// Switches the second-factor step to a recovery code.
  ///
  /// In en, this message translates to:
  /// **'Use a recovery code'**
  String get useRecoveryCode;

  /// Switches the second-factor step back to a code.
  ///
  /// In en, this message translates to:
  /// **'Use a code'**
  String get useCode;

  /// The second-factor step's button.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// Asks Heimdall to email the code again.
  ///
  /// In en, this message translates to:
  /// **'Send the code again'**
  String get resendCode;

  /// Shown after the code was sent again.
  ///
  /// In en, this message translates to:
  /// **'If the code was emailed, a new one is on its way.'**
  String get codeResent;

  /// Back to the email and password.
  ///
  /// In en, this message translates to:
  /// **'Start over'**
  String get startOver;

  /// Sign-in refused.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get signInInvalidCredentials;

  /// Second factor refused.
  ///
  /// In en, this message translates to:
  /// **'The code is incorrect or was already used, or the verification expired.'**
  String get signInCodeRejected;

  /// An account Heimdall accepted that Moneta does not serve.
  ///
  /// In en, this message translates to:
  /// **'This account has no access to Moneta.'**
  String get signInNoAccess;

  /// Heimdall restricted the account's processing.
  ///
  /// In en, this message translates to:
  /// **'Your account\'s data processing is restricted, so Moneta cannot be used.'**
  String get signInRestricted;

  /// Rate limited.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again in a few minutes.'**
  String get signInTooMany;

  /// The API refused the form as incomplete.
  ///
  /// In en, this message translates to:
  /// **'Fill in every field.'**
  String get signInInvalidRequest;

  /// Heimdall or the API could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Sign-in is unavailable right now. Try again later.'**
  String get signInUnavailable;

  /// A required field left empty.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get fieldRequired;

  /// The platform pages' section name.
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get platformTitle;

  /// Platform → Seller invitations' title.
  ///
  /// In en, this message translates to:
  /// **'Seller invitations'**
  String get sellerInvitationsTitle;

  /// Under the seller invitations' title.
  ///
  /// In en, this message translates to:
  /// **'Invite a person to create a seller and become its first Owner. The link works for 7 days.'**
  String get sellerInvitationsIntro;

  /// The invitation form's field.
  ///
  /// In en, this message translates to:
  /// **'Invitee\'s email'**
  String get inviteEmailLabel;

  /// The invitation form's button.
  ///
  /// In en, this message translates to:
  /// **'Send invitation'**
  String get sendInvitation;

  /// After an invitation was sent.
  ///
  /// In en, this message translates to:
  /// **'Invitation sent to {email}.'**
  String invitationSent(String email);

  /// The address was refused.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get invitationEmailInvalid;

  /// The dialog when the address has an open invitation.
  ///
  /// In en, this message translates to:
  /// **'Invitation already open'**
  String get invitationAlreadyOpenTitle;

  /// The dialog's question.
  ///
  /// In en, this message translates to:
  /// **'{email} already has an open invitation. Revoke it and send a new one?'**
  String invitationAlreadyOpenBody(String email);

  /// The dialog's confirming button.
  ///
  /// In en, this message translates to:
  /// **'Revoke and send again'**
  String get revokeAndResend;

  /// Closes a dialog without doing anything.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Heimdall could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Heimdall is unavailable, so nothing was sent. Try again later.'**
  String get heimdallUnavailable;

  /// Heimdall refused Moneta's application.
  ///
  /// In en, this message translates to:
  /// **'Heimdall refused the invitation. In Heimdall, allow Moneta\'s application to send registration invitations, and keep Moneta\'s scope invite-only.'**
  String get heimdallRefused;

  /// The API could not be reached.
  ///
  /// In en, this message translates to:
  /// **'Moneta is unavailable right now. Try again later.'**
  String get requestUnavailable;

  /// Revokes an open invitation.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revoke;

  /// The revoke confirmation's title.
  ///
  /// In en, this message translates to:
  /// **'Revoke this invitation?'**
  String get revokeTitle;

  /// The revoke confirmation's text.
  ///
  /// In en, this message translates to:
  /// **'The link sent to {email} stops working at once.'**
  String revokeBody(String email);

  /// After an invitation was revoked.
  ///
  /// In en, this message translates to:
  /// **'Invitation revoked.'**
  String get invitationRevoked;

  /// Revoking a used invitation.
  ///
  /// In en, this message translates to:
  /// **'This invitation was already used.'**
  String get invitationAlreadyUsed;

  /// Revoking a revoked invitation.
  ///
  /// In en, this message translates to:
  /// **'This invitation was already revoked.'**
  String get invitationAlreadyRevoked;

  /// Revoking an expired invitation.
  ///
  /// In en, this message translates to:
  /// **'This invitation has already expired.'**
  String get invitationAlreadyExpired;

  /// Revoking an unknown invitation.
  ///
  /// In en, this message translates to:
  /// **'This invitation no longer exists.'**
  String get invitationNotFound;

  /// The empty list.
  ///
  /// In en, this message translates to:
  /// **'No seller invitations yet.'**
  String get noInvitations;

  /// An open invitation.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get stateOpen;

  /// An accepted invitation.
  ///
  /// In en, this message translates to:
  /// **'Used'**
  String get stateAccepted;

  /// A revoked invitation.
  ///
  /// In en, this message translates to:
  /// **'Revoked'**
  String get stateRevoked;

  /// An expired invitation.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get stateExpired;

  /// An invitation's expiry.
  ///
  /// In en, this message translates to:
  /// **'Expires {date}'**
  String expiresOn(String date);

  /// Moneta's email waits for Hermes (UC-01 AF-07).
  ///
  /// In en, this message translates to:
  /// **'Email not sent yet'**
  String get emailNotYetSent;

  /// Moneta's email was given up.
  ///
  /// In en, this message translates to:
  /// **'Email could not be sent'**
  String get emailGivenUp;

  /// Heimdall found the address registered.
  ///
  /// In en, this message translates to:
  /// **'Already has an account'**
  String get alreadyRegistered;

  /// The list failed.
  ///
  /// In en, this message translates to:
  /// **'The invitations could not be loaded.'**
  String get listUnavailable;

  /// Retries a failed load.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// An invitation link's title (UC-02).
  ///
  /// In en, this message translates to:
  /// **'You\'re invited to create a seller on Moneta.'**
  String get invitationTitle;

  /// Under the invitation's title.
  ///
  /// In en, this message translates to:
  /// **'It was sent to {email} and works until {date}.'**
  String invitationSentTo(String email, String date);

  /// Asks to sign in, or register first (UC-02 AF-04).
  ///
  /// In en, this message translates to:
  /// **'Create your account to accept it, or sign in if you already have one.'**
  String get invitationSignInFirst;

  /// The seller's name field.
  ///
  /// In en, this message translates to:
  /// **'Seller name'**
  String get sellerNameLabel;

  /// The seller's country field.
  ///
  /// In en, this message translates to:
  /// **'Country'**
  String get sellerCountryLabel;

  /// Accepts the invitation.
  ///
  /// In en, this message translates to:
  /// **'Create the seller'**
  String get acceptInvitation;

  /// An unknown link (UC-02 AF-01).
  ///
  /// In en, this message translates to:
  /// **'This invitation does not exist.'**
  String get invitationDoesNotExist;

  /// A used link (UC-02 AF-02).
  ///
  /// In en, this message translates to:
  /// **'This invitation was already used. Ask whoever invited you for a new one.'**
  String get invitationUsedAskNew;

  /// A revoked link (UC-02 AF-02).
  ///
  /// In en, this message translates to:
  /// **'This invitation was revoked. Ask whoever invited you for a new one.'**
  String get invitationRevokedAskNew;

  /// An expired link (UC-02 AF-02).
  ///
  /// In en, this message translates to:
  /// **'This invitation has expired. Ask whoever invited you for a new one.'**
  String get invitationExpiredAskNew;

  /// Signed in with another address (UC-02 AF-03).
  ///
  /// In en, this message translates to:
  /// **'This invitation was sent to {email}. Sign in with that address.'**
  String invitationOtherAddress(String email);

  /// A name over 100 characters.
  ///
  /// In en, this message translates to:
  /// **'At most 100 characters'**
  String get fieldTooLong;

  /// A country not in the list.
  ///
  /// In en, this message translates to:
  /// **'Choose a country from the list'**
  String get countryUnknown;

  /// The seller area's first suggestions (UC-02 step 7).
  ///
  /// In en, this message translates to:
  /// **'To start billing:'**
  String get sellerFirstSteps;

  /// Suggests UC-08.
  ///
  /// In en, this message translates to:
  /// **'Connect a payment account'**
  String get suggestPaymentAccount;

  /// Explains UC-08.
  ///
  /// In en, this message translates to:
  /// **'Link your Stripe account, so your customers\' payments reach you.'**
  String get suggestPaymentAccountBody;

  /// Suggests UC-13.
  ///
  /// In en, this message translates to:
  /// **'Create an integration'**
  String get suggestIntegration;

  /// Explains UC-13.
  ///
  /// In en, this message translates to:
  /// **'Give your app an API key and a webhook address, so it can open checkouts.'**
  String get suggestIntegrationBody;

  /// The Owner role.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// The Admin role.
  ///
  /// In en, this message translates to:
  /// **'Admin'**
  String get roleAdmin;

  /// The Viewer role.
  ///
  /// In en, this message translates to:
  /// **'Viewer'**
  String get roleViewer;

  /// A seller the platform admin suspended.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get sellerSuspended;

  /// A seller area the person is not in.
  ///
  /// In en, this message translates to:
  /// **'You are not a member of this seller.'**
  String get notAMember;

  /// The home page's list of sellers (FR-AU-04).
  ///
  /// In en, this message translates to:
  /// **'Your sellers'**
  String get yourSellers;

  /// A person in no seller.
  ///
  /// In en, this message translates to:
  /// **'You\'re not a member of any seller yet. Open your invitation\'s link to create or join one.'**
  String get noSellersYet;

  /// The seller switcher's label (UC-02 AF-07).
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get chooseSeller;

  /// The list of sellers failed.
  ///
  /// In en, this message translates to:
  /// **'Your sellers could not be loaded.'**
  String get sellersUnavailable;

  /// Platform → Sellers' title (UC-03).
  ///
  /// In en, this message translates to:
  /// **'Sellers'**
  String get platformSellersTitle;

  /// Under Platform → Sellers' title.
  ///
  /// In en, this message translates to:
  /// **'Every seller, its state and its team\'s size. Suspending a seller stops its apps, checkouts and renewals; its members may still sign in and read.'**
  String get platformSellersIntro;

  /// Platform → Sellers with none.
  ///
  /// In en, this message translates to:
  /// **'No sellers yet.'**
  String get noSellers;

  /// A seller that is not suspended.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get stateActive;

  /// A seller's team size.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 member} other{{count} members}}'**
  String memberCount(int count);

  /// When a seller was created.
  ///
  /// In en, this message translates to:
  /// **'created {date}'**
  String createdOn(String date);

  /// Suspends a seller.
  ///
  /// In en, this message translates to:
  /// **'Suspend'**
  String get suspend;

  /// Reactivates a seller.
  ///
  /// In en, this message translates to:
  /// **'Reactivate'**
  String get reactivate;

  /// The suspend dialog's title.
  ///
  /// In en, this message translates to:
  /// **'Suspend {name}?'**
  String suspendTitle(String name);

  /// What suspending does (FR-PL-12 to FR-PL-14).
  ///
  /// In en, this message translates to:
  /// **'{name}\'s apps and checkouts will be refused and its subscriptions will wait. Its members may still sign in and read, and change nothing. You can reactivate it later.'**
  String suspendBody(String name);

  /// The reactivate dialog's title.
  ///
  /// In en, this message translates to:
  /// **'Reactivate {name}?'**
  String reactivateTitle(String name);

  /// What reactivating does (FR-PL-13).
  ///
  /// In en, this message translates to:
  /// **'{name} can sell again, and the renewals that came due meanwhile will run.'**
  String reactivateBody(String name);

  /// After a suspension.
  ///
  /// In en, this message translates to:
  /// **'{name} was suspended.'**
  String sellerWasSuspended(String name);

  /// After a reactivation.
  ///
  /// In en, this message translates to:
  /// **'{name} was reactivated.'**
  String sellerWasReactivated(String name);

  /// A seller that is gone (UC-03 AF-02).
  ///
  /// In en, this message translates to:
  /// **'This seller does not exist.'**
  String get sellerNotFound;

  /// UC-03 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This seller is already suspended.'**
  String get sellerAlreadySuspended;

  /// UC-03 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This seller is already active.'**
  String get sellerAlreadyActive;

  /// A suspended seller's area (UC-03 AF-06).
  ///
  /// In en, this message translates to:
  /// **'Moneta\'s operator suspended this seller. You can see everything, but change nothing until it is reactivated.'**
  String get sellerSuspendedReadOnly;

  /// A seller's team page (UC-04).
  ///
  /// In en, this message translates to:
  /// **'Team'**
  String get teamTitle;

  /// The team's members heading.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get teamMembers;

  /// The team's open invitations heading.
  ///
  /// In en, this message translates to:
  /// **'Open invitations'**
  String get teamOpenInvitations;

  /// No open member invitations.
  ///
  /// In en, this message translates to:
  /// **'No open invitations.'**
  String get teamNoInvitations;

  /// The invitation's role field.
  ///
  /// In en, this message translates to:
  /// **'Role'**
  String get teamRoleLabel;

  /// UC-04 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This address is already a member of the seller.'**
  String get teamAlreadyMember;

  /// UC-04 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This address already has an open invitation.'**
  String get teamAlreadyInvited;

  /// UC-04 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Your role does not allow this.'**
  String get teamRoleForbids;

  /// UC-04 AF-05, refused.
  ///
  /// In en, this message translates to:
  /// **'Heimdall refused the invitation, so it was not sent. Ask Moneta\'s operator.'**
  String get teamHeimdallRefused;

  /// UC-05: a member invitation's link.
  ///
  /// In en, this message translates to:
  /// **'You\'re invited to join {seller} on Moneta as {role}.'**
  String memberInvitationTitle(String seller, String role);

  /// UC-05: accepts a member invitation.
  ///
  /// In en, this message translates to:
  /// **'Join the seller'**
  String get joinSeller;

  /// UC-05: the person is already a member.
  ///
  /// In en, this message translates to:
  /// **'You are already a member of this seller.'**
  String get invitationAlreadyMember;

  /// The menu of a member's row.
  ///
  /// In en, this message translates to:
  /// **'Member actions'**
  String get memberActions;

  /// UC-06: changes a member's role.
  ///
  /// In en, this message translates to:
  /// **'Change role'**
  String get changeRole;

  /// UC-06: the role dialog's title.
  ///
  /// In en, this message translates to:
  /// **'Change {name}\'s role'**
  String changeRoleTitle(String name);

  /// Saves a change.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// UC-06.
  ///
  /// In en, this message translates to:
  /// **'Role changed.'**
  String get roleChanged;

  /// UC-06: removes a member.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get removeMember;

  /// UC-06.
  ///
  /// In en, this message translates to:
  /// **'Remove member?'**
  String get removeMemberTitle;

  /// UC-06.
  ///
  /// In en, this message translates to:
  /// **'{name} loses access to this seller at once.'**
  String removeMemberBody(String name);

  /// UC-06.
  ///
  /// In en, this message translates to:
  /// **'Member removed.'**
  String get memberRemoved;

  /// UC-06: leaves the seller.
  ///
  /// In en, this message translates to:
  /// **'Leave this seller'**
  String get leaveSeller;

  /// UC-06.
  ///
  /// In en, this message translates to:
  /// **'Leave {seller}?'**
  String leaveTitle(String seller);

  /// UC-06.
  ///
  /// In en, this message translates to:
  /// **'You lose access to it at once. To come back, an Owner must invite you again.'**
  String get leaveBody;

  /// UC-06: confirms leaving.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// UC-06.
  ///
  /// In en, this message translates to:
  /// **'You left {seller}.'**
  String teamLeft(String seller);

  /// UC-06 AF-02.
  ///
  /// In en, this message translates to:
  /// **'The seller must keep an Owner: make another member an Owner first.'**
  String get teamLastOwner;

  /// UC-06 AF-05.
  ///
  /// In en, this message translates to:
  /// **'You are no longer a member of this seller.'**
  String get noLongerMember;

  /// UC-06 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This member is no longer in the seller.'**
  String get memberNotFound;

  /// UC-07: the seller's settings page.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// UC-07 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Only Owners and Admins can change the settings.'**
  String get settingsReadOnly;

  /// UC-07: the tax number field.
  ///
  /// In en, this message translates to:
  /// **'Tax number (CNPJ or CPF in Brazil)'**
  String get settingsTaxNumberLabel;

  /// UC-07.
  ///
  /// In en, this message translates to:
  /// **'Suspension period (days)'**
  String get settingsSuspensionLabel;

  /// UC-07, FR-ST-05.
  ///
  /// In en, this message translates to:
  /// **'How long an unpaid subscription stays suspended before it is canceled: 1 to 90 days. A new period applies to subscriptions suspended from now on.'**
  String get settingsSuspensionHelp;

  /// UC-07.
  ///
  /// In en, this message translates to:
  /// **'Retention period (years)'**
  String get settingsRetentionLabel;

  /// UC-07, FR-ST-06.
  ///
  /// In en, this message translates to:
  /// **'How long bills, payments, refunds and receipts are kept before they are deleted: at least 5 years.'**
  String get settingsRetentionHelp;

  /// UC-07, FR-ST-07.
  ///
  /// In en, this message translates to:
  /// **'Customers may type coupon codes on the checkout'**
  String get settingsCouponCodes;

  /// UC-07.
  ///
  /// In en, this message translates to:
  /// **'Settings saved.'**
  String get settingsSaved;

  /// UC-07 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid CNPJ or CPF'**
  String get settingsTaxNumberInvalid;

  /// UC-07.
  ///
  /// In en, this message translates to:
  /// **'At most 32 characters'**
  String get settingsTaxNumberTooLong;

  /// UC-07 AF-04.
  ///
  /// In en, this message translates to:
  /// **'Between 1 and 90 days'**
  String get settingsSuspensionRange;

  /// UC-07 AF-04.
  ///
  /// In en, this message translates to:
  /// **'Between 5 and 100 years'**
  String get settingsRetentionRange;

  /// UC-07 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Turn invoices off before clearing the tax number.'**
  String get settingsTaxNumberNeeded;

  /// A seller's payment accounts page (UC-08).
  ///
  /// In en, this message translates to:
  /// **'Payment accounts'**
  String get paymentAccountsTitle;

  /// UC-08.
  ///
  /// In en, this message translates to:
  /// **'No payment account is connected yet.'**
  String get paymentAccountsNone;

  /// UC-08 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Only Owners can connect and change payment accounts.'**
  String get paymentAccountsReadOnly;

  /// UC-08 step 1: the companies not connected yet.
  ///
  /// In en, this message translates to:
  /// **'Connect an account'**
  String get paymentAccountsConnectOne;

  /// FR-PA-06.
  ///
  /// In en, this message translates to:
  /// **'Notification address: register it at the company'**
  String get paymentAccountsNotificationAddress;

  /// UC-08.
  ///
  /// In en, this message translates to:
  /// **'Address copied'**
  String get paymentAccountsAddressCopied;

  /// Copies a value.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get methodCard;

  /// A way to pay.
  ///
  /// In en, this message translates to:
  /// **'Pix'**
  String get methodPix;

  /// Connects a payment account (UC-08).
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get connect;

  /// UC-08 step 2.
  ///
  /// In en, this message translates to:
  /// **'Connect {company}'**
  String connectTitle(String company);

  /// FR-PA-04, FR-PA-05.
  ///
  /// In en, this message translates to:
  /// **'Secrets are stored encrypted, and only their last four characters are ever shown.'**
  String get connectSecretsNote;

  /// UC-08 AF-02.
  ///
  /// In en, this message translates to:
  /// **'This seller already has an account at this company. Replace its credentials instead.'**
  String get connectCompanyTaken;

  /// UC-08 AF-04.
  ///
  /// In en, this message translates to:
  /// **'The company rejected these credentials.'**
  String get connectRejected;

  /// UC-08 AF-06.
  ///
  /// In en, this message translates to:
  /// **'These are live credentials. Outside production, connect the company\'s sandbox or test account.'**
  String get connectLiveOutsideProduction;

  /// UC-08 AF-06.
  ///
  /// In en, this message translates to:
  /// **'These are sandbox or test credentials. In production, connect the company\'s live account.'**
  String get connectSandboxInProduction;

  /// FR-PA-07.
  ///
  /// In en, this message translates to:
  /// **'Moneta cannot take payments through this account: it takes no cards in BRL or USD.'**
  String get connectNothingToServe;

  /// UC-08 AF-05.
  ///
  /// In en, this message translates to:
  /// **'The company could not be reached. Try again later.'**
  String get connectCompanyUnavailable;

  /// UC-09.
  ///
  /// In en, this message translates to:
  /// **'Payment orders'**
  String get paymentOrdersTitle;

  /// UC-09, BR-11.
  ///
  /// In en, this message translates to:
  /// **'For each method and currency, checkouts use the first account, and move to the next when a company fails.'**
  String get paymentOrdersIntro;

  /// UC-09.
  ///
  /// In en, this message translates to:
  /// **'No account serves this order yet.'**
  String get paymentOrderEmpty;

  /// UC-09 AF-04.
  ///
  /// In en, this message translates to:
  /// **'Only one account serves this order.'**
  String get paymentOrderSingle;

  /// UC-09.
  ///
  /// In en, this message translates to:
  /// **'Payment orders saved.'**
  String get paymentOrdersSaved;

  /// UC-09 AF-03.
  ///
  /// In en, this message translates to:
  /// **'The payment accounts changed meanwhile. Here they are again.'**
  String get paymentOrdersStale;

  /// A seller's manual Pix page (UC-11).
  ///
  /// In en, this message translates to:
  /// **'Manual Pix'**
  String get manualPixTitle;

  /// UC-11 step 1: the payments must be confirmed by hand (BR-15).
  ///
  /// In en, this message translates to:
  /// **'Manual Pix is the last resort of a checkout in BRL when no payment account can take Pix: the customer pays to your own Pix key, outside any payment company. Moneta cannot see the money arrive, so each payment waits until you confirm it by hand.'**
  String get manualPixIntro;

  /// UC-11 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Only Owners can turn manual Pix on and off.'**
  String get manualPixReadOnly;

  /// Manual Pix's state: checkouts may offer it.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get manualPixOn;

  /// Manual Pix's state: no checkout offers it.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get manualPixOff;

  /// UC-11 step 2: the seller's own key.
  ///
  /// In en, this message translates to:
  /// **'Pix key'**
  String get manualPixKeyLabel;

  /// The kinds of Pix key.
  ///
  /// In en, this message translates to:
  /// **'A CPF, a CNPJ, an email, a phone with its country code (+5511987654321) or a random key.'**
  String get manualPixKeyHelp;

  /// UC-11 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid CPF, CNPJ, email, phone (+55…) or random key.'**
  String get manualPixKeyInvalid;

  /// UC-11 step 2: who the customer's bank names as the receiver.
  ///
  /// In en, this message translates to:
  /// **'Receiver\'s name'**
  String get manualPixReceiverNameLabel;

  /// Why the name and the city are short.
  ///
  /// In en, this message translates to:
  /// **'The name and the city go in the payment\'s QR code, which carries at most 25 characters of the name and 15 of the city.'**
  String get manualPixReceiverHelp;

  /// UC-11 step 2.
  ///
  /// In en, this message translates to:
  /// **'Receiver\'s city'**
  String get manualPixReceiverCityLabel;

  /// UC-11 AF-02: a name over 25 characters or a city over 15.
  ///
  /// In en, this message translates to:
  /// **'At most {max} characters'**
  String manualPixTooLong(int max);

  /// UC-11 step 2: the form's button while manual Pix is off.
  ///
  /// In en, this message translates to:
  /// **'Turn on'**
  String get manualPixTurnOn;

  /// UC-11 step 4.
  ///
  /// In en, this message translates to:
  /// **'Turn off'**
  String get manualPixTurnOff;

  /// UC-11 step 3.
  ///
  /// In en, this message translates to:
  /// **'Manual Pix turned on.'**
  String get manualPixTurnedOn;

  /// UC-11 step 4.
  ///
  /// In en, this message translates to:
  /// **'Manual Pix turned off.'**
  String get manualPixTurnedOff;

  /// UC-11: the key, the name or the city changed while it is on.
  ///
  /// In en, this message translates to:
  /// **'Manual Pix saved.'**
  String get manualPixSaved;

  /// The seller area's page of manual Pix payments waiting to be confirmed (UC-24 step 6).
  ///
  /// In en, this message translates to:
  /// **'Manual Pix payments'**
  String get manualPixPaymentsTitle;

  /// UC-24 step 6: how a member answers a payment.
  ///
  /// In en, this message translates to:
  /// **'Customers who choose Pix on a checkout pay to your own Pix key. Look for each payment in your bank account by its amount and reference, then confirm it. Reject it if the money did not arrive.'**
  String get manualPixPaymentsIntro;

  /// UC-24 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Only Owners and Admins can confirm or reject payments.'**
  String get manualPixPaymentsReadOnly;

  /// The page with none.
  ///
  /// In en, this message translates to:
  /// **'No manual Pix payment is waiting.'**
  String get manualPixPaymentsEmpty;

  /// The list was cut.
  ///
  /// In en, this message translates to:
  /// **'Only the 200 payments waiting longest are shown.'**
  String get manualPixPaymentsMore;

  /// A payment's heading: who pays and how much.
  ///
  /// In en, this message translates to:
  /// **'{customer} · {amount}'**
  String manualPixPaymentSummary(String customer, String amount);

  /// A payment whose customer's personal data was deleted.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get manualPixPaymentCustomerUnknown;

  /// The reference the Pix code carries, as the seller's bank shows it.
  ///
  /// In en, this message translates to:
  /// **'Reference {reference}'**
  String manualPixPaymentReference(String reference);

  /// What the payment is for.
  ///
  /// In en, this message translates to:
  /// **'For {product}'**
  String manualPixPaymentProduct(String product);

  /// When the customer chose Pix.
  ///
  /// In en, this message translates to:
  /// **'Waiting since {date}'**
  String manualPixPaymentWaitingSince(String date);

  /// UC-24 AF-06, before the member answers.
  ///
  /// In en, this message translates to:
  /// **'Its checkout has ended. Confirming this payment records it and starts nothing: you will have to return the money to the customer yourself.'**
  String get manualPixPaymentCheckoutEnded;

  /// UC-24 step 6.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get manualPixPaymentConfirm;

  /// UC-24 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get manualPixPaymentReject;

  /// The confirmation's dialog.
  ///
  /// In en, this message translates to:
  /// **'Confirm this payment?'**
  String get manualPixPaymentConfirmTitle;

  /// UC-24 step 6: what confirming means.
  ///
  /// In en, this message translates to:
  /// **'Confirm only after you see {amount} with the reference {reference} in your bank account. This cannot be undone.'**
  String manualPixPaymentConfirmBody(String amount, String reference);

  /// UC-24 AF-06: what confirming means once the checkout ended.
  ///
  /// In en, this message translates to:
  /// **'This payment\'s checkout has ended, so confirming it starts nothing: you will have to return {amount} to the customer yourself. This cannot be undone.'**
  String manualPixPaymentConfirmEndedBody(String amount);

  /// The rejection's dialog.
  ///
  /// In en, this message translates to:
  /// **'Reject this payment?'**
  String get manualPixPaymentRejectTitle;

  /// UC-24 AF-02: what rejecting means.
  ///
  /// In en, this message translates to:
  /// **'Reject only if {amount} with the reference {reference} did not arrive in your bank account. The customer can pay again while the checkout is open. This cannot be undone.'**
  String manualPixPaymentRejectBody(String amount, String reference);

  /// UC-24 step 7.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed.'**
  String get manualPixPaymentConfirmed;

  /// UC-24 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Payment rejected.'**
  String get manualPixPaymentRejected;

  /// UC-24 AF-06 (FR-CK-31): the money must be returned outside Moneta.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed after its checkout ended, so nothing was started. Return {amount} to {customer} yourself, through your bank: Moneta does not refund a manual Pix payment.'**
  String manualPixPaymentReturn(String amount, String customer);

  /// UC-24 AF-04 and AF-05.
  ///
  /// In en, this message translates to:
  /// **'This payment was already confirmed or rejected, or changed meanwhile. The list was updated.'**
  String get manualPixPaymentAlreadyAnswered;

  /// UC-24 AF-03 and AF-07, answered by the API.
  ///
  /// In en, this message translates to:
  /// **'You can\'t confirm or reject payments now.'**
  String get manualPixPaymentForbidden;

  /// Moves an item up a list.
  ///
  /// In en, this message translates to:
  /// **'Move up'**
  String get moveUp;

  /// Moves an item down a list.
  ///
  /// In en, this message translates to:
  /// **'Move down'**
  String get moveDown;

  /// UC-10 step 2.
  ///
  /// In en, this message translates to:
  /// **'Replace {company} credentials'**
  String replaceTitle(String company);

  /// UC-10.
  ///
  /// In en, this message translates to:
  /// **'Replace credentials'**
  String get replaceCredentials;

  /// Removes something.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// UC-10 step 3.
  ///
  /// In en, this message translates to:
  /// **'Remove {company}?'**
  String removeAccountTitle(String company);

  /// UC-10 steps 4 and 6.
  ///
  /// In en, this message translates to:
  /// **'It leaves every payment order. The payments already made through it are kept.'**
  String get removeAccountBody;

  /// UC-10 AF-05.
  ///
  /// In en, this message translates to:
  /// **'Checkouts will stop offering {method} in {currency}.'**
  String removeAccountOnlyOne(String method, String currency);

  /// UC-10 step 7.
  ///
  /// In en, this message translates to:
  /// **'Payment account removed.'**
  String get paymentAccountRemoved;

  /// UC-10 AF-02.
  ///
  /// In en, this message translates to:
  /// **'This payment account does not exist in this seller.'**
  String get paymentAccountGone;

  /// A seller's catalogue (UC-16 to UC-18).
  ///
  /// In en, this message translates to:
  /// **'Catalogue'**
  String get catalogueTitle;

  /// UC-16 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Only Owners and Admins can change the catalogue.'**
  String get catalogueReadOnly;

  /// UC-16.
  ///
  /// In en, this message translates to:
  /// **'No products yet.'**
  String get productsNone;

  /// UC-16 step 2.
  ///
  /// In en, this message translates to:
  /// **'New product'**
  String get newProduct;

  /// UC-16 step 3.
  ///
  /// In en, this message translates to:
  /// **'Edit product'**
  String get editProduct;

  /// A product's name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get productName;

  /// A product's description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get productDescription;

  /// A product sold by subscription.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get productKindPlan;

  /// A product sold once.
  ///
  /// In en, this message translates to:
  /// **'One-off'**
  String get productKindOneOff;

  /// FR-CT-02.
  ///
  /// In en, this message translates to:
  /// **'A product\'s kind cannot change later.'**
  String get productKindFixed;

  /// Said of an archived product, price or coupon.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// Archives something.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive;

  /// Edits something.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// UC-16 step 4.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String archiveProductTitle(String name);

  /// FR-CT-09.
  ///
  /// In en, this message translates to:
  /// **'It is left out of new checkouts. Subscriptions on it continue.'**
  String get archiveProductBody;

  /// UC-16 step 4.
  ///
  /// In en, this message translates to:
  /// **'Product archived.'**
  String get productArchived;

  /// UC-17 step 1.
  ///
  /// In en, this message translates to:
  /// **'Add price'**
  String get addPrice;

  /// UC-17 step 1.
  ///
  /// In en, this message translates to:
  /// **'New price'**
  String get newPrice;

  /// UC-17 step 3.
  ///
  /// In en, this message translates to:
  /// **'Edit price'**
  String get editPrice;

  /// A price's amount in reais.
  ///
  /// In en, this message translates to:
  /// **'Amount in BRL'**
  String get priceAmountBrl;

  /// A price's amount in dollars.
  ///
  /// In en, this message translates to:
  /// **'Amount in USD'**
  String get priceAmountUsd;

  /// UC-17 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount like 49.90.'**
  String get priceAmountInvalid;

  /// UC-17 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount in BRL, in USD or both.'**
  String get priceAmountRequired;

  /// A plan's price charged every month.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get priceIntervalMonthly;

  /// A plan's price charged every year.
  ///
  /// In en, this message translates to:
  /// **'Yearly'**
  String get priceIntervalYearly;

  /// UC-17 step 1.
  ///
  /// In en, this message translates to:
  /// **'Trial days (optional)'**
  String get priceTrialDays;

  /// UC-17 AF-04.
  ///
  /// In en, this message translates to:
  /// **'A trial must be 1 to 365 days.'**
  String get priceTrialInvalid;

  /// UC-17 step 1.
  ///
  /// In en, this message translates to:
  /// **'Charged per seat'**
  String get pricePerSeat;

  /// Said of a per-seat price.
  ///
  /// In en, this message translates to:
  /// **'per seat'**
  String get pricePerSeatShort;

  /// UC-17 AF-05.
  ///
  /// In en, this message translates to:
  /// **'A checkout has used this price, so its terms cannot change.'**
  String get priceUsed;

  /// UC-17 AF-05.
  ///
  /// In en, this message translates to:
  /// **'Create a new price and archive this one'**
  String get priceReplace;

  /// UC-17 step 4.
  ///
  /// In en, this message translates to:
  /// **'Archive this price?'**
  String get archivePriceTitle;

  /// UC-17 step 4.
  ///
  /// In en, this message translates to:
  /// **'Price archived.'**
  String get priceArchived;

  /// A plan's trial.
  ///
  /// In en, this message translates to:
  /// **'{days}-day trial'**
  String priceTrial(int days);

  /// A seller's coupons (UC-18).
  ///
  /// In en, this message translates to:
  /// **'Coupons'**
  String get couponsTitle;

  /// UC-18.
  ///
  /// In en, this message translates to:
  /// **'No coupons yet.'**
  String get couponsNone;

  /// UC-18 step 2.
  ///
  /// In en, this message translates to:
  /// **'New coupon'**
  String get newCoupon;

  /// A coupon's code.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get couponCode;

  /// UC-18 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Use up to 50 letters, digits, hyphens and underscores.'**
  String get couponCodeInvalid;

  /// A coupon taking a percentage off.
  ///
  /// In en, this message translates to:
  /// **'Percentage'**
  String get couponKindPercent;

  /// A coupon taking a fixed amount off.
  ///
  /// In en, this message translates to:
  /// **'Fixed amount'**
  String get couponKindAmount;

  /// UC-18 step 2.
  ///
  /// In en, this message translates to:
  /// **'Percentage off'**
  String get couponPercent;

  /// UC-18 AF-04.
  ///
  /// In en, this message translates to:
  /// **'Enter a percentage above 0 and at most 100, like 12.5.'**
  String get couponPercentInvalid;

  /// UC-18 step 2.
  ///
  /// In en, this message translates to:
  /// **'Amount off'**
  String get couponAmount;

  /// A coupon for the first bill only.
  ///
  /// In en, this message translates to:
  /// **'Once'**
  String get couponDurationOnce;

  /// A coupon for a number of periods.
  ///
  /// In en, this message translates to:
  /// **'Repeating'**
  String get couponDurationRepeating;

  /// A coupon for every bill.
  ///
  /// In en, this message translates to:
  /// **'Forever'**
  String get couponDurationForever;

  /// UC-18 step 2.
  ///
  /// In en, this message translates to:
  /// **'Number of periods'**
  String get couponPeriods;

  /// UC-18 AF-05.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1 period.'**
  String get couponPeriodsInvalid;

  /// UC-18 step 2.
  ///
  /// In en, this message translates to:
  /// **'Limit of uses (optional)'**
  String get couponMaxUses;

  /// UC-18.
  ///
  /// In en, this message translates to:
  /// **'Enter at least 1.'**
  String get couponMaxUsesInvalid;

  /// UC-18 step 2.
  ///
  /// In en, this message translates to:
  /// **'Set an expiry'**
  String get couponSetExpiry;

  /// UC-18 step 2.
  ///
  /// In en, this message translates to:
  /// **'Applies to (none selected: every product)'**
  String get couponProducts;

  /// Said of a coupon's duration.
  ///
  /// In en, this message translates to:
  /// **'once'**
  String get couponOnce;

  /// Said of a coupon's duration.
  ///
  /// In en, this message translates to:
  /// **'forever'**
  String get couponForever;

  /// Said of a coupon for every product.
  ///
  /// In en, this message translates to:
  /// **'all products'**
  String get couponAllProducts;

  /// FR-CP-03.
  ///
  /// In en, this message translates to:
  /// **'It cannot be applied anew. Subscriptions using it keep it for its duration.'**
  String get archiveCouponBody;

  /// UC-18 step 4.
  ///
  /// In en, this message translates to:
  /// **'Coupon archived.'**
  String get couponArchived;

  /// A coupon's percentage.
  ///
  /// In en, this message translates to:
  /// **'{percent}% off'**
  String couponPercentOff(String percent);

  /// A coupon's fixed amount.
  ///
  /// In en, this message translates to:
  /// **'{amount} off'**
  String couponAmountOff(String amount);

  /// Said of a repeating coupon.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{for 1 period} other{for {count} periods}}'**
  String couponForPeriods(int count);

  /// A coupon's expiry.
  ///
  /// In en, this message translates to:
  /// **'until {date}'**
  String couponUntil(String date);

  /// A coupon's uses.
  ///
  /// In en, this message translates to:
  /// **'{uses, plural, =1{1 use} other{{uses} uses}}'**
  String couponUses(int uses);

  /// A coupon's uses and its limit.
  ///
  /// In en, this message translates to:
  /// **'{uses} of {max} uses'**
  String couponUsesOf(int uses, int max);

  /// UC-18 step 4.
  ///
  /// In en, this message translates to:
  /// **'Archive {code}?'**
  String archiveCouponTitle(String code);

  /// UC-13: the integrations page.
  ///
  /// In en, this message translates to:
  /// **'Integrations'**
  String get integrationsTitle;

  /// UC-13 step 1.
  ///
  /// In en, this message translates to:
  /// **'No integrations yet.'**
  String get integrationsNone;

  /// UC-13 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Only Owners and Admins can change integrations.'**
  String get integrationsReadOnly;

  /// UC-13 step 2.
  ///
  /// In en, this message translates to:
  /// **'New integration'**
  String get newIntegration;

  /// UC-13 step 2.
  ///
  /// In en, this message translates to:
  /// **'App name'**
  String get integrationName;

  /// UC-13 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Enter the app\'s name.'**
  String get integrationNameRequired;

  /// UC-13 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Use at most 100 characters.'**
  String get integrationNameTooLong;

  /// UC-13 step 1.
  ///
  /// In en, this message translates to:
  /// **'No active API keys.'**
  String get integrationKeysNone;

  /// UC-13 step 3.
  ///
  /// In en, this message translates to:
  /// **'New API key'**
  String get newApiKey;

  /// UC-13 step 3.
  ///
  /// In en, this message translates to:
  /// **'Your new API key'**
  String get apiKeyCreatedTitle;

  /// UC-13 step 3, AF-03.
  ///
  /// In en, this message translates to:
  /// **'Copy this key now: it will not be shown again.'**
  String get apiKeyShownOnce;

  /// UC-13 step 3.
  ///
  /// In en, this message translates to:
  /// **'API key copied.'**
  String get apiKeyCopied;

  /// UC-13 step 3.
  ///
  /// In en, this message translates to:
  /// **'I copied it'**
  String get apiKeyDone;

  /// An API key in the list.
  ///
  /// In en, this message translates to:
  /// **'{prefix}… · created {created} · {used}'**
  String apiKeyLine(String prefix, String created, String used);

  /// When an API key was last used.
  ///
  /// In en, this message translates to:
  /// **'Last used {date}'**
  String apiKeyLastUsed(String date);

  /// An API key no app has used.
  ///
  /// In en, this message translates to:
  /// **'Never used'**
  String get apiKeyNeverUsed;

  /// UC-13 step 4.
  ///
  /// In en, this message translates to:
  /// **'Revoke'**
  String get revokeApiKey;

  /// UC-13 step 4.
  ///
  /// In en, this message translates to:
  /// **'Revoke {prefix}…?'**
  String revokeApiKeyTitle(String prefix);

  /// UC-13 step 4.
  ///
  /// In en, this message translates to:
  /// **'Apps using this key are refused from their next request on.'**
  String get revokeApiKeyBody;

  /// UC-13 step 4.
  ///
  /// In en, this message translates to:
  /// **'API key revoked.'**
  String get apiKeyRevoked;

  /// UC-13 step 6.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteIntegration;

  /// UC-13 step 6.
  ///
  /// In en, this message translates to:
  /// **'Delete {name}?'**
  String deleteIntegrationTitle(String name);

  /// UC-13 step 6.
  ///
  /// In en, this message translates to:
  /// **'Its API keys are revoked, and nothing is delivered to it any more.'**
  String get deleteIntegrationBody;

  /// UC-13 step 6.
  ///
  /// In en, this message translates to:
  /// **'Integration deleted.'**
  String get integrationDeleted;

  /// UC-14: an integration without an endpoint.
  ///
  /// In en, this message translates to:
  /// **'No webhook endpoint.'**
  String get webhookNone;

  /// UC-14: an integration's endpoint.
  ///
  /// In en, this message translates to:
  /// **'Webhook: {url}'**
  String webhookLine(String url);

  /// UC-14 step 1.
  ///
  /// In en, this message translates to:
  /// **'Set webhook endpoint'**
  String get setEndpoint;

  /// UC-14 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Change address'**
  String get changeEndpoint;

  /// UC-14 step 1.
  ///
  /// In en, this message translates to:
  /// **'Endpoint address'**
  String get endpointUrl;

  /// UC-14 AF-02.
  ///
  /// In en, this message translates to:
  /// **'Enter an https address.'**
  String get endpointUrlInvalid;

  /// UC-14 steps 3 and 4.
  ///
  /// In en, this message translates to:
  /// **'Your signing secret'**
  String get endpointSecretTitle;

  /// UC-14 steps 3 and 4.
  ///
  /// In en, this message translates to:
  /// **'Copy this secret now: it will not be shown again.'**
  String get secretShownOnce;

  /// UC-14 steps 3 and 4.
  ///
  /// In en, this message translates to:
  /// **'Signing secret copied.'**
  String get secretCopied;

  /// UC-14 step 4.
  ///
  /// In en, this message translates to:
  /// **'Replace secret'**
  String get replaceSecret;

  /// UC-14 step 4.
  ///
  /// In en, this message translates to:
  /// **'Replace the signing secret?'**
  String get replaceSecretTitle;

  /// UC-14 step 4.
  ///
  /// In en, this message translates to:
  /// **'The current secret stops signing at once: update your app with the new one.'**
  String get replaceSecretBody;

  /// UC-14 step 5.
  ///
  /// In en, this message translates to:
  /// **'Remove endpoint'**
  String get removeEndpoint;

  /// UC-14 step 5.
  ///
  /// In en, this message translates to:
  /// **'Remove the webhook endpoint?'**
  String get removeEndpointTitle;

  /// UC-14 step 5.
  ///
  /// In en, this message translates to:
  /// **'Nothing more is delivered to this app.'**
  String get removeEndpointBody;

  /// UC-14 step 5.
  ///
  /// In en, this message translates to:
  /// **'Webhook endpoint removed.'**
  String get endpointRemoved;

  /// UC-15 step 6.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get deliveriesTitle;

  /// UC-15 step 6.
  ///
  /// In en, this message translates to:
  /// **'No deliveries yet.'**
  String get deliveriesNone;

  /// UC-15: a delivery not tried yet.
  ///
  /// In en, this message translates to:
  /// **'Waiting'**
  String get deliveryWaiting;

  /// UC-15 AF-01: a delivery waiting for its next attempt.
  ///
  /// In en, this message translates to:
  /// **'Retrying'**
  String get deliveryRetrying;

  /// UC-15 step 5.
  ///
  /// In en, this message translates to:
  /// **'Delivered'**
  String get deliveryDelivered;

  /// UC-15 AF-01, AF-04.
  ///
  /// In en, this message translates to:
  /// **'Given up'**
  String get deliveryGivenUp;

  /// A delivery's attempts.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 attempt} other{{count} attempts}}'**
  String deliveryAttempts(int count);

  /// The last answer's status.
  ///
  /// In en, this message translates to:
  /// **'HTTP {code}'**
  String deliveryStatus(int code);

  /// The endpoint did not answer.
  ///
  /// In en, this message translates to:
  /// **'no answer'**
  String get deliveryNoAnswer;

  /// When a delivery is tried again.
  ///
  /// In en, this message translates to:
  /// **'next {date}'**
  String deliveryNext(String date);

  /// UC-15 step 6.
  ///
  /// In en, this message translates to:
  /// **'Resend'**
  String get resendEvent;

  /// UC-15 step 6.
  ///
  /// In en, this message translates to:
  /// **'Event queued for delivery.'**
  String get eventQueued;

  /// The language switch (FR-EM-04): Portuguese, written in Portuguese.
  ///
  /// In en, this message translates to:
  /// **'Português'**
  String get languagePortuguese;

  /// The language switch (FR-EM-04): English, written in English.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// The theme button's tooltip and accessible name; it opens a menu of the three modes.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get themeModeTooltip;

  /// The theme menu's entry that follows the browser's light or dark setting.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeModeSystem;

  /// The theme menu's entry for the light theme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeModeLight;

  /// The theme menu's entry for the dark theme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeModeDark;

  /// UC-20: the checkout page's title.
  ///
  /// In en, this message translates to:
  /// **'Checkout'**
  String get checkoutTitle;

  /// UC-20 AF-01.
  ///
  /// In en, this message translates to:
  /// **'This checkout does not exist. Check the link the app gave you.'**
  String get checkoutNotFound;

  /// No answer from the API.
  ///
  /// In en, this message translates to:
  /// **'The checkout could not be reached. Check your connection and try again.'**
  String get checkoutUnreachable;

  /// Reloads the checkout.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get checkoutTryAgain;

  /// The seller's name.
  ///
  /// In en, this message translates to:
  /// **'Sold by {seller}'**
  String checkoutSoldBy(String seller);

  /// UC-20 step 1.
  ///
  /// In en, this message translates to:
  /// **'Quantity: {quantity}'**
  String checkoutQuantity(int quantity);

  /// A monthly plan's price.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String checkoutMonthly(String amount);

  /// A yearly plan's price.
  ///
  /// In en, this message translates to:
  /// **'{amount} a year'**
  String checkoutYearly(String amount);

  /// FR-CK-25.
  ///
  /// In en, this message translates to:
  /// **'{days}-day free trial'**
  String checkoutTrial(int days);

  /// FR-CK-25: Save mode.
  ///
  /// In en, this message translates to:
  /// **'Your card is saved now and charged only when the trial ends.'**
  String get checkoutTrialNote;

  /// UC-20 step 1.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get checkoutSubtotal;

  /// UC-20 step 1.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get checkoutDiscount;

  /// UC-20 step 1.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get checkoutTotal;

  /// UC-20 step 2.
  ///
  /// In en, this message translates to:
  /// **'Your details'**
  String get checkoutDetailsTitle;

  /// FR-CK-07.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get checkoutEmail;

  /// FR-CK-07.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get checkoutName;

  /// FR-CK-08: it sets the currency.
  ///
  /// In en, this message translates to:
  /// **'Billing country'**
  String get checkoutCountry;

  /// FR-CK-08.
  ///
  /// In en, this message translates to:
  /// **'Brazil pays in reais (BRL); every other country in dollars (USD).'**
  String get checkoutCountryHint;

  /// FR-CK-07, for Brazil.
  ///
  /// In en, this message translates to:
  /// **'CPF or CNPJ'**
  String get checkoutTaxNumber;

  /// Saves the details.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get checkoutContinue;

  /// Edits the details again.
  ///
  /// In en, this message translates to:
  /// **'Change details'**
  String get checkoutChangeDetails;

  /// AF-04.
  ///
  /// In en, this message translates to:
  /// **'Type a valid email.'**
  String get checkoutEmailInvalid;

  /// FR-CK-38: an email the app gave, shown read-only.
  ///
  /// In en, this message translates to:
  /// **'Given by the app you came from; it can\'t be changed here.'**
  String get checkoutEmailFixed;

  /// AF-17.
  ///
  /// In en, this message translates to:
  /// **'This email was given by the app you came from and can\'t be changed.'**
  String get checkoutEmailFixedRefused;

  /// AF-18 (FR-CK-37).
  ///
  /// In en, this message translates to:
  /// **'This email already has an account with this seller. We sent a 6-digit code to {email}: type it to go on.'**
  String checkoutCodeSent(String email);

  /// AF-18: the code field.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get checkoutCode;

  /// AF-18: sends the code.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get checkoutConfirmCode;

  /// AF-18: gives the details again, which sends a new code.
  ///
  /// In en, this message translates to:
  /// **'Send a new code'**
  String get checkoutNewCode;

  /// AF-18.
  ///
  /// In en, this message translates to:
  /// **'{tries, plural, =0{This code is not right. Send a new code.} =1{This code is not right. 1 try left.} other{This code is not right. {tries} tries left.}}'**
  String checkoutCodeWrong(int tries);

  /// AF-18: expired, tries used up, or none sent.
  ///
  /// In en, this message translates to:
  /// **'This code no longer works. Send a new code.'**
  String get checkoutCodeSpent;

  /// AF-18: paying before the code.
  ///
  /// In en, this message translates to:
  /// **'Confirm your email with the code we sent to it first.'**
  String get checkoutCodeRequired;

  /// FR-CK-37: the email's budget of codes is spent.
  ///
  /// In en, this message translates to:
  /// **'Too many codes were sent to this email. Try again later.'**
  String get checkoutTooManyCodes;

  /// AF-04.
  ///
  /// In en, this message translates to:
  /// **'Type your name, up to 200 characters.'**
  String get checkoutNameInvalid;

  /// AF-04.
  ///
  /// In en, this message translates to:
  /// **'Choose your billing country.'**
  String get checkoutCountryInvalid;

  /// AF-04.
  ///
  /// In en, this message translates to:
  /// **'Your CPF or CNPJ is required.'**
  String get checkoutTaxNumberMissing;

  /// AF-04.
  ///
  /// In en, this message translates to:
  /// **'This CPF or CNPJ is not valid.'**
  String get checkoutTaxNumberInvalid;

  /// FR-CP-08.
  ///
  /// In en, this message translates to:
  /// **'Coupon code'**
  String get checkoutCoupon;

  /// FR-CP-08.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get checkoutApplyCoupon;

  /// Takes the coupon off.
  ///
  /// In en, this message translates to:
  /// **'Remove coupon {code}'**
  String checkoutRemoveCoupon(String code);

  /// AF-11.
  ///
  /// In en, this message translates to:
  /// **'This coupon can\'t be used here.'**
  String get checkoutCouponRejected;

  /// UC-20 step 5.
  ///
  /// In en, this message translates to:
  /// **'Pay by card'**
  String get checkoutPayByCard;

  /// UC-20 step 6.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String checkoutPay(String amount);

  /// FR-CK-25.
  ///
  /// In en, this message translates to:
  /// **'Save card and start the trial'**
  String get checkoutStartTrial;

  /// A plan with nothing due now.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get checkoutSaveCard;

  /// A one-off product a coupon makes free.
  ///
  /// In en, this message translates to:
  /// **'Get it for free'**
  String get checkoutGetFree;

  /// AF-12: back to the app's cancellation address.
  ///
  /// In en, this message translates to:
  /// **'Leave without paying'**
  String get checkoutLeave;

  /// UC-20 step 14.
  ///
  /// In en, this message translates to:
  /// **'Payment confirmed. Thank you!'**
  String get checkoutPaid;

  /// Goes to the app's success address.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get checkoutBackToApp;

  /// FR-CK-21.
  ///
  /// In en, this message translates to:
  /// **'Confirming your payment…'**
  String get checkoutProcessing;

  /// UC-24 step 2: Pix, offered as manual Pix.
  ///
  /// In en, this message translates to:
  /// **'Pay with Pix'**
  String get checkoutPayByPix;

  /// UC-24 step 4: the heading over the QR code.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount} with Pix'**
  String checkoutPixTitle(String amount);

  /// UC-24 steps 4 and 5.
  ///
  /// In en, this message translates to:
  /// **'Scan the QR code with your bank\'s app, or copy the code and paste it there. Check the amount and the receiver before you pay.'**
  String get checkoutPixInstructions;

  /// What a screen reader says of the QR code.
  ///
  /// In en, this message translates to:
  /// **'QR code of the Pix payment'**
  String get checkoutPixQr;

  /// The label of the code to copy.
  ///
  /// In en, this message translates to:
  /// **'Pix copy-and-paste code'**
  String get checkoutPixCode;

  /// UC-24 step 4.
  ///
  /// In en, this message translates to:
  /// **'Copy code'**
  String get checkoutPixCopy;

  /// The code is on the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Code copied.'**
  String get checkoutPixCopied;

  /// UC-24 step 4: the seller confirms by hand (BR-15).
  ///
  /// In en, this message translates to:
  /// **'{seller} confirms the payment by hand once it arrives, which can take some time. This page checks on its own: you can keep it open or come back later.'**
  String checkoutPixWaiting(String seller);

  /// UC-24 AF-02.
  ///
  /// In en, this message translates to:
  /// **'{seller} did not find your Pix payment, so it was not confirmed. You can pay again. If you did pay, contact {seller} with the proof from your bank.'**
  String checkoutPixRejected(String seller);

  /// UC-24 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Pix is no longer offered for this checkout.'**
  String get checkoutPixNotOffered;

  /// AF-02.
  ///
  /// In en, this message translates to:
  /// **'This checkout has expired. Go back to the app to start again.'**
  String get checkoutExpired;

  /// AF-02.
  ///
  /// In en, this message translates to:
  /// **'This checkout was canceled.'**
  String get checkoutCanceled;

  /// AF-02.
  ///
  /// In en, this message translates to:
  /// **'This checkout can no longer be paid.'**
  String get checkoutNotPayable;

  /// AF-13.
  ///
  /// In en, this message translates to:
  /// **'This seller cannot take payments now.'**
  String get checkoutSellerSuspended;

  /// AF-03.
  ///
  /// In en, this message translates to:
  /// **'This product cannot be bought from your country.'**
  String get checkoutNoAmountInCurrency;

  /// AF-05.
  ///
  /// In en, this message translates to:
  /// **'Card payment is not offered for this currency.'**
  String get checkoutCardNotOffered;

  /// AF-08.
  ///
  /// In en, this message translates to:
  /// **'Your card was declined. Try another card.'**
  String get checkoutDeclined;

  /// AF-15 (FR-CK-32).
  ///
  /// In en, this message translates to:
  /// **'A card issued in Brazil pays in reais only: choose Brazil as your billing country.'**
  String get checkoutCardCurrencyMismatch;

  /// AF-06.
  ///
  /// In en, this message translates to:
  /// **'The payment company could not take your card. Enter it again.'**
  String get checkoutCardAccountFailed;

  /// AF-07.
  ///
  /// In en, this message translates to:
  /// **'Card payment is unavailable right now. Try again later.'**
  String get checkoutCardUnavailable;

  /// Stripe.js did not load.
  ///
  /// In en, this message translates to:
  /// **'The card fields could not load. Check your connection, or turn off what blocks them, and try again.'**
  String get checkoutCardFieldsUnavailable;

  /// UC-37 AF-03: a session link that no longer works.
  ///
  /// In en, this message translates to:
  /// **'This link was already used or has expired. Go back to the app and open your billing again for a new link.'**
  String get customerLinkRefused;

  /// The customer area without a customer session.
  ///
  /// In en, this message translates to:
  /// **'Your session in this area has ended. Open it again from the app.'**
  String get customerAreaNoSession;

  /// The customer area's greeting, by name or email.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String customerAreaGreeting(String name);

  /// The greeting for a customer with neither name nor email.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get customerAreaHello;

  /// Under the greeting.
  ///
  /// In en, this message translates to:
  /// **'This is your billing area with {seller}.'**
  String customerAreaIntro(String seller);

  /// FR-CA-07: the link back to the app's return address.
  ///
  /// In en, this message translates to:
  /// **'Back to {seller}'**
  String customerAreaBack(String seller);

  /// UC-38 step 1: the sign-in page's title.
  ///
  /// In en, this message translates to:
  /// **'Sign in to your billing area'**
  String get customerSignInTitle;

  /// UC-38 step 1.
  ///
  /// In en, this message translates to:
  /// **'Type the email you use with this seller. We will email you a link that works once, for 15 minutes.'**
  String get customerSignInIntro;

  /// UC-38 step 1: sends the request.
  ///
  /// In en, this message translates to:
  /// **'Email me a link'**
  String get customerSignInSend;

  /// UC-38 step 2, AF-01: the same answer whether or not the email is known.
  ///
  /// In en, this message translates to:
  /// **'If this email belongs to a customer of this seller, a sign-in link is on its way. It works once, for 15 minutes.'**
  String get customerSignInSent;

  /// UC-38 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid email address.'**
  String get customerSignInEmailInvalid;

  /// NFR-11: the email, or this address, asked too often.
  ///
  /// In en, this message translates to:
  /// **'Too many requests for now. Wait a few minutes and try again.'**
  String get customerSignInTooMany;

  /// UC-38 AF-02: on a link that no longer works, opens the sign-in page.
  ///
  /// In en, this message translates to:
  /// **'Email me a new link'**
  String get customerLinkNew;

  /// UC-38 step 1: the heading above the seller's customer area sign-in address.
  ///
  /// In en, this message translates to:
  /// **'Your customers\' sign-in page'**
  String get settingsCustomerSignIn;

  /// UC-38 step 1.
  ///
  /// In en, this message translates to:
  /// **'Customers who come straight to Moneta ask here for a link to their billing area. Link to it from your site or app.'**
  String get settingsCustomerSignInHelp;

  /// UC-39 step 1: section heading.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get customerAreaSubscriptions;

  /// UC-39 step 1.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions yet.'**
  String get customerAreaNoSubscriptions;

  /// UC-39 step 2: section heading.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get customerAreaBills;

  /// UC-39 step 2.
  ///
  /// In en, this message translates to:
  /// **'No bills yet.'**
  String get customerAreaNoBills;

  /// UC-39 step 3: section heading.
  ///
  /// In en, this message translates to:
  /// **'Billing details'**
  String get customerAreaDetails;

  /// UC-39 AF-04.
  ///
  /// In en, this message translates to:
  /// **'Changing your country does not change the currency of your subscriptions; new purchases follow it.'**
  String get customerAreaCurrencyNote;

  /// UC-39 step 3.
  ///
  /// In en, this message translates to:
  /// **'Your billing details were saved.'**
  String get customerDetailsSaved;

  /// A subscription in its trial.
  ///
  /// In en, this message translates to:
  /// **'Trial'**
  String get subscriptionTrialing;

  /// An active subscription.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscriptionActive;

  /// A subscription whose renewal is unpaid.
  ///
  /// In en, this message translates to:
  /// **'Payment overdue'**
  String get subscriptionPastDue;

  /// A suspended subscription.
  ///
  /// In en, this message translates to:
  /// **'Suspended'**
  String get subscriptionSuspended;

  /// A canceled subscription.
  ///
  /// In en, this message translates to:
  /// **'Canceled'**
  String get subscriptionCanceled;

  /// A per-seat subscription's seats.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 seat} other{{count} seats}}'**
  String customerAreaSeats(int count);

  /// The coupon a subscription keeps.
  ///
  /// In en, this message translates to:
  /// **'coupon {code}'**
  String customerAreaCoupon(String code);

  /// FR-CA-04: the next charge's date and amount.
  ///
  /// In en, this message translates to:
  /// **'Next charge on {date}: {amount}'**
  String customerAreaNextCharge(String date, String amount);

  /// FR-CA-04: the change scheduled for the next renewal.
  ///
  /// In en, this message translates to:
  /// **'From {date}: {plan}'**
  String customerAreaScheduled(String date, String plan);

  /// The subscription's default card.
  ///
  /// In en, this message translates to:
  /// **'Card: {card}'**
  String customerAreaCard(String card);

  /// The subscription's backup card.
  ///
  /// In en, this message translates to:
  /// **'Backup card: {card}'**
  String customerAreaBackupCard(String card);

  /// A saved card.
  ///
  /// In en, this message translates to:
  /// **'{brand} •••• {last4}, expires {expiry}'**
  String customerAreaCardDetails(String brand, String last4, String expiry);

  /// A bill's due date.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String customerAreaBillDue(String date);

  /// A bill not yet paid.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get billOpen;

  /// A paid bill.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billPaid;

  /// A bill that will not be charged.
  ///
  /// In en, this message translates to:
  /// **'Void'**
  String get billVoid;

  /// A payment awaiting its result.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get paymentPending;

  /// A successful payment.
  ///
  /// In en, this message translates to:
  /// **'Succeeded'**
  String get paymentSucceeded;

  /// A failed payment.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get paymentFailed;

  /// A refund under its payment in the customer area.
  ///
  /// In en, this message translates to:
  /// **'Refund of {amount}'**
  String customerAreaRefund(String amount);

  /// A refund the payment company has not confirmed yet.
  ///
  /// In en, this message translates to:
  /// **'Being confirmed'**
  String get refundPending;

  /// A refund whose money was returned.
  ///
  /// In en, this message translates to:
  /// **'Refunded'**
  String get refundSucceeded;

  /// A refund the payment company could not make.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get refundFailed;

  /// A paid bill's receipt, by its number: the button that opens it and its title.
  ///
  /// In en, this message translates to:
  /// **'Receipt no. {number}'**
  String receiptNumber(int number);

  /// The day a receipt's bill was paid.
  ///
  /// In en, this message translates to:
  /// **'Paid on {date}'**
  String receiptPaidOn(String date);

  /// The seller or the customer on a receipt, with their tax number.
  ///
  /// In en, this message translates to:
  /// **'{name} · tax number {taxNumber}'**
  String receiptParty(String name, String taxNumber);

  /// One line of a receipt.
  ///
  /// In en, this message translates to:
  /// **'{description} × {quantity}: {amount}'**
  String receiptLine(String description, int quantity, String amount);

  /// A receipt's total.
  ///
  /// In en, this message translates to:
  /// **'Total: {amount}'**
  String receiptTotal(String amount);

  /// The card a receipt's bill was paid with.
  ///
  /// In en, this message translates to:
  /// **'Paid with {card}'**
  String receiptPaidWith(String card);

  /// The API could not answer the receipt.
  ///
  /// In en, this message translates to:
  /// **'The receipt could not be loaded. Try again later.'**
  String get receiptUnavailable;

  /// Opens the dialog to change a subscription's price or seats, and its title.
  ///
  /// In en, this message translates to:
  /// **'Change plan'**
  String get customerChangePlan;

  /// The label of the list of prices to move to.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get customerChangePrice;

  /// The subscription's own price in the list.
  ///
  /// In en, this message translates to:
  /// **'{terms} (current)'**
  String customerChangeCurrent(String terms);

  /// The number of seats of a per-seat price.
  ///
  /// In en, this message translates to:
  /// **'Seats'**
  String get customerChangeSeats;

  /// Explains when a change applies.
  ///
  /// In en, this message translates to:
  /// **'A higher price or more seats applies now, and your card is charged for the rest of the period. A lower price or fewer seats applies at the next renewal.'**
  String get customerChangeNote;

  /// Confirms the change.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get customerChangeConfirm;

  /// The change applied and nothing was charged.
  ///
  /// In en, this message translates to:
  /// **'Your plan changed.'**
  String get customerChangeApplied;

  /// The change applied and the card paid the difference.
  ///
  /// In en, this message translates to:
  /// **'Your plan changed, and your card was charged {amount}.'**
  String customerChangeCharged(String amount);

  /// A decrease was scheduled.
  ///
  /// In en, this message translates to:
  /// **'The change applies at your next renewal.'**
  String get customerChangeScheduled;

  /// The current terms were chosen again.
  ///
  /// In en, this message translates to:
  /// **'Your plan stays as it is, and no change is scheduled.'**
  String get customerChangeKept;

  /// The charge is pending.
  ///
  /// In en, this message translates to:
  /// **'Your card\'s payment is being confirmed; your plan changes once it is.'**
  String get customerChangeWaiting;

  /// AF-05.
  ///
  /// In en, this message translates to:
  /// **'Your card was declined, so nothing changed. Try again, or use another card.'**
  String get customerChangeDeclined;

  /// AF-05 without a card.
  ///
  /// In en, this message translates to:
  /// **'There is no card to charge for this change, so nothing changed.'**
  String get customerChangeNoCard;

  /// AF-02.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 seat or more.'**
  String get customerChangeQuantity;

  /// AF-01.
  ///
  /// In en, this message translates to:
  /// **'This plan can no longer be chosen.'**
  String get customerChangePriceUnavailable;

  /// AF-10: suspended or canceled.
  ///
  /// In en, this message translates to:
  /// **'This subscription cannot be changed now.'**
  String get customerChangeClosed;

  /// A change is pending.
  ///
  /// In en, this message translates to:
  /// **'An earlier change is still waiting for its payment. Try again shortly.'**
  String get customerChangeStillWaiting;

  /// UC-29: a subscription canceled at the end of its period; the date it ends.
  ///
  /// In en, this message translates to:
  /// **'Ends on {date}'**
  String customerAreaEndsOn(String date);

  /// UC-29: the button that opens the cancellation dialog.
  ///
  /// In en, this message translates to:
  /// **'Cancel subscription'**
  String get customerCancelSubscription;

  /// UC-29 step 5: the button that undoes a cancellation at the end of the period.
  ///
  /// In en, this message translates to:
  /// **'Undo cancellation'**
  String get customerUndoCancellation;

  /// UC-29: the cancellation dialog's title.
  ///
  /// In en, this message translates to:
  /// **'Cancel subscription?'**
  String get customerCancelTitle;

  /// UC-29: what each choice does; the date the period ends.
  ///
  /// In en, this message translates to:
  /// **'Cancel at the end of the period to keep using it until {date}, or now to end it today.'**
  String customerCancelNote(String date);

  /// UC-29 AF-03: a suspended subscription can only end now.
  ///
  /// In en, this message translates to:
  /// **'This subscription is suspended, so canceling ends it now.'**
  String get customerCancelSuspendedNote;

  /// UC-29: closes the dialog without canceling.
  ///
  /// In en, this message translates to:
  /// **'Keep subscription'**
  String get customerCancelKeep;

  /// UC-29 step 2: cancel when the period ends.
  ///
  /// In en, this message translates to:
  /// **'At the end of the period'**
  String get customerCancelAtPeriodEnd;

  /// UC-29 step 3: cancel at once.
  ///
  /// In en, this message translates to:
  /// **'Cancel now'**
  String get customerCancelNow;

  /// UC-29 step 2 done; the date it ends.
  ///
  /// In en, this message translates to:
  /// **'Your subscription stays active until {date}, then ends.'**
  String customerCanceledAtPeriodEnd(String date);

  /// UC-29 step 3 done.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is canceled.'**
  String get customerCanceledNow;

  /// UC-29 step 5 done.
  ///
  /// In en, this message translates to:
  /// **'The cancellation is undone: your subscription renews.'**
  String get customerCancellationUndone;

  /// UC-29 AF-01.
  ///
  /// In en, this message translates to:
  /// **'This subscription is already canceled.'**
  String get customerCancelAlreadyCanceled;

  /// UC-29 AF-02.
  ///
  /// In en, this message translates to:
  /// **'There is no cancellation to undo, or the period has ended.'**
  String get customerCancelNothingToUndo;

  /// UC-29: a payment of the subscription is pending.
  ///
  /// In en, this message translates to:
  /// **'A payment is being confirmed. Try again in a few minutes; nothing changed.'**
  String get customerCancelSettling;

  /// UC-29: the API could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The subscription could not be changed right now. Try again later.'**
  String get customerCancelUnavailable;

  /// UC-30: the bill page's title.
  ///
  /// In en, this message translates to:
  /// **'Your bill'**
  String get billPageTitle;

  /// UC-30: no bill has the link's identifier.
  ///
  /// In en, this message translates to:
  /// **'This pay link does not match any bill.'**
  String get billPageNotFound;

  /// UC-30 step 5 and AF-01.
  ///
  /// In en, this message translates to:
  /// **'This bill is paid. Thank you!'**
  String get billPagePaid;

  /// UC-30 AF-02.
  ///
  /// In en, this message translates to:
  /// **'This bill can no longer be paid: its subscription was canceled. Buy again from the seller\'s app.'**
  String get billPageNoLongerPayable;

  /// UC-30: the bill's subscription is not past due.
  ///
  /// In en, this message translates to:
  /// **'This bill is not overdue: it is charged to your card on its own.'**
  String get billPageNotOverdue;

  /// UC-30: a payment of the bill is pending.
  ///
  /// In en, this message translates to:
  /// **'A payment of this bill is being confirmed. Try again in a few minutes.'**
  String get billPageSettling;

  /// UC-30: a Brazilian card on a bill in another currency.
  ///
  /// In en, this message translates to:
  /// **'A card issued in Brazil pays in reais only. Use a card issued elsewhere.'**
  String get billPageCardCurrencyMismatch;

  /// UC-30: the period the bill pays for.
  ///
  /// In en, this message translates to:
  /// **'For {start} to {end}'**
  String billPagePeriod(String start, String end);

  /// UC-30: the button on an overdue bill.
  ///
  /// In en, this message translates to:
  /// **'Pay'**
  String get customerBillPay;

  /// UC-30: the dialog choosing the card.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String customerBillPayTitle(String amount);

  /// UC-30: opens the bill's page to type a card.
  ///
  /// In en, this message translates to:
  /// **'Use a new card'**
  String get customerBillPayNewCard;

  /// UC-30 step 6.
  ///
  /// In en, this message translates to:
  /// **'The bill is paid, and your subscription is active again.'**
  String get customerBillPaid;

  /// UC-30: the company has not settled the payment yet.
  ///
  /// In en, this message translates to:
  /// **'Your payment is being confirmed. The bill shows as paid once it is.'**
  String get customerBillPayWaiting;

  /// UC-30 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Your card was declined. Try another card.'**
  String get customerBillPayDeclined;

  /// UC-30: a saved card needs the bank's step.
  ///
  /// In en, this message translates to:
  /// **'Your bank asks you to confirm this card. Pay with a new card and type its details.'**
  String get customerBillPayNeedsDetails;

  /// UC-30: a payment of the bill is pending.
  ///
  /// In en, this message translates to:
  /// **'A payment of this bill is being confirmed. Try again in a few minutes.'**
  String get customerBillPaySettling;

  /// UC-30: the bill is paid, void or not overdue.
  ///
  /// In en, this message translates to:
  /// **'This bill cannot be paid now. It may already be paid.'**
  String get customerBillPayRefused;

  /// UC-30: the API could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The bill could not be paid right now. Try again later.'**
  String get customerBillPayUnavailable;

  /// UC-31: the button on a subscription.
  ///
  /// In en, this message translates to:
  /// **'Add a card'**
  String get customerAddCard;

  /// UC-31: opens the default and backup choice.
  ///
  /// In en, this message translates to:
  /// **'Payment methods'**
  String get customerChooseMethods;

  /// UC-31: the page's title.
  ///
  /// In en, this message translates to:
  /// **'Add a card'**
  String get addCardTitle;

  /// UC-31 step 2.
  ///
  /// In en, this message translates to:
  /// **'Type your card. It is saved with the payment company, which charges it only when a bill is due.'**
  String get addCardIntro;

  /// UC-31 step 5.
  ///
  /// In en, this message translates to:
  /// **'Save card'**
  String get addCardSave;

  /// UC-31 step 5.
  ///
  /// In en, this message translates to:
  /// **'{card} is saved. Choose it as this subscription\'s default or backup under Payment methods.'**
  String addCardSaved(String card);

  /// UC-31: the company has not confirmed the card yet.
  ///
  /// In en, this message translates to:
  /// **'Your card is being confirmed. It shows in Payment methods once it is.'**
  String get addCardProcessing;

  /// UC-31: returns to the customer area.
  ///
  /// In en, this message translates to:
  /// **'Back to your billing area'**
  String get addCardBack;

  /// UC-31 AF-06.
  ///
  /// In en, this message translates to:
  /// **'This subscription is not one of yours.'**
  String get addCardNotFound;

  /// UC-31: a canceled subscription.
  ///
  /// In en, this message translates to:
  /// **'This subscription is canceled, so its payment methods no longer change.'**
  String get addCardCanceled;

  /// UC-31 AF-08.
  ///
  /// In en, this message translates to:
  /// **'A card issued in Brazil pays in reais only, so it cannot pay this subscription. Use a card issued elsewhere.'**
  String get addCardCurrencyMismatch;

  /// UC-31: the setup already saved its card.
  ///
  /// In en, this message translates to:
  /// **'This card is already saved.'**
  String get addCardAlreadySaved;

  /// UC-31 step 6.
  ///
  /// In en, this message translates to:
  /// **'Payment methods for {product}'**
  String chooseMethodsTitle(String product);

  /// UC-31 step 6: the default method.
  ///
  /// In en, this message translates to:
  /// **'Charged first'**
  String get chooseMethodsDefault;

  /// UC-31 step 6: the backup method.
  ///
  /// In en, this message translates to:
  /// **'Charged if the first fails'**
  String get chooseMethodsBackup;

  /// UC-31 step 6: no backup method.
  ///
  /// In en, this message translates to:
  /// **'No backup'**
  String get chooseMethodsNoBackup;

  /// UC-31 step 6.
  ///
  /// In en, this message translates to:
  /// **'The payment methods are saved.'**
  String get chooseMethodsSaved;

  /// UC-31 AF-05.
  ///
  /// In en, this message translates to:
  /// **'The backup must be a different card.'**
  String get chooseMethodsSameCard;

  /// UC-31 AF-10.
  ///
  /// In en, this message translates to:
  /// **'A card issued in Brazil pays in reais only: choose another card for this subscription.'**
  String get chooseMethodsBrazilianCard;

  /// UC-31: the card's account takes no payments in the currency.
  ///
  /// In en, this message translates to:
  /// **'This card cannot pay in this subscription\'s currency: choose another.'**
  String get chooseMethodsCurrencyNotTaken;

  /// UC-31: a method reported unusable.
  ///
  /// In en, this message translates to:
  /// **'This card can no longer be charged: choose another.'**
  String get chooseMethodsUnusable;

  /// UC-31: the API could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The payment methods could not be saved right now. Try again later.'**
  String get chooseMethodsUnavailable;

  /// UC-32: the section of saved methods.
  ///
  /// In en, this message translates to:
  /// **'Saved cards'**
  String get customerMethodsTitle;

  /// UC-32: no saved method.
  ///
  /// In en, this message translates to:
  /// **'No saved cards.'**
  String get customerMethodsNone;

  /// UC-32 AF-01: a card its company reported removed.
  ///
  /// In en, this message translates to:
  /// **'Can no longer be charged'**
  String get customerMethodUnusable;

  /// UC-32 step 1.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get customerMethodRemove;

  /// UC-32 step 1: the confirmation's title.
  ///
  /// In en, this message translates to:
  /// **'Remove {card}?'**
  String customerMethodRemoveTitle(String card);

  /// UC-32 step 3.
  ///
  /// In en, this message translates to:
  /// **'It is no longer charged, and the payment company removes it too. A subscription charged to it first is charged to its backup card, or, without one, its bills are emailed to you to be paid.'**
  String get customerMethodRemoveBody;

  /// UC-32 step 4.
  ///
  /// In en, this message translates to:
  /// **'The card is removed.'**
  String get customerMethodRemoved;

  /// UC-32 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This card is no longer saved.'**
  String get customerMethodNotFound;

  /// UC-32: the API could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The card could not be removed right now. Try again later.'**
  String get customerMethodRemoveUnavailable;

  /// UC-40: the seller area's customers page.
  ///
  /// In en, this message translates to:
  /// **'Customers'**
  String get customersTitle;

  /// UC-40 step 1: the search field.
  ///
  /// In en, this message translates to:
  /// **'Search by email, name or reference'**
  String get customersSearch;

  /// UC-40 step 2: a search that found none.
  ///
  /// In en, this message translates to:
  /// **'No customers found.'**
  String get customersNone;

  /// A customer whose personal data was deleted (UC-41).
  ///
  /// In en, this message translates to:
  /// **'Erased customer'**
  String get customerErased;

  /// The seller app's reference for a customer.
  ///
  /// In en, this message translates to:
  /// **'Reference {reference}'**
  String customerReference(String reference);

  /// When the customer was created.
  ///
  /// In en, this message translates to:
  /// **'Since {date}'**
  String customerSince(String date);

  /// UC-40 step 4: downloads everything kept about the customer (FR-CU-05).
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get customerExport;

  /// UC-40 step 4: the export downloaded.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s data was downloaded.'**
  String get customerExported;

  /// UC-40 step 3: the customer page's subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Subscriptions'**
  String get customerSubscriptions;

  /// UC-40 step 3: a customer without subscriptions.
  ///
  /// In en, this message translates to:
  /// **'No subscriptions.'**
  String get customerNoSubscriptions;

  /// UC-40 step 3: the customer page's bills.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get customerBills;

  /// UC-40 step 3: a customer without bills.
  ///
  /// In en, this message translates to:
  /// **'No bills.'**
  String get customerNoBills;

  /// UC-34 step 1: refunds a payment.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get refundPayment;

  /// UC-34 step 2: what remains to refund.
  ///
  /// In en, this message translates to:
  /// **'Up to {amount} can be refunded.'**
  String refundRemaining(String amount);

  /// UC-34 step 2: the amount field.
  ///
  /// In en, this message translates to:
  /// **'Amount ({currency})'**
  String refundAmount(String currency);

  /// UC-34 AF-01.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount above zero and no more than what remains.'**
  String get refundAmountInvalid;

  /// UC-34 step 4: the company returned the money.
  ///
  /// In en, this message translates to:
  /// **'The payment was refunded.'**
  String get refundDone;

  /// UC-34 step 4: the company confirms it later.
  ///
  /// In en, this message translates to:
  /// **'The payment company is confirming the refund.'**
  String get refundProcessing;

  /// UC-34 AF-03.
  ///
  /// In en, this message translates to:
  /// **'The payment company could not be reached; nothing was refunded. Try again later.'**
  String get refundUnavailable;

  /// UC-41 step 1: deletes the customer's personal data, on their request.
  ///
  /// In en, this message translates to:
  /// **'Delete personal data'**
  String get customerErase;

  /// UC-41 step 1: the confirmation's title.
  ///
  /// In en, this message translates to:
  /// **'Delete this customer\'s personal data?'**
  String get customerEraseTitle;

  /// UC-41 steps 2 to 4.
  ///
  /// In en, this message translates to:
  /// **'Do this only on the customer\'s request. Their subscriptions are canceled at once, their saved cards removed, and their name, email, tax number and reference erased. Their bills, payments, refunds and receipts are kept for as long as tax law requires. This cannot be undone.'**
  String get customerEraseBody;

  /// UC-41: done.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s personal data was deleted.'**
  String get customerErasedDone;

  /// UC-41: an erased customer's page.
  ///
  /// In en, this message translates to:
  /// **'Personal data deleted on {date}.'**
  String customerErasedOn(String date);

  /// UC-40 step 3: when a subscription's current period ends; it renews then.
  ///
  /// In en, this message translates to:
  /// **'Current period ends on {date}'**
  String sellerSubscriptionPeriodEnds(String date);

  /// UC-29 step 2: a subscription canceled at the end of its period; the date it ends.
  ///
  /// In en, this message translates to:
  /// **'Cancels on {date}'**
  String sellerSubscriptionCancelsOn(String date);

  /// UC-40 step 3: a subscription's identifier, for support and the App API.
  ///
  /// In en, this message translates to:
  /// **'ID {id}'**
  String sellerSubscriptionId(String id);

  /// UC-40 step 3: the identifier is on the clipboard.
  ///
  /// In en, this message translates to:
  /// **'Subscription ID copied.'**
  String get sellerSubscriptionIdCopied;

  /// UC-29 step 2 in the seller area, the default; the date the period ends.
  ///
  /// In en, this message translates to:
  /// **'At the end of the period ({date})'**
  String sellerCancelAtPeriodEnd(String date);

  /// UC-29 step 2: what canceling at the end of the period does.
  ///
  /// In en, this message translates to:
  /// **'The customer keeps access until then, and nothing more is charged.'**
  String get sellerCancelAtPeriodEndNote;

  /// UC-29 step 3 in the seller area: cancel at once.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get sellerCancelNow;

  /// UC-29 step 3: what canceling now does.
  ///
  /// In en, this message translates to:
  /// **'The customer loses access at once, and the subscription\'s open bills are voided.'**
  String get sellerCancelNowNote;

  /// UC-29: a cancellation at the end of the period is pending, so only now is offered; the date it ends.
  ///
  /// In en, this message translates to:
  /// **'This subscription already ends on {date}. Canceling now ends it today.'**
  String sellerCancelPendingNote(String date);

  /// UC-29 step 2 done in the seller area; the date it ends.
  ///
  /// In en, this message translates to:
  /// **'The subscription stays active until {date}, then ends.'**
  String sellerCanceledAtPeriodEnd(String date);

  /// UC-29 step 3 done in the seller area.
  ///
  /// In en, this message translates to:
  /// **'The subscription is canceled.'**
  String get sellerCanceledNow;

  /// UC-29 step 5 done in the seller area.
  ///
  /// In en, this message translates to:
  /// **'The cancellation is undone: the subscription renews as before.'**
  String get sellerCancellationUndone;

  /// UC-28 in the seller area: when a change applies and what it charges.
  ///
  /// In en, this message translates to:
  /// **'A higher price or more seats applies now: the customer\'s default card is charged for the rest of the period, prorated. A lower price or fewer seats applies at the next renewal. A coupon applies from the next bill.'**
  String get sellerChangeNote;

  /// UC-28: the current terms again drop the change scheduled for the renewal.
  ///
  /// In en, this message translates to:
  /// **'Confirming the current plan and seats cancels the change scheduled for {date}.'**
  String sellerChangeDropsScheduled(String date);

  /// FR-CP-07: takes the subscription's coupon off.
  ///
  /// In en, this message translates to:
  /// **'Remove the coupon {code}'**
  String sellerChangeRemoveCoupon(String code);

  /// UC-28 step 3 done in the seller area.
  ///
  /// In en, this message translates to:
  /// **'The change applies now.'**
  String get sellerChangeApplied;

  /// UC-28 step 3: applied, with the prorated charge.
  ///
  /// In en, this message translates to:
  /// **'The change applies now, and the customer\'s card was charged {amount}.'**
  String sellerChangeCharged(String amount);

  /// UC-28 step 5: scheduled for the renewal.
  ///
  /// In en, this message translates to:
  /// **'The change applies at the renewal on {date}.'**
  String sellerChangeScheduled(String date);

  /// UC-28 step 5, when the renewal's date is not known.
  ///
  /// In en, this message translates to:
  /// **'The change applies at the next renewal.'**
  String get sellerChangeScheduledUndated;

  /// UC-28: the current terms again.
  ///
  /// In en, this message translates to:
  /// **'The subscription keeps its terms, and no change is scheduled.'**
  String get sellerChangeKept;

  /// UC-28: 202, the change waits for its charge.
  ///
  /// In en, this message translates to:
  /// **'The card\'s payment is being confirmed; the change applies once it is.'**
  String get sellerChangeWaiting;

  /// FR-CP-07: coupon set.
  ///
  /// In en, this message translates to:
  /// **'The coupon applies from the next bill.'**
  String get sellerCouponSet;

  /// FR-CP-07: coupon removed.
  ///
  /// In en, this message translates to:
  /// **'The coupon was removed.'**
  String get sellerCouponRemoved;

  /// UC-28 AF-05 in the seller area.
  ///
  /// In en, this message translates to:
  /// **'The customer\'s card was declined, so nothing changed.'**
  String get sellerChangeDeclined;

  /// UC-28 AF-05: no card to charge.
  ///
  /// In en, this message translates to:
  /// **'The subscription has no card to charge for this change, so nothing changed. The customer adds one in the customer area.'**
  String get sellerChangeNoCard;

  /// UC-28 AF-10 in the seller area.
  ///
  /// In en, this message translates to:
  /// **'A suspended or canceled subscription cannot be changed.'**
  String get sellerChangeClosed;

  /// UC-28 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This coupon code does not exist.'**
  String get changeCouponUnknown;

  /// UC-28 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This coupon is archived.'**
  String get changeCouponArchived;

  /// UC-28 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This coupon has expired.'**
  String get changeCouponExpired;

  /// UC-28 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This coupon has been used up.'**
  String get changeCouponUsedUp;

  /// UC-28 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This coupon does not apply to this subscription\'s product.'**
  String get changeCouponNotForProduct;

  /// UC-28 AF-03.
  ///
  /// In en, this message translates to:
  /// **'This coupon\'s amount is in another currency than the subscription\'s.'**
  String get changeCouponCurrency;

  /// FR-CP-07: a coupon is set by its code.
  ///
  /// In en, this message translates to:
  /// **'Enter the coupon\'s code.'**
  String get changeCouponRequired;

  /// UC-28 step 1: nothing was asked.
  ///
  /// In en, this message translates to:
  /// **'Choose another plan, other seats or a coupon.'**
  String get changeNothing;

  /// UC-43: the seller area's reports page.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reportsTitle;

  /// UC-43 step 2: what was charged, refunded and kept.
  ///
  /// In en, this message translates to:
  /// **'Money in'**
  String get reportCharged;

  /// UC-43 step 2: figures by day.
  ///
  /// In en, this message translates to:
  /// **'By day'**
  String get reportByDay;

  /// UC-43 step 2: figures by month.
  ///
  /// In en, this message translates to:
  /// **'By month'**
  String get reportByMonth;

  /// A report's period, both days included.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String reportPeriod(String from, String to);

  /// UC-43 step 2: a currency's or a day's figures.
  ///
  /// In en, this message translates to:
  /// **'Charged {charged} · Refunded {refunded} · Kept {kept}'**
  String reportChargedTotals(String charged, String refunded, String kept);

  /// UC-43 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Nothing was charged in this period.'**
  String get reportNothingCharged;

  /// UC-43 step 3.
  ///
  /// In en, this message translates to:
  /// **'What failed'**
  String get reportFailures;

  /// UC-43 step 3: the failed payments.
  ///
  /// In en, this message translates to:
  /// **'Failed payments'**
  String get reportFailedPayments;

  /// UC-43 step 3: none failed.
  ///
  /// In en, this message translates to:
  /// **'No payment failed in this period.'**
  String get reportNoFailedPayments;

  /// A payment the card's issuer declined.
  ///
  /// In en, this message translates to:
  /// **'Declined'**
  String get reportDeclined;

  /// A payment the company failed.
  ///
  /// In en, this message translates to:
  /// **'Payment company failure'**
  String get reportCompanyFailed;

  /// UC-43 step 3: the PastDue and Suspended subscriptions.
  ///
  /// In en, this message translates to:
  /// **'Past due and suspended subscriptions'**
  String get reportTroubled;

  /// UC-43 step 3: none.
  ///
  /// In en, this message translates to:
  /// **'No subscription is past due or suspended.'**
  String get reportNoTroubled;

  /// UC-43 step 4.
  ///
  /// In en, this message translates to:
  /// **'What is due'**
  String get reportDue;

  /// UC-43 step 4: a currency's figures.
  ///
  /// In en, this message translates to:
  /// **'Open bills {bills} · Renewals {renewals} · Total {total}'**
  String reportDueTotals(String bills, String renewals, String total);

  /// UC-43 AF-03.
  ///
  /// In en, this message translates to:
  /// **'Nothing is due in this period.'**
  String get reportNothingDue;

  /// UC-43 step 4: an open bill.
  ///
  /// In en, this message translates to:
  /// **'Open bill'**
  String get reportOpenBill;

  /// UC-43 step 4: a renewal.
  ///
  /// In en, this message translates to:
  /// **'Renewal of {product}'**
  String reportRenewal(String product);

  /// UC-44: the seller area's change history page.
  ///
  /// In en, this message translates to:
  /// **'Change history'**
  String get historyTitle;

  /// UC-44 step 3: no kind filter.
  ///
  /// In en, this message translates to:
  /// **'All records'**
  String get historyAllKinds;

  /// UC-44 step 3: no member filter.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get historyEveryone;

  /// UC-44 step 3: no period filter, or clearing it.
  ///
  /// In en, this message translates to:
  /// **'Any time'**
  String get historyAnyTime;

  /// UC-44 step 4: nothing matches.
  ///
  /// In en, this message translates to:
  /// **'No change matches.'**
  String get historyEmpty;

  /// UC-44 step 4: more entries match.
  ///
  /// In en, this message translates to:
  /// **'Only the 200 newest changes are shown; narrow the filters to see older ones.'**
  String get historyMore;

  /// An entry's values before the change.
  ///
  /// In en, this message translates to:
  /// **'Before'**
  String get historyBefore;

  /// An entry's values after the change.
  ///
  /// In en, this message translates to:
  /// **'After'**
  String get historyAfter;

  /// Who made a change, when they are no longer a member or are the platform admin.
  ///
  /// In en, this message translates to:
  /// **'Platform admin or former member'**
  String get historyActorUnknown;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Payment account'**
  String get historyKindPaymentAccount;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Member'**
  String get historyKindMember;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Product'**
  String get historyKindProduct;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get historyKindPrice;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Coupon'**
  String get historyKindCoupon;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get historyKindSubscription;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get historyKindRefund;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Manual Pix payment'**
  String get historyKindManualPixPayment;

  /// A kind of record: an integration.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get historyKindIntegration;

  /// A kind of record.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get historyKindSettings;

  /// A kind of record: the platform admin's suspensions and reactivations.
  ///
  /// In en, this message translates to:
  /// **'Seller suspension'**
  String get historyKindSellerState;

  /// The seller area's page of chargebacks the payment companies report (UC-35).
  ///
  /// In en, this message translates to:
  /// **'Disputes'**
  String get disputesTitle;

  /// What the disputes page is for.
  ///
  /// In en, this message translates to:
  /// **'When a customer disputes a payment with their bank, answer it at the payment company before its deadline. A lost dispute suspends the subscription the payment paid for.'**
  String get disputesIntro;

  /// The disputes page with none.
  ///
  /// In en, this message translates to:
  /// **'No payment was disputed.'**
  String get disputesEmpty;

  /// The list was cut.
  ///
  /// In en, this message translates to:
  /// **'Only the first 200 disputes are shown.'**
  String get disputesMore;

  /// A dispute still open.
  ///
  /// In en, this message translates to:
  /// **'Awaiting answer'**
  String get disputeStateOpen;

  /// A dispute the seller won: they keep the money.
  ///
  /// In en, this message translates to:
  /// **'Won'**
  String get disputeStateWon;

  /// A dispute the seller lost: the money went back to the customer.
  ///
  /// In en, this message translates to:
  /// **'Lost'**
  String get disputeStateLost;

  /// A dispute's line: who disputed and how much.
  ///
  /// In en, this message translates to:
  /// **'{customer} · {amount}'**
  String disputeSummary(String customer, String amount);

  /// When the company reported it.
  ///
  /// In en, this message translates to:
  /// **'Opened on {date}'**
  String disputeOpenedOn(String date);

  /// The company's deadline.
  ///
  /// In en, this message translates to:
  /// **'Answer by {date}'**
  String disputeAnswerBy(String date);

  /// Opens the dispute's page at the payment company.
  ///
  /// In en, this message translates to:
  /// **'Answer at the company'**
  String get disputeAnswer;

  /// A dispute Moneta has no link for.
  ///
  /// In en, this message translates to:
  /// **'Answer it in your payment company\'s dashboard.'**
  String get disputeNoLink;

  /// A dispute whose customer's details were deleted.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get disputeCustomerUnknown;

  /// Asks for a payment's refund within 7 days (UC-33).
  ///
  /// In en, this message translates to:
  /// **'Ask for a refund'**
  String get customerPaymentRefund;

  /// A payment past 7 days, or paid outside a payment company.
  ///
  /// In en, this message translates to:
  /// **'To get this payment back, ask the seller.'**
  String get customerPaymentAskSeller;

  /// Confirms a refund within 7 days.
  ///
  /// In en, this message translates to:
  /// **'Refund this payment?'**
  String get customerRefundTitle;

  /// What a refund within 7 days does.
  ///
  /// In en, this message translates to:
  /// **'The whole payment goes back to how you paid. If it paid for a subscription, your subscription ends now.'**
  String get customerRefundBody;

  /// Confirms the refund.
  ///
  /// In en, this message translates to:
  /// **'Refund'**
  String get customerRefundConfirm;

  /// Leaves the payment as it is.
  ///
  /// In en, this message translates to:
  /// **'Keep it'**
  String get customerRefundKeep;

  /// The payment company returned the money.
  ///
  /// In en, this message translates to:
  /// **'Your payment was refunded.'**
  String get customerRefundDone;

  /// The payment company confirms the refund later.
  ///
  /// In en, this message translates to:
  /// **'Your refund was asked for; the payment company is confirming it.'**
  String get customerRefundProcessing;

  /// 7 days have passed, or it was paid outside a payment company.
  ///
  /// In en, this message translates to:
  /// **'This payment is no longer refunded here. Ask the seller.'**
  String get customerRefundAskSeller;

  /// The payment is disputed.
  ///
  /// In en, this message translates to:
  /// **'This payment is disputed with your bank, so it can\'t be refunded here.'**
  String get customerRefundDisputed;

  /// The payment was refunded before.
  ///
  /// In en, this message translates to:
  /// **'This payment was already refunded.'**
  String get customerRefundAlready;

  /// A renewal is being confirmed.
  ///
  /// In en, this message translates to:
  /// **'A payment of this subscription is being confirmed. Try again in a few minutes.'**
  String get customerRefundSettling;

  /// The company refused the refund.
  ///
  /// In en, this message translates to:
  /// **'The payment company refused this refund. Ask the seller.'**
  String get customerRefundDeclined;

  /// The API could not be reached.
  ///
  /// In en, this message translates to:
  /// **'The refund could not be asked for right now. Try again later.'**
  String get customerRefundUnavailable;

  /// The public home page's first link, for keyboard and screen-reader users.
  ///
  /// In en, this message translates to:
  /// **'Skip to the content'**
  String get publicHomeSkipLink;

  /// The public home page's header link to Moneta's documentation site.
  ///
  /// In en, this message translates to:
  /// **'Documentation'**
  String get publicHomeDocumentation;

  /// The public home page's secondary button, beside Sign in.
  ///
  /// In en, this message translates to:
  /// **'Read the documentation'**
  String get publicHomeReadDocs;

  /// The accessible name of the public home page's language switch.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get publicHomeLanguage;

  /// The heading over the public home page's three audiences.
  ///
  /// In en, this message translates to:
  /// **'One system for everyone in the sale'**
  String get publicHomeAudienceTitle;

  /// The sellers' card title.
  ///
  /// In en, this message translates to:
  /// **'For sellers'**
  String get publicHomeSellersTitle;

  /// The sellers' card text.
  ///
  /// In en, this message translates to:
  /// **'Connect your own Stripe account, build your catalogue of plans and products, and follow your customers, payments, refunds and disputes.'**
  String get publicHomeSellersBody;

  /// The customers' card title.
  ///
  /// In en, this message translates to:
  /// **'For customers'**
  String get publicHomeCustomersTitle;

  /// The customers' card text.
  ///
  /// In en, this message translates to:
  /// **'Pay on the seller\'s checkout, then manage your subscriptions, cards and billing details in your own area, and ask for a refund within 7 days of a payment.'**
  String get publicHomeCustomersBody;

  /// The developers' card title.
  ///
  /// In en, this message translates to:
  /// **'For developers'**
  String get publicHomeDevelopersTitle;

  /// The developers' card text.
  ///
  /// In en, this message translates to:
  /// **'Open checkouts and customer sessions from your app through the App API, receive signed webhooks, or use the ArturRios.Billing.Moneta package.'**
  String get publicHomeDevelopersBody;

  /// The heading of the public home page's three steps.
  ///
  /// In en, this message translates to:
  /// **'How it works'**
  String get publicHomeHowTitle;

  /// Step 1's title.
  ///
  /// In en, this message translates to:
  /// **'You are invited'**
  String get publicHomeStep1Title;

  /// Step 1's text.
  ///
  /// In en, this message translates to:
  /// **'Moneta\'s team invites you to create your seller, and you invite your own team as Owners, Admins or Viewers.'**
  String get publicHomeStep1Body;

  /// Step 2's title.
  ///
  /// In en, this message translates to:
  /// **'Connect your account'**
  String get publicHomeStep2Title;

  /// Step 2's text.
  ///
  /// In en, this message translates to:
  /// **'Connect your own Stripe account and build your catalogue. The money goes straight to your account.'**
  String get publicHomeStep2Body;

  /// Step 3's title.
  ///
  /// In en, this message translates to:
  /// **'Plug in your app'**
  String get publicHomeStep3Title;

  /// Step 3's text.
  ///
  /// In en, this message translates to:
  /// **'Your app opens checkouts through the App API, and Moneta runs the subscriptions: renewals, retries, receipts and the customer area.'**
  String get publicHomeStep3Body;

  /// The access note's title.
  ///
  /// In en, this message translates to:
  /// **'By invitation, free in the first version'**
  String get publicHomeAccessTitle;

  /// The access note's text.
  ///
  /// In en, this message translates to:
  /// **'Sellers join by invitation, and Moneta charges nothing in its first version: you pay only what your payment company charges. Cards through Stripe today; Pix and invoices come next.'**
  String get publicHomeAccessBody;

  /// The public home page's footer line.
  ///
  /// In en, this message translates to:
  /// **'© Artur Rios'**
  String get publicHomeFooter;

  /// The invitation page's account form, signed out (FR-AU-14).
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get createAccountTitle;

  /// The account form's name field.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// The password, typed again.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPasswordLabel;

  /// Submits the account form.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// Switches from the account form to sign-in.
  ///
  /// In en, this message translates to:
  /// **'I already have an account'**
  String get alreadyHaveAccount;

  /// The confirmation differs from the password.
  ///
  /// In en, this message translates to:
  /// **'The passwords do not match.'**
  String get passwordsDoNotMatch;

  /// UC-02 AF-09: shown on sign-in.
  ///
  /// In en, this message translates to:
  /// **'This address already has an account. Sign in instead.'**
  String get accountExistsSignIn;

  /// UC-02 AF-11.
  ///
  /// In en, this message translates to:
  /// **'This invitation can no longer create an account. Ask for a new one.'**
  String get invitationCannotCreateAccount;

  /// Heimdall takes no account for the address.
  ///
  /// In en, this message translates to:
  /// **'This invitation\'s address cannot have an account. Ask for a new invitation.'**
  String get invitationAddressNotAccepted;

  /// Sign-in's link to password recovery (UC-45).
  ///
  /// In en, this message translates to:
  /// **'Forgot your password?'**
  String get forgotPassword;

  /// The recovery page's title.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get forgotPasswordTitle;

  /// Under the recovery page's title.
  ///
  /// In en, this message translates to:
  /// **'Enter your address and we\'ll email you a link to set a new password.'**
  String get forgotPasswordIntro;

  /// Submits the recovery page.
  ///
  /// In en, this message translates to:
  /// **'Send the link'**
  String get sendResetLink;

  /// FR-AU-15: the same for every address.
  ///
  /// In en, this message translates to:
  /// **'If the address has an account, a link to reset its password is on its way.'**
  String get resetLinkSent;

  /// The reset page's title (UC-45 step 4).
  ///
  /// In en, this message translates to:
  /// **'Set a new password'**
  String get resetPasswordTitle;

  /// The reset page's password field.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPasswordLabel;

  /// Submits the reset page.
  ///
  /// In en, this message translates to:
  /// **'Set the password'**
  String get setPassword;

  /// Shown on sign-in after a reset.
  ///
  /// In en, this message translates to:
  /// **'Your password is set. Sign in with it.'**
  String get passwordSet;

  /// The identity service's refusal of an empty name, translated (FR-AU-14).
  ///
  /// In en, this message translates to:
  /// **'Name is required.'**
  String get accountNameRequired;

  /// The identity service's refusal of a long name, translated (FR-AU-14).
  ///
  /// In en, this message translates to:
  /// **'Name must be at most 200 characters.'**
  String get accountNameTooLong;

  /// The identity service's refusal of an empty password, translated.
  ///
  /// In en, this message translates to:
  /// **'Password is required.'**
  String get accountPasswordRequired;

  /// The identity service's refusal of a short password, translated.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters.'**
  String get accountPasswordTooShort;

  /// UC-02 AF-15: shown on sign-in when creating the account needs a second factor.
  ///
  /// In en, this message translates to:
  /// **'Your account was created. Finish signing in to continue.'**
  String get accountCreatedFinishSignIn;

  /// The reset page opened without a token.
  ///
  /// In en, this message translates to:
  /// **'This link is incomplete. Ask for a new one.'**
  String get resetLinkIncomplete;

  /// UC-45 AF-02.
  ///
  /// In en, this message translates to:
  /// **'This link is invalid, has expired or was already used. Ask for a new one.'**
  String get resetLinkUnusable;

  /// From the reset page to recovery.
  ///
  /// In en, this message translates to:
  /// **'Ask for a new link'**
  String get askNewResetLink;

  /// 429 on the recovery pages.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Try again later.'**
  String get tooManyAttempts;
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
      <String>['en', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'pt':
      {
        switch (locale.countryCode) {
          case 'BR':
            return AppLocalizationsPtBr();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
