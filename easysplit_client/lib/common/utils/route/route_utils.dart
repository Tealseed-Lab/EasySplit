import 'package:easysplit_flutter/common/models/history/history.dart';
import 'package:easysplit_flutter/common/models/receipt/receipt_charge.dart';
import 'package:easysplit_flutter/common/models/receipt/receipt_item.dart';
import 'package:easysplit_flutter/common/utils/route/route_extras.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';

/// The only place that navigates. Pages call these instead of
/// `context.go/push` with string paths or `Navigator.push`.
class RouteUtils {
  RouteUtils._();

  // ---- Roots -------------------------------------------------------------

  static void toHome(BuildContext context) => context.go(RoutePage.home.path);

  static void toSettings(BuildContext context) => context.go(RoutePage.settings.path);

  static void toCamera(BuildContext context) => context.go(RoutePage.camera.path);

  // ---- Scan flow ---------------------------------------------------------

  /// Uploads [imagePath] for OCR; [from] is where the scan's back button
  /// returns to (home or camera).
  // A scan flow (transition page, then possibly an error page and retries)
  // normally replaces the stack. A sample scan is pushed over the sample
  // page instead, and its scan pages replace each other on top of it, so
  // back always returns to the sample page.

  static void toScan(BuildContext context, {required String imagePath, required RoutePage from}) =>
      _toScanPage(context, RoutePage.transition, imagePath: imagePath, from: from);

  static void pushSampleScan(BuildContext context, {required String imagePath}) => context.push(
        RoutePage.transition.path,
        extra: ScanRouteExtra(imagePath: imagePath, fromPage: RoutePage.sample),
      );

  static void toNetworkError(BuildContext context, {required String imagePath, required RoutePage from}) =>
      _toScanPage(context, RoutePage.networkError, imagePath: imagePath, from: from);

  static void toNoTextError(BuildContext context, {required String imagePath, required RoutePage from}) =>
      _toScanPage(context, RoutePage.noTextError, imagePath: imagePath, from: from);

  /// Back from a scan page to the page the scan started from.
  static void toScanOrigin(BuildContext context, RoutePage from) =>
      from == RoutePage.sample ? context.pop() : context.go(from.path);

  static void _toScanPage(BuildContext context, RoutePage page,
      {required String imagePath, required RoutePage from}) {
    final extra = ScanRouteExtra(imagePath: imagePath, fromPage: from);
    if (from == RoutePage.sample) {
      context.pushReplacement(page.path, extra: extra);
    } else {
      context.go(page.path, extra: extra);
    }
  }

  // ---- Bill ----------------------------------------------------------

  static void toBill(BuildContext context) => context.go(RoutePage.bill.path);

  // Bill sub-pages are pushed over the bill; each completes when the
  // sub-page closes (see BillPage._openSubPage).

  static Future<void> pushCreateItem(BuildContext context) => context.push<void>(RoutePage.createItem.path);

  static Future<void> pushEditItem(BuildContext context, {required ReceiptItem item, required int index}) =>
      context.push<void>(RoutePage.editItem.path, extra: EditItemRouteExtra(item: item, index: index));

  static Future<void> pushEditCharge(
    BuildContext context, {
    required ReceiptCharge charge,
    required int index,
    required bool isDiscount,
  }) =>
      context.push<void>(
        RoutePage.editCharge.path,
        extra: EditChargeRouteExtra(charge: charge, index: index, isDiscount: isDiscount),
      );

  /// Dining friends over the bill.
  static Future<void> pushFriends(BuildContext context) => context.push<void>(RoutePage.friends.path);

  /// Dining friends from home (replaces home; back returns with `go`).
  static void toFriends(BuildContext context) => context.go(RoutePage.friends.path);

  /// Shares the bill being edited, or a saved split when [history] is given.
  static void toShareBill(BuildContext context, {History? history}) =>
      context.go(RoutePage.shareBill.path, extra: history == null ? null : ShareBillRouteExtra(history: history));

  static Future<void> openFullSizeImage(BuildContext context, {required String imageUrl}) =>
      context.push<void>(RoutePage.fullSizeImage.path, extra: FullSizeImageRouteExtra(imageUrl: imageUrl));

  // ---- Settings / help ---------------------------------------------------

  static Future<void> openSample(BuildContext context) => context.push<void>(RoutePage.sample.path);

  static Future<void> openWebView(BuildContext context, {required String url, Color? headerColor}) =>
      context.push<void>(RoutePage.webView.path, extra: WebViewRouteExtra(url: url, headerColor: headerColor));

  // ---- Back --------------------------------------------------------------

  /// Closes the current (pushed) page.
  static void pop(BuildContext context) => context.pop();

  /// Pops when there is a page to return to, otherwise goes to [fallback].
  static void back(BuildContext context, {required RoutePage fallback}) =>
      context.canPop() ? context.pop() : context.go(fallback.path);
}
