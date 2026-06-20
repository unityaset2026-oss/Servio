import '../config/app_config.dart';

enum MediaImageVariant {
  thumbnail(width: 150, height: 150),
  card(width: 400, height: 400),
  medium(width: 800, height: 800),
  full(width: 0, height: 0);

  const MediaImageVariant({required this.width, required this.height});

  final int width;
  final int height;

  bool get isOriginal => width == 0 && height == 0;
}

class MediaUrlResolver {
  const MediaUrlResolver._();

  static String resolve(
    String url, {
    MediaImageVariant variant = MediaImageVariant.full,
  }) {
    return resolveWithSupabaseUrl(
      url,
      supabaseUrl: AppConfig.supabaseUrl,
      variant: variant,
    );
  }

  static String resolveWithSupabaseUrl(
    String url, {
    required String supabaseUrl,
    MediaImageVariant variant = MediaImageVariant.full,
  }) {
    final uri = Uri.tryParse(url);
    final supabaseUri = Uri.tryParse(supabaseUrl);
    if (uri == null || supabaseUri == null) return url;

    final isR2DevUrl = uri.host.endsWith('.r2.dev');
    if (!isR2DevUrl) {
      // Custom domain URL — apply variant via Cloudflare Image Resizing path.
      // Standard format: /cdn-cgi/image/width=W,height=H,fit=F,format=A/<path>
      if (!variant.isOriginal) {
        return _buildCdnUrl(url, variant);
      }
      return url;
    }

    final objectKey = uri.pathSegments.join('/');
    if (objectKey.isEmpty) return url;

    var resolvedUrl = supabaseUri
        .replace(path: '/functions/v1/r2-public-object/$objectKey')
        .toString();

    // Append variant parameters for Cloudflare Image Resizing.
    // Query params are forwarded by the Edge Function proxy and consumed
    // by Cloudflare when Image Resizing is enabled on the zone.
    if (!variant.isOriginal) {
      resolvedUrl = _appendVariant(resolvedUrl, variant);
    }

    return resolvedUrl;
  }

  static String _appendVariant(String url, MediaImageVariant variant) {
    final separator = url.contains('?') ? '&' : '?';
    return '$url${separator}w=${variant.width}&h=${variant.height}&fit=cover&format=auto';
  }

  static String _buildCdnUrl(String url, MediaImageVariant variant) {
    final uri = Uri.parse(url);
    final transformPath =
        '/cdn-cgi/image/width=${variant.width},height=${variant.height},fit=cover,format=auto${uri.path}';
    return uri.replace(path: transformPath, query: uri.query).toString();
  }

  static List<String> resolveAll(
    List<String> urls, {
    MediaImageVariant variant = MediaImageVariant.full,
  }) {
    return urls
        .map((url) => resolve(url, variant: variant))
        .toList(growable: false);
  }
}
