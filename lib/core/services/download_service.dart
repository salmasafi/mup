import 'dart:developer';
import 'dart:io';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:dio/dio.dart';
import 'package:open_file/open_file.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'api_service.dart';

class DownloadService {
  static final Dio _dio = Dio();

  /// تحميل ملف من URL
  static Future<String?> downloadFile({
    required String url,
    required String fileName,
    Function(int, int)? onProgress,
  }) async {
    try {
      // 1. طلب الأذونات
      final hasPermission = await _requestPermission();
      if (!hasPermission) {
        throw Exception('Storage permission denied');
      }

      // 2. الحصول على مسار التحميل
      final savePath = await _getSavePath(fileName);
      if (savePath == null) {
        throw Exception('Could not get download path');
      }

      log('Downloading file to: $savePath');
      log('From URL: $url');

      // 3. تحميل الملف
      await _dio.download(
        url,
        savePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toStringAsFixed(0);
            log('Download progress: $progress%');
            onProgress?.call(received, total);
          }
        },
        options: Options(
          headers: {'Authorization': 'Bearer ${await _getToken()}'},
          responseType: ResponseType.bytes,
          followRedirects: true,
          validateStatus: (status) => status! < 500,
        ),
      );

      log('Download completed: $savePath');
      return savePath;
    } on DioException catch (e) {
      log('Dio error: ${e.message}');
      if (e.response != null) {
        log('Response: ${e.response?.data}');
        log('Status code: ${e.response?.statusCode}');
      }
      rethrow;
    } catch (e) {
      log('Download error: $e');
      rethrow;
    }
  }

  /// طلب أذونات التخزين
  static Future<bool> _requestPermission() async {
    if (Platform.isAndroid) {
      // الحصول على إصدار Android الفعلي
      final androidInfo = await DeviceInfoPlugin().androidInfo;
      final sdkInt = androidInfo.version.sdkInt;

      log('Android SDK version: $sdkInt');

      // Android 13+ (API 33+)
      if (sdkInt >= 33) {
        // لا يحتاج أذونات للتحميل في Downloads
        return true;
      } else if (sdkInt >= 30) {
        // Android 11-12 (API 30-32)
        final status = await Permission.storage.request();
        if (status.isDenied) {
          // إذا تم الرفض، حاول طلب إدارة الملفات
          final manageStatus = await Permission.manageExternalStorage.request();
          return manageStatus.isGranted;
        }
        return status.isGranted;
      } else {
        // Android 10 وما دون (API 29-)
        final status = await Permission.storage.request();
        return status.isGranted;
      }
    }
    
    // iOS أو منصات أخرى (لن نستخدمها حالياً)
    return true;
  }

  /// الحصول على مسار الحفظ
  static Future<String?> _getSavePath(String fileName) async {
    try {
      if (Platform.isAndroid) {
        final androidInfo = await DeviceInfoPlugin().androidInfo;
        final sdkInt = androidInfo.version.sdkInt;

        Directory? directory;

        // محاولة الوصول لمجلد Download الرئيسي
        final downloadDir = Directory('/storage/emulated/0/Download');
        
        if (await downloadDir.exists() && sdkInt < 30) {
          // Android 10 وما دون - يمكن الوصول المباشر
          directory = downloadDir;
        } else {
          // Android 11+ أو إذا فشل الوصول المباشر
          final externalDir = await getExternalStorageDirectory();
          if (externalDir != null) {
            // إنشاء مجلد Downloads داخل مجلد التطبيق
            final appDownloadPath = Directory('${externalDir.path}/Downloads');
            if (!await appDownloadPath.exists()) {
              await appDownloadPath.create(recursive: true);
            }
            directory = appDownloadPath;
          }
        }

        if (directory != null) {
          // التأكد من عدم وجود ملف بنفس الاسم
          String finalPath = '${directory.path}/$fileName';
          File file = File(finalPath);

          int counter = 1;
          while (await file.exists()) {
            final nameParts = fileName.split('.');
            if (nameParts.length > 1) {
              final extension = nameParts.last;
              final nameWithoutExt =
                  nameParts.sublist(0, nameParts.length - 1).join('.');
              finalPath =
                  '${directory.path}/$nameWithoutExt($counter).$extension';
            } else {
              finalPath = '${directory.path}/$fileName($counter)';
            }
            file = File(finalPath);
            counter++;
          }

          log('Save path determined: $finalPath');
          return finalPath;
        }
      }
    } catch (e) {
      log('Error getting save path: $e');
    }
    return null;
  }

  /// الحصول على التوكن من ApiService
  static Future<String?> _getToken() async {
    try {
      final token = ApiService.userToken;
      if (token != null && token.isNotEmpty) {
        log('Token retrieved successfully');
        return token;
      }
      log('No token found');
      return null;
    } catch (e) {
      log('Error getting token: $e');
      return null;
    }
  }

  /// فتح الملف بعد التحميل
  static Future<void> openFile(String filePath) async {
    try {
      log('Attempting to open file: $filePath');
      final result = await OpenFile.open(filePath);
      log('Open file result: ${result.message}');
      
      if (result.type != ResultType.done) {
        log('Failed to open file: ${result.type}');
      }
    } catch (e) {
      log('Error opening file: $e');
    }
  }
}