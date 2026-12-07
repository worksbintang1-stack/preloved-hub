import '../config/api_config.dart';

class ImageHelper {
  static String getProxyImageUrl(String imageUrl) {
    final trimmedUrl = imageUrl.trim();
    final uri = Uri.tryParse(trimmedUrl);
    if (uri == null ||
        uri.scheme != 'https' ||
        !(uri.host == 'cloudinary.com' ||
            uri.host.endsWith('.cloudinary.com'))) {
      return trimmedUrl;
    }

    return Uri.parse('${ApiConfig.baseUrl}/proxy-image')
        .replace(queryParameters: {'url': uri.toString()})
        .toString();
  }

  static bool isCloudinaryUrl(String url) {
    final uri = Uri.tryParse(url);
    return uri != null &&
        (uri.host == 'cloudinary.com' ||
            uri.host.endsWith('.cloudinary.com'));
  }
}
