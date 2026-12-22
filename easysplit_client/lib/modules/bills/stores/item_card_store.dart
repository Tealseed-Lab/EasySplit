import 'package:easysplit_flutter/common/models/receipt/receipt_item.dart';
import 'package:injectable/injectable.dart';
import 'package:mobx/mobx.dart';

part 'item_card_store.g.dart';

@Singleton()
class ItemCardStore = ItemCardStoreBase with _$ItemCardStore;

abstract class ItemCardStoreBase with Store {
  @readonly
  bool _isOverlayVisible = false;

  @readonly
  ReceiptItem? _selectedItem;

  @action
  void showOverlay(ReceiptItem item) {
    _selectedItem = item;
    _isOverlayVisible = true;
  }

  @action
  void hideOverlay() {
    _selectedItem = null;
    _isOverlayVisible = false;
  }
}
