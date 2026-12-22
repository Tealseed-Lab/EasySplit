import 'package:easysplit_flutter/common/utils/route/route_extras.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:easysplit_flutter/modules/bills/pages/bill_page.dart';
import 'package:easysplit_flutter/modules/bills/pages/create_item_page.dart';
import 'package:easysplit_flutter/modules/bills/pages/edit_charge_page.dart';
import 'package:easysplit_flutter/modules/bills/pages/edit_item_page.dart';
import 'package:easysplit_flutter/modules/bills/pages/share_bill_page.dart';
import 'package:easysplit_flutter/modules/friends/pages/friends_page.dart';
import 'package:easysplit_flutter/modules/home/pages/home_page.dart';
import 'package:easysplit_flutter/modules/images/pages/camera_page.dart';
import 'package:easysplit_flutter/modules/images/pages/full_size_image_page.dart';
import 'package:easysplit_flutter/modules/images/pages/network_error_page.dart';
import 'package:easysplit_flutter/modules/images/pages/no_text_error_page.dart';
import 'package:easysplit_flutter/modules/images/pages/transition_page.dart';
import 'package:easysplit_flutter/modules/sample/pages/sample_page.dart';
import 'package:easysplit_flutter/modules/settings/pages/settings_page.dart';
import 'package:easysplit_flutter/modules/settings/pages/webview_page.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// The app's route table. Navigate with RouteUtils, not with paths.
///
/// Each route's page type is part of the UX: `NoTransitionPage` routes appear
/// instantly; `builder` routes get the platform's MaterialPage transition.
GoRouter createAppRouter() => GoRouter(
      initialLocation: RoutePage.home.path,
      routes: [
        _instant(RoutePage.home, (_) => const HomePage()),
        _instant(RoutePage.settings, (_) => const SettingsPage()),
        _instant(RoutePage.camera, (_) => const CameraPage()),
        _platform(RoutePage.transition, (state) {
          final extra = state.extra as ScanRouteExtra;
          return TransitioningPage(imagePath: extra.imagePath, fromPage: extra.fromPage);
        }),
        _platform(RoutePage.networkError, (state) {
          final extra = state.extra as ScanRouteExtra;
          return NetworkErrorPage(imagePath: extra.imagePath, fromPage: extra.fromPage);
        }),
        _platform(RoutePage.noTextError, (state) {
          final extra = state.extra as ScanRouteExtra;
          return NoTextErrorPage(imagePath: extra.imagePath, fromPage: extra.fromPage);
        }),
        _instant(RoutePage.bill, (_) => const BillPage()),
        // Bill sub-pages are pushed over the bill (which keeps its state) and
        // popped to return. They still open with their original transition,
        // close instantly, and keep root-page system-back behaviour.
        _pushedPlatform(RoutePage.createItem, (_) => const CreateItemPage()),
        _pushedInstant(RoutePage.editItem, (state) {
          final extra = state.extra as EditItemRouteExtra;
          return EditItemPage(item: extra.item, index: extra.index);
        }),
        _pushedInstant(RoutePage.editCharge, (state) {
          final extra = state.extra as EditChargeRouteExtra;
          return EditChargePage(charge: extra.charge, index: extra.index, isDiscount: extra.isDiscount);
        }),
        // Pushed from the bill, opened with `go` from home.
        _pushedPlatform(RoutePage.friends, (_) => const FriendsPage()),
        _instant(RoutePage.shareBill, (state) {
          final extra = state.extra as ShareBillRouteExtra?;
          return ShareBillPage(history: extra?.history);
        }),
        _platform(RoutePage.fullSizeImage, (state) {
          final extra = state.extra as FullSizeImageRouteExtra;
          return FullSizeImagePage(imageUrl: extra.imageUrl);
        }),
        _platform(RoutePage.sample, (_) => const SamplePage()),
        _platform(RoutePage.webView, (state) {
          final extra = state.extra as WebViewRouteExtra;
          return WebViewPage(url: extra.url, headerColor: extra.headerColor);
        }),
      ],
    );

/// A route that appears without a transition.
GoRoute _instant(RoutePage page, Widget Function(GoRouterState state) build) => GoRoute(
      name: page.routeName,
      path: page.path,
      pageBuilder: (context, state) => NoTransitionPage(key: state.pageKey, child: build(state)),
    );

/// A route with the platform's default page transition.
GoRoute _platform(RoutePage page, Widget Function(GoRouterState state) build) => GoRoute(
      name: page.routeName,
      path: page.path,
      builder: (context, state) => build(state),
    );

/// A pushed sub-page that opens and closes without a transition. It is
/// still a Material route, so system back closes it and, on iOS, the back
/// swipe works.
GoRoute _pushedInstant(RoutePage page, Widget Function(GoRouterState state) build) =>
    _pushed(page, build, instantOpen: true);

/// A pushed sub-page that opens with the platform transition and closes
/// instantly (or follows the finger on an iOS back swipe).
GoRoute _pushedPlatform(RoutePage page, Widget Function(GoRouterState state) build) =>
    _pushed(page, build, instantOpen: false);

GoRoute _pushed(RoutePage page, Widget Function(GoRouterState state) build, {required bool instantOpen}) => GoRoute(
      name: page.routeName,
      path: page.path,
      pageBuilder: (context, state) => _InstantPopMaterialPage<void>(
        // Same identity go_router gives `builder` routes.
        key: state.pageKey,
        name: state.name ?? state.path,
        arguments: <String, String>{...state.pathParameters, ...state.uri.queryParameters},
        restorationId: state.pageKey.value,
        instantOpen: instantOpen,
        child: build(state),
      ),
    );

/// A [MaterialPage] whose route pops without a reverse transition (the bill
/// underneath shows at once), and optionally opens without one too.
class _InstantPopMaterialPage<T> extends MaterialPage<T> {
  const _InstantPopMaterialPage({
    required super.child,
    required this.instantOpen,
    super.key,
    super.name,
    super.arguments,
    super.restorationId,
  });

  final bool instantOpen;

  @override
  Route<T> createRoute(BuildContext context) =>
      _InstantPopMaterialPageRoute<T>(page: this, allowSnapshotting: allowSnapshotting);
}

/// Flutter's page-based MaterialPageRoute with a zero reverse duration.
class _InstantPopMaterialPageRoute<T> extends PageRoute<T> with MaterialRouteTransitionMixin<T> {
  _InstantPopMaterialPageRoute({required _InstantPopMaterialPage<T> page, super.allowSnapshotting})
      : super(settings: page) {
    assert(opaque);
  }

  _InstantPopMaterialPage<T> get _page => settings as _InstantPopMaterialPage<T>;

  @override
  Widget buildContent(BuildContext context) => _page.child;

  @override
  bool get maintainState => _page.maintainState;

  @override
  bool get fullscreenDialog => _page.fullscreenDialog;

  @override
  Duration get transitionDuration => _page.instantOpen ? Duration.zero : super.transitionDuration;

  @override
  Duration get reverseTransitionDuration => Duration.zero;

  @override
  String get debugLabel => '${super.debugLabel}(${_page.name})';
}
