import axios from "axios";
import * as cheerio from "cheerio";
import { OPPORTUNITY_TYPES } from "./types";

const COUNTRY_PATTERNS: Array<{ pattern: RegExp; country: string }> = [
  { pattern: /\b(united states|usa|u\.s\.a|america)\b/i, country: "USA" },
  { pattern: /\b(united kingdom|uk|britain|england|scotland|wales)\b/i, country: "UK" },
  { pattern: /\bgermany\b/i, country: "Germany" },
  { pattern: /\bcanada\b/i, country: "Canada" },
  { pattern: /\baustralia\b/i, country: "Australia" },
  { pattern: /\bnetherlands\b/i, country: "Netherlands" },
  { pattern: /\bsweden\b/i, country: "Sweden" },
  { pattern: /\bfrance\b/i, country: "France" },
  { pattern: /\bethiopia\b/i, country: "Ethiopia" },
  { pattern: /\bsouth africa\b/i, country: "South Africa" },
  { pattern: /\bjapan\b/i, country: "Japan" },
  { pattern: /\bchina\b/i, country: "China" },
];

export async function fetchPageContent(url: string): Promise<string | null> {
  try {
    const response = await axios.get<string>(url, {
      timeout: 15000,
      headers: {
        "User-Agent":
          "ScholarPathBot/1.0 (+https://opportunities-sites.web.app; scholarship aggregator)",
        Accept: "text/html,application/xhtml+xml",
      },
      maxRedirects: 5,
      validateStatus: (status) => status >= 200 && status < 400,
    });
    return response.data;
  } catch {
    return null;
  }
}

export function extractTextFromHtml(html: string): string {
  const $ = cheerio.load(html);
  $("script, style, nav, footer, header, iframe, noscript").remove();
  const main =
    $("main").text() ||
    $("article").text() ||
    $('[role="main"]').text() ||
    $(".content, .entry-content, .post-content").text() ||
    $("body").text();
  return main.replace(/\s+/g, " ").trim().slice(0, 12000);
}

export function extractTitleFromHtml(html: string, fallback: string): string {
  const $ = cheerio.load(html);
  const ogTitle = $('meta[property="og:title"]').attr("content");
  const pageTitle = $("h1").first().text() || $("title").text();
  return (ogTitle || pageTitle || fallback).replace(/\s+/g, " ").trim();
}

export function detectOpportunityType(text: string): string {
  const lower = text.toLowerCase();
  if (/\bfellowship\b/.test(lower)) return "Fellowship";
  if (/\binternship\b/.test(lower)) return "Internship";
  if (/\bsummer camp\b/.test(lower)) return "Summer Camp";
  if (/\bresearch (position|grant|fellow)\b/.test(lower)) return "Research Position";
  if (/\bconference grant\b/.test(lower)) return "Conference Grant";
  if (/\bscholarship\b/.test(lower)) return "Scholarship";
  return "Scholarship";
}

export function detectCountry(text: string, url: string): string {
  const combined = `${text} ${url}`;
  for (const { pattern, country } of COUNTRY_PATTERNS) {
    if (pattern.test(combined)) {
      return country;
    }
  }

  try {
    const hostname = new URL(url).hostname;
    if (/\.edu$/i.test(hostname)) return "USA";
    if (/\.ac\.uk$/i.test(hostname)) return "UK";
    if (/\.edu\.au$/i.test(hostname)) return "Australia";
    if (/\.de$/i.test(hostname)) return "Germany";
    if (/\.ca$/i.test(hostname)) return "Canada";
  } catch {
    // ignore
  }

  return "Unknown";
}

export function detectOrganization(text: string, url: string): string {
  try {
    const hostname = new URL(url).hostname.replace(/^www\./, "");
    const parts = hostname.split(".");
    if (parts.length >= 2) {
      const name = parts[parts.length - 2];
      return name.charAt(0).toUpperCase() + name.slice(1);
    }
  } catch {
    // ignore
  }

  const orgMatch = text.match(
    /(?:at|by|from)\s+([A-Z][A-Za-z\s&]+(?:University|College|Institute|Foundation|Council|Commission))/,
  );
  if (orgMatch) {
    return orgMatch[1].trim();
  }

  return "Unknown";
}

export function extractRequirements(text: string): string[] {
  const requirements: string[] = [];
  const patterns = [
    /(?:eligibility|requirements?|qualifications?|must (?:be|have))[:.]?\s*([^.]{10,200})/gi,
    /(?:applicants? (?:must|should))[:.]?\s*([^.]{10,200})/gi,
  ];

  for (const pattern of patterns) {
    let match: RegExpExecArray | null;
    while ((match = pattern.exec(text)) !== null) {
      const item = match[1].trim();
      if (item.length > 10 && item.length < 250) {
        requirements.push(item);
      }
    }
  }

  return [...new Set(requirements)].slice(0, 8);
}

export function extractBenefits(text: string): string[] {
  const benefits: string[] = [];
  const patterns = [
    /(?:benefits?|coverage|includes?|funding)[:.]?\s*([^.]{10,200})/gi,
    /(?:tuition|stipend|allowance|travel)[^.]{0,100}/gi,
  ];

  for (const pattern of patterns) {
    let match: RegExpExecArray | null;
    while ((match = pattern.exec(text)) !== null) {
      const item = match[0].trim();
      if (item.length > 10 && item.length < 250) {
        benefits.push(item);
      }
    }
  }

  return [...new Set(benefits)].slice(0, 8);
}

