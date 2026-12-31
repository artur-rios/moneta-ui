import 'package:bifrost_ui/bifrost_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:moneta_ui/app/l10n/app_localizations.dart';
import 'package:moneta_ui/app/responsive_page.dart';
import 'package:moneta_ui/app/theme.dart';
import 'package:moneta_ui/features/payment_accounts/presentation/payment_accounts_screen.dart';
import 'package:moneta_ui/shared/language.dart';
import 'package:moneta_ui/shared/preferences.dart';
import 'package:moneta_ui/shared/theme_mode_button.dart';

import '../support/real_metrics.dart';

const _body = Key('body');

/// The theme with its text in the app's real typeface (see [loadRealMetrics]), for the tests that ask whether a
/// title fits: the test font's square glyphs would answer wrongly.
ThemeData _realMetricsTheme() {
  final theme = MonetaTheme.light();
  return theme.copyWith(
    textTheme: theme.textTheme.apply(fontFamily: realMetricsFamily),
    appBarTheme: theme.appBarTheme.copyWith(
      titleTextStyle: withRealMetrics(theme.appBarTheme.titleTextStyle!),
    ),
  );
}

Future<void> _pump(
  WidgetTester tester,
  Size size,
  Widget page, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  await _pumpFrame(tester, size, page, locale: locale, theme: theme);
  await tester.pumpAndSettle();
}

/// Pumps [page] for one frame only, without settling: what that frame shows is what the person first sees.
Future<void> _pumpFrame(
  WidgetTester tester,
  Size size,
  Widget page, {
  Locale locale = const Locale('en'),
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [preferencesProvider.overrideWithValue(MemoryPreferences())],
      child: MaterialApp(
        theme: theme ?? MonetaTheme.light(),
        locale: locale,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          ...GlobalMaterialLocalizations.delegates,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    ),
  );
}

/// Runs [body] and returns what it reported to [FlutterError.onError], such as a `RenderFlex` overflow.
Future<List<FlutterErrorDetails>> _errorsDuring(
  Future<void> Function() body,
) async {
  final errors = <FlutterErrorDetails>[];
  final reportError = FlutterError.onError;
  FlutterError.onError = errors.add;
  try {
    await body();
  } finally {
    FlutterError.onError = reportError;
  }
  return errors;
}

Widget _workspace({
  String? title = 'Customers',
  List<Widget> actions = const [],
  PageWidth width = PageWidth.list,
}) => ResponsivePage(
  title: title,
  actions: actions,
  width: width,
  children: const [Text('Body', key: _body)],
);

const _aside = Key('aside');
const _column = Key('column');

Widget _focused({
  String? title = 'Checkout',
  List<Widget> actions = const [],
  PageWidth width = PageWidth.form,
  bool aside = false,
}) => ResponsivePage(
  kind: PageKind.focused,
  title: title,
  actions: actions,
  width: width,
  aside: aside ? const SizedBox(key: _aside, height: 200) : null,
  children: [
    const Text('Body', key: _body),
    // As wide as the content's column.
    if (aside)
      const SizedBox(key: _column, width: double.infinity, height: 400),
  ],
);

Finder _inAppBar(Finder finder) =>
    find.descendant(of: find.byType(AppBar), matching: finder);

/// Whether [text], drawn where the page put it, is cut: more lines than it may take, or an ellipsis.
bool _isCut(WidgetTester tester, Finder text) {
  final paragraph = tester.renderObject<RenderParagraph>(text);
  return paragraph.didExceedMaxLines ||
      (!paragraph.softWrap &&
          paragraph.getMaxIntrinsicWidth(double.infinity) >
              paragraph.size.width + 0.01);
}

