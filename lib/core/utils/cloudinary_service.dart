import 'dart:convert';
import 'package:image_picker/image_picker.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:http/http.dart' as http;

class CloudinaryService {
  static String get cloudName => dotenv.env['CLOUDINARY_CLOUD_NAME'] ?? '';
  static String get apiKey => dotenv.env['CLOUDINARY_API_KEY'] ?? '';
  static String get apiSecret => dotenv.env['CLOUDINARY_API_SECRET'] ?? '';

  static String get _uploadUrl =>
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload';

  /// Generate a SHA-1 signature for signed upload
  static String _generateSignature(Map<String, String> params) {
    // Sort params alphabetically and join as key=value&key=value
    final sortedKeys = params.keys.toList()..sort();
    final stringToSign =
        sortedKeys.map((k) => '$k=${params[k]}').join('&');
    // Append API secret
    final bytes = utf8.encode('$stringToSign$apiSecret');
    return sha1.convert(bytes).toString();
  }

  /// Upload an image file to Cloudinary using signed upload
  static Future<String> uploadImage(
    XFile imageFile, {
    String folder = 'sri_venkateswara_nursery/plants',
  }) async {
    if (cloudName.isEmpty || apiKey.isEmpty || apiSecret.isEmpty) {
      throw Exception(
          'Cloudinary not configured. Please set CLOUDINARY_CLOUD_NAME, '
          'CLOUDINARY_API_KEY, and CLOUDINARY_API_SECRET in .env');
    }

    final timestamp = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString();

    // Parameters that need to be signed
    final paramsToSign = {
      'folder': folder,
      'timestamp': timestamp,
    };

    final signature = _generateSignature(paramsToSign);

    final uri = Uri.parse(_uploadUrl);
    final request = http.MultipartRequest('POST', uri)
      ..fields['folder'] = folder
      ..fields['timestamp'] = timestamp
      ..fields['api_key'] = apiKey
      ..fields['signature'] = signature
      ..files.add(http.MultipartFile.fromBytes(
        'file',
        await imageFile.readAsBytes(),
        filename: imageFile.name,
      ));

    final response = await request.send();
    if (response.statusCode != 200) {
      final body = await response.stream.bytesToString();
      throw Exception('Failed to upload image: $body');
    }

    final body = await response.stream.bytesToString();
    final json = jsonDecode(body);
    return json['secure_url'] as String;
  }

  /// Upload multiple images and return list of URLs
  static Future<List<String>> uploadImages(
    List<XFile> imageFiles, {
    String folder = 'sri_venkateswara_nursery/plants',
  }) async {
    final futures =
        imageFiles.map((file) => uploadImage(file, folder: folder));
    return Future.wait(futures);
  }
}
