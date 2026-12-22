import 'dart:async';

import 'package:easysplit_flutter/common/theme/app_colors.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/common/widgets/toasts/toast_widget.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/friends/stores/friend_store.dart';
import 'package:easysplit_flutter/modules/friends/widgets/color_circle.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_svg/flutter_svg.dart';

class FriendsPage extends StatefulWidget {
  const FriendsPage({super.key});

  @override
  State<StatefulWidget> createState() {
    return _FriendsPageState();
  }
}

class _FriendsPageState extends State<FriendsPage> with WidgetsBindingObserver {
  final _friendStore = locator<FriendStore>();
  final FocusNode _focusNode = FocusNode();
  final TextEditingController _nameController = TextEditingController();
  final double deleteButtonWidth = 83.0;
  OverlayEntry? _overlayEntry;
  Timer? _toastTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_friendStore.friends.isEmpty) {
        FocusScope.of(context).requestFocus(_focusNode);
      }
    });

    _nameController.addListener(() {
      _friendStore.setNameInput(_nameController.text);
    });
  }

  void _addFriend() {
    final trimmedName = _nameController.text.trim();
    if (trimmedName.isNotEmpty) {
      if (_friendStore.friendsCount < FriendStoreBase.maximumFriends) {
        _friendStore.addFriend(
          trimmedName,
          _friendStore.nextFriendColor,
        );
        _nameController.clear();
      } else {
        _showToast(maximumFriendsToast);
      }
      _focusNode.unfocus();
    }
  }

  void _showToast(String message) {
    _overlayEntry?.remove();

    _overlayEntry = _createOverlayEntry(message);
    Overlay.of(context).insert(_overlayEntry!);

    // A new toast restarts the timer, so it is shown for the full second.
    _toastTimer?.cancel();
    _toastTimer = Timer(const Duration(seconds: 1), _hideToast);
  }

  void _hideToast() {
    _overlayEntry?.remove();
    _overlayEntry = null;
  }

  OverlayEntry _createOverlayEntry(String message) {
    return OverlayEntry(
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
  }

  @override
  void dispose() {
    _toastTimer?.cancel();
    _hideToast();
    _friendStore.resetCurrentlySwipedFriendId();
    _nameController.dispose();
    _focusNode.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GestureDetector(
        onTap: () {
          FocusScope.of(context).unfocus();
        },
        child: Container(
          color: Theme.of(context).primaryColor,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NavigationButton(
                // Pushed over the bill: pop back to it. Opened from home:
                // go home.
                onNavigate: () =>
                    RouteUtils.back(context, fallback: RoutePage.home),
                handlesSystemBack: true,
                svgIconPath: Assets.arrowLeft,
              ),
              Container(
                height: 54,
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Observer(
                      builder: (_) => ColorCircle(
                        size: 24,
                        color: _friendStore.nextFriendColor,
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    Observer(
                      builder: (_) => Expanded(
                        child: Align(
                          alignment: Alignment.center,
                          child: TextField(
                            focusNode: _friendStore.friends.isEmpty
                                ? _focusNode
                                : null,
                            controller: _nameController,
                            onSubmitted: (value) {
                              _addFriend();
                            },
                            decoration: const InputDecoration(
                              hintText: addFriendHint,
                              hintStyle: TextStyle(
                                color: AppColors.labelTertiary,
                                fontSize: 16,
                                fontWeight: FontWeight.w400,
                              ),
                              border: InputBorder.none,
                            ),
                            style: const TextStyle(
                              color: Colors.black,
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                            ),
                            cursorColor:
                                Theme.of(context).colorScheme.secondary,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Observer(
                builder: (_) {
                  final friends = _friendStore.friends.toList();
                  // Read here (tracked); the item builder runs during layout.
                  final swipedFriendId = _friendStore.currentlySwipedFriendId;

                  return Flexible(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        color: Colors.white,
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            return ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: friends.length,
                              itemBuilder: (context, index) {
                                final friend = friends[index];
                                final isSwiped = swipedFriendId == friend.id;

                                return Column(
                                  children: [
                                    if (index > 0)
                                      const Divider(
                                        color: AppColors.separator,
                                        height: 1,
                                        indent: 16,
                                        endIndent: 16,
                                      ),
                                    Stack(
                                      children: [
                                        Positioned.fill(
                                          child: Container(
                                            color: Colors.white,
                                            child: Align(
                                              alignment: Alignment.centerRight,
                                              child: GestureDetector(
                                                onTap: () {
                                                  _friendStore
                                                      .removeFriend(friend.id);
                                                },
                                                child: Container(
                                                  width: deleteButtonWidth,
                                                  color: Colors.red,
                                                  alignment: Alignment.center,
                                                  child: const Text(
                                                    deleteText,
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      color: Colors.white,
                                                      fontWeight:
                                                          FontWeight.w400,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                        GestureDetector(
                                          onHorizontalDragUpdate: (details) {
                                            if (details.primaryDelta! < -2) {
                                              _friendStore
                                                  .setCurrentlySwipedFriendId(
                                                      friend.id);
                                            }
                                            if (details.primaryDelta! > 2) {
                                              _friendStore
                                                  .setCurrentlySwipedFriendId(
                                                      null);
                                            }
                                          },
                                          onHorizontalDragEnd: (details) {
                                            if (details.primaryVelocity! > 2) {
                                              _friendStore
                                                  .setCurrentlySwipedFriendId(
                                                      null);
                                            }
                                          },
                                          child: AnimatedContainer(
                                            duration: const Duration(
                                                milliseconds: 200),
                                            transform:
                                                Matrix4.translationValues(
                                              isSwiped ? -deleteButtonWidth : 0,
                                              0,
                                              0,
                                            ),
                                            // A Material (not a decorated box) so
                                            // the tile's tap ripple is visible.
                                            child: Material(
                                              color: Colors.white,
                                              child: ListTile(
                                                onTap: () async {
                                                  final success =
                                                      await _friendStore
                                                          .toggleSelection(
                                                              friend.id);
                                                  if (!success) {
                                                    _showToast(
                                                        maximumSelectedFriendsToast);
                                                  }
                                                },
                                                leading: ColorCircle(
                                                  size: 24,
                                                  color: friend.color,
                                                ),
                                                title: Text(friend.name),
                                                trailing: SvgPicture.asset(
                                                  friend.isSelected
                                                      ? Assets.checkboxChecked
                                                      : Assets
                                                          .checkboxUnchecked,
                                                  width: 22,
                                                  height: 22,
                                                  fit: BoxFit.cover,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
