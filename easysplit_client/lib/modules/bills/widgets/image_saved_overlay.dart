import 'package:easysplit_flutter/common/utils/constants/constants.dart';
import 'package:easysplit_flutter/di/locator.dart';
import 'package:easysplit_flutter/modules/bills/stores/receipt_store.dart';
import 'package:flutter/material.dart';
import 'package:flutter_mobx/flutter_mobx.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// The "image saved" badge shown after a save ([ReceiptStore.showImageSaved]).
/// Place it directly in a [Stack].
class ImageSavedOverlay extends StatelessWidget {
  const ImageSavedOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    final receiptStore = locator<ReceiptStore>();
    return Observer(
      builder: (context) {
        if (receiptStore.isImageSavedVisible) {
          return Positioned(
            bottom: 60,
            left: MediaQuery.of(context).size.width / 2 - 102.5,
            child: SvgPicture.asset(
              Assets.imageSaved,
              width: 210,
              height: 85,
              fit: BoxFit.cover,
            ),
          );
        }
        return Container();
      },
    );
  }
}
