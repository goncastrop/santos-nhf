import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:saints_nhf_client/saints_nhf_client.dart';

import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';

import '../client.dart';
import '../notifications.dart';
import '../utils/feast.dart';
import 'local_cache.dart';

/// Catalog, collection, games and social data of the signed-in user.
class AppState extends ChangeNotifier {
  List<SaintInfo>? catalog;
  CollectionOverview? overview;
  AdminAccess? access;
  MyProfile? profile;
  DailyQuiz? quiz;
  List<PatchNoteEntry>? patchNotes;
  List<DuelSummary>? duels;

  /// Physical prizes the player won in the live trivia.
  MyPrizes? prizes;

  /// The saints that accompany the player, one per year.
  PatronStatus? patrons;

  /// The kinds of notification the player turned off. Null where the phone
  /// has no notifications (the web) or before it loads.
  PushPreferences? pushPreferences;
  Object? error;
  bool loading = false;

  /// True when the data on screen comes from the device cache because the
  /// server could not be reached.
  bool offline = false;

  /// When the cached data was saved, shown in the offline banner.
  DateTime? cachedAt;

  final _cache = LocalCache();

  /// Argentina calendar day the data on screen belongs to. The daily card and
  /// the daily question are per day, so a rollover invalidates both.
  String get day => _day;
  String _day = todayKey();
  Timer? _dayTimer;

  /// Starts watching for the day rollover. Safe to call more than once.
  void watchDayChange() {
    _dayTimer?.cancel();
    final wait =
        nextArgentinaMidnight().difference(nowInArgentina()) +
        const Duration(seconds: 2);
    _dayTimer = Timer(wait, () {
      checkDayChange();
      watchDayChange();
    });
  }

  /// Reloads when the calendar day moved on. Called by the timer and whenever
  /// the app comes back to the foreground, since timers do not fire reliably
  /// while a tab is asleep.
  void checkDayChange() {
    final today = todayKey();
    if (today == _day) return;
    _day = today;
    quiz = null;
    notifyListeners();
    unawaited(loadAll());
  }

  @override
  void dispose() {
    _dayTimer?.cancel();
    stopDuelStream();
    super.dispose();
  }

  StreamSubscription<List<DuelSummary>>? _duelStream;
  Timer? _duelRetry;

  /// Keeps [duels] current while the app is open, so the count of turns
  /// waiting moves as soon as a friend plays. Safe to call more than once.
  void startDuelStream() {
    if (!signedIn || _duelStream != null) return;
    _duelRetry?.cancel();
    _duelStream = client.duel.watchMine().listen(
      (list) {
        duels = list;
        notifyListeners();
      },
      onError: (_) => _retryDuelStream(),
      onDone: _retryDuelStream,
      cancelOnError: true,
    );
  }

  void stopDuelStream() {
    _duelRetry?.cancel();
    _duelRetry = null;
    unawaited(_duelStream?.cancel());
    _duelStream = null;
  }

  void _retryDuelStream() {
    _duelStream = null;
    _duelRetry?.cancel();
    _duelRetry = Timer(const Duration(seconds: 10), startDuelStream);
  }

  /// Starter cards granted on the last load, until the UI shows them.
  List<CollectedCard> pendingStarterCards = const [];

  /// Whether there is a signed-in user. Everything but the catalog needs one.
  bool get signedIn => client.auth.isAuthenticated;

