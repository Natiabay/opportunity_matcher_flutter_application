const admin = require("../functions/node_modules/firebase-admin");

admin.initializeApp({ projectId: "opportunities-sites" });
const db = admin.firestore();

const opportunities = [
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
      "The Fulbright Foreign Student Program enables graduate students from Ethiopia and worldwide to study and conduct research in the United States. Covers tuition, airfare, living stipend, and health insurance.",
    officialDescription:
      "Fulbright grants are awarded through a competitive, merit-based process. Applicants must demonstrate academic excellence and leadership potential.",
    requirements: [
      "Bachelor's degree or equivalent",
      "English proficiency (TOEFL/IELTS)",
      "Strong academic record",
      "Leadership and community service",
    ],
    benefits: [
      "Full tuition coverage",
      "Monthly living stipend",
      "Round-trip airfare",
      "Health insurance",
    ],
    applicationGuidance:
      "Create an account on the Fulbright portal, complete all sections, upload transcripts and recommendation letters, and submit before the national deadline.",
    applicationUrl: "https://foreign.fulbrightonline.org/",
    sourceUrl: "https://foreign.fulbrightonline.org/",
    aggregatorSource: "official",
    authenticityScore: 98,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["USA", "graduate", "fully-funded"],
    deadline: admin.firestore.Timestamp.fromDate(new Date("2026-10-15")),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    viewCount: 0,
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
      "Chevening Scholarships are the UK government's global scholarship programme for future leaders. Funded one-year master's degree at any UK university.",
    officialDescription:
      "Chevening provides fully-funded scholarships to study for a one-year master's at any UK university.",
    requirements: [
      "Undergraduate degree",
      "2 years work experience",
      "English language requirement",
      "Return to home country for 2 years after",
    ],
    benefits: ["University tuition", "Monthly stipend", "Travel costs", "Visa fees"],
    applicationGuidance:
      "Register on the Chevening website, choose three UK university courses, submit essays and references through the online portal.",
    applicationUrl: "https://www.chevening.org/apply/",
    sourceUrl: "https://www.chevening.org/",
    aggregatorSource: "official",
    authenticityScore: 99,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["UK", "masters", "leadership"],
    deadline: admin.firestore.Timestamp.fromDate(new Date("2026-11-05")),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    viewCount: 0,
  },
  {
    id: "daad-epos-2026",
    title: "DAAD EPOS Development-Related Postgraduate Courses",
    organization: "DAAD Germany",
    country: "Germany",
    countryCode: "DE",
    type: "scholarship",
    fundingType: "full",
    degreeLevel: ["masters"],
    description:
      "DAAD scholarships for development-related postgraduate courses at German universities, targeting professionals from developing countries including Ethiopia.",
    requirements: [
      "Bachelor's degree (4 years)",
      "2 years professional experience",
      "Development-related motivation",
    ],
    benefits: ["Monthly allowance", "Travel allowance", "Insurance", "Study fees"],
    applicationGuidance:
      "Apply directly to your chosen German university AND submit DAAD scholarship forms before the course deadline.",
    applicationUrl: "https://www.daad.de/en/study-and-research-in-germany/scholarships/",
    sourceUrl: "https://www.daad.de/",
    aggregatorSource: "official",
    authenticityScore: 97,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["Germany", "development", "masters"],
    deadline: admin.firestore.Timestamp.fromDate(new Date("2026-08-31")),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    viewCount: 0,
  },
  {
    id: "ethio-mofed-masters",
    title: "Ministry of Education — Local Graduate Scholarship",
    organization: "Ministry of Education, Ethiopia",
    country: "Ethiopia",
    countryCode: "ET",
    type: "scholarship",
    fundingType: "partial",
    degreeLevel: ["masters"],
    description:
      "Ethiopian government scholarship for local master's programs at public universities for high-achieving students.",
    requirements: [
      "Ethiopian citizenship",
      "Bachelor's degree with GPA ≥ 3.0",
      "Age under 35",
    ],
    benefits: ["Tuition waiver", "Monthly stipend"],
    applicationGuidance:
      "Apply through your university registrar office with certified documents during the annual intake window.",
    applicationUrl: "https://www.moe.gov.et/",
    sourceUrl: "https://www.moe.gov.et/",
    aggregatorSource: "official",
    authenticityScore: 90,
    isActive: true,
    isEthiopian: true,
    isVerified: true,
    tags: ["Ethiopia", "local", "masters"],
    deadline: admin.firestore.Timestamp.fromDate(new Date("2026-07-30")),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    viewCount: 0,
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
      "Comprehensive scholarship for academically talented young Africans including Ethiopians to study at partner universities.",
    requirements: [
      "African citizenship",
      "Academic talent",
      "Commitment to giving back",
      "Financial need",
    ],
    benefits: ["Full tuition", "Accommodation", "Books", "Leadership training"],
    applicationGuidance:
      "Apply through the partner university's Mastercard Foundation portal — each partner has its own deadline and form.",
    applicationUrl: "https://mastercardfdn.org/all/scholars/",
    sourceUrl: "https://mastercardfdn.org/",
    aggregatorSource: "telegram:opportunitiescircleofficial",
    authenticityScore: 95,
    isActive: true,
    isEthiopian: false,
    isVerified: true,
    tags: ["Africa", "undergraduate", "masters"],
    deadline: admin.firestore.Timestamp.fromDate(new Date("2026-09-01")),
    createdAt: admin.firestore.FieldValue.serverTimestamp(),
    updatedAt: admin.firestore.FieldValue.serverTimestamp(),
    viewCount: 0,
  },
];

async function seed() {
  const batch = db.batch();
  for (const opp of opportunities) {
    const { id, ...data } = opp;
    batch.set(db.collection("opportunities").doc(id), data, { merge: true });
  }
  await batch.commit();
  console.log(`Seeded ${opportunities.length} opportunities.`);
  process.exit(0);
}

seed().catch((e) => {
  console.error(e);
  process.exit(1);
});
