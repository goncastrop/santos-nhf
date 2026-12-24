import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'client.dart';
import 'screens/home_shell.dart';
import 'screens/play/duel_screen.dart';
import 'utils/app_paths.dart';
import 'state/local_cache.dart';

/// Firebase project of the app, passed when building, like the Google client
/// id. Without them push notifications stay off: the app is the same, it only
/// does not hear about duels while closed. No `google-services.json` is
/// needed, so nothing about the project lives in the repo.
const _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
const _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
const _firebaseProjectId = String.fromEnvironment('FIREBASE_PROJECT_ID');
const _firebaseSenderId = String.fromEnvironment('FIREBASE_SENDER_ID');

/// The app's navigator, so a tapped notification can open a duel from
/// outside any screen.
final navigatorKey = GlobalKey<NavigatorState>();

/// Notifications on the phone: the push ones about duels (Firebase) and the
/// daily card reminder, which is local and needs no server.
///
/// Only on Android for now. The web would need a service worker and a VAPID
/// key, and iOS the APNs key; until then [supported] is false there and the
/// app hides everything about notifications.
class Notifications {
  Notifications._();

  static final instance = Notifications._();

  /// Phones where the app can show notifications at all.
  static bool get supported =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  /// Whether push notifications from the server can arrive.
  static bool get pushConfigured =>
      supported &&
      _firebaseApiKey.isNotEmpty &&
      _firebaseAppId.isNotEmpty &&
      _firebaseProjectId.isNotEmpty &&
      _firebaseSenderId.isNotEmpty;

  static const duelChannel = AndroidNotificationChannel(
    'duelos',
    'Duelos',
    description: 'Desafíos, tu turno y los resultados de tus duelos.',
    importance: Importance.high,
  );

  static const dailyChannel = AndroidNotificationChannel(
    'carta_del_dia',
    'Carta del día',
    description: 'El recordatorio de que te espera la carta del día.',
  );

  /// The reminder has a fixed id: scheduling it again replaces it.
  static const _dailyReminderId = 1;

  /// What a tap on the reminder opens: the Hoy tab, where the card waits.
  static const _todayPayload = 'today';

  /// The game day is the Argentine one, so the reminder goes by that clock.
  static const _gameZone = 'America/Argentina/Buenos_Aires';
  static const reminderHour = 9;

  final _local = FlutterLocalNotificationsPlugin();
  final _cache = LocalCache();
  bool _started = false;
  bool _firebaseReady = false;
  String? _token;
  StreamSubscription<String>? _tokenRefresh;