// Every title a workspace page puts in its toolbar, and the longest company name in the two that name one.
final _titles = <String Function(AppLocalizations)>[
  (l) => l.appTitle,
  (l) => l.customersTitle,
  (l) => l.catalogueTitle,
  (l) => l.couponsTitle,
  (l) => l.disputesTitle,
  (l) => l.historyTitle,
  (l) => l.deliveriesTitle,
  (l) => l.integrationsTitle,
  (l) => l.connectTitle(companyName('pagarme')),
  (l) => l.replaceTitle(companyName('pagarme')),
  (l) => l.paymentAccountsTitle,
  (l) => l.paymentOrdersTitle,
  (l) => l.manualPixTitle,
  (l) => l.manualPixPaymentsTitle,
  (l) => l.reportsTitle,
  (l) => l.settingsTitle,
  (l) => l.teamTitle,
  (l) => l.platformSellersTitle,
  (l) => l.sellerInvitationsTitle,
];

/// A control with state of its own: it counts its taps.
class _Counter extends StatefulWidget {
  const _Counter();

  @override
  State<_Counter> createState() => _CounterState();
}

class _CounterState extends State<_Counter> {
  int _count = 0;

  @override
  Widget build(BuildContext context) => TextButton(
    onPressed: () => setState(() => _count++),
    child: Text('Count $_count'),
  );
}

