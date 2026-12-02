# Safeguards audit (#188)

Claude, 2026-12-01, at the owner's request. Each #188 checklist item was checked against the
live game (not the brainstorm features, which aren't built). One real loophole was found and
fixed, and one design question was settled by the owner. The rest are already safe, and the
reasons are recorded here so later changes keep them that way.

## Fixed: retreating reset the fight

**What happened:** retreating from an ordinary fight forgot it. Coming back rolled a fresh,
full-strength group (or, for a heard or quest fight, the same group with its dead back up).
Kills before a retreat still paid out: their purses were picked up, gear mastery was earned,
contracts counted them and the journal recorded them. So "kill one or two, retreat, walk
back in" could be repeated for gold, mastery and contract kills at little risk.

**Now:** the dead stay dead. On a retreat, the fight's survivors are remembered as that
room's group: coming back meets only them (wounds healed, as before). Summoned foes (guards,
hatchlings, the Shepherd's young) aren't remembered, nor are foes that fled. If nobody from
the original group survived, the room counts as cleared. Lairs, elites, gates and the King
keep their own rules. `CombatState.survivors()`, Main `_after_retreat`;
`tools/safeguards_check.gd`.

## Decided: wanderers' purses and chest gold

Wanderers keep coming the longer the party lingers (every 40–60 time, with a 40-time
breather), and each carried a full purse: a goblin pair paid about 6–12 gold, while a torch
costs 3 and burns 58 time. So waiting by a staircase to fight wanderers slowly made money.

**Owner, 2026-12-01:** wanderers carry a smaller purse and chests hold more, so exploring
pays better than farming.
- Wanderers' purses are **about a third** (`Main.WANDER_PURSE` 0.34): a goblin pair now
  pays about 2–4 gold.
- **Chest gold is doubled** (`ChestTiers.LOOT`): common 6 + 4 per floor, silver 20 + 10,
  gilded 60 + 24.

## Already safe

| Checklist item | What the game does |
|---|---|
| Summoned enemies as farms | Every summon is limited per fight: the King/queen call guards once, the Broodmother hatches 2 once, the Shepherd births 3. XP comes only from a won fight. Gear mastery has a cap per fight. With the retreat fix, a summoner can't be re-fought for fresh summons after killing its followers. |
| Temporary health becoming permanent | Maximum health is always worked out from level, vitality, class and talents (`Companion.refresh_stats`); healing is clamped to it. Nothing temporary adds to it. Enemy scaling and elites copy the enemy type, so they never change the shared definition. |
| Immunities switching off a floor | Nothing makes a party immune to a whole floor's threat. Damage always does at least 1 (only a braced heavy blow is turned aside). The Shield Wall takes 1 off each blow; Holy light and glowing rooms save oil but don't stop fights; fire-fearing foes are scared off one torch at a time. |
| Rare spells only from boss drops | Prayer tomes come from ordinary treasure (Holy light and Discern from floor 1; Bind and Watchful eye from floor 2), and a spare copy can be sold. Nothing relies on a boss drop. |
| Multi-beat escape tools | Retreat is immediate; on the map, you escape by moving away. Since 2026-12-01 the Bottled Echo scares off one foe per bottle (set fights' foes only lose a turn), and thrown ahead it scatters one heard group, but each bottle is used up and a miss (or half of the throws ahead) stirs the wanderers. The climbing spike only stops shoves, until the party steps. |
| Stored brews and reshuffles | A brew's effect belongs to the bottle's kind and never changes. Each expedition reshuffles only the looks, and what you know about them. Going back to camp can't reroll what a bottle does. |
| Gold, items or mastery from trading | The merchant buys only treasure and sells none, so nothing can be bought and sold back. Gear bought at full price (or 90% with a haggler) sells for 50%, plus at most 30% for mastery 3: always a loss. Issued supplies count what's in the stash, and supplies can't be sold. Charity torches need an empty purse, no torches and no lantern, once a day. |
| Action costs when slowed | No slowing status or ward exists yet. Revisit this with #185's statuses. |
| Missing classes, empty packs, after a wipe | No area requires a class (#305: the wrong party pays in time, light, health or gold). After a wipe, the quartermaster still tops the pack up to the standing issue. Recruits at the fire are free. Charity torches cover a party with no gold and no light. |

## When the brainstorm features are built

Rules to keep, from the checklist:

- **Bottled Echo:** a lure or scare, never a way to clear a floor. It shouldn't stop a fight
  that has already started.
- **Climbing spike:** shows what it prevents, what ends it, and what it costs.
- **Gravewax:** stops bleeding for a while; the bleeding returns unless treated.
- **Strain-transfer prayer:** moves strain; never destroys it.

All four were built on 2026-12-01 within these rules (see DESIGN.md "Ideas lists").
