import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';

// When you are running the app on a physical device, you need to set the
// server URL to the IP address of your computer. You can find the IP
// address by running `ipconfig` on Windows or `ifconfig` on Mac/Linux.
//
// You can set the variable when running or building your app like this:
// E.g. `flutter run --dart-define=SERVER_URL=https://api.example.com/`.
//
// Otherwise, the server URL is fetched from the assets/config.json file or
// defaults to http://$localhost:8080/ if not found.
//
// A release build for a phone needs neither: it talks to production
// ([productionServerUrl]), so `flutter build appbundle` with no flags is the
// build for Google Play. The web is left alone because the server that serves
// it also answers `assets/config.json` with its own address.
final serverUrl = _phoneRelease
    ? Future.value(productionServerUrl)
    : getServerUrl();

/// The API in production.
const productionServerUrl = 'https://api.santos.nhf.com.ar/';

/// The web OAuth client of the production Google Cloud project. Not a secret:
/// it ships inside the web app too. On Android it is the `serverClientId`.
const productionGoogleWebClientId =
    '1037917215842-6nf0t101ncfmvv78651t3ubdod1rejvq.apps.googleusercontent.com';

/// A release build for Android or iOS with no `SERVER_URL` of its own.
const _phoneRelease =
    kReleaseMode && !kIsWeb && !bool.hasEnvironment('SERVER_URL');

/// Sets up a global client object that can be used to talk to the server from
/// anywhere in our app. The client is generated from your server code
/// and is set up to connect to a Serverpod running on a local server on
/// the default port. You will need to modify this to connect to staging or
/// production servers.
/// In a larger app, you may want to use the dependency injection of your choice
/// instead of using a global client object. This is just a simple example.
late final Client client;

/// Web OAuth client id from Google Cloud Console. Empty disables Google
/// sign-in on the client. The server also needs `googleClientSecret` in
/// config/passwords.yaml and the `GoogleIdpEndpoint` (see ROADMAP.md).
///
/// A phone release build defaults to production's, like the server URL; in
/// development it stays empty, so Google sign-in is off unless asked for.
const googleWebClientId = String.fromEnvironment(
  'GOOGLE_WEB_CLIENT_ID',
  defaultValue: _phoneRelease ? productionGoogleWebClientId : '',
);

/// Where Google redirects after signing in on the web: the Serverpod web
/// server serves `/auth/callback`.
const googleRedirectUri = String.fromEnvironment(
  'GOOGLE_REDIRECT_URI',
  defaultValue: 'http://localhost:8082/auth/callback',
);

Future<void> initializeClient() async {
  client = Client(await serverUrl)
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
  unawaited(client.auth.initialize());
  if (googleWebClientId.isNotEmpty) {
    if (kIsWeb) {
      client.auth.initializeGoogleSignIn(
        clientId: googleWebClientId,
        redirectUri: googleRedirectUri,
      );
    } else {
      client.auth.initializeGoogleSignIn(serverClientId: googleWebClientId);
    }
  }
}
