import 'dart:async';
import 'dart:io';

import 'package:easysplit_flutter/common/services/log_service.dart';
import 'package:easysplit_flutter/common/theme/app_colors.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_pages.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/circular_icon_button.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:easysplit_flutter/modules/images/stores/image_store.dart';
import 'package:easysplit_flutter/modules/images/stores/process_store.dart';
import 'package:easysplit_flutter/modules/images/widgets/animated_waiting_text.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:lottie/lottie.dart';

class TransitioningPage extends StatefulWidget {
  final String imagePath;

  /// Where the back button returns to; null for sample scans, which were
  /// pushed and pop back to the sample page.
  final RoutePage fromPage;

  const TransitioningPage(
      {super.key, required this.imagePath, required this.fromPage});

  @override
  State<StatefulWidget> createState() {
    return _TransitioningPageState();
  }
}

class _TransitioningPageState extends State<TransitioningPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  final ProcessStore _processStore = ProcessStore();
  final ImageStore _imageStore = locator<ImageStore>();
  final ReceiptStore _receiptStore = locator<ReceiptStore>();
  late final Timer _scanBarTimer;

  @override
  void initState() {
    super.initState();
    _controller =
        AnimationController(vsync: this, duration: const Duration(seconds: 4))
          ..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.2, end: 0.8).animate(_controller);
    _uploadImage();
    _scanBarTimer = Timer(const Duration(seconds: 4), () {
      _processStore.setShowAnimationBar(false);
    });
  }

  Future<void> _uploadImage() async {
    try {
      LogService.i("Scanning the image");
      final success = await _imageStore.uploadImage(File(widget.imagePath));
      if (!mounted) return;
      if (success) {
        LogService.i("Uploading image succeeded. Navigating to /bill.");
        _stopScanAnimation();
        RouteUtils.toBill(context);
      } else {
        if (_imageStore.noTextDetected) {
          LogService.i("No text detected. Navigating to /no-text-error.");
          _toErrorPage(RouteUtils.toNoTextError);
        } else {
          LogService.e("Uploading image failed. Navigating to /network-error.");
          _toErrorPage(RouteUtils.toNetworkError);
        }
      }
    } catch (e) {
      LogService.e("Error uploading image: $e. Navigating to /network-error.");
      if (mounted) {
        _toErrorPage(RouteUtils.toNetworkError);
      }
    }
  }

  void _stopScanAnimation() => _controller.stop();

  void _toErrorPage(
      void Function(BuildContext context,
              {required String imagePath, required RoutePage from})
          navigate) {
    _stopScanAnimation();
    _receiptStore.setEmptyReceiptData();
    navigate(context, imagePath: widget.imagePath, from: widget.fromPage);
  }

  @override
  void dispose() {
    _scanBarTimer.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Center(
            child: Container(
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
                        File(widget.imagePath),
                        fit: BoxFit.cover,
                      ),
                    ),
                    Observer(
                      builder: (_) {
                        if (_processStore.showAnimationBar) {
                          return Positioned.fill(
                            child: AnimatedBuilder(
                              animation: _animation,
                              builder: (context, child) {
                                return Transform.translate(
                                  offset: Offset(
                                    0,
                                    _animation.value *
                                            MediaQuery.of(context).size.height *
                                            2 -
                                        MediaQuery.of(context).size.height,
                                  ),
                                  child: child,
                                );
                              },
                              child: Align(
                                alignment: Alignment.center,
                                child: Container(
                                  width: double.infinity,
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: Theme.of(context).primaryColor,
                                    boxShadow: [
                                      BoxShadow(
                                        color: Theme.of(context)
                                            .primaryColor
                                            .withValues(alpha: 0.5),
                                        spreadRadius: 40,
                                        blurRadius: 100,
                                        offset: const Offset(0, -40),
                                      ),
                                    ],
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
                        if (!_processStore.showAnimationBar) {
                          return Positioned.fill(
                            child: Container(
                              color: Colors.black.withValues(alpha: 0.6),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Lottie.asset(
                                    Assets.processing,
                                    width: 90,
                                    height: 90,
                                    fit: BoxFit.cover,
                                  ),
                                  const SizedBox(height: 8),
                                  const AnimatedWaitingText(
                                    baseTexts: processingTexts,
                                    textStyle: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 16,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return Container();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
          widget.fromPage != RoutePage.sample
              ? Container(
                  padding: const EdgeInsets.all(16.0),
                  child: NavigationButton(
                    onNavigate: () =>
                        RouteUtils.toScanOrigin(context, widget.fromPage),
                    handlesSystemBack: true,
                    backgroundColor: Colors.transparent,
                  ),
                )
              : IconButton(
                  padding: const EdgeInsets.only(top: 56, left: 16),
                  icon: const CircularIconButton(
                    iconSize: 24,
                    backgroundSize: 48,
                    backgroundColor: AppColors.buttonGrey,
                    svgIconPath: Assets.arrowLeft,
                  ),
                  onPressed: () {
                    RouteUtils.pop(context);
                  },
                ),
        ],
      ),
    );
  }
}
