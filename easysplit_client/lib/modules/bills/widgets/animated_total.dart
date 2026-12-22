import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:flutter/material.dart';
import 'package:mobx/mobx.dart';

class AnimatedTotal extends StatefulWidget {
  final ReceiptStore receiptStore;

  const AnimatedTotal({super.key, required this.receiptStore});

  @override
  State<StatefulWidget> createState() {
    return _AnimatedTotalState();
  }
}

class _AnimatedTotalState extends State<AnimatedTotal>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  late ReactionDisposer _totalDisposer;

  /// False while the bill is covered by another page (its animations paused).
  bool _visible = true;

  /// A total change that happened while covered; animated when uncovered.
  bool _pendingChange = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );

    _animation = Tween<double>(
      begin: widget.receiptStore.oldTotal.toDouble(),
      end: widget.receiptStore.total.toDouble(),
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    ));

    _controller.addListener(_animationListener);
    _controller.forward();

    // Count from the value on screen to each new total. Changes made on a
    // page over the bill (edit item, charge...) animate once it is visible.
    _totalDisposer = reaction(
      (_) => widget.receiptStore.total,
      (num total) {
        if (_visible) {
          _animateTo(total.toDouble());
        } else {
          _pendingChange = true;
        }
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _visible = TickerMode.valuesOf(context).enabled;
    if (_visible && _pendingChange) {
      _pendingChange = false;
      _animateTo(widget.receiptStore.total.toDouble());
    }
  }

  void _animateTo(double total) {
    _animation = Tween<double>(begin: _animation.value, end: total)
        .animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.forward(from: 0.0);
  }

  void _animationListener() {
    if (_controller.isCompleted) {
      setState(() {
        widget.receiptStore.updateOldTotal();
      });
    }
  }

  @override
  void dispose() {
    _totalDisposer();
    _controller.removeListener(_animationListener);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Row(
          children: [
            Text(
              'Total:',
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withValues(alpha: 0.5),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                '\$${_animation.value.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 28,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            )
          ],
        );
      },
    );
  }
}
