/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:saints_nhf_client/src/protocol/protocol.dart' as _ipd1p8hh;
import 'package:serverpod_client/serverpod_client.dart' as _isc;
import '../stats/cohort_stat.dart' as _i5op7geg;
import '../stats/daily_stat.dart' as _iclnemex;
import '../stats/saint_reads.dart' as _icqax35r;
import '../stats/stat_bucket.dart' as _ikewdxdf;

/// Snapshot of how the app is being used, for the admin metrics screen.
///
/// Nothing here is stored: it is computed from the tables the game already
/// writes. A player counts as active on a day when they left any trace that
/// day: a card, a question seen (daily question, duel, Litany), a Litany run,
/// a duel started, a live trivia answer, a redeemed code or a saint page read.
/// Days are calendar days in Argentina.
abstract class AppStats
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AppStats._({
    required this.generatedAt,
    required this.today,
    required this.totalPlayers,
    required this.starterOpened,
    required this.newToday,
    required this.new7d,
    required this.activeToday,
    required this.active7d,
    required this.active30d,
    required this.pushDevices,
    required this.days,
    required this.cohorts,
    required this.publishedSaints,
    required this.albumsComplete,
    required this.cardBuckets,
    required this.views30d,
    required this.youtube30d,
    required this.topSaints,
    required this.quizAnswered,
    required this.quizCorrect,
    required this.liveStreaks,
    required this.longestStreak,
    required this.duelsTotal,
    required this.duelsVsMachine,
    required this.duelsFinished,
    required this.duelsDeclined,
    required this.duelsStale,
    required this.litanyRuns,
    required this.litanyFinished,
    required this.litanyAverage,
    required this.litanyBest,
    required this.liveGames,
    required this.liveLastPlayers,
    required this.liveAveragePlayers,
    required this.friendships,
    required this.playersWithFriends,
    required this.redemptions,
    required this.redemptions7d,
  });

  factory AppStats({
    required DateTime generatedAt,
    required String today,
    required int totalPlayers,
    required int starterOpened,
    required int newToday,
    required int new7d,
    required int activeToday,
    required int active7d,
    required int active30d,
    required int pushDevices,
    required List<_iclnemex.DailyStat> days,
    required List<_i5op7geg.CohortStat> cohorts,
    required int publishedSaints,
    required int albumsComplete,
    required List<_ikewdxdf.StatBucket> cardBuckets,
    required int views30d,
    required int youtube30d,
    required List<_icqax35r.SaintReads> topSaints,
    required int quizAnswered,
    required int quizCorrect,
    required int liveStreaks,
    required int longestStreak,
    required int duelsTotal,
    required int duelsVsMachine,
    required int duelsFinished,
    required int duelsDeclined,
    required int duelsStale,
    required int litanyRuns,
    required int litanyFinished,
    required int litanyAverage,
    required int litanyBest,
    required int liveGames,
    required int liveLastPlayers,
    required int liveAveragePlayers,
    required int friendships,
    required int playersWithFriends,
    required int redemptions,
    required int redemptions7d,
  }) = _AppStatsImpl;

  factory AppStats.fromJson(Map<String, dynamic> jsonSerialization) {
    return AppStats(
      generatedAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['generatedAt'],
      ),
      today: jsonSerialization['today'] as String,
      totalPlayers: jsonSerialization['totalPlayers'] as int,
      starterOpened: jsonSerialization['starterOpened'] as int,
      newToday: jsonSerialization['newToday'] as int,
      new7d: jsonSerialization['new7d'] as int,
      activeToday: jsonSerialization['activeToday'] as int,
      active7d: jsonSerialization['active7d'] as int,
      active30d: jsonSerialization['active30d'] as int,
      pushDevices: jsonSerialization['pushDevices'] as int,
      days: _ipd1p8hh.Protocol().deserialize<List<_iclnemex.DailyStat>>(
        jsonSerialization['days'],
      ),
      cohorts: _ipd1p8hh.Protocol().deserialize<List<_i5op7geg.CohortStat>>(
        jsonSerialization['cohorts'],
      ),
      publishedSaints: jsonSerialization['publishedSaints'] as int,
      albumsComplete: jsonSerialization['albumsComplete'] as int,
      cardBuckets: _ipd1p8hh.Protocol().deserialize<List<_ikewdxdf.StatBucket>>(
        jsonSerialization['cardBuckets'],
      ),
      views30d: jsonSerialization['views30d'] as int,
      youtube30d: jsonSerialization['youtube30d'] as int,
      topSaints: _ipd1p8hh.Protocol().deserialize<List<_icqax35r.SaintReads>>(
        jsonSerialization['topSaints'],
      ),
      quizAnswered: jsonSerialization['quizAnswered'] as int,
      quizCorrect: jsonSerialization['quizCorrect'] as int,
      liveStreaks: jsonSerialization['liveStreaks'] as int,
      longestStreak: jsonSerialization['longestStreak'] as int,
      duelsTotal: jsonSerialization['duelsTotal'] as int,
      duelsVsMachine: jsonSerialization['duelsVsMachine'] as int,
      duelsFinished: jsonSerialization['duelsFinished'] as int,
      duelsDeclined: jsonSerialization['duelsDeclined'] as int,
      duelsStale: jsonSerialization['duelsStale'] as int,
      litanyRuns: jsonSerialization['litanyRuns'] as int,
      litanyFinished: jsonSerialization['litanyFinished'] as int,
      litanyAverage: jsonSerialization['litanyAverage'] as int,
      litanyBest: jsonSerialization['litanyBest'] as int,
      liveGames: jsonSerialization['liveGames'] as int,
      liveLastPlayers: jsonSerialization['liveLastPlayers'] as int,
      liveAveragePlayers: jsonSerialization['liveAveragePlayers'] as int,
      friendships: jsonSerialization['friendships'] as int,
      playersWithFriends: jsonSerialization['playersWithFriends'] as int,
      redemptions: jsonSerialization['redemptions'] as int,
      redemptions7d: jsonSerialization['redemptions7d'] as int,
    );
  }

  DateTime generatedAt;

  /// Argentina day the numbers are relative to, `yyyy-MM-dd`.
  String today;

  int totalPlayers;

  /// Players who opened the starter pack.
  int starterOpened;

  int newToday;

  int new7d;

  int activeToday;

  int active7d;

  int active30d;

  /// Phones registered for push notifications.
  int pushDevices;

  /// The last 30 days, oldest first.
  List<_iclnemex.DailyStat> days;

  /// Weekly sign-up cohorts, newest first.
  List<_i5op7geg.CohortStat> cohorts;

  int publishedSaints;

  int albumsComplete;

  /// Players by number of cards, in ranges.
  List<_ikewdxdf.StatBucket> cardBuckets;

  /// Saint pages read and YouTube taps in the last 30 days (see
  /// [SaintEvent] for what counts once).
  int views30d;

  int youtube30d;

  /// Most read saints in the last 30 days.
  List<_icqax35r.SaintReads> topSaints;

  int quizAnswered;

  int quizCorrect;

  /// Players whose daily question streak is still alive (right answer today
  /// or yesterday).
  int liveStreaks;

  int longestStreak;

  int duelsTotal;

  int duelsVsMachine;

  int duelsFinished;

  int duelsDeclined;

  /// Unfinished duels without a move for more than 7 days.
  int duelsStale;

  int litanyRuns;

  int litanyFinished;

  int litanyAverage;

  int litanyBest;

  int liveGames;

  /// Players in the most recent live trivia game.
  int liveLastPlayers;

  /// Average players per live trivia game.
  int liveAveragePlayers;

  int friendships;

  int playersWithFriends;

  int redemptions;

  int redemptions7d;

  /// Returns a shallow copy of this [AppStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AppStats copyWith({
    DateTime? generatedAt,
    String? today,
    int? totalPlayers,
    int? starterOpened,
    int? newToday,
    int? new7d,
    int? activeToday,
    int? active7d,
    int? active30d,
    int? pushDevices,
    List<_iclnemex.DailyStat>? days,
    List<_i5op7geg.CohortStat>? cohorts,
    int? publishedSaints,
    int? albumsComplete,
    List<_ikewdxdf.StatBucket>? cardBuckets,
    int? views30d,
    int? youtube30d,
    List<_icqax35r.SaintReads>? topSaints,
    int? quizAnswered,
    int? quizCorrect,
    int? liveStreaks,
    int? longestStreak,
    int? duelsTotal,
    int? duelsVsMachine,
    int? duelsFinished,
    int? duelsDeclined,
    int? duelsStale,
    int? litanyRuns,
    int? litanyFinished,
    int? litanyAverage,
    int? litanyBest,
    int? liveGames,
    int? liveLastPlayers,
    int? liveAveragePlayers,
    int? friendships,
    int? playersWithFriends,
    int? redemptions,
    int? redemptions7d,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AppStats',
      'generatedAt': generatedAt.toJson(),
      'today': today,
      'totalPlayers': totalPlayers,
      'starterOpened': starterOpened,
      'newToday': newToday,
      'new7d': new7d,
      'activeToday': activeToday,
      'active7d': active7d,
      'active30d': active30d,
      'pushDevices': pushDevices,
      'days': days.toJson(valueToJson: (v) => v.toJson()),
      'cohorts': cohorts.toJson(valueToJson: (v) => v.toJson()),
      'publishedSaints': publishedSaints,
      'albumsComplete': albumsComplete,
      'cardBuckets': cardBuckets.toJson(valueToJson: (v) => v.toJson()),
      'views30d': views30d,
      'youtube30d': youtube30d,
      'topSaints': topSaints.toJson(valueToJson: (v) => v.toJson()),
      'quizAnswered': quizAnswered,
      'quizCorrect': quizCorrect,
      'liveStreaks': liveStreaks,
      'longestStreak': longestStreak,
      'duelsTotal': duelsTotal,
      'duelsVsMachine': duelsVsMachine,
      'duelsFinished': duelsFinished,
      'duelsDeclined': duelsDeclined,
      'duelsStale': duelsStale,
      'litanyRuns': litanyRuns,
      'litanyFinished': litanyFinished,
      'litanyAverage': litanyAverage,
      'litanyBest': litanyBest,
      'liveGames': liveGames,
      'liveLastPlayers': liveLastPlayers,
      'liveAveragePlayers': liveAveragePlayers,
      'friendships': friendships,
      'playersWithFriends': playersWithFriends,
      'redemptions': redemptions,
      'redemptions7d': redemptions7d,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AppStats',
      'generatedAt': generatedAt.toJson(),
      'today': today,
      'totalPlayers': totalPlayers,
      'starterOpened': starterOpened,
      'newToday': newToday,
      'new7d': new7d,
      'activeToday': activeToday,
      'active7d': active7d,
      'active30d': active30d,
      'pushDevices': pushDevices,
      'days': days.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'cohorts': cohorts.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'publishedSaints': publishedSaints,
      'albumsComplete': albumsComplete,
      'cardBuckets': cardBuckets.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'views30d': views30d,
      'youtube30d': youtube30d,
      'topSaints': topSaints.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'quizAnswered': quizAnswered,
      'quizCorrect': quizCorrect,
      'liveStreaks': liveStreaks,
      'longestStreak': longestStreak,
      'duelsTotal': duelsTotal,
      'duelsVsMachine': duelsVsMachine,
      'duelsFinished': duelsFinished,
      'duelsDeclined': duelsDeclined,
      'duelsStale': duelsStale,
      'litanyRuns': litanyRuns,
      'litanyFinished': litanyFinished,
      'litanyAverage': litanyAverage,
      'litanyBest': litanyBest,
      'liveGames': liveGames,
      'liveLastPlayers': liveLastPlayers,
      'liveAveragePlayers': liveAveragePlayers,
      'friendships': friendships,
      'playersWithFriends': playersWithFriends,
      'redemptions': redemptions,
      'redemptions7d': redemptions7d,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AppStatsImpl extends AppStats {
  _AppStatsImpl({
    required DateTime generatedAt,
    required String today,
    required int totalPlayers,
    required int starterOpened,
    required int newToday,
    required int new7d,
    required int activeToday,
    required int active7d,
    required int active30d,
    required int pushDevices,
    required List<_iclnemex.DailyStat> days,
    required List<_i5op7geg.CohortStat> cohorts,
    required int publishedSaints,
    required int albumsComplete,
    required List<_ikewdxdf.StatBucket> cardBuckets,
    required int views30d,
    required int youtube30d,
    required List<_icqax35r.SaintReads> topSaints,
    required int quizAnswered,
    required int quizCorrect,
    required int liveStreaks,
    required int longestStreak,
    required int duelsTotal,
    required int duelsVsMachine,
    required int duelsFinished,
    required int duelsDeclined,
    required int duelsStale,
    required int litanyRuns,
    required int litanyFinished,
    required int litanyAverage,
    required int litanyBest,
    required int liveGames,
    required int liveLastPlayers,
    required int liveAveragePlayers,
    required int friendships,
    required int playersWithFriends,
    required int redemptions,
    required int redemptions7d,
  }) : super._(
         generatedAt: generatedAt,
         today: today,
         totalPlayers: totalPlayers,
         starterOpened: starterOpened,
         newToday: newToday,
         new7d: new7d,
         activeToday: activeToday,
         active7d: active7d,
         active30d: active30d,
         pushDevices: pushDevices,
         days: days,
         cohorts: cohorts,
         publishedSaints: publishedSaints,
         albumsComplete: albumsComplete,
         cardBuckets: cardBuckets,
         views30d: views30d,
         youtube30d: youtube30d,
         topSaints: topSaints,
         quizAnswered: quizAnswered,
         quizCorrect: quizCorrect,
         liveStreaks: liveStreaks,
         longestStreak: longestStreak,
         duelsTotal: duelsTotal,
         duelsVsMachine: duelsVsMachine,
         duelsFinished: duelsFinished,
         duelsDeclined: duelsDeclined,
         duelsStale: duelsStale,
         litanyRuns: litanyRuns,
         litanyFinished: litanyFinished,
         litanyAverage: litanyAverage,
         litanyBest: litanyBest,
         liveGames: liveGames,
         liveLastPlayers: liveLastPlayers,
         liveAveragePlayers: liveAveragePlayers,
         friendships: friendships,
         playersWithFriends: playersWithFriends,
         redemptions: redemptions,
         redemptions7d: redemptions7d,
       );

  /// Returns a shallow copy of this [AppStats]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AppStats copyWith({
    DateTime? generatedAt,
    String? today,
    int? totalPlayers,
    int? starterOpened,
    int? newToday,
    int? new7d,
    int? activeToday,
    int? active7d,
    int? active30d,
    int? pushDevices,
    List<_iclnemex.DailyStat>? days,
    List<_i5op7geg.CohortStat>? cohorts,
    int? publishedSaints,
    int? albumsComplete,
    List<_ikewdxdf.StatBucket>? cardBuckets,
    int? views30d,
    int? youtube30d,
    List<_icqax35r.SaintReads>? topSaints,
    int? quizAnswered,
    int? quizCorrect,
    int? liveStreaks,
    int? longestStreak,
    int? duelsTotal,
    int? duelsVsMachine,
    int? duelsFinished,
    int? duelsDeclined,
    int? duelsStale,
    int? litanyRuns,
    int? litanyFinished,
    int? litanyAverage,
    int? litanyBest,
    int? liveGames,
    int? liveLastPlayers,
    int? liveAveragePlayers,
    int? friendships,
    int? playersWithFriends,
    int? redemptions,
    int? redemptions7d,
  }) {
    return AppStats(
      generatedAt: generatedAt ?? this.generatedAt,
      today: today ?? this.today,
      totalPlayers: totalPlayers ?? this.totalPlayers,
      starterOpened: starterOpened ?? this.starterOpened,
      newToday: newToday ?? this.newToday,
      new7d: new7d ?? this.new7d,
      activeToday: activeToday ?? this.activeToday,
      active7d: active7d ?? this.active7d,
      active30d: active30d ?? this.active30d,
      pushDevices: pushDevices ?? this.pushDevices,
      days: days ?? this.days.map((e0) => e0.copyWith()).toList(),
      cohorts: cohorts ?? this.cohorts.map((e0) => e0.copyWith()).toList(),
      publishedSaints: publishedSaints ?? this.publishedSaints,
      albumsComplete: albumsComplete ?? this.albumsComplete,
      cardBuckets:
          cardBuckets ?? this.cardBuckets.map((e0) => e0.copyWith()).toList(),
      views30d: views30d ?? this.views30d,
      youtube30d: youtube30d ?? this.youtube30d,
      topSaints:
          topSaints ?? this.topSaints.map((e0) => e0.copyWith()).toList(),
      quizAnswered: quizAnswered ?? this.quizAnswered,
      quizCorrect: quizCorrect ?? this.quizCorrect,
      liveStreaks: liveStreaks ?? this.liveStreaks,
      longestStreak: longestStreak ?? this.longestStreak,
      duelsTotal: duelsTotal ?? this.duelsTotal,
      duelsVsMachine: duelsVsMachine ?? this.duelsVsMachine,
      duelsFinished: duelsFinished ?? this.duelsFinished,
      duelsDeclined: duelsDeclined ?? this.duelsDeclined,
      duelsStale: duelsStale ?? this.duelsStale,
      litanyRuns: litanyRuns ?? this.litanyRuns,
      litanyFinished: litanyFinished ?? this.litanyFinished,
      litanyAverage: litanyAverage ?? this.litanyAverage,
      litanyBest: litanyBest ?? this.litanyBest,
      liveGames: liveGames ?? this.liveGames,
      liveLastPlayers: liveLastPlayers ?? this.liveLastPlayers,
      liveAveragePlayers: liveAveragePlayers ?? this.liveAveragePlayers,
      friendships: friendships ?? this.friendships,
      playersWithFriends: playersWithFriends ?? this.playersWithFriends,
      redemptions: redemptions ?? this.redemptions,
      redemptions7d: redemptions7d ?? this.redemptions7d,
    );
  }
}