export function extractDeadline(text: string): Date | null {
  const patterns = [
    /deadline[:.]?\s*(\d{1,2}[\/\-]\d{1,2}[\/\-]\d{2,4})/i,
    /deadline[:.]?\s*(\d{1,2}\s+(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{4})/i,
    /(?:closes?|due|apply by)[:.]?\s*(\d{1,2}\s+(?:jan|feb|mar|apr|may|jun|jul|aug|sep|oct|nov|dec)[a-z]*\s+\d{4})/i,
    /(\d{1,2}\s+(?:january|february|march|april|may|june|july|august|september|october|november|december)\s+\d{4})/i,
  ];

  for (const pattern of patterns) {
    const match = text.match(pattern);
    if (match) {
      const parsed = new Date(match[1]);
      if (!Number.isNaN(parsed.getTime())) {
        return parsed;
      }
    }
  }

  return null;
}

export function findApplicationUrl(html: string, baseUrl: string): string {
  const $ = cheerio.load(html);
  const applyHrefPatterns = ["apply", "application", "admission"];

  let found = "";
  $("a[href]").each((_, el) => {
    if (found) return;
    const href = $(el).attr("href");
    const text = $(el).text().toLowerCase();
    if (!href) return;

    const hrefLower = href.toLowerCase();
    const matches =
      applyHrefPatterns.some((p) => hrefLower.includes(p)) ||
      text.includes("apply") ||
      text.includes("application");

    if (matches) {
      try {
        found = new URL(href, baseUrl).toString();
      } catch {
        // ignore invalid URLs
      }
    }
  });

  return found || baseUrl;
}

export function computeAuthenticityScore(
  hasOfficialUrl: boolean,
  officialContentFetched: boolean,
  isVerified: boolean,
  geminiUsed: boolean,
): number {
  let score = 0.2;
  if (hasOfficialUrl) score += 0.25;
  if (officialContentFetched) score += 0.3;
  if (isVerified) score += 0.15;
  if (geminiUsed) score += 0.1;
  return Math.min(1, Math.round(score * 100) / 100);
}

export async function enrichWithGemini(
  title: string,
  rawDescription: string,
  officialText: string,
  apiKey: string,
): Promise<Partial<{
  organization: string;
  country: string;
  type: string;
  description: string;
  requirements: string[];
  benefits: string[];
  deadline: string | null;
  applicationGuidance: string;
}> | null> {
  const prompt = `You are a scholarship data extraction assistant. Extract structured data from the opportunity below.
Return ONLY valid JSON with these keys: organization, country, type (one of: ${OPPORTUNITY_TYPES.join(", ")}), description (2-4 sentences from OFFICIAL content only), requirements (array of strings), benefits (array of strings), deadline (ISO date string or null), applicationGuidance (short paragraph).

Title: ${title}
Aggregator text: ${rawDescription.slice(0, 2000)}
Official page text: ${officialText.slice(0, 6000)}`;

  try {
    const response = await axios.post(
      `https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=${apiKey}`,
      {
        contents: [{ parts: [{ text: prompt }] }],
        generationConfig: {
          temperature: 0.1,
          responseMimeType: "application/json",
        },
      },
      { timeout: 30000 },
    );

    const text =
      response.data?.candidates?.[0]?.content?.parts?.[0]?.text as string | undefined;
    if (!text) return null;

    return JSON.parse(text) as Partial<{
      organization: string;
      country: string;
      type: string;
      description: string;
      requirements: string[];
      benefits: string[];
      deadline: string | null;
      applicationGuidance: string;
    }>;
  } catch {
    return null;
  }
}

export function heuristicEnrichment(
  title: string,
  rawDescription: string,
  officialText: string,
  officialUrl: string | null,
): {
  organization: string;
  country: string;
  type: string;
  description: string;
  officialDescription: string;
  applicationUrl: string;
  applicationGuidance: string;
  requirements: string[];
  benefits: string[];
  deadline: Date | null;
  isVerified: boolean;
} {
  const primaryText = officialText || rawDescription;
  const organization = detectOrganization(primaryText, officialUrl ?? title);
  const country = detectCountry(primaryText, officialUrl ?? "");
  const type = detectOpportunityType(`${title} ${primaryText}`);
  const requirements = extractRequirements(primaryText);
  const benefits = extractBenefits(primaryText);
  const deadline = extractDeadline(primaryText) ?? extractDeadline(rawDescription);
  const description = officialText
    ? officialText.slice(0, 1500)
    : rawDescription.slice(0, 1500);

  return {
    organization,
    country,
    type,
    description,
    officialDescription: officialText.slice(0, 3000),
    applicationUrl: officialUrl ?? "",
    applicationGuidance: deadline
      ? `Apply before ${deadline.toISOString().split("T")[0]}. Visit the official application page for full instructions.`
      : "Visit the official application page for eligibility and submission instructions.",
    requirements,
    benefits,
    deadline,
    isVerified: Boolean(officialText && officialUrl),
  };
}
