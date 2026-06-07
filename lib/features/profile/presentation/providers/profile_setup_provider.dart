import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/user_profile.dart';

class ProfileSetupState {
  const ProfileSetupState({
    this.fullName = '',
    this.fieldOfStudy,
    this.currentDegree = 'Masters',
    this.university = '',
    this.gpa = 3.5,
    this.yearOfStudy = 2,
    this.opportunityTypes = const {'Scholarship', 'Fellowship'},
    this.preferredCountries = const {'USA', 'UK', 'Germany', 'Ethiopia'},
    this.languages = const {'english': 'B2', 'french': 'A1'},
    this.includeEthiopian = true,
  });

  final String fullName;
  final String? fieldOfStudy;
  final String currentDegree;
  final String university;
  final double gpa;
  final int yearOfStudy;
  final Set<String> opportunityTypes;
  final Set<String> preferredCountries;
  final Map<String, String> languages;
  final bool includeEthiopian;

  ProfileSetupState copyWith({
    String? fullName,
    String? fieldOfStudy,
    String? currentDegree,
    String? university,
    double? gpa,
    int? yearOfStudy,
    Set<String>? opportunityTypes,
    Set<String>? preferredCountries,
    Map<String, String>? languages,
    bool? includeEthiopian,
  }) {
    return ProfileSetupState(
      fullName: fullName ?? this.fullName,
      fieldOfStudy: fieldOfStudy ?? this.fieldOfStudy,
      currentDegree: currentDegree ?? this.currentDegree,
      university: university ?? this.university,
      gpa: gpa ?? this.gpa,
      yearOfStudy: yearOfStudy ?? this.yearOfStudy,
      opportunityTypes: opportunityTypes ?? this.opportunityTypes,
      preferredCountries: preferredCountries ?? this.preferredCountries,
      languages: languages ?? this.languages,
      includeEthiopian: includeEthiopian ?? this.includeEthiopian,
    );
  }

  ProfileDetails toProfileDetails() {
    return ProfileDetails(
      fullName: fullName,
      fieldOfStudy: fieldOfStudy,
      currentDegree: currentDegree.toLowerCase(),
      university: university,
      gpa: gpa,
      yearOfStudy: yearOfStudy,
      country: 'Ethiopia',
    );
  }

  UserPreferences toPreferences() {
    return UserPreferences(
      opportunityTypes: opportunityTypes.toList(),
      preferredCountries: preferredCountries.toList(),
      degreeTargets: [currentDegree.toLowerCase()],
      fundingTypes: const ['full', 'partial'],
      languages: languages,
      includeEthiopian: includeEthiopian,
    );
  }
}

class ProfileSetupNotifier extends StateNotifier<ProfileSetupState> {
  ProfileSetupNotifier() : super(const ProfileSetupState());

  void updateStep1({
    required String fullName,
    required String fieldOfStudy,
    required String currentDegree,
    required String university,
    required double gpa,
    required int yearOfStudy,
  }) {
    state = state.copyWith(
      fullName: fullName,
      fieldOfStudy: fieldOfStudy,
      currentDegree: currentDegree,
      university: university,
      gpa: gpa,
      yearOfStudy: yearOfStudy,
    );
  }

  void updateStep2({
    required Set<String> opportunityTypes,
    required Set<String> preferredCountries,
    required Map<String, String> languages,
    required bool includeEthiopian,
  }) {
    state = state.copyWith(
      opportunityTypes: opportunityTypes,
      preferredCountries: preferredCountries,
      languages: languages,
      includeEthiopian: includeEthiopian,
    );
  }
}

final profileSetupProvider =
    StateNotifierProvider<ProfileSetupNotifier, ProfileSetupState>(
  (ref) => ProfileSetupNotifier(),
);