  /// The signed-in user's id, to key what this device remembers per account.
  String? get userId => client.auth.authInfo?.authUserId.toString();

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope missing above this widget');
    return scope!.notifier!;
  }

  bool get isAdmin => access?.isAdmin ?? false;

  Set<int> get ownedIds =>
      overview?.cards.map((c) => c.saint.id).toSet() ?? const {};

  CollectedCard? cardFor(int saintId) =>
      overview?.cards.where((c) => c.saint.id == saintId).firstOrNull;

  /// Prizes the player can still claim.
  List<MyPrize> get prizesToClaim =>
      prizes?.prizes
          .where((p) => p.status == LivePrizeStatus.pending && !p.expired)
          .toList() ??
      const [];

  /// Duels waiting for the player's move.
  int get pendingTurns => duels?.where((d) => d.isMyTurn).length ?? 0;

  /// Published saints whose feast is today, whether owned or not.
  List<SaintInfo> saintsOfToday(DateTime today) =>
      catalog
          ?.where(
            (s) => s.feastMonth == today.month && s.feastDay == today.day,
          )
          .toList() ??
      const [];

  Future<void> loadAll() async {
    loading = true;
    error = null;
    notifyListeners();

    // Show the last known data right away; the network refreshes it below.
    if (catalog == null) {
      final cached = await _cache.load();
      if (cached != null) {
        catalog = cached.catalog;
        overview = signedIn ? cached.overview : null;
        profile = signedIn ? cached.profile : null;
        quiz = signedIn ? cached.quiz : null;
        // Only admins see the patch notes; an older snapshot may hold them.
        patchNotes = signedIn ? cached.patchNotes : null;
        patrons = signedIn ? cached.patrons : null;
        cachedAt = cached.savedAt;
        notifyListeners();
      }
    }

    try {
      if (!signedIn) {
        // Public mode: only the catalog.
        catalog = await client.saint.list();
        overview = null;
        access = null;
        profile = null;
        quiz = null;
        duels = null;
        prizes = null;
        patrons = null;
      } else {
        final results = await Future.wait<Object>([
          client.saint.list(),
          client.collection.overview(),
          client.adminAccess.myAccess(),
          client.friends.me(),
        ]);
        catalog = results[0] as List<SaintInfo>;
        final ov = results[1] as CollectionOverview;
        overview = ov;
        if (ov.newStarterCards.isNotEmpty) {
          pendingStarterCards = ov.newStarterCards;
        }
        access = results[2] as AdminAccess;
        profile = results[3] as MyProfile;
      }
      offline = false;
      error = null;
      unawaited(_persist());
    } catch (e) {
      if (catalog != null) {
        // Cached data is on screen: work offline instead of failing.
        offline = true;
      } else {
        error = e;
      }
    } finally {
      loading = false;
      notifyListeners();
    }
    if (offline) return;
    // Secondary data: failures here must not block the app.
    if (signedIn) {
      startDuelStream();
      unawaited(Notifications.instance.registerDevice());
      await Future.wait([
        refreshQuiz(),
        refreshPatchNotes(),
        refreshDuels(),
        refreshPrizes(),
        refreshPatrons(),
        refreshPushPreferences(),
      ]);
    } else {
      patchNotes = null;
    }
    unawaited(_persist());
  }

  /// Saves what the app would need to open without network.
  Future<void> _persist() async {
    final c = catalog;
    if (c == null) return;
    final now = DateTime.now().toUtc();
    cachedAt = now;
    await _cache.save(
      LocalSnapshot(
        catalog: c,
        overview: overview?.copyWith(newStarterCards: const []),
        profile: profile,
        quiz: quiz,
        patchNotes: patchNotes ?? const [],
        patrons: patrons,
        savedAt: now,
      ),
    );
  }

  Future<void> refreshCollection() async {
    overview = await client.collection.overview();
    offline = false;
    notifyListeners();
    unawaited(_persist());
    unawaited(syncDailyReminder());
  }

  bool pushTopicOn(PushTopic topic) =>
      !(pushPreferences?.muted.contains(topic) ?? false);

  Future<void> refreshPushPreferences() async {
    if (!Notifications.supported) return;
    try {
      pushPreferences = await client.push.preferences();
      notifyListeners();
    } catch (_) {}
    await syncDailyReminder();
  }

  /// Turns one kind of notification on or off for this player.
  Future<void> setPushTopic(PushTopic topic, bool enabled) async {
    pushPreferences = await client.push.setTopicEnabled(topic, enabled);
    notifyListeners();
    if (topic == PushTopic.dailyCard) await syncDailyReminder();
  }

  /// Keeps the reminder of the card of the day in step with the collection:
  /// moved to tomorrow once the card is claimed, gone when turned off.
  Future<void> syncDailyReminder() async {
    final ov = overview;
    if (!signedIn || ov == null) {
      await Notifications.instance.cancelDailyReminder();
      return;
    }
    await Notifications.instance.scheduleDailyReminder(
      canClaimToday: ov.canClaimToday,
      enabled: pushTopicOn(PushTopic.dailyCard),
    );
  }

  Future<void> refreshCatalog() async {
    catalog = await client.saint.list();
    notifyListeners();
    unawaited(_persist());
  }

  Future<void> refreshAccess() async {
    access = await client.adminAccess.myAccess();
    notifyListeners();
    // Becoming admin (or losing it) shows or hides the patch notes.
    unawaited(refreshPatchNotes());
  }

  Future<void> refreshProfile() async {
    profile = await client.friends.me();
    notifyListeners();
  }

  Future<void> refreshQuiz() async {
    try {
      quiz = await client.quiz.today();
      notifyListeners();
    } catch (_) {}
  }

  /// The patch notes are for admins only: the team checks there what
  /// changed. Players do not get them.
  Future<void> refreshPatchNotes() async {
    if (!isAdmin) {
      patchNotes = null;
      notifyListeners();
      return;
    }
    try {
      patchNotes = await client.saint.recentChanges();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> refreshPrizes() async {
    try {
      prizes = await client.livePrize.mine();
      notifyListeners();
    } catch (_) {}
  }

  Future<void> refreshPatrons() async {
    try {
      patrons = await client.patron.status();
      notifyListeners();
    } catch (_) {}
  }

  /// Receives this year's patron saint. It does not reload the collection
  /// when the card is new: the screen does it once the card has turned.
  Future<PatronResult> receivePatron() => _patron(client.patron.receive());

  /// Keeps last year's patron for another year.
  Future<PatronResult> keepPatron() => _patron(client.patron.keep());

  Future<PatronResult> _patron(Future<PatronResult> call) async {
    final result = await call;
    patrons = result.status;
    notifyListeners();
    unawaited(_persist());
    return result;
  }

  Future<void> claimPrize(int prizeId, String email) async {
    prizes = await client.livePrize.claim(prizeId, email);
    notifyListeners();
  }

  Future<void> refreshDuels() async {
    try {
      duels = await client.duel.myDuels();
      notifyListeners();
    } catch (_) {}
  }

  Future<DailyClaimResult> claimDaily() async {
    final result = await client.collection.claimDaily();
    await refreshCollection();
    return result;
  }

  Future<CollectedCard> redeem(String code) async {
    final card = await client.collection.redeem(code);
    await refreshCollection();
    return card;
  }

  Future<DailyQuiz> answerQuiz(int questionId, int index) async {
    final result = await client.quiz.answer(questionId, index);
    quiz = result;
    notifyListeners();
    unawaited(refreshProfile());
    return result;
  }

  void consumeStarterCards() {
    pendingStarterCards = const [];
    notifyListeners();
  }

  void reset() {
    stopDuelStream();
    unawaited(_cache.clear());
    offline = false;
    cachedAt = null;
    catalog = null;
    overview = null;
    access = null;
    profile = null;
    quiz = null;
    patchNotes = null;
    duels = null;
    prizes = null;
    patrons = null;
    pushPreferences = null;
    error = null;
    pendingStarterCards = const [];
    notifyListeners();
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);
}
