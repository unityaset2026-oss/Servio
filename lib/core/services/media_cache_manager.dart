import 'package:flutter_cache_manager/flutter_cache_manager.dart';

class MediaCacheManager {
  static const String key = 'servioMediaCache';

  static CacheManager instance = CacheManager(
    Config(
      key,
      stalePeriod: const Duration(days: 30),
      maxNrOfCacheObjects: 500,
      repo: JsonCacheInfoRepository(databaseName: key),
      fileService: HttpFileService(),
    ),
  );
}
