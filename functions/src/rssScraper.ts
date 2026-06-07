import axios from "axios";
import * as logger from "firebase-functions/logger";
import { parseStringPromise } from "xml2js";
import { processIngestPayload } from "./opportunityService";
import { RSS_FEEDS } from "./types";
import { extractLinksFromText } from "./urlUtils";

interface RssItem {
  title: string;
  link: string;
  description: string;
}

function stripHtml(html: string): string {
  return html.replace(/<[^>]+>/g, " ").replace(/\s+/g, " ").trim();
}

async function parseRssFeed(feedUrl: string): Promise<RssItem[]> {
  const response = await axios.get<string>(feedUrl, {
    timeout: 20000,
    headers: {
      "User-Agent": "ScholarPathBot/1.0 RSS Reader",
      Accept: "application/rss+xml, application/xml, text/xml",
    },
  });

  const parsed = await parseStringPromise(response.data, {
    explicitArray: false,
    trim: true,
  });

  const channel = parsed.rss?.channel ?? parsed.feed;
  if (!channel) {
    return [];
  }

  const rawItems = channel.item ?? channel.entry ?? [];
  const items = Array.isArray(rawItems) ? rawItems : [rawItems];

  return items
    .map((item: Record<string, unknown>) => {
      const title = (item.title as string | { _: string }) ?? "";
      const resolvedTitle = typeof title === "object" ? title._ : title;

      let link = (item.link as string | { $: { href: string } }) ?? "";
      if (typeof link === "object" && link.$?.href) {
        link = link.$?.href;
      }

      const description =
        (item.description as string) ??
        (item.summary as string) ??
        (item["content:encoded"] as string) ??
        "";

      return {
        title: resolvedTitle?.trim() ?? "",
        link: (link as string)?.trim() ?? "",
        description: stripHtml(description),
      };
    })
    .filter((item: RssItem) => item.title && item.link);
}

export async function scrapeAllRssFeeds(): Promise<{ processed: number; errors: string[] }> {
  let processed = 0;
  const errors: string[] = [];

  for (const feed of RSS_FEEDS) {
    try {
      logger.info(`Scraping RSS feed: ${feed.name}`);
      const items = await parseRssFeed(feed.url);

      for (const item of items.slice(0, 25)) {
        try {
          const externalLinks = [
            item.link,
            ...extractLinksFromText(item.description),
          ];

          await processIngestPayload({
            title: item.title,
            rawDescription: item.description,
            sourceUrl: item.link,
            aggregatorSource: feed.aggregatorSource,
            externalLinks: [...new Set(externalLinks)],
          });

          processed += 1;
        } catch (itemError) {
          const message = itemError instanceof Error ? itemError.message : String(itemError);
          errors.push(`${feed.name}/${item.title}: ${message}`);
        }
      }
    } catch (feedError) {
      const message = feedError instanceof Error ? feedError.message : String(feedError);
      errors.push(`${feed.name}: ${message}`);
      logger.error(`RSS feed scrape failed: ${feed.name}`, feedError);
    }
  }

  logger.info("RSS scrape complete", { processed, errorCount: errors.length });
  return { processed, errors };
}