void main() {
  setUpAll(loadRealMetrics);

  group('a workspace page', () {
    testWidgets(
      'given a desktop window, when drawn, then its title is in the toolbar with the theme button and the content starts under it',
      (tester) async {
        await _pump(tester, const Size(1280, 900), _workspace());

        expect(_inAppBar(find.text('Customers')), findsOneWidget);
        expect(find.text('Customers'), findsOneWidget);
        expect(_inAppBar(find.byType(ThemeModeButton)), findsOneWidget);
        expect(
          tester.getTopLeft(find.byKey(_body)).dx,
          tester.getTopLeft(find.text('Customers')).dx,
        );
        // One floating panel on the ground, and no navigation.
        expect(find.byType(BifrostPanel), findsOneWidget);
        expect(find.byType(NavigationRail), findsNothing);
        expect(find.byType(NavigationBar), findsNothing);
      },
    );

    testWidgets(
      'given a phone window, when drawn, then the page is edge to edge, the content at the compact inset',
      (tester) async {
        await _pump(tester, const Size(360, 760), _workspace());

        expect(find.byType(BifrostPanel), findsNothing);
        expect(tester.getRect(find.byType(AppBar)).left, 0);
        expect(tester.getRect(find.byType(AppBar)).width, 360);
        expect(tester.getTopLeft(find.byKey(_body)).dx, 16);
        expect(
          tester.getTopLeft(find.text('Customers')).dx,
          tester.getTopLeft(find.byKey(_body)).dx,
        );
        expect(find.byType(Scaffold), findsOneWidget);
        expect(find.byType(NavigationBar), findsNothing);
      },
    );

    testWidgets(
      'given a desktop window, when the content is wider than its cap, then its column starts at the inset and stops at the cap',
      (tester) async {
        await _pump(
          tester,
          const Size(1440, 900),
          const ResponsivePage(
            title: 'Settings',
            children: [SizedBox(key: _body, width: 5000, height: 10)],
          ),
        );

        final column = tester.getRect(find.byKey(_body));
        expect(column.left, tester.getTopLeft(find.text('Settings')).dx);
        expect(column.width, BifrostSizes.readingMax);
      },
    );

    testWidgets(
      'given a page that shows a snack bar, when it shows, then it shows once and the first scaffold removes it',
      (tester) async {
        for (final size in const [Size(1280, 900), Size(360, 760)]) {
          await _pump(tester, size, _workspace());

          ScaffoldMessenger.of(tester.element(find.byKey(_body)))
              .showSnackBar(const SnackBar(content: Text('Saved')));
          await tester.pumpAndSettle();
          expect(find.text('Saved'), findsOneWidget, reason: '$size');

          ScaffoldMessenger.of(tester.element(find.byType(Scaffold).first))
              .removeCurrentSnackBar();
          await tester.pumpAndSettle();
          expect(find.text('Saved'), findsNothing, reason: '$size');
        }
      },
    );

    testWidgets(
      'given a field typed in and the page scrolled in a phone window, when the phone turns to landscape and back, then the field keeps its state and its text and the page its place',
      (tester) async {
        const field = Key('field');
        await _pump(
          tester,
          const Size(360, 760),
          const ResponsivePage(
            title: 'Settings',
            subtitle: 'Alpha Studio',
            children: [
              TextField(key: field),
              SizedBox(height: 3000),
            ],
          ),
        );
        await tester.enterText(find.byKey(field), 'typed');
        final state = tester.state(find.byKey(field));
        // Typing brings the field into view: the page is scrolled once that is done.
        await tester.pumpAndSettle();
        ScrollableState scrollable() => tester.state<ScrollableState>(
          find
              .ancestor(
                of: find.byKey(field),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        scrollable().position.jumpTo(200);
        await tester.pump();

        for (final size in const [Size(760, 360), Size(360, 760)]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();

          expect(tester.state(find.byKey(field)), same(state), reason: '$size');
          expect(find.text('typed'), findsOneWidget, reason: '$size');
          expect(scrollable().position.pixels, 200, reason: '$size');
          expect(find.text('Alpha Studio'), findsOneWidget, reason: '$size');
        }
      },
    );

    testWidgets(
      'given a control on its own row in a phone window, when the phone turns to landscape and back, then it keeps its state',
      (tester) async {
        await _pump(
          tester,
          const Size(360, 760),
          theme: _realMetricsTheme(),
          _workspace(
            title: 'Substituir as credenciais da Pagar.me',
            actions: [const _Counter()],
          ),
        );
        expect(_inAppBar(find.byType(_Counter)), findsNothing);
        await tester.tap(find.byType(_Counter));
        await tester.pump();
        final state = tester.state(find.byType(_Counter));

        for (final size in const [Size(760, 360), Size(360, 760)]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();

          expect(tester.state(find.byType(_Counter)), same(state));
          expect(find.text('Count 1'), findsOneWidget, reason: '$size');
        }
      },
    );

    testWidgets(
      'given a snack bar shown in a phone window, when the phone turns to landscape, then nothing fails and it shows once',
      (tester) async {
        await _pump(tester, const Size(360, 760), _workspace());
        ScaffoldMessenger.of(tester.element(find.byKey(_body)))
            .showSnackBar(const SnackBar(content: Text('Saved')));
        await tester.pumpAndSettle();

        tester.view.physicalSize = const Size(760, 360);
        await tester.pumpAndSettle();

        expect(tester.takeException(), isNull);
        expect(find.text('Saved'), findsOneWidget);
      },
    );

    testWidgets(
      'given the toolbar has room, when drawn, then the language switch and the other controls stay in it',
      (tester) async {
        await _pump(
          tester,
          const Size(1280, 900),
          _workspace(
            title: 'Alpha Studio',
            actions: [
              const LanguageSwitch(),
              TextButton(
                key: const Key('sign-out'),
                onPressed: () {},
                child: const Text('Sign out'),
              ),
            ],
          ),
        );

        expect(_inAppBar(find.byType(LanguageSwitch)), findsOneWidget);
        expect(_inAppBar(find.byKey(const Key('sign-out'))), findsOneWidget);
      },
    );

    for (final locale in const [Locale('en'), Locale('pt')]) {
      testWidgets(
        'given a phone window in ${locale.languageCode}, when the title and its controls do not fit the toolbar, then the language switch gets its own row and the title is whole',
        (tester) async {
          final errors = await _errorsDuring(
            () => _pump(
              tester,
              const Size(360, 760),
              locale: locale,
              theme: _realMetricsTheme(),
              _workspace(
                title: 'Alpha Studio',
                actions: [
                  const LanguageSwitch(),
                  TextButton(
                    key: const Key('sign-out'),
                    onPressed: () {},
                    child: Text(
                      locale.languageCode == 'pt' ? 'Sair' : 'Sign out',
                    ),
                  ),
                ],
              ),
            ),
          );

          expect(errors, isEmpty);
          expect(_inAppBar(find.byType(LanguageSwitch)), findsNothing);
          expect(find.byType(LanguageSwitch), findsOneWidget);
          expect(_inAppBar(find.byKey(const Key('sign-out'))), findsOneWidget);
          final row = tester.getRect(find.byType(LanguageSwitch));
          expect(row.right, 360 - 16);
          expect(
            row.top,
            greaterThanOrEqualTo(tester.getRect(find.byType(AppBar)).bottom),
          );
          expect(
            row.bottom,
            lessThanOrEqualTo(tester.getTopLeft(find.byKey(_body)).dy),
          );
          expect(_isCut(tester, find.text('Alpha Studio')), isFalse);
        },
      );
    }

    group('the toolbar decides what fits in the frame it draws', () {
      Widget crowded({String? title = 'Alpha Studio'}) => _workspace(
        title: title,
        actions: [
          const LanguageSwitch(),
          TextButton(
            key: const Key('sign-out'),
            onPressed: () {},
            child: const Text('Sign out'),
          ),
        ],
      );

      bool inToolbar() =>
          _inAppBar(find.byType(LanguageSwitch)).evaluate().isNotEmpty;

      void expectWhole(WidgetTester tester, String title) {
        expect(find.byType(LanguageSwitch), findsOneWidget);
        expect(_isCut(tester, _inAppBar(find.text(title))), isFalse);
        expect(tester.takeException(), isNull);
      }

      testWidgets(
        'given a phone window, when the page is first drawn, then the language switch is in its own row on that first frame',
        (tester) async {
          await _pumpFrame(
            tester,
            const Size(360, 760),
            theme: _realMetricsTheme(),
            crowded(),
          );

          expect(inToolbar(), isFalse);
          expectWhole(tester, 'Alpha Studio');
        },
      );

      testWidgets(
        'given the switch on its own row in a phone window, when the window widens to a desktop, then it is back in the toolbar on the next frame',
        (tester) async {
          await _pump(
            tester,
            const Size(360, 760),
            theme: _realMetricsTheme(),
            crowded(),
          );
          expect(inToolbar(), isFalse);

          tester.view.physicalSize = const Size(1280, 900);
          await tester.pump();

          expect(inToolbar(), isTrue);
          expectWhole(tester, 'Alpha Studio');
          expect(_inAppBar(find.byKey(const Key('sign-out'))), findsOneWidget);
        },
      );

      testWidgets(
        'given a tablet window, when the language changes to one whose title does not fit beside the controls, then the switch leaves the toolbar on the frame the language changes, and comes back with the other',
        (tester) async {
          // A title short in English and long in Portuguese.
          final page = Builder(
            builder: (context) => crowded(
              title: Localizations.localeOf(context).languageCode == 'pt'
                  ? 'Substituir as credenciais da Pagar.me'
                  : 'Team',
            ),
          );
          const size = Size(768, 1024);
          await _pump(tester, size, theme: _realMetricsTheme(), page);
          expect(inToolbar(), isTrue);

          await _pumpFrame(
            tester,
            size,
            locale: const Locale('pt'),
            theme: _realMetricsTheme(),
            page,
          );
          expect(inToolbar(), isFalse);
          expectWhole(tester, 'Substituir as credenciais da Pagar.me');

          await _pumpFrame(tester, size, theme: _realMetricsTheme(), page);
          expect(inToolbar(), isTrue);
          expectWhole(tester, 'Team');
        },
      );

      testWidgets(
        'given a phone window and a state without a title, when the title arrives with the data, then the switch is in its own row on the frame it arrives',
        (tester) async {
          await _pump(
            tester,
            const Size(360, 760),
            theme: _realMetricsTheme(),
            crowded(title: null),
          );
          expect(inToolbar(), isTrue);

          await _pumpFrame(
            tester,
            const Size(360, 760),
            theme: _realMetricsTheme(),
            crowded(),
          );

          expect(inToolbar(), isFalse);
          expectWhole(tester, 'Alpha Studio');
        },
      );

      testWidgets(
        'given a control with state of its own, when a control is added before it, then it keeps its state',
        (tester) async {
          Widget page({required bool more}) => _workspace(
            title: 'Alpha Studio',
            actions: [
              if (more)
                TextButton(
                  key: const Key('more'),
                  onPressed: () {},
                  child: const Text('More'),
                ),
              const _Counter(),
            ],
          );
          await _pump(
            tester,
            const Size(360, 760),
            theme: _realMetricsTheme(),
            page(more: false),
          );
          await tester.tap(find.byType(_Counter));
          await tester.pump();
          expect(find.text('Count 1'), findsOneWidget);

          await _pumpFrame(
            tester,
            const Size(360, 760),
            theme: _realMetricsTheme(),
            page(more: true),
          );

          expect(find.text('Count 1'), findsOneWidget);
        },
      );
    });

    group('a title that does not fit', () {
      final email =
          'maria.aparecida.dos.santos.oliveira@empresa-exemplo.com.br';
      for (final locale in const [Locale('en'), Locale('pt')]) {
        final l10n = lookupAppLocalizations(locale);
        final longest = _titles
            .map((title) => title(l10n))
            .reduce((a, b) => b.length > a.length ? b : a);
        for (final scale in const [1.3, 2.0]) {
          for (final (title, actions) in [
            (longest, const <Widget>[]),
            (email, [TextButton(onPressed: () {}, child: Text(l10n.signOut))]),
          ]) {
            testWidgets(
              'given "$title" in ${locale.languageCode} at text scale $scale in a phone window, when drawn, then it is not clipped by the toolbar, and is cut only with its whole text as a tooltip and a label',
              (tester) async {
                tester.platformDispatcher.textScaleFactorTestValue = scale;
                addTearDown(
                  tester.platformDispatcher.clearTextScaleFactorTestValue,
                );
                final handle = tester.ensureSemantics();
                final errors = await _errorsDuring(
                  () => _pump(
                    tester,
                    const Size(360, 760),
                    locale: locale,
                    theme: _realMetricsTheme(),
                    _workspace(title: title, actions: actions),
                  ),
                );

                expect(errors, isEmpty);
                final drawn = _inAppBar(find.text(title));
                expect(drawn, findsOneWidget);
                final bar = tester.getRect(find.byType(AppBar));
                final box = tester.getRect(drawn);
                expect(box.top, greaterThanOrEqualTo(bar.top));
                expect(box.bottom, lessThanOrEqualTo(bar.bottom));
                expect(box.right, lessThanOrEqualTo(bar.right));
                if (_isCut(tester, drawn)) {
                  expect(find.byTooltip(title), findsOneWidget);
                  expect(find.bySemanticsLabel(title), findsOneWidget);
                }
                handle.dispose();
              },
            );
          }
        }
      }
    });

    testWidgets(
      'given a subtitle, when drawn, then it is the first line under the toolbar, on the keyline, in the muted tone, above the content',
      (tester) async {
        for (final size in const [Size(360, 760), Size(1440, 900)]) {
          await _pump(
            tester,
            size,
            const ResponsivePage(
              title: 'Settings',
              subtitle: 'Alpha Studio',
              children: [Text('Body', key: _body)],
            ),
          );

          final subtitle = tester.getRect(find.text('Alpha Studio'));
          final bar = tester.getRect(find.byType(AppBar));
          final body = tester.getRect(find.byKey(_body));
          expect(_inAppBar(find.text('Alpha Studio')), findsNothing);
          expect(subtitle.left, tester.getTopLeft(find.text('Settings')).dx);
          expect(subtitle.left, body.left);
          expect(subtitle.top - bar.bottom, closeTo(0, 0.5), reason: '$size');
          expect(body.top, greaterThan(subtitle.bottom));
          final style = tester.widget<Text>(find.text('Alpha Studio')).style;
          expect(
            style?.color,
            BifrostColors.of(tester.element(find.byKey(_body))).muted,
          );
        }
      },
    );

    for (final locale in const [Locale('en'), Locale('pt')]) {
      for (final size in const [
        Size(360, 760),
        Size(768, 1024),
        Size(840, 900),
      ]) {
        testWidgets(
          'given every page title in ${locale.languageCode}, when drawn in a ${size.width.round()} window, then none is cut',
          (tester) async {
            final l10n = lookupAppLocalizations(locale);
            for (final title in _titles) {
              final text = title(l10n);
              await _pump(
                tester,
                size,
                locale: locale,
                theme: _realMetricsTheme(),
                _workspace(title: text),
              );

              final drawn = _inAppBar(find.text(text));
              expect(drawn, findsOneWidget, reason: text);
              expect(_isCut(tester, drawn), isFalse, reason: text);
              // Not clipped by the toolbar either.
              final bar = tester.getRect(find.byType(AppBar));
              final box = tester.getRect(drawn);
              expect(box.top, greaterThanOrEqualTo(bar.top), reason: text);
              expect(box.bottom, lessThanOrEqualTo(bar.bottom), reason: text);
            }
          },
        );
      }
    }
  });

  group('a focused page', () {
    testWidgets(
      'given a desktop window, when drawn, then one centred column at most a form wide holds the mark, the name and the title on a panel, with no toolbar',
      (tester) async {
        await _pump(tester, const Size(1280, 900), _focused());

        expect(find.byType(AppBar), findsNothing);
        expect(find.byType(Scaffold), findsOneWidget);
        final mark = find.byWidgetPredicate(
          (w) =>
              w is Image &&
              w.image is AssetImage &&
              (w.image as AssetImage).assetName == 'assets/brand/mark.png',
        );
        expect(mark, findsOneWidget);
        expect(tester.getSize(mark), const Size(32, 32));
        expect(find.text('Moneta'), findsOneWidget);
        expect(find.byType(ThemeModeButton), findsOneWidget);
        expect(find.text('Checkout'), findsOneWidget);

        final panel = tester.getRect(find.byType(BifrostPanel));
        expect(panel.width, lessThanOrEqualTo(BifrostSizes.formMax));
        expect(panel.center.dx, 640);
        // The mark, the title and the content on one keyline.
        expect(
          tester.getTopLeft(mark).dx,
          tester.getTopLeft(find.text('Checkout')).dx,
        );
        expect(
          tester.getTopLeft(find.byKey(_body)).dx,
          tester.getTopLeft(find.text('Checkout')).dx,
        );
        expect(
          tester.getTopLeft(find.text('Checkout')).dy,
          greaterThan(panel.top),
        );
        expect(tester.getBottomLeft(mark).dy, lessThan(panel.top));
      },
    );

    testWidgets(
      'given a page that reads from a desktop window, when drawn, then its column is reading wide, and form wide in a tablet',
      (tester) async {
        await _pump(
          tester,
          const Size(1440, 900),
          _focused(width: PageWidth.reading),
        );
        expect(
          tester.getSize(find.byType(BifrostPanel)).width,
          BifrostSizes.readingMax,
        );

        await _pump(
          tester,
          const Size(768, 1024),
          _focused(width: PageWidth.reading),
        );
        expect(
          tester.getSize(find.byType(BifrostPanel)).width,
          BifrostSizes.formMax,
        );
      },
    );

    testWidgets(
      'given a phone window, when drawn, then the content is edge to edge at the compact inset',
      (tester) async {
        await _pump(tester, const Size(360, 760), _focused());

        expect(find.byType(Scaffold), findsOneWidget);
        expect(tester.getTopLeft(find.byKey(_body)).dx, 16);
        expect(tester.getTopLeft(find.text('Checkout')).dx, 16);
        final panel = tester.getRect(find.byType(BifrostPanel));
        expect(panel.left, 0);
        expect(panel.width, 360);
      },
    );

    for (final locale in const [Locale('en'), Locale('pt')]) {
      testWidgets(
        'given a phone window in ${locale.languageCode} and the language switch, when drawn, then nothing overflows and the switch has its own row under the top row',
        (tester) async {
          final errors = await _errorsDuring(
            () => _pump(
              tester,
              const Size(360, 760),
              locale: locale,
              _focused(actions: const [LanguageSwitch()]),
            ),
          );

          expect(errors, isEmpty);
          final name = tester.getRect(find.text('Moneta'));
          final theme = tester.getRect(find.byType(ThemeModeButton));
          final language = tester.getRect(find.byType(LanguageSwitch));
          expect(theme.center.dy, closeTo(name.center.dy, 0.5));
          expect(language.top, greaterThanOrEqualTo(theme.bottom));
          expect(language.right, 360 - 16);
        },
      );
    }

    testWidgets(
      'given a tablet window and the language switch, when drawn, then the switch sits in the top row before the theme button',
      (tester) async {
        await _pump(
          tester,
          const Size(768, 1024),
          _focused(actions: const [LanguageSwitch()]),
        );

        final theme = tester.getRect(find.byType(ThemeModeButton));
        final language = tester.getRect(find.byType(LanguageSwitch));
        expect(language.center.dy, closeTo(theme.center.dy, 0.5));
        expect(language.right, lessThanOrEqualTo(theme.left));
      },
    );

    testWidgets(
      'given a page that shows a snack bar, when it shows, then it shows once',
      (tester) async {
        await _pump(tester, const Size(1280, 900), _focused());

        ScaffoldMessenger.of(tester.element(find.byKey(_body)))
            .showSnackBar(const SnackBar(content: Text('Saved')));
        await tester.pumpAndSettle();

        expect(find.text('Saved'), findsOneWidget);
      },
    );

    testWidgets(
      'given a title, when drawn, then assistive technology reads it as the heading',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(tester, const Size(1280, 900), _focused());

        expect(
          tester.getSemantics(find.text('Checkout')).flagsCollection.isHeader,
          isTrue,
        );
        handle.dispose();
      },
    );

    for (final width in const [1440.0, 1032.0]) {
      testWidgets(
        'given a page with an aside in a window ${width.round()} wide, when drawn, then the aside is beside the content, top-aligned with the title, and the content is a form wide',
        (tester) async {
          await _pump(tester, Size(width, 900), _focused(aside: true));

          final title = tester.getRect(find.text('Checkout'));
          final body = tester.getRect(find.byKey(_column));
          final aside = tester.getRect(find.byKey(_aside));
          final panel = tester.getRect(find.byType(BifrostPanel));
          expect(aside.left, greaterThan(body.right));
          expect(aside.top, title.top);
          expect(body.left, title.left);
          expect(body.width, BifrostSizes.formMax);
          expect(aside.right, panel.right - BifrostSizes.pageInsetExpanded);
          expect(aside.width, greaterThanOrEqualTo(BifrostSizes.sidebar));
          expect(panel.width, lessThanOrEqualTo(BifrostSizes.readingMax));
        },
      );
    }

    for (final width in const [1031.0, 840.0]) {
      testWidgets(
        'given a page with an aside in a window ${width.round()} wide, too narrow for a form beside it, when drawn, then the page is a form wide and the aside is above the content',
        (tester) async {
          await _pump(tester, Size(width, 900), _focused(aside: true));

          final body = tester.getRect(find.byKey(_column));
          final aside = tester.getRect(find.byKey(_aside));
          expect(
            tester.getSize(find.byType(BifrostPanel)).width,
            BifrostSizes.formMax,
          );
          expect(body.top, greaterThan(aside.bottom));
          expect(aside.width, body.width);
        },
      );
    }

    testWidgets(
      'given a page with an aside, when the window crosses the width that splits it, then what the content holds keeps its state',
      (tester) async {
        await _pump(
          tester,
          const Size(1440, 900),
          const ResponsivePage(
            kind: PageKind.focused,
            title: 'Checkout',
            aside: SizedBox(key: _aside, height: 200),
            children: [TextField(key: _body)],
          ),
        );
        await tester.enterText(find.byKey(_body), 'typed');
        final state = tester.state(find.byKey(_body));

        tester.view.physicalSize = const Size(768, 1024);
        await tester.pumpAndSettle();
        final narrow = tester.state(find.byKey(_body));
        tester.view.physicalSize = const Size(1440, 900);
        await tester.pumpAndSettle();

        expect(narrow, same(state));
        expect(tester.state(find.byKey(_body)), same(state));
        expect(find.text('typed'), findsOneWidget);
      },
    );

    testWidgets(
      'given a page in a phone window, when the phone turns to landscape and back, then nothing between the page and its content is built anew',
      (tester) async {
        const field = Key('field');
        await _pump(
          tester,
          const Size(360, 760),
          const ResponsivePage(
            kind: PageKind.focused,
            title: 'Checkout',
            aside: SizedBox(key: _aside, height: 200),
            children: [TextField(key: field)],
          ),
        );
        await tester.enterText(find.byKey(field), 'typed');
        final state = tester.state(find.byKey(field));
        // Every box from the content up to the page's scaffold: one built anew, such as a panel that changes its kind
        // of surface, would put a payment company's frame (a page element of its own) somewhere else in the page.
        List<RenderObject> boxes() {
          final scaffold = tester.renderObject(find.byType(Scaffold));
          final chain = <RenderObject>[];
          RenderObject? box = tester.renderObject(find.byKey(field));
          while (box != null && box != scaffold) {
            chain.add(box);
            box = box.parent;
          }
          return chain;
        }

        final before = boxes();

        for (final size in const [
          Size(760, 360),
          Size(1440, 900),
          Size(360, 760),
        ]) {
          tester.view.physicalSize = size;
          await tester.pumpAndSettle();

          expect(tester.state(find.byKey(field)), same(state), reason: '$size');
          expect(find.text('typed'), findsOneWidget, reason: '$size');
          final after = boxes();
          // In two columns the window's class is wider: only what it sets changes, not what holds the content.
          expect(after.length, before.length, reason: '$size');
          for (var i = 0; i < before.length; i++) {
            expect(after[i], same(before[i]), reason: '$size, box $i');
          }
        }
      },
    );

    testWidgets(
      'given a page with an aside in two columns, when a screen reader goes through it, then it reads the title, then the aside, then the content, as on a phone',
      (tester) async {
        final handle = tester.ensureSemantics();
        await _pump(
          tester,
          const Size(1440, 900),
          const ResponsivePage(
            kind: PageKind.focused,
            title: 'Checkout',
            // The aside's text lower on the page than the content's first line.
            aside: Padding(
              padding: EdgeInsets.only(top: 160),
              child: Text('Summary'),
            ),
            children: [Text('Email'), Text('Card')],
          ),
        );

        final order = [
          for (final node in tester.semantics.simulatedAccessibilityTraversal())
            node.label,
        ];
        final read = [
          for (final label in ['Checkout', 'Summary', 'Email', 'Card'])
            order.indexOf(label),
        ];
        expect(read, everyElement(greaterThanOrEqualTo(0)), reason: '$order');
        expect(read, orderedEquals([...read]..sort()), reason: '$order');
        handle.dispose();
      },
    );

    testWidgets(
      'given a page with an aside in a wide window, when drawn, then the content is a form wide',
      (tester) async {
        await _pump(tester, const Size(1440, 900), _focused(aside: true));

        expect(tester.getSize(find.byKey(_column)).width, BifrostSizes.formMax);
      },
    );

    for (final size in const [Size(768, 1024), Size(360, 760)]) {
      testWidgets(
        'given a page with an aside in a window ${size.width.round()} wide, when drawn, then the aside is under the title and above the content, as wide as it',
        (tester) async {
          await _pump(tester, size, _focused(aside: true));

          final title = tester.getRect(find.text('Checkout'));
          final body = tester.getRect(find.byKey(_column));
          final aside = tester.getRect(find.byKey(_aside));
          expect(aside.top, greaterThan(title.bottom));
          expect(body.top, greaterThan(aside.bottom));
          expect(aside.left, body.left);
          expect(aside.width, body.width);
        },
      );
    }

    testWidgets(
      'given a state without a title, when drawn, then the panel starts with the content',
      (tester) async {
        await _pump(tester, const Size(1280, 900), _focused(title: null));

        expect(find.text('Checkout'), findsNothing);
        expect(find.byKey(_body), findsOneWidget);
      },
    );
  });
}
