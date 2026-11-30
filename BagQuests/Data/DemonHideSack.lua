-- Demon Hide Sack (16 slots), both factions. The Fallen Hero of the Horde's
-- long chain: Swamp of Sorrows, Blasted Lands, Azshara and Stranglethorn,
-- ending with Razelikh the Defiler. Several steps are elite, and the last ones
-- are level 60 group fights. Horde starts with Fall From Grace at the Fallen
-- Hero; Alliance starts with Petty Squabbles in Nethergarde Keep (level 50).
-- From A Tale of Sorrow on, both factions share the same steps.
-- IDs, NPCs, objects and coordinates from the Forever QuestieDB (2026-11-30);
-- quest names, levels and sides from Wowhead Forever. NOT yet verified in
-- game: run /bq verify.
local _, ns = ...
local HERO = { mapID = 1435, x = 34.3, y = 66.1 }      -- Fallen Hero of the Horde, Swamp of Sorrows
local LORAMUS = { mapID = 1447, x = 60.8, y = 66.4 }   -- Loramus Thalipedes, Azshara
local ARKKOROC = { mapID = 1447, x = 77.1, y = 42.8 }  -- Lord Arkkoroc, Azshara
local GALVAN = { mapID = 1434, x = 50.6, y = 20.5 }    -- Galvan the Ancient, Stranglethorn Vale
local HERO_NAME = "Fallen Hero of the Horde"
local function at(p, t) t.mapID, t.x, t.y = p.mapID, p.x, p.y; return t end
local function hero(t) t.npc = HERO_NAME; return at(HERO, t) end

local TAIL = {
  hero({ title = "Fallen Hero tells his story", suggested = 57, turnsIn = 2801, starts = 2681 }),
  hero({ title = "Free the servants at the stones, then back to the Fallen Hero", suggested = 57,
    turnsIn = 2681, starts = 2702,
    hint = "Free the Servants of Razelikh, Grol, Allistarj and Sevine in the Blasted Lands. "
      .. "Stay close to the stone while you do it." }),
  { title = "Corporal Thund Splithoof, Swamp of Sorrows", suggested = 57, npc = "Corporal Thund Splithoof",
    mapID = 1435, x = 33.5, y = 66.0, turnsIn = 2702, starts = 2701 },
  { title = "Open the chest next to Thund Splithoof", suggested = 57, object = "Chest",
    mapID = 1435, x = 33.3, y = 66.2, turnsIn = 2701 },
  hero({ title = "Fallen Hero: find out what became of Kirith", suggested = 58, starts = 2721 }),
  { title = "Kirith, Blasted Lands", suggested = 58, mapID = 1419, x = 68.8, y = 31.1,
    turnsIn = 2721, starts = 2743, hint = "Elite: bring a group." },
  hero({ title = "Back to the Fallen Hero with your findings", suggested = 60, turnsIn = 2743, starts = 2744 }),
  at(LORAMUS, { title = "Loramus Thalipedes, Azshara", suggested = 60, npc = "Loramus Thalipedes",
    turnsIn = 2744, starts = 3141 }),
  at(LORAMUS, { title = "Loramus tells his story", suggested = 57, npc = "Loramus Thalipedes",
    turnsIn = 3141, starts = 3508 }),
  at(LORAMUS, { title = "Wait for Loramus to finish his spell", suggested = 58, npc = "Loramus Thalipedes",
    turnsIn = 3508, starts = 3509 }),
  at(ARKKOROC, { title = "Lord Arkkoroc, Temple of Arkkoran, Azshara", suggested = 58, npc = "Lord Arkkoroc",
    turnsIn = 3509, starts = 3510, hint = "Start searching at the water's edge." }),
  at(ARKKOROC, { title = "Bring Lord Arkkoroc Hetaera's three heads", suggested = 58, npc = "Lord Arkkoroc",
    turnsIn = 3510, starts = 3511, hint = "Elite: bring a group." }),
  at(LORAMUS, { title = "Take the temper back to Loramus", suggested = 58, npc = "Loramus Thalipedes",
    turnsIn = 3511, starts = 3602 }),
  at(LORAMUS, { title = "Bring Loramus 20 Crystallized Azsharite", suggested = 58, npc = "Loramus Thalipedes",
    turnsIn = 3602, starts = 3621,
    hint = "In southern Azshara. The Felhound helps you sniff out hidden crystals." }),
  at(GALVAN, { title = "Galvan the Ancient, Stranglethorn Vale", suggested = 58, npc = "Galvan the Ancient",
    turnsIn = 3621, starts = 3625 }),
  at(GALVAN, { title = "Wait for Galvan to forge the Felbane weapons", suggested = 58,
    npc = "Galvan the Ancient", turnsIn = 3625, starts = 3626 }),
  hero({ title = "Return to the Fallen Hero", suggested = 58, turnsIn = 3626, starts = 3627 }),
  hero({ title = "Bring the Fallen Hero the three amulets", suggested = 60, turnsIn = 3627, starts = 3628,
    hint = "Elite: Grol the Destroyer, Lady Sevine and Archmage Allistarj, in the Blasted Lands." }),
  hero({ title = "Slay Razelikh the Defiler, then back to the Fallen Hero", suggested = 60,
    turnsIn = 3628, reward = "Demon Hide Sack (16 slots)",
    hint = "Level 60 elite in the Blasted Lands: bring a group. Hand in the Ward of the Defiler too." }),
}
local function route(head)
  local steps = {}
  for _, s in ipairs(head) do table.insert(steps, s) end
  for _, s in ipairs(TAIL) do table.insert(steps, s) end
  return steps
