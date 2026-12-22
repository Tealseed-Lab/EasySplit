import 'package:cached_network_image/cached_network_image.dart';
import 'package:easysplit_flutter/common/services/bill_export_service.dart';
import 'package:easysplit_flutter/common/services/log_service.dart';
import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:easysplit_flutter/common/widgets/buttons/circular_icon_button.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:easysplit_flutter/modules/bills/widgets/image_saved_overlay.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class FullSizeImagePage extends StatelessWidget {
  final String imageUrl;

  const FullSizeImagePage({super.key, required this.imageUrl});

  ReceiptStore get receiptStore => locator<ReceiptStore>();

  Future<void> _downloadAndSaveImage() async {
    try {
      final saved = await locator<BillExportService>().saveToGallery(
        fileName: 'receipt_image.jpeg',
        title: 'receipt_image',
        image: () async {
          final response = await http.get(Uri.parse(imageUrl));
          if (response.statusCode < 200 || response.statusCode >= 300) {
            throw http.ClientException(
                'Download failed: ${response.statusCode}',
                response.request?.url);
          }
          return response.bodyBytes;
        },
      );
      if (saved) {
        receiptStore.showImageSaved();
        LogService.i('Receipt image saved to gallery');
      } else {
        LogService.e('Failed to save receipt image, assetEntity is null');
      }
    } catch (e) {
      LogService.e('Error saving receipt image');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        color: Colors.black,
        child: Stack(children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 120.0),
            child: Center(
              child: CachedNetworkImage(
                imageUrl: imageUrl,
                placeholder: (context, url) =>
                    const CircularProgressIndicator(),
                errorWidget: (context, url, error) => const Icon(Icons.error),
                fit: BoxFit.contain,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 56, 16, 0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                IconButton(
                  padding: const EdgeInsets.all(0),
                  icon: const CircularIconButton(
                    iconSize: 24,
                    backgroundSize: 48,
                    svgIconPath: Assets.arrowLeft,
                  ),
                  onPressed: () {
                    RouteUtils.pop(context);
                  },
                ),
                IconButton(
                  padding: const EdgeInsets.all(0),
                  icon: const CircularIconButton(
                    iconSize: 24,
                    backgroundSize: 48,
                    svgIconPath: Assets.download,
                  ),
                  onPressed: () {
                    _downloadAndSaveImage();
                  },
                )
              ],
            ),
          ),
          const ImageSavedOverlay(),
        ]),
      ),
    );
  }
}
