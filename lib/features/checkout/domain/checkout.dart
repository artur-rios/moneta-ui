/// A checkout as its page shows it (UC-20 step 1, FR-CK-06).
class CheckoutPage {
  const CheckoutPage({
    required this.id,
    required this.state,
    required this.sellerName,
    required this.sellerSuspended,
    required this.productName,
    required this.isPlan,
    required this.quantity,
    required this.amounts,
    required this.taxNumberRequired,
    required this.couponCodesAllowed,
    required this.cardOffered,
    required this.successUrl,
    required this.cancelUrl,
    this.manualPixOffered = false,
    this.manualPix,
    this.failureCode,
    this.productDescription,
    this.interval,
    this.trialDays,
    this.couponCode,
    this.currency,
    this.subtotal,
    this.discount,
    this.total,
    this.email,
    this.emailFixed = false,
    this.emailCodeSent = false,
    this.emailCodeTriesLeft,
    this.customerName,
    this.billingCountry,
  });

  final String id;
  final CheckoutStatus state;
  final String sellerName;

  /// AF-13: the seller cannot take payments now.
  final bool sellerSuspended;
  final String productName;
  final String? productDescription;

  /// A plan, billed each [interval]; otherwise a one-off product.
  final bool isPlan;

  /// `Monthly` or `Yearly`, for a plan.
  final String? interval;
  final int? trialDays;
  final int quantity;

  /// The price's amount in each currency it has, in minor units, before the country picks one.
  final Map<String, int> amounts;
  final String? couponCode;

  /// Set once the customer's billing country is known (FR-CK-08), with the totals in it.
  final String? currency;
  final int? subtotal;
  final int? discount;
  final int? total;
  final String? email;

  /// The app gave the email, or named its customer: the page shows it and cannot change it (FR-CK-36).
  final bool emailFixed;

  /// A code went to the email, a customer's the app did not vouch for, and must come back before paying (FR-CK-37).
  final bool emailCodeSent;

  /// The tries the code sent has left, while one is waiting.
  final int? emailCodeTriesLeft;
  final String? customerName;
  final String? billingCountry;

  /// The seller issues invoices: a customer in Brazil gives their CPF or CNPJ (FR-CK-07).
  final bool taxNumberRequired;

  /// The customer may type a coupon code (FR-CP-08).
  final bool couponCodesAllowed;

  /// An account takes cards in the checkout's currency (FR-CK-09).
  final bool cardOffered;

  /// UC-24 step 2: Pix is offered as manual Pix, paid to the seller's own key and confirmed by hand (FR-CK-19).
  final bool manualPixOffered;

  /// UC-24 step 4: the Pix code of the manual Pix payment the checkout waits for, while it waits for one.
  final ManualPixCharge? manualPix;

  /// Why the last payment failed, as the API names it; [manualPixRejectedCode] when the seller rejected a manual Pix
  /// payment (UC-24 AF-02).
  final String? failureCode;

  /// The failure code of a manual Pix payment the seller did not find in their bank account.
  static const manualPixRejectedCode = 'manual_pix_rejected';

  /// UC-24 AF-02: the seller rejected the customer's manual Pix payment, and the checkout may be paid again.
  bool get manualPixRejected =>
      state == CheckoutStatus.failed && failureCode == manualPixRejectedCode;
  final String successUrl;
  final String cancelUrl;

  /// Whether a payment may start: Open or Failed, and the seller not suspended.
  bool get payable =>
      (state == CheckoutStatus.open || state == CheckoutStatus.failed) &&
      !sellerSuspended;
}

enum CheckoutStatus { open, processing, paid, failed, expired, canceled }

/// A manual Pix payment waiting to be made and confirmed (UC-24 step 4): the Pix code (a BR Code), which is both the
/// text to copy into a bank's app and the content of the QR code, with the reference and the amount it carries.
class ManualPixCharge {
  const ManualPixCharge({
    required this.code,
    required this.reference,
    required this.amount,
  });

  final String code;
  final String reference;

  /// In centavos.
  final int amount;
}

