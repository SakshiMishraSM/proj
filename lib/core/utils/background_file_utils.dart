import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:http/http.dart' as http;

/// Utility class for performing file I/O operations in background isolates
/// to prevent main thread blocking and frame drops
/// 
/// IMPORTANT: This implementation avoids BackgroundIsolateBinaryMessenger issues
/// by resolving platform channel calls (like getTemporaryDirectory) on the main thread
/// and passing resolved paths to isolates, rather than calling platform channels inside isolates.
class BackgroundFileUtils {
  /// Download an image from URL and save to temporary directory in background isolate
  static Future<File?> downloadImageToFile(String imageUrl) async {
    try {
      // Download image data in background
      final imageData = await compute(_downloadImageData, imageUrl);
      if (imageData == null) return null;

      // Resolve temp directory path on main thread to avoid platform channel issues in isolate
      final tempDir = await getTemporaryDirectory();
      final tempPath = tempDir.path;
      
      // Pass the resolved path to isolate instead of resolving inside isolate
      final pathData = _ImageSaveData(
        bytes: imageData.bytes,
        fileName: imageData.fileName,
        directoryPath: tempPath,
      );
      
      final file = await compute(_saveImageDataToPath, pathData);
      return file;
    } catch (e) {
      debugPrint('Error downloading image: $e');
      return null;
    }
  }

  /// Write bytes to file in background isolate
  static Future<File?> writeImageBytesToFile(Uint8List bytes, String fileName) async {
    try {
      // Resolve temp directory path on main thread
      final tempDir = await getTemporaryDirectory();
      final tempPath = tempDir.path;
      
      final pathData = _ImageSaveData(
        bytes: bytes,
        fileName: fileName,
        directoryPath: tempPath,
      );
      
      return await compute(_writeImageBytesToPath, pathData);
    } catch (e) {
      debugPrint('Error writing image bytes to file: $e');
      return null;
    }
  }

  /// Read image file as bytes in background isolate
  static Future<Uint8List?> readImageFileAsBytes(String filePath) async {
    try {
      return await compute(_readFileAsBytes, filePath);
    } catch (e) {
      debugPrint('Error reading image file: $e');
      return null;
    }
  }

  /// Copy file in background isolate
  static Future<File?> copyFileInBackground(String sourcePath, String destinationPath) async {
    try {
      final copyData = _FileCopyData(sourcePath: sourcePath, destinationPath: destinationPath);
      return await compute(_copyFile, copyData);
    } catch (e) {
      debugPrint('Error copying file: $e');
      return null;
    }
  }

  // ===== ISOLATE FUNCTIONS =====

  /// Download image data in isolate - this function runs in background thread
  static Future<_ImageDownloadData?> _downloadImageData(String imageUrl) async {
    try {
      final response = await http.get(Uri.parse(imageUrl));
      if (response.statusCode == 200) {
        final fileName = 'shared_image_${DateTime.now().millisecondsSinceEpoch}.jpg';
        return _ImageDownloadData(bytes: response.bodyBytes, fileName: fileName);
      }
    } catch (e) {
      debugPrint('Error in isolate downloading image: $e');
    }
    return null;
  }

  /// Save image data to file in isolate - this function runs in background thread
  /// Uses pre-resolved directory path to avoid platform channel calls in isolate
  static Future<File?> _saveImageDataToPath(_ImageSaveData saveData) async {
    try {
      final file = File('${saveData.directoryPath}/${saveData.fileName}');
      await file.writeAsBytes(saveData.bytes);
      return file;
    } catch (e) {
      debugPrint('Error in isolate saving image: $e');
      return null;
    }
  }

  /// Write image bytes to file in isolate
  /// Uses pre-resolved directory path to avoid platform channel calls in isolate
  static Future<File?> _writeImageBytesToPath(_ImageSaveData saveData) async {
    try {
      final file = File('${saveData.directoryPath}/${saveData.fileName}');
      await file.writeAsBytes(saveData.bytes);
      return file;
    } catch (e) {
      debugPrint('Error in isolate writing image bytes: $e');
      return null;
    }
  }

  /// Read file as bytes in isolate
  static Future<Uint8List?> _readFileAsBytes(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        return await file.readAsBytes();
      }
    } catch (e) {
      debugPrint('Error in isolate reading file: $e');
    }
    return null;
  }

  /// Copy file in isolate
  static Future<File?> _copyFile(_FileCopyData copyData) async {
    try {
      final sourceFile = File(copyData.sourcePath);
      if (await sourceFile.exists()) {
        return await sourceFile.copy(copyData.destinationPath);
      }
    } catch (e) {
      debugPrint('Error in isolate copying file: $e');
    }
    return null;
  }
}

// ===== DATA CLASSES FOR ISOLATE COMMUNICATION =====

class _ImageDownloadData {
  final Uint8List bytes;
  final String fileName;

  _ImageDownloadData({required this.bytes, required this.fileName});
}


class _ImageSaveData {
  final Uint8List bytes;
  final String fileName;
  final String directoryPath;

  _ImageSaveData({
    required this.bytes,
    required this.fileName,
    required this.directoryPath,
  });
}

class _FileCopyData {
  final String sourcePath;
  final String destinationPath;

  _FileCopyData({required this.sourcePath, required this.destinationPath});
}