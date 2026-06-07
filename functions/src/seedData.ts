import * as admin from "firebase-admin";
import { Timestamp } from "firebase-admin/firestore";

export const SEED_OPPORTUNITIES = [
  {
    id: "fulbright-2026",
    title: "Fulbright Foreign Student Program 2026",
    organization: "U.S. Department of State",
    country: "USA",
    countryCode: "US",
    type: "scholarship",
    fundingType: "full",
    degreeLevel: ["masters", "phd"],
    description:
      "Graduate study and research in the United States. Covers tuition, airfare, living stipend, and health insurance for Ethiopian and international students.",
    officialDescription:
      "Fulbright grants are awarded through a competitive, merit-based process for academic excellence and leadership.",
    requirements: [
      "Bachelor's degree or equivalent",
      "English proficiency (TOEFL/IELTS)",
      "Strong academic record",
      "Leadership and community service",
    ],
    benefits: ["Full tuition", "Monthly stipend", "Round-trip airfare", "Health insurance"],
    applicationGuidance:
      "Create an account on the Fulbright portal, upload transcripts and recommendation letters, and submit before the national deadline.",
    applicationUrl: "https://foreign.fulbrightonline.org/",
    sourceUrl: "https://foreign.fulbrightonline.org/",
    aggregatorSource: "official",
    authenticityScore: 98,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["USA", "graduate", "fully-funded"],
    deadline: Timestamp.fromDate(new Date("2026-10-15")),
  },
  {
    id: "chevening-2026",
    title: "Chevening Scholarships 2026",
    organization: "UK Foreign, Commonwealth & Development Office",
    country: "UK",
    countryCode: "GB",
    type: "scholarship",
    fundingType: "full",
    degreeLevel: ["masters"],
    description:
      "UK government global scholarship for future leaders. One-year fully funded master's at any UK university.",
    requirements: [
      "Undergraduate degree",
      "2 years work experience",
      "English language requirement",
    ],
    benefits: ["University tuition", "Monthly stipend", "Travel costs"],
    applicationGuidance:
      "Register on chevening.org, choose three UK courses, submit essays and references online.",
    applicationUrl: "https://www.chevening.org/apply/",
    sourceUrl: "https://www.chevening.org/",
    aggregatorSource: "official",
    authenticityScore: 99,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["UK", "masters"],
    deadline: Timestamp.fromDate(new Date("2026-11-05")),
  },
  {
    id: "daad-epos-2026",
    title: "DAAD EPOS Postgraduate Scholarships",
    organization: "DAAD Germany",
    country: "Germany",
    countryCode: "DE",
    type: "scholarship",
    fundingType: "full",
    degreeLevel: ["masters"],
    description:
      "Development-related postgraduate courses at German universities for professionals from developing countries.",
    requirements: ["Bachelor's degree", "2 years work experience"],
    benefits: ["Monthly allowance", "Travel allowance", "Insurance"],
    applicationGuidance:
      "Apply to your chosen German university and submit DAAD forms before the course deadline.",
    applicationUrl: "https://www.daad.de/en/study-and-research-in-germany/scholarships/",
    sourceUrl: "https://www.daad.de/",
    aggregatorSource: "official",
    authenticityScore: 97,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["Germany", "development"],
    deadline: Timestamp.fromDate(new Date("2026-08-31")),
  },
  {
    id: "ethio-moe-masters",
    title: "Ethiopia Ministry of Education — Graduate Scholarship",
    organization: "Ministry of Education, Ethiopia",
    country: "Ethiopia",
    countryCode: "ET",
    type: "scholarship",
    fundingType: "partial",
    degreeLevel: ["masters"],
    description:
      "Local master's scholarship at Ethiopian public universities for high-achieving students.",
    requirements: ["Ethiopian citizenship", "GPA ≥ 3.0", "Age under 35"],
    benefits: ["Tuition waiver", "Monthly stipend"],
    applicationGuidance:
      "Apply through your university registrar with certified documents during the intake window.",
    applicationUrl: "https://www.moe.gov.et/",
    sourceUrl: "https://www.moe.gov.et/",
    aggregatorSource: "official",
    authenticityScore: 90,
    isActive: true,
    isEthiopian: true,
    isVerified: true,
    tags: ["Ethiopia", "local"],
    deadline: Timestamp.fromDate(new Date("2026-07-30")),
  },
  {
    id: "mastercard-foundation-2026",
    title: "Mastercard Foundation Scholars Program",
    organization: "Mastercard Foundation",
    country: "Canada",
    countryCode: "CA",
    type: "scholarship",
    fundingType: "full",
    degreeLevel: ["bachelors", "masters"],
    description:
      "Scholarship for academically talented young Africans to study at partner universities worldwide.",
    requirements: ["African citizenship", "Academic talent", "Financial need"],
    benefits: ["Full tuition", "Accommodation", "Leadership training"],
    applicationGuidance:
      "Apply through the partner university's Mastercard Foundation application portal.",
    applicationUrl: "https://mastercardfdn.org/all/scholars/",
    sourceUrl: "https://mastercardfdn.org/",
    aggregatorSource: "telegram:opportunitiescircleofficial",
    authenticityScore: 95,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["Africa", "masters"],
    deadline: Timestamp.fromDate(new Date("2026-09-01")),
  },
];

export async function seedOpportunitiesCollection(): Promise<number> {
  const db = admin.firestore();
  const batch = db.batch();
  const now = Timestamp.now();

  for (const item of SEED_OPPORTUNITIES) {
    const { id, ...data } = item;
    batch.set(
      db.collection("opportunities").doc(id),
      {
        ...data,
        createdAt: now,
        updatedAt: now,
        viewCount: 0,
      },
      { merge: true },
    );
  }

  await batch.commit();
  return SEED_OPPORTUNITIES.length;
}
