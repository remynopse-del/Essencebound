"use strict";

const test = require("node:test");
const assert = require("node:assert/strict");
const fs = require("node:fs");
const path = require("node:path");
const creation = require("../src/character/character_creation.js");

const root = path.resolve(__dirname, "..");
const races = JSON.parse(fs.readFileSync(path.join(root, "docs/data/races.json"), "utf8"));
const backgrounds = JSON.parse(fs.readFileSync(path.join(root, "docs/data/backgrounds.json"), "utf8"));
const catalogues = { races, backgrounds };

function draft(raceId = "human", backgroundId = "civilian") {
  return creation.createCharacterDraft(
    { characterId: "test-character", displayName: "Tester", raceId, backgroundId },
    catalogues,
    "2026-12-26T12:00:00.000Z"
  );
}

test("calculates baseline plus race and background allocations", () => {
  assert.deepEqual(draft("human", "civilian").attributes, {
    power: 12, speed: 12, spirit: 12, recovery: 12
  });
});

test("race and background choices both affect the result", () => {
  const leonid = draft("leonid", "military");
  assert.deepEqual(leonid.attributes, {
    power: 14, speed: 12, spirit: 10, recovery: 11
  });
});

test("creates six racial-gift save slots without inventing unknown gifts", () => {
  const result = draft("elf", "doctor");
  assert.equal(result.racial_gifts.length, 6);
  assert.ok(result.racial_gifts.every((gift, index) => gift.slot === index + 1));
  assert.ok(result.racial_gifts.every((gift) => gift.state === "unknown"));
  assert.ok(result.racial_gifts.every((gift) => gift.gift_id === null));
});

test("preserves known innate human advantages and latent slots", () => {
  const result = draft("human", "civilian");
  assert.equal(result.racial_gifts[0].state, "innate");
  assert.equal(result.racial_gifts[1].state, "innate");
  assert.equal(result.racial_gifts[2].state, "latent");
});

test("does not grant Essence at character creation", () => {
  const result = draft();
  assert.deepEqual(result.essences, []);
  assert.deepEqual(result.boss_reward_claims, []);
});

test("background proficiencies and mundane equipment are included", () => {
  const result = draft("human", "paramedic");
  assert.equal(result.background_skills.length, 3);
  assert.ok(result.equipment.includes("medical_kit"));
});

test("locked or unverified Nature cannot be selected", () => {
  assert.throws(() => draft("draconian", "civilian"), /not currently selectable/);
});

test("unknown Nature and background IDs are rejected", () => {
  assert.throws(() => draft("not-a-race", "civilian"), /Unknown Nature/);
  assert.throws(() => draft("human", "not-a-background"), /Unknown background/);
});

test("draft is unconfirmed until the review step is accepted", () => {
  const result = draft();
  assert.equal(result.creation_confirmed, false);
  const confirmed = creation.confirmCharacterDraft(result, "2026-12-26T12:05:00.000Z");
  assert.equal(confirmed.creation_confirmed, true);
  assert.equal(confirmed.updated_at, "2026-12-26T12:05:00.000Z");
  assert.equal(result.creation_confirmed, false);
});

test("confirmed draft cannot be confirmed twice", () => {
  const result = creation.confirmCharacterDraft(draft());
  assert.throws(() => creation.confirmCharacterDraft(result), /already confirmed/);
});
