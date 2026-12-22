import 'package:easysplit_flutter/common/models/receipt/receipt_item.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/circular_icon_button.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/common/widgets/forms/form_widget.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:flutter/material.dart';

class EditItemPage extends StatefulWidget {
  final ReceiptItem item;
  final int index;

  const EditItemPage({
    super.key,
    required this.item,
    required this.index,
  });

  @override
  State<StatefulWidget> createState() {
    return _EditItemPageState();
  }
}

class _EditItemPageState extends State<EditItemPage> {
  final ReceiptStore _receiptStore = locator<ReceiptStore>();
  late TextEditingController nameController;
  late TextEditingController priceController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.item.name);
    priceController = TextEditingController(text: widget.item.price.toString());
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    super.dispose();
  }

  void _save() {
    final updatedItem = widget.item.copyWith(
      name: nameController.text,
      price: double.parse(priceController.text),
    );
    _receiptStore.updateItem(widget.index, updatedItem);
    RouteUtils.pop(context);
  }

  void _delete() {
    // Deleted items stay with price 0 (see ReceiptItem.isRemoved).
    final updatedItem = widget.item.copyWith(price: 0.0);
    _receiptStore.updateItem(widget.index, updatedItem);
    RouteUtils.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Theme.of(context).primaryColor,
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                NavigationButton(
                    onNavigate: () => RouteUtils.pop(context),
                    svgIconPath: Assets.close),
                Container(
                  padding: const EdgeInsets.only(top: 24),
                  child: IconButton(
                    padding: const EdgeInsets.all(0),
                    icon: const CircularIconButton(
                      iconSize: 24,
                      backgroundSize: 48,
                      svgIconPath: Assets.delete,
                    ),
                    onPressed: _delete,
                  ),
                )
              ],
            ),
            Expanded(
              child: EditFormWidget(
                nameController: nameController,
                amountController: priceController,
                nameLabel: itemNamePlaceholder,
                amountLabel: priceLabelText,
                onSave: _save,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
