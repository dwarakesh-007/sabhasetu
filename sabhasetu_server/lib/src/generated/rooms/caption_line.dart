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
import 'dart:async' as _ida;
import 'package:serverpod/serverpod.dart' as _is;

/// One line the speaker said, in the speaker's language.
abstract class CaptionLine
    implements _is.TableRow<int?>, _is.ProtocolSerialization {
  CaptionLine._({
    this.id,
    required this.roomId,
    required this.seq,
    required this.sourceLanguage,
    required this.text,
    required this.createdAt,
  });

  factory CaptionLine({
    int? id,
    required int roomId,
    required int seq,
    required String sourceLanguage,
    required String text,
    required DateTime createdAt,
  }) = _CaptionLineImpl;

  factory CaptionLine.fromJson(Map<String, dynamic> jsonSerialization) {
    return CaptionLine(
      id: jsonSerialization['id'] as int?,
      roomId: jsonSerialization['roomId'] as int,
      seq: jsonSerialization['seq'] as int,
      sourceLanguage: jsonSerialization['sourceLanguage'] as String,
      text: jsonSerialization['text'] as String,
      createdAt: _is.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  static final t = CaptionLineTable();

  static const db = CaptionLineRepository._();

  @override
  int? id;

  int roomId;

  /// Order of the line inside the room, starting at 1.
  int seq;

  String sourceLanguage;

  String text;

  DateTime createdAt;

  @override
  _is.Table<int?> get table => t;

  /// Returns a shallow copy of this [CaptionLine]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  CaptionLine copyWith({
    int? id,
    int? roomId,
    int? seq,
    String? sourceLanguage,
    String? text,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CaptionLine',
      if (id != null) 'id': id,
      'roomId': roomId,
      'seq': seq,
      'sourceLanguage': sourceLanguage,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CaptionLine',
      if (id != null) 'id': id,
      'roomId': roomId,
      'seq': seq,
      'sourceLanguage': sourceLanguage,
      'text': text,
      'createdAt': createdAt.toJson(),
    };
  }

  static CaptionLineInclude include() {
    return CaptionLineInclude._();
  }

  static CaptionLineIncludeList includeList({
    _is.WhereExpressionBuilder<CaptionLineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CaptionLineTable>? orderBy,
    _is.OrderByListBuilder<CaptionLineTable>? orderByList,
    CaptionLineInclude? include,
  }) {
    return CaptionLineIncludeList._(
      where: where,
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CaptionLine.t),
      orderByList: orderByList?.call(CaptionLine.t),
      include: include,
    );
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _CaptionLineImpl extends CaptionLine {
  _CaptionLineImpl({
    int? id,
    required int roomId,
    required int seq,
    required String sourceLanguage,
    required String text,
    required DateTime createdAt,
  }) : super._(
         id: id,
         roomId: roomId,
         seq: seq,
         sourceLanguage: sourceLanguage,
         text: text,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [CaptionLine]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  CaptionLine copyWith({
    Object? id = _Undefined,
    int? roomId,
    int? seq,
    String? sourceLanguage,
    String? text,
    DateTime? createdAt,
  }) {
    return CaptionLine(
      id: id is int? ? id : this.id,
      roomId: roomId ?? this.roomId,
      seq: seq ?? this.seq,
      sourceLanguage: sourceLanguage ?? this.sourceLanguage,
      text: text ?? this.text,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class CaptionLineUpdateTable extends _is.UpdateTable<CaptionLineTable> {
  CaptionLineUpdateTable(super.table);

  _is.ColumnValue<int, int> roomId(int value) => _is.ColumnValue(
    table.roomId,
    value,
  );

  _is.ColumnValue<int, int> seq(int value) => _is.ColumnValue(
    table.seq,
    value,
  );

  _is.ColumnValue<String, String> sourceLanguage(String value) =>
      _is.ColumnValue(
        table.sourceLanguage,
        value,
      );

  _is.ColumnValue<String, String> text(String value) => _is.ColumnValue(
    table.text,
    value,
  );

  _is.ColumnValue<DateTime, DateTime> createdAt(DateTime value) =>
      _is.ColumnValue(
        table.createdAt,
        value,
      );
}

class CaptionLineTable extends _is.Table<int?> {
  CaptionLineTable({super.tableRelation}) : super(tableName: 'caption_line') {
    updateTable = CaptionLineUpdateTable(this);
    roomId = _is.ColumnInt(
      'roomId',
      this,
    );
    seq = _is.ColumnInt(
      'seq',
      this,
    );
    sourceLanguage = _is.ColumnString(
      'sourceLanguage',
      this,
    );
    text = _is.ColumnString(
      'text',
      this,
    );
    createdAt = _is.ColumnDateTime(
      'createdAt',
      this,
    );
  }

  late final CaptionLineUpdateTable updateTable;

  late final _is.ColumnInt roomId;

  /// Order of the line inside the room, starting at 1.
  late final _is.ColumnInt seq;

  late final _is.ColumnString sourceLanguage;

  late final _is.ColumnString text;

  late final _is.ColumnDateTime createdAt;

  @override
  List<_is.Column> get columns => [
    id,
    roomId,
    seq,
    sourceLanguage,
    text,
    createdAt,
  ];
}

class CaptionLineInclude extends _is.IncludeObject {
  CaptionLineInclude._();

  @override
  Map<String, _is.Include?> get includes => {};

  @override
  _is.Table<int?> get table => CaptionLine.t;
}

class CaptionLineIncludeList extends _is.IncludeList {
  CaptionLineIncludeList._({
    _is.WhereExpressionBuilder<CaptionLineTable>? where,
    super.limit,
    super.offset,
    super.orderBy,
    super.orderByList,
    super.include,
  }) {
    super.where = where?.call(CaptionLine.t);
  }

  @override
  Map<String, _is.Include?> get includes => include?.includes ?? {};

  @override
  _is.Table<int?> get table => CaptionLine.t;
}

class CaptionLineRepository {
  const CaptionLineRepository._();

  /// Returns a list of [CaptionLine]s matching the given query parameters.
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
  Future<List<CaptionLine>> find(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CaptionLineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CaptionLineTable>? orderBy,
    _is.OrderByListBuilder<CaptionLineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.find<CaptionLine>(
      where: where?.call(CaptionLine.t),
      orderBy: orderBy?.call(CaptionLine.t),
      orderByList: orderByList?.call(CaptionLine.t),
      limit: limit,
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Emits [CaptionLine]s matching the given query parameters every time the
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
  /// to that set. Pass [Table] instances such as `CaptionLine.t`.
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
  _ida.Stream<List<CaptionLine>> watch(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CaptionLineTable>? where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CaptionLineTable>? orderBy,
    _is.OrderByListBuilder<CaptionLineTable>? orderByList,
    Duration? throttle = const Duration(milliseconds: 30),
    Iterable<_is.Table>? alsoTriggerOnTables,
  }) {
    return session.db.watch<CaptionLine>(
      where: where?.call(CaptionLine.t),
      orderBy: orderBy?.call(CaptionLine.t),
      orderByList: orderByList?.call(CaptionLine.t),
      limit: limit,
      offset: offset,
      throttle: throttle,
      alsoTriggerOnTables: alsoTriggerOnTables,
    );
  }

  /// Returns the first matching [CaptionLine] matching the given query parameters.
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
  Future<CaptionLine?> findFirstRow(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CaptionLineTable>? where,
    int? offset,
    _is.OrderByBuilder<CaptionLineTable>? orderBy,
    _is.OrderByListBuilder<CaptionLineTable>? orderByList,
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findFirstRow<CaptionLine>(
      where: where?.call(CaptionLine.t),
      orderBy: orderBy?.call(CaptionLine.t),
      orderByList: orderByList?.call(CaptionLine.t),
      offset: offset,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Finds a single [CaptionLine] by its [id] or null if no such row exists.
  Future<CaptionLine?> findById(
    _is.DatabaseSession session,
    int id, {
    _is.Transaction? transaction,
    _is.LockMode? lockMode,
    _is.LockBehavior? lockBehavior,
  }) async {
    return session.db.findById<CaptionLine>(
      id,
      transaction: transaction,
      lockMode: lockMode,
      lockBehavior: lockBehavior,
    );
  }

  /// Inserts all [CaptionLine]s in the list and returns the inserted rows.
  ///
  /// The returned [CaptionLine]s will have their `id` fields set.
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
  Future<List<CaptionLine>> insert(
    _is.DatabaseSession session,
    List<CaptionLine> rows, {
    _is.Transaction? transaction,
    bool ignoreConflicts = false,
    bool noReturn = false,
  }) async {
    return session.db.insert<CaptionLine>(
      rows,
      transaction: transaction,
      ignoreConflicts: ignoreConflicts,
      noReturn: noReturn,
    );
  }

  /// Inserts a single [CaptionLine] and returns the inserted row.
  ///
  /// The returned [CaptionLine] will have its `id` field set.
  Future<CaptionLine> insertRow(
    _is.DatabaseSession session,
    CaptionLine row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.insertRow<CaptionLine>(
      row,
      transaction: transaction,
    );
  }

  /// Upserts all [CaptionLine]s in the list and returns the resulting rows.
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
  /// The returned [CaptionLine]s will have their `id` fields set.
  ///
  /// This is an atomic operation, meaning that if one of the rows fails,
  /// none of the rows will be affected.
  ///
  /// If [noReturn] is set to `true`, the resulting rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CaptionLine>> upsert(
    _is.DatabaseSession session,
    List<CaptionLine> rows, {
    required _is.ColumnSelections<CaptionLineTable> conflictColumns,
    _is.ColumnSelections<CaptionLineTable>? updateColumns,
    _is.WhereExpressionBuilder<CaptionLineTable>? updateWhere,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.upsert<CaptionLine>(
      rows,
      conflictColumns: conflictColumns(CaptionLine.t),
      updateColumns: updateColumns?.call(CaptionLine.t),
      updateWhere: updateWhere?.call(CaptionLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Upserts a single [CaptionLine] and returns the resulting row.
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
  /// The returned [CaptionLine] will have its `id` field set.
  Future<CaptionLine?> upsertRow(
    _is.DatabaseSession session,
    CaptionLine row, {
    required _is.ColumnSelections<CaptionLineTable> conflictColumns,
    _is.ColumnSelections<CaptionLineTable>? updateColumns,
    _is.WhereExpressionBuilder<CaptionLineTable>? updateWhere,
    _is.Transaction? transaction,
  }) async {
    return session.db.upsertRow<CaptionLine>(
      row,
      conflictColumns: conflictColumns(CaptionLine.t),
      updateColumns: updateColumns?.call(CaptionLine.t),
      updateWhere: updateWhere?.call(CaptionLine.t),
      transaction: transaction,
    );
  }

  /// Updates all [CaptionLine]s in the list and returns the updated rows. If
  /// [columns] is provided, only those columns will be updated. Defaults to
  /// all columns.
  /// This is an atomic operation, meaning that if one of the rows fails to
  /// update, none of the rows will be updated.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CaptionLine>> update(
    _is.DatabaseSession session,
    List<CaptionLine> rows, {
    _is.ColumnSelections<CaptionLineTable>? columns,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.update<CaptionLine>(
      rows,
      columns: columns?.call(CaptionLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Updates a single [CaptionLine]. The row needs to have its id set.
  /// Optionally, a list of [columns] can be provided to only update those
  /// columns. Defaults to all columns.
  Future<CaptionLine> updateRow(
    _is.DatabaseSession session,
    CaptionLine row, {
    _is.ColumnSelections<CaptionLineTable>? columns,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateRow<CaptionLine>(
      row,
      columns: columns?.call(CaptionLine.t),
      transaction: transaction,
    );
  }

  /// Updates a single [CaptionLine] by its [id] with the specified [columnValues].
  /// Returns the updated row or null if no row with the given id exists.
  Future<CaptionLine?> updateById(
    _is.DatabaseSession session,
    int id, {
    required _is.ColumnValueListBuilder<CaptionLineUpdateTable> columnValues,
    _is.Transaction? transaction,
  }) async {
    return session.db.updateById<CaptionLine>(
      id,
      columnValues: columnValues(CaptionLine.t.updateTable),
      transaction: transaction,
    );
  }

  /// Updates all [CaptionLine]s matching the [where] expression with the specified [columnValues].
  /// Returns the list of updated rows.
  ///
  /// If [noReturn] is set to `true`, the updated rows are not read back from
  /// the database and an empty list is returned. This avoids the overhead of
  /// transferring and deserializing the rows when the result is not needed.
  Future<List<CaptionLine>> updateWhere(
    _is.DatabaseSession session, {
    required _is.ColumnValueListBuilder<CaptionLineUpdateTable> columnValues,
    required _is.WhereExpressionBuilder<CaptionLineTable> where,
    int? limit,
    int? offset,
    _is.OrderByBuilder<CaptionLineTable>? orderBy,
    _is.OrderByListBuilder<CaptionLineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.updateWhere<CaptionLine>(
      columnValues: columnValues(CaptionLine.t.updateTable),
      where: where(CaptionLine.t),
      limit: limit,
      offset: offset,
      orderBy: orderBy?.call(CaptionLine.t),
      orderByList: orderByList?.call(CaptionLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes all [CaptionLine]s in the list and returns the deleted rows.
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
  Future<List<CaptionLine>> delete(
    _is.DatabaseSession session,
    List<CaptionLine> rows, {
    _is.OrderByBuilder<CaptionLineTable>? orderBy,
    _is.OrderByListBuilder<CaptionLineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.delete<CaptionLine>(
      rows,
      orderBy: orderBy?.call(CaptionLine.t),
      orderByList: orderByList?.call(CaptionLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Deletes a single [CaptionLine].
  Future<CaptionLine> deleteRow(
    _is.DatabaseSession session,
    CaptionLine row, {
    _is.Transaction? transaction,
  }) async {
    return session.db.deleteRow<CaptionLine>(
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
  Future<List<CaptionLine>> deleteWhere(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CaptionLineTable> where,
    _is.OrderByBuilder<CaptionLineTable>? orderBy,
    _is.OrderByListBuilder<CaptionLineTable>? orderByList,
    _is.Transaction? transaction,
    bool noReturn = false,
  }) async {
    return session.db.deleteWhere<CaptionLine>(
      where: where(CaptionLine.t),
      orderBy: orderBy?.call(CaptionLine.t),
      orderByList: orderByList?.call(CaptionLine.t),
      transaction: transaction,
      noReturn: noReturn,
    );
  }

  /// Counts the number of rows matching the [where] expression. If omitted,
  /// will return the count of all rows in the table.
  Future<int> count(
    _is.DatabaseSession session, {
    _is.WhereExpressionBuilder<CaptionLineTable>? where,
    int? limit,
    _is.Transaction? transaction,
  }) async {
    return session.db.count<CaptionLine>(
      where: where?.call(CaptionLine.t),
      limit: limit,
      transaction: transaction,
    );
  }

  /// Acquires row-level locks on [CaptionLine] rows matching the [where] expression.
  Future<void> lockRows(
    _is.DatabaseSession session, {
    required _is.WhereExpressionBuilder<CaptionLineTable> where,
    required _is.LockMode lockMode,
    required _is.Transaction transaction,
    _is.LockBehavior lockBehavior = _is.LockBehavior.wait,
  }) async {
    return session.db.lockRows<CaptionLine>(
      where: where(CaptionLine.t),
      lockMode: lockMode,
      lockBehavior: lockBehavior,
      transaction: transaction,
    );
  }
}
