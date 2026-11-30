-- Supply Bag (18 slots), both factions. Not a chain: one of the Argent Dawn
-- "Superior Armaments of Battle" cache quests at Light's Hope Chapel, one per
-- reputation rank, each paid in Insignias of the Dawn and of the Crusade. Pick
-- the Supply Bag from the cache. The step tracks the Friendly version (9221);
-- owning the bag also marks the line done, whichever rank you used.
-- IDs, NPC and coordinates from the Forever QuestieDB (2026-11-30); names and
-- levels from Wowhead Forever (item 22679). NOT yet verified in game.
local _, ns = ...
ns.Domain.Register({
  id = "supply_bag",
  title = "Supply Bag",
  slots = 18,
  minLevel = 55,
  rewardItems = { 22679 },
  note = "Needs Argent Dawn Friendly. The higher your rank, the fewer insignias it costs.",
  quests = {
    [9221] = "Superior Armaments of Battle - Friend of the Dawn",
    [9223] = "Superior Armaments of Battle - Honored Amongst the Dawn",
    [9226] = "Superior Armaments of Battle - Revered Amongst the Dawn",
    [9227] = "Superior Armaments of Battle - Exalted Amongst the Dawn",
  },
  steps = {
    { title = "Argent Dawn quartermaster, Light's Hope Chapel", suggested = 60,
      mapID = 1423, x = 71.8, y = 50.3, turnsIn = 9221, reward = "Supply Bag (18 slots)",
      hint = "Insignias drop from Scourge in the Plaguelands. Friendly: 30 of each. "
        .. "Honored: 20. Revered: 7. Exalted: 6. Choose the Supply Bag from the cache." },
  },
})
