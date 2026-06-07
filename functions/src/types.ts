export interface IngestPayload {
  title: string;
  rawDescription: string;
  sourceUrl: string;
  aggregatorSource: string;
  externalLinks: string[];
}

export interface OpportunityDocument {
  title: string;
  organization: string;
  country: string;
  type: string;
  description: string;
  officialDescription: string;
  applicationUrl: string;
  applicationGuidance: string;
  sourceUrl: string;
  aggregatorSource: string;
  authenticityScore: number;
  requirements: string[];
  benefits: string[];
  deadline: FirebaseFirestore.Timestamp | null;
  isActive: boolean;
  isVerified: boolean;
  createdAt: FirebaseFirestore.Timestamp;
  updatedAt: FirebaseFirestore.Timestamp;
}

export interface EnrichedOpportunity {
  organization: string;
  country: string;
  type: string;
  description: string;
  officialDescription: string;
  applicationUrl: string;
  applicationGuidance: string;
  authenticityScore: number;
  requirements: string[];
  benefits: string[];
  deadline: Date | null;
  isActive: boolean;
  isVerified: boolean;
}

export interface RssFeedConfig {
  name: string;
  url: string;
  aggregatorSource: string;
}

export const OPPORTUNITY_TYPES = [
  "Scholarship",
  "Fellowship",
  "Internship",
  "Summer Camp",
  "Research Position",
  "Conference Grant",
] as const;

export const RSS_FEEDS: RssFeedConfig[] = [
  {
    name: "opportunitydesk",
    url: "https://www.opportunitydesk.org/feed/",
    aggregatorSource: "rss:opportunitydesk.org",
  },
  {
    name: "scholars4dev",
    url: "https://www.scholars4dev.com/feed/",
    aggregatorSource: "rss:scholars4dev.com",
  },
  {
    name: "afterschoolafrica",
    url: "https://afterschoolafrica.com/feed/",
    aggregatorSource: "rss:afterschoolafrica.com",
  },
];
