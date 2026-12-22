import 'dart:io';
import 'dart:typed_data';
import 'dart:ui';

import 'package:easysplit_flutter/common/services/log_service.dart';
import 'package:http/http.dart' as http;
import 'package:injectable/injectable.dart';
import 'package:path_provider/path_provider.dart';
import 'package:photo_manager/photo_manager.dart';
import 'package:share_plus/share_plus.dart';

/// Sharing and saving bill / receipt images (file system, share sheet,
/// photo library), so pages don't talk to those plugins directly.
@LazySingleton()
class BillExportService {
  /// Whether [url] answers a HEAD request with 200 and an image content type.
  Future<bool> isImageUrl(String url) async {
    try {
      final response = await http.head(Uri.parse(url));
      return response.statusCode == 200 &&
          response.headers['content-type']?.startsWith('image/') == true;
    } catch (e) {
      return false;
    }
  }

  /// Writes [image] to the documents directory as [fileName] and opens the
  /// share sheet anchored at [origin].
  Future<void> shareImage(
    Uint8List image, {
    required String fileName,
    required Rect origin,
  }) async {
    final directory = await getApplicationDocumentsDirectory();
    final imagePath = '${directory.path}/$fileName';
    LogService.i('Image Path for Sharing: $imagePath');
    await File(imagePath).writeAsBytes(image);
    await Share.shareXFiles([XFile(imagePath)], sharePositionOrigin: origin);
  }

  /// Asks for photo-library access, then gets the bytes from [image], writes
  /// them to a temporary [fileName] and saves that file to the gallery.
  /// Returns whether the gallery accepted it; errors from [image] propagate.
  Future<bool> saveToGallery({
    required String fileName,
    required String title,
    required Future<Uint8List> Function() image,
  }) async {
    // Android 10+ (API 29) saves to the gallery without a permission, and the
    // app no longer declares READ_MEDIA_IMAGES; older Android still needs
    // WRITE_EXTERNAL_STORAGE, which this asks for.
    if (!Platform.isAndroid ||
        (int.tryParse(await PhotoManager.systemVersion()) ?? 0) < 29) {
      await PhotoManager.requestPermissionExtend();
    }
    final directory = await getTemporaryDirectory();
    final imagePath = '${directory.path}/$fileName';
    final bytes = await image();
    LogService.i('Image Path for Saving: $imagePath');
    await File(imagePath).writeAsBytes(bytes);

    // saveImageWithPath, not saveImage(bytes): unresolved issue on Android,
    // https://github.com/fluttercandies/flutter_photo_manager/issues/1007
    // photo_manager >= 3.3 throws on failure instead of returning null; keep
    // reporting it as `false` so callers (e.g. saving history) carry on.
    try {
      await PhotoManager.editor.saveImageWithPath(imagePath, title: title);
      return true;
    } catch (e) {
      LogService.e('saveImageWithPath failed: $e');
      return false;
    }
  }
}
