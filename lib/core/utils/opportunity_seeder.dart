import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// One-time bootstrap of verified opportunities (Spark plan — no Cloud Functions required).
class OpportunitySeeder {
  OpportunitySeeder._();

  static Future<void> seedIfEmpty({required String? adminEmail}) async {
    if (adminEmail != 'natiabay1221@gmail.com') return;

    final firestore = FirebaseFirestore.instance;
    final existing = await firestore.collection('opportunities').limit(1).get();
    if (existing.docs.isNotEmpty) return;

    debugPrint('Seeding initial verified opportunities...');
    final batch = firestore.batch();
    final now = Timestamp.now();

    for (final data in _seedData) {
      final id = data['id'] as String;
      batch.set(firestore.collection('opportunities').doc(id), {
        ...data..remove('id'),
        'createdAt': now,
        'updatedAt': now,
        'viewCount': 0,
      });
    }

    await batch.commit();
    debugPrint('Seeded ${_seedData.length} opportunities.');
  }

  static final List<Map<String, dynamic>> _seedData = [
    {
      'id': 'fulbright-2026',
      'title': 'Fulbright Foreign Student Program 2026',
      'organization': 'U.S. Department of State',
      'country': 'USA',
      'countryCode': 'US',
      'type': 'scholarship',
      'fundingType': 'full',
      'degreeLevel': ['masters', 'phd'],
      'description':
          'Graduate study and research in the United States. Covers tuition, airfare, living stipend, and health insurance.',
      'officialDescription':
          'Fulbright grants are awarded through a competitive, merit-based process.',
      'requirements': [
        'Bachelor\'s degree',
        'English proficiency',
        'Strong academic record',
      ],
      'benefits': ['Full tuition', 'Monthly stipend', 'Airfare', 'Insurance'],
      'applicationGuidance':
          'Create an account on the Fulbright portal and submit all documents before the deadline.',
      'applicationUrl': 'https://foreign.fulbrightonline.org/',
      'sourceUrl': 'https://foreign.fulbrightonline.org/',
      'aggregatorSource': 'official',
      'authenticityScore': 98,
      'isActive': true,
      'isEthiopian': false,
      'isVerified': true,
      'tags': ['USA', 'graduate'],
      'deadline': Timestamp.fromDate(DateTime(2026, 10, 15)),
    },
    {
      'id': 'chevening-2026',
      'title': 'Chevening Scholarships 2026',
      'organization': 'UK FCDO',
      'country': 'UK',
      'countryCode': 'GB',
      'type': 'scholarship',
      'fundingType': 'full',
      'degreeLevel': ['masters'],
      'description':
          'UK government scholarship for future leaders. One-year fully funded master\'s at any UK university.',
      'requirements': ['Undergraduate degree', '2 years work experience'],
      'benefits': ['Tuition', 'Stipend', 'Travel'],
      'applicationGuidance':
          'Register on chevening.org and submit your application online.',
      'applicationUrl': 'https://www.chevening.org/apply/',
      'sourceUrl': 'https://www.chevening.org/',
      'aggregatorSource': 'official',
      'authenticityScore': 99,
      'isActive': true,
      'isEthiopian': false,
      'isVerified': true,
      'tags': ['UK', 'masters'],
      'deadline': Timestamp.fromDate(DateTime(2026, 11, 5)),
    },
    {
      'id': 'daad-epos-2026',
      'title': 'DAAD EPOS Scholarships',
      'organization': 'DAAD Germany',
      'country': 'Germany',
      'countryCode': 'DE',
      'type': 'scholarship',
      'fundingType': 'full',
      'degreeLevel': ['masters'],
      'description':
          'Development-related postgraduate courses at German universities.',
      'requirements': ['Bachelor\'s degree', '2 years experience'],
      'benefits': ['Allowance', 'Travel', 'Insurance'],
      'applicationGuidance':
          'Apply to your chosen university and submit DAAD scholarship forms.',
      'applicationUrl':
          'https://www.daad.de/en/study-and-research-in-germany/scholarships/',
      'sourceUrl': 'https://www.daad.de/',
      'aggregatorSource': 'official',
      'authenticityScore': 97,
      'isActive': true,
      'isEthiopian': false,
      'isVerified': true,
      'tags': ['Germany'],
      'deadline': Timestamp.fromDate(DateTime(2026, 8, 31)),
    },
    {
      'id': 'ethio-moe-masters',
      'title': 'Ethiopia MOE Graduate Scholarship',
      'organization': 'Ministry of Education, Ethiopia',
      'country': 'Ethiopia',
      'countryCode': 'ET',
      'type': 'scholarship',
      'fundingType': 'partial',
      'degreeLevel': ['masters'],
      'description':
          'Local master\'s scholarship at Ethiopian public universities.',
      'requirements': ['Ethiopian citizenship', 'GPA ≥ 3.0'],
      'benefits': ['Tuition waiver', 'Stipend'],
      'applicationGuidance':
          'Apply through your university registrar office.',
      'applicationUrl': 'https://www.moe.gov.et/',
      'sourceUrl': 'https://www.moe.gov.et/',
      'aggregatorSource': 'official',
      'authenticityScore': 90,
      'isActive': true,
      'isEthiopian': true,
      'isVerified': true,
      'tags': ['Ethiopia'],
      'deadline': Timestamp.fromDate(DateTime(2026, 7, 30)),
    },
    {
      'id': 'mastercard-foundation-2026',
      'title': 'Mastercard Foundation Scholars',
      'organization': 'Mastercard Foundation',
      'country': 'Canada',
      'countryCode': 'CA',
      'type': 'scholarship',
      'fundingType': 'full',
      'degreeLevel': ['bachelors', 'masters'],
      'description':
          'Comprehensive scholarship for talented young Africans at partner universities.',
      'requirements': ['African citizenship', 'Academic talent'],
      'benefits': ['Full tuition', 'Accommodation', 'Leadership training'],
      'applicationGuidance':
          'Apply through the partner university\'s Mastercard Foundation portal.',
      'applicationUrl': 'https://mastercardfdn.org/all/scholars/',
      'sourceUrl': 'https://mastercardfdn.org/',
      'aggregatorSource': 'telegram:opportunitiescircleofficial',
      'authenticityScore': 95,
      'isActive': true,
      'isEthiopian': false,
      'isVerified': true,
      'tags': ['Africa'],
      'deadline': Timestamp.fromDate(DateTime(2026, 9, 1)),
    },
  ];
}
