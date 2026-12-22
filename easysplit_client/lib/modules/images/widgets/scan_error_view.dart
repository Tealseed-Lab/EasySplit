import 'dart:io';

import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The shared layout of the scan error pages: the dimmed receipt photo with
/// an icon, a title, a page-specific [message] and the "enter manually"
/// button; back returns to [fromPage].
class ScanErrorView extends StatelessWidget {
  const ScanErrorView({
    super.key,
    required this.imagePath,
    required this.fromPage,
    required this.iconAsset,
    required this.title,
    required this.message,
  });

  final String imagePath;

  /// Where the back button returns to (home, camera or sample).
  final RoutePage fromPage;

  final String iconAsset;
  final String title;

  /// The prompt below the title, ending with "or" (above the button).
  final List<Widget> message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        backgroundColor: Colors.black,
        body: Stack(children: [
          Container(
              margin: const EdgeInsets.fromLTRB(8, 48, 8, 48),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30.0),
                color: Colors.black,
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(30.0),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.file(
                        File(imagePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                    Container(
                      width: double.infinity,
                      height: double.infinity,
                      color: Colors.black.withValues(alpha: 0.6),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SvgPicture.asset(
                            iconAsset,
                            width: 90,
                            height: 90,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontStyle: FontStyle.normal,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          ...message,
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: () {
                              RouteUtils.toBill(context);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                vertical: 8,
                                horizontal: 16,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(100),
                              ),
                              child: const Text(
                                manualEnterBillPrompt,
                                style: TextStyle(
                                  color: Colors.black,
                                  fontSize: 16,
                                  fontStyle: FontStyle.normal,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )),
          Container(
            padding: const EdgeInsets.all(16.0),
            child: NavigationButton(
              onNavigate: () => RouteUtils.toScanOrigin(context, fromPage),
              handlesSystemBack: true,
              backgroundColor: Colors.transparent,
            ),
          )
        ]));
  }
}
