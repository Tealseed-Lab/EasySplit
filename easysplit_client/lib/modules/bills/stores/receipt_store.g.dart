// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'receipt_store.dart';

// **************************************************************************
// StoreGenerator
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, unnecessary_brace_in_string_interps, unnecessary_lambdas, prefer_expression_function_bodies, lines_longer_than_80_chars, avoid_as, avoid_annotating_with_dynamic, no_leading_underscores_for_local_identifiers

mixin _$ReceiptStore on ReceiptStoreBase, Store {
  Computed<int>? _$validItemsCountComputed;

  @override
  int get validItemsCount =>
      (_$validItemsCountComputed ??= Computed<int>(() => super.validItemsCount,
              name: 'ReceiptStoreBase.validItemsCount'))
          .value;
  Computed<int>? _$assignedItemsCountComputed;

  @override
  int get assignedItemsCount => (_$assignedItemsCountComputed ??= Computed<int>(
          () => super.assignedItemsCount,
          name: 'ReceiptStoreBase.assignedItemsCount'))
      .value;
  Computed<int>? _$sharedByAllCountComputed;

  @override
  int get sharedByAllCount => (_$sharedByAllCountComputed ??= Computed<int>(
          () => super.sharedByAllCount,
          name: 'ReceiptStoreBase.sharedByAllCount'))
      .value;

  late final _$_itemsAtom =
      Atom(name: 'ReceiptStoreBase._items', context: context);

  ObservableList<ReceiptItem> get items {
    _$_itemsAtom.reportRead();
    return super._items;
  }

  @override
  ObservableList<ReceiptItem> get _items => items;

  @override
  set _items(ObservableList<ReceiptItem> value) {
    _$_itemsAtom.reportWrite(value, super._items, () {
      super._items = value;
    });
  }

  late final _$_additionalChargesAtom =
      Atom(name: 'ReceiptStoreBase._additionalCharges', context: context);

  ObservableList<ReceiptCharge> get additionalCharges {
    _$_additionalChargesAtom.reportRead();
    return super._additionalCharges;
  }

  @override
  ObservableList<ReceiptCharge> get _additionalCharges => additionalCharges;

  @override
  set _additionalCharges(ObservableList<ReceiptCharge> value) {
    _$_additionalChargesAtom.reportWrite(value, super._additionalCharges, () {
      super._additionalCharges = value;
    });
  }

  late final _$_additionalDiscountsAtom =
      Atom(name: 'ReceiptStoreBase._additionalDiscounts', context: context);

  ObservableList<ReceiptCharge> get additionalDiscounts {
    _$_additionalDiscountsAtom.reportRead();
    return super._additionalDiscounts;
  }

  @override
  ObservableList<ReceiptCharge> get _additionalDiscounts => additionalDiscounts;

  @override
  set _additionalDiscounts(ObservableList<ReceiptCharge> value) {
    _$_additionalDiscountsAtom.reportWrite(value, super._additionalDiscounts,
        () {
      super._additionalDiscounts = value;
    });
  }

  late final _$_totalAtom =
      Atom(name: 'ReceiptStoreBase._total', context: context);

  num get total {
    _$_totalAtom.reportRead();
    return super._total;
  }

  @override
  num get _total => total;

  @override
  set _total(num value) {
    _$_totalAtom.reportWrite(value, super._total, () {
      super._total = value;
    });
  }

  late final _$_oldTotalAtom =
      Atom(name: 'ReceiptStoreBase._oldTotal', context: context);

  num get oldTotal {
    _$_oldTotalAtom.reportRead();
    return super._oldTotal;
  }

  @override
  num get _oldTotal => oldTotal;

  @override
  set _oldTotal(num value) {
    _$_oldTotalAtom.reportWrite(value, super._oldTotal, () {
      super._oldTotal = value;
    });
  }

  late final _$_receiptLinkAtom =
      Atom(name: 'ReceiptStoreBase._receiptLink', context: context);

  String? get receiptLink {
    _$_receiptLinkAtom.reportRead();
    return super._receiptLink;
  }

  @override
  String? get _receiptLink => receiptLink;

  @override
  set _receiptLink(String? value) {
    _$_receiptLinkAtom.reportWrite(value, super._receiptLink, () {
      super._receiptLink = value;
    });
  }

  late final _$_itemAssignmentsAtom =
      Atom(name: 'ReceiptStoreBase._itemAssignments', context: context);

  ObservableMap<int, ObservableList<int>> get itemAssignments {
    _$_itemAssignmentsAtom.reportRead();
    return super._itemAssignments;
  }

  @override
  ObservableMap<int, ObservableList<int>> get _itemAssignments =>
      itemAssignments;

  @override
  set _itemAssignments(ObservableMap<int, ObservableList<int>> value) {
    _$_itemAssignmentsAtom.reportWrite(value, super._itemAssignments, () {
      super._itemAssignments = value;
    });
  }

  late final _$_imageWidthAtom =
      Atom(name: 'ReceiptStoreBase._imageWidth', context: context);

  double get imageWidth {
    _$_imageWidthAtom.reportRead();
    return super._imageWidth;
  }

  @override
  double get _imageWidth => imageWidth;

  @override
  set _imageWidth(double value) {
    _$_imageWidthAtom.reportWrite(value, super._imageWidth, () {
      super._imageWidth = value;
    });
  }

  late final _$_imageHeightAtom =
      Atom(name: 'ReceiptStoreBase._imageHeight', context: context);

  double get imageHeight {
    _$_imageHeightAtom.reportRead();
    return super._imageHeight;
  }

  @override
  double get _imageHeight => imageHeight;

  @override
  set _imageHeight(double value) {
    _$_imageHeightAtom.reportWrite(value, super._imageHeight, () {
      super._imageHeight = value;
    });
  }

  late final _$_isImageSavedVisibleAtom =
      Atom(name: 'ReceiptStoreBase._isImageSavedVisible', context: context);

  bool get isImageSavedVisible {
    _$_isImageSavedVisibleAtom.reportRead();
    return super._isImageSavedVisible;
  }

  @override
  bool get _isImageSavedVisible => isImageSavedVisible;

  @override
  set _isImageSavedVisible(bool value) {
    _$_isImageSavedVisibleAtom.reportWrite(value, super._isImageSavedVisible,
        () {
      super._isImageSavedVisible = value;
    });
  }

  late final _$ReceiptStoreBaseActionController =
      ActionController(name: 'ReceiptStoreBase', context: context);

  @override
  void calculateImageDimensions() {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.calculateImageDimensions');
    try {
      return super.calculateImageDimensions();
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setImageDimensions(double width, double height) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.setImageDimensions');
    try {
      return super.setImageDimensions(width, height);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setEmptyReceiptData() {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.setEmptyReceiptData');
    try {
      return super.setEmptyReceiptData();
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setReceiptData(Map<String, dynamic> data) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.setReceiptData');
    try {
      return super.setReceiptData(data);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void setReceiptLink(String? link) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.setReceiptLink');
    try {
      return super.setReceiptLink(link);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void addItem({required String name, required num price}) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.addItem');
    try {
      return super.addItem(name: name, price: price);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void updateItem(int index, ReceiptItem newItem) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.updateItem');
    try {
      return super.updateItem(index, newItem);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void updateCharge(int index, ReceiptCharge newCharge) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.updateCharge');
    try {
      return super.updateCharge(index, newCharge);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void updateDiscount(int index, ReceiptCharge newDiscount) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.updateDiscount');
    try {
      return super.updateDiscount(index, newDiscount);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void calculateTotal() {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.calculateTotal');
    try {
      return super.calculateTotal();
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void updateOldTotal() {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.updateOldTotal');
    try {
      return super.updateOldTotal();
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void assignPersonToItem(int itemIndex, int personId) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.assignPersonToItem');
    try {
      return super.assignPersonToItem(itemIndex, personId);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void removePersonFromItem(int itemIndex, int personId) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.removePersonFromItem');
    try {
      return super.removePersonFromItem(itemIndex, personId);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void assignAllPeopleToItem(int itemIndex) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.assignAllPeopleToItem');
    try {
      return super.assignAllPeopleToItem(itemIndex);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void clearAssignmentsFromItem(int itemIndex) {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.clearAssignmentsFromItem');
    try {
      return super.clearAssignmentsFromItem(itemIndex);
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void showImageSaved() {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.showImageSaved');
    try {
      return super.showImageSaved();
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void _hideImageSaved() {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase._hideImageSaved');
    try {
      return super._hideImageSaved();
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  void cleanupItemAssignments() {
    final _$actionInfo = _$ReceiptStoreBaseActionController.startAction(
        name: 'ReceiptStoreBase.cleanupItemAssignments');
    try {
      return super.cleanupItemAssignments();
    } finally {
      _$ReceiptStoreBaseActionController.endAction(_$actionInfo);
    }
  }

  @override
  String toString() {
    return '''
validItemsCount: ${validItemsCount},
assignedItemsCount: ${assignedItemsCount},
sharedByAllCount: ${sharedByAllCount}
    ''';
  }
}
