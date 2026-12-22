import 'package:easysplit_flutter/common/models/receipt/receipt_charge.dart';
import 'package:easysplit_flutter/common/models/receipt/receipt_item.dart';
import 'package:easysplit_flutter/common/repositories/interfaces/guide_repository.dart';
import 'package:easysplit_flutter/common/stores/guide_store.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/circular_icon_button.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/item_card_store.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:easysplit_flutter/modules/bills/widgets/add_item_placeholder.dart';
import 'package:easysplit_flutter/modules/bills/widgets/animated_total.dart';
import 'package:easysplit_flutter/modules/bills/widgets/charges.dart';
import 'package:easysplit_flutter/modules/bills/widgets/item_card.dart';
import 'package:easysplit_flutter/modules/bills/widgets/receipt_thumbnail.dart';
import 'package:easysplit_flutter/modules/friends/stores/friend_store.dart';
import 'package:easysplit_flutter/modules/friends/utils/friend_with_bill_utils.dart';
import 'package:easysplit_flutter/modules/friends/widgets/friend_with_bill.dart';
import 'package:easysplit_flutter/modules/friends/widgets/pax.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobx/mobx.dart';

class BillPage extends StatefulWidget {
  const BillPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _BillPageState();
  }
}

class _BillPageState extends State<BillPage> {
  final GuideStore _guideStore = locator<GuideStore>();

  final ReceiptStore _receiptStore = locator<ReceiptStore>();
  final FriendStore _friendStore = locator<FriendStore>();
  final ItemCardStore _itemCardStore = locator<ItemCardStore>();

