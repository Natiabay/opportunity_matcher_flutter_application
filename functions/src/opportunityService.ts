import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import {
  computeAuthenticityScore,
  enrichWithGemini,
  extractTextFromHtml,
  extractTitleFromHtml,
  fetchPageContent,
  findApplicationUrl,
  heuristicEnrichment,
} from "./enrichment";
import { EnrichedOpportunity, IngestPayload } from "./types";
import { extractLinksFromText, normalizeUrl, selectOfficialUrl } from "./urlUtils";

if (!admin.apps.length) {
  admin.initializeApp();
}

const db = admin.firestore();

function docIdFromSource(sourceUrl: string, title: string): string {
  const base = `${sourceUrl}|${title}`.toLowerCase().replace(/[^a-z0-9]+/g, "-");
  return base.slice(0, 120) || `opp-${Date.now()}`;
}

export async function processIngestPayload(payload: IngestPayload): Promise<{
  id: string;
  created: boolean;
  data: EnrichedOpportunity & { title: string; sourceUrl: string; aggregatorSource: string };
}> {
  const allLinks = [
    ...payload.externalLinks,
    ...extractLinksFromText(payload.rawDescription),
    ...extractLinksFromText(payload.sourceUrl),
  ].map(normalizeUrl);

  const officialUrl = selectOfficialUrl(allLinks);
  let officialHtml: string | null = null;
  let officialText = "";

  if (officialUrl) {
    officialHtml = await fetchPageContent(officialUrl);
    if (officialHtml) {
      officialText = extractTextFromHtml(officialHtml);
    }
  }

  const geminiKey = process.env.GEMINI_API_KEY;
  let geminiUsed = false;
  let enriched = heuristicEnrichment(
    payload.title,
    payload.rawDescription,
    officialText,
    officialUrl,
  );

  if (geminiKey && (officialText || payload.rawDescription)) {
    const geminiResult = await enrichWithGemini(
      payload.title,
      payload.rawDescription,
      officialText,
      geminiKey,
    );

    if (geminiResult) {
      geminiUsed = true;
      enriched = {
        ...enriched,
        organization: geminiResult.organization ?? enriched.organization,
        country: geminiResult.country ?? enriched.country,
        type: geminiResult.type ?? enriched.type,
        description: geminiResult.description ?? enriched.description,
        requirements: geminiResult.requirements ?? enriched.requirements,
        benefits: geminiResult.benefits ?? enriched.benefits,
        applicationGuidance: geminiResult.applicationGuidance ?? enriched.applicationGuidance,
        deadline: geminiResult.deadline ? new Date(geminiResult.deadline) : enriched.deadline,
        isVerified: Boolean(officialText && officialUrl),
      };
    }
  }

  if (officialHtml && officialUrl) {
    const resolvedTitle = extractTitleFromHtml(officialHtml, payload.title);
    enriched.applicationUrl = findApplicationUrl(officialHtml, officialUrl);
    if (resolvedTitle.length > 5) {
      payload.title = resolvedTitle;
    }
  }

  const authenticityScore = computeAuthenticityScore(
    Boolean(officialUrl),
    Boolean(officialText),
    enriched.isVerified,
    geminiUsed,
  );

  const now = admin.firestore.Timestamp.now();
  const deadlineTimestamp = enriched.deadline
    ? admin.firestore.Timestamp.fromDate(enriched.deadline)
    : null;

  const isActive = enriched.deadline ? enriched.deadline.getTime() > Date.now() : true;

  const docId = docIdFromSource(payload.sourceUrl, payload.title);
  const docRef = db.collection("opportunities").doc(docId);
  const existing = await docRef.get();

  const opportunityData = {
    title: payload.title.trim(),
    organization: enriched.organization,
    country: enriched.country,
    type: enriched.type,
    description: enriched.description,
    officialDescription: enriched.officialDescription,
    applicationUrl: enriched.applicationUrl,
    applicationGuidance: enriched.applicationGuidance,
    sourceUrl: payload.sourceUrl,
    aggregatorSource: payload.aggregatorSource,
    authenticityScore,
    requirements: enriched.requirements,
    benefits: enriched.benefits,
    deadline: deadlineTimestamp,
    isActive,
    isVerified: enriched.isVerified,
    updatedAt: now,
    ...(existing.exists ? {} : { createdAt: now }),
  };

  await docRef.set(opportunityData, { merge: true });

  logger.info("Opportunity ingested", {
    id: docId,
    title: payload.title,
    officialUrl,
    authenticityScore,
    created: !existing.exists,
  });

  return {
    id: docId,
    created: !existing.exists,
    data: {
      title: payload.title,
      sourceUrl: payload.sourceUrl,
      aggregatorSource: payload.aggregatorSource,
      organization: enriched.organization,
      country: enriched.country,
      type: enriched.type,
      description: enriched.description,
      officialDescription: enriched.officialDescription,
      applicationUrl: enriched.applicationUrl,
      applicationGuidance: enriched.applicationGuidance,
      authenticityScore,
      requirements: enriched.requirements,
      benefits: enriched.benefits,
      deadline: enriched.deadline,
      isActive,
      isVerified: enriched.isVerified,
    },
  };
}

