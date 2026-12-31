# Changelog

All notable changes to this project are documented here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and the project uses
[Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- A theme switch, a button on every page of the app, with **System**, **Light** and **Dark**. The app follows the
  system's setting until one is chosen, and the browser remembers the choice. The public home page has no switch and
  follows the system's setting.
- Moneta's own logo and web icons (the favicon and the icons for installing the app) replace Flutter's placeholders.
- **Payment accounts → Manual Pix** (UC-11): a page that says the payments of the last-resort Pix must be confirmed by
  hand, shows whether it is on, and takes the seller's Pix key, the receiver's name (up to 25 characters) and city (up
  to 15). An Owner turns it on, changes the three while it is on, and turns it off with **Turn off**, which keeps
  them. Admins and Viewers, and every member of a suspended seller, see it read-only. A checkout offers it as the
  next entry says. The API client is regenerated from the API's document, which has the manual Pix routes.
- Paying by manual Pix (UC-24). On the checkout page, **Pay with Pix** shows when the seller takes Pix on their own
  key: under **Pay with card**, or alone when no account takes cards. The page then shows the QR code and the
  copy-and-paste code with **Copy code**, says the seller confirms the payment by hand, and checks every 15 seconds
  until the seller answers: it returns to the app once the payment is confirmed, and says so and offers to pay again
  when the seller rejects it. In the seller area, the new **Manual Pix payments** page lists the payments waiting,
  each with the customer, the amount and the reference to look for in the bank account. An Owner or Admin confirms or
  rejects one after a confirmation dialog; Viewers, and every member of a suspended seller, only read the list. A
  payment whose checkout has ended says so, and confirming it leaves a notice to return the money to the customer
  outside Moneta: recording that return in Moneta is not built yet. The API client is regenerated from the API's
  document, which has the manual Pix payment routes.

### Changed

- The app has a new look, built on the Bifrost design system: light and dark, from a phone to a desktop. Pages sit
  in a frame with the title on top and, on many of the seller area's pages, the seller's name under it.
- On the seller's home, the seller switcher and **Sign out** moved to the bar at the top of the page; on the customer
  area, **Sign out** and the language switch did too. On a narrow phone the seller switcher or the language switch may
  take a row of its own under the bar.
- The checkout shows its steps on the left and the summary on the right on a wide window. On a narrower one it is a
  single column with the summary first. Stripe's card fields follow the theme.
- States are shown as labelled pills with an icon: a subscription's, a bill's, a dispute's, a delivery's, an
  invitation's and a seller's. Messages that were set apart by colour alone now carry an icon.
- On a phone, confirmations and short choices (changing a member's role, choosing payment methods) open as a sheet
  from the bottom, and most forms as a full-screen page. The two dialogs that show a secret once stay centred
  dialogs that are not closed by a tap outside.
- The public home page has the same look and follows the system's light or dark setting.
- No text, flow or address changed: the card fields are still Stripe's, and the payment steps are the same.

## [0.4.0] - 2026-12-23

### Added

- The seller area's customer page shows each subscription's state, when its current period ends, "Cancels on <date>"
  when it is set to end with its period, and its ID, which a button copies for support and the App API. An Owner or
  Admin can **Cancel subscription** there, at the end of the period (the default) or now, which ends the customer's
  access at once and voids the open bills, and **Undo cancellation** while one waits for the period's end (UC-29,
  artur-rios/moneta-docs#104). A suspended subscription, or one already ending with its period, can only be canceled
  now. A Viewer, or the members of a suspended seller, see the subscriptions without these buttons.
- The seller area's customer page shows each subscription's price, seats and coupon, and the price and seats it
  takes at its next renewal ("From <date>: ..."). An Owner or Admin can **Change plan** on a trialing, active or past
  due subscription (UC-28, artur-rios/moneta-docs#106): another price of the seller's plans in the subscription's
  currency, monthly or yearly, the seats of a per-seat price, and a coupon code to set or the current coupon to
  remove, in one step. The dialog explains that an increase is charged now on the customer's default card, prorated,
  and a decrease applies at the next renewal. The page then says whether the change applied (with what was charged),
  waits for its payment, or is scheduled for the renewal's date, and the API's refusals (a declined card or none, a
  price that can't be chosen, a coupon that can't apply, a closed subscription) are shown in English or Portuguese. A
  Viewer, or the members of a suspended seller, see no **Change plan**.

### Security

- The checkout page shows an email the app gave as read-only ("Given by the app you came from") instead of letting
  the payer type another (FR-CK-36, FR-CK-38). When the payer types an email that already has an account with the
  seller, the page asks for the 6-digit code Moneta emails to it, with a way to send a new one. The card fields
  appear only after the code is confirmed (FR-CK-37, UC-20 AF-18). Needs moneta-api's `POST
  /api/checkouts/{id}/email-code`, from the same release.

## [0.3.1] - 2026-12-17

### Fixed

- An account whose sign-in asks for a second factor right after it is created now opens sign-in at the code step,
  with "Your account was created. Finish signing in to continue.", instead of the email and password step (UC-02
  AF-15). A page reloaded there falls back to the email and password.
- The name and password messages the account form and the reset page get back are shown in the page's language
  (Portuguese or English); a message the app does not know is shown as the API wrote it.

## [0.3.0] - 2026-12-17

### Added

- Creating an account on the invitation page (FR-AU-14, moneta-docs#96): signed out, an invitation's page shows a
  form with the invitation's address, read-only, a name and a password typed twice. Moneta creates the account and
  signs the person in, and the page goes on to accepting the invitation. **I already have an account** opens sign-in
  with the address filled in, and an address that already has an account is sent there with "This address already
  has an account. Sign in instead.".
- Password recovery (UC-45, FR-AU-15, FR-AU-16): **Forgot your password?** on the sign-in page opens
  `/forgot-password`, which says the same whatever the address; the emailed link opens `/reset-password?token=…`,
  which sets the new password and opens sign-in with "Your password is set. Sign in with it.". A link without its
  token, or one that is invalid, expired or used, offers to ask for a new one.

### Changed

- The pages no longer name Heimdall: the sign-in page asks for "your email and password", and the invitation page no
  longer sends people to register elsewhere. The API client is regenerated from moneta-api's new document
  (`heimdallResult` `NotAsked`).

### Upgrading

- Needs the moneta-api release with `POST /api/invitations/{token}/account` and the password endpoints. Heimdall's
  Moneta scope sends its reset link to this app's `/reset-password` (moneta-api's README).

## [0.2.0] - 2026-12-16

### Added

- A public home page at `/` (moneta-docs IR-28): static HTML generated at build time from the app's translations, in
  Portuguese (Brazil) and English, saying what Moneta is and for whom, how a seller starts, and that sellers join by
  invitation and pay nothing in the first version, with **Sign in** and links to the documentation. It is chosen by
  `?lang=`, then by the language picked in the app, then by the browser's. The image's new optional
  `MONETA_DOCS_URL` build argument sets the documentation's address (default
  `https://docs.artur-rios.tech/moneta-docs`).
- **Sign out** on the app's home.

### Changed

- The app's home moved to `/home`. A browser signed in to the app is taken there from `/`; a signed-out one at `/home`
  gets the public page.
- The not-found page's button opens the public page for someone signed out, instead of the app's empty home.
- The intro sentence and the page's description now say what the first release does: card payments, subscriptions
  and receipts through the seller's own Stripe account.

### Fixed

- An expired session is forgotten when the app starts, instead of staying in the browser until the API refused it.

## [0.1.0] - 2026-12-16

### Added

- The web app's foundation (moneta-docs#1): the feature folders, the API client generated from moneta-api's OpenAPI
  document, Portuguese (Brazil) and English, a responsive page frame, exact money and date formatting, and path
  addresses.
- Payment companies' browser libraries loaded on demand, over HTTPS and once per page.
- The web image, served by nginx with `/healthz` and a Content Security Policy that allows Stripe.js on the payment
  pages alone.
- The `analyze-and-test`, `api-client-drift`, `integration` and `build-web` CI checks.
- Sign-in through Heimdall, with two-step verification and recovery codes, for members and the platform admin
  (UC-01): the session is kept in secure storage, sent with every API call, and ended when it expires or the API
  refuses it.
- Platform → Seller invitations (UC-01, moneta-docs#2): the platform admin invites an address, sees each
  invitation's state and whether its email went, revokes an open one, and can revoke and resend when the address
  already has one.
- Accepting a seller invitation (UC-02, moneta-docs#3): the invitation's link shows where it was sent and until
  when, asks to sign in (or register through Heimdall's email) with that address, and then creates the seller from
  its name and country, the person becoming its Owner. A used, revoked, expired or unknown link says so.
- The sellers a person belongs to, listed on the home page, and each seller's area at `/sellers/<id>` with a switcher
  between them; the seller last chosen is remembered between visits.
- Country names in Portuguese (Brazil) and English, from Unicode CLDR.
- Platform → Sellers (UC-03, moneta-docs#4): the platform admin sees every seller's state, country, team size and
  creation date, and suspends or reactivates it after confirming. The platform pages link to each other.
- A suspended seller's area says that it is read-only, and why.
- A seller's team (UC-04, moneta-docs#5) at `/sellers/<id>/members`: every member sees the members with their
  roles and the open invitations; an Owner of an active seller invites an address as Owner, Admin or Viewer and
  revokes open invitations. Each refusal says why.
- A member invitation's link (UC-05, moneta-docs#6) names the seller and the role offered; signed in with the invited
  address, the person joins the seller and its area opens. A link that can no longer be used now says to ask whoever
  invited you for a new one, since either the platform admin or a seller's Owner may have sent it.
- Changing a seller's team (UC-06, moneta-docs#7): on the Team page an Owner of an active seller changes a member's
  role or removes them from the member's menu, and every member can leave the seller, even a suspended one. A change
  that would leave the seller without an Owner says to make another member an Owner first; someone removed who opens
  the seller is told they are no longer a member, and their sellers are read again.
- A seller's settings (UC-07, moneta-docs#8) at `/sellers/<id>/settings`, linked from the seller area: name, country,
  tax number, suspension and retention periods, and whether customers may type coupon codes. Owners and Admins of an
  active seller change and save them, each refused field saying why; Viewers, and everyone while the seller is
  suspended, see them read-only.
- A seller's payment accounts (UC-08, moneta-docs#9) at `/sellers/<id>/payment-accounts`, linked from the seller
  area. Every member sees each account's company, what it serves, its credentials (secrets by their last four
  characters) and its notification address, with a button to copy it. An Owner of an active seller connects an
  account at each company not connected yet, at `/sellers/<id>/payment-accounts/connect/<company>`: the page asks
  for the credentials the company needs, secrets hidden as they are typed, and says why when the company or Moneta
  refuses them.
- A seller's payment orders (UC-09, moneta-docs#10) at `/sellers/<id>/payment-orders`, linked from the payment
  accounts: for cards in BRL and in USD, the accounts checkouts use first to last. An Owner of an active seller moves
  them up and down and saves; an order with a single account, or none, says so and cannot be moved. Admins and
  Viewers, and everyone while the seller is suspended, see them read-only. When the API refuses the orders, the page
  says why and reads them again.
- Replacing and removing a payment account (UC-10, moneta-docs#11), for Owners of an active seller, from each
  account on the payment accounts page. **Replace credentials** opens the connect form for that account at
  `/sellers/<id>/payment-accounts/<account>/credentials`, and keeps the old ones when the company refuses the new.
  **Remove** asks first, naming each order the account alone serves, which checkouts will stop offering, then reads
  the accounts and orders again.
- The catalogue page (UC-16, moneta-docs#14) at `/sellers/<id>/catalogue`, linked from the seller's page: every
  product with its kind and whether it is archived, for any member. Owners and Admins of an active seller create a
  plan or a one-off product, change its name and description (its kind is fixed once created), and archive it after
  confirming; the API's refusals show in the form.
- Prices on the catalogue page (UC-17, moneta-docs#15): each product lists its prices, amounts in BRL, USD or both
  with a plan's interval, trial and seats. Owners and Admins of an active seller add a price to a product that is not
  archived, change it, and archive it after confirming; amounts are typed like `49.90` or `49,90`. When a checkout has
  used a price, its form offers to create a new price with the new terms and archive the old one.
- The coupons page (UC-18, moneta-docs#16) at `/sellers/<id>/coupons`, linked from the catalogue: every coupon with
  its discount, duration, expiry, products and uses, for any member. Owners and Admins of an active seller create a
  coupon (a code; a percentage or a fixed amount in BRL or USD; once, a number of periods or forever; an optional
  expiry day, limit of uses and products) and archive it after confirming.
- The integrations page (UC-13, moneta-docs#17) at `/sellers/<id>/integrations`, linked from the seller's area: each
  integration with its active API keys (prefix, creation and last use, never the key), for any member. Owners and
  Admins of an active seller create an integration, create a key, shown once with a way to copy it, revoke a key and
  delete an integration, each after confirming.
- Webhook endpoints on the integrations page (UC-14, moneta-docs#18): each integration shows its endpoint's address,
  for any member. Owners and Admins of an active seller set an `https` address, whose signing secret is shown once with
  a way to copy it, change the address keeping the secret, replace the secret (shown once) and remove the endpoint,
  each change of secret or removal after confirming.
- Webhook deliveries (UC-15, moneta-docs#19) at `/sellers/<id>/integrations/<integrationId>/deliveries`, linked from
  each integration: the latest deliveries with their event, state, attempts, last HTTP status and next retry, for any
  member. Owners and Admins of an active seller resend an event.
- The checkout page (UC-20, moneta-docs#21) at `/checkout/<id>`, open to anyone with its address: the product, its
  price in each currency, the quantity, a coupon's discount and the total; the customer's email, name, billing
  country (which sets BRL or USD) and, for a seller that invoices, CPF or CNPJ; a coupon code where the seller takes
  them. The card is typed into the payment company's own fields (Stripe's Payment Element, loaded from Stripe), and
  the page sends only the company's token. A declined card asks for another card; a company that fails loads the next
  company's fields for the card to be entered again; a Brazilian card on a USD checkout asks to choose Brazil; the
  bank's confirmation step runs in the company's fields; a payment still being confirmed is asked about again every
  few seconds. Once paid, the customer goes on to the app's success address; leaving goes to its cancellation
  address. An expired or canceled checkout, or a suspended seller's, offers no payment.
- A Português | English switch on the checkout page, remembered between visits; without a choice the browser's
  language is used.
- The customer area's entry (UC-37, moneta-docs#34): an app's session link, `/customer-area/link/<token>`, opens the
  customer's session once and replaces itself with `/customer-area`, which shows the seller, greets the customer and
  links back to the app's return address. A used or expired link says so. The customer session is kept apart from a
  member's: its token goes only to the customer area's part of the API, and a refusal there ends only that session.
- The customer area's sign-in page (UC-38, moneta-docs#35) at `/customer-area/sign-in/<seller id>`: a customer types
  their email and is told, whether or not it is known, that a link is on its way; an address that is not one is asked
  again, and too many requests ask them to wait. A session link that no longer works offers to email a new one, and
  the seller's settings give members their customers' sign-in address.
- The customer area's records (UC-39, moneta-docs#36): each subscription with its state, price, seats, coupon, next
  charge date and amount, the change scheduled for its renewal and its cards; each bill with its due date, state and
  payments; a form for the customer's name, billing country and CPF or CNPJ, which says which field was refused; a
  Português | English switch; and signing out. A session the API ended shows that it ended.
- Plan and seat changes in the customer area (UC-28, moneta-docs#29): **Change plan** on a trialing, active or past-due
  subscription lists the seller's plans in its currency, the current one marked, and the seats of a per-seat price. The
  customer is told what the card was charged for a change that applies now, that a decrease waits for the renewal, or
  that a payment awaits confirmation; a declined card, a missing card or a plan no longer offered keeps the dialog
  open with the reason, and nothing changes.
- Cancelling a subscription in the customer area (UC-29, moneta-docs#30): **Cancel subscription** asks whether to end it
  at the end of the period, keeping access until then, or now; a suspended subscription can only end now. A
  subscription set to end shows the date it ends and an **Undo cancellation** button until then. A payment still being
  confirmed, or a subscription already canceled, is explained and nothing changes.
- Paying an overdue bill (UC-30, moneta-docs#31): the pay link in the customer's email opens `/bills/<id>` without
  signing in, showing what the bill is for, its lines, its total and its due date, and pays it by card in the payment
  company's own fields, with the bank's step when it asks for one. A declined card asks for another, and a payment being
  confirmed is asked about again until it settles. In the customer area an overdue bill has a Pay button: a saved card
  is charged there, and a new card opens the bill's page.
- Adding a card and choosing payment methods (UC-31, moneta-docs#32): each subscription in the customer area has **Add a
  card**, which opens a page with the payment company's own card fields, saves the card after the bank's step when it
  asks for one, and asks for another card after a decline, and **Payment methods**, which picks the card charged first
  and an optional different backup among the usable saved cards. A canceled subscription offers neither.
- Removing a saved card (UC-32, moneta-docs#33): the customer area lists the customer's **Saved cards**, says which can
  no longer be charged, and removes one after a confirmation that explains where its subscriptions move, then reads the
  subscriptions and cards again.
- Refunds in the customer area (UC-34, moneta-docs#38): each payment of a bill lists its refunds under it, with their
  date, amount and whether they are being confirmed, refunded or failed.
- `tool/generate_api_client.dart` handles a client whose methods swagger_parser writes directly against Dio, with no
  retrofit part to encode beside it (the seller area's payments).
- Receipts in the customer area (UC-36, moneta-docs#40): a paid bill with a receipt offers "Receipt no. N", which opens
  the receipt as of payment: the day paid, the seller and the customer with their tax numbers, the lines, the total and
  the card.
- Customers in the seller area (UC-40, moneta-docs#41): every member searches the seller's customers by part of their
  email, name or reference and opens one, with their subscriptions and their bills' payments and refunds. An Owner or
  Admin refunds a payment from there, in full or in part (UC-34), and downloads the customer's data as one JSON file on
  their request.
- Deleting a customer's personal data (UC-41, moneta-docs#42): an Owner or Admin deletes it from the customer's page,
  on their request, after a confirmation that says what goes and what is kept. An erased customer's page says when.
- Reports in the seller area (UC-43, moneta-docs#44): every member sees, for a period they pick, what was charged,
  refunded and kept per currency by day or month, the failed payments and the subscriptions in trouble, and what is
  due: open bills and the next renewals.
- The change history in the seller area (UC-44, moneta-docs#45): every member reviews who changed what and when,
  filtered by kind of record, member and period, with each change's values before and after.
- Disputes in the seller area (UC-35, moneta-docs#39): every member sees the disputes the payment companies report,
  with the customer, amount and state, and opens an open one's page at its company to answer it.
- Refunds within 7 days (UC-33, moneta-docs#37): in the customer area, a payment of the last 7 days offers "Ask for a
  refund", which, once confirmed, returns it in full and ends the subscription it paid for; an older one tells the
  customer to ask the seller.
