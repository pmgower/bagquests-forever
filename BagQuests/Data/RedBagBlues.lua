-- Red Bag (16 slots), both factions. A Season of Discovery chain that WoW
-- Forever opened to every class: a mech on the south Tanaris coast, an island
-- inventor, Nami in Everlook, then the bag at a camp in Burning Steppes. IDs,
-- objects, NPCs and coordinates from the Forever QuestieDB (2026-11-30); quest
-- names, levels and route tips from Wowhead Forever (quest 84146 and its news
-- post). NOT yet verified in game: run /bq verify.
local _, ns = ...
local MECH = { mapID = 1446, x = 59.2, y = 91.5 }     -- Half-Buried Mech, Tanaris coast
local JURGENS = { mapID = 1446, x = 55.3, y = 95.5 }  -- Sebastian Jurgens, island off Tanaris
local NAMI = { mapID = 1452, x = 61.3, y = 36.9 }     -- Nami, Everlook
local function at(p, t) t.mapID, t.x, t.y = p.mapID, p.x, p.y; return t end

ns.Domain.Register({
  id = "red_bag",
  title = "Red Bag",
  slots = 16,
  minLevel = 55,
  rewardItems = { 226697 },
  note = "Rogues and druids: the Red Bag lowers your stealth by 2 while it's equipped.",
  quests = {
    [84135] = "Beach Bot", [84137] = "Mechanical Romance", [84138] = "Frosty Favors",
    [84146] = "Red Bag Blues",
  },
  steps = {
    at(MECH, { title = "Half-Buried Mech, south Tanaris coast", suggested = 60,
      object = "Half-Buried Mech", starts = 84135 }),
    at(MECH, { title = "Click the mech again for the Guided Buoyancy Accelerant", suggested = 60,
      object = "Half-Buried Mech", turnsIn = 84135, starts = 84137 }),
    at(JURGENS, { title = "Sebastian Jurgens, island south of Tanaris", suggested = 60,
      npc = "Sebastian Jurgens", turnsIn = 84137, starts = 84138,
      hint = "Drink the Accelerant and swim toward the lighthouse. At the edge of the fatigue zone, "
        .. "head straight for the small island." }),
    at(NAMI, { title = "Nami, Everlook", suggested = 60, npc = "Nami",
      turnsIn = 84138, starts = 84146 }),
    { title = "Red Bag at a camp in northern Burning Steppes", suggested = 60, object = "Red Bag",
      mapID = 1428, x = 53.0, y = 24.2, turnsIn = 84146, reward = "Red Bag (16 slots)",
      hint = "Walk up the mountain from about 59, 29 to reach the camp." },
  },
})
