import 'package:easysplit_flutter/common/models/receipt/receipt_charge.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

class Charges extends StatelessWidget {
  final ReceiptStore _receiptStore = locator<ReceiptStore>();

  /// Called with the tapped charge (or discount) and its index within
  /// `additionalCharges` / `additionalDiscounts`.
  final void Function(ReceiptCharge charge, int index, bool isDiscount)
      onTapCharge;

  Charges({super.key, required this.onTapCharge});

  @override
  Widget build(BuildContext context) {
    return Observer(
      builder: (context) {
        final chargesAndDiscounts = [
          ..._receiptStore.additionalCharges,
          ..._receiptStore.additionalDiscounts
        ];

        return SizedBox(
          height: 57,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: chargesAndDiscounts.length,
            itemBuilder: (context, index) {
              final charge = chargesAndDiscounts[index];
              final amount = charge.amount;
              final isDiscount =
                  index >= _receiptStore.additionalCharges.length;

              return GestureDetector(
                onTap: () {
                  final adjustedIndex = isDiscount
                      ? index - _receiptStore.additionalCharges.length
                      : index;

                  onTapCharge(charge, adjustedIndex, isDiscount);
                },
                child: Container(
                  width: (MediaQuery.of(context).size.width -
                          32 -
                          (8 * (chargesAndDiscounts.length - 1))) /
                      chargesAndDiscounts.length,
                  margin: EdgeInsets.only(
                    left: index == 0 ? 0 : 4,
                    right: index == chargesAndDiscounts.length - 1 ? 0 : 4,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        charge.name,
                        style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w400,
                            overflow: TextOverflow.ellipsis,
                            color: Color.fromARGB(223, 60, 59, 59)),
                      ),
                      Container(
                        width: 150,
                        height: 38,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          isDiscount ? '-\$${amount.abs()}' : '\$$amount',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w400,
                            color: Colors.black,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
