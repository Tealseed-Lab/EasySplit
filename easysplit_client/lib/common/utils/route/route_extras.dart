import 'package:easysplit_flutter/common/models/history/history.dart';
import 'package:easysplit_flutter/common/models/receipt/receipt_charge.dart';
import 'package:easysplit_flutter/common/models/receipt/receipt_item.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:flutter/painting.dart';

// Typed `GoRouterState.extra` payloads, one per route that takes arguments.
// Build them only through RouteUtils.

/// [RoutePage.transition], [RoutePage.networkError], [RoutePage.noTextError]:
/// the receipt photo being scanned and the page the scan started from.
///
/// [fromPage] is [RoutePage.sample] for sample scans, which are pushed on
/// top of the sample page.
class ScanRouteExtra {
  const ScanRouteExtra({required this.imagePath, required this.fromPage});

  final String imagePath;
  final RoutePage fromPage;
}

/// [RoutePage.editItem]: the item and its index in `ReceiptStore.items`.
class EditItemRouteExtra {
  const EditItemRouteExtra({required this.item, required this.index});

  final ReceiptItem item;
  final int index;
}

/// [RoutePage.editCharge]: a charge, or a discount when [isDiscount].
class EditChargeRouteExtra {
  const EditChargeRouteExtra({required this.charge, required this.index, required this.isDiscount});

  final ReceiptCharge charge;

  /// Index within `additionalCharges` or `additionalDiscounts`.
  final int index;
  final bool isDiscount;
}

/// [RoutePage.shareBill]: a saved split, or null for the bill being edited.
class ShareBillRouteExtra {
  const ShareBillRouteExtra({this.history});

  final History? history;
}

/// [RoutePage.fullSizeImage].
class FullSizeImageRouteExtra {
  const FullSizeImageRouteExtra({required this.imageUrl});

  final String imageUrl;
}

/// [RoutePage.webView].
class WebViewRouteExtra {
  const WebViewRouteExtra({required this.url, this.headerColor});

  final String url;
  final Color? headerColor;
}
