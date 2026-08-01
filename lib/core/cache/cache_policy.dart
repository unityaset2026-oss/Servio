class CachePolicy {
  const CachePolicy._();

  static const prefixProfile = 'cache:profile';
  static const prefixJobs = 'cache:jobs';
  static const prefixOffers = 'cache:offers';
  static const prefixReviews = 'cache:reviews';
  static const prefixAppointments = 'cache:appointments';
  static const prefixCategories = 'cache:categories';
  static const prefixCities = 'cache:cities';
  static const prefixRegions = 'cache:regions';
  static const prefixDocTypes = 'cache:doc_types';
  static const prefixFavorites = 'cache:favorites';
  static const prefixNotifications = 'cache:notifications';
  static const prefixCatalog = 'cache:catalog';
  static const prefixProviderProfile = 'cache:providerProfile';
  static const prefixPortfolio = 'cache:portfolio';

  static const ttlProfile = Duration(minutes: 30);
  static const ttlJobs = Duration(minutes: 5);
  static const ttlOffers = Duration(minutes: 5);
  static const ttlReviews = Duration(minutes: 10);
  static const ttlAppointments = Duration(minutes: 5);
  static const ttlCategories = Duration(hours: 24);
  static const ttlCities = Duration(days: 7);
  static const ttlRegions = Duration(days: 7);
  static const ttlDocTypes = Duration(hours: 24);
  static const ttlFavorites = Duration(minutes: 15);
  static const ttlNotifications = Duration(minutes: 2);
  static const ttlCatalog = Duration(minutes: 30);
  static const ttlProviderProfile = Duration(hours: 1);
  static const ttlPortfolio = Duration(hours: 1);
}