  late final ReactionDisposer _selectedFriendsDisposer;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    // Drop assignments of friends who are no longer selected, now and
    // whenever the selection changes (e.g. on the friends page).
    _selectedFriendsDisposer = reaction(
      (_) => _friendStore.friends
          .where((friend) => friend.isSelected)
          .map((friend) => friend.id)
          .toList(),
      (_) => _receiptStore.cleanupItemAssignments(),
      fireImmediately: true,
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _friendStore.loadFriends();
    });
  }

  @override
  void dispose() {
    _selectedFriendsDisposer();
    _scrollController.dispose();
    super.dispose();
  }

  void _navigateToEditItem(BuildContext context, ReceiptItem item) {
    RouteUtils.pushEditItem(
      context,
      item: item,
      index: _receiptStore.items.indexOf(item),
    );
  }

  void _navigateToCreateItem(BuildContext context) {
    RouteUtils.pushCreateItem(context);
  }

  void _navigateToFriendsPage(BuildContext context) {
    RouteUtils.pushFriends(context);
  }

  void _navigateToEditCharge(
      BuildContext context, ReceiptCharge charge, int index, bool isDiscount) {
    RouteUtils.pushEditCharge(context,
        charge: charge, index: index, isDiscount: isDiscount);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: Theme.of(context).primaryColor,
            child: Padding(
              padding: const EdgeInsets.only(top: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Observer(
                      builder: (_) => Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          NavigationButton(
                            onNavigate: () => RouteUtils.toHome(context),
                            handlesSystemBack: true,
                            confirmMessage:
                                _receiptStore.itemAssignments.isNotEmpty
                                    ? clearContentMessage
                                    : null,
                          ),
                          if (_receiptStore.receiptLink != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 24),
                              child: ReceiptThumbnail(
                                  imageUrl: _receiptStore.receiptLink!),
                            ),
                          Container(
                            padding: const EdgeInsets.only(top: 24),
                            child: IconButton(
                              padding: const EdgeInsets.all(0),
                              icon: const CircularIconButton(
                                iconSize: 24,
                                backgroundSize: 48,
                                svgIconPath: Assets.checkSmall,
                              ),
                              onPressed: () {
                                RouteUtils.toShareBill(context);
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 272.0,
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.symmetric(horizontal: 12.0),
                      scrollDirection: Axis.horizontal,
                      child: Observer(
                        builder: (_) => Row(
                          children: [
                            ..._receiptStore.items
                                .where((item) => !item.isRemoved)
                                .map<Widget>((item) {
                              return Stack(
                                children: [
                                  SizedBox(
                                    height: 272,
                                    width: 232,
                                    child: ItemCard(item: item),
                                  ),
                                  Positioned(
                                    top: 0,
                                    left: 0,
                                    right: 0,
                                    height: 122,
                                    child: GestureDetector(
                                      onTap: () =>
                                          _navigateToEditItem(context, item),
                                    ),
                                  ),
                                ],
                              );
                            }),
                            SizedBox(
                              height: 272,
                              width: 232,
                              child: AddItemPlaceholder(
                                onAdd: () => _navigateToCreateItem(context),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Charges(
                      onTapCharge: (charge, index, isDiscount) =>
                          _navigateToEditCharge(
                              context, charge, index, isDiscount),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: AnimatedTotal(receiptStore: _receiptStore),
                        ),
                        Pax(onTap: () => _navigateToFriendsPage(context)),
                      ],
                    ),
                  ),
                  Observer(
                    builder: (_) {
                      if (_friendStore.friends
                          .where((friend) => friend.isSelected)
                          .toList()
                          .isEmpty) {
                        return Align(
                          alignment: Alignment.topRight,
                          child: LayoutBuilder(
                            builder: (context, constraints) {
                              final double screenWidth = constraints.maxWidth;
                              final double containerWidth = screenWidth * 0.55;

                              return Container(
                                width: containerWidth,
                                padding: const EdgeInsets.only(right: 36.0),
                                child: Image.asset(Assets.guideFriends,
                                    fit: BoxFit.cover),
                              );
                            },
                          ),
                        );
                      } else {
                        return Container();
                      }
                    },
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: Observer(
                      builder: (_) {
                        const space = 8.0;
                        final selectedFriends = _friendStore.friends
                            .where((friend) => friend.isSelected)
                            .toList();
                        // Read here (tracked), not in LayoutBuilder (layout).
                        final billAmounts = {
                          for (final friend in selectedFriends)
                            friend.id:
                                '\$${_receiptStore.calculatePersonBill(friend.id).toStringAsFixed(2)}',
                        };
                        return SingleChildScrollView(
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Wrap(
                              spacing: space,
                              runSpacing: space,
                              children: [
                                for (var friend in selectedFriends)
                                  LayoutBuilder(
                                    builder: (context, constraints) {
                                      final maxWidth = constraints.maxWidth;
                                      final minWidth = (maxWidth - space) / 2;
                                      final billAmount =
                                          billAmounts[friend.id]!;
                                      final widgetWidth = calculateWidgetWidth(
                                          friend.name,
                                          billAmount,
                                          maxWidth,
                                          minWidth);

                                      return SizedBox(
                                        width: widgetWidth,
                                        child: FriendWithBill(
                                          friend: friend,
                                          isDraggable: true,
                                        ),
                                      );
                                    },
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          Observer(
            builder: (_) {
              if (_itemCardStore.isOverlayVisible) {
                return GestureDetector(
                  onTap: () => _itemCardStore.hideOverlay(),
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.8),
                    child: Center(
                      child: GestureDetector(
                        onTap: () {},
                        child: SizedBox(
                          width: 274,
                          height: 428,
                          child: ItemCard(
                            item: _itemCardStore.selectedItem!,
                            outerPadding: 24.0,
                            innerPadding: 16.0,
                            overlay: true,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }
              return Container();
            },
          ),
          Observer(
            builder: (_) {
              if (_receiptStore.items.isNotEmpty &&
                  _friendStore.friends
                      .where((friend) => friend.isSelected)
                      .isNotEmpty &&
                  _guideStore.splitGuideState == GuideState.notViewed) {
                return Stack(
                  children: [
                    Container(
                      color: Colors.black.withValues(alpha: 0.3),
                    ),
                    Positioned(
                      top: 324,
                      left: 38,
                      child: Image.asset(
                        Assets.guideDrag,
                        width: 100,
                      ),
                    ),
                    Positioned(
                      top: 400,
                      right: 24,
                      child: GestureDetector(
                        onTap: () {
                          _guideStore.setSplitGuideViewed();
                        },
                        child: SvgPicture.asset(
                          Assets.guidePop,
                          width: 282,
                        ),
                      ),
                    ),
                  ],
                );
              } else {
                return Container();
              }
            },
          ),
        ],
      ),
    );
  }
}
