// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Moneta';

  @override
  String get tagline => 'Payments for small sellers';

  @override
  String get homeIntro =>
      'Card payments, subscriptions and receipts, through your own Stripe account.';

  @override
  String get notFoundTitle => 'Page not found';

  @override
  String get notFoundBody => 'This address does not lead to any page.';

  @override
  String get goHome => 'Go to the home page';

  @override
  String get signIn => 'Sign in';

  @override
  String get signOut => 'Sign out';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Password';

  @override
  String get signInIntro => 'Sign in with your email and password.';

  @override
  String get twoFactorTitle => 'Two-step verification';

  @override
  String get twoFactorIntro =>
      'Enter the code from your authenticator app, or the one emailed to you.';

  @override
  String get codeLabel => 'Code';

  @override
  String get recoveryCodeLabel => 'Recovery code';

  @override
  String get useRecoveryCode => 'Use a recovery code';

  @override
  String get useCode => 'Use a code';

  @override
  String get verify => 'Verify';

  @override
  String get resendCode => 'Send the code again';

  @override
  String get codeResent => 'If the code was emailed, a new one is on its way.';

  @override
  String get startOver => 'Start over';

  @override
  String get signInInvalidCredentials => 'The email or password is incorrect.';

  @override
  String get signInCodeRejected =>
      'The code is incorrect or was already used, or the verification expired.';

  @override
  String get signInNoAccess => 'This account has no access to Moneta.';

  @override
  String get signInRestricted =>
      'Your account\'s data processing is restricted, so Moneta cannot be used.';

  @override
  String get signInTooMany => 'Too many attempts. Try again in a few minutes.';

  @override
  String get signInInvalidRequest => 'Fill in every field.';

  @override
  String get signInUnavailable =>
      'Sign-in is unavailable right now. Try again later.';

  @override
  String get fieldRequired => 'Required';

  @override
  String get platformTitle => 'Platform';

  @override
  String get sellerInvitationsTitle => 'Seller invitations';

  @override
  String get sellerInvitationsIntro =>
      'Invite a person to create a seller and become its first Owner. The link works for 7 days.';

  @override
  String get inviteEmailLabel => 'Invitee\'s email';

  @override
  String get sendInvitation => 'Send invitation';

  @override
  String invitationSent(String email) {
    return 'Invitation sent to $email.';
  }

  @override
  String get invitationEmailInvalid => 'Enter a valid email address.';

  @override
  String get invitationAlreadyOpenTitle => 'Invitation already open';

  @override
  String invitationAlreadyOpenBody(String email) {
    return '$email already has an open invitation. Revoke it and send a new one?';
  }

  @override
  String get revokeAndResend => 'Revoke and send again';

  @override
  String get cancel => 'Cancel';

  @override
  String get heimdallUnavailable =>
      'Heimdall is unavailable, so nothing was sent. Try again later.';

  @override
  String get heimdallRefused =>
      'Heimdall refused the invitation. In Heimdall, allow Moneta\'s application to send registration invitations, and keep Moneta\'s scope invite-only.';

  @override
  String get requestUnavailable =>
      'Moneta is unavailable right now. Try again later.';

  @override
  String get revoke => 'Revoke';

  @override
  String get revokeTitle => 'Revoke this invitation?';

  @override
  String revokeBody(String email) {
    return 'The link sent to $email stops working at once.';
  }

  @override
  String get invitationRevoked => 'Invitation revoked.';

  @override
  String get invitationAlreadyUsed => 'This invitation was already used.';

  @override
  String get invitationAlreadyRevoked => 'This invitation was already revoked.';

  @override
  String get invitationAlreadyExpired => 'This invitation has already expired.';

  @override
  String get invitationNotFound => 'This invitation no longer exists.';

  @override
  String get noInvitations => 'No seller invitations yet.';

  @override
  String get stateOpen => 'Open';

  @override
  String get stateAccepted => 'Used';

  @override
  String get stateRevoked => 'Revoked';

  @override
  String get stateExpired => 'Expired';

  @override
  String expiresOn(String date) {
    return 'Expires $date';
  }

  @override
  String get emailNotYetSent => 'Email not sent yet';

  @override
  String get emailGivenUp => 'Email could not be sent';

  @override
  String get alreadyRegistered => 'Already has an account';

  @override
  String get listUnavailable => 'The invitations could not be loaded.';

  @override
  String get retry => 'Try again';

  @override
  String get invitationTitle => 'You\'re invited to create a seller on Moneta.';

  @override
  String invitationSentTo(String email, String date) {
    return 'It was sent to $email and works until $date.';
  }

  @override
  String get invitationSignInFirst =>
      'Create your account to accept it, or sign in if you already have one.';

  @override
  String get sellerNameLabel => 'Seller name';

  @override
  String get sellerCountryLabel => 'Country';

  @override
  String get acceptInvitation => 'Create the seller';

  @override
  String get invitationDoesNotExist => 'This invitation does not exist.';

  @override
  String get invitationUsedAskNew =>
      'This invitation was already used. Ask whoever invited you for a new one.';

  @override
  String get invitationRevokedAskNew =>
      'This invitation was revoked. Ask whoever invited you for a new one.';

  @override
  String get invitationExpiredAskNew =>
      'This invitation has expired. Ask whoever invited you for a new one.';

  @override
  String invitationOtherAddress(String email) {
    return 'This invitation was sent to $email. Sign in with that address.';
  }

  @override
  String get fieldTooLong => 'At most 100 characters';

  @override
  String get countryUnknown => 'Choose a country from the list';

  @override
  String get sellerFirstSteps => 'To start billing:';

  @override
  String get suggestPaymentAccount => 'Connect a payment account';

  @override
  String get suggestPaymentAccountBody =>
      'Link your Stripe account, so your customers\' payments reach you.';

  @override
  String get suggestIntegration => 'Create an integration';

  @override
  String get suggestIntegrationBody =>
      'Give your app an API key and a webhook address, so it can open checkouts.';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleViewer => 'Viewer';

  @override
  String get sellerSuspended => 'Suspended';

  @override
  String get notAMember => 'You are not a member of this seller.';

  @override
  String get yourSellers => 'Your sellers';

  @override
  String get noSellersYet =>
      'You\'re not a member of any seller yet. Open your invitation\'s link to create or join one.';

  @override
  String get chooseSeller => 'Seller';

  @override
  String get sellersUnavailable => 'Your sellers could not be loaded.';

  @override
  String get platformSellersTitle => 'Sellers';

  @override
  String get platformSellersIntro =>
      'Every seller, its state and its team\'s size. Suspending a seller stops its apps, checkouts and renewals; its members may still sign in and read.';

  @override
  String get noSellers => 'No sellers yet.';

  @override
  String get stateActive => 'Active';

  @override
  String memberCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count members',
      one: '1 member',
    );
    return '$_temp0';
  }

  @override
  String createdOn(String date) {
    return 'created $date';
  }

  @override
  String get suspend => 'Suspend';

  @override
  String get reactivate => 'Reactivate';

  @override
  String suspendTitle(String name) {
    return 'Suspend $name?';
  }

  @override
  String suspendBody(String name) {
    return '$name\'s apps and checkouts will be refused and its subscriptions will wait. Its members may still sign in and read, and change nothing. You can reactivate it later.';
  }

  @override
  String reactivateTitle(String name) {
    return 'Reactivate $name?';
  }

  @override
  String reactivateBody(String name) {
    return '$name can sell again, and the renewals that came due meanwhile will run.';
  }

  @override
  String sellerWasSuspended(String name) {
    return '$name was suspended.';
  }

  @override
  String sellerWasReactivated(String name) {
    return '$name was reactivated.';
  }

  @override
  String get sellerNotFound => 'This seller does not exist.';

  @override
  String get sellerAlreadySuspended => 'This seller is already suspended.';

  @override
  String get sellerAlreadyActive => 'This seller is already active.';

  @override
  String get sellerSuspendedReadOnly =>
      'Moneta\'s operator suspended this seller. You can see everything, but change nothing until it is reactivated.';

  @override
  String get teamTitle => 'Team';

  @override
  String get teamMembers => 'Members';

  @override
  String get teamOpenInvitations => 'Open invitations';

  @override
  String get teamNoInvitations => 'No open invitations.';

  @override
  String get teamRoleLabel => 'Role';

  @override
  String get teamAlreadyMember =>
      'This address is already a member of the seller.';

  @override
  String get teamAlreadyInvited =>
      'This address already has an open invitation.';

  @override
  String get teamRoleForbids => 'Your role does not allow this.';

  @override
  String get teamHeimdallRefused =>
      'Heimdall refused the invitation, so it was not sent. Ask Moneta\'s operator.';

  @override
  String memberInvitationTitle(String seller, String role) {
    return 'You\'re invited to join $seller on Moneta as $role.';
  }

  @override
  String get joinSeller => 'Join the seller';

  @override
  String get invitationAlreadyMember =>
      'You are already a member of this seller.';

  @override
  String get memberActions => 'Member actions';

  @override
  String get changeRole => 'Change role';

  @override
  String changeRoleTitle(String name) {
    return 'Change $name\'s role';
  }

  @override
  String get save => 'Save';

  @override
  String get roleChanged => 'Role changed.';

  @override
  String get removeMember => 'Remove';

  @override
  String get removeMemberTitle => 'Remove member?';

  @override
  String removeMemberBody(String name) {
    return '$name loses access to this seller at once.';
  }

  @override
  String get memberRemoved => 'Member removed.';

  @override
  String get leaveSeller => 'Leave this seller';

  @override
  String leaveTitle(String seller) {
    return 'Leave $seller?';
  }

  @override
  String get leaveBody =>
      'You lose access to it at once. To come back, an Owner must invite you again.';

  @override
  String get leave => 'Leave';

  @override
  String teamLeft(String seller) {
    return 'You left $seller.';
  }

  @override
  String get teamLastOwner =>
      'The seller must keep an Owner: make another member an Owner first.';

  @override
  String get noLongerMember => 'You are no longer a member of this seller.';

  @override
  String get memberNotFound => 'This member is no longer in the seller.';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsReadOnly =>
      'Only Owners and Admins can change the settings.';

  @override
  String get settingsTaxNumberLabel => 'Tax number (CNPJ or CPF in Brazil)';

  @override
  String get settingsSuspensionLabel => 'Suspension period (days)';

  @override
  String get settingsSuspensionHelp =>
      'How long an unpaid subscription stays suspended before it is canceled: 1 to 90 days. A new period applies to subscriptions suspended from now on.';

  @override
  String get settingsRetentionLabel => 'Retention period (years)';

  @override
  String get settingsRetentionHelp =>
      'How long bills, payments, refunds and receipts are kept before they are deleted: at least 5 years.';

  @override
  String get settingsCouponCodes =>
      'Customers may type coupon codes on the checkout';

  @override
  String get settingsSaved => 'Settings saved.';

  @override
  String get settingsTaxNumberInvalid => 'Enter a valid CNPJ or CPF';

  @override
  String get settingsTaxNumberTooLong => 'At most 32 characters';

  @override
  String get settingsSuspensionRange => 'Between 1 and 90 days';

  @override
  String get settingsRetentionRange => 'Between 5 and 100 years';

  @override
  String get settingsTaxNumberNeeded =>
      'Turn invoices off before clearing the tax number.';

  @override
  String get paymentAccountsTitle => 'Payment accounts';

  @override
  String get paymentAccountsNone => 'No payment account is connected yet.';

  @override
  String get paymentAccountsReadOnly =>
      'Only Owners can connect and change payment accounts.';

  @override
  String get paymentAccountsConnectOne => 'Connect an account';

  @override
  String get paymentAccountsNotificationAddress =>
      'Notification address: register it at the company';

  @override
  String get paymentAccountsAddressCopied => 'Address copied';

  @override
  String get copy => 'Copy';

  @override
  String get methodCard => 'Card';

  @override
  String get methodPix => 'Pix';

  @override
  String get connect => 'Connect';

  @override
  String connectTitle(String company) {
    return 'Connect $company';
  }

  @override
  String get connectSecretsNote =>
      'Secrets are stored encrypted, and only their last four characters are ever shown.';

  @override
  String get connectCompanyTaken =>
      'This seller already has an account at this company. Replace its credentials instead.';

  @override
  String get connectRejected => 'The company rejected these credentials.';

  @override
  String get connectLiveOutsideProduction =>
      'These are live credentials. Outside production, connect the company\'s sandbox or test account.';

  @override
  String get connectSandboxInProduction =>
      'These are sandbox or test credentials. In production, connect the company\'s live account.';

  @override
  String get connectNothingToServe =>
      'Moneta cannot take payments through this account: it takes no cards in BRL or USD.';

  @override
  String get connectCompanyUnavailable =>
      'The company could not be reached. Try again later.';

  @override
  String get paymentOrdersTitle => 'Payment orders';

  @override
  String get paymentOrdersIntro =>
      'For each method and currency, checkouts use the first account, and move to the next when a company fails.';

  @override
  String get paymentOrderEmpty => 'No account serves this order yet.';

  @override
  String get paymentOrderSingle => 'Only one account serves this order.';

  @override
  String get paymentOrdersSaved => 'Payment orders saved.';

  @override
  String get paymentOrdersStale =>
      'The payment accounts changed meanwhile. Here they are again.';

  @override
  String get manualPixTitle => 'Manual Pix';

  @override
  String get manualPixIntro =>
      'Manual Pix is the last resort of a checkout in BRL when no payment account can take Pix: the customer pays to your own Pix key, outside any payment company. Moneta cannot see the money arrive, so each payment waits until you confirm it by hand.';

  @override
  String get manualPixReadOnly => 'Only Owners can turn manual Pix on and off.';

  @override
  String get manualPixOn => 'On';

  @override
  String get manualPixOff => 'Off';

  @override
  String get manualPixKeyLabel => 'Pix key';

  @override
  String get manualPixKeyHelp =>
      'A CPF, a CNPJ, an email, a phone with its country code (+5511987654321) or a random key.';

  @override
  String get manualPixKeyInvalid =>
      'Enter a valid CPF, CNPJ, email, phone (+55…) or random key.';

  @override
  String get manualPixReceiverNameLabel => 'Receiver\'s name';

  @override
  String get manualPixReceiverHelp =>
      'The name and the city go in the payment\'s QR code, which carries at most 25 characters of the name and 15 of the city.';

  @override
  String get manualPixReceiverCityLabel => 'Receiver\'s city';

  @override
  String manualPixTooLong(int max) {
    return 'At most $max characters';
  }

  @override
  String get manualPixTurnOn => 'Turn on';

  @override
  String get manualPixTurnOff => 'Turn off';

  @override
  String get manualPixTurnedOn => 'Manual Pix turned on.';

  @override
  String get manualPixTurnedOff => 'Manual Pix turned off.';

  @override
  String get manualPixSaved => 'Manual Pix saved.';

  @override
  String get manualPixPaymentsTitle => 'Manual Pix payments';

  @override
  String get manualPixPaymentsIntro =>
      'Customers who choose Pix on a checkout pay to your own Pix key. Look for each payment in your bank account by its amount and reference, then confirm it. Reject it if the money did not arrive.';

  @override
  String get manualPixPaymentsReadOnly =>
      'Only Owners and Admins can confirm or reject payments.';

  @override
  String get manualPixPaymentsEmpty => 'No manual Pix payment is waiting.';

  @override
  String get manualPixPaymentsMore =>
      'Only the 200 payments waiting longest are shown.';

  @override
  String manualPixPaymentSummary(String customer, String amount) {
    return '$customer · $amount';
  }

  @override
  String get manualPixPaymentCustomerUnknown => 'Customer';

  @override
  String manualPixPaymentReference(String reference) {
    return 'Reference $reference';
  }

  @override
  String manualPixPaymentProduct(String product) {
    return 'For $product';
  }

  @override
  String manualPixPaymentWaitingSince(String date) {
    return 'Waiting since $date';
  }

  @override
  String get manualPixPaymentCheckoutEnded =>
      'Its checkout has ended. Confirming this payment records it and starts nothing: you will have to return the money to the customer yourself.';

  @override
  String get manualPixPaymentConfirm => 'Confirm';

  @override
  String get manualPixPaymentReject => 'Reject';

  @override
  String get manualPixPaymentConfirmTitle => 'Confirm this payment?';

  @override
  String manualPixPaymentConfirmBody(String amount, String reference) {
    return 'Confirm only after you see $amount with the reference $reference in your bank account. This cannot be undone.';
  }

  @override
  String manualPixPaymentConfirmEndedBody(String amount) {
    return 'This payment\'s checkout has ended, so confirming it starts nothing: you will have to return $amount to the customer yourself. This cannot be undone.';
  }

  @override
  String get manualPixPaymentRejectTitle => 'Reject this payment?';

  @override
  String manualPixPaymentRejectBody(String amount, String reference) {
    return 'Reject only if $amount with the reference $reference did not arrive in your bank account. The customer can pay again while the checkout is open. This cannot be undone.';
  }

  @override
  String get manualPixPaymentConfirmed => 'Payment confirmed.';

  @override
  String get manualPixPaymentRejected => 'Payment rejected.';

  @override
  String manualPixPaymentReturn(String amount, String customer) {
    return 'Payment confirmed after its checkout ended, so nothing was started. Return $amount to $customer yourself, through your bank: Moneta does not refund a manual Pix payment.';
  }

  @override
  String get manualPixPaymentAlreadyAnswered =>
      'This payment was already confirmed or rejected, or changed meanwhile. The list was updated.';

  @override
  String get manualPixPaymentForbidden =>
      'You can\'t confirm or reject payments now.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String replaceTitle(String company) {
    return 'Replace $company credentials';
  }

  @override
  String get replaceCredentials => 'Replace credentials';

  @override
  String get remove => 'Remove';

  @override
  String removeAccountTitle(String company) {
    return 'Remove $company?';
  }

  @override
  String get removeAccountBody =>
      'It leaves every payment order. The payments already made through it are kept.';

  @override
  String removeAccountOnlyOne(String method, String currency) {
    return 'Checkouts will stop offering $method in $currency.';
  }

  @override
  String get paymentAccountRemoved => 'Payment account removed.';

  @override
  String get paymentAccountGone =>
      'This payment account does not exist in this seller.';

  @override
  String get catalogueTitle => 'Catalogue';

  @override
  String get catalogueReadOnly =>
      'Only Owners and Admins can change the catalogue.';

  @override
  String get productsNone => 'No products yet.';

  @override
  String get newProduct => 'New product';

  @override
  String get editProduct => 'Edit product';

  @override
  String get productName => 'Name';

  @override
  String get productDescription => 'Description';

  @override
  String get productKindPlan => 'Plan';

  @override
  String get productKindOneOff => 'One-off';

  @override
  String get productKindFixed => 'A product\'s kind cannot change later.';

  @override
  String get archived => 'Archived';

  @override
  String get archive => 'Archive';

  @override
  String get edit => 'Edit';

  @override
  String archiveProductTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get archiveProductBody =>
      'It is left out of new checkouts. Subscriptions on it continue.';

  @override
  String get productArchived => 'Product archived.';

  @override
  String get addPrice => 'Add price';

  @override
  String get newPrice => 'New price';

  @override
  String get editPrice => 'Edit price';

  @override
  String get priceAmountBrl => 'Amount in BRL';

  @override
  String get priceAmountUsd => 'Amount in USD';

  @override
  String get priceAmountInvalid => 'Enter an amount like 49.90.';

  @override
  String get priceAmountRequired => 'Enter an amount in BRL, in USD or both.';

  @override
  String get priceIntervalMonthly => 'Monthly';

  @override
  String get priceIntervalYearly => 'Yearly';

  @override
  String get priceTrialDays => 'Trial days (optional)';

  @override
  String get priceTrialInvalid => 'A trial must be 1 to 365 days.';

  @override
  String get pricePerSeat => 'Charged per seat';

  @override
  String get pricePerSeatShort => 'per seat';

  @override
  String get priceUsed =>
      'A checkout has used this price, so its terms cannot change.';

  @override
  String get priceReplace => 'Create a new price and archive this one';

  @override
  String get archivePriceTitle => 'Archive this price?';

  @override
  String get priceArchived => 'Price archived.';

  @override
  String priceTrial(int days) {
    return '$days-day trial';
  }

  @override
  String get couponsTitle => 'Coupons';

  @override
  String get couponsNone => 'No coupons yet.';

  @override
  String get newCoupon => 'New coupon';

  @override
  String get couponCode => 'Code';

  @override
  String get couponCodeInvalid =>
      'Use up to 50 letters, digits, hyphens and underscores.';

  @override
  String get couponKindPercent => 'Percentage';

  @override
  String get couponKindAmount => 'Fixed amount';

  @override
  String get couponPercent => 'Percentage off';

  @override
  String get couponPercentInvalid =>
      'Enter a percentage above 0 and at most 100, like 12.5.';

  @override
  String get couponAmount => 'Amount off';

  @override
  String get couponDurationOnce => 'Once';

  @override
  String get couponDurationRepeating => 'Repeating';

  @override
  String get couponDurationForever => 'Forever';

  @override
  String get couponPeriods => 'Number of periods';

  @override
  String get couponPeriodsInvalid => 'Enter at least 1 period.';

  @override
  String get couponMaxUses => 'Limit of uses (optional)';

  @override
  String get couponMaxUsesInvalid => 'Enter at least 1.';

  @override
  String get couponSetExpiry => 'Set an expiry';

  @override
  String get couponProducts => 'Applies to (none selected: every product)';

  @override
  String get couponOnce => 'once';

  @override
  String get couponForever => 'forever';

  @override
  String get couponAllProducts => 'all products';

  @override
  String get archiveCouponBody =>
      'It cannot be applied anew. Subscriptions using it keep it for its duration.';

  @override
  String get couponArchived => 'Coupon archived.';

  @override
  String couponPercentOff(String percent) {
    return '$percent% off';
  }

  @override
  String couponAmountOff(String amount) {
    return '$amount off';
  }

  @override
  String couponForPeriods(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'for $count periods',
      one: 'for 1 period',
    );
    return '$_temp0';
  }

  @override
  String couponUntil(String date) {
    return 'until $date';
  }

  @override
  String couponUses(int uses) {
    String _temp0 = intl.Intl.pluralLogic(
      uses,
      locale: localeName,
      other: '$uses uses',
      one: '1 use',
    );
    return '$_temp0';
  }

  @override
  String couponUsesOf(int uses, int max) {
    return '$uses of $max uses';
  }

  @override
  String archiveCouponTitle(String code) {
    return 'Archive $code?';
  }

  @override
  String get integrationsTitle => 'Integrations';

  @override
  String get integrationsNone => 'No integrations yet.';

  @override
  String get integrationsReadOnly =>
      'Only Owners and Admins can change integrations.';

  @override
  String get newIntegration => 'New integration';

  @override
  String get integrationName => 'App name';

  @override
  String get integrationNameRequired => 'Enter the app\'s name.';

  @override
  String get integrationNameTooLong => 'Use at most 100 characters.';

  @override
  String get integrationKeysNone => 'No active API keys.';

  @override
  String get newApiKey => 'New API key';

  @override
  String get apiKeyCreatedTitle => 'Your new API key';

  @override
  String get apiKeyShownOnce =>
      'Copy this key now: it will not be shown again.';

  @override
  String get apiKeyCopied => 'API key copied.';

  @override
  String get apiKeyDone => 'I copied it';

  @override
  String apiKeyLine(String prefix, String created, String used) {
    return '$prefix… · created $created · $used';
  }

  @override
  String apiKeyLastUsed(String date) {
    return 'Last used $date';
  }

  @override
  String get apiKeyNeverUsed => 'Never used';

  @override
  String get revokeApiKey => 'Revoke';

  @override
  String revokeApiKeyTitle(String prefix) {
    return 'Revoke $prefix…?';
  }

  @override
  String get revokeApiKeyBody =>
      'Apps using this key are refused from their next request on.';

  @override
  String get apiKeyRevoked => 'API key revoked.';

  @override
  String get deleteIntegration => 'Delete';

  @override
  String deleteIntegrationTitle(String name) {
    return 'Delete $name?';
  }

  @override
  String get deleteIntegrationBody =>
      'Its API keys are revoked, and nothing is delivered to it any more.';

  @override
  String get integrationDeleted => 'Integration deleted.';

  @override
  String get webhookNone => 'No webhook endpoint.';

  @override
  String webhookLine(String url) {
    return 'Webhook: $url';
  }

  @override
  String get setEndpoint => 'Set webhook endpoint';

  @override
  String get changeEndpoint => 'Change address';

  @override
  String get endpointUrl => 'Endpoint address';

  @override
  String get endpointUrlInvalid => 'Enter an https address.';

  @override
  String get endpointSecretTitle => 'Your signing secret';

  @override
  String get secretShownOnce =>
      'Copy this secret now: it will not be shown again.';

  @override
  String get secretCopied => 'Signing secret copied.';

  @override
  String get replaceSecret => 'Replace secret';

  @override
  String get replaceSecretTitle => 'Replace the signing secret?';

  @override
  String get replaceSecretBody =>
      'The current secret stops signing at once: update your app with the new one.';

  @override
  String get removeEndpoint => 'Remove endpoint';

  @override
  String get removeEndpointTitle => 'Remove the webhook endpoint?';

  @override
  String get removeEndpointBody => 'Nothing more is delivered to this app.';

  @override
  String get endpointRemoved => 'Webhook endpoint removed.';

  @override
  String get deliveriesTitle => 'Deliveries';

  @override
  String get deliveriesNone => 'No deliveries yet.';

  @override
  String get deliveryWaiting => 'Waiting';

  @override
  String get deliveryRetrying => 'Retrying';

  @override
  String get deliveryDelivered => 'Delivered';

  @override
  String get deliveryGivenUp => 'Given up';

  @override
  String deliveryAttempts(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count attempts',
      one: '1 attempt',
    );
    return '$_temp0';
  }

  @override
  String deliveryStatus(int code) {
    return 'HTTP $code';
  }

  @override
  String get deliveryNoAnswer => 'no answer';

  @override
  String deliveryNext(String date) {
    return 'next $date';
  }

  @override
  String get resendEvent => 'Resend';

  @override
  String get eventQueued => 'Event queued for delivery.';

  @override
  String get languagePortuguese => 'Português';

  @override
  String get languageEnglish => 'English';

  @override
  String get themeModeTooltip => 'Theme';

  @override
  String get themeModeSystem => 'System';

  @override
  String get themeModeLight => 'Light';

  @override
  String get themeModeDark => 'Dark';

  @override
  String get checkoutTitle => 'Checkout';

  @override
  String get checkoutNotFound =>
      'This checkout does not exist. Check the link the app gave you.';

  @override
  String get checkoutUnreachable =>
      'The checkout could not be reached. Check your connection and try again.';

  @override
  String get checkoutTryAgain => 'Try again';

  @override
  String checkoutSoldBy(String seller) {
    return 'Sold by $seller';
  }

  @override
  String checkoutQuantity(int quantity) {
    return 'Quantity: $quantity';
  }

  @override
  String checkoutMonthly(String amount) {
    return '$amount a month';
  }

  @override
  String checkoutYearly(String amount) {
    return '$amount a year';
  }

  @override
  String checkoutTrial(int days) {
    return '$days-day free trial';
  }

  @override
  String get checkoutTrialNote =>
      'Your card is saved now and charged only when the trial ends.';

  @override
  String get checkoutSubtotal => 'Subtotal';

  @override
  String get checkoutDiscount => 'Discount';

  @override
  String get checkoutTotal => 'Total';

  @override
  String get checkoutDetailsTitle => 'Your details';

  @override
  String get checkoutEmail => 'Email';

  @override
  String get checkoutName => 'Full name';

  @override
  String get checkoutCountry => 'Billing country';

  @override
  String get checkoutCountryHint =>
      'Brazil pays in reais (BRL); every other country in dollars (USD).';

  @override
  String get checkoutTaxNumber => 'CPF or CNPJ';

  @override
  String get checkoutContinue => 'Continue';

  @override
  String get checkoutChangeDetails => 'Change details';

  @override
  String get checkoutEmailInvalid => 'Type a valid email.';

  @override
  String get checkoutEmailFixed =>
      'Given by the app you came from; it can\'t be changed here.';

  @override
  String get checkoutEmailFixedRefused =>
      'This email was given by the app you came from and can\'t be changed.';

  @override
  String checkoutCodeSent(String email) {
    return 'This email already has an account with this seller. We sent a 6-digit code to $email: type it to go on.';
  }

  @override
  String get checkoutCode => 'Code';

  @override
  String get checkoutConfirmCode => 'Confirm';

  @override
  String get checkoutNewCode => 'Send a new code';

  @override
  String checkoutCodeWrong(int tries) {
    String _temp0 = intl.Intl.pluralLogic(
      tries,
      locale: localeName,
      other: 'This code is not right. $tries tries left.',
      one: 'This code is not right. 1 try left.',
      zero: 'This code is not right. Send a new code.',
    );
    return '$_temp0';
  }

  @override
  String get checkoutCodeSpent => 'This code no longer works. Send a new code.';

  @override
  String get checkoutCodeRequired =>
      'Confirm your email with the code we sent to it first.';

  @override
  String get checkoutTooManyCodes =>
      'Too many codes were sent to this email. Try again later.';

  @override
  String get checkoutNameInvalid => 'Type your name, up to 200 characters.';

  @override
  String get checkoutCountryInvalid => 'Choose your billing country.';

  @override
  String get checkoutTaxNumberMissing => 'Your CPF or CNPJ is required.';

  @override
  String get checkoutTaxNumberInvalid => 'This CPF or CNPJ is not valid.';

  @override
  String get checkoutCoupon => 'Coupon code';

  @override
  String get checkoutApplyCoupon => 'Apply';

  @override
  String checkoutRemoveCoupon(String code) {
    return 'Remove coupon $code';
  }

  @override
  String get checkoutCouponRejected => 'This coupon can\'t be used here.';

  @override
  String get checkoutPayByCard => 'Pay by card';

  @override
  String checkoutPay(String amount) {
    return 'Pay $amount';
  }

  @override
  String get checkoutStartTrial => 'Save card and start the trial';

  @override
  String get checkoutSaveCard => 'Save card';

  @override
  String get checkoutGetFree => 'Get it for free';

  @override
  String get checkoutLeave => 'Leave without paying';

  @override
  String get checkoutPaid => 'Payment confirmed. Thank you!';

  @override
  String get checkoutBackToApp => 'Continue';

  @override
  String get checkoutProcessing => 'Confirming your payment…';

  @override
  String get checkoutPayByPix => 'Pay with Pix';

  @override
  String checkoutPixTitle(String amount) {
    return 'Pay $amount with Pix';
  }

  @override
  String get checkoutPixInstructions =>
      'Scan the QR code with your bank\'s app, or copy the code and paste it there. Check the amount and the receiver before you pay.';

  @override
  String get checkoutPixQr => 'QR code of the Pix payment';

  @override
  String get checkoutPixCode => 'Pix copy-and-paste code';

  @override
  String get checkoutPixCopy => 'Copy code';

  @override
  String get checkoutPixCopied => 'Code copied.';

  @override
  String checkoutPixWaiting(String seller) {
    return '$seller confirms the payment by hand once it arrives, which can take some time. This page checks on its own: you can keep it open or come back later.';
  }

  @override
  String checkoutPixRejected(String seller) {
    return '$seller did not find your Pix payment, so it was not confirmed. You can pay again. If you did pay, contact $seller with the proof from your bank.';
  }

  @override
  String get checkoutPixNotOffered =>
      'Pix is no longer offered for this checkout.';

  @override
  String get checkoutExpired =>
      'This checkout has expired. Go back to the app to start again.';

  @override
  String get checkoutCanceled => 'This checkout was canceled.';

  @override
  String get checkoutNotPayable => 'This checkout can no longer be paid.';

  @override
  String get checkoutSellerSuspended => 'This seller cannot take payments now.';

  @override
  String get checkoutNoAmountInCurrency =>
      'This product cannot be bought from your country.';

  @override
  String get checkoutCardNotOffered =>
      'Card payment is not offered for this currency.';

  @override
  String get checkoutDeclined => 'Your card was declined. Try another card.';

  @override
  String get checkoutCardCurrencyMismatch =>
      'A card issued in Brazil pays in reais only: choose Brazil as your billing country.';

  @override
  String get checkoutCardAccountFailed =>
      'The payment company could not take your card. Enter it again.';

  @override
  String get checkoutCardUnavailable =>
      'Card payment is unavailable right now. Try again later.';

  @override
  String get checkoutCardFieldsUnavailable =>
      'The card fields could not load. Check your connection, or turn off what blocks them, and try again.';

  @override
  String get customerLinkRefused =>
      'This link was already used or has expired. Go back to the app and open your billing again for a new link.';

  @override
  String get customerAreaNoSession =>
      'Your session in this area has ended. Open it again from the app.';

  @override
  String customerAreaGreeting(String name) {
    return 'Hello, $name';
  }

  @override
  String get customerAreaHello => 'Hello';

  @override
  String customerAreaIntro(String seller) {
    return 'This is your billing area with $seller.';
  }

  @override
  String customerAreaBack(String seller) {
    return 'Back to $seller';
  }

  @override
  String get customerSignInTitle => 'Sign in to your billing area';

  @override
  String get customerSignInIntro =>
      'Type the email you use with this seller. We will email you a link that works once, for 15 minutes.';

  @override
  String get customerSignInSend => 'Email me a link';

  @override
  String get customerSignInSent =>
      'If this email belongs to a customer of this seller, a sign-in link is on its way. It works once, for 15 minutes.';

  @override
  String get customerSignInEmailInvalid => 'Enter a valid email address.';

  @override
  String get customerSignInTooMany =>
      'Too many requests for now. Wait a few minutes and try again.';

  @override
  String get customerLinkNew => 'Email me a new link';

  @override
  String get settingsCustomerSignIn => 'Your customers\' sign-in page';

  @override
  String get settingsCustomerSignInHelp =>
      'Customers who come straight to Moneta ask here for a link to their billing area. Link to it from your site or app.';

  @override
  String get customerAreaSubscriptions => 'Subscriptions';

  @override
  String get customerAreaNoSubscriptions => 'No subscriptions yet.';

  @override
  String get customerAreaBills => 'Bills';

  @override
  String get customerAreaNoBills => 'No bills yet.';

  @override
  String get customerAreaDetails => 'Billing details';

  @override
  String get customerAreaCurrencyNote =>
      'Changing your country does not change the currency of your subscriptions; new purchases follow it.';

  @override
  String get customerDetailsSaved => 'Your billing details were saved.';

  @override
  String get subscriptionTrialing => 'Trial';

  @override
  String get subscriptionActive => 'Active';

  @override
  String get subscriptionPastDue => 'Payment overdue';

  @override
  String get subscriptionSuspended => 'Suspended';

  @override
  String get subscriptionCanceled => 'Canceled';

  @override
  String customerAreaSeats(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats',
      one: '1 seat',
    );
    return '$_temp0';
  }

  @override
  String customerAreaCoupon(String code) {
    return 'coupon $code';
  }

  @override
  String customerAreaNextCharge(String date, String amount) {
    return 'Next charge on $date: $amount';
  }

  @override
  String customerAreaScheduled(String date, String plan) {
    return 'From $date: $plan';
  }

  @override
  String customerAreaCard(String card) {
    return 'Card: $card';
  }

  @override
  String customerAreaBackupCard(String card) {
    return 'Backup card: $card';
  }

  @override
  String customerAreaCardDetails(String brand, String last4, String expiry) {
    return '$brand •••• $last4, expires $expiry';
  }

  @override
  String customerAreaBillDue(String date) {
    return 'Due $date';
  }

  @override
  String get billOpen => 'Open';

  @override
  String get billPaid => 'Paid';

  @override
  String get billVoid => 'Void';

  @override
  String get paymentPending => 'Pending';

  @override
  String get paymentSucceeded => 'Succeeded';

  @override
  String get paymentFailed => 'Failed';

  @override
  String customerAreaRefund(String amount) {
    return 'Refund of $amount';
  }

  @override
  String get refundPending => 'Being confirmed';

  @override
  String get refundSucceeded => 'Refunded';

  @override
  String get refundFailed => 'Failed';

  @override
  String receiptNumber(int number) {
    return 'Receipt no. $number';
  }

  @override
  String receiptPaidOn(String date) {
    return 'Paid on $date';
  }

  @override
  String receiptParty(String name, String taxNumber) {
    return '$name · tax number $taxNumber';
  }

  @override
  String receiptLine(String description, int quantity, String amount) {
    return '$description × $quantity: $amount';
  }

  @override
  String receiptTotal(String amount) {
    return 'Total: $amount';
  }

  @override
  String receiptPaidWith(String card) {
    return 'Paid with $card';
  }

  @override
  String get receiptUnavailable =>
      'The receipt could not be loaded. Try again later.';

  @override
  String get customerChangePlan => 'Change plan';

  @override
  String get customerChangePrice => 'Plan';

  @override
  String customerChangeCurrent(String terms) {
    return '$terms (current)';
  }

  @override
  String get customerChangeSeats => 'Seats';

  @override
  String get customerChangeNote =>
      'A higher price or more seats applies now, and your card is charged for the rest of the period. A lower price or fewer seats applies at the next renewal.';

  @override
  String get customerChangeConfirm => 'Change';

  @override
  String get customerChangeApplied => 'Your plan changed.';

  @override
  String customerChangeCharged(String amount) {
    return 'Your plan changed, and your card was charged $amount.';
  }

  @override
  String get customerChangeScheduled =>
      'The change applies at your next renewal.';

  @override
  String get customerChangeKept =>
      'Your plan stays as it is, and no change is scheduled.';

  @override
  String get customerChangeWaiting =>
      'Your card\'s payment is being confirmed; your plan changes once it is.';

  @override
  String get customerChangeDeclined =>
      'Your card was declined, so nothing changed. Try again, or use another card.';

  @override
  String get customerChangeNoCard =>
      'There is no card to charge for this change, so nothing changed.';

  @override
  String get customerChangeQuantity => 'Enter 1 seat or more.';

  @override
  String get customerChangePriceUnavailable =>
      'This plan can no longer be chosen.';

  @override
  String get customerChangeClosed => 'This subscription cannot be changed now.';

  @override
  String get customerChangeStillWaiting =>
      'An earlier change is still waiting for its payment. Try again shortly.';

  @override
  String customerAreaEndsOn(String date) {
    return 'Ends on $date';
  }

  @override
  String get customerCancelSubscription => 'Cancel subscription';

  @override
  String get customerUndoCancellation => 'Undo cancellation';

  @override
  String get customerCancelTitle => 'Cancel subscription?';

  @override
  String customerCancelNote(String date) {
    return 'Cancel at the end of the period to keep using it until $date, or now to end it today.';
  }

  @override
  String get customerCancelSuspendedNote =>
      'This subscription is suspended, so canceling ends it now.';

  @override
  String get customerCancelKeep => 'Keep subscription';

  @override
  String get customerCancelAtPeriodEnd => 'At the end of the period';

  @override
  String get customerCancelNow => 'Cancel now';

  @override
  String customerCanceledAtPeriodEnd(String date) {
    return 'Your subscription stays active until $date, then ends.';
  }

  @override
  String get customerCanceledNow => 'Your subscription is canceled.';

  @override
  String get customerCancellationUndone =>
      'The cancellation is undone: your subscription renews.';

  @override
  String get customerCancelAlreadyCanceled =>
      'This subscription is already canceled.';

  @override
  String get customerCancelNothingToUndo =>
      'There is no cancellation to undo, or the period has ended.';

  @override
  String get customerCancelSettling =>
      'A payment is being confirmed. Try again in a few minutes; nothing changed.';

  @override
  String get customerCancelUnavailable =>
      'The subscription could not be changed right now. Try again later.';

  @override
  String get billPageTitle => 'Your bill';

  @override
  String get billPageNotFound => 'This pay link does not match any bill.';

  @override
  String get billPagePaid => 'This bill is paid. Thank you!';

  @override
  String get billPageNoLongerPayable =>
      'This bill can no longer be paid: its subscription was canceled. Buy again from the seller\'s app.';

  @override
  String get billPageNotOverdue =>
      'This bill is not overdue: it is charged to your card on its own.';

  @override
  String get billPageSettling =>
      'A payment of this bill is being confirmed. Try again in a few minutes.';

  @override
  String get billPageCardCurrencyMismatch =>
      'A card issued in Brazil pays in reais only. Use a card issued elsewhere.';

  @override
  String billPagePeriod(String start, String end) {
    return 'For $start to $end';
  }

  @override
  String get customerBillPay => 'Pay';

  @override
  String customerBillPayTitle(String amount) {
    return 'Pay $amount';
  }

  @override
  String get customerBillPayNewCard => 'Use a new card';

  @override
  String get customerBillPaid =>
      'The bill is paid, and your subscription is active again.';

  @override
  String get customerBillPayWaiting =>
      'Your payment is being confirmed. The bill shows as paid once it is.';

  @override
  String get customerBillPayDeclined =>
      'Your card was declined. Try another card.';

  @override
  String get customerBillPayNeedsDetails =>
      'Your bank asks you to confirm this card. Pay with a new card and type its details.';

  @override
  String get customerBillPaySettling =>
      'A payment of this bill is being confirmed. Try again in a few minutes.';

  @override
  String get customerBillPayRefused =>
      'This bill cannot be paid now. It may already be paid.';

  @override
  String get customerBillPayUnavailable =>
      'The bill could not be paid right now. Try again later.';

  @override
  String get customerAddCard => 'Add a card';

  @override
  String get customerChooseMethods => 'Payment methods';

  @override
  String get addCardTitle => 'Add a card';

  @override
  String get addCardIntro =>
      'Type your card. It is saved with the payment company, which charges it only when a bill is due.';

  @override
  String get addCardSave => 'Save card';

  @override
  String addCardSaved(String card) {
    return '$card is saved. Choose it as this subscription\'s default or backup under Payment methods.';
  }

  @override
  String get addCardProcessing =>
      'Your card is being confirmed. It shows in Payment methods once it is.';

  @override
  String get addCardBack => 'Back to your billing area';

  @override
  String get addCardNotFound => 'This subscription is not one of yours.';

  @override
  String get addCardCanceled =>
      'This subscription is canceled, so its payment methods no longer change.';

  @override
  String get addCardCurrencyMismatch =>
      'A card issued in Brazil pays in reais only, so it cannot pay this subscription. Use a card issued elsewhere.';

  @override
  String get addCardAlreadySaved => 'This card is already saved.';

  @override
  String chooseMethodsTitle(String product) {
    return 'Payment methods for $product';
  }

  @override
  String get chooseMethodsDefault => 'Charged first';

  @override
  String get chooseMethodsBackup => 'Charged if the first fails';

  @override
  String get chooseMethodsNoBackup => 'No backup';

  @override
  String get chooseMethodsSaved => 'The payment methods are saved.';

  @override
  String get chooseMethodsSameCard => 'The backup must be a different card.';

  @override
  String get chooseMethodsBrazilianCard =>
      'A card issued in Brazil pays in reais only: choose another card for this subscription.';

  @override
  String get chooseMethodsCurrencyNotTaken =>
      'This card cannot pay in this subscription\'s currency: choose another.';

  @override
  String get chooseMethodsUnusable =>
      'This card can no longer be charged: choose another.';

  @override
  String get chooseMethodsUnavailable =>
      'The payment methods could not be saved right now. Try again later.';

  @override
  String get customerMethodsTitle => 'Saved cards';

  @override
  String get customerMethodsNone => 'No saved cards.';

  @override
  String get customerMethodUnusable => 'Can no longer be charged';

  @override
  String get customerMethodRemove => 'Remove';

  @override
  String customerMethodRemoveTitle(String card) {
    return 'Remove $card?';
  }

  @override
  String get customerMethodRemoveBody =>
      'It is no longer charged, and the payment company removes it too. A subscription charged to it first is charged to its backup card, or, without one, its bills are emailed to you to be paid.';

  @override
  String get customerMethodRemoved => 'The card is removed.';

  @override
  String get customerMethodNotFound => 'This card is no longer saved.';

  @override
  String get customerMethodRemoveUnavailable =>
      'The card could not be removed right now. Try again later.';

  @override
  String get customersTitle => 'Customers';

  @override
  String get customersSearch => 'Search by email, name or reference';

  @override
  String get customersNone => 'No customers found.';

  @override
  String get customerErased => 'Erased customer';

  @override
  String customerReference(String reference) {
    return 'Reference $reference';
  }

  @override
  String customerSince(String date) {
    return 'Since $date';
  }

  @override
  String get customerExport => 'Export data';

  @override
  String get customerExported => 'The customer\'s data was downloaded.';

  @override
  String get customerSubscriptions => 'Subscriptions';

  @override
  String get customerNoSubscriptions => 'No subscriptions.';

  @override
  String get customerBills => 'Bills';

  @override
  String get customerNoBills => 'No bills.';

  @override
  String get refundPayment => 'Refund';

  @override
  String refundRemaining(String amount) {
    return 'Up to $amount can be refunded.';
  }

  @override
  String refundAmount(String currency) {
    return 'Amount ($currency)';
  }

  @override
  String get refundAmountInvalid =>
      'Enter an amount above zero and no more than what remains.';

  @override
  String get refundDone => 'The payment was refunded.';

  @override
  String get refundProcessing =>
      'The payment company is confirming the refund.';

  @override
  String get refundUnavailable =>
      'The payment company could not be reached; nothing was refunded. Try again later.';

  @override
  String get customerErase => 'Delete personal data';

  @override
  String get customerEraseTitle => 'Delete this customer\'s personal data?';

  @override
  String get customerEraseBody =>
      'Do this only on the customer\'s request. Their subscriptions are canceled at once, their saved cards removed, and their name, email, tax number and reference erased. Their bills, payments, refunds and receipts are kept for as long as tax law requires. This cannot be undone.';

  @override
  String get customerErasedDone => 'The customer\'s personal data was deleted.';

  @override
  String customerErasedOn(String date) {
    return 'Personal data deleted on $date.';
  }

  @override
  String sellerSubscriptionPeriodEnds(String date) {
    return 'Current period ends on $date';
  }

  @override
  String sellerSubscriptionCancelsOn(String date) {
    return 'Cancels on $date';
  }

  @override
  String sellerSubscriptionId(String id) {
    return 'ID $id';
  }

  @override
  String get sellerSubscriptionIdCopied => 'Subscription ID copied.';

  @override
  String sellerCancelAtPeriodEnd(String date) {
    return 'At the end of the period ($date)';
  }

  @override
  String get sellerCancelAtPeriodEndNote =>
      'The customer keeps access until then, and nothing more is charged.';

  @override
  String get sellerCancelNow => 'Now';

  @override
  String get sellerCancelNowNote =>
      'The customer loses access at once, and the subscription\'s open bills are voided.';

  @override
  String sellerCancelPendingNote(String date) {
    return 'This subscription already ends on $date. Canceling now ends it today.';
  }

  @override
  String sellerCanceledAtPeriodEnd(String date) {
    return 'The subscription stays active until $date, then ends.';
  }

  @override
  String get sellerCanceledNow => 'The subscription is canceled.';

  @override
  String get sellerCancellationUndone =>
      'The cancellation is undone: the subscription renews as before.';

  @override
  String get sellerChangeNote =>
      'A higher price or more seats applies now: the customer\'s default card is charged for the rest of the period, prorated. A lower price or fewer seats applies at the next renewal. A coupon applies from the next bill.';

  @override
  String sellerChangeDropsScheduled(String date) {
    return 'Confirming the current plan and seats cancels the change scheduled for $date.';
  }

  @override
  String sellerChangeRemoveCoupon(String code) {
    return 'Remove the coupon $code';
  }

  @override
  String get sellerChangeApplied => 'The change applies now.';

  @override
  String sellerChangeCharged(String amount) {
    return 'The change applies now, and the customer\'s card was charged $amount.';
  }

  @override
  String sellerChangeScheduled(String date) {
    return 'The change applies at the renewal on $date.';
  }

  @override
  String get sellerChangeScheduledUndated =>
      'The change applies at the next renewal.';

  @override
  String get sellerChangeKept =>
      'The subscription keeps its terms, and no change is scheduled.';

  @override
  String get sellerChangeWaiting =>
      'The card\'s payment is being confirmed; the change applies once it is.';

  @override
  String get sellerCouponSet => 'The coupon applies from the next bill.';

  @override
  String get sellerCouponRemoved => 'The coupon was removed.';

  @override
  String get sellerChangeDeclined =>
      'The customer\'s card was declined, so nothing changed.';

  @override
  String get sellerChangeNoCard =>
      'The subscription has no card to charge for this change, so nothing changed. The customer adds one in the customer area.';

  @override
  String get sellerChangeClosed =>
      'A suspended or canceled subscription cannot be changed.';

  @override
  String get changeCouponUnknown => 'This coupon code does not exist.';

  @override
  String get changeCouponArchived => 'This coupon is archived.';

  @override
  String get changeCouponExpired => 'This coupon has expired.';

  @override
  String get changeCouponUsedUp => 'This coupon has been used up.';

  @override
  String get changeCouponNotForProduct =>
      'This coupon does not apply to this subscription\'s product.';

  @override
  String get changeCouponCurrency =>
      'This coupon\'s amount is in another currency than the subscription\'s.';

  @override
  String get changeCouponRequired => 'Enter the coupon\'s code.';

  @override
  String get changeNothing => 'Choose another plan, other seats or a coupon.';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportCharged => 'Money in';

  @override
  String get reportByDay => 'By day';

  @override
  String get reportByMonth => 'By month';

  @override
  String reportPeriod(String from, String to) {
    return '$from – $to';
  }

  @override
  String reportChargedTotals(String charged, String refunded, String kept) {
    return 'Charged $charged · Refunded $refunded · Kept $kept';
  }

  @override
  String get reportNothingCharged => 'Nothing was charged in this period.';

  @override
  String get reportFailures => 'What failed';

  @override
  String get reportFailedPayments => 'Failed payments';

  @override
  String get reportNoFailedPayments => 'No payment failed in this period.';

  @override
  String get reportDeclined => 'Declined';

  @override
  String get reportCompanyFailed => 'Payment company failure';

  @override
  String get reportTroubled => 'Past due and suspended subscriptions';

  @override
  String get reportNoTroubled => 'No subscription is past due or suspended.';

  @override
  String get reportDue => 'What is due';

  @override
  String reportDueTotals(String bills, String renewals, String total) {
    return 'Open bills $bills · Renewals $renewals · Total $total';
  }

  @override
  String get reportNothingDue => 'Nothing is due in this period.';

  @override
  String get reportOpenBill => 'Open bill';

  @override
  String reportRenewal(String product) {
    return 'Renewal of $product';
  }

  @override
  String get historyTitle => 'Change history';

  @override
  String get historyAllKinds => 'All records';

  @override
  String get historyEveryone => 'Everyone';

  @override
  String get historyAnyTime => 'Any time';

  @override
  String get historyEmpty => 'No change matches.';

  @override
  String get historyMore =>
      'Only the 200 newest changes are shown; narrow the filters to see older ones.';

  @override
  String get historyBefore => 'Before';

  @override
  String get historyAfter => 'After';

  @override
  String get historyActorUnknown => 'Platform admin or former member';

  @override
  String get historyKindPaymentAccount => 'Payment account';

  @override
  String get historyKindMember => 'Member';

  @override
  String get historyKindProduct => 'Product';

  @override
  String get historyKindPrice => 'Price';

  @override
  String get historyKindCoupon => 'Coupon';

  @override
  String get historyKindSubscription => 'Subscription';

  @override
  String get historyKindRefund => 'Refund';

  @override
  String get historyKindManualPixPayment => 'Manual Pix payment';

  @override
  String get historyKindIntegration => 'App';

  @override
  String get historyKindSettings => 'Settings';

  @override
  String get historyKindSellerState => 'Seller suspension';

  @override
  String get disputesTitle => 'Disputes';

  @override
  String get disputesIntro =>
      'When a customer disputes a payment with their bank, answer it at the payment company before its deadline. A lost dispute suspends the subscription the payment paid for.';

  @override
  String get disputesEmpty => 'No payment was disputed.';

  @override
  String get disputesMore => 'Only the first 200 disputes are shown.';

  @override
  String get disputeStateOpen => 'Awaiting answer';

  @override
  String get disputeStateWon => 'Won';

  @override
  String get disputeStateLost => 'Lost';

  @override
  String disputeSummary(String customer, String amount) {
    return '$customer · $amount';
  }

  @override
  String disputeOpenedOn(String date) {
    return 'Opened on $date';
  }

  @override
  String disputeAnswerBy(String date) {
    return 'Answer by $date';
  }

  @override
  String get disputeAnswer => 'Answer at the company';

  @override
  String get disputeNoLink => 'Answer it in your payment company\'s dashboard.';

  @override
  String get disputeCustomerUnknown => 'Customer';

  @override
  String get customerPaymentRefund => 'Ask for a refund';

  @override
  String get customerPaymentAskSeller =>
      'To get this payment back, ask the seller.';

  @override
  String get customerRefundTitle => 'Refund this payment?';

  @override
  String get customerRefundBody =>
      'The whole payment goes back to how you paid. If it paid for a subscription, your subscription ends now.';

  @override
  String get customerRefundConfirm => 'Refund';

  @override
  String get customerRefundKeep => 'Keep it';

  @override
  String get customerRefundDone => 'Your payment was refunded.';

  @override
  String get customerRefundProcessing =>
      'Your refund was asked for; the payment company is confirming it.';

  @override
  String get customerRefundAskSeller =>
      'This payment is no longer refunded here. Ask the seller.';

  @override
  String get customerRefundDisputed =>
      'This payment is disputed with your bank, so it can\'t be refunded here.';

  @override
  String get customerRefundAlready => 'This payment was already refunded.';

  @override
  String get customerRefundSettling =>
      'A payment of this subscription is being confirmed. Try again in a few minutes.';

  @override
  String get customerRefundDeclined =>
      'The payment company refused this refund. Ask the seller.';

  @override
  String get customerRefundUnavailable =>
      'The refund could not be asked for right now. Try again later.';

  @override
  String get publicHomeSkipLink => 'Skip to the content';

  @override
  String get publicHomeDocumentation => 'Documentation';

  @override
  String get publicHomeReadDocs => 'Read the documentation';

  @override
  String get publicHomeLanguage => 'Language';

  @override
  String get publicHomeAudienceTitle => 'One system for everyone in the sale';

  @override
  String get publicHomeSellersTitle => 'For sellers';

  @override
  String get publicHomeSellersBody =>
      'Connect your own Stripe account, build your catalogue of plans and products, and follow your customers, payments, refunds and disputes.';

  @override
  String get publicHomeCustomersTitle => 'For customers';

  @override
  String get publicHomeCustomersBody =>
      'Pay on the seller\'s checkout, then manage your subscriptions, cards and billing details in your own area, and ask for a refund within 7 days of a payment.';

  @override
  String get publicHomeDevelopersTitle => 'For developers';

  @override
  String get publicHomeDevelopersBody =>
      'Open checkouts and customer sessions from your app through the App API, receive signed webhooks, or use the ArturRios.Billing.Moneta package.';

  @override
  String get publicHomeHowTitle => 'How it works';

  @override
  String get publicHomeStep1Title => 'You are invited';

  @override
  String get publicHomeStep1Body =>
      'Moneta\'s team invites you to create your seller, and you invite your own team as Owners, Admins or Viewers.';

  @override
  String get publicHomeStep2Title => 'Connect your account';

  @override
  String get publicHomeStep2Body =>
      'Connect your own Stripe account and build your catalogue. The money goes straight to your account.';

  @override
  String get publicHomeStep3Title => 'Plug in your app';

  @override
  String get publicHomeStep3Body =>
      'Your app opens checkouts through the App API, and Moneta runs the subscriptions: renewals, retries, receipts and the customer area.';

  @override
  String get publicHomeAccessTitle =>
      'By invitation, free in the first version';

  @override
  String get publicHomeAccessBody =>
      'Sellers join by invitation, and Moneta charges nothing in its first version: you pay only what your payment company charges. Cards through Stripe today; Pix and invoices come next.';

  @override
  String get publicHomeFooter => '© Artur Rios';

  @override
  String get createAccountTitle => 'Create your account';

  @override
  String get nameLabel => 'Name';

  @override
  String get confirmPasswordLabel => 'Confirm password';

  @override
  String get createAccount => 'Create account';

  @override
  String get alreadyHaveAccount => 'I already have an account';

  @override
  String get passwordsDoNotMatch => 'The passwords do not match.';

  @override
  String get accountExistsSignIn =>
      'This address already has an account. Sign in instead.';

  @override
  String get invitationCannotCreateAccount =>
      'This invitation can no longer create an account. Ask for a new one.';

  @override
  String get invitationAddressNotAccepted =>
      'This invitation\'s address cannot have an account. Ask for a new invitation.';

  @override
  String get forgotPassword => 'Forgot your password?';

  @override
  String get forgotPasswordTitle => 'Reset your password';

  @override
  String get forgotPasswordIntro =>
      'Enter your address and we\'ll email you a link to set a new password.';

  @override
  String get sendResetLink => 'Send the link';

  @override
  String get resetLinkSent =>
      'If the address has an account, a link to reset its password is on its way.';

  @override
  String get resetPasswordTitle => 'Set a new password';

  @override
  String get newPasswordLabel => 'New password';

  @override
  String get setPassword => 'Set the password';

  @override
  String get passwordSet => 'Your password is set. Sign in with it.';

  @override
  String get accountNameRequired => 'Name is required.';

  @override
  String get accountNameTooLong => 'Name must be at most 200 characters.';

  @override
  String get accountPasswordRequired => 'Password is required.';

  @override
  String get accountPasswordTooShort =>
      'Password must be at least 8 characters.';

  @override
  String get accountCreatedFinishSignIn =>
      'Your account was created. Finish signing in to continue.';

  @override
  String get resetLinkIncomplete =>
      'This link is incomplete. Ask for a new one.';

  @override
  String get resetLinkUnusable =>
      'This link is invalid, has expired or was already used. Ask for a new one.';

  @override
  String get askNewResetLink => 'Ask for a new link';

  @override
  String get tooManyAttempts => 'Too many attempts. Try again later.';
}