/// What a company's card fields need (FR-CK-11, FR-CK-33): the company, which picks the widget, its public key and
/// options, and what the entry is for.
class CardEntry {
  const CardEntry({
    required this.company,
    required this.clientKey,
    required this.clientData,
    required this.mode,
    required this.amount,
    required this.currency,
  });

  final String company;
  final String clientKey;
  final Map<String, String> clientData;

  /// `Pay`, `PayAndSave` or `Save`.
  final String mode;
  final int amount;
  final String currency;
}

/// Why the API did not do what the page asked.
enum CheckoutProblem {
  /// AF-01.
  notFound,

  /// AF-02: Paid, Expired or Canceled, or a payment already under way.
  notPayable,

  /// AF-03: the price has no amount in the country's currency.
  noAmountInCurrency,

  /// AF-05: no account takes cards in the currency.
  cardNotOffered,

  /// AF-06: the company failed without acting; the card is entered again, at the next account.
  cardAccountFailed,

  /// AF-07: no card account is left.
  cardUnavailable,

  /// AF-08.
  declined,

  /// AF-15: a Brazilian card on a USD checkout.
  cardCurrencyMismatch,

  /// AF-11.
  couponRejected,

  /// AF-13.
  sellerCannotTakePayments,

  /// UC-24 AF-01: Pix was chosen, and manual Pix is no longer offered for the checkout.
  pixNotOffered,

  /// AF-17: the app gave the email, and another was sent (FR-CK-36).
  emailFixed,

  /// AF-18: the code is not right; the page still has tries left.
  emailCodeWrong,

  /// AF-18: the code expired, its tries are used up, or none was sent: a new one is needed.
  emailCodeSpent,

  /// AF-18: a payment waits for the email's code.
  emailCodeRequired,

  /// Too many codes went to this email (FR-CK-37).
  tooManyCodes,

  /// A field the customer gave is not valid; [CheckoutAnswer.fields] says which.
  invalid,

  /// No answer came: the network or the API is down.
  unreachable,
}

/// A field of the customer's details the API refused (AF-04).
enum CheckoutField { email, name, country, taxNumberMissing, taxNumberInvalid }

/// What the API answered: the page as it now stands, and the card fields, the bank's step or the problem.
class CheckoutAnswer {
  const CheckoutAnswer({
    this.page,
    this.cardEntry,
    this.customerAction,
    this.processing = false,
    this.problem,
    this.fields = const {},
  });

  final CheckoutPage? page;
  final CardEntry? cardEntry;

  /// What the company's widget needs to take the customer through their bank's step (step 8).
  final String? customerAction;

  /// The payment is being confirmed: the page asks again shortly.
  final bool processing;
  final CheckoutProblem? problem;
  final Set<CheckoutField> fields;
}

/// The checkout page's API (`/api/checkouts/{id}`), anonymous: the checkout's address is the key (FR-AU-13).
abstract interface class CheckoutRepository {
  Future<CheckoutAnswer> load(String checkoutId);

  Future<CheckoutAnswer> setCustomer(
    String checkoutId, {
    required String email,
    required String name,
    required String country,
    String? taxNumber,
  });

  /// AF-18 (FR-CK-37): the code sent to a customer's email.
  Future<CheckoutAnswer> confirmEmail(String checkoutId, String code);

  Future<CheckoutAnswer> applyCoupon(String checkoutId, String code);

  Future<CheckoutAnswer> removeCoupon(String checkoutId);

  Future<CheckoutAnswer> prepareCard(String checkoutId);

  Future<CheckoutAnswer> pay(String checkoutId, String entryToken);

  /// UC-24 step 3: the customer chose Pix, offered as manual Pix; the answer's page has the code to pay.
  Future<CheckoutAnswer> payByManualPix(String checkoutId);

  Future<CheckoutAnswer> refresh(String checkoutId);
}

/// The customer's card could not be turned into a token: incomplete or refused by the company's own fields, which
/// already show why.
class CardFieldsException implements Exception {
  const CardFieldsException([this.message, this.unavailable = false]);

  final String? message;

  /// The company's fields could not load at all (blocked, offline), rather than refusing the card.
  final bool unavailable;

  @override
  String toString() => 'CardFieldsException: $message';
}
