// The public home page's one script (IR-28).
//
// tool/build_static_pages.dart copies this file into the web build as /static-pages/home.js, and the page loads it in
// its <head>, without defer, so it runs before the page is drawn. It does three things, all through the browser's
// localStorage, and the page stays as it is when storage is refused (a privacy setting) or anything else fails:
//
// 1. A browser signed in to the app goes to the app's home, /home. The app keeps its session under the entry below
//    (flutter_secure_storage's web entry for SecureSessionStore's key; a test keeps the two in step). Only whether it
//    exists is read: its value is encrypted, and this does not read it. An expired one is forgotten by the app when it
//    starts, so its visitor comes back here.
// 2. The language picked in the app (shared_preferences' entry for languageKey, a JSON string: "pt" or "en") wins over
//    the browser's: when the address has no ?lang= and that entry names the other language, the page is replaced by
//    the one in that language.
// 3. The language switch's links record the choice in that same entry before they are followed, so the app opens in
//    it after signing in.
(function () {
  'use strict';

  var sessionEntry = 'FlutterSecureStorage.moneta.session';
  var languageEntry = 'moneta.language';

  function storage() {
    try {
      return window.localStorage;
    } catch (e) {
      return null;
    }
  }

  var store = storage();
  if (store === null) {
    return;
  }

  try {
    if (store.getItem(sessionEntry) !== null) {
      window.location.replace('/home');
      return;
    }
  } catch (e) {
    // The page stays.
  }

  var pageIsPortuguese = document.documentElement.lang.toLowerCase().indexOf('pt') === 0;

  try {
    if (!/[?&]lang=/.test(window.location.search)) {
      var chosen = JSON.parse(store.getItem(languageEntry) || 'null');
      if (chosen === 'pt' && !pageIsPortuguese) {
        window.location.replace('/?lang=pt-br');
        return;
      }
      if (chosen === 'en' && pageIsPortuguese) {
        window.location.replace('/?lang=en');
        return;
      }
    }
  } catch (e) {
    // An entry that isn't JSON, or storage refused: the page stays.
  }

  document.addEventListener('click', function (event) {
    var link = event.target instanceof Element ? event.target.closest('a[data-language]') : null;
    if (link === null) {
      return;
    }
    try {
      store.setItem(languageEntry, JSON.stringify(link.getAttribute('data-language')));
    } catch (e) {
      // The link is still followed; only the app won't know the choice.
    }
  });
})();
