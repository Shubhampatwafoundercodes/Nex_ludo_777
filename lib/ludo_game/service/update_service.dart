import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

class UpdateService {
  static Future<String?> downloadApk({
    required String downloadUrl,
    required Function(double progress) onProgress,
    required Function(String error) onError,
  }) async {
    if (downloadUrl.trim().isEmpty) {
      onError("Download URL is empty.");
      return null;
    }

    try {
      final dio = Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 30),
          receiveTimeout: const Duration(minutes: 5),
          followRedirects: true,
        ),
      );

      final dir = await getTemporaryDirectory();
      
      // Extract dynamic file name from backend URL (e.g., nex_ludo.apk)
      String fileName = "app_update.apk";
      try {
        final uri = Uri.parse(downloadUrl.trim());
        if (uri.pathSegments.isNotEmpty && uri.pathSegments.last.contains('.')) {
          fileName = uri.pathSegments.last;
        }
      } catch (_) {}
      if (!fileName.endsWith('.apk')) {
        fileName = "$fileName.apk";
      }

      final filePath = "${dir.path}/$fileName";

      final oldFile = File(filePath);
      if (await oldFile.exists()) {
        try {
          await oldFile.delete();
        } catch (_) {}
      }

      await dio.download(
        downloadUrl.trim(),
        filePath,
        onReceiveProgress: (received, total) {
          if (total > 0) {
            onProgress(received / total);
          }
        },
      );

      final file = File(filePath);
      if (!await file.exists()) {
        onError("Downloaded APK file not found.");
        return null;
      }

      final length = await file.length();
      if (length < 1000) {
        try {
          await file.delete();
        } catch (_) {}
        onError("Downloaded file is invalid or too small. Server may have returned an error.");
        return null;
      }

      // Verify ZIP/APK Magic Header ('PK' = 0x50, 0x4B)
      final bytes = await file.openRead(0, 2).first;
      if (bytes.length < 2 || bytes[0] != 0x50 || bytes[1] != 0x4B) {
        try {
          await file.delete();
        } catch (_) {}
        onError("Downloaded file is not a valid APK package (Received HTML or corrupted file).");
        return null;
      }

      return filePath;
    } catch (e) {
      if (e is DioException && e.response?.statusCode == 404) {
        onError("APK file not found on server (HTTP 404).");
      } else {
        onError("Download failed: $e");
      }
      return null;
    }
  }

  static Future<void> installApk(String filePath) async {
    try {
      final file = File(filePath);
      if (!await file.exists()) return;

      if (Platform.isAndroid) {
        final status = await Permission.requestInstallPackages.status;
        if (!status.isGranted) {
          final req = await Permission.requestInstallPackages.request();
          if (!req.isGranted) return;
        }
      }

      final result = await OpenFilex.open(
        filePath,
        type: "application/vnd.android.package-archive",
      );

      if (kDebugMode) {
        print("Install result: ${result.type} - ${result.message}");
      }
    } catch (e) {
      debugPrint("Installer error: $e");
    }
  }
}
