import * as admin from "firebase-admin";
import * as logger from "firebase-functions/logger";
import { onDocumentUpdated } from "firebase-functions/v2/firestore";
import { onCall, HttpsError } from "firebase-functions/v2/https";
import { onRequest } from "firebase-functions/v2/https";
import { onSchedule } from "firebase-functions/v2/scheduler";
import { defineSecret } from "firebase-functions/params";
import { processIngestPayload, verifyOpportunityById } from "./opportunityService";
import { scrapeAllRssFeeds } from "./rssScraper";
import { seedOpportunitiesCollection } from "./seedData";
import { IngestPayload } from "./types";

const ingestApiKey = defineSecret("INGEST_API_KEY");
const geminiApiKey = defineSecret("GEMINI_API_KEY");

if (!admin.apps.length) {
  admin.initializeApp();
}

function validateIngestPayload(body: unknown): IngestPayload {
  if (!body || typeof body !== "object") {
    throw new HttpsError("invalid-argument", "Request body must be a JSON object");
  }

  const data = body as Record<string, unknown>;
  const title = data.title;
  const rawDescription = data.rawDescription;
  const sourceUrl = data.sourceUrl;
  const aggregatorSource = data.aggregatorSource;
  const externalLinks = data.externalLinks;

  if (typeof title !== "string" || !title.trim()) {
    throw new HttpsError("invalid-argument", "title is required");
  }
  if (typeof rawDescription !== "string") {
    throw new HttpsError("invalid-argument", "rawDescription must be a string");
  }
  if (typeof sourceUrl !== "string" || !sourceUrl.trim()) {
    throw new HttpsError("invalid-argument", "sourceUrl is required");
  }
  if (typeof aggregatorSource !== "string" || !aggregatorSource.trim()) {
    throw new HttpsError("invalid-argument", "aggregatorSource is required");
  }
  if (!Array.isArray(externalLinks)) {
    throw new HttpsError("invalid-argument", "externalLinks must be an array");
  }

  return {
    title: title.trim(),
    rawDescription,
    sourceUrl: sourceUrl.trim(),
    aggregatorSource: aggregatorSource.trim(),
    externalLinks: externalLinks.filter((link): link is string => typeof link === "string"),
  };
}

export const ingestOpportunity = onRequest(
  {
    cors: true,
    secrets: [ingestApiKey, geminiApiKey],
    timeoutSeconds: 120,
    memory: "512MiB",
    region: "europe-west1",
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ error: "Method not allowed. Use POST." });
      return;
    }

    const apiKey = req.header("x-api-key");
    const expectedKey = ingestApiKey.value() || process.env.INGEST_API_KEY;

    if (!expectedKey || apiKey !== expectedKey) {
      res.status(401).json({ error: "Unauthorized. Invalid or missing x-api-key header." });
      return;
    }

    process.env.GEMINI_API_KEY = geminiApiKey.value() || process.env.GEMINI_API_KEY;

    try {
      const payload = validateIngestPayload(req.body);
      const result = await processIngestPayload(payload);

      res.status(result.created ? 201 : 200).json({
        success: true,
        id: result.id,
        created: result.created,
        opportunity: result.data,
      });
    } catch (error) {
      logger.error("ingestOpportunity failed", error);
      const message = error instanceof Error ? error.message : "Ingestion failed";
      const status =
        error instanceof HttpsError && error.code === "invalid-argument" ? 400 : 500;
      res.status(status).json({ error: message });
    }
  },
);

export const scrapeRssFeeds = onSchedule(
  {
    schedule: "every 6 hours",
    secrets: [geminiApiKey],
    timeoutSeconds: 540,
    memory: "512MiB",
    region: "europe-west1",
  },
  async () => {
    process.env.GEMINI_API_KEY = geminiApiKey.value() || process.env.GEMINI_API_KEY;
    const result = await scrapeAllRssFeeds();
    logger.info("Scheduled RSS scrape finished", result);
  },
);

export const verifyOpportunity = onCall(
  {
    secrets: [geminiApiKey],
    region: "europe-west1",
  },
  async (request) => {
    if (!request.auth) {
      throw new HttpsError("unauthenticated", "Authentication required.");
    }

    const opportunityId = request.data?.opportunityId;
    if (typeof opportunityId !== "string" || !opportunityId.trim()) {
      throw new HttpsError("invalid-argument", "opportunityId is required.");
    }

    process.env.GEMINI_API_KEY = geminiApiKey.value() || process.env.GEMINI_API_KEY;

    try {
      const verified = await verifyOpportunityById(opportunityId.trim());
      return { success: true, opportunity: verified };
    } catch (error) {
      logger.error("verifyOpportunity failed", error);
      const message = error instanceof Error ? error.message : "Verification failed";
      throw new HttpsError("internal", message);
    }
  },
);

export const seedInitialOpportunities = onRequest(
  {
    cors: true,
    region: "europe-west1",
  },
  async (req, res) => {
    if (req.method !== "POST") {
      res.status(405).json({ error: "Use POST" });
      return;
    }
    try {
      const count = await seedOpportunitiesCollection();
      res.json({ success: true, count });
    } catch (error) {
      logger.error("seedInitialOpportunities failed", error);
      res.status(500).json({ error: "Seed failed" });
    }
  },
);

export const onUserProfileUpdate = onDocumentUpdated(
  {
    document: "users/{userId}",
    region: "europe-west1",
  },
  async (event) => {
    const userId = event.params.userId;
    const before = event.data?.before.data();
    const after = event.data?.after.data();

    if (!after) {
      return;
    }

    // Placeholder: future AI matching against /opportunities based on profile fields.
    logger.info("User profile updated — matching placeholder", {
      userId,
      changedFields: Object.keys(after).filter(
        (key) => JSON.stringify(before?.[key]) !== JSON.stringify(after[key]),
      ),
    });
  },
);
