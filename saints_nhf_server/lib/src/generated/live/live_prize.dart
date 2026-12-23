/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member
// ignore_for_file: dead_code, unnecessary_null_comparison

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'dart:async' as _ida;
import 'package:saints_nhf_server/src/generated/protocol.dart' as _itw3ru38;
import 'package:serverpod/serverpod.dart' as _is;
import '../live/live_game.dart' as _i7zs88ky;
import '../live/live_prize_status.dart' as _iwg2scze;

/// A physical prize of a live trivia game, won by one of the best scores.
///
/// The winner gets [code] in the app and has [LivePrizeService.claimWindow]
/// to claim it, sharing an email for the delivery if they want. The email is
/// stored only when they claim, and only the admins see it. Someone who
/// writes to the show instead can give the code, and an admin checks it.
abstract class LivePrize
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  LivePrize._({
    this.id,
    required this.gameId,
    this.game,
    required this.authUserId,
    required this.rank,
    required this.prizeName,
    required this.code,
    _iwg2scze.LivePrizeStatus? status,
    required this.expiresAt,
    this.claimEmail,
    this.claimedAt,
    this.deliveredAt,
    DateTime? createdAt,
  }) : status = status ?? _iwg2scze.LivePrizeStatus.pending,
       createdAt = createdAt ?? DateTime.now();

  factory LivePrize({
    int? id,
    required int gameId,
    _i7zs88ky.LiveGame? game,
    required _is.UuidValue authUserId,
    required int rank,
    required String prizeName,
    required String code,
    _iwg2scze.LivePrizeStatus? status,
    required DateTime expiresAt,
    String? claimEmail,
    DateTime? claimedAt,
    DateTime? deliveredAt,
    DateTime? createdAt,
  }) = _LivePrizeImpl;

  factory LivePrize.fromJson(Map<String, dynamic> jsonSerialization) {
    return LivePrize(
      id: jsonSerialization['id'] as int?,
      gameId: jsonSerialization['gameId'] as int,
      game: jsonSerialization['game'] == null
          ? null
          : _itw3ru38.Protocol().deserialize<_i7zs88ky.LiveGame>(
              jsonSerialization['game'],
            ),
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      rank: jsonSerialization['rank'] as int,
      prizeName: jsonSerialization['prizeName'] as String,
      code: jsonSerialization['code'] as String,
      status: jsonSerialization['status'] == null
          ? null
          : _iwg2scze.LivePrizeStatus.fromJson(
              (jsonSerialization['status'] as String),
            ),
      expiresAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['expiresAt'],
      ),
      claimEmail: jsonSerialization['claimEmail'] as String?,
      claimedAt: jsonSerialization['claimedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['claimedAt']),
      deliveredAt: jsonSerialization['deliveredAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(
              jsonSerialization['deliveredAt'],
            ),
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = LivePrizeTable();

  static const db = LivePrizeRepository._();

  @override
  int? id;

  int gameId;

  _i7zs88ky.LiveGame? game;

  _is.UuidValue authUserId;

  /// Position in the final ranking.
  int rank;

  String prizeName;

  /// `NHF-` and six letters or digits, without the ones that look alike.
  String code;

  _iwg2scze.LivePrizeStatus status;

  DateTime expiresAt;

  String? claimEmail;

  DateTime? claimedAt;

  DateTime? deliveredAt;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [LivePrize]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  LivePrize copyWith({
    int? id,
    int? gameId,
    _i7zs88ky.LiveGame? game = const _UndefinedLivePrize$game(),
    _is.UuidValue? authUserId,
    int? rank,
    String? prizeName,
    String? code,
    _iwg2scze.LivePrizeStatus? status,
    DateTime? expiresAt,
    String? claimEmail,
    DateTime? claimedAt = const _is.$UndefinedDateTime(),
    DateTime? deliveredAt = const _is.$UndefinedDateTime(),
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LivePrize',
      if (id != null) 'id': id,
      'gameId': gameId,
      if (game != null) 'game': game?.toJson(),
      'authUserId': authUserId.toJson(),
      'rank': rank,
      'prizeName': prizeName,
      'code': code,
      'status': status.toJson(),
      'expiresAt': expiresAt.toJson(),
      if (claimEmail != null) 'claimEmail': claimEmail,
      if (claimedAt != null) 'claimedAt': claimedAt?.toJson(),
      if (deliveredAt != null) 'deliveredAt': deliveredAt?.toJson(),
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static LivePrizeInclude include({_i7zs88ky.LiveGameInclude? game}) {
    return LivePrizeInclude._(game: game);
  }

  static LivePrizeIncludeList includeList({
    _is.WhereExpressionBuilder<LivePrizeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LivePrizeTable>? orderBy,
    _is.OrderByListBuilder<LivePrizeTable>? orderByList,
    LivePrizeInclude? include,
  }) {
    return LivePrizeIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LivePrize.t),
      orderByList: orderByList?.call(LivePrize.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedLivePrize$game extends _is.UndefinedSentinel
    implements _i7zs88ky.LiveGame {
  const _UndefinedLivePrize$game();
}

class _LivePrizeImpl extends LivePrize {
  _LivePrizeImpl({
    int? id,
    required int gameId,
    _i7zs88ky.LiveGame? game,
    required _is.UuidValue authUserId,
    required int rank,
    required String prizeName,
    required String code,
    _iwg2scze.LivePrizeStatus? status,
    required DateTime expiresAt,
    String? claimEmail,
    DateTime? claimedAt,
    DateTime? deliveredAt,
    DateTime? createdAt,
  }) : super._(
         id: id,
         gameId: gameId,
         game: game,
         authUserId: authUserId,
         rank: rank,
         prizeName: prizeName,
         code: code,
         status: status,
         expiresAt: expiresAt,
         claimEmail: claimEmail,
         claimedAt: claimedAt,
         deliveredAt: deliveredAt,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [LivePrize]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  LivePrize copyWith({
    Object? id = _Undefined,
    int? gameId,
    _i7zs88ky.LiveGame? game = const _UndefinedLivePrize$game(),
    _is.UuidValue? authUserId,
    int? rank,
    String? prizeName,
    String? code,
    _iwg2scze.LivePrizeStatus? status,
    DateTime? expiresAt,
    Object? claimEmail = _Undefined,
    DateTime? claimedAt = const _is.$UndefinedDateTime(),
    DateTime? deliveredAt = const _is.$UndefinedDateTime(),
    DateTime? createdAt,
  }) {
    return LivePrize(
      id: id is int? ? id : this.id,
      gameId: gameId ?? this.gameId,
      game: game is _is.UndefinedSentinel ? this.game?.copyWith() : game,
      authUserId: authUserId ?? this.authUserId,
      rank: rank ?? this.rank,
      prizeName: prizeName ?? this.prizeName,
      code: code ?? this.code,
      status: status ?? this.status,
      expiresAt: expiresAt ?? this.expiresAt,
      claimEmail: claimEmail is String? ? claimEmail : this.claimEmail,
      claimedAt: claimedAt is _is.UndefinedSentinel
          ? this.claimedAt
          : claimedAt,
      deliveredAt: deliveredAt is _is.UndefinedSentinel
          ? this.deliveredAt
          : deliveredAt,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class LivePrizeUpdateTable extends _is.UpdateTable<LivePrizeTable> {
  LivePrizeUpdateTable(super.table);

  _is.ColumnValue<int, int> gameId(int value) => _is.ColumnValue(
    table.gameId,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<int, int> rank(int value) => _is.ColumnValue(
    table.rank,
    value,
  );

  _is.ColumnValue<String, String> prizeName(String value) => _is.ColumnValue(
    table.prizeName,
    value,
  );

  _is.ColumnValue<String, String> code(String value) => _is.ColumnValue(
    table.code,
    value,
  );

  _is.ColumnValue<_iwg2scze.LivePrizeStatus, _iwg2scze.LivePrizeStatus> status(
    _iwg2scze.LivePrizeStatus value,
  ) => _is.ColumnValue(
    table.status,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> expiresAt(DateTime value) =>
      _is.ColumnValue(
        table.expiresAt,
        value,
      );

  _is.ColumnValue<String, String> claimEmail(String? value) => _is.ColumnValue(
    table.claimEmail,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> claimedAt(DateTime? value) =>
      _is.ColumnValue(
        table.claimedAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> deliveredAt(DateTime? value) =>
      _is.ColumnValue(
        table.deliveredAt,
        value,
      );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class LivePrizeTable extends _is.Table<int?> {
  LivePrizeTable({super.tableRelation}) : super(tableName: 'live_prize') {
    updateTable = LivePrizeUpdateTable(this);
    gameId = _is.ColumnInt(
      'gameId',
      this,
    );
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    rank = _is.ColumnInt(
      'rank',
      this,
    );
    prizeName = _is.ColumnString(
      'prizeName',
      this,
    );
    code = _is.ColumnString(
      'code',
      this,
    );
    status = _is.ColumnEnum(
      'status',
      this,
      _is.EnumSerialization.byName,
      hasDefault: true,
    );
    expiresAt = _is.ColumnDateTime(
      'expiresAt',
      this,
    );
    claimEmail = _is.ColumnString(
      'claimEmail',
      this,
    );
    claimedAt = _is.ColumnDateTime(
      'claimedAt',
      this,
    );
    deliveredAt = _is.ColumnDateTime(
      'deliveredAt',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final LivePrizeUpdateTable updateTable;

  late final _is.ColumnInt gameId;

  _i7zs88ky.LiveGameTable? _game;

  late final _is.ColumnUuid authUserId;

  /// Position in the final ranking.
  late final _is.ColumnInt rank;

  late final _is.ColumnString prizeName;

  /// `NHF-` and six letters or digits, without the ones that look alike.
  late final _is.ColumnString code;

  late final _is.ColumnEnum<_iwg2scze.LivePrizeStatus> status;

  late final _is.ColumnDateTime expiresAt;

  late final _is.ColumnString claimEmail;

  late final _is.ColumnDateTime claimedAt;

  late final _is.ColumnDateTime deliveredAt;

  late final _is.ColumnDateTime createdAt;

  _i7zs88ky.LiveGameTable get game {
    if (_game != null) return _game!;
    _game = _is.createRelationTable(
      relationFieldName: 'game',
      field: LivePrize.t.gameId,
      foreignField: _i7zs88ky.LiveGame.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _i7zs88ky.LiveGameTable(tableRelation: foreignTableRelation),
    );
    return _game!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    gameId,
    authUserId,
    rank,
    prizeName,
    code,
    status,
    expiresAt,
    claimEmail,
    claimedAt,
    deliveredAt,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'game') {
      return game;
    }
    return null;
  }
}

class LivePrizeInclude extends _is.IncludeObject {
  LivePrizeInclude._({_i7zs88ky.LiveGameInclude? game}) {
    _game = game;
  }

  _i7zs88ky.LiveGameInclude? _game;

  @override
  Map<String, _is.Include?> get includes => {'game': _game};

  @override
  _is.Table<int?> get table => LivePrize.t;
}

class LivePrizeIncludeList extends _is.IncludeList {
  LivePrizeIncludeList._({
    _is.WhereExpressionBuilder<LivePrizeTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(LivePrize.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => LivePrize.t;
}

class LivePrizeRepository {
  const LivePrizeRepository._();

  final attachRow = const LivePrizeAttachRowRepository._();

  /// Returns a list of [LivePrize]s matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// ```dart
  /// var persons = await Persons.db.find(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// );
  /// ```
  Future<List<LivePrize>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LivePrizeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LivePrizeTable>? orderBy,
    _is.OrderByListBuilder<LivePrizeTable>? orderByList,
    _is.Transaction? transaction,
    LivePrizeInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<LivePrize>(
      where: where?.call(LivePrize.t),
      orderBy: orderBy?.call(LivePrize.t),
      orderByList: orderByList?.call(LivePrize.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [LivePrize]s matching the given query parameters every time the
  /// source tables are modified.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order of the items use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// The maximum number of items can be set by [limit]. If no limit is set,
  /// all items matching the query will be returned.
  ///
  /// [offset] defines how many items to skip, after which [limit] (or all)
  /// items are read from the database.
  ///
  /// Use [throttle] to specify the minimum interval between queries. It can
  /// also be set to `null`, in which case the stream will only be throttled
  /// when its subscription is paused.
  ///
  /// Source tables are collected from the queried table, [where], [orderBy],
  /// [orderByList], and the [include] graph. [alsoTriggerOnTables] is added
  /// to that set. Pass [Table] instances such as `LivePrize.t`.
  ///
  /// Raw [Expression] SQL is not inspected. Tables referenced only in raw
  /// SQL must be passed via [alsoTriggerOnTables].
  ///
  /// The stream always reads committed state and never joins an ambient
  /// [Transaction]. Emissions for a write fire after that write commits.
  ///
  /// Currently only supported on SQLite. Calling this method on PostgreSQL
  /// throws an [UnsupportedError].
  ///
  /// ```dart
  /// var subscription = Persons.db.watch(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.firstName,
  ///   limit: 100,
  /// ).listen((persons) {
  ///   // Handle the latest matching rows.
  /// });
  /// ```
  _ida.Stream<List<LivePrize>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LivePrizeTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LivePrizeTable>? orderBy,
    _is.OrderByListBuilder<LivePrizeTable>? orderByList,
    LivePrizeInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<LivePrize>(
      where: where?.call(LivePrize.t),
      orderBy: orderBy?.call(LivePrize.t),
      orderByList: orderByList?.call(LivePrize.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [LivePrize] matching the given query parameters.
  ///
  /// Use [where] to specify which items to include in the return value.
  /// If none is specified, all items will be returned.
  ///
  /// To specify the order use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// [offset] defines how many items to skip, after which the next one will be picked.
  ///
  /// ```dart
  /// var youngestPerson = await Persons.db.findFirstRow(
  ///   session,
  ///   where: (t) => t.lastName.equals('Jones'),
  ///   orderBy: (t) => t.age,
  /// );
  /// ```
  Future<LivePrize?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LivePrizeTable>? where,
    int? offset,
    _is.OrderByBuilder<LivePrizeTable>? orderBy,
    _is.OrderByListBuilder<LivePrizeTable>? orderByList,
    _is.Transaction? transaction,
    LivePrizeInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<LivePrize>(
      where: where?.call(LivePrize.t),
      orderBy: orderBy?.call(LivePrize.t),
      orderByList: orderByList?.call(LivePrize.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [LivePrize] by its [id] or null if no such row exists.
  Future<LivePrize?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    LivePrizeInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<LivePrize>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [LivePrize]s in the list and returns the inserted rows.
  ///
  /// The returned [LivePrize]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// insert, none of the rows will be inserted.
  ///
  /// If [ignoreConflicts] is set to `true`, rows that conflict with existing
  /// rows are silently skipped, and only the successfully inserted rows are
  /// returned.
  ///
  /// If [noReturn] is set to `true`, the inserted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LivePrize>> insert(
    _is.DatabaseSession session,
    List<LivePrize> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<LivePrize>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [LivePrize] and returns the inserted row.
  ///
  /// The returned [LivePrize] will have its `id` field set.
  Future<LivePrize> insertRow(
    _is.DatabaseSession session,
    LivePrize row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<LivePrize>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [LivePrize]s in the list and returns the resulting rows.
  ///
  /// If a row conflicts on the given [conflictColumns], the existing row is
  /// updated with the new values. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies to rows matching the
  /// given expression. Conflicting rows that don't match are skipped and not
  /// returned, so the resulting list may be shorter than [rows].
  ///
  /// The returned [LivePrize]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LivePrize>> upsert(
    _is.DatabaseSession session,
    List<LivePrize> rows, {
    required _is.ColumnSelections<LivePrizeTable> conflictColumns,
    _is.ColumnSelections<LivePrizeTable>? updateColumns,
    _is.WhereExpressionBuilder<LivePrizeTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<LivePrize>(
      rows,
      conflictColumns: conflictColumns(LivePrize.t),
      updateColumns: updateColumns?.call(LivePrize.t),
      updateWhere: updateWhere?.call(LivePrize.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [LivePrize] and returns the resulting row.
  ///
  /// If the row conflicts on the given [conflictColumns], the existing row is
  /// updated. Otherwise, a new row is inserted.
  ///
  /// If [updateColumns] is provided, only those columns will be updated on
  /// conflict. If null, all non-conflict, non-id columns are updated.
  ///
  /// If [updateWhere] is provided, the update only applies when the existing
  /// row matches the expression. Returns `null` if no row was affected — for
  /// example when [updateWhere] does not match the conflicting row.
  ///
  /// The returned [LivePrize] will have its `id` field set.
  Future<LivePrize?> upsertRow(
    _is.DatabaseSession session,
    LivePrize row, {
    required _is.ColumnSelections<LivePrizeTable> conflictColumns,
    _is.ColumnSelections<LivePrizeTable>? updateColumns,
    _is.WhereExpressionBuilder<LivePrizeTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<LivePrize>(
      row,
      conflictColumns: conflictColumns(LivePrize.t),
      updateColumns: updateColumns?.call(LivePrize.t),
      updateWhere: updateWhere?.call(LivePrize.t),
      transaction: transaction,
    );
  }

  /// Updates all [LivePrize]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LivePrize>> update(
    _is.DatabaseSession session,
    List<LivePrize> rows, {
    _is.ColumnSelections<LivePrizeTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<LivePrize>(
      rows,
      columns: columns?.call(LivePrize.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [LivePrize]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<LivePrize> updateRow(
    _is.DatabaseSession session,
    LivePrize row, {
    _is.ColumnSelections<LivePrizeTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<LivePrize>(
      row,
      columns: columns?.call(LivePrize.t),
      transaction: transaction,
    );
  }

  /// Updates a single [LivePrize] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<LivePrize?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<LivePrizeUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<LivePrize>(
      id,
      columnValues: columnValues(LivePrize.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [LivePrize]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LivePrize>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<LivePrizeUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<LivePrizeTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<LivePrizeTable>? orderBy,
    _is.OrderByListBuilder<LivePrizeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<LivePrize>(
      columnValues: columnValues(LivePrize.t.updateTable),
      where: where(LivePrize.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(LivePrize.t),
      orderByList: orderByList?.call(LivePrize.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [LivePrize]s in the list and returns the deleted rows.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// This is an atomic operation, meaning that if one of the rows fail to
  /// be deleted, none of the rows will be deleted.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LivePrize>> delete(
    _is.DatabaseSession session,
    List<LivePrize> rows, {
    _is.OrderByBuilder<LivePrizeTable>? orderBy,
    _is.OrderByListBuilder<LivePrizeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<LivePrize>(
      rows,
      orderBy: orderBy?.call(LivePrize.t),
      orderByList: orderByList?.call(LivePrize.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [LivePrize].
  Future<LivePrize> deleteRow(
    _is.DatabaseSession session,
    LivePrize row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<LivePrize>(
      row,
      transaction: transaction,
    );
  }

  /// Deletes all rows matching the [where] expression.
  ///
  /// To specify the order of the returned rows use [orderBy] or [orderByList]
  /// when sorting by multiple columns.
  ///
  /// If [noReturn] is set to `true`, the deleted rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<LivePrize>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LivePrizeTable> where,
    _is.OrderByBuilder<LivePrizeTable>? orderBy,
    _is.OrderByListBuilder<LivePrizeTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<LivePrize>(
      where: where(LivePrize.t),
      orderBy: orderBy?.call(LivePrize.t),
      orderByList: orderByList?.call(LivePrize.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<LivePrizeTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<LivePrize>(
      where: where?.call(LivePrize.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [LivePrize] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<LivePrizeTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<LivePrize>(
      where: where(LivePrize.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class LivePrizeAttachRowRepository {
  const LivePrizeAttachRowRepository._();

  /// Creates a relation between the given [LivePrize] and [LiveGame]
  /// by setting the [LivePrize]'s foreign key `gameId` to refer to the [LiveGame].
  Future<void> game(
    _is.DatabaseSession session,
    LivePrize livePrize,
    _i7zs88ky.LiveGame game, {
    _is.Transaction? transaction,
  }) async {
    if (livePrize.id == null) {
      throw ArgumentError.notNull('livePrize.id');
    }
    if (game.id == null) {
      throw ArgumentError.notNull('game.id');
    }

    var $livePrize = livePrize.copyWith(gameId: game.id);
    await session.db.updateRow<LivePrize>(
      $livePrize,
      columns: [LivePrize.t.gameId],
      transaction: transaction,
    );
  }
}