end

ns.Domain.Register({
  id = "demon_hide_sack",
  title = "Demon Hide Sack",
  slots = 16,
  minLevel = 45,
  rewardItems = { 10959 },
  note = "A long chain (levels 50-60) with several elite fights. Bring a group for the last steps.",
  quests = {
    [2784] = "Fall From Grace", [2621] = "The Disgraced One", [2622] = "The Missing Orders",
    [2623] = "The Swamp Talker", [2783] = "Petty Squabbles", [2801] = "A Tale of Sorrow",
    [2681] = "The Stones That Bind Us", [2702] = "Heroes of Old", [2701] = "Heroes of Old",
    [2721] = "Kirith", [2743] = "The Cover of Darkness", [2744] = "The Demon Hunter",
    [3141] = "Loramus", [3508] = "Breaking the Ward", [3509] = "The Name of the Beast",
    [3510] = "The Name of the Beast", [3511] = "The Name of the Beast", [3602] = "Azsharite",
    [3621] = "The Formation of Felbane", [3625] = "Enchanted Azsharite Fel Weaponry",
    [3626] = "Return to the Blasted Lands", [3627] = "Uniting the Shattered Amulet",
    [3628] = "You Are Rakh'likh, Demon",
  },
  defaultRoute = "Horde",
  routes = {
    Horde = route({
      hero({ title = "Fallen Hero of the Horde, Swamp of Sorrows", suggested = 50, starts = 2784,
        hint = "At the border with the Blasted Lands." }),
      hero({ title = "Fallen Hero tells you how he fell", suggested = 50, turnsIn = 2784, starts = 2621 }),
      { title = "Dispatch Commander Ruag, Stonard", suggested = 50, npc = "Dispatch Commander Ruag",
        mapID = 1435, x = 47.8, y = 54.9, turnsIn = 2621, starts = 2622 },
      { title = "Bengor, Swamp of Sorrows", suggested = 50, npc = "Bengor",
        mapID = 1435, x = 45.0, y = 57.4, turnsIn = 2622, starts = 2623 },
      hero({ title = "Bring the Warchief's Orders to the Fallen Hero", suggested = 55,
        turnsIn = 2623, starts = 2801 }),
    }),
    Alliance = route({
      { title = "Petty Squabbles, Nethergarde Keep", suggested = 57,
        mapID = 1419, x = 67.6, y = 19.3, starts = 2783, hint = "Alliance can pick this up from level 50." },
      hero({ title = "Fallen Hero of the Horde, Swamp of Sorrows", suggested = 57,
        turnsIn = 2783, starts = 2801 }),
    }),
  },
})
