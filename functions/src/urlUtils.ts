const OFFICIAL_TLD_PATTERNS = [
  /\.edu(\.[a-z]{2})?$/i,
  /\.ac\.uk$/i,
  /\.gov(\.[a-z]{2})?$/i,
  /\.gov\.uk$/i,
  /\.edu\.au$/i,
  /\.ac\.[a-z]{2}$/i,
];

const OFFICIAL_DOMAIN_KEYWORDS = [
  "university",
  "college",
  "institute",
  "foundation",
  "europa.eu",
  "daad.de",
  "fulbright",
  "chevening",
  "commonwealth",
  "erasmus",
  "campusfrance",
  "studyinaustralia",
];

const AGGREGATOR_PATTERNS = [
  /t\.me/i,
  /telegram\./i,
  /linkedin\.com/i,
  /lnkd\.in/i,
  /twitter\.com/i,
  /x\.com/i,
  /facebook\.com/i,
  /instagram\.com/i,
  /whatsapp\.com/i,
  /bit\.ly/i,
  /tinyurl\.com/i,
  /goo\.gl/i,
  /opportunitydesk/i,
  /scholars4dev/i,
  /afterschoolafrica/i,
];

export function isAggregatorUrl(url: string): boolean {
  try {
    const hostname = new URL(url).hostname.toLowerCase();
    return AGGREGATOR_PATTERNS.some((pattern) => pattern.test(hostname) || pattern.test(url));
  } catch {
    return true;
  }
}

export function isOfficialDomain(url: string): boolean {
  try {
    const hostname = new URL(url).hostname.toLowerCase();
    if (OFFICIAL_TLD_PATTERNS.some((pattern) => pattern.test(hostname))) {
      return true;
    }
    return OFFICIAL_DOMAIN_KEYWORDS.some((keyword) => hostname.includes(keyword));
  } catch {
    return false;
  }
}

export function scoreUrl(url: string): number {
  if (isAggregatorUrl(url)) {
    return 0;
  }

  let score = 10;

  try {
    const parsed = new URL(url);
    const hostname = parsed.hostname.toLowerCase();

    if (/\.edu(\.[a-z]{2})?$/i.test(hostname)) score += 100;
    if (/\.ac\.uk$/i.test(hostname)) score += 95;
    if (/\.gov(\.[a-z]{2})?$/i.test(hostname)) score += 90;
    if (/\.edu\.au$/i.test(hostname)) score += 85;
    if (/\.ac\.[a-z]{2}$/i.test(hostname)) score += 80;

    for (const keyword of OFFICIAL_DOMAIN_KEYWORDS) {
      if (hostname.includes(keyword)) {
        score += 40;
        break;
      }
    }

    if (parsed.pathname.includes("apply") || parsed.pathname.includes("admission")) {
      score += 15;
    }
    if (parsed.pathname.includes("scholarship") || parsed.pathname.includes("fellowship")) {
      score += 10;
    }
  } catch {
    return 0;
  }

  return score;
}

export function selectOfficialUrl(links: string[]): string | null {
  const validLinks = links.filter((link) => {
    try {
      new URL(link);
      return true;
    } catch {
      return false;
    }
  });

  if (validLinks.length === 0) {
    return null;
  }

  const ranked = [...validLinks].sort((a, b) => scoreUrl(b) - scoreUrl(a));
  const best = ranked[0];
  return scoreUrl(best) > 0 ? best : null;
}

export function extractLinksFromText(text: string): string[] {
  const urlPattern = /https?:\/\/[^\s<>"')\]]+/gi;
  const matches = text.match(urlPattern) ?? [];
  return [...new Set(matches.map((url) => url.replace(/[.,;:!?)]+$/, "")))];
}

export function normalizeUrl(url: string): string {
  try {
    const parsed = new URL(url);
    parsed.hash = "";
    return parsed.toString();
  } catch {
    return url;
  }
}
