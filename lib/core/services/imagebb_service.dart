import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class ImageBBService {
  // Replace with your ImageBB API key
  static const String _apiKey = '71eb5172669d90de8c8c60121f0daed1';
  static const String _uploadUrl = 'https://api.imgbb.com/1/upload';

  /// Upload image to ImageBB and return the URL (for mobile platforms)
  static Future<String?> uploadImage(File imageFile) async {
    try {
      // Convert image to base64
      final bytes = await imageFile.readAsBytes();
      return await _uploadImageBytes(bytes);
    } catch (e) {
      print('Error uploading image to ImageBB: $e');
      return null;
    }
  }

  /// Upload image bytes to ImageBB and return the URL (for web platforms)
  static Future<String?> uploadImageBytes(Uint8List imageBytes) async {
    try {
      // Convert image to base64
      final base64Image = base64Encode(imageBytes);

      // Prepare the request
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));
      request.fields['key'] = _apiKey;
      request.fields['image'] = base64Image;

      // Send the request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final jsonResponse = json.decode(responseBody);

      if (jsonResponse['success'] == true) {
        return jsonResponse['data']['url'];
      } else {
        print('ImageBB upload failed: ${jsonResponse['error']['message']}');
        return null;
      }
    } catch (e) {
      print('Error uploading image to ImageBB: $e');
      return null;
    }
  }

  /// Internal method to upload image bytes
  static Future<String?> _uploadImageBytes(Uint8List imageBytes) async {
    try {
      // Convert image to base64
      final base64Image = base64Encode(imageBytes);

      // Prepare the request
      final request = http.MultipartRequest('POST', Uri.parse(_uploadUrl));
      request.fields['key'] = _apiKey;
      request.fields['image'] = base64Image;

      // Send the request
      final response = await request.send();
      final responseBody = await response.stream.bytesToString();
      final jsonResponse = json.decode(responseBody);

      if (jsonResponse['success'] == true) {
        return jsonResponse['data']['url'];
      } else {
        print('ImageBB upload failed: ${jsonResponse['error']['message']}');
        return null;
      }
    } catch (e) {
      print('Error uploading image to ImageBB: $e');
      return null;
    }
  }

  /// Upload multiple images and return list of URLs
  static Future<List<String>> uploadMultipleImages(
    List<File> imageFiles,
  ) async {
    List<String> uploadedUrls = [];

    for (File imageFile in imageFiles) {
      final url = await uploadImage(imageFile);
      if (url != null) {
        uploadedUrls.add(url);
      }
    }

    return uploadedUrls;
  }

  /// Delete image from ImageBB (Note: ImageBB doesn't provide delete API)
  /// Images will expire based on ImageBB's policy
  static Future<bool> deleteImage(String imageUrl) async {
    // ImageBB doesn't provide a delete API
    // Images will expire automatically based on their policy
    // You can implement your own cleanup logic if needed
    print('ImageBB does not support image deletion via API');
    return false;
  }

  /// Get image info from ImageBB
  static Future<Map<String, dynamic>?> getImageInfo(String imageUrl) async {
    try {
      // Extract image ID from URL
      final uri = Uri.parse(imageUrl);
      final pathSegments = uri.pathSegments;
      if (pathSegments.isNotEmpty) {
        final imageId = pathSegments.last.split('.').first;

        final response = await http.get(
          Uri.parse('https://api.imgbb.com/1/image/$imageId?key=$_apiKey'),
        );

        if (response.statusCode == 200) {
          return json.decode(response.body);
        }
      }
      return null;
    } catch (e) {
      print('Error getting image info: $e');
      return null;
    }
  }
}

/// ImageBB Response Model
class ImageBBResponse {
  final bool success;
  final ImageBBData? data;
  final ImageBBError? error;

  ImageBBResponse({required this.success, this.data, this.error});

  factory ImageBBResponse.fromJson(Map<String, dynamic> json) {
    return ImageBBResponse(
      success: json['success'] ?? false,
      data: json['data'] != null ? ImageBBData.fromJson(json['data']) : null,
      error: json['error'] != null
          ? ImageBBError.fromJson(json['error'])
          : null,
    );
  }
}

class ImageBBData {
  final String id;
  final String title;
  final String url;
  final String displayUrl;
  final int size;
  final int time;
  final String expiration;

  ImageBBData({
    required this.id,
    required this.title,
    required this.url,
    required this.displayUrl,
    required this.size,
    required this.time,
    required this.expiration,
  });

  factory ImageBBData.fromJson(Map<String, dynamic> json) {
    return ImageBBData(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      url: json['url'] ?? '',
      displayUrl: json['display_url'] ?? '',
      size: json['size'] ?? 0,
      time: json['time'] ?? 0,
      expiration: json['expiration'] ?? '',
    );
  }
}

class ImageBBError {
  final String message;
  final int code;

  ImageBBError({required this.message, required this.code});

  factory ImageBBError.fromJson(Map<String, dynamic> json) {
    return ImageBBError(
      message: json['message'] ?? '',
      code: json['code'] ?? 0,
    );
  }
}
