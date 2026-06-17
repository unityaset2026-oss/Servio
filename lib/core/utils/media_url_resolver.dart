import '../config/app_config.dart';

class MediaUrlResolver {
  const MediaUrlResolver._();

  static String resolve(String url) {
    return resolveWithSupabaseUrl(url, supabaseUrl: AppConfig.supabaseUrl);
  }

  static String resolveWithSupabaseUrl(
    String url, {
    required String supabaseUrl,
  }) {
    final uri = Uri.tryParse(url);
    final supabaseUri = Uri.tryParse(supabaseUrl);
    if (uri == null || supabaseUri == null) return url;

    final isR2DevUrl = uri.host.endsWith('.r2.dev');
    if (!isR2DevUrl) return url;

    final objectKey = uri.pathSegments.join('/');
    if (objectKey.isEmpty) return url;

    return supabaseUri
        .replace(path: '/functions/v1/r2-public-object/$objectKey')
        .toString();
  }

  static List<String> resolveAll(List<String> urls) {
    return urls.map(resolve).toList(growable: false);
  }
}
