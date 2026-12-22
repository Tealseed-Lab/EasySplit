import 'dart:async';

import 'package:easysplit_flutter/common/models/friends/friend.dart';
import 'package:easysplit_flutter/common/widgets/toasts/toast_widget.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:easysplit_flutter/modules/friends/utils/friend_with_bill_utils.dart';
import 'package:easysplit_flutter/modules/friends/widgets/color_circle.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_mobx/flutter_mobx.dart';

class FriendWithBill extends StatefulWidget {
  final Friend friend;
  final Color? backgroundColor;
  final bool isDraggable;

  const FriendWithBill(
      {super.key,
      required this.friend,
      this.backgroundColor,
      this.isDraggable = false});

  @override
  State<FriendWithBill> createState() => _FriendWithBillState();
}

class _FriendWithBillState extends State<FriendWithBill> {
  final _receiptStore = locator<ReceiptStore>();
  OverlayEntry? _overlayEntry;
  Timer? _toastTimer;

  void _showToast(String message) {
    _overlayEntry?.remove();

    _overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 60.0,
        left: 0,
        right: 0,
        child: Center(
          child: ToastWidget(
            text: message,
          ),
        ),
      ),
    );
    Overlay.of(context).insert(_overlayEntry!);

    // A new toast restarts the timer, so it is shown for the full second.
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 1), _hideToast);
  }

  void _hideToast() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  void _copyBillAmount(String billAmount) {
    Clipboard.setData(ClipboardData(text: billAmount));
    _showToast('Copied');
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _hideToast();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final maxWidth = constraints.maxWidth;
        final minWidth = maxWidth / 2;

        return Observer(
          builder: (_) {
            final billAmount =
                '\$${_receiptStore.calculatePersonBill(widget.friend.id).toStringAsFixed(2)}';
            final widgetWidth = calculateWidgetWidth(
                widget.friend.name, billAmount, maxWidth, minWidth);

            Widget container = Container(
              height: 58,
              width: widgetWidth,
              padding:
                  const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16),
              decoration: BoxDecoration(
                color: widget.backgroundColor ??
                    Colors.white.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(100.0),
              ),
              child: Row(
                children: [
                  if (widget.isDraggable)
                    Draggable<int>(
                      data: widget.friend.id,
                      feedback: ColorCircle(
                        size: 69,
                        text: widget.friend.name[0],
                        color: widget.friend.color,
                        fontSize: 32.0,
                      ),
                      child: ColorCircle(
                        size: 36,
                        text: widget.friend.name[0],
                        color: widget.friend.color,
                        fontSize: 16.0,
                      ),
                    )
                  else
                    ColorCircle(
                      size: 36,
                      text: widget.friend.name[0],
                      color: widget.friend.color,
                      fontSize: 16.0,
                    ),
                  const SizedBox(width: 8.0),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.friend.name,
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w400),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                        Text(
                          billAmount,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w600),
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );

            if (!widget.isDraggable) {
              return GestureDetector(
                onLongPress: () => _copyBillAmount(billAmount),
                child: container,
              );
            }

            return container;
          },
        );
      },
    );
  }
}