export async function verifyOpportunityById(opportunityId: string): Promise<EnrichedOpportunity> {
  const docRef = db.collection("opportunities").doc(opportunityId);
  const snap = await docRef.get();

  if (!snap.exists) {
    throw new Error("Opportunity not found");
  }

  const data = snap.data()!;
  const links = extractLinksFromText(
    `${data.officialDescription ?? ""} ${data.description ?? ""} ${data.applicationUrl ?? ""}`,
  );

  if (data.applicationUrl) {
    links.unshift(data.applicationUrl);
  }

  const officialUrl = selectOfficialUrl(links);
  let officialText = "";

  if (officialUrl) {
    const html = await fetchPageContent(officialUrl);
    if (html) {
      officialText = extractTextFromHtml(html);
    }
  }

  const geminiKey = process.env.GEMINI_API_KEY;
  let enriched = heuristicEnrichment(
    data.title as string,
    (data.description as string) ?? "",
    officialText,
    officialUrl,
  );

  let geminiUsed = false;
  if (geminiKey && officialText) {
    const geminiResult = await enrichWithGemini(
      data.title as string,
      (data.description as string) ?? "",
      officialText,
      geminiKey,
    );
    if (geminiResult) {
      geminiUsed = true;
      enriched = {
        ...enriched,
        organization: geminiResult.organization ?? enriched.organization,
        country: geminiResult.country ?? enriched.country,
        type: geminiResult.type ?? enriched.type,
        description: geminiResult.description ?? enriched.description,
        requirements: geminiResult.requirements ?? enriched.requirements,
        benefits: geminiResult.benefits ?? enriched.benefits,
        applicationGuidance: geminiResult.applicationGuidance ?? enriched.applicationGuidance,
        deadline: geminiResult.deadline ? new Date(geminiResult.deadline) : enriched.deadline,
        isVerified: Boolean(officialText && officialUrl),
      };
    }
  }

  const authenticityScore = computeAuthenticityScore(
    Boolean(officialUrl),
    Boolean(officialText),
    enriched.isVerified,
    geminiUsed,
  );

  const now = admin.firestore.Timestamp.now();
  const deadlineTimestamp = enriched.deadline
    ? admin.firestore.Timestamp.fromDate(enriched.deadline)
    : null;
  const isActive = enriched.deadline ? enriched.deadline.getTime() > Date.now() : true;

  const update = {
    organization: enriched.organization,
    country: enriched.country,
    type: enriched.type,
    description: enriched.description,
    officialDescription: enriched.officialDescription,
    applicationUrl: enriched.applicationUrl || officialUrl || data.applicationUrl,
    applicationGuidance: enriched.applicationGuidance,
    authenticityScore,
    requirements: enriched.requirements,
    benefits: enriched.benefits,
    deadline: deadlineTimestamp,
    isActive,
    isVerified: enriched.isVerified,
    updatedAt: now,
  };

  await docRef.update(update);

  return {
    organization: enriched.organization,
    country: enriched.country,
    type: enriched.type,
    description: enriched.description,
    officialDescription: enriched.officialDescription,
    applicationUrl: (update.applicationUrl as string) ?? "",
    applicationGuidance: enriched.applicationGuidance,
    authenticityScore,
    requirements: enriched.requirements,
    benefits: enriched.benefits,
    deadline: enriched.deadline,
    isActive,
    isVerified: enriched.isVerified,
  };
}

export { db };
