import 'dart:async';

import 'package:easysplit_flutter/common/models/receipt/receipt_charge.dart';
import 'package:easysplit_flutter/common/models/receipt/receipt_item.dart';
import 'package:easysplit_flutter/common/services/log_service.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/friends/stores/friend_store.dart';
import 'package:easysplit_flutter/modules/friends/utils/friend_with_bill_utils.dart';
import 'package:flutter/material.dart';
import 'package:injectable/injectable.dart';
import 'package:mobx/mobx.dart';

part 'receipt_store.g.dart';

@Singleton()
class ReceiptStore = ReceiptStoreBase with _$ReceiptStore;

abstract class ReceiptStoreBase with Store {
  // Looked up lazily, not injected: FriendStore loads friends from the
  // database when created, and this eager singleton is created before the
  // database is opened (see initializeDependencies).
  FriendStore get _friendStore => locator<FriendStore>();

  @readonly
  ObservableList<ReceiptItem> _items = ObservableList<ReceiptItem>();

  @readonly
  ObservableList<ReceiptCharge> _additionalCharges =
      ObservableList<ReceiptCharge>();

  /// Amounts are negative.
  @readonly
  ObservableList<ReceiptCharge> _additionalDiscounts =
      ObservableList<ReceiptCharge>();

  @readonly
  num _total = 0.0;

  @readonly
  num _oldTotal = 0.0;

  @readonly
  String? _receiptLink;

  @readonly
  ObservableMap<int, ObservableList<int>> _itemAssignments =
      ObservableMap<int, ObservableList<int>>();

  @readonly
  double _imageWidth = 0.0;

  @readonly
  double _imageHeight = 0.0;

  @readonly
  bool _isImageSavedVisible = false;

  Map<String, dynamic> emptyReceiptData = BillImageConstants.emptyReceiptData;

  @computed
  int get validItemsCount => _items.where((item) => !item.isRemoved).length;

  @computed
  int get assignedItemsCount => _items.where((item) {
        int index = _items.indexOf(item);
        return !item.isRemoved &&
            (_itemAssignments[index]?.isNotEmpty ?? false);
      }).length;

  @computed
  int get sharedByAllCount => _items.where((item) {
        int index = _items.indexOf(item);
        return !item.isRemoved &&
            _itemAssignments[index]?.length ==
                _friendStore.selectedFriendsCount &&
            _friendStore.selectedFriendsCount > 0;
      }).length;

  @action
  void calculateImageDimensions() {
    double bottomBillHeight = calculateBottomBillHeight();
    double assigneeHeight = _items.fold(0.0, (previousValue, item) {
      int index = _items.indexOf(item);
      int? assignmentLength = _itemAssignments[index]?.length;

      if (assignmentLength == null || assignmentLength == 0) {
        return previousValue; // Skip _items with no assignments
      }

      if (assignmentLength <= 8) {
        // If shared by all, use 22, otherwise 24
        return previousValue +
            (assignmentLength == _friendStore.selectedFriendsCount
                ? 22.0
                : 24.0);
      } else {
        // If more than 8
        return previousValue +
            (assignmentLength == _friendStore.selectedFriendsCount
                ? 22.0
                : 54.0);
      }
    });
    double itemNamesHeight = calculateItemNamesHeight();
    double height = bottomBillHeight +
        BillImageConstants.baseHeight +
        assigneeHeight +
        itemNamesHeight;
    LogService.i(
        'Bottom Bill Height: $bottomBillHeight; Assignee Height: $assigneeHeight; Item Names Height: $itemNamesHeight; Total Height: $height');
    setImageDimensions(BillImageConstants.baseWidth, height);
  }

  double calculateBottomBillHeight() {
    List<String> friendNames = _friendStore.friends
        .where((friend) => friend.isSelected)
        .map((friend) => friend.name)
        .toList();

    List<String> friendBillAmounts = _friendStore.friends
        .where((friend) => friend.isSelected)
        .map((friend) =>
            '\$${calculatePersonBill(friend.id).toStringAsFixed(2)}')
        .toList();

    double maxWidth = BillImageConstants.baseWidth - 32; // Considering padding

    return calculateTotalHeight(friendNames, friendBillAmounts, maxWidth);
  }

  double calculateItemNamesHeight() {
    double totalHeight = validItemsCount * 21;
    final textPainter = TextPainter(
      textDirection: TextDirection.ltr,
      textAlign: TextAlign.left,
      maxLines: 2,
    );

    for (var item in _items.where((item) => !item.isRemoved)) {
      textPainter.text = TextSpan(
        text: item.name,
        style: BillImageConstants.textStyle,
      );

      textPainter.layout(maxWidth: BillImageConstants.itemTextWidth);

      double lines =
          textPainter.size.height / BillImageConstants.itemLineHeight;
      lines = lines > 1.05 ? 2 : 1;

      if (lines > 1) {
        totalHeight += BillImageConstants.itemLineHeight * 2 - 1;
      } else {
        totalHeight += BillImageConstants.itemLineHeight;
      }
    }
    return totalHeight;
  }

  @action
  void setImageDimensions(double width, double height) {
    _imageWidth = width;
    _imageHeight = height;
  }

  @action
  void setEmptyReceiptData() {
    setReceiptData(emptyReceiptData);
  }

