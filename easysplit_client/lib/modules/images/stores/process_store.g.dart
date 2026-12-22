// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'process_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ProcessStore on ProcessStoreBase, Store {
  late final _$_showAnimationBarAtom =
      Atom(name: 'ProcessStoreBase._showAnimationBar', context: context);

  bool get showAnimationBar {
    _$_showAnimationBarAtom.reportRead();
    return super._showAnimationBar;
  }

  @override
  bool get _showAnimationBar => showAnimationBar;

  @override
  set _showAnimationBar(bool value) {
    _$_showAnimationBarAtom.reportWrite(value, super._showAnimationBar, () {
      super._showAnimationBar = value;
    });
  }

  late final _$_loopingLastTextAtom =
      Atom(name: 'ProcessStoreBase._loopingLastText', context: context);

  bool get loopingLastText {
    _$_loopingLastTextAtom.reportRead();
    return super._loopingLastText;
  }

  @override
  bool get _loopingLastText => loopingLastText;

  @override
  set _loopingLastText(bool value) {
    _$_loopingLastTextAtom.reportWrite(value, super._loopingLastText, () {
      super._loopingLastText = value;
    });
  }

  late final _$ProcessStoreBaseActionController =
      ActionController(name: 'ProcessStoreBase', context: context);

  @override
  void setLoopingLastText(bool value) {
    final _$actionInfo = _$ProcessStoreBaseActionController.startAction(
        name: 'ProcessStoreBase.setLoopingLastText');
    try {
      return super.setLoopingLastText(value);
    } finally {
      _$ProcessStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setShowAnimationBar(bool value) {
    final _$actionInfo = _$ProcessStoreBaseActionController.startAction(
        name: 'ProcessStoreBase.setShowAnimationBar');
    try {
      return super.setShowAnimationBar(value);
    } finally {
      _$ProcessStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
