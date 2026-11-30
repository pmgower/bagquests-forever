-- Darkmoon Storage Box (14 slots), both factions. A ticket redemption at the
-- Darkmoon Faire: 50 Darkmoon Faire Prize Tickets to Gelvas Grimegate. The
-- Faire moves between Elwynn Forest and Mulgore, so the step has no fixed pin.
-- Quest ID, NPC and spawn points from the Forever QuestieDB (2026-11-30);
-- name, ticket count and levels from Wowhead Forever (quest 7934). Slot count
-- from Wowhead Forever's container list. NOT yet verified in game.
-- Off by default: tick it in Settings or /bq track to follow it.
local _, ns = ...
ns.Domain.Register({
  id = "darkmoon_storage_box",
  title = "Darkmoon Storage Box",
  slots = 14,
  minLevel = 6,
  trackedByDefault = false, -- Faire is only up some weeks; players opt in
  rewardItems = { 19291 },
  note = "Only while the Darkmoon Faire is in town. Tickets come from turning in "
    .. "profession goods and monster drops at the Faire.",
  quests = { [7934] = "50 Tickets - Darkmoon Storage Box" },
  steps = {
    { title = "Gelvas Grimegate, Darkmoon Faire", suggested = 60, npc = "Gelvas Grimegate",
      where = "Darkmoon Faire: near Goldshire (Elwynn Forest 41.5, 68.9) or Thunder Bluff "
        .. "(Mulgore 38.2, 44.7), whichever is up this month",
      turnsIn = 7934, reward = "Darkmoon Storage Box (14 slots)",
      hint = "Hand in 50 Darkmoon Faire Prize Tickets." },
  },
})
