import { Injectable, Logger } from '@nestjs/common';

@Injectable()
export class GeezPhoneticMatcherService {
  private readonly logger = new Logger(GeezPhoneticMatcherService.name);

  /**
   * Homophone Character Equivalence Map for Ethiopian Ge'ez Script.
   * Maps phonetically identical letters to a canonical representation.
   */
  private readonly homophoneCanonicalMap: Record<string, string> = {
    // Ha family (ሀ, ሐ, ኀ)
    'ሐ': 'ሀ', 'ኀ': 'ሀ',
    'ሑ': 'ሁ', 'ኁ': 'ሁ',
    'ሒ': 'ሂ', 'ኺ': 'ሂ',
    'ሓ': 'ሃ', 'ኃ': 'ሃ',
    'ሔ': 'ሄ', 'ኄ': 'ሄ',
    'ሕ': 'ህ', 'ኅ': 'ህ',
    'ሖ': 'ሆ', 'ኆ': 'ሆ',

    // Se family (ሰ, ሠ)
    'ሠ': 'ሰ',
    'ሡ': 'ሱ',
    'ሢ': 'ሲ',
    'ሣ': 'ሳ',
    'ሤ': 'ሴ',
    'ሥ': 'ስ',
    'ሦ': 'ሶ',

    // A family (አ, ዐ)
    'ዐ': 'አ',
    'ዑ': 'ኡ',
    'ዒ': 'ኢ',
    'ዓ': 'ኣ',
    'ዔ': 'ኤ',
    'ዕ': 'እ',
    'ዖ': 'ኦ',

    // Tsa family (ጸ, ፀ)
    'ፀ': 'ጸ',
    'ፁ': 'ጹ',
    'ፂ': 'ጺ',
    'ፃ': 'ጻ',
    'ፄ': 'ጼ',
    'ፅ': 'ጽ',
    'ፆ': 'ጾ',
  };

  /**
   * Normalizes an Amharic string by stripping extraneous symbols,
   * collapsing whitespace, and mapping homophones to canonical glyphs.
   */
  normalizeAmharic(text: string): string {
    if (!text) return '';

    // Remove punctuation, dashes, quotes, and punctuation
    let cleaned = text
      .trim()
      .replace(/[፡።፣፤፥፦፧፨\.\,\-\_\/\(\)\[\]\'\"]/g, ' ')
      .replace(/\s+/g, ' ');

    let normalized = '';
    for (const char of cleaned) {
      normalized += this.homophoneCanonicalMap[char] || char;
    }

    return normalized.trim();
  }

  /**
   * Computes the Levenshtein distance between two strings
   */
  levenshteinDistance(a: string, b: string): number {
    const matrix: number[][] = [];

    for (let i = 0; i <= b.length; i++) {
      matrix[i] = [i];
    }

    for (let j = 0; j <= a.length; j++) {
      matrix[0][j] = j;
    }

    for (let i = 1; i <= b.length; i++) {
      for (let j = 1; j <= a.length; j++) {
        if (b.charAt(i - 1) === a.charAt(j - 1)) {
          matrix[i][j] = matrix[i - 1][j - 1];
        } else {
          matrix[i][j] = Math.min(
            matrix[i - 1][j - 1] + 1, // substitution
            matrix[i][j - 1] + 1,     // insertion
            matrix[i - 1][j] + 1,     // deletion
          );
        }
      }
    }

    return matrix[b.length][a.length];
  }

  /**
   * Calculates phonetic similarity score (0.0 to 1.0) between two Amharic names.
   * Compares both token-by-token and full normalized string.
   */
  calculateSimilarity(nameA: string, nameB: string): number {
    const normA = this.normalizeAmharic(nameA);
    const normB = this.normalizeAmharic(nameB);

    if (!normA || !normB) return 0.0;
    if (normA === normB) return 1.0;

    const maxLength = Math.max(normA.length, normB.length);
    if (maxLength === 0) return 1.0;

    const directDistance = this.levenshteinDistance(normA, normB);
    const directScore = Math.max(0, 1 - directDistance / maxLength);

    // Token-based matching (e.g. order of First Name, Father's Name, Grandfather's Name)
    const tokensA = normA.split(' ').filter(Boolean);
    const tokensB = normB.split(' ').filter(Boolean);

    let tokenMatchScore = 0;
    const tokenWeights = [0.45, 0.35, 0.20]; // First name, Patronymic, Grandfather name

    const iterations = Math.min(tokensA.length, tokensB.length, 3);
    for (let i = 0; i < iterations; i++) {
      const tA = tokensA[i];
      const tB = tokensB[i];
      const dist = this.levenshteinDistance(tA, tB);
      const maxLen = Math.max(tA.length, tB.length);
      const similarity = maxLen > 0 ? Math.max(0, 1 - dist / maxLen) : 1;
      tokenMatchScore += similarity * (tokenWeights[i] || 0.1);
    }

    // Blend direct string distance and positional token score
    const finalScore = Number((directScore * 0.4 + tokenMatchScore * 0.6).toFixed(4));
    this.logger.debug(
      `Phonetic comparison: "${nameA}" vs "${nameB}" -> Canonical: "${normA}" vs "${normB}" Score: ${finalScore}`,
    );

    return Math.min(1.0, Math.max(0.0, finalScore));
  }
}
