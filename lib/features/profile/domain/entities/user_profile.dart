import 'package:cloud_firestore/cloud_firestore.dart';

class ProfileDetails {
  const ProfileDetails({
    this.fullName,
    this.fieldOfStudy,
    this.currentDegree,
    this.university,
    this.gpa,
    this.yearOfStudy,
    this.country = 'Ethiopia',
    this.bio,
    this.linkedinUrl,
    this.publicationsCount = 0,
  });

  final String? fullName;
  final String? fieldOfStudy;
  final String? currentDegree;
  final String? university;
  final double? gpa;
  final int? yearOfStudy;
  final String country;
  final String? bio;
  final String? linkedinUrl;
  final int publicationsCount;

  factory ProfileDetails.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const ProfileDetails();

    return ProfileDetails(
      fullName: json['fullName'] as String?,
      fieldOfStudy: json['fieldOfStudy'] as String?,
      currentDegree: json['currentDegree'] as String?,
      university: json['university'] as String?,
      gpa: (json['gpa'] as num?)?.toDouble(),
      yearOfStudy: json['yearOfStudy'] as int?,
      country: json['country'] as String? ?? 'Ethiopia',
      bio: json['bio'] as String?,
      linkedinUrl: json['linkedinUrl'] as String?,
      publicationsCount: json['publicationsCount'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (fullName != null) 'fullName': fullName,
      if (fieldOfStudy != null) 'fieldOfStudy': fieldOfStudy,
      if (currentDegree != null) 'currentDegree': currentDegree,
      if (university != null) 'university': university,
      if (gpa != null) 'gpa': gpa,
      if (yearOfStudy != null) 'yearOfStudy': yearOfStudy,
      'country': country,
      if (bio != null) 'bio': bio,
      if (linkedinUrl != null) 'linkedinUrl': linkedinUrl,
      'publicationsCount': publicationsCount,
    };
  }

  ProfileDetails copyWith({
    String? fullName,
    String? fieldOfStudy,
    String? currentDegree,
    String? university,
    double? gpa,
    int? yearOfStudy,
    String? country,
    String? bio,
    String? linkedinUrl,
    int? publicationsCount,
  }) {
    return ProfileDetails(
      fullName: fullName ?? this.fullName,
      fieldOfStudy: fieldOfStudy ?? this.fieldOfStudy,
      currentDegree: currentDegree ?? this.currentDegree,
      university: university ?? this.university,
      gpa: gpa ?? this.gpa,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      country: country ?? this.country,
      bio: bio ?? this.bio,
      linkedinUrl: linkedinUrl ?? this.linkedinUrl,
      publicationsCount: publicationsCount ?? this.publicationsCount,
    );
  }
}

class UserPreferences {
  const UserPreferences({
    this.opportunityTypes = const [],
    this.preferredCountries = const [],
    this.degreeTargets = const [],
    this.fundingTypes = const [],
    this.languages = const {},
    this.includeEthiopian = true,
  });

  final List<String> opportunityTypes;
  final List<String> preferredCountries;
  final List<String> degreeTargets;
  final List<String> fundingTypes;
  final Map<String, String> languages;
  final bool includeEthiopian;

  factory UserPreferences.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserPreferences();

    return UserPreferences(
      opportunityTypes: _parseStringList(json['opportunityTypes']),
      preferredCountries: _parseStringList(json['preferredCountries']),
      degreeTargets: _parseStringList(json['degreeTargets']),
      fundingTypes: _parseStringList(json['fundingTypes']),
      languages: _parseLanguageMap(json['languages']),
      includeEthiopian: json['includeEthiopian'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'opportunityTypes': opportunityTypes,
      'preferredCountries': preferredCountries,
      'degreeTargets': degreeTargets,
      'fundingTypes': fundingTypes,
      'languages': languages,
      'includeEthiopian': includeEthiopian,
    };
  }

  UserPreferences copyWith({
    List<String>? opportunityTypes,
    List<String>? preferredCountries,
    List<String>? degreeTargets,
    List<String>? fundingTypes,
    Map<String, String>? languages,
    bool? includeEthiopian,
  }) {
    return UserPreferences(
      opportunityTypes: opportunityTypes ?? this.opportunityTypes,
      preferredCountries: preferredCountries ?? this.preferredCountries,
      degreeTargets: degreeTargets ?? this.degreeTargets,
      fundingTypes: fundingTypes ?? this.fundingTypes,
      languages: languages ?? this.languages,
      includeEthiopian: includeEthiopian ?? this.includeEthiopian,
    );
  }

  static List<String> _parseStringList(dynamic value) {
    if (value is List) {
      return value.map((item) => item.toString()).toList();
    }
    return const [];
  }

