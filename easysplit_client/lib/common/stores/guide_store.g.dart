// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'guide_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$GuideStore on GuideStoreBase, Store {
  late final _$_homeGuideStateAtom =
      Atom(name: 'GuideStoreBase._homeGuideState', context: context);

  GuideState get homeGuideState {
    _$_homeGuideStateAtom.reportRead();
    return super._homeGuideState;
  }

  @override
  GuideState get _homeGuideState => homeGuideState;

  @override
  set _homeGuideState(GuideState value) {
    _$_homeGuideStateAtom.reportWrite(value, super._homeGuideState, () {
      super._homeGuideState = value;
    });
  }

  late final _$_splitGuideStateAtom =
      Atom(name: 'GuideStoreBase._splitGuideState', context: context);

  GuideState get splitGuideState {
    _$_splitGuideStateAtom.reportRead();
    return super._splitGuideState;
  }

  @override
  GuideState get _splitGuideState => splitGuideState;

  @override
  set _splitGuideState(GuideState value) {
    _$_splitGuideStateAtom.reportWrite(value, super._splitGuideState, () {
      super._splitGuideState = value;
    });
  }

  late final _$_isSampleHelpDismissedAtom =
      Atom(name: 'GuideStoreBase._isSampleHelpDismissed', context: context);

  bool get isSampleHelpDismissed {
    _$_isSampleHelpDismissedAtom.reportRead();
    return super._isSampleHelpDismissed;
  }

  @override
  bool get _isSampleHelpDismissed => isSampleHelpDismissed;

  @override
  set _isSampleHelpDismissed(bool value) {
    _$_isSampleHelpDismissedAtom
        .reportWrite(value, super._isSampleHelpDismissed, () {
      super._isSampleHelpDismissed = value;
    });
  }

  late final _$setHomeGuideViewedAsyncAction =
      AsyncAction('GuideStoreBase.setHomeGuideViewed', context: context);

  @override
  Future<void> setHomeGuideViewed() {
    return _$setHomeGuideViewedAsyncAction
        .run(() => super.setHomeGuideViewed());
  }

  late final _$setSplitGuideViewedAsyncAction =
      AsyncAction('GuideStoreBase.setSplitGuideViewed', context: context);

  @override
  Future<void> setSplitGuideViewed() {
    return _$setSplitGuideViewedAsyncAction
        .run(() => super.setSplitGuideViewed());
  }

  late final _$dismissSampleHelpAsyncAction =
      AsyncAction('GuideStoreBase.dismissSampleHelp', context: context);

  @override
  Future<void> dismissSampleHelp() {
    return _$dismissSampleHelpAsyncAction.run(() => super.dismissSampleHelp());
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
