import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

class LogService {
  static late Logger logger;

  static Future<void> init() async {
    await _initializeLoggger();
  }

  static Future<void> _initializeLoggger() async {
    final prettyPrinter =
        PrettyPrinter(dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart);
    final simplePrinter = SimplePrinter(printTime: true);
    logger = Logger(
      filter: ProductionFilter(),
      printer: HybridPrinter(
        simplePrinter,
        error: prettyPrinter,
      ),
      output: MultiOutput(
        [ConsoleOutput(), FileOutput(file: File(await filePath()))],
      ),
    );

    rollFiles();
  }

  static Future<void> rollFiles() async {
    final directory = await getLogDirectory();
    final now = DateTime.now();
    final oneWeekAgo = now.subtract(const Duration(days: 7));

    try {
      List<FileSystemEntity> files = directory.listSync(recursive: false);

      for (var file in files) {
        if (isEZLogFile(file)) {
          var fileStat = await file.stat();
          var modifiedTime = fileStat.modified;
          if (modifiedTime.isBefore(oneWeekAgo)) {
            LogService.w(
                'logfile $file last modified at $modifiedTime, expired, delete it.');
            await file.delete();
          }
        }
      }
    } catch (e) {
      LogService.e('Error while rolling files: $e');
    }
  }

  static bool isEZLogFile(FileSystemEntity file) {
    var fileName = path.basename(file.path);
    return file is File &&
        ((fileName.startsWith("ezlog_") && fileName.endsWith(".txt")) ||
            fileName == 'log.txt');
  }

  static Future<Directory> getLogDirectory() async {
    return getApplicationDocumentsDirectory();
  }

  /// Zips every log file into `ezlog.zip` in the temp directory, encrypted
  /// with [password] (AES) when given, and returns its path.
  static Future<String?> packetLogFiles({String? password}) async {
    try {
      final directory = await getLogDirectory();
      final zipFilePath =
          path.join((await getTemporaryDirectory()).path, 'ezlog.zip');
      final files = directory
          .listSync(recursive: false)
          .whereType<File>()
          .where(isEZLogFile)
          .toList();

      await writeLogZip(files, zipFilePath, password);

      return zipFilePath;
    } catch (e) {
      LogService.e('Error while packing log files: $e');
      return null;
    }
  }

  /// Writes [files] into a new zip at [zipFilePath], each at the root under
  /// its own name. `addFile` and `close` are async: awaiting them is what
  /// makes the zip complete before it is shared (unawaited, the last entry
  /// could be missing).
  @visibleForTesting
  static Future<void> writeLogZip(
      List<File> files, String zipFilePath, String? password) async {
    final zipFile = File(zipFilePath);
    if (zipFile.existsSync()) {
      await zipFile.delete();
    }
    final encoder = ZipFileEncoder(password: password);
    encoder.create(zipFilePath);
    for (final file in files) {
      await encoder.addFile(file, path.basename(file.path));
    }
    await encoder.close();
  }

  static Future<String> filePath() async {
    final directory = await getLogDirectory();
    final now = DateTime.now();
    final dateTime =
        '${now.year}_${now.month}_${now.day}_${now.hour}_${now.minute}_${now.second}';
    final filePath = path.join(directory.path, 'ezlog_$dateTime.txt');
    return filePath;
  }

  static Future<int> fileSize() async {
    try {
      int length = 0;
      final directory = await getLogDirectory();
      List<FileSystemEntity> files = directory.listSync(recursive: false);
      for (var file in files) {
        if (file is File) {
          if (isEZLogFile(file)) {
            length += await file.length();
          }
        }
      }

      return length;
    } catch (e) {
      LogService.e('Error while packing log files: $e');
      return 0;
    }
  }

  static Future<void> clean() async {
    logger.close();
    final directory = await getLogDirectory();
    List<FileSystemEntity> files = directory.listSync(recursive: false);
    for (var file in files) {
      if (isEZLogFile(file)) {
        await file.delete();
      }
    }
    _initializeLoggger();
  }

  static void t(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!logger.isClosed()) {
      logger.t(message, time: time, error: error, stackTrace: stackTrace);
    }
  }

  static void d(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!logger.isClosed()) {
      logger.d(message, time: time, error: error, stackTrace: stackTrace);
    }
  }

  static void i(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!logger.isClosed()) {
      logger.i(message, time: time, error: error, stackTrace: stackTrace);
    }
  }

  static void w(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!logger.isClosed()) {
      logger.w(message, time: time, error: error, stackTrace: stackTrace);
    }
  }

  static void e(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!logger.isClosed()) {
      logger.e(message, time: time, error: error, stackTrace: stackTrace);
    }
  }

  static void f(
    dynamic message, {
    DateTime? time,
    Object? error,
    StackTrace? stackTrace,
  }) {
    if (!logger.isClosed()) {
      logger.f(message, time: time, error: error, stackTrace: stackTrace);
    }
  }
}