  static Map<String, String> _parseLanguageMap(dynamic value) {
    if (value is Map) {
      return value.map(
        (key, item) => MapEntry(key.toString(), item.toString()),
      );
    }
    return const {};
  }
}

class UserStats {
  const UserStats({
    this.totalApplied = 0,
    this.totalSaved = 0,
    this.streakDays = 0,
    this.lastActive,
  });

  final int totalApplied;
  final int totalSaved;
  final int streakDays;
  final DateTime? lastActive;

  factory UserStats.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const UserStats();

    return UserStats(
      totalApplied: json['totalApplied'] as int? ?? 0,
      totalSaved: json['totalSaved'] as int? ?? 0,
      streakDays: json['streakDays'] as int? ?? 0,
      lastActive: _parseDateTime(json['lastActive']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'totalApplied': totalApplied,
      'totalSaved': totalSaved,
      'streakDays': streakDays,
      if (lastActive != null) 'lastActive': Timestamp.fromDate(lastActive!),
    };
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}

class UserProfile {
  const UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.profileComplete = false,
    this.cvUrl,
    this.cvParsedData = const {},
    this.profile,
    this.preferences,
    this.stats = const UserStats(),
    this.createdAt,
  });

  final String uid;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final bool profileComplete;
  final String? cvUrl;
  final Map<String, dynamic> cvParsedData;
  final ProfileDetails? profile;
  final UserPreferences? preferences;
  final UserStats stats;
  final DateTime? createdAt;

  factory UserProfile.fromFirestore(
    Map<String, dynamic> data, {
    required String uid,
  }) {
    return UserProfile(
      uid: uid,
      email: data['email'] as String? ?? '',
      displayName: data['displayName'] as String?,
      photoUrl: data['photoUrl'] as String?,
      profileComplete: data['profileComplete'] as bool? ?? false,
      cvUrl: data['cvUrl'] as String?,
      cvParsedData: Map<String, dynamic>.from(
        data['cvParsedData'] as Map? ?? const {},
      ),
      profile: ProfileDetails.fromJson(
        data['profile'] as Map<String, dynamic>?,
      ),
      preferences: UserPreferences.fromJson(
        data['preferences'] as Map<String, dynamic>?,
      ),
      stats: UserStats.fromJson(data['stats'] as Map<String, dynamic>?),
      createdAt: _parseDateTime(data['createdAt']),
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'uid': uid,
      'email': email,
      if (displayName != null) 'displayName': displayName,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'profileComplete': profileComplete,
      if (cvUrl != null) 'cvUrl': cvUrl,
      if (cvParsedData.isNotEmpty) 'cvParsedData': cvParsedData,
      if (profile != null) 'profile': profile!.toJson(),
      if (preferences != null) 'preferences': preferences!.toJson(),
      'stats': stats.toJson(),
      if (createdAt != null) 'createdAt': Timestamp.fromDate(createdAt!),
    };
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      uid: json['uid'] as String? ?? '',
      email: json['email'] as String? ?? '',
      displayName: json['displayName'] as String?,
      photoUrl: json['photoUrl'] as String?,
      profileComplete: json['profileComplete'] as bool? ?? false,
      cvUrl: json['cvUrl'] as String?,
      cvParsedData: Map<String, dynamic>.from(
        json['cvParsedData'] as Map? ?? const {},
      ),
      profile: ProfileDetails.fromJson(
        json['profile'] as Map<String, dynamic>?,
      ),
      preferences: UserPreferences.fromJson(
        json['preferences'] as Map<String, dynamic>?,
      ),
      stats: UserStats.fromJson(json['stats'] as Map<String, dynamic>?),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'email': email,
      if (displayName != null) 'displayName': displayName,
      if (photoUrl != null) 'photoUrl': photoUrl,
      'profileComplete': profileComplete,
      if (cvUrl != null) 'cvUrl': cvUrl,
      if (cvParsedData.isNotEmpty) 'cvParsedData': cvParsedData,
      if (profile != null) 'profile': profile!.toJson(),
      if (preferences != null) 'preferences': preferences!.toJson(),
      'stats': {
        'totalApplied': stats.totalApplied,
        'totalSaved': stats.totalSaved,
        'streakDays': stats.streakDays,
        if (stats.lastActive != null)
          'lastActive': stats.lastActive!.toIso8601String(),
      },
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? photoUrl,
    bool? profileComplete,
    String? cvUrl,
    Map<String, dynamic>? cvParsedData,
    ProfileDetails? profile,
    UserPreferences? preferences,
    UserStats? stats,
    DateTime? createdAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      profileComplete: profileComplete ?? this.profileComplete,
      cvUrl: cvUrl ?? this.cvUrl,
      cvParsedData: cvParsedData ?? this.cvParsedData,
      profile: profile ?? this.profile,
      preferences: preferences ?? this.preferences,
      stats: stats ?? this.stats,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }
}
