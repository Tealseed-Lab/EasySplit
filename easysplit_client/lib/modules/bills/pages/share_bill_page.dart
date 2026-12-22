import 'dart:convert';
import 'dart:typed_data';

import 'package:easysplit_flutter/common/models/history/history.dart';
import 'package:easysplit_flutter/common/services/bill_export_service.dart';
import 'package:easysplit_flutter/common/services/log_service.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/alerts/double_check_bottom_sheet.dart';
import 'package:easysplit_flutter/common/widgets/buttons/circular_icon_button.dart';
import 'package:easysplit_flutter/common/widgets/buttons/navigation_button.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:easysplit_flutter/modules/bills/widgets/bill_image.dart';
import 'package:easysplit_flutter/modules/bills/widgets/image_saved_overlay.dart';
import 'package:easysplit_flutter/modules/bills/widgets/receipt_thumbnail.dart';
import 'package:easysplit_flutter/modules/friends/stores/friend_store.dart';
import 'package:easysplit_flutter/modules/home/stores/history_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:screenshot/screenshot.dart';

class ShareBillPage extends StatefulWidget {
  final History? history;

  const ShareBillPage({super.key, this.history});

  @override
  State<StatefulWidget> createState() {
    return _ShareBillPageState();
  }
}

class _ShareBillPageState extends State<ShareBillPage> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final ReceiptStore receiptStore = locator<ReceiptStore>();
  final FriendStore friendStore = locator<FriendStore>();
  final HistoryStore historyStore = locator<HistoryStore>();
  final BillExportService _export = locator<BillExportService>();

  Uint8List? savedImage;

  @override
  void initState() {
    super.initState();
    _initializeReceiptLink();
    if (widget.history != null) {
      savedImage = widget.history!.imageBlob;
    }
  }

  Future<void> _initializeReceiptLink() async {
    if (widget.history != null && widget.history!.location != null) {
      final isValid = await _export.isImageUrl(widget.history!.location!);
      if (isValid) {
        receiptStore.setReceiptLink(widget.history!.location);
        LogService.i('Receipt link is valid, setting receipt link');
      } else {
        receiptStore.setReceiptLink(null);
        LogService.i('Receipt link is invalid, setting receipt link as null');
      }
    } else if (widget.history != null) {
      receiptStore.setReceiptLink(null);
      LogService.i('Receipt link is null, setting receipt link as null');
    }
  }

  Future<void> _captureAndShareImage() async {
    // Compute share origin synchronously to avoid using context after async gaps.
    final renderBox = context.findRenderObject() as RenderBox?;
    Rect origin;
    if (renderBox != null && renderBox.hasSize) {
      final position = renderBox.localToGlobal(Offset.zero);
      origin = position & renderBox.size;
    } else {
      final size = MediaQuery.of(context).size;
      origin = Rect.fromLTWH(0, 0, size.width, size.height);
    }

    Uint8List? image =
        savedImage ?? await _screenshotController.capture(pixelRatio: 3.0);
    if (image != null) {
      await _export.shareImage(image,
          fileName: 'bill_image.png', origin: origin);

      if (widget.history == null) {
        await _saveHistory(image);
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(captureImageErrorMessage)),
      );
      LogService.e('Failed to capture image');
    }
  }

  Future<void> _captureAndSaveImage() async {
    Uint8List? image =
        savedImage ?? await _screenshotController.capture(pixelRatio: 3.0);
    if (image != null) {
      final saved = await _export.saveToGallery(
          fileName: 'bill_image.png',
          title: 'bill_image',
          image: () async => image);

      if (saved) {
        receiptStore.showImageSaved();
        LogService.i('Image saved to gallery');
      } else if (mounted) {
        LogService.e('Failed to save image, assetEntity is null');
      }

      if (widget.history == null) {
        await _saveHistory(image);
      }
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(saveImageErrorMessage)),
      );
      LogService.e('Failed to capture or save image');
    }
  }

  Future<void> _saveHistory(Uint8List image) async {
    final items = receiptStore.items.map((item) => item).toList();
    final additionalCharges =
        receiptStore.additionalCharges.map((charge) => charge).toList();
    final additionalDiscounts =
        receiptStore.additionalDiscounts.map((discount) => discount).toList();

    final selectedFriends = friendStore.friends
        .where((friend) => friend.isSelected)
        .map((friend) => {
              'name': friend.name,
              'color': friend.color.toARGB32().toRadixString(16),
            })
        .toList();

    final location = receiptStore.receiptLink;

    await historyStore.saveHistory(
      image,
      json.encode(items),
      json.encode(additionalCharges),
      json.encode(additionalDiscounts),
      receiptStore.total.toDouble(),
      json.encode(selectedFriends),
      location,
    );
  }

  void _confirmAndDeleteHistory() {
    showDoubleCheckBottomSheet(
      context,
      title: '',
      message: deleteSplitMessage,
      onConfirm: _deleteHistory,
      confirmText: deleteText,
      cancelText: cancelButtonText,
      confirmButtonColor: const Color.fromRGBO(255, 59, 48, 1),
      flip: true,
    );
  }

  Future<void> _deleteHistory() async {
    if (widget.history != null) {
      await historyStore.deleteHistory(widget.history!.id);
      if (mounted) RouteUtils.toHome(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (savedImage == null) receiptStore.calculateImageDimensions();

    return Scaffold(
      body: Stack(
        children: [
          Container(
            color: Theme.of(context).primaryColor,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16.0),
                    child: Stack(alignment: Alignment.center, children: [
                      Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            NavigationButton(
                              handlesSystemBack: true,
                              onNavigate: () => savedImage != null
                                  ? RouteUtils.toHome(context)
                                  : RouteUtils.toBill(context),
                              svgIconPath: savedImage != null
                                  ? Assets.close
                                  : Assets.arrowLeft,
                            ),
                            if (widget.history == null)
                              Padding(
                                padding: const EdgeInsets.only(top: 24.0),
                                child: IconButton(
                                  padding: const EdgeInsets.all(0),
                                  icon: const CircularIconButton(
                                    iconSize: 24,
                                    backgroundSize: 48,
                                    svgIconPath: Assets.home,
                                  ),
                                  onPressed: () {
                                    RouteUtils.toHome(context);
                                  },
                                ),
                              )
                            else
                              Padding(
                                padding: const EdgeInsets.only(top: 24.0),
                                child: IconButton(
                                  padding: const EdgeInsets.all(0),
                                  icon: SvgPicture.asset(
                                    Assets.editSplit,
                                    width: 77,
                                    height: 38,
                                  ),
                                  onPressed: () {
                                    receiptStore.setReceiptData({
                                      'items':
                                          json.decode(widget.history!.items),
                                      'additional_charges': json.decode(
                                          widget.history!.additionalCharges),
                                      'additional_discounts': json.decode(
                                          widget.history!.additionalDiscounts),
                                      'location': receiptStore.receiptLink
                                    });
                                    RouteUtils.toBill(context);
                                  },
                                ),
                              )
                          ]),
                      Observer(
                        builder: (_) {
                          if (receiptStore.receiptLink != null) {
                            return Padding(
                              padding: const EdgeInsets.only(top: 24),
                              child: ReceiptThumbnail(
                                  imageUrl: receiptStore.receiptLink!),
                            );
                          } else {
                            return Container();
                          }
                        },
                      ),
                    ]),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Center(
                        child: savedImage != null
                            ? Image.memory(savedImage!)
                            : Screenshot(
                                controller: _screenshotController,
                                child: LayoutBuilder(
                                  builder: (context, constraints) {
                                    double maxWidth = receiptStore.imageWidth;
                                    double maxHeight = receiptStore.imageHeight;

                                    return FittedBox(
                                      fit: BoxFit.contain,
                                      child: ConstrainedBox(
                                        constraints: BoxConstraints(
                                          maxWidth: maxWidth,
                                          maxHeight: maxHeight,
                                        ),
                                        child: BillImage(),
                                      ),
                                    );
                                  },
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10.0),
                  Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (savedImage != null && widget.history?.id != 0)
                          IconButton(
                            icon: const CircularIconButton(
                              iconSize: 24,
                              backgroundSize: 48,
                              svgIconPath: Assets.delete,
                            ),
                            onPressed: _confirmAndDeleteHistory,
                          ),
                        if (savedImage != null && widget.history?.id != 0)
                          const SizedBox(width: 36.0),
                        IconButton(
                          icon: const CircularIconButton(
                            iconSize: 24,
                            backgroundSize: 48,
                            svgIconPath: Assets.share,
                          ),
                          onPressed: _captureAndShareImage,
                        ),
                        const SizedBox(width: 36.0),
                        IconButton(
                          icon: const CircularIconButton(
                            iconSize: 24,
                            backgroundSize: 48,
                            svgIconPath: Assets.download,
                          ),
                          onPressed: _captureAndSaveImage,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 61.0),
                ],
              ),
            ),
          ),
          const ImageSavedOverlay(),
        ],
      ),
    );
  }
}
