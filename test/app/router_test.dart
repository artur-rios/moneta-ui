import 'package:flutter_test/flutter_test.dart';
import 'package:moneta_ui/app/router.dart';
import 'package:moneta_ui/shared/session/session.dart';

import '../support/fake_api.dart';

void main() {
  final platform = Uri.parse('/platform/seller-invitations');

  test('given nobody signed in, when a platform page is opened, then sign-in is asked first and returns there', () {
    final target = redirectFor(null, platform);

    expect(
      target,
      '/sign-in?from=${Uri.encodeQueryComponent('/platform/seller-invitations')}',
    );
  });

  test('given a member, when a platform page is opened, then they are sent to /home', () {
    expect(
      redirectFor(testSession(role: SessionRole.member), platform),
      '/home',
    );
  });

  test(
    'given the platform admin, when a platform page is opened, then it opens',
    () {
      expect(redirectFor(testSession(), platform), isNull);
    },
  );

  test('given the platform admin signing in, when no page was asked for, then the seller invitations open', () {
    expect(
      redirectFor(testSession(), Uri.parse('/sign-in')),
      '/platform/seller-invitations',
    );
  });

  test('given a member signing in, when no page was asked for, then the app home at /home opens', () {
    expect(
      redirectFor(testSession(role: SessionRole.member), Uri.parse('/sign-in')),
      '/home',
    );
  });

  test('given a signed-in session, when sign-in names the page to return to, then it returns there', () {
    expect(
      redirectFor(testSession(), Uri.parse('/sign-in?from=%2Fplatform%2Fx')),
      '/platform/x',
    );
  });

  test('given a signed-in session, when sign-in names another site to return to, then it is ignored', () {
    expect(
      redirectFor(
        testSession(role: SessionRole.member),
        Uri.parse('/sign-in?from=%2F%2Fevil.example'),
      ),
      '/home',
    );
  });

  test(
    'given nobody signed in, when / is opened, then it is not redirected',
    () {
      expect(redirectFor(null, Uri.parse('/')), isNull);
    },
  );

  test('given a signed-in member, when / is opened, then the app home at /home opens', () {
    expect(
      redirectFor(testSession(role: SessionRole.member), Uri.parse('/')),
      '/home',
    );
  });

  test('given nobody signed in, when /home is opened, then it is not redirected to sign-in', () {
    expect(redirectFor(null, Uri.parse('/home')), isNull);
  });

  test(
    'given nobody signed in, when an invitation link is opened, then it opens',
    () {
      expect(redirectFor(null, Uri.parse('/invitations/abc')), isNull);
    },
  );

  test('given nobody signed in, when a seller area is opened, then sign-in is asked first and returns there', () {
    expect(
      redirectFor(null, Uri.parse('/sellers/s-1')),
      '/sign-in?from=${Uri.encodeQueryComponent('/sellers/s-1')}',
    );
  });

  test('given a member, when their seller area is opened, then it opens', () {
    expect(
      redirectFor(
        testSession(role: SessionRole.member),
        Uri.parse('/sellers/s-1'),
      ),
      isNull,
    );
  });

  test('given someone signing in from an invitation, when signed in, then they return to it', () {
    expect(
      redirectFor(
        testSession(role: SessionRole.member),
        Uri.parse('/sign-in?from=%2Finvitations%2Fabc'),
      ),
      '/invitations/abc',
    );
  });
}
