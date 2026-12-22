// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'item_card_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ItemCardStore on ItemCardStoreBase, Store {
  late final _$_isOverlayVisibleAtom =
      Atom(name: 'ItemCardStoreBase._isOverlayVisible', context: context);

  bool get isOverlayVisible {
    _$_isOverlayVisibleAtom.reportRead();
    return super._isOverlayVisible;
  }

  @override
  bool get _isOverlayVisible => isOverlayVisible;

  @override
  set _isOverlayVisible(bool value) {
    _$_isOverlayVisibleAtom.reportWrite(value, super._isOverlayVisible, () {
      super._isOverlayVisible = value;
    });
  }

  late final _$_selectedItemAtom =
      Atom(name: 'ItemCardStoreBase._selectedItem', context: context);

  ReceiptItem? get selectedItem {
    _$_selectedItemAtom.reportRead();
    return super._selectedItem;
  }

  @override
  ReceiptItem? get _selectedItem => selectedItem;

  @override
  set _selectedItem(ReceiptItem? value) {
    _$_selectedItemAtom.reportWrite(value, super._selectedItem, () {
      super._selectedItem = value;
    });
  }

  late final _$ItemCardStoreBaseActionController =
      ActionController(name: 'ItemCardStoreBase', context: context);

  @override
  void showOverlay(ReceiptItem item) {
    final _$actionInfo = _$ItemCardStoreBaseActionController.startAction(
        name: 'ItemCardStoreBase.showOverlay');
    try {
      return super.showOverlay(item);
    } finally {
      _$ItemCardStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void hideOverlay() {
    final _$actionInfo = _$ItemCardStoreBaseActionController.startAction(
        name: 'ItemCardStoreBase.hideOverlay');
    try {
      return super.hideOverlay();
    } finally {
      _$ItemCardStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''

    ''';
  }
}
