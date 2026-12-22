// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'history_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$HistoryStore on HistoryStoreBase, Store {
  late final _$_historiesAtom =
      Atom(name: 'HistoryStoreBase._histories', context: context);

  ObservableList<History> get histories {
    _$_historiesAtom.reportRead();
    return super._histories;
  }

  @override
  ObservableList<History> get _histories => histories;

  @override
  set _histories(ObservableList<History> value) {
    _$_historiesAtom.reportWrite(value, super._histories, () {
      super._histories = value;
    });
  }

  late final _$_lastHistoryAtom =
      Atom(name: 'HistoryStoreBase._lastHistory', context: context);

  History? get lastHistory {
    _$_lastHistoryAtom.reportRead();
    return super._lastHistory;
  }

  @override
  History? get _lastHistory => lastHistory;

  @override
  set _lastHistory(History? value) {
    _$_lastHistoryAtom.reportWrite(value, super._lastHistory, () {
      super._lastHistory = value;
    });
  }

  late final _$loadHistoriesAsyncAction =
      AsyncAction('HistoryStoreBase.loadHistories', context: context);

  @override
  Future<void> loadHistories() {
    return _$loadHistoriesAsyncAction.run(() => super.loadHistories());
  }

  late final _$loadLastHistoryAsyncAction =
      AsyncAction('HistoryStoreBase.loadLastHistory', context: context);

  @override
  Future<void> loadLastHistory() {
    return _$loadLastHistoryAsyncAction.run(() => super.loadLastHistory());
  }

  late final _$saveHistoryAsyncAction =
      AsyncAction('HistoryStoreBase.saveHistory', context: context);

  @override
  Future<void> saveHistory(
      Uint8List imageBytes,
      String items,
      String additionalCharges,
      String additionalDiscounts,
      double total,
      String friendsList,
      String? location) {
    return _$saveHistoryAsyncAction.run(() => super.saveHistory(
        imageBytes,
        items,
        additionalCharges,
        additionalDiscounts,
        total,
        friendsList,
        location));
  }

  late final _$deleteHistoryAsyncAction =
      AsyncAction('HistoryStoreBase.deleteHistory', context: context);

  @override
  Future<void> deleteHistory(int id) {
    return _$deleteHistoryAsyncAction.run(() => super.deleteHistory(id));
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