  /// Loads a receipt from its JSON form: the API's `data` object, or a saved
  /// history (`items`, `additional_charges`, `additional_discounts`,
  /// `location`).
  @action
  void setReceiptData(Map<String, dynamic> data) {
    LogService.i('Setting receipt data');
    _items = ObservableList.of(_parseList(data['items'], ReceiptItem.fromJson));
    _additionalCharges = ObservableList.of(
        _parseList(data['additional_charges'], ReceiptCharge.fromJson));
    _additionalDiscounts = ObservableList.of(
        _parseList(data['additional_discounts'], ReceiptCharge.fromJson));
    _receiptLink = data['location'];
    calculateTotal();
    _itemAssignments.clear();
  }

  @action
  void setReceiptLink(String? link) {
    _receiptLink = link;
  }

  static List<T> _parseList<T>(
          Object? json, T Function(Map<String, dynamic>) fromJson) =>
      [for (final e in json as List) fromJson(Map<String, dynamic>.from(e))];

  /// Adds an item with the next free key.
  @action
  void addItem({required String name, required num price}) {
    LogService.i('Adding new item.');
    _items.add(ReceiptItem(key: _getMaxKey() + 1, name: name, price: price));
    calculateTotal();
  }

  int _getMaxKey() {
    return _items.map((item) => item.key).fold(0, (a, b) => a > b ? a : b);
  }

  @action
  void updateItem(int index, ReceiptItem newItem) {
    LogService.i('Updating item with index $index.');
    _items[index] = newItem;
    calculateTotal();
  }

  @action
  void updateCharge(int index, ReceiptCharge newCharge) {
    LogService.i('Updating charge with index $index.');
    _additionalCharges[index] = newCharge;
    calculateTotal();
  }

  @action
  void updateDiscount(int index, ReceiptCharge newDiscount) {
    LogService.i('Updating discount with index $index.');
    _additionalDiscounts[index] = newDiscount;
    calculateTotal();
  }

  @action
  void calculateTotal() {
    _oldTotal = _total; // Store the old _total before calculating the new one

    num subtotal = _items.fold(0.0, (sum, item) => sum + item.price);
    num totalCharges =
        _additionalCharges.fold(0.0, (sum, charge) => sum + charge.amount);
    num totalDiscounts = _additionalDiscounts.fold(
        0.0, (sum, discount) => sum + discount.amount);

    _total = subtotal + totalCharges + totalDiscounts;
  }

  @action
  void updateOldTotal() {
    _oldTotal = _total;
  }

  @action
  void assignPersonToItem(int itemIndex, int personId) {
    _itemAssignments.putIfAbsent(itemIndex, () => ObservableList<int>());
    if (!_itemAssignments[itemIndex]!.contains(personId)) {
      _itemAssignments[itemIndex]!.add(personId);
    }
    _itemAssignments[itemIndex]!.sort((a, b) => b.compareTo(a));
  }

  @action
  void removePersonFromItem(int itemIndex, int personId) {
    _itemAssignments[itemIndex]?.remove(personId);
  }

  @action
  void assignAllPeopleToItem(int itemIndex) {
    final selectedFriendsIds = _friendStore.friends
        .where((friend) => friend.isSelected)
        .map((friend) => friend.id)
        .toList();
    _itemAssignments[itemIndex] = ObservableList<int>.of(selectedFriendsIds);
  }

  @action
  void clearAssignmentsFromItem(int itemIndex) {
    _itemAssignments.remove(itemIndex);
  }

  /// A read, not an action: observers calling it must track what it reads.
  num calculatePersonBill(int personId) {
    num personTotal = 0.0;

    for (int itemIndex = 0; itemIndex < _items.length; itemIndex++) {
      if (_itemAssignments.containsKey(itemIndex) &&
          _itemAssignments[itemIndex]!.contains(personId)) {
        final assignees = _itemAssignments[itemIndex]!.length;
        final itemPrice = _items[itemIndex].price;
        final itemTotal = itemPrice + _getChargesDiscountsForItem(itemPrice);
        personTotal += itemTotal / assignees;
      }
    }

    return personTotal;
  }

  Timer? _imageSavedTimer;

  /// Shows the "image saved" overlay for 2 s (restarted by a second save).
  @action
  void showImageSaved() {
    _isImageSavedVisible = true;
    _imageSavedTimer?.cancel();
    _imageSavedTimer = Timer(const Duration(seconds: 2), _hideImageSaved);
  }

  @action
  void _hideImageSaved() {
    _isImageSavedVisible = false;
  }

  num _getChargesDiscountsForItem(num itemPrice) {
    num totalCharges =
        _additionalCharges.fold(0.0, (sum, charge) => sum + charge.amount);
    num totalDiscounts = _additionalDiscounts.fold(
        0.0, (sum, discount) => sum + discount.amount);
    return (totalCharges + totalDiscounts) *
        (itemPrice / (_total - totalCharges - totalDiscounts));
  }

  @action
  void cleanupItemAssignments() {
    final selectedFriendsIds = _friendStore.friends
        .where((friend) => friend.isSelected)
        .map((friend) => friend.id)
        .toList();

    _itemAssignments.forEach((itemIndex, assignees) {
      assignees.removeWhere((id) => !selectedFriendsIds.contains(id));
    });
  }
}
