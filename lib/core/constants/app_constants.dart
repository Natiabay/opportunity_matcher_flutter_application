class AppConstants {
  AppConstants._();

  static const String appName = 'ScholarPath';
  static const String appTagline = 'Your AI Opportunity Navigator';
  static const String appNameAmharic = 'ስኮላርፓዝ';

  static const List<String> opportunitySources = [
    'telegram:opportunitiescircleofficial',
    'telegram:opcorners',
    'telegram:opportunity_alerts',
    'linkedin:scholarshippk',
    'rss:opportunitydesk.org',
    'rss:scholars4dev.com',
    'rss:afterschoolafrica.com',
    'manual',
  ];

  static const List<String> fieldsOfStudy = [
    'Engineering',
    'Computer Science',
    'Medicine',
    'Business',
    'Law',
    'Agriculture',
    'Economics',
    'Education',
    'Social Sciences',
    'Natural Sciences',
    'Arts & Humanities',
    'Other',
  ];

  static const List<String> degreeLevels = ['Bachelor', 'Masters', 'PhD'];

  static const List<String> opportunityTypes = [
    'Scholarship',
    'Fellowship',
    'Internship',
    'Summer Camp',
    'Research Position',
    'Conference Grant',
  ];

  static const List<String> preferredCountries = [
    'USA',
    'UK',
    'Germany',
    'Canada',
    'Australia',
    'Netherlands',
    'Sweden',
    'France',
    'Ethiopia',
    'South Africa',
    'Japan',
    'China',
  ];

  static const Map<String, String> countryCodes = {
    'USA': 'US',
    'UK': 'GB',
    'Germany': 'DE',
    'Canada': 'CA',
    'Australia': 'AU',
    'Netherlands': 'NL',
    'Sweden': 'SE',
    'France': 'FR',
    'Ethiopia': 'ET',
    'South Africa': 'ZA',
    'Japan': 'JP',
    'China': 'CN',
  };
}
