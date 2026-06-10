/// App store and deep-link constants.
class AppLinks {
  AppLinks._();

  static const String androidPackageId = 'com.opportunityapp';
  static const String webAppUrl = 'https://opportunities-sites.web.app';

  static const String playStoreUrl =
      'https://play.google.com/store/apps/details?id=$androidPackageId';

  static const String playStoreMarketUrl =
      'market://details?id=$androidPackageId';

  /// Optional: host a release APK on Firebase Hosting and set URL here.
  static const String? apkDownloadUrl = null;

  static const String installPromptDismissedKey = 'install_prompt_dismissed_v1';
}
