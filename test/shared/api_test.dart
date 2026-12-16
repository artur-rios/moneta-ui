import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/config.dart';
import 'package:moneta_ui/shared/api.dart';
import 'package:moneta_ui/shared/session/customer_session_controller.dart';
import 'package:moneta_ui/shared/session/session_controller.dart';

import '../support/fake_api.dart';

void main() {
  test('given the configured address, when the client is built, then it calls that address', () {
    final container = ProviderContainer(
      overrides: [
        appConfigProvider.overrideWithValue(
          const AppConfig(apiUrl: 'https://api.example'),
        ),
      ],
    );
    addTearDown(container.dispose);

    final Dio dio = container.read(dioProvider);

    expect(dio.options.baseUrl, 'https://api.example');
    expect(dio.options.followRedirects, isFalse);
  });

  test('given no build setting, when the config is read, then the local API is used', () {
    expect(AppConfig.fromEnvironment().apiUrl, 'http://localhost:8080');
  });

  group('the session', () {
    late FakeApi api;
    late ProviderContainer container;

    void open({MemorySessionStore? store}) {
      api = FakeApi();
      container = ProviderContainer(
        overrides: fakeApiOverrides(api, store: store, session: store?.session),
      );
      addTearDown(container.dispose);
    }

    test('given a signed-in session, when the API is called, then its token is sent', () async {
      open(store: MemorySessionStore(testSession()));
      api.on('GET /x', const FakeResponse(200));

      await container.read(dioProvider).get<Object?>('/x');

      expect(api.requests.single.headers['Authorization'], 'Bearer token-1');
    });

    test(
      'given nobody signed in, when the API is called, then no token is sent',
      () async {
        open();
        api.on('GET /x', const FakeResponse(200));

        await container.read(dioProvider).get<Object?>('/x');

        expect(
          api.requests.single.headers.containsKey('Authorization'),
          isFalse,
        );
      },
    );

    test('given a signed-in session, when the API refuses its token, then the session ends', () async {
      final store = MemorySessionStore(testSession());
      open(store: store);
      api.on('GET /x', const FakeResponse(401));

      await expectLater(
        container.read(dioProvider).get<Object?>('/x'),
        throwsA(isA<Object>()),
      );
      await Future<void>.delayed(Duration.zero);

      expect(container.read(sessionProvider), isNull);
      expect(store.session, isNull);
    });

    test('given a failed call, when its failure is read, then the status and errors come out', () async {
      open();
      api.on(
        'GET /x',
        FakeResponse(409, envelope(null, errors: ['Already open.'])),
      );

      final failure = await container
          .read(dioProvider)
          .get<Object?>('/x')
          .then<ApiFailure?>((_) => null, onError: ApiFailure.from);

      expect(failure?.status, 409);
      expect(failure?.has('Already open.'), isTrue);
    });

    test(
      'given no answer at all, when its failure is read, then the status is 0',
      () {
        expect(ApiFailure.from(StateError('offline')).status, 0);
      },
    );
  });

  group('the customer session', () {
    late FakeApi api;
    late ProviderContainer container;

    void open({
      MemorySessionStore? store,
      MemoryCustomerSessionStore? customers,
    }) {
      api = FakeApi();
      container = ProviderContainer(
        overrides: fakeApiOverrides(
          api,
          store: store,
          session: store?.session,
          customerStore: customers,
        ),
      );
      addTearDown(container.dispose);
    }

    test('given a customer session, when the customer area is called, then its token is sent, not a member\'s', () async {
      open(
        store: MemorySessionStore(testSession()),
        customers: MemoryCustomerSessionStore(testCustomerSession()),
      );
      api.on('GET /api/customer-area/subscriptions', const FakeResponse(200));

      await container
          .read(dioProvider)
          .get<Object?>('/api/customer-area/subscriptions');

      expect(
        api.requests.single.headers['Authorization'],
        'Bearer customer-token-1',
      );
    });

    test('given only a customer session, when another page of the API is called, then no token is sent', () async {
      open(customers: MemoryCustomerSessionStore(testCustomerSession()));
      api.on('GET /api/me', const FakeResponse(200));

      await container.read(dioProvider).get<Object?>('/api/me');

      expect(api.requests.single.headers.containsKey('Authorization'), isFalse);
    });

    test('given both sessions, when the customer area refuses its token, then only the customer session ends', () async {
      final store = MemorySessionStore(testSession());
      final customers = MemoryCustomerSessionStore(testCustomerSession());
      open(store: store, customers: customers);
      api.on('GET /api/customer-area/subscriptions', const FakeResponse(401));

      await expectLater(
        container
            .read(dioProvider)
            .get<Object?>('/api/customer-area/subscriptions'),
        throwsA(isA<Object>()),
      );
      await Future<void>.delayed(Duration.zero);

      expect(container.read(customerSessionProvider), isNull);
      expect(customers.session, isNull);
      expect(container.read(sessionProvider), isNotNull);
    });
  });
}
