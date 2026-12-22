import 'package:easysplit_flutter/common/models/receipt/receipt_charge.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/common/widgets/forms/form_widget.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:flutter/material.dart';

class EditChargePage extends StatefulWidget {
  final ReceiptCharge charge;
  final int index;
  final bool isDiscount;

  const EditChargePage({
    super.key,
    required this.charge,
    required this.index,
    required this.isDiscount,
  });

  @override
  State<StatefulWidget> createState() {
    return _EditChargePageState();
  }
}

class _EditChargePageState extends State<EditChargePage> {
  final ReceiptStore _receiptStore = locator<ReceiptStore>();
  late TextEditingController nameController;
  late TextEditingController amountController;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.charge.name);
    amountController = TextEditingController(
        text: widget.isDiscount
            ? widget.charge.amount.abs().toString()
            : widget.charge.amount.toString());
  }

  @override
  void dispose() {
    nameController.dispose();
    amountController.dispose();
    super.dispose();
  }

  void _save() {
    final updatedCharge = widget.charge.copyWith(
      name: nameController.text,
      // Discounts are stored negative.
      amount: widget.isDiscount
          ? -double.parse(amountController.text)
          : double.parse(amountController.text),
    );
    if (widget.isDiscount) {
      _receiptStore.updateDiscount(widget.index, updatedCharge);
    } else {
      _receiptStore.updateCharge(widget.index, updatedCharge);
    }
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
            NavigationButton(
              onNavigate: () => RouteUtils.pop(context),
              svgIconPath: Assets.close,
            ),
            Expanded(
              child: EditFormWidget(
                nameController: nameController,
                amountController: amountController,
                nameLabel: chargeNameLabelText,
                amountLabel: amountLabelText,
                onSave: _save,
                isItem: false,
              ),
            )
          ],
        ),
      ),
    );
  }
}
