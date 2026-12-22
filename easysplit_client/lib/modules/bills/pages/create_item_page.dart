import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/common/widgets/forms/form_widget.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:flutter/material.dart';

class CreateItemPage extends StatefulWidget {
  const CreateItemPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _CreateItemPageState();
  }
}

class _CreateItemPageState extends State<CreateItemPage> {
  final ReceiptStore _receiptStore = locator<ReceiptStore>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController priceController = TextEditingController();

  void _save() {
    _receiptStore.addItem(
      name: nameController.text,
      price: double.parse(priceController.text),
    );
    RouteUtils.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    super.dispose();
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
            NavigationButton(
                onNavigate: () => RouteUtils.pop(context),
                svgIconPath: Assets.close),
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
