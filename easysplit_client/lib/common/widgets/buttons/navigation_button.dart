import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/widgets/alerts/double_check_bottom_sheet.dart';
import 'package:easysplit_flutter/common/widgets/buttons/circular_icon_button.dart';
import 'package:flutter/material.dart';

/// The round top-left (or top-right) navigation button used by every page.
///
/// [onNavigate] performs the navigation (via RouteUtils). With a
/// [confirmMessage], the user confirms in a bottom sheet first.
///
/// Set [handlesSystemBack] on a page's back button so that Android back does
/// what the button does on a page opened with `go` (the only page on the
/// stack). When the page is pushed over another, system back pops it as
/// usual (that is what such a back button does too).
class NavigationButton extends StatelessWidget {
  final VoidCallback onNavigate;
  final bool handlesSystemBack;
  final Color? backgroundColor;
  final Color? iconBackgroundColor;
  final String? confirmMessage;
  final String? svgIconPath;

  const NavigationButton({
    super.key,
    required this.onNavigate,
    this.handlesSystemBack = false,
    this.backgroundColor,
    this.iconBackgroundColor,
    this.confirmMessage,
    this.svgIconPath,
  });

  void _onPressed(BuildContext context) {
    if (confirmMessage != null) {
      showDoubleCheckBottomSheet(
        context,
        title: '',
        message: confirmMessage,
        onConfirm: onNavigate,
        confirmText: yesText,
        cancelText: 'Stay',
        flip: true,
      );
    } else {
      onNavigate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final button = _buildButton(context);
    if (!handlesSystemBack) return button;
    // A BackButtonListener, not PopScope: go_router sends system back
    // straight to the OS when the current page is the only one.
    return BackButtonListener(
      onBackButtonPressed: () async {
        final route = ModalRoute.of(context);
        // Covered by a pushed page or sheet: let that one close instead.
        if (route != null && !route.isCurrent) return false;
        // Pushed over another page: the navigator pops it.
        if (route != null && !route.isFirst) return false;
        _onPressed(context);
        return true;
      },
      child: button,
    );
  }

  Widget _buildButton(BuildContext context) {
    return Container(
        margin: const EdgeInsets.only(top: 24),
        padding: const EdgeInsets.symmetric(vertical: 16),
        color: backgroundColor ?? Theme.of(context).primaryColor,
        child: Material(
          shape: const CircleBorder(),
          clipBehavior: Clip.hardEdge,
          color: Colors.transparent,
          child: IconButton(
            padding: const EdgeInsets.all(0),
            icon: CircularIconButton(
              iconSize: 24,
              backgroundSize: 48,
              backgroundColor: iconBackgroundColor,
              svgIconPath: svgIconPath ?? Assets.arrowLeft,
            ),
            onPressed: () => _onPressed(context),
          ),
        ));
  }
}
