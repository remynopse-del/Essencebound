(function (root, factory) {
  const api = factory();
  if (typeof module !== "undefined" && module.exports) module.exports = api;
  if (root) root.EssenceboundCharacterCreation = api;
})(typeof globalThis !== "undefined" ? globalThis : this, function () {
  "use strict";

  const ATTRIBUTES = ["power", "speed", "spirit", "recovery"];
  const VALID_SAVE_GIFT_STATES = new Set([
    "innate", "latent", "locked", "awakened", "evolved", "unknown"
  ]);

  function fail(message) {
    throw new Error(message);
  }

  function findById(items, id, label) {
    const found = items.find((item) => item.id === id);
    if (!found) fail("Unknown " + label + " id: " + id);
    return found;
  }

  function allocationForRace(race) {
    if (!race.selection_enabled || !race.starting_attribute_allocation) {
      fail("Nature is not currently selectable: " + race.id);
    }
    return race.starting_attribute_allocation;
  }

  function calculateAttributes(baseline, raceAllocation, backgroundAllocation) {
    const result = {};
    for (const attribute of ATTRIBUTES) {
      const base = baseline[attribute];
      const racial = raceAllocation[attribute];
      const background = backgroundAllocation[attribute];
      if (![base, racial, background].every(Number.isInteger)) {
        fail("Missing or invalid attribute value: " + attribute);
      }
      result[attribute] = base + racial + background;
    }
    return result;
  }

  function toSaveGiftState(catalogueState) {
    if (VALID_SAVE_GIFT_STATES.has(catalogueState)) return catalogueState;
    if (catalogueState === "unknown_unlock" ||
        catalogueState === "evolvable_example" ||
        catalogueState === "individual_example") return "unknown";
    return "unknown";
  }

  function createCharacterDraft(input, catalogues, createdAt) {
    if (!input || !input.characterId || !input.raceId || !input.backgroundId) {
      fail("characterId, raceId and backgroundId are required.");
    }
    const race = findById(catalogues.races.races, input.raceId, "Nature");
    const background = findById(catalogues.backgrounds.backgrounds, input.backgroundId, "background");
    const raceAllocation = allocationForRace(race);
    const backgroundModel = catalogues.backgrounds.attribute_model;
    const attributes = calculateAttributes(
      backgroundModel.baseline,
      raceAllocation,
      background.attributes
    );

    const gifts = race.gift_slots.map((gift) => ({
      slot: gift.slot,
      gift_id: gift.gift_id === undefined ? null : gift.gift_id,
      state: toSaveGiftState(gift.state),
      catalogue_state: gift.state,
      evidence: gift.evidence || "UNVERIFIED",
      source: gift.source || null,
      evolution_history: []
    }));

    if (gifts.length !== 6) fail("A Nature must provide exactly six racial-gift slots.");

    return {
      schema_version: 1,
      character_id: input.characterId,
      player_id: input.playerId || "",
      display_name: input.displayName || "",
      race_id: race.id,
      background_id: background.id,
      appearance: input.appearance || {},
      attributes: attributes,
      attribute_sources: {
        baseline: Object.assign({}, backgroundModel.baseline),
        race_allocation: Object.assign({}, raceAllocation),
        background_allocation: Object.assign({}, background.attributes),
        racial_modifiers: {},
        progression_modifiers: {}
      },
      racial_gifts: gifts,
      background_skills: background.proficiencies.map((skillId) => ({
        skill_id: skillId,
        proficiency: 1
      })),
      equipment: background.equipment.slice(),
      essences: [],
      boss_reward_claims: [],
      tutorial_progress: {},
      creation_confirmed: false,
      created_at: createdAt || null,
      updated_at: createdAt || null
    };
  }

  function confirmCharacterDraft(draft, confirmedAt) {
    if (!draft || draft.creation_confirmed) fail("Character draft is invalid or already confirmed.");
    const confirmed = JSON.parse(JSON.stringify(draft));
    confirmed.creation_confirmed = true;
    confirmed.updated_at = confirmedAt || confirmed.updated_at;
    return confirmed;
  }

  return {
    calculateAttributes,
    createCharacterDraft,
    confirmCharacterDraft
  };
});
