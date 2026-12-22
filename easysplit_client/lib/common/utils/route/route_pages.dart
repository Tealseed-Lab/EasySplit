/// Every route of the app. Paths and names are the single source of truth for
/// the router (`app_router.dart`) and for [RouteUtils]; never spell a path at a
/// call site.
enum RoutePage {
  home('/home'),
  settings('/settings'),
  camera('/camera'),
  transition('/transition'),
  networkError('/network-error'),
  noTextError('/no-text-error'),
  bill('/bill'),
  createItem('/createItem'),
  editItem('/editItem'),
  editCharge('/editCharge'),
  friends('/friends'),
  shareBill('/shareBill'),
  fullSizeImage('/fullSizeImage'),
  sample('/sample'),
  webView('/webView');

  const RoutePage(this.path);

  final String path;

  /// The go_router route name (kept identical to the original string names).
  String get routeName => switch (this) {
        RoutePage.networkError => 'network-error',
        RoutePage.noTextError => 'no-text-error',
        _ => name,
      };
}
