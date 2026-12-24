import 'package:flutter_test/flutter_test.dart';
import 'package:hatly/app/config/router.dart';

void main() {
  group('RouterNotifier.evaluateRedirect Unit Tests', () {
    test('stays on /splash while preloading', () {
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: false,
          location: '/splash',
          isApprovedMember: false,
          isInitialDataLoaded: false,
        ),
        isNull,
      );
    });

    test('does not redirect to /login while auth is still resolving on cold start', () {
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: false,
          isAuthResolved: false,
          location: '/',
          isApprovedMember: false,
          isInitialDataLoaded: false,
        ),
        isNull,
      );
    });

    test('redirects unauthenticated users to /login', () {
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: false,
          location: '/',
          isApprovedMember: false,
          isInitialDataLoaded: false,
        ),
        equals('/login'),
      );
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: false,
          location: '/login',
          isApprovedMember: false,
          isInitialDataLoaded: false,
        ),
        isNull,
      );
    });

    test('redirects logged-in user on /login to /splash', () {
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: true,
          location: '/login',
          isApprovedMember: false,
          isInitialDataLoaded: false,
        ),
        equals('/splash'),
      );
    });

    test('redirects approved member on /household-setup to /', () {
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: true,
          location: '/household-setup',
          isApprovedMember: true,
          isInitialDataLoaded: true,
        ),
        equals('/'),
      );
    });

    test('redirects unapproved or rejected user away from protected routes to /household-setup', () {
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: true,
          location: '/',
          isApprovedMember: false,
          isInitialDataLoaded: true,
        ),
        equals('/household-setup'),
      );
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: true,
          location: '/shopping-list/abc',
          isApprovedMember: false,
          isInitialDataLoaded: true,
        ),
        equals('/household-setup'),
      );
      expect(
        RouterNotifier.evaluateRedirect(
          isLoggedIn: true,
          location: '/household-setup',
          isApprovedMember: false,
          isInitialDataLoaded: true,
        ),
        isNull,
      );
    });
  });
}
