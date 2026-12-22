import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:easysplit_flutter/modules/images/widgets/scan_error_view.dart';
import 'package:flutter/material.dart';

/// The scan found no text on the photo: offers a new photo or manual entry.
class NoTextErrorPage extends StatelessWidget {
  final String imagePath;

  /// Where the back button returns to (home, camera or sample).
  final RoutePage fromPage;

  const NoTextErrorPage({
    super.key,
    required this.imagePath,
    required this.fromPage,
  });

  @override
  Widget build(BuildContext context) {
    return ScanErrorView(
      imagePath: imagePath,
      fromPage: fromPage,
      iconAsset: Assets.notext,
      title: noTextErrorText,
      message: const [
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              noTextErrorPrompt,
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontFamily: 'Poppins',
                fontStyle: FontStyle.normal,
                fontWeight: FontWeight.w400,
              ),
              textAlign: TextAlign.center,
            ),
            Text(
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
        ),
      ],
    );
  }
}
