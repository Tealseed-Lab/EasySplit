import 'package:cached_network_image/cached_network_image.dart';
import 'package:easysplit_flutter/common/utils/route/route_utils.dart';
import 'package:flutter/material.dart';

/// The 48×48 receipt photo in the bill and share headers; tapping it opens
/// the full-size image.
class ReceiptThumbnail extends StatelessWidget {
  const ReceiptThumbnail({super.key, required this.imageUrl});

  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        RouteUtils.openFullSizeImage(context, imageUrl: imageUrl);
      },
      child: Container(
        height: 48,
        width: 48,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.white, width: 2),
          borderRadius: BorderRadius.circular(8),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: CachedNetworkImage(
            imageUrl: imageUrl,
            placeholder: (context, url) => const CircularProgressIndicator(),
            errorWidget: (context, url, error) => const Icon(Icons.error),
            fit: BoxFit.cover,
          ),
        ),
      ),
    );
  }
}
