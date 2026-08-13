const crypto = require('crypto');

/**
 * Generates a cryptographically-random temporary password.
 *
 * Guarantees at least one uppercase letter, one lowercase letter, one
 * digit, and one symbol so it always clears typical "strong password"
 * policies, then fills the remaining length from the full character
 * pool and shuffles — avoiding the predictable "fixed-position" pattern
 * you get from just concatenating one-of-each-category.
 *
 * Uses crypto.randomInt (CSPRNG) rather than Math.random(), which is
 * not safe for generating credentials.
 */
const UPPER = 'ABCDEFGHJKLMNPQRSTUVWXYZ'; // no I/O — avoids visual ambiguity
const LOWER = 'abcdefghijkmnpqrstuvwxyz'; // no l/o
const DIGITS = '23456789'; // no 0/1
const SYMBOLS = '!@#$%^&*-_+=';
const ALL = UPPER + LOWER + DIGITS + SYMBOLS;

const randomChar = (pool) => pool[crypto.randomInt(0, pool.length)];

const generateTempPassword = (length = 12) => {
  const chars = [
    randomChar(UPPER),
    randomChar(LOWER),
    randomChar(DIGITS),
    randomChar(SYMBOLS),
  ];

  for (let i = chars.length; i < length; i += 1) {
    chars.push(randomChar(ALL));
  }

  // Fisher-Yates shuffle using the CSPRNG
  for (let i = chars.length - 1; i > 0; i -= 1) {
    const j = crypto.randomInt(0, i + 1);
    [chars[i], chars[j]] = [chars[j], chars[i]];
  }

  return chars.join('');
};

module.exports = { generateTempPassword };
