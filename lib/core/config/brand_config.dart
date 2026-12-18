/// Single source of truth for user-visible brand values.
///
/// Change these here instead of hard-coding brand strings in screens.
class BrandConfig {
  BrandConfig._();

  static const String appName = 'Vidhigya';
  static const String tagline = 'Learn. Practice. Achieve.';
  static const String legalEntity = 'Vidhigya';

  /// Public website used for "browse courses" and e-store product links.
  ///
  /// TODO(vidhigya): confirm the official Vidhigya domain before release.
  static const String websiteUrl = 'https://vidhigya.com';

  static String coursesUrl() => '$websiteUrl/courses';
  static String bookUrl(String slug) => '$websiteUrl/e-store/$slug';
  static String modulePackUrl(String slug) => '$websiteUrl/e-store/pack/$slug';
}
