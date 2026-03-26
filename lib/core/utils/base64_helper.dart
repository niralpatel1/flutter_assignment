import 'dart:convert';
import 'dart:io';

class Base64Helper {
  /// Convert a file to base64 string
  static Future<String> fileToBase64(String filePath) async {
    final file = File(filePath);
    final bytes = await file.readAsBytes();
    return base64Encode(bytes);
  }

  /// Get file extension from path
  static String getExtension(String filePath) {
    return filePath.split('.').last.toLowerCase();
  }

  /// Get both base64 and extension from file path
  static Future<({String base64, String ext})> processFile(
      String filePath) async {
    final base64 = await fileToBase64(filePath);
    final ext = getExtension(filePath);
    return (base64: base64, ext: ext);
  }
}