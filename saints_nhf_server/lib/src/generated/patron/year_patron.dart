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

/// The saint a player received as patron for one calendar year. The rows of
/// past years stay as history, and are what keeps a saint from coming twice.
abstract class YearPatron
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  YearPatron._({
    this.id,
    required this.authUserId,
    required this.year,
    required this.saintId,
    this.saint,
    DateTime? receivedAt,
  }) : receivedAt = receivedAt ?? DateTime.now();

  factory YearPatron({
    int? id,
    required _is.UuidValue authUserId,
    required int year,
    required int saintId,
    _iz4se2fa.Saint? saint,
    DateTime? receivedAt,
  }) = _YearPatronImpl;

  factory YearPatron.fromJson(Map<String, dynamic> jsonSerialization) {
    return YearPatron(
      id: jsonSerialization['id'] as int?,
      authUserId: _is.UuidValueJsonExtension.fromJson(
        jsonSerialization['authUserId'],
      ),
      year: jsonSerialization['year'] as int,
      saintId: jsonSerialization['saintId'] as int,
      saint: jsonSerialization['saint'] == null
          ? null
          : _itw3ru38.Protocol().deserialize<_iz4se2fa.Saint>(
              jsonSerialization['saint'],
            ),
      receivedAt: jsonSerialization['receivedAt'] == null
          ? null
          : _is.DateTimeJsonExtension.fromJson(jsonSerialization['receivedAt']),
    );
  }

  static final t = YearPatronTable();

  static const db = YearPatronRepository._();

  @override
  int? id;

  _is.UuidValue authUserId;

  /// Argentina calendar year the saint accompanies the player.
  int year;

  int saintId;

  _iz4se2fa.Saint? saint;

  DateTime receivedAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [YearPatron]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  YearPatron copyWith({
    int? id,
    _is.UuidValue? authUserId,
    int? year,
    int? saintId,
    _iz4se2fa.Saint? saint = const _UndefinedYearPatron$saint(),
    DateTime? receivedAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'YearPatron',
      if (id != null) 'id': id,
      'authUserId': authUserId.toJson(),
      'year': year,
      'saintId': saintId,
      if (saint != null) 'saint': saint?.toJson(),
      'receivedAt': receivedAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {};
  }

  static YearPatronInclude include({_iz4se2fa.SaintInclude? saint}) {
    return YearPatronInclude._(saint: saint);
  }

  static YearPatronIncludeList includeList({
    _is.WhereExpressionBuilder<YearPatronTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<YearPatronTable>? orderBy,
    _is.OrderByListBuilder<YearPatronTable>? orderByList,
    YearPatronInclude? include,
  }) {
    return YearPatronIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(YearPatron.t),
      orderByList: orderByList?.call(YearPatron.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _UndefinedYearPatron$saint extends _is.UndefinedSentinel
    implements _iz4se2fa.Saint {
  const _UndefinedYearPatron$saint();
}

class _YearPatronImpl extends YearPatron {
  _YearPatronImpl({
    int? id,
    required _is.UuidValue authUserId,
    required int year,
    required int saintId,
    _iz4se2fa.Saint? saint,
    DateTime? receivedAt,
  }) : super._(
         id: id,
         authUserId: authUserId,
         year: year,
         saintId: saintId,
         saint: saint,
         receivedAt: receivedAt,
       );

  /// Returns a shallow copy of this [YearPatron]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  YearPatron copyWith({
    Object? id = _Undefined,
    _is.UuidValue? authUserId,
    int? year,
    int? saintId,
    _iz4se2fa.Saint? saint = const _UndefinedYearPatron$saint(),
    DateTime? receivedAt,
  }) {
    return YearPatron(
      id: id is int? ? id : this.id,
      authUserId: authUserId ?? this.authUserId,
      year: year ?? this.year,
      saintId: saintId ?? this.saintId,
      saint: saint is _is.UndefinedSentinel ? this.saint?.copyWith() : saint,
      receivedAt: receivedAt ?? this.receivedAt,
    );
  }
}

class YearPatronUpdateTable extends _is.UpdateTable<YearPatronTable> {
  YearPatronUpdateTable(super.table);

  _is.ColumnValue<_is.UuidValue, _is.UuidValue> authUserId(
    _is.UuidValue value,
  ) => _is.ColumnValue(
    table.authUserId,
    value,
  );

  _is.ColumnValue<int, int> year(int value) => _is.ColumnValue(
    table.year,
    value,
  );

  _is.ColumnValue<int, int> saintId(int value) => _is.ColumnValue(
    table.saintId,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> receivedAt(DateTime value) =>
      _is.ColumnValue(
        table.receivedAt,
        value,
      );
}

class YearPatronTable extends _is.Table<int?> {
  YearPatronTable({super.tableRelation}) : super(tableName: 'year_patron') {
    updateTable = YearPatronUpdateTable(this);
    authUserId = _is.ColumnUuid(
      'authUserId',
      this,
    );
    year = _is.ColumnInt(
      'year',
      this,
    );
    saintId = _is.ColumnInt(
      'saintId',
      this,
    );
    receivedAt = _is.ColumnDateTime(
      'receivedAt',
      this,
      hasDefault: true,
    );
  }

  late final YearPatronUpdateTable updateTable;

  late final _is.ColumnUuid authUserId;

  /// Argentina calendar year the saint accompanies the player.
  late final _is.ColumnInt year;

  late final _is.ColumnInt saintId;

  _iz4se2fa.SaintTable? _saint;

  late final _is.ColumnDateTime receivedAt;

  _iz4se2fa.SaintTable get saint {
    if (_saint != null) return _saint!;
    _saint = _is.createRelationTable(
      relationFieldName: 'saint',
      field: YearPatron.t.saintId,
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
    authUserId,
    year,
    saintId,
    receivedAt,
  ];

  @override
  _is.Table? getRelationTable(String relationField) {
    if (relationField == 'saint') {
      return saint;
    }
    return null;
  }
}

class YearPatronInclude extends _is.IncludeObject {
  YearPatronInclude._({_iz4se2fa.SaintInclude? saint}) {
    _saint = saint;
  }

  _iz4se2fa.SaintInclude? _saint;

  @override
  Map<String, _is.Include?> get includes => {'saint': _saint};

  @override
  _is.Table<int?> get table => YearPatron.t;
}

class YearPatronIncludeList extends _is.IncludeList {
  YearPatronIncludeList._({
    _is.WhereExpressionBuilder<YearPatronTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(YearPatron.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => YearPatron.t;
}

class YearPatronRepository {
  const YearPatronRepository._();

  final attachRow = const YearPatronAttachRowRepository._();

  /// Returns a list of [YearPatron]s matching the given query parameters.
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
  Future<List<YearPatron>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<YearPatronTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<YearPatronTable>? orderBy,
    _is.OrderByListBuilder<YearPatronTable>? orderByList,
    _is.Transaction? transaction,
    YearPatronInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<YearPatron>(
      where: where?.call(YearPatron.t),
      orderBy: orderBy?.call(YearPatron.t),
      orderByList: orderByList?.call(YearPatron.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [YearPatron]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `YearPatron.t`.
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
  _ida.Stream<List<YearPatron>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<YearPatronTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<YearPatronTable>? orderBy,
    _is.OrderByListBuilder<YearPatronTable>? orderByList,
    YearPatronInclude? include,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<YearPatron>(
      where: where?.call(YearPatron.t),
      orderBy: orderBy?.call(YearPatron.t),
      orderByList: orderByList?.call(YearPatron.t),
      limit: limit,
      offset: offset,
      include: include,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [YearPatron] matching the given query parameters.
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
  Future<YearPatron?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<YearPatronTable>? where,
    int? offset,
    _is.OrderByBuilder<YearPatronTable>? orderBy,
    _is.OrderByListBuilder<YearPatronTable>? orderByList,
    _is.Transaction? transaction,
    YearPatronInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<YearPatron>(
      where: where?.call(YearPatron.t),
      orderBy: orderBy?.call(YearPatron.t),
      orderByList: orderByList?.call(YearPatron.t),
      offset: offset,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [YearPatron] by its [id] or null if no such row exists.
  Future<YearPatron?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    YearPatronInclude? include,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<YearPatron>(
      id,
      transaction: transaction,
      include: include,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [YearPatron]s in the list and returns the inserted rows.
  ///
  /// The returned [YearPatron]s will have their `id` fields set.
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
  Future<List<YearPatron>> insert(
    _is.DatabaseSession session,
    List<YearPatron> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<YearPatron>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [YearPatron] and returns the inserted row.
  ///
  /// The returned [YearPatron] will have its `id` field set.
  Future<YearPatron> insertRow(
    _is.DatabaseSession session,
    YearPatron row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<YearPatron>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [YearPatron]s in the list and returns the resulting rows.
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
  /// The returned [YearPatron]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<YearPatron>> upsert(
    _is.DatabaseSession session,
    List<YearPatron> rows, {
    required _is.ColumnSelections<YearPatronTable> conflictColumns,
    _is.ColumnSelections<YearPatronTable>? updateColumns,
    _is.WhereExpressionBuilder<YearPatronTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<YearPatron>(
      rows,
      conflictColumns: conflictColumns(YearPatron.t),
      updateColumns: updateColumns?.call(YearPatron.t),
      updateWhere: updateWhere?.call(YearPatron.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [YearPatron] and returns the resulting row.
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
  /// The returned [YearPatron] will have its `id` field set.
  Future<YearPatron?> upsertRow(
    _is.DatabaseSession session,
    YearPatron row, {
    required _is.ColumnSelections<YearPatronTable> conflictColumns,
    _is.ColumnSelections<YearPatronTable>? updateColumns,
    _is.WhereExpressionBuilder<YearPatronTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<YearPatron>(
      row,
      conflictColumns: conflictColumns(YearPatron.t),
      updateColumns: updateColumns?.call(YearPatron.t),
      updateWhere: updateWhere?.call(YearPatron.t),
      transaction: transaction,
    );
  }

  /// Updates all [YearPatron]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<YearPatron>> update(
    _is.DatabaseSession session,
    List<YearPatron> rows, {
    _is.ColumnSelections<YearPatronTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<YearPatron>(
      rows,
      columns: columns?.call(YearPatron.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [YearPatron]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<YearPatron> updateRow(
    _is.DatabaseSession session,
    YearPatron row, {
    _is.ColumnSelections<YearPatronTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<YearPatron>(
      row,
      columns: columns?.call(YearPatron.t),
      transaction: transaction,
    );
  }

  /// Updates a single [YearPatron] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<YearPatron?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<YearPatronUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<YearPatron>(
      id,
      columnValues: columnValues(YearPatron.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [YearPatron]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<YearPatron>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<YearPatronUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<YearPatronTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<YearPatronTable>? orderBy,
    _is.OrderByListBuilder<YearPatronTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<YearPatron>(
      columnValues: columnValues(YearPatron.t.updateTable),
      where: where(YearPatron.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(YearPatron.t),
      orderByList: orderByList?.call(YearPatron.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [YearPatron]s in the list and returns the deleted rows.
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
  Future<List<YearPatron>> delete(
    _is.DatabaseSession session,
    List<YearPatron> rows, {
    _is.OrderByBuilder<YearPatronTable>? orderBy,
    _is.OrderByListBuilder<YearPatronTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<YearPatron>(
      rows,
      orderBy: orderBy?.call(YearPatron.t),
      orderByList: orderByList?.call(YearPatron.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [YearPatron].
  Future<YearPatron> deleteRow(
    _is.DatabaseSession session,
    YearPatron row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<YearPatron>(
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
  Future<List<YearPatron>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<YearPatronTable> where,
    _is.OrderByBuilder<YearPatronTable>? orderBy,
    _is.OrderByListBuilder<YearPatronTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<YearPatron>(
      where: where(YearPatron.t),
      orderBy: orderBy?.call(YearPatron.t),
      orderByList: orderByList?.call(YearPatron.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<YearPatronTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<YearPatron>(
      where: where?.call(YearPatron.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [YearPatron] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<YearPatronTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<YearPatron>(
      where: where(YearPatron.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}

class YearPatronAttachRowRepository {
  const YearPatronAttachRowRepository._();

  /// Creates a relation between the given [YearPatron] and [Saint]
  /// by setting the [YearPatron]'s foreign key `saintId` to refer to the [Saint].
  Future<void> saint(
    _is.DatabaseSession session,
    YearPatron yearPatron,
    _iz4se2fa.Saint saint, {
    _is.Transaction? transaction,
  }) async {
    if (yearPatron.id == null) {
      throw ArgumentError.notNull('yearPatron.id');
    }
    if (saint.id == null) {
      throw ArgumentError.notNull('saint.id');
    }

    var $yearPatron = yearPatron.copyWith(saintId: saint.id);
    await session.db.updateRow<YearPatron>(
      $yearPatron,
      columns: [YearPatron.t.saintId],
      transaction: transaction,
    );
  }
}
