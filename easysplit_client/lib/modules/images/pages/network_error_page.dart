import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/modules/images/widgets/scan_error_view.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

/// The scan failed to reach the server: offers retry or manual entry.
class NetworkErrorPage extends StatefulWidget {
  final String imagePath;

  /// Where the back button returns to (home, camera or sample).
  final RoutePage fromPage;

  const NetworkErrorPage({
    super.key,
    required this.imagePath,
    required this.fromPage,
  });

  @override
  State<NetworkErrorPage> createState() => _NetworkErrorPageState();
}

class _NetworkErrorPageState extends State<NetworkErrorPage> {
  late final TapGestureRecognizer _retry = TapGestureRecognizer()
    ..onTap = () => RouteUtils.toScan(context,
        imagePath: widget.imagePath, from: widget.fromPage);

  @override
  void dispose() {
    _retry.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScanErrorView(
      imagePath: widget.imagePath,
      fromPage: widget.fromPage,
      iconAsset: Assets.network,
      title: connectionFailedText,
      message: [
        RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: networkErrorPrompt,
            style: const TextStyle(
              fontFamily: 'Poppins',
              fontSize: 16,
              fontStyle: FontStyle.normal,
              fontWeight: FontWeight.w400,
              color: Colors.white,
            ),
            children: [
              TextSpan(
                text: networkErrorTextRetry,
                style: TextStyle(
                  color: Theme.of(context).primaryColor,
                  fontWeight: FontWeight.w600,
                ),
                recognizer: _retry,
              ),
            ],
          ),
        ),
        const Text(
          orText,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontFamily: 'Poppins',
            fontStyle: FontStyle.normal,
            fontWeight: FontWeight.w400,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}
