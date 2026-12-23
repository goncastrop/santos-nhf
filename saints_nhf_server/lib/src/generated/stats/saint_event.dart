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
import '../saints/saint.dart' as _iz4se2fa;
import '../stats/saint_event_kind.dart' as _innhg4ck;

/// A saint page opened, or its YouTube link tapped, for the admin metrics.
///
/// With an account it is counted once per player, saint, kind and Argentina
/// day (the unique index), so reopening a page does not inflate it. Without
/// an account there is nothing to tell readers apart and every one counts;
/// nothing that identifies the reader is stored. Admins are not counted.
abstract class SaintEvent
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  SaintEvent._({
    this.id,
    required this.saintId,
    this.saint,
    required this.kind,
    this.authUserId,
    required this.day,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory SaintEvent({
    int? id,
    required int saintId,
    _iz4se2fa.Saint? saint,
    required _innhg4ck.SaintEventKind kind,
    _is.UuidValue? authUserId,
    required String day,
    DateTime? createdAt,
  }) = _SaintEventImpl;

  factory SaintEvent.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaintEvent(
      id: jsonSerialization['id'] as int?,
      saintId: jsonSerialization['saintId'] as int,
      saint: jsonSerialization['saint'] == null
          ? null
          : _itw3ru38.Protocol().deserialize<_iz4se2fa.Saint>(
              jsonSerialization['saint'],
            ),
      kind: _innhg4ck.SaintEventKind.fromJson(
        (jsonSerialization['kind'] as String),
      ),
      authUserId: jsonSerialization['authUserId'] == null
          ? null
          : _is.UuidValueJsonExtension.fromJson(
              jsonSerialization['authUserId'],
            ),
      day: jsonSerialization['day'] as String,
      createdAt: jsonSerialization['createdAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['createdAt']),
    );
  }

  static final t = SaintEventTable();

  static const db = SaintEventRepository._();

  @override
  int? id;

  int saintId;

  _iz4se2fa.Saint? saint;

  _innhg4ck.SaintEventKind kind;

  _is.UuidValue? authUserId;

  /// Argentina day, `yyyy-MM-dd`.
  String day;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [SaintEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SaintEvent copyWith({
    int? id,
    int? saintId,
    _iz4se2fa.Saint? saint = const _UndefinedSaintEvent$saint(),
    _innhg4ck.SaintEventKind? kind,
    _is.UuidValue? authUserId = const _is.$UndefinedUuidValue(),
    String? day,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaintEvent',
      if (id != null) 'id': id,
      'saintId': saintId,
      if (saint != null) 'saint': saint?.toJson(),
      'kind': kind.toJson(),
      if (authUserId != null) 'authUserId': authUserId?.toJson(),
      'day': day,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaintEvent',
      if (id != null) 'id': id,
      'saintId': saintId,
      if (saint != null) 'saint': saint?.toJsonForProtocol(),
      'kind': kind.toJson(),
      if (authUserId != null) 'authUserId': authUserId?.toJson(),
      'day': day,
      'createdAt': createdAt.toJson(),
    };
  }

  static SaintEventInclude include({_iz4se2fa.SaintInclude? saint}) {
    return SaintEventInclude._(saint: saint);
  }

  static SaintEventIncludeList includeList({
    _is.WhereExpressionBuilder<SaintEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaintEventTable>? orderBy,
    _is.OrderByListBuilder<SaintEventTable>? orderByList,
    SaintEventInclude? include,
  }) {
    return SaintEventIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaintEvent.t),
      orderByList: orderByList?.call(SaintEvent.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedSaintEvent$saint extends _is.UndefinedSentinel
    implements _iz4se2fa.Saint {
  const _UndefinedSaintEvent$saint();
}

class _SaintEventImpl extends SaintEvent {
  _SaintEventImpl({
    int? id,
    required int saintId,
    _iz4se2fa.Saint? saint,
    required _innhg4ck.SaintEventKind kind,
    _is.UuidValue? authUserId,
    required String day,
    DateTime? createdAt,
  }) : super._(
         id: id,
         saintId: saintId,
         saint: saint,
         kind: kind,
         authUserId: authUserId,
         day: day,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [SaintEvent]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SaintEvent copyWith({
    Object? id = _Undefined,
    int? saintId,
    _iz4se2fa.Saint? saint = const _UndefinedSaintEvent$saint(),
    _innhg4ck.SaintEventKind? kind,
    _is.UuidValue? authUserId = const _is.$UndefinedUuidValue(),
    String? day,
    DateTime? createdAt,
  }) {
    return SaintEvent(
      id: id is int? ? id : this.id,
      saintId: saintId ?? this.saintId,
      saint: saint is _is.UndefinedSentinel ? this.saint?.copyWith() : saint,
      kind: kind ?? this.kind,
      authUserId: authUserId is _is.UndefinedSentinel
          ? this.authUserId
          : authUserId,
      day: day ?? this.day,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SaintEventUpdateTable extends _is.UpdateTable<SaintEventTable> {
  SaintEventUpdateTable(super.table);

  _is.ColumnValue<int, int> saintId(int value) => _is.ColumnValue(
    table.saintId,
    value,
  );

  _is.ColumnValue<_innhg4ck.SaintEventKind, _innhg4ck.SaintEventKind> kind(
    _innhg4ck.SaintEventKind value,
  ) => _is.ColumnValue(
    table.kind,
    value,
  );

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue? value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<String, String> day(String value) => _is.ColumnValue(
    table.day,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class SaintEventTable extends _is.Table<int?> {
  SaintEventTable({super.tableRelation}) : super(tableName: 'saint_event') {
    updateTable = SaintEventUpdateTable(this);
    saintId = _is.ColumnInt(
      'saintId',
      this,
    );
    kind = _is.ColumnEnum(
      'kind',
      this,
      _is.EnumSerialization.byName,
    );
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    day = _is.ColumnString(
      'day',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
      hasDefault: true,
    );
  }

  late final SaintEventUpdateTable updateTable;

  late final _is.ColumnInt saintId;

  _iz4se2fa.SaintTable? _saint;

  late final _is.ColumnEnum<_innhg4ck.SaintEventKind> kind;

  late final _is.ColumnUuid authUserId;

  /// Argentina day, `yyyy-MM-dd`.
  late final _is.ColumnString day;

  late final _is.ColumnDateTime createdAt;

  _iz4se2fa.SaintTable get saint {
    if (_saint != null) return _saint!;
    _saint = _is.createRelationTable(
      relationFieldName: 'saint',
      field: SaintEvent.t.saintId,
      foreignField: _iz4se2fa.Saint.t.id,
      tableRelation: tableRelation,
      createTable: (foreignTableRelation) =>
          _iz4se2fa.SaintTable(tableRelation: foreignTableRelation),
    );
    return _saint!;
  }

  @override
  List<_is.Column> get columns => [
    id,
    saintId,
    kind,
    authUserId,
    day,
    createdAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'saint') {
      return saint;
    }
    return null;
  }
}

class SaintEventInclude extends _is.IncludeObject {
  SaintEventInclude._({_iz4se2fa.SaintInclude? saint}) {
    _saint = saint;
  }

  _iz4se2fa.SaintInclude? _saint;

  @override
  Map<String, _is.Include?> get includes => {'saint': _saint};

  @override
  _is.Table<int?> get table => SaintEvent.t;
}

class SaintEventIncludeList extends _is.IncludeList {
  SaintEventIncludeList._({
    _is.WhereExpressionBuilder<SaintEventTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(SaintEvent.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => SaintEvent.t;
}

class SaintEventRepository {
  const SaintEventRepository._();

  final attachRow = const SaintEventAttachRowRepository._();

  /// Returns a list of [SaintEvent]s matching the given query parameters.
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
  Future<List<SaintEvent>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaintEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaintEventTable>? orderBy,
    _is.OrderByListBuilder<SaintEventTable>? orderByList,
    _is.Transaction? transaction,
    SaintEventInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<SaintEvent>(
      where: where?.call(SaintEvent.t),
      orderBy: orderBy?.call(SaintEvent.t),
      orderByList: orderByList?.call(SaintEvent.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [SaintEvent]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `SaintEvent.t`.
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
  _ida.Stream<List<SaintEvent>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaintEventTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaintEventTable>? orderBy,
    _is.OrderByListBuilder<SaintEventTable>? orderByList,
    SaintEventInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<SaintEvent>(
      where: where?.call(SaintEvent.t),
      orderBy: orderBy?.call(SaintEvent.t),
      orderByList: orderByList?.call(SaintEvent.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [SaintEvent] matching the given query parameters.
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
  Future<SaintEvent?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaintEventTable>? where,
    int? offset,
    _is.OrderByBuilder<SaintEventTable>? orderBy,
    _is.OrderByListBuilder<SaintEventTable>? orderByList,
    _is.Transaction? transaction,
    SaintEventInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<SaintEvent>(
      where: where?.call(SaintEvent.t),
      orderBy: orderBy?.call(SaintEvent.t),
      orderByList: orderByList?.call(SaintEvent.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [SaintEvent] by its [id] or null if no such row exists.
  Future<SaintEvent?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    SaintEventInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<SaintEvent>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [SaintEvent]s in the list and returns the inserted rows.
  ///
  /// The returned [SaintEvent]s will have their `id` fields set.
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
  Future<List<SaintEvent>> insert(
    _is.DatabaseSession session,
    List<SaintEvent> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<SaintEvent>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [SaintEvent] and returns the inserted row.
  ///
  /// The returned [SaintEvent] will have its `id` field set.
  Future<SaintEvent> insertRow(
    _is.DatabaseSession session,
    SaintEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<SaintEvent>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [SaintEvent]s in the list and returns the resulting rows.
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
  /// The returned [SaintEvent]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaintEvent>> upsert(
    _is.DatabaseSession session,
    List<SaintEvent> rows, {
    required _is.ColumnSelections<SaintEventTable> conflictColumns,
    _is.ColumnSelections<SaintEventTable>? updateColumns,
    _is.WhereExpressionBuilder<SaintEventTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<SaintEvent>(
      rows,
      conflictColumns: conflictColumns(SaintEvent.t),
      updateColumns: updateColumns?.call(SaintEvent.t),
      updateWhere: updateWhere?.call(SaintEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [SaintEvent] and returns the resulting row.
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
  /// The returned [SaintEvent] will have its `id` field set.
  Future<SaintEvent?> upsertRow(
    _is.DatabaseSession session,
    SaintEvent row, {
    required _is.ColumnSelections<SaintEventTable> conflictColumns,
    _is.ColumnSelections<SaintEventTable>? updateColumns,
    _is.WhereExpressionBuilder<SaintEventTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<SaintEvent>(
      row,
      conflictColumns: conflictColumns(SaintEvent.t),
      updateColumns: updateColumns?.call(SaintEvent.t),
      updateWhere: updateWhere?.call(SaintEvent.t),
      transaction: transaction,
    );
  }

  /// Updates all [SaintEvent]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaintEvent>> update(
    _is.DatabaseSession session,
    List<SaintEvent> rows, {
    _is.ColumnSelections<SaintEventTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<SaintEvent>(
      rows,
      columns: columns?.call(SaintEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [SaintEvent]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<SaintEvent> updateRow(
    _is.DatabaseSession session,
    SaintEvent row, {
    _is.ColumnSelections<SaintEventTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<SaintEvent>(
      row,
      columns: columns?.call(SaintEvent.t),
      transaction: transaction,
    );
  }

  /// Updates a single [SaintEvent] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<SaintEvent?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<SaintEventUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<SaintEvent>(
      id,
      columnValues: columnValues(SaintEvent.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [SaintEvent]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<SaintEvent>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<SaintEventUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<SaintEventTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<SaintEventTable>? orderBy,
    _is.OrderByListBuilder<SaintEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<SaintEvent>(
      columnValues: columnValues(SaintEvent.t.updateTable),
      where: where(SaintEvent.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(SaintEvent.t),
      orderByList: orderByList?.call(SaintEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [SaintEvent]s in the list and returns the deleted rows.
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
  Future<List<SaintEvent>> delete(
    _is.DatabaseSession session,
    List<SaintEvent> rows, {
    _is.OrderByBuilder<SaintEventTable>? orderBy,
    _is.OrderByListBuilder<SaintEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<SaintEvent>(
      rows,
      orderBy: orderBy?.call(SaintEvent.t),
      orderByList: orderByList?.call(SaintEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [SaintEvent].
  Future<SaintEvent> deleteRow(
    _is.DatabaseSession session,
    SaintEvent row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<SaintEvent>(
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
  Future<List<SaintEvent>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaintEventTable> where,
    _is.OrderByBuilder<SaintEventTable>? orderBy,
    _is.OrderByListBuilder<SaintEventTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<SaintEvent>(
      where: where(SaintEvent.t),
      orderBy: orderBy?.call(SaintEvent.t),
      orderByList: orderByList?.call(SaintEvent.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<SaintEventTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<SaintEvent>(
      where: where?.call(SaintEvent.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [SaintEvent] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<SaintEventTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<SaintEvent>(
      where: where(SaintEvent.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class SaintEventAttachRowRepository {
  const SaintEventAttachRowRepository._();

  /// Creates a relation between the given [SaintEvent] and [Saint]
  /// by setting the [SaintEvent]'s foreign key `saintId` to refer to the [Saint].
  Future<void> saint(
    _is.DatabaseSession session,
    SaintEvent saintEvent,
    _iz4se2fa.Saint saint, {
    _is.Transaction? transaction,
  }) async {
    if (saintEvent.id == null) {
      throw ArgumentError.notNull('saintEvent.id');
    }
    if (saint.id == null) {
      throw ArgumentError.notNull('saint.id');
    }

    var $saintEvent = saintEvent.copyWith(saintId: saint.id);
    await session.db.updateRow<SaintEvent>(
      $saintEvent,
      columns: [SaintEvent.t.saintId],
      transaction: transaction,
    );
  }
}