  AndroidFlutterLocalNotificationsPlugin? get _android => _local
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  /// Sets everything up once, after the first frame. Opens the duel of a
  /// notification that launched the app.
  Future<void> start() async {
    if (!supported || _started) return;
    _started = true;
    try {
      tzdata.initializeTimeZones();
      await _local.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
        onDidReceiveNotificationResponse: _openLocal,
      );
      // The reminder of the card of the day launched the app.
      final launch = await _local.getNotificationAppLaunchDetails();
      final response = launch?.notificationResponse;
      if ((launch?.didNotificationLaunchApp ?? false) && response != null) {
        _openLocal(response);
      }
      await _android?.createNotificationChannel(duelChannel);
      await _android?.createNotificationChannel(dailyChannel);
      if (pushConfigured) {
        await Firebase.initializeApp(
          options: const FirebaseOptions(
            apiKey: _firebaseApiKey,
            appId: _firebaseAppId,
            projectId: _firebaseProjectId,
            messagingSenderId: _firebaseSenderId,
          ),
        );
        _firebaseReady = true;
        FirebaseMessaging.onMessageOpenedApp.listen(_open);
        final initial = await FirebaseMessaging.instance.getInitialMessage();
        if (initial != null) _open(initial);
      }
    } catch (e) {
      debugPrint('Notifications.start failed: $e');
    }
  }

  /// Whether the phone lets the app show notifications.
  Future<bool> allowed() async {
    if (!supported) return false;
    try {
      return await _android?.areNotificationsEnabled() ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Offers the notifications once per device, at a moment where they make
  /// sense (a duel waiting for an answer, the first card of the day), never
  /// on opening the app. First our own question with the reason, then the
  /// system's: Android stops asking after the second refusal, so a "no" to
  /// ours costs nothing and leaves the switch in Perfil for later.
  Future<void> offer(BuildContext context, {required String why}) async {
    if (!supported || !_started) return;
    if (await allowed()) return;
    if (await _cache.notificationsAsked()) return;
    await _cache.markNotificationsAsked();
    if (!context.mounted) return;
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Te avisamos?'),
        content: Text(
          '$why Podés cambiarlo cuando quieras en Perfil → Notificaciones.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Ahora no'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Sí, avisame'),
          ),
        ],
      ),
    );
    if (yes ?? false) await ask();
  }

  /// Asks for the permission now: when the player turns a switch on.
  Future<bool> ask() async {
    if (!supported) return false;
    try {
      final granted = await _android?.requestNotificationsPermission() ?? false;
      if (granted) await registerDevice();
      return granted;
    } catch (e) {
      debugPrint('Notifications.ask failed: $e');
      return false;
    }
  }

  /// Tells the server where to send this player's notifications. Called on
  /// sign-in and whenever Firebase rotates the token. Does nothing while
  /// notifications are not allowed: without permission they would not show.
  Future<void> registerDevice() async {
    if (!_firebaseReady || !client.auth.isAuthenticated) return;
    if (!await allowed()) return;
    try {
      final messaging = FirebaseMessaging.instance;
      // The registration token, and not the newer Installation ID
      // (`register` / `onRegistered`): the token is what the FCM HTTP v1
      // send API takes in `message.token`, which is what the server will use.
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      if (token == null) return;
      _token = token;
      await client.push.registerDevice(token, PushPlatform.android);
      // ignore: deprecated_member_use
      _tokenRefresh ??= messaging.onTokenRefresh.listen((fresh) async {
        _token = fresh;
        if (!client.auth.isAuthenticated) return;
        try {
          await client.push.registerDevice(fresh, PushPlatform.android);
        } catch (e) {
          debugPrint('Notifications token refresh failed: $e');
        }
      });
    } catch (e) {
      debugPrint('Notifications.registerDevice failed: $e');
    }
  }

  /// Before signing out: this phone should stop getting the player's
  /// notifications, and the reminder is for whoever is signed in. Never
  /// blocks the sign-out for long. After deleting the account the server has
  /// already forgotten the devices: [tellServer] false skips the call.
  Future<void> beforeSignOut({bool tellServer = true}) async {
    if (!supported) return;
    await cancelDailyReminder();
    final token = _token;
    _token = null;
    await _tokenRefresh?.cancel();
    _tokenRefresh = null;
    if (token == null || !tellServer) return;
    try {
      await client.push
          .unregisterDevice(token)
          .timeout(const Duration(seconds: 3));
    } catch (e) {
      debugPrint('Notifications.beforeSignOut failed: $e');
    }
  }

  /// Schedules the next reminder of the card of the day, at [reminderHour]
  /// Argentine time: today if the card is still waiting and it is early
  /// enough, otherwise tomorrow. Only one at a time and never repeating, so
  /// someone who stops opening the app gets one reminder and not one a day
  /// forever. The app calls this every time it loads the collection.
  Future<void> scheduleDailyReminder({
    required bool canClaimToday,
    required bool enabled,
  }) async {
    if (!supported || !_started) return;
    try {
      await cancelDailyReminder();
      if (!enabled || !await allowed()) return;
      final zone = tz.getLocation(_gameZone);
      final now = tz.TZDateTime.now(zone);
      var at = tz.TZDateTime(zone, now.year, now.month, now.day, reminderHour);
      if (!canClaimToday || !at.isAfter(now)) {
        at = tz.TZDateTime(
          zone,
          now.year,
          now.month,
          now.day + 1,
          reminderHour,
        );
      }
      await _local.zonedSchedule(
        id: _dailyReminderId,
        title: 'Te espera la carta del día',
        body: 'Entrá a ver qué santo te toca hoy.',
        scheduledDate: at,
        payload: _todayPayload,
        notificationDetails: NotificationDetails(
          android: AndroidNotificationDetails(
            dailyChannel.id,
            dailyChannel.name,
            channelDescription: dailyChannel.description,
            icon: 'ic_notification',
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (e) {
      debugPrint('Notifications.scheduleDailyReminder failed: $e');
    }
  }

  Future<void> cancelDailyReminder() async {
    if (!supported || !_started) return;
    try {
      await _local.cancel(id: _dailyReminderId);
    } catch (_) {}
  }

  /// Opens what a tapped local notification is about. The only one today is
  /// the reminder of the card of the day, which goes to Hoy. Reminders
  /// scheduled before the payload existed carry none: they go there too.
  void _openLocal(NotificationResponse response) {
    final payload = response.payload;
    if (payload != null && payload != _todayPayload) return;
    final navigator = navigatorKey.currentState;
    // Whatever was open on top (a saint, a duel) gives way to the tabs.
    navigator?.popUntil((route) => route.isFirst);
    HomeShell.showTab(HomeShell.todayTab);
  }

  /// Opens the duel a tapped notification is about.
  void _open(RemoteMessage message) {
    final duelId = int.tryParse(message.data['duelId'] ?? '');
    final navigator = navigatorKey.currentState;
    if (duelId == null || navigator == null) return;
    if (!client.auth.isAuthenticated) return;
    unawaited(
      navigator.push(
        MaterialPageRoute<void>(
          settings: RouteSettings(name: AppPaths.duel(duelId)),
          builder: (_) => DuelScreen(duelId: duelId),
        ),
      ),
    );
  }
}
