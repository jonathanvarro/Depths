# Depths — Design Direction

Last updated: 2026-10-19. This is a living design document for the owner, Claude Code, and Codex. It records the discussion so far; it is not a complete implementation specification. Depths is the working project name, not a confirmed release title.

## Premise

A dark, first-person dungeon crawler about party strain, dangerous discoveries, and the temptation to keep going. Lead a small party through a procedurally generated cave and its campsite refuge, descending ever deeper toward a relic the king wants found. The story stays at the cave; deeper parts of the same cave take the place of new sites (see [Story direction](#story-direction--decided-2026-10-19-122-123)).

**The goal gets closer as the party becomes less able to reach it.** Lost hit points, persistent injuries, dwindling supplies, emotional strain, and increasingly difficult floors make each decision to continue more consequential. Discoveries offer opportunities to recover, gain an advantage, or take another tempting risk.

## Design pillars

- **Consequences connect encounters.** Winning a fight can leave the party less able to survive the next room.
- **Curiosity competes with survival.** Clues suggest possibilities without explaining every consequence.
- **Companions are people under pressure.** Distinct motives and vulnerabilities make risks matter to particular characters.
- **Retreat is meaningful.** Leaving preserves survivors and gains, but abandons opportunities and delays the objective.
- **Relief is a reward.** Food, shelter, treatment, and a safe route should feel valuable.
- **Knowledge matters.** Consistent dungeon rules let players apply what they learn, even when layouts change.

## Current direction and certainty

**Stats, monsters and XP research (2026-10-18, #97):** [the updated research](docs/stats-monsters-xp-research.md) audits the built four-floor cave/fortress, proposes five attributes, an 18-entry monster catalogue, levels 1–4, limited repeat-combat learning, recruit catch-up and cautious armour rules. It includes 36,000 controlled live-combat trials, raw results and a reproducible research probe. All new systems/values remain proposals; the measured scenarios do not implement talents, XP or new monster behaviours. This updates the relevant assumptions in the older economy paper while preserving current opening, free recruitment/treatment, daily regeneration, main-hero unconsciousness and coin/intent rules. Owner choices remain under #47/#93/#97/#101; no shipping gameplay changed in this research.

Established direction: dark and gritty atmosphere; first-person grid exploration; procedural dungeon layouts; room encounters; an increasingly difficult descent toward the bottom floor; a small party represented by expressive portraits; turn-based combat involving positioning, protection, and cooperation; a readable exploration map.

Proposals still to validate: exactly three companions; the detailed strain and relationship mechanics; resource quantities and time costs; combat positions and action lists; the pixel-art production approach; and the initial prototype scope below. Engine: Godot 4; target platforms: Windows and iPhone (decided 2026-10-16).

## Core loop

1. Prepare companions, equipment, skills, and provisions.
2. Choose an adjacent room and move into it.
3. Read the situation and any companion reactions.
4. Investigate, interact, fight, withdraw, or leave something untouched where possible.
5. Carry the resulting rewards, injuries, resource losses, and strain forward.
6. Decide whether to explore further, descend, rest where permitted, or return toward safety.

Preparation should create responsibility: the player can connect outcomes to choices about supplies, party composition, and acceptable risks.

## Exploration and movement

- The party moves together through a procedurally generated grid, one room at a time, viewed through the party's eyes.
- Controls: classic forward / back / turn left / turn right (decided 2026-10-16). Strafing is not included for now.
- Entering a room commits the party to encountering its contents. It does not require opening every chest or touching every object.
- Rooms can contain creatures, traps, chests, strange objects, events, or places of relief.
- Some threats require an immediate response; others allow investigation or withdrawal.
- Investigation provides clues but consumes resources, including time.
- Procedural layouts should use consistent rules and reusable authored encounters so discoveries remain understandable.

## The expedition loop — decided 2026-10-30

House of Necrosis was used as a reference: you grow strong during a run, grow attached to what you carry, and learn the cave even when you lose everything. The owner reviewed proposals from Claude and ChatGPT and decided the points below. They are built after slice 2's art hookup.

**What lasts and what resets:**

| Layer | Lasts? | What |
|---|---|---|
| **Identity** | Yes | Personality, class/role, scars, memories (#118) |
| **Campaign** | Yes | Story progress, opened routes, camp improvements, the stash |
| **Possessions** | **At risk** | Worn and carried gear, supplies, gold, and **mastery** on gear |
| **Expedition power** | **Resets each expedition** | Levels and talents. Fast early levelling underground |
| **Player knowledge** | Yes | The monster journal, and how enemies behave |

1. **Fights on the map** (a trial; the owner chose it on 2026-11-02).
   - The full on-map version is built first, as a trial. Then the owner chooses between it and keeping the combat stage with the ground shaping the fight.
   - The party stays in one cell, and its front and back rows decide who strikes and who is struck.
   - **A group move is one beat: enemies respond once.** Looking, inspecting and browsing the pack are free.
   - Exactly how hero actions count in a beat during a fight is part of the trial.
2. **Levels reset each expedition.**
   - Every expedition starts at level 1, with quick early advancement and choices made underground.
   - **Underground camps preserve the expedition (owner, 2026-10-31):** reaching an underground camp does not end the current expedition or reset its levels. Returning to the surface ends that expedition; departing again starts a fresh level-1 expedition, including departure by fast travel to a deeper camp. Camp arrival alone must not trigger a new-expedition reset. Underground camp recovery, supplies and travel costs remain separate design decisions.
   - **Underground refuge presentation — Overlook approved (owner, 2026-10-31, #190):** the selected Overlook composition perfectly captures the intended small rest area after beating a major theme area. Present companions can sharpen swords, warm by the fire, read, strategize or relax. Give the player space to absorb the victory, take in story, access the stash and glimpse the next zone. Preserve the continuous landscape, modest shelter and contrast between the intimate refuge and distant danger when separating terrain, sites, occupants and local light. Activities characterize companions; sharpening does not introduce item wear or repair upkeep. Exact recovery, travel costs and stash rules remain separate decisions. Named companion portrait work remains deferred.
   - Personality, role, scars and memories stay.
   - The campaign-wide XP limits per floor are replaced.
3. **Equipment and mastery — refined by the owner, 2026-10-31 (#173, #192).** Equipment is central to progression across expeditions. A region's ordinary finds are sufficient for its floors; its boss tests appropriate base items, item mastery and rolls suited to the area's monsters. Each base item rolls starting quality/stats (example descriptors: cracked, bent, normal with no descriptor, fine, exceptional), growth per mastery level and modifiers. Regional enemy strengths/weaknesses interact with gear to encourage swapping and targeted hunting. Mastery comes through combat, including fighting or being struck; this replaces the earlier blanket exclusion of swings/hits. Lose an item, lose its mastery. Exact stat/growth ranges, mastery credit/anti-farming, modifier pools, the smith's upgrade role, quality-versus-rarity naming and multiple viable boss paths remain to be designed. These are recorded direction, not new live rules; earlier fixed gear numbers below describe the existing system until replaced.
   - **Owner review, 2026-11-02 (#219):** mastery is earned only through successful weapon strikes and blows received by armour/shields; no return, participation, miss or kill bonuses. Initial implementation counts landed blows with threat scaling and fight caps, rather than HP lost. Theme/subarea loot identities and one daily smith item per equipment family are options to develop. Current stats and growth need simple comparisons against worn gear (arrows plus colour). Visible growth ranges with a permanent random gain at each mastery level are proposed in place of fixed growth; exact ranges, migration and comparison presentation need review/playtests. See [equipment engagement follow-up](docs/equipment-engagement-review.md).

   - **Proposed model, for review (Claude, #193):** [docs/equipment-model.md](docs/equipment-model.md). It has six linked tables, a reproducible probe and a worked Goblin Marches region in which the queen has several boss-ready loadouts.
   - **Equipment families (owner, 2026-10-31):** melee offers blade/slashing and blunt/impact for monster weaknesses, plus reach weapons that allow back-row melee contribution without front-row placement. Body armour has heavy, medium and light variants. The shared back/utility slot offers a shield favouring protection/survivability rolls, a cape favouring exploration/dodge/trap rolls, or a satchel/backpack favouring carrying capacity. Exact stats, penalties, class eligibility and modifier pools remain to be defined; reach does not remove rear-attack exposure.
   - **No item wear (owner, 2026-10-31):** equipment does not deteriorate, lose durability or break through use. Shield durability means protection/survivability, not an item-condition meter. Cracked/bent are starting-quality descriptors, not states that worsen with combat. There is no wear-driven repair upkeep.
4. **A wipe loses worn gear too.**
   - Today only the pack is lost: main heroes keep what they wear (checked 2026-10-30).
   - Now worn gear and its mastery go as well.
   - Story progress, routes and the stash are never lost.
5. **A basic fallback kit after a wipe:** camp hands out plain gear, like the free torches.
6. **Unknown brews.**
   - Cave brews found underground are identified by drinking, throwing, or a talent.
   - Bought medicine stays reliable.
   - Colours, shapes and stopper marks reshuffle **each expedition** and stay consistent within it, across saves and floors. Identifying one bottle identifies all its kind.
   - Shapes and marks as well as colour, for phones and colour-blind players.
   - An inconclusive test reveals nothing it couldn't show.
7. **The monster journal.** A brief for each monster, with its weaknesses and immunities, filled in as you meet it. Until then, its moves show as "?".
8. **Killers evolve.** A monster that downs a hero becomes an elite on the spot.

**The party as one unit — decided 2026-10-31** (refines 1–2 above).
- **One tile, one group.** The party shares a cell, and each beat it takes **one unit action**:

  | Action | Who acts |
  |---|---|
  | **Strike** | Every front-row member |
  | **Shoot** | The back row's ranged attack, which spends ammo |
  | **Brace** | Defend: heavy blows are turned aside |
  | **Cast** | The mage picks a spell |
  | **Item / Flare / Throw torch** | One member |
  | **Step / Wait** | The whole group; turning is free |

- **Direction is the formation.**
  - A blow from the way you face lands on one front-row member, chosen by the monster's habits.
  - A blow from the side or behind lands on the back row.
  - **From behind it does extra damage** (start at +50%, tuned in the trial).
- **Movement is defence.** Dangerous moves mark the tiles they'll hit (the Underhound's lunge line, a bloat's burst, a heavy swing) before they land. Stepping out costs the beat but avoids the blow.
- **Four classes**, duplicates allowed, so any party of three has a gap:
  - **Melee:** armour and health, for the front row; little awareness, no magic.
  - **Scout:** awareness (seeing and hearing monsters on the map, spotting traps), for the back row; light armour.
  - **Mage:** neither armoured nor aware, but casts spells (#170).
  - **Fixer:** weaker in a fight, but finds more treasure and gets better prices. **Clears blockages** such as rubble, taking that over from the Brawler. Traps stay with the scout.
- **Parties of 1–3.** Going solo or in a pair is high-risk in fights and exploration, but **experience isn't split**: one hero gets the full share, a pair half each.
- **Characters.** Each has their class's standard skills plus **one personal trait**. The main heroes: **Corin is melee, Mara the scout, Alwen the mage.** The starting hero keeps their story protection (they wake at camp instead of dying), not extra power.
- **A named cast instead of random recruits.**
  - About 6–9 people met at camp over time, each with a class, a face, a trait and lines. Memories carry over.
  - A death is permanent by default, but **the nurse can attempt a resurrection** (details to decide) if too many are lost. That gives the nurse a real job.

**Phase 1, monsters on the map — built 2026-10-31** (`scripts/roamers.gd`, `tools/map_fights_check.gd`):
- **On the map:** each ordinary room fight stands in its room as its leader's sprite. Lairs, quest fights and the fortress's set fights keep the old trigger.
- **Noticing:** a group notices the party by sight (a straight, open line; 1, 2, 4 or 5 cells by the light, from out to bright) or when the party walks into its room.
- **Closing in:** once it has noticed, it closes **one cell per beat** (a step or **Wait**: Space, the period key, or the pad's Wait button). Turning is free.
- **Fighting:** beside the party, the fight begins (still on the battle stage in phase 1). Walking up to a group that hasn't seen you means **you strike first**.
- **Wanderers** appear 5–8 steps off, out of sight if possible, already on the trail.
- **After a fight:** a beaten group is gone. One you ran from goes home unaware, and a wanderer loses the trail.
- **Not in phase 1:** the Scout's "heard first" choice (that awareness moves to the Scout class, #179), and monsters on the minimap.
- **Switching it off:** `Main.fights_on_map` turns it off; four older checks do this to test the old room fights.

**Phase 2, the fight stays on the map — built 2026-10-31** (`tools/map_fights_check.gd`):
- **Where it happens:** when a map group reaches the party, the fight happens right there. There's no fog stage. The party turns to face the attacker, and the foes take their own cells (the rest of the group fills the nearest free cells, so a room lets them spread round you and a corridor makes them queue).
- **A round:** the party takes **one action**, then each foe acts if it's beside you (or, for reach and archers, in a straight open line up to 2 cells), and otherwise closes in a cell.
- **The party's actions:**
  - **Strike:** the front row hits the foe it faces.
  - **Shoot:** back-row heroes with reach hit the chosen foe along the line ahead.
  - **Brace:** everyone defends.
  - **Item:** includes Flare and Throw torch.
  - **Wait, Retreat.**
  - **A step on the pad** is also the round's action. Turning is free.
- **Rows by direction:** front blows hit the front row; side and rear blows hit the back row (anyone if there's no back row); **rear blows do +50%**.
- **Danger tiles:** heavy blows, lunges and killing blows mark the party's tile when planned, and if the party has moved off it, the blow hits empty stone. The tile shows red on the floor, and since you can't see your own floor, the intent line says "step away, or Brace" and the screen's edge glows red.
- **Layout:** the pad rises above the fight panel. A foe right in front stands at the far side of its cell, raised a little, so the panel doesn't hide it.
- **Still to do:**
  - **Phase 3:** the phone layout, tuning (rear damage, how far shooting reaches), summons placement and the campaign bot.
  - **Classes (#179):** for example, Shoot's ammo.

**Phase 3 — 2026-10-31:**
- **Phone:** at 844×390 the raised pad, the panel, the foe and its tag all fit.
- **The campaign bot fights on the map:** room fights and wanderers, as the game does. Its policy: step off marked tiles (or Brace), turn to the weakest neighbour and Strike, Shoot if it can, and otherwise wait.
- **Result** (30 campaigns per hero): Mara 24, Corin 28, Alwen 14, against 23, 26 and 15 on the stage. Balance is unchanged overall. Alwen's weak start remains and goes to the class rework (#179); rear damage (+50%) and reach (2 cells) are kept.
- **Settings → "Fights on the map (trial)"** switched back to the battle stage, so the owner could compare the two.
- **Decided (owner, 2026-11-02): fights stay on the map.** The trial switch is gone from Settings, and a saved "off" is ignored. The battle stage is set aside, not deleted: its code stays (`Main.fights_on_map`, used by four older checks), unfinished.

**Escaping on the map — owner 2026-10-31.** There's no Retreat in map fights. You get away by moving:
- **Stairs:** step onto them mid-fight and you're away; the stairs' prompt follows.
- **Doors** stay open once opened (owner, 2026-10-31: keep it simple).
- **Losing the trail:** a monster that can't see you (light-based sight +1; a shut door blocks it) for **3 beats** gives up. If every monster still in the fight has lost you, you've got away; a fight where some lost you counts as getting away, not a win.
- **Slow monsters** (hollow miner, gas-bloat, Marrow Shepherd, rock beetle) **act only every other turn**, whether that's moving or attacking. In a fight a slow monster acts on its first turn, then rests, then acts.
  - **Kiting:** strike while it rests and step away before it acts. Walking up beside one just after it has acted is the blunder.
  - **Showing it:** the intent line says "Slow: it rests this turn" or "it acts this turn, then rests". On the map, slow groups also move every other beat.
- **The bot** (it can't use doors well): getting away costs one more blow from every foe in reach. Queen dead in 21/29/11 of 30 with the slow rhythm (24/28/14 before escape became positional). Alwen's weakness is for the class rework (#179).

**Built straight into the game,** not as a separate prototype. The owner judges the on-map fights after playing them.

## Owner playtest fixes — 2026-10-31

- **Early gold: salvage.** Beasts now leave something to sell at the merchant instead of purses:
  - **Rat pelt** (1g): rats 50%, great rats 60%.
  - **Spider silk** (2g): spiders 50%, webspinners 70%, venom spiders 60%.
  - **Bat wing** (1g): cave bats 50%.
  - **Breach-hound hide** (3g): 40%.
  - **Beetle shell** (2g): 50%.

  They stack in the pack. The game reports "You take a rat pelt from the rat". Icons: #196.
- **Gear sells for more:** the merchant and the smith now buy gear back at **50%** (was 30%).
- **The smith uses the merchant's exchange:**
  - **The wares:** eight pieces of the day's work on the left, no scrolling, new each day and rolled by the gear tables (#192). They come from the regions the party has reached.
  - **Before the forge** they're plain, rough work (cracked, bent or ordinary, nothing extra). **After it**, anything up to exceptional, with modifiers.
  - **The pack** sits on the right, and the smith buys gear back.
  - **The forge offer** is a button. Quest unlocks (the camp-forged blade) are always on offer.
  - **Shields** wait for their rules.
- **Corin falling** in a bat fight with two recruits (owner report): not reproduced. A fallen main hero is knocked out and the others fight on (`tools/main_hero_down_check.gd`).
- **Windows build crash:** a new game crashed the release build. The Settings screen asked for the game window before it existed; a one-line guard fixes it.

## The expedition loop and classes — built 2026-10-31 (Claude)

Numbers are first guesses for the bot and the owner's playtests to tune.

- **Levels reset (#172).** Every departure from the surface camp starts each hero at level 1: talents and the level-3 attribute point are undone. Level 2 comes at 25 XP, level 3 at 70 and level 4 at 140 (it was 80/220/440 over the whole campaign). The floor XP limits are gone.
  - **Choosing:** after a won fight, anyone ready picks there and then, one question per hero.
  - **What stays:** gear and its mastery, scars, memories and role.
  - **Saves:** a save at camp doesn't reset anyone; the reset happens on leaving. Underground camps don't exist yet; when they do, they mustn't call it.
- **A wipe (#174)** loses what the heroes wore as well as the pack. A main hero wakes in the camp's spare kit: an ordinary copy of their starting weapon and a quilted coat, with nothing on the back.
- **Unknown brews (#175):** restorative, caustic, slumber, frenzy and revealing.
  - **Finding them:** one treasure find in five is a brew.
  - **How they look:** each kind has its own glass shape, liquid colour and stopper mark (ChatGPT's compositor). The looks reshuffle on each departure and are saved.
  - **Drinking** (outside a fight): heals 8 / burns 3 / a calming sleep that costs time / strain / shows the floor's rooms on the map.
  - **Throwing** (in a fight, at the chosen foe): heals it / 6 damage that no armour stops / it loses its next turn / it turns Savage / the journal learns its weaknesses.
  - **Naming:** a test that shows something names the kind for the rest of the expedition. Drinking a restorative unhurt, or throwing one at an unhurt foe, names nothing. An Alwen (field medic) or a Fixer names a brew as it's found.
- **The monster journal (#176)** is on a Monsters button in the quest log.
  - **It records:** times met, kills, the deepest floor, the monster's brief, and the moves it has made, with "?" for the rest.
  - **After the first kill** (or a revealing brew), it adds weaknesses: armour or not, fire, being slow, the back row. It lasts the whole campaign.
- **Killers evolve (#177).** A foe that downs a hero becomes Savage on the spot (+1 damage) and keeps its wounds. The message is "The rat tastes blood - Savage rat!"
- **The four classes (#179):**
  - **Melee:** +4 health and the front row. The Warden's steady presence, and both their talents.
  - **Scout:** Sharp ears and Trap sense come standard. Talents: Deadeye or Quick hands, then Slip past or Slip the web.
  - **Mage:** the Healer's talents, plus prayers (see "Magic", #170). Light armour only.
  - **Fixer:** −5% to hit, better prices, one more find in treasure rooms, and clears rubble without a tool (that was the Brawler's).

  **Armour by class:** Melee wears any; Scout and Fixer light or medium; Mage light only. The back slot follows `bases.json`.

  **Main heroes:** Corin is Melee, Mara a Scout, Alwen a Mage. Old saves and recruits convert on load (Warden and Brawler become Melee, Rogue becomes Scout, Healer becomes Mage). Recruits borrow the older roles' faces and lines until the named cast (#180).
- **The bot after all of this (2026-11-01, 30 campaigns each, 45 days):** the queen falls in **0 / 5 / 2** campaigns for Mara / Corin / Alwen, down from 23 / 27 / 12. Wipes average 2.4–3.7 a campaign, mostly on floor 2. Parties reach floor 4 at level 3 or so. Levels resetting, and wipes costing worn gear, make the campaign much harder. This needs tuning before the owner's next playtest; the levers are the thresholds, the spare kit and the drink/throw numbers.
- **Tuning after the loop (Claude, 2026-11-01):**
  - **Levels come faster:** 10 / 28 / 56 XP for levels 2 / 3 / 4 (was 25 / 70 / 140). Parties now reach floor 2 at about level 3.3 (was 2.1) and floor 4 at level 4.
  - **A scouts' route brings its levels** (`Progression.route_xp`): starting on floor 3 by route, everyone arrives with level 3's experience and chooses on arrival. Before, a route dropped a level-1 party on a deep floor.
  - **The bot now plays by the real rules:** a wipe loses worn gear for the spare kit (#174), and it takes the deepest route it can afford. `BOT_KEEP_LEVELS=1` skips the level reset, for comparison.
  - **Result (30 campaigns each):** the queen falls in **5 / 9 / 5** (Mara / Corin / Alwen), up from 0 / 5 / 2. Wipes on floor 2 fell by about a third.
  - **What's left is the reset itself.** With levels kept (`BOT_KEEP_LEVELS`), the same rules give about 10 / 15 / 12 out of 15. The party reaches floor 4 at level 4 but worn down and short of light, so it tries the queen about once a campaign instead of two or three times.
  - **Ruled out:** opening each route after one visit instead of two made no difference, so the owner's rule stays. Making the bot save gold for routes cost it lanterns and did worse.
  - **Possible next levers (owner's call):** a rest on floor 3 before the fortress, a cheaper or sooner route to floor 4, or a gentler floor 4.
- **The scouts' refuge — built (owner chose the floor-3 rest stop, 2026-11-01):** a campfire on floor 3, in the empty room cell nearest the stairs down, outside any fight's room. The owner's underground-camp rule applies: the expedition and its levels carry on.
  - **Making camp (once a trip; the cave shifts each day):** 60 time. Everyone with the party heals to full, and an unconscious hero comes round. Strain eases by 20 for resting plus 40 more. The scouts leave a flask's worth of lamp oil and one torch.
  - **Numbers are first guesses;** recovery, supplies and costs were left open by the owner. No stash access, saving or Overlook art yet; the Overlook stays for "after a major theme area".
  - **Bot (30 campaigns each):** the queen falls in **5 / 14 / 6**, up from 5 / 9 / 5 (same-day runs without it: 2 / 6 / 2 of 15). The gate breaks about a week sooner (median day 6–13, was 15–20). Floor-2 wipes are still the biggest drain for Mara and Alwen.
- **Floor 2 eased (owner's go-ahead, 2026-11-01):**
  - **Lone monsters:** on floors 1–2 a full party can meet any group, a single monster included (`Main.EASY_DEPTH`). Before, three heroes only ever met groups of two or three. This is the change that mattered.
  - **No depth bonus on floor 2** (monsters were 5% tougher), and **elites half as likely** there (6%, was 12%). On their own these barely moved floor-2 wipes.
  - **Bot (30 campaigns each):** floor-2 wipes 85 across all 90 campaigns, down from 105 (about a fifth fewer). The queen falls in **11 / 11 / 5** (Mara / Corin / Alwen). The run before the lone-monster change gave 7 / 19 / 10, so differences of this size are mostly chance.
  - **The hard part is now floor 4:** a visit there costs 42–50 health, most of the remaining wipes.
- **Floor 4 eased (owner's go-ahead, 2026-11-02):** monsters there are **15% tougher** (was 25%, the same as floor 3 now) and **elites 18%** (was 22%). The queen has 37 health and 3–7 damage (was 40 and 4–8).
  - **Bot (30 campaigns each):** the queen falls in **12 / 21 / 13** (Mara / Corin / Alwen), against 11 / 11 / 5 before. Floor-4 wipes fell from 62 to 42 across the 90 campaigns. That's close to the numbers before the expedition loop (23 / 27 / 12), with Alwen back to hers.
  - **Still hard:** a floor-4 visit costs about 35–41 health; floor 2 is now the commonest place to fall again.
- **Experience** still goes in full to everyone with the party. DESIGN's "a pair half each" reads like a split, while #179 says "unsplit", so this waits for the owner.

## Levels, skills and panic — decided 2026-11-06 (#233, #236)

- **Levels are a small automatic gain (#233).** A level gives +2 maximum health and +2% to hit, with no choice to make. Levels still reset each expedition (#172).
- **Skills are their own thing, kept for good (#233).** They are the former talents (Bulwark, Deadeye, Slip the web...). They come from four places:
  - **deeds:** brace 6 times for Bulwark, land 30 blows for Deadeye, force through 5 webs for Slip the web, endure 12 big shocks for Steel nerves... (`Progression.SKILLS`);
  - **manuals** found below;
  - **quest rewards:** Steel nerves for reporting your dead, Heavy hands for the smith's iron, Stalwart from the miner, Unbreakable for the reservoir;
  - **a trainer at camp:** #240, still to come.

  The Pack's Status tab lists each hero's skills and the nearest ones their deeds are teaching.
- **Panic comes from events and choices (#236).** Strain no longer rises with time, missing health or old injuries. Darkness and hunger still count, since light and food are choices. Shocks:
  - every blow taken in a fight;
  - being caught by a trap;
  - tearing a web by hand with no lit torch;
  - forcing a blocked passage with no spade, pick or Fixer (a new option);
  - a curse settling on you (shrines, fouled wells).

  All numbers are first guesses in `scripts/strain.gd`.
- **Middle ground (owner, 2026-11-08).** Event-only panic made the game too easy. Time, missing health and old injuries wear on nerves again at half their old rate, and the shocks are a little stronger. Two things keep it in check:
  - **Calming herbs:** bought from the merchant or found below; everyone's strain drops by 20.
  - **The Bone charm** trinket: strain builds 25% slower.

## Fights seen from above — prototype 2026-11-08 (#248)

The owner's view: 3D suits exploration, but first-person combat isn't engaging. A board seen from above could open up strategy (highlighted tiles, attacks from tiles away), at the cost of exploration if that view were used everywhere.

The prototype keeps exploration in first person. A fight on the map lifts the camera above the room to show the party, the foes, the tiles they threaten and who can be struck, then drops back when the fight ends. The rules are unchanged. It can be switched off in Settings for comparison. **Kept (owner, 2026-11-08: "Keep it, go further").** Round 2 adds tapping the board: a neighbouring tile to step, a foe to strike or shoot. Event ambushes are now fought on the board too. Lairs, the gate and the queen keep the dark stage until their foes are balanced for the board.

**Light rules the board (owner, 2026-11-09).** Only tiles the party's light reaches can be seen; the rest is shrouded, and foes standing there are hidden. Less light also draws the camera in:
- **darkness:** the tiles beside you and 2 straight ahead;
- **a guttering light:** a little more;
- **a torch or a steady lantern:** 2 all round and 3 ahead;
- **bright light:** 3 all round and 4 ahead.

Walls block the light.

## Magic — decided 2026-11-02 (#170, #53)

**Owner decisions:**
- **Prayers first.** The basic spells are prayers (faith). The **end-game spells are borrowed from the thing sleeping below**. **Items** (trinkets or weapons) can also grant spells.
- **A few casts per trip,** restored by ingredients or items.
- **Only a Mage casts,** unless another hero wears an item that grants a spell.
- **Learned from tomes,** separate from the level-up talents.
- **The first spells:** healing, light, holding a monster in place, and seeing monsters on the minimap.
- **Prayers can go wrong.**

**Built 2026-11-02 (Claude, `scripts/spells.gd`, `tools/magic_check.gd`).** The numbers are first guesses:
- **Casts:** a Mage sets out with **3 casts** each trip. They come back on leaving the surface camp, as the levels reset. A **votive candle** (merchant, 12g, or found) gives one back outside a fight.
- **Tomes:** every Mage knows **Mend**. The other three prayers come from tomes found in treasure: Holy light from floor 1, Bind and Watchful eye from floor 2. Reading one takes 5 time and teaches that Mage for the whole campaign; a spare copy can be sold.
- **The prayers:**

  | Prayer | Where | What it does |
  |---|---|---|
  | **Mend** | anywhere | The most hurt hero heals 8 at once. |
  | **Holy light** | anywhere | Bright light for 40 time, with no oil or torch burning. In a fight it also blinds them like a flare. |
  | **Bind** | in a fight | The chosen foe loses its next 2 turns: it neither moves nor strikes. The queen shakes it off after 1. |
  | **Watchful eye** | outside a fight | For 60 time, every monster group on the floor shows on the map. |
  | **Discern** | outside a fight | Identifies every unidentified piece the party wears or carries (see *Identification*). Its tome can turn up from floor 1. |

- **Where:** in a fight, **Cast** sits beside Brace (only when a Mage is in the party) and lists the fighting prayers with the casts left. Outside a fight, the Mage's **Status** tab in the Pack lists their prayers with Cast buttons.
- **Miscasts:** a **Shaken** caster's prayer fails 15% of the time, a **Panicking** one's 30%. The cast is spent, nothing happens ("Alwen's prayer falters. Nothing answers.") and the caster gains 6 strain.
- **Not yet:** the end-game borrowed spells, now blood magic paid in companions' health (owner, 2026-12-01), spell-granting unique items, and art (#216). Later spells: #222.

## Identification — decided 2026-11-03

Found weapons, armour and back pieces with properties (modifiers) arrive **unidentified**. This covers chest finds, tougher foes' drops and lair prizes. Gear bought from the smith or the forge is always known.

- **What shows:** the type, the quality (cracked to exceptional) and the border colour (blue for one property, gold for two). Its plain numbers show as if it had no properties, for example "Unidentified fine iron sword". The card says how many properties are hidden.
- **What's hidden:** the properties and any curse.
- **Wearing it:** allowed, and it works in full, hidden properties included. It stays unidentified while worn. A curse still shows itself when the piece is put on, because it won't come off.
  - The hero's Status tab shows only what shows: damage, hit chance, armour, speed and the piece's listed effects are worked out as if it were the plain piece, until it's read. Health stays true (the health bar is real).
- **Selling:** the merchant and the smith pay for an unidentified piece as if it were plain. Identify it first to get its full value.
- **Ways to identify:**
  - **The smith:** 10 gold for a magic piece, 20 for a rare one, worn or carried. His screen has an Identify button.
  - **A touchstone:** a single-use item, 12 gold at the merchant, also found in chests. The Identify button on an unidentified piece's card in the Pack reads that piece. Using the stone from the pack reads the rarest piece first.
  - **Discern:** a Mage's prayer, one cast, reads every unidentified piece the party holds (see *Magic*).
- **Also fixed:** a piece's price no longer creeps up each time its numbers are recalculated, as on a mastery level. 15 of the 24 bases had no price of their own, so each recalculation multiplied the current price again.

- **Price kept for now (owner, 2026-11-03):** identification is rare in bot play (0.1–0.3 pieces a campaign). The owner is leaving the smith's 10/20 gold as it is. Ideas saved for later, if it should matter more:
  - identified magic and rare pieces sell for more, so reading them pays;
  - breaking down identified magic pieces into a resource item (for example a material for the smith).

**Mastery and value — decided 2026-11-03.** Mastery makes a piece worth a little more when sold. The bonus is kept small so it encourages selling used gear without making "master it quickly, then sell it" a way to farm gold.

- **+10% sale price per mastery level, up to +30% at mastery 3.** Mastery 4–6 adds nothing more. The numbers are in `data/equipment/mastery.json`, under "resale".
- **Selling only:** the price paid to buy a piece doesn't change. The bonus counts for an unidentified piece too, on top of its plain-piece price.
- **Why it isn't a farm:** mastery 3 takes 54 points, earned only from landed blows or hits taken. That's at least seven fights at the per-fight cap, and weak monsters teach a quarter as much. An iron sword gains about 7 gold that way, roughly 1 gold per fight.
- The item card says how much mastery adds ("Mastery adds 20% to its sale price (up to 30%)").

## Formations and formation gates — agreed 2026-11-26 (owner and Claude; first slice built)

The classes should play off each other. Three Soldiers fight best but struggle with
navigation, traps and obstacles; three Scouts see and find the most but fight and act
less well; three Sappers overcome obstacles but fight and learn less. The party you
build at the campfire should change **how you move through a floor**, not decide it.

**Class roles (as of 2026-11-26):** Soldier fights and holds the front; Scout spots
traps and hears fights first; Sapper disarms traps on a favourable coin flip, jams set
ones and clears rubble; Acolyte heals and prays (a support class). Named heroes carry
their own trait on top (Mara's keen eyes, Rook's haggling) and are the better hires;
random recruits fill out formations and recover bodies.

### Formations

- **Named and shown at the campfire** (and on the preparation screen) as the party is
  picked: the formation's name, its bonus and its **blind spot**, before setting out.
- **Three tiers** (eight bonuses to design, not twenty):
  - **Pure** (three of a kind): one big, visible ability that changes how you play.
    - Shield Wall (Soldiers): takes less damage, holds the front. Blind spot: no trap
      sense, weaker in the dark, obstacles cost extra time.
    - Pathfinders (Scouts): see rooms and wandering packs further out, rarely surprised,
      find quest sites from further away. Blind spot: weak front row.
    - Tunnel Crew (Sappers): puzzles and locks open faster, blockages clear, may dig
      shortcuts and get more from workings. Blind spot: fragile in fights.
    - Vigil (Acolytes): a niche late build (see the gates below); poor at combat,
      navigation, traps and obstacles.
  - **Pair** (two of a kind plus one): a smaller version of the pair's ability, plus what
    the third hero brings. Combinations can still have names (two Soldiers and a Scout:
    "Vanguard").
  - **Mixed** (all different): no special ability, a steady all-round bonus (for example
    less strain, slower lantern burn). The safe, flexible choice.
- **Set when the party leaves camp.** It doesn't re-form underground.
- **Steps down on a fall:** a hero knocked unconscious or killed drops the formation to
  what the remaining heroes make (a Shield Wall losing a Soldier becomes the Soldier
  pair bonus). Getting back up restores it; a death doesn't.

### Areas as challenge families

No area ever requires a class. Every obstacle has a cheap or safe way for the right
class and costlier ways (time, light, health, gold) for the rest. Each area leans on a
kind of problem, so the area network lets the player route to suit the party, or recruit
for the area they're aiming at:

- Mines: rubble, puzzles, workings (Sapper).
- Damp Caves: water, dead ends, route-finding (Scout).
- Cavern: open fights and patrols (Soldier).
- Jail: locks, cells, keys (Sapper); Execution Halls: a brute fight (Soldier).
- Fungal Hollows: glowing rooms and calm air, paid for in spore sickness (Acolyte support; #304 "Glow and toll").
- Drowned Galleries and Black Reservoir: sluices and floods (Sapper and Scout).

Arrival cards and threshold warnings hint at an area's character so players learn to
read it.

**First pass built (2026-11-26, `scripts/challenges.gd`):** Mines double the rubble (a
Sapper clears it free); Damp Caves add traps and shut passages,
and a Scout finds the shallows (wading costs no time and half the nerves); Cavern has
more fights, fewer traps, little rubble and packs that come sooner; the Jail more shut
doors; Fungal Hollows and Grove keep few wall lights and (first pass) their spores frayed nerves faster
(×1.35/×1.5) unless an Acolyte stands with the party; Galleries and Reservoir add traps
and lever gates. The arrival card names what the area leans on and warns a party with
none of its classes ("You have no Scout with you: it will cost you."); the fire and
preparation screen list the reached areas the party suits. **Build order:** start with the existing obstacles (traps, rubble, locks, deep
water, puzzles, darkness) weighted by area; add class- and formation-specific
challenges later, once the formations feel right. Overcoming those should feel like an
accomplishment.

### Fungal Hollows: Glow and toll (#304, owner's choice 2026-11-28)

Easier on light and nerves than other areas; spores are the price. Built in
`scripts/hollows.gd` (numbers are first guesses):

- **Glowing rooms:** about a third of the Hollows' and Grove's rooms glow
  with caps (and a soft light). Standing in one counts as the party's light
  and the lantern burns nothing; the passages between stay dark. Other
  fungus stays decoration.
- **Calmer air:** strain builds at 0.85x (Grove 0.9x). This replaces the first
  pass's faster-fraying spores.
- **Spore sickness:** a hero loses a point of health every 10 time for a while
  (never below 1), and while sick no one can tell how much health they have
  left: their card shows a murky bar and "?" (owner, 2026-11-29), so the
  party has to guess and hesitate. An antidote (now usable outside fights for this), a rest or
  Mend clears it.
- **Calming caps** (strange object): everyone's strain falls by 30, and everyone
  is spore sick for 60. The choice says so before you pick it.
- **Puffballs** (the commonest trap there): a burst sickens the lead for 50; a
  Scout spots them; a torch burns them away safely.
- **Acolyte:** knows the safer caps: sickness from caps and puffballs lasts half
  as long with one along.

### Formation gates

Rare, significant places only a **full party of one class** can open. They are **seen
early** (an unbuildable chasm, a sealed archway that hums when an Acolyte is near) and
come back to later with the right party, so the fire has a long-term purpose and spare
heroes are worth keeping.

- **Sappers build the bridge:** spanning a chasm or flooded shaft, opening a major
  shortcut.
- **Acolytes open the temple portal** (main story, below).
- Possible Scout and Soldier gates: Pathfinders read old survey marks to a lost passage;
  a Shield Wall holds a breach against a siege.
- **Rewards:** a tent record, plus loot or the shortcut/quest state the gate opens.
- **The gates build the route:** the shortcuts other formations open are what make the
  Acolytes' trip to the portal survivable, so every class matters to the ending.

**System built (2026-11-26, `scripts/gates.gd`):** a gate is one entry (formation, area,
wording, time to open) and sits on one room cell against a wall, never cutting the
floor. Coming close names it and who could open it; the fire says "Can open: ..." for a
party that would; the right formation is asked, spends the time, and opens it for good
(tent record "Formation gates opened"). Placement is not decided (owner: a later-game
idea, for example the Black Reservoir to the Buried City): for now the Sappers' chasm
sits in the Black Reservoir, and its far side ("the Buried City") isn't open yet. The
portal is defined but placed nowhere. Stand-in looks: a black shaft and plank bridge.

### The Buried City — first pass (2026-11-26)

The owner asked to start it as the bridge's far side. Built so far: area `city` (depth 7),
reached only over the Sappers' bridge from the Black Reservoir; climbing back lands
beside the bridge. Its own floor (`scripts/city_generator.gd`): streets in a grid, one
house per block with a doorway (often shut), fallen lanes and choked streets (never the
only way round), a threshold plaza with the stair up, and no way further down yet. It
leans on Scouts (streets that all look alike), keeps few wall lights, borrows the worked
stone look, and draws its fights from the breach's deep creatures until its own exist.
Its look (2026-11-27): limestone ashlar streets, worn paving and plastered ceilings (#139's
buried-city family), carved reliefs, empty lamp niches and bands of unreadable incisions
lining the streets; no meaning is given to the carvings.
Its creatures (2026-11-27): the Choir of One (keens, everyone's nerves fray, then cuts at
the back row), the Unfolding (curls against blows, then reaches the back row), the Hollow
Interval (drinks the light), and the Marrow Shepherd tending its young, all from the approved
descent concepts, on stand-in models until their own are made.
Open: its lore and story role (`docs/cave-descent-and-quests.md` floors 9–10 are the
earlier proposal: an unknown city, homes and public places, repeated symbols), its own
creatures and look, landmarks, quests, what lies deeper, and whether the bridge stays
its only way in.

### The temple portal (main story)

- Part of the main story. Floors grow more obscure deeper down; the portal is the
  source: it explains, without spelling out, why the creatures are influenced as they
  are. **Keep the mystery:** it shows *that* they are influenced, not exactly how.
- **A full Acolyte party opens it, once,** and it **opens the final act**: the strange,
  less real floors lie beyond it, where formations matter again in new ways. After that,
  any party can go through.
- **Guaranteed Acolytes:** once the portal quest unlocks, recruit rolls change so
  Acolytes reliably come to the fire (alongside named Acolytes Alwen and Maelin), so no
  player is stuck at the climax by bad luck.
- Story stays in one cave and its campsite (#122): beyond the portal reads as a deeper,
  wrong version of the same cave rather than another world. The approved 2026-12-02
  story linked below now defines the past city and its connection to the relic.

**Open:** bonus sizes and names; the Scout and Soldier gates; where each gate sits on the
area network. The approved 2026-12-02 story defines the portal/relic narrative;
its detailed quests and travel rules still need design.
**First slice — built 2026-11-26 (`scripts/formations.gd`; numbers are first guesses):**
- Shown at the recruitment fire (under the recruits; a picked recruit previews "Together:
  ...") and on the preparation screen: name, bonus, and a blind spot per missing class.
- Shield Wall: every blow 1 lighter. Pathfinders: every ordinary fight heard first, rooms
  map in full on entering, wandering packs on the map. Tunnel Crew: locked doors (6 time)
  and chained gates (10 time) forced without key or lever, +1 find in treasure rooms.
  Vigil: +1 prayer each at setting out, strain gains ×0.75.
- Pairs: Spearhead (front row 1 lighter), Lookouts (rooms map in full), Work Gang (+1
  find), Chantry (strain ×0.9). Mixed: Survey Party (strain ×0.9, lantern oil ×0.9).
- Set on leaving camp (`Companion.set_out`); steps down and back up underground, with a
  message.

## Owner decisions — 2026-12-01 (#305, #201, #181, #222, #182–#189)

Answers to the open-decisions list. Proposals marked "(Claude)" still need the owner's OK.

### Approved working story — 2026-12-02 (#305, #122)

The owner approved [the consolidated relic story](docs/approved-relic-story.md).
A [playable beat map](docs/playable-story-beat-map.md) now proposes how to deliver it;
the map's specific missions, recovery choices and chapter rules remain for review.
**Severance clarification (owner, 2026-12-02):** completed character gains remain,
permanent donor losses/deaths remain, and severance stops ongoing renewal/support;
it neither reverses benefits nor cures dependent people. See the working story for
the distinction between completed repair, renewal and life support. Exact treatment
values, sacrifices and portal defeat/recovery rules still need design.
This supersedes earlier conflicting proposals below and the retained 2026-12-01 outline.
The relic is an instrument connected to a sleeping god, potentially a living fragment.
Keepers used regulated power for healing/longevity; human amplification draws from
other lives, injures donors and corrupts restoration. Widespread permanent connections
also risk awakening the god. The Court concentrates access; the Keepers enforce limits
while benefiting from inherited longevity; a temple-associated third faction demands
shared access and underestimates the network's danger. Vael seeks peace/prosperity
through control; a court wizard seeks shared longer lives and knowledge.

Explore the ruined mixed, human-majority city, then its fragile living past through
the once-opened Acolyte portal. Sanctuary recovery lets players benefit before learning
the cost. A changing bird's-eye city overview connects dialogue and first-person
missions. History has one fixed burial but meaningful individual survival outcomes.
Only the inner sanctuary is temporally imprisoned: the historical climax forces the
party back to the present for a physical final assault, Vael's resolution and a relic
choice affecting people sustained by it. Quest progress opens the way for Vael.
Exact mechanics, names, missions, portal expedition/death rules and endings remain to
be designed; approval does not implement or override existing gameplay rules.

**Built 2026-12-02 (Claude): the ruined city's quest, "The Sealed Temple"** (beat map R01–R05,
`tools/city_temple_check.gd`). Arriving in the Buried City starts it. Four new ways lead
off the City streets:
- **The Court's Undercroft** (Jail look, vampire groups): the *preservation ledgers*.
- **The Keepers' Watch** (Cavern look): the *boundary controls*; turning one notch makes
  something far off answer.
- **The Public Infirmary** (City look): the *routing records*.
- Each find waits in a small chamber behind a guarding fight, placed in its own area while the quest wants it.
- **The Temple Precinct**: sealed until all three finds are in; a lair where **the Pale
  Warden** (a vampire) and a noble and thrall guard the sealed archway. Three Acolytes open
  it (the existing portal gate); it shows the living city but won't hold still enough to
  step into yet, and the quest resolves. While the quest is open, an Acolyte always waits
  by the fire.
- **The Court's vampires:** Court thrall, blood-starved noble, the Pale Warden (tactic
  VAMPIRE: a bite that lands heals it; light dazzles it; the Warden calls a thrall once
  when badly hurt). All use the fallen explorer as a stand-in model.
- **Blood (owner, 2026-12-02):** vampires go for a bleeding hero past any guard, bite
  harder for it and leave the bitten bleeding; gravewax hides the scent. The Undercroft
  is built to bleed: many spiked walls, razor wire and slotted bleeding floors, and an
  open wound there can bring its vampires from afar.
- **Crossing the portal (owner approved, first slice built 2026-12-02):** any party can
  step through into the living city's Square: a city map with the Sanctuary (heals
  everything, free for now), a lodging house, a stall, the errand "Medicine for the
  Lower Ward", a repeatable patrol and the way home. A party beaten there is carried out
  to the Sanctuary (the mission is lost). See `docs/past-city-crossing-design.md`.
- Not built: later past-city chapters, district art (requested from ChatGPT in
  `docs/ruined-city-and-past-art-brief.md`, #352), Vael's reaction at camp.

### Gates and the portal (#305)
- **Formation bonus sizes:** keep the first guesses; adjust after playtesting.
- **Scout gate:** Pathfinders find a **hidden climb** (old survey marks up to a lost passage).
  **Built 2026-12-01:** "the surveyors' climb", a crack with old iron pegs in a Cavern room
  wall. Three Scouts climb it (20 time) to a silver-tier cache, once; after that it's roped
  for good, and **any party can climb home** from it (ends the expedition). Stand-in look:
  a dark crack and pegs, then a rope. `tools/scout_climb_check.gd`.
- **Soldier gate:** lies **beyond the portal**, in the past city (a Shield Wall holding a breach
  during the siege fits).
- **Where the portal is:** in the **heart of the hidden ruined city**, inside its temple.
- **Opening it is a quest:** delve into dungeons in the city and its outskirts first, then
  push to the temple itself. A full Acolyte party still opens it.
- **What lies beyond (owner idea):** an **alternative, past version of the ruined city, still
  populated.** It is where the story is told. Three factions vie for control of a relic, and
  that struggle destroys the city, leaving the ruin the party finds:
  - **The humans,** who turned to the dark arts and vampirism (the vampire queen concept,
    #154, and blood magic belong here).
  - **The dark elves,** the relic's keepers then as now.
  - **A third faction** (to be designed).
- **Earlier interpretation (Claude; superseded where different by 2026-12-02 approval):** this matched the then-current story. The relic is the
  living thing below (slice 2), the dark elves are its old keepers who caused the ambush to
  stop anyone reaching it, and the portal "explains without spelling out" why the deep is
  influenced. Seeing the city fall shows *why* the elves are guilty-but-right, and why
  Vael's ambition is dangerous. It keeps "the same place" (one cave), now at another time.
  Suggestion: the third faction is the city's own temple priesthood, who tried to wake or
  bargain with the relic; their failure is what broke the city.

### Named companions (#201, #181, #197–#200)
- **Vessa, Orren and Iven approved** as proposed. Companions are **unlocked in their areas
  or after activities** (Vessa near the Overlook, Orren in the goblin prison, Iven in the
  Drowned Waterworks).
- **Sael is held for the end game.** Owner wants the dark elf knight concept worked in if
  possible (which concept is meant is being confirmed).
- **Portraits:** ChatGPT draws animated portraits for **Branna, Nessa and Maelin**; **Rook
  reuses the approved male Fixer face** (#163, fixer-a).

### Magic (#222)
- **End-game spells are blood magic** (a blood mage), paid for with **companions' health**.
  Ties to the past city's humans who turned to vampirism.
- **Spell-granting items:** yes, but **only very specific unique items.**
- No identification prayer is needed beyond Discern.

### Ideas lists (#182–#186)
- **Climbing spike** (was the Surveyor's Chain): hammered into stone to hold against being
  pushed or pulled.
- **Bottled Echo:** thrown; **hitting a creature scares it away**, otherwise the noise lures.
- **Gravewax:** only the **temporary stop to bleeding**; the hinge use is dropped.
- **Strain transfer** (was Lend Courage): an **Acolyte prayer** (they're steadier under strain)
  moving a companion's strain onto the caster, with a darker name (Claude suggests
  **Sin-eating**).
- Everything else in #182–#187 stays parked.
- **Built 2026-12-01 (Claude, `tools/push_and_items_check.gd`; numbers are first guesses):**
  - **Shoves:** goblin brutes, root brutes and the Executioner add a shove to their rhythm
    (swing, heavy blow, catch breath, shove). It marks the party's tile like a heavy blow;
    stepping off dodges it. On the board it drives the party one cell back, still facing the
    foe; with no room behind, the front row slams into the wall (1 damage and strain, or 3
    damage and a bleed against spikes). On the stage it throws the front hero into the back
    row.
  - **Spiked walls:** up to six wall faces in the Goblin Fortress, Jail and Execution Halls,
    mostly in fight rooms (stand-in iron plates with spikes). Walking into one cuts the lead
    hero (2 damage) and starts a bleed.
  - **Bleeding:** costs 1 health every 12 time for 80 time, never the last point. A dressing,
    Mend or a rest stops it; Gravewax holds it shut for 80 time, then it carries on.
  - **Climbing spike** (18 gold, merchant): in a fight, hammer it in and the party can't be
    shoved until it steps. Kept after.
  - **Bottled echo** (16 gold, merchant): thrown at the chosen foe in a fight; a hit makes it
    bolt (set fights' foes only lose a turn), a miss stirs the wanderers. Thrown ahead at a
    group a Scout heard, it scatters them for the trip, but half the time something else
    hears.
  - **Gravewax** (10 gold, merchant).
  - **Sin-eating** (tome from floor 2): moves up to 30 strain from the most strained companion
    onto the caster; none is lost.

### Safeguards (#188)
- Owner: yes, Claude audits the checklist against the live game and fixes what it finds.

### Underground camps and fast travel (#189)
- **Build it.** An underground camp that **isn't established** gives only a **meagre rest**
  and the option to **leave back to the surface camp.**
- **Establishing it is a quest:** invest gold or resources at the surface, then do a task,
  for example **escort two builders** to the camp without them dying. Once established,
  it gives a full rest and fast travel there.
- **Built 2026-12-01 (Claude, `tools/rest_camp_check.gd`; numbers are first guesses):**
  - **Bare** once found: the fire is a meagre rest (40 time, strain −15, no full heal, no oil
    or torch), the Overlook's store is empty, and the scouts' route isn't offered. The
    Overlook's **Mine** target now offers the scouts' marks **back to camp** (ends the
    expedition, as climbing out does).
  - **Funding:** Garran's Routes tab, "Build the Rest Area camp": **120 gold, coal ×3,
    spider silk ×2**, from the pack or the tent chest.
  - **The escort:** builders **Hob and Wenna** (12 health each) follow the next expedition
    from the mine entrance or a scouts' route; their health shows above the party cards.
    They huddle behind the back row: a blow aimed at the back row, or a reaching one,
    finds a builder 35% of the time. Any rest heals them.
  - **A builder dies:** the escort ends (the other slips home); Garran hires new ones for
    **40 gold**. Back home alive, they wait for another try; a wipe loses them.
  - **Brought to the Rest Area alive:** the camp is established: the full scouts' fire,
    the store, and the route straight there (35 gold a trip, as before).
  - Older saves that already had the Rest Area route now need the camp built first.

## Map and dungeon progression

Preserve the readable map from the visual concepts, adapted to the grid. Show explored rooms and routes, the current location, blocked doors, uncertain passages, stairs, and known routes toward safety. Notes and unresolved discoveries provide reasons to revisit rooms.

**Map appearance (2026-10-17, #34):** the owner wants rougher paper and a map that feels drawn by the heroes, with no perfect visible grid. See [the parchment-map design and visual study](docs/hand-drawn-map-design.md): worn edges, charcoal room/corridor contours, sparse annotations and clear symbols. Keep actual connections, scale, discovery and facing reliable. Full map can carry more drawing detail; the corner map stays sparse. This is recorded design direction, not a live renderer change.

The current campaign follows one increasingly deep cave toward its deepest objective. New environments form layers of the same place, with the surface camp as the recurring refuge. The relic, completion conditions and final encounter remain undecided; the earlier multi-site route is retained below as a possible future direction.

*Implemented (#17):* every expedition ends one of three ways, followed by a results screen of what was **gained** (time, deepest floor, enemies overcome, encounters resolved, supplies found, strain eased) and **lost** (lamp oil burned, supplies used, retreats, health and strain changes, new injuries, heroes who didn't come back). **Returned:** taking the way up on floor 1 asks to leave the cave. **Wiped out:** the last hero falling, in or out of combat. **Reached the bottom:** on later expeditions, reaching the deepest point (where the others fell) asks whether to end there — a stand-in until the site's real objective is decided. After returning or reaching the bottom, **New expedition** goes back in from floor 1; the cave remembers its state, and a placeholder camp stop restores health, eases strain (−40) and resets hunger while injuries wait for the nurse. After a wipe, **Begin again** restarts the story until recruitment and the stash exist (#26, campsite).

Successive floors should become harder through stronger enemies, new behaviours, more demanding combinations, traps, and environmental hazards. Avoid relying solely on larger enemy health and damage values. Increased danger should be accompanied by rewards worth considering: equipment, treasure, knowledge, shortcuts, and access to deeper areas.

Allow moments of recovery within the overall decline. A defensible room or useful cache can make another floor seem possible. Descent should be a deliberate choice made with the party's condition and return route in mind.

Returning safely with useful gains should matter even when the bottom is not reached. Exact return-travel hazards, stair rules, and expedition persistence are unresolved.

## Floor junctions — owner layout direction, 2026-11-25 (#300)

**Status (2026-11-29):** built since this was written: the area network in `scripts/areas.gd` (2026-11-26) follows this map, with the Buried City added beyond the Black Reservoir. Lines below that call it "not implemented" are the original record.

Floors may have **two or more exits leading to distinct areas/floors**. Optional lairs and quest packages remain authored areas within a floor; floor junctions additionally branch the wider cave's travel network. This remains one connected cave with the surface camp as home.

The owner specified the following area connections, correcting the first junction to the **Damp Caves**, not the Abandoned Mines. **Cavern** replaces Goblin Outskirts and is retained to match the transition to the approved rest-area art. **Fungal Hollows** is Codex's working replacement for Fungal Caverns, chosen under the owner's request to distinguish that side area from Cavern.

```text
Abandoned Mines
  `-- Damp Caves
        |-- Cavern (formerly Goblin Outskirts)
        |     `-- Rest Area
        |           `-- Goblin Fortress
        |                 |-- Throne Room [quest boss lair]
        |                 |-- Jail [side route]
        |                 |     `-- Execution Halls [small, exceptionally difficult boss lair]
        |                 `-- Drowned Galleries
        |                       `-- Black Reservoir
        `-- Fungal Hollows [side route; formerly Fungal Caverns]
              `-- Grove [small, exceptionally difficult boss lair]
```

The **Rest Area** is the destination for a route the player and quartermaster establish from the surface camp. Reaching and securing it first makes that connection an earned expedition milestone. Exact travel costs, recovery and unlock tasks remain open; preserve underground-rest expedition continuity rather than assuming surface-camp rules.

Keep the following clear as the layout is developed: exceptional boss lairs have readable danger warnings and a chance to withdraw before commitment; side routes have distinct worthwhile rewards while essential progression supplies remain available elsewhere; the Throne Room quest boss does not gate the independent Drowned Galleries exit. Distinguish wet eroded rock in Damp Caves from dense fungal life in Fungal Hollows. Use area names as the primary map labels; depth/difficulty need not uniquely identify an area.

The connections above are design direction, **not implemented travel**. Exact branch length, return/rejoin behavior, exit placement, difficulty/rewards and floor numbering remain to be designed. Current gameplay still travels by depth +1/-1. Implementation needs distinct area identities and paired exit/arrival points, with saved exploration/state, procedural seeds, quests, map discovery and quartermaster/scout destinations. Areas at equal depth must remain distinct. Existing numeric theme bindings and asset paths have not been renamed.

## Story direction — decided 2026-10-19 (#122, #123)

**Scope:** the cave is the main setting. The next "site" is **deeper within the same cave**, and the story centres here rather than across many places. Other settings aren't ruled out for later. The aim is compelling gameplay, with room for characters to talk and explain the story and setting. This replaces the multi-site route in the next section for now.

**The setting is a mine (decided 2026-10-20).** A local town's miners worked the upper levels until they **broke through a wall into something older**. **Gas came first** and killed the shift. When it cleared, **monsters had come up**, and the goblins took the workings. The town's plight, and rumours of what lay beyond the breach, brought the king's investigation and the commander. The upper floors are the town's recent mine (the Old Workings), with older natural caverns and the buried city below. In the game's text, "the cave" becomes "the mine".

**The main goal is the relic.** It's a **plot device for now**: what it is (relic, temple or object) and why the king wants it stay open. The **goblin queen** and her fortress (#44) become a **side quest** on the way, no longer the cave's ending.

**Proposed flow** (direction, not yet built):
1. The hero wakes in the cave (the existing opening escape).
2. Outside, a **party of the king's forces is waiting**.
3. The **knight commander** (a major plot character) questions the hero: did they find the relic?
4. Dialogue choices, along the lines of "not yet" or "we were ambushed".
5. The commander grows **impatient**, which is **why more forces are mobilised** and the camp grows over time (#79).
6. **Major characters** appear through the maze and the camp and push the story along.
7. A **rival team**, the **dark elves**, hears the king's people are here for the relic and **want it too**.

**Dark elves:** **rivals first**. Towards the end the player may learn their real aim, perhaps stopping evil people from misusing the relic. This is still being thought through.

**The knight commander:** who he really is stays open. One inspiration is the knight commander in *Wizardry: Tale of the Forsaken Land*, who slowly turns antagonist and opens several subplots through the people close to him. The point is the kind of subplot one character can carry, not copying that story.

**Story hooks already recorded:** going back down to recover the fallen companions' bodies, and realising it was an **ambush**, not a routine clean-up (#107). Who caused the ambush (goblins, dark elves, or someone among the king's forces) is open.

**First story slice (decided 2026-10-20, [plan](docs/first-slice-plan.md)):**
- The commander scene follows the escape. Commander Edric Vael (working name) is stern but fair on the surface.
- *Those Left Behind* (floor 1 ambush site; the evidence is a route map marked in a stranger's hand and an odd goblin arrow).
- *Three Knocks* (a hidden trapped miner: rescue now or send a crew).
- An iron sample for the smith unlocks a camp-forged blade.
- The fortress's lower water gate is reachable without the queen and ends the slice. The queen becomes a side quest.
- Quests can't be missed in this slice.

**Slice 2 answers (owner, 2026-10-26; [plan for review](docs/story-slice-2-plan.md)):**
- **Updated 2026-12-02:** a sleeping god lies below; the relic is a connected instrument, potentially a living fragment. Regulated power, corrupted amplification and widespread connections drive the approved story; see [the working draft](docs/approved-relic-story.md). This supersedes the earlier relic-as-heart-or-egg identity.
- **Vael wants it for himself,** in the king's name; the king wants the breach closed.
- **The dark elves caused the ambush.** They're its **old keepers**, who kept it asleep and killed the vanguard to stop anyone reaching it: guilty, and perhaps right.
- **Below the fortress: the Drowned Galleries** (floors 5–6).
- **The campaign runs 12 floors** in six layers to a temple (#125).
- **The first vision is the living thing,** felt through old stonework.

**Visions and dreams (decided 2026-10-20):**
- Memories of the past and dream sequences play in a **cold blue tint**: the whole screen drains to blue, portraits included, with deep blue shadows, pale light, a soft vignette and a faint slow shimmer.
- It fades in and out, and with screen flashes off only the tint remains.
- Any conversation can be marked as a vision. Scripted sequences can switch the vision on and off for remembered places and dreams.
- A storytelling tool: no vision content has been written yet.

**Battle stage (decided 2026-10-20, #129):** every fight, the opening's included, happens on a near-black stage. Fog surges up from the floor as it starts and sinks back as it ends. Enemies draw above the darkness at fixed positions, so walls never clip them. With screen flashes off, it's a plain fade.

**Quests on every floor (#123):**
- **Visible quests** are given through conversations with NPCs at camp.
- **Hidden quests** are found by searching, possibly with no prompt. They're built as **packaged areas**: small hand-made pieces of the maze that the floor generator places only while their conditions (floor, day, story step) are active.
- Quest log, missable quests and rewards are open questions on #123.

**Expanded cave proposal (2026-10-19, #125):** [One cave, many depths](docs/cave-descent-and-quests.md) proposes twelve floors in six connected layers: early cave, goblin fortress, flooded galleries, fungal gardens, a buried city and a temple/finale. It includes 48 named activity concepts, camp-given and hidden quest packages, gathering tied to camp projects, earned routes and persistent story outcomes across daily regeneration. Floor count, names, activities, new materials and lore are proposals for review, not approved production scope or implemented systems. Start by testing one visible quest, one hidden package and one smith project within the built cave.

## Campaign progression and refuges — recorded 2026-10-16

*Superseded for now by [Story direction](#story-direction--decided-2026-10-19-122-123) (2026-10-19): the game stays at the cave, and deeper parts of it take the place of later sites. The multi-site route below is kept as a possible future direction.*

### Agreed direction

The campaign progresses through **dungeon + refuge combinations**, starting small and of low importance, then building toward a castle, a demon portal, or a similarly significant threat. The first site is **a cave paired with a campsite**. Completing a site allows the party to move to another location with its own dungeon and refuge.

Preserve two scales of progression:

- **Within a site:** prepare at its refuge, explore increasingly difficult depths, retreat to recover when necessary, and return to attempt its objective.
- **Between sites:** complete the current challenge and move onward to a more consequential destination, introducing different environments and threats.

This direction replaces the assumption that the whole campaign must take place in one dungeon. The initial cave-and-campsite loop should stand on its own before building later sites. Recording the wider campaign does not authorize implementing every destination now.

### Possible route, not a fixed content list

| Stage | Refuge | Dungeon | Possible emphasis |
| --- | --- | --- | --- |
| First site | Small campsite | Cave and abandoned workings | Learn exploration, resources, retreat, and recovery |
| Later site | Occupied chapel | Old crypt | Introduce unnatural threats and sealed passages |
| Later site | Expedition outpost | Ruined fortress | Longer expeditions and more demanding objectives |
| Late campaign | Encampment | Castle and its depths | Bring together the party's accumulated experience |
| Possible finale | Makeshift sanctuary | Demon portal or breach | A high-stakes final expedition |

Only cave + campsite is the initial site choice. The intermediate destinations, their order, and whether the castle/portal are one site or separate sites remain illustrative. Avoid committing to a full campaign asset list before testing the first site.

### Refuge purpose

Retreat has a destination: the current site's nearby refuge. It provides the setting for recovery, provisioning, party preparation, and reflection before another attempt. A campsite with other explorers is a useful initial concept; a town or more elaborate settlement is not required.

Suggested initial presentation: one campsite screen with a few selectable activities rather than a large walkable town or settlement-building system. Food and treatment should respect the established delayed recovery/rest rules; returning should not implicitly erase every injury or strain state.

**Campsite interaction direction (2026-10-16):** the owner wants little tents/activity areas that highlight and can be clicked or tapped to enter. See [the campsite design](docs/campsite-design.md) for the proposed clearing, five destinations (your tent, supplies, treatment, campfire, cave path), mouse/touch behaviour, and activity-view flow. The spatial interaction is the owner's direction; the service selection and detailed layout are proposals for review. This is a design study, not an implemented refuge or finalized recovery/economy rules.

**Recurring merchant (2026-10-16):** the owner requires a greedy merchant who follows the party from rest location to rest location, with a distinctive, memorable appearance that becomes increasingly obese and gross as the campaign progresses. The character design is approved; the original concept's middle figure is his starting build, initially with less gold/jewellery and increasing wealth location by location. He occupies the campsite's supply awning. See [the merchant design and revised progression concept](docs/merchant-design.md). Name, exact stage mapping, trading rules and any supernatural explanation remain proposals or open decisions.

**Decided 2026-10-17 (#40): the first campsite.**
- **Days:** the camp keeps a day counter. **Resting moves it forward one day.**
  - A **new day re-randomizes the cave** (new layouts, fresh enemies), and the merchant restocks.
  - Going back in without resting keeps the same cave.
- **Tent:**
  - **Rest** is safe and fully restores health and strain, at no supply cost.
  - The **stash** survives a party wipe.
- **Nurse:**
  - Treats lasting injuries, free until gold exists.
  - A treated hero is **out of play for a few days** by injury (e.g. limp 1, deep wound 2).
  - Treatment is optional; an injured hero may go back in untreated.
- **Merchant:** tops the pack up to the starting supplies once a day, free until gold exists (#42).
- **Smith:** shows his stock as coming soon.
- **Campfire:** waits for recruitment (#41).
- **Cave path:** leads to preparation.
- **No travel costs** between cave and camp.
- **Art:** the clearing starts as a placeholder; ChatGPT paints it later to fit the same six spots.
- **Ideas for later:** the king's forces arriving as the days pass (#80); paid scouts who map floor 1 (#81).
- *Implemented (first pass):*
  - After the results screen comes the **relief camp**: ChatGPT's clearing (#78) with the six places as large labelled targets that work with mouse, touch and keyboard (Escape goes back).
  - **Arriving heals nothing by itself.** The old automatic camp heal is gone; rest in your tent.
  - The tent's stash moves supplies and gear in and out. It is kept in memory only: party wipes still restart the game until recruits (#41) and saving (#45) exist.
  - The cave path summarizes the party and blocks the way down while no one is fit.
  - A new day re-seeds the cave, so floors are regenerated; going back without resting keeps the explored cave.

**Royal relief camp and art (owner, 2026-10-17, #78/#79):** the king is sending forces against the monsters and goblins, but something disrupted their arrival; they are reaching the area scattered and disorganized. The shortages and apprentice's makeshift tools follow from this. The cause remains open. [Campsite artwork](docs/campsite-art.md) supplies an empty clearing, six independent destination layers and separate merchant/apprentice/nurse portraits, ready to map to #40's six spots. Patched canvas and faded blue/ochre royal cloth are visual proposals; names and final heraldry remain open. The all-sites art review does not decide opening days or stock progression (#79/#80).

**Starting camp and arrivals (owner, 2026-10-18, #80):** your tent, recruitment fire and nurse's tent are established. The merchant caravan is visibly unloading; trading opens on the first expedition return **after the tutorial escape**. The apprentice smith arrives after the first night/rest at camp. These are independent triggers: resting before setting out brings the smith but leaves the merchant unloading. The cave path remains accessible as permanent terrain. New stories use this sequence; established saves retain their services. Existing starting supplies and emergency torches remain available; no new prices, waiting penalties or rest costs. [Arrival art, implementation and review](docs/camp-arrivals.md).

**Decided 2026-10-17 (#41): recruitment at the fire.**
- **Roles:**
  - **Warden:** protector; tough, good at Defend, draws attacks.
  - **Scout:** quick; acts early, hits more often, less health.
  - **Brawler:** damage; hits hard, less accurate, gets hurt more.
- **Each recruit** has a role, one **strength** and one **weakness**, shown before hiring. A personal fear comes later, with a fear system.
- **At the fire:** 2–3 candidates. Each new day one leaves and someone new arrives.
- **Cost:** free into empty slots until gold exists (#42).
- **Dismissing:** recruits can be dismissed at camp; Mara can't.
- **Full wipe:** the heroes and everything they carried are lost. The stash and the camp day remain, and play continues from the fire. Whether Mara can die in a wipe is decided later; for now she's treated like anyone else.
- **Portraits:** requested from ChatGPT (#82); role silhouettes until then.
- *Implemented:*
  - Recruit stats: Warden 24 health, defending takes a quarter of a blow; Scout 16 health, 85% to hit, acts early; Brawler 22 health, 3–5 damage, 65% to hit, takes +1 from every blow.
  - Traits: Sharp-eyed, Sturdy, Quick and Strong arm, against Clumsy, Frail, Slow and Weak grip (never on the same stat).
  - Heroes recovering with the nurse stay at camp while the others go down, and they survive a wipe.
  - After a wipe, the fallen and everything carried are gone; the camp, stash, day and anyone at camp remain.

**Decided 2026-10-17 (owner): torches first; the lantern is an upgrade.**
- The camp no longer hands out a lantern. Parties light the way with **torches**: the merchant's daily top-up gives 4, and one is lit automatically at the cave mouth if none is burning.
- When a torch burns out, the message says to light another from the pack.
- The **lantern** (brighter, so better accuracy and less strain, refilled with oil) becomes something to **buy once there's gold** (#42).
- The no-opening debug start still begins with a lantern.


**Decided 2026-10-18 (#42): gold.**
- **Earned from:**
  - coins in chests, packs and goblin stashes;
  - goblin purses (rats and spiders drop nothing);
  - treasure sold to the merchant;
  - posted contracts from the king's camp.
- **Spent on:**
  - merchant supplies (replacing the free daily top-up): torch 3g, ration 4g, dressing 4g, oil flask 6g, draught 12g, **lantern 40g**;
  - smith gear: knife 8g, club 10g, shield 16g, spear 18g, axe 24g, padded coat 28g, iron sword 40g.
  - Recruits and the nurse stay free for now.
- **Starting out:** the first camp visit after the opening gives the basic kit free, with **no starting gold**.
- **Selling:** gear sells back at 30%; treasure sells at its listed value.
- **Wipe:** carried gold is lost; gold in the tent stash is kept.
- **Contracts, treasure values and armour rules** are proposals on #42, to settle while building.
- *Implemented:*
  - **Gold sources:** an abandoned pack can hold 5g and a silver trinket; a goblin stash 10g, or a coin purse and ore; the old campsite 4g. A new depth-1 event, **Old workings**, yields copper ore (3g each) or 3g.
  - **Goblin purses:** 2–6g each.
  - **Contracts:** one a day, on the cave path's trail post (3 goblins 15g, 3 spiders 8g, 4 rats 5g), paid on arrival at camp.
  - **Treasure:** copper ore 3g, silver trinket 6g, old coin purse 10g. It can't be used, only sold.
  - **The merchant** sells supplies (oil only to lantern owners) and the 40g lantern, which switches the party to it. He buys treasure and gear (30%).
  - **The smith** sells: plain knife 1–3 +10% (8g), wooden club 2–4 (10g), simple spear 2–5 (18g), woodcutter's axe 3–5 −10% (24g), iron sword now 3–5 +5% (40g). The shield and padded coat wait for armour rules.
  - **Stash gold:** the stash stores and returns gold.
  - **A party with no light and no money** gets two torches on account, once a day, so it's never stuck.
  - **Gold shows** in the Pack, at the top of the camp, and on the results screen.
- *Treasure (ChatGPT's art #90/#91, 2026-10-18):* 16 valuables with icons, sold at their value.
  - **From floor 1:** amethyst 5g, fine cloth 6g, silver leaf brooch 6g, military medal 7g, silver locket 8g, garnet 8g.
  - **From floor 2:** amber pendant 9g, spice pouch 9g, silver goblet 10g, old coin purse 10g, gold signet ring 12g, gold nuggets 12g.
  - **From floor 3:** silver ingot 14g, emerald 15g, reliquary 16g, pearl necklace 18g.
  - Copper ore (3g) has no icon yet.
  - Events can give random valuables fit for the floor (`EventOutcome.treasure`). An abandoned pack holds one; a goblin stash two, plus ore. Old workings can turn up gold nuggets.
  - The opening's chest now uses ChatGPT's chest art: closed, then empty once looted.

**Saving (#45, owner 2026-10-18): save and exit any time; autosave on floor changes and on returning to camp.**
- *Built:* one save slot. The game saves:
  - on every floor change;
  - on arriving at camp, and after camp changes (buying, hiring, resting);
  - from **Save & exit** in the Pack and at camp;
  - when the window closes or a phone sends the app to the background.
- **The title** offers **Continue**; a new game replaces the save.
- **Interrupted moments:** a fight or room event cut off by quitting happens again on Continue. The enemies come back at full strength, while the party keeps its current health.
- **A wipe** is saved straight away as its aftermath, so quitting can't undo it.
- **During the opening** only a marker is kept: Continue restarts the escape in the same maze.

**Decided 2026-11-11:** The Goblin King is the next direction for the floor-four boss, replacing the Queen in the optional fortress encounter. See the [fortress goblin concept sheet](art/concepts/fortress-goblins-v1/README.md) for the King, shield guard and archer. The implementation described below still uses the Queen.

**Decided 2026-10-18 (#44): the cave's objective is the goblin fortress and its queen.** *Changed 2026-10-19 (#122): the relic is now the main goal, and the queen is a side quest on the way. The built fortress and queen fight below stay as they are. Her victory is reworded as a big but not final moment (#157, 2026-10-25).*
- **Floors:** 1–2 are natural cave; **3 is the fortress outskirts** (palisades, watch posts, goblin marks, war drums); **4 is the fortress**, with the queen's hall.
- **The gate:** a barred gate on floor 4, held by its guards. Once broken it **stays broken**, even as the cave shifts daily.
- **The queen:**
  - She fights behind a **front row of guards** and calls more.
  - She has **phases** (enraged below half health).
  - Her signature cleaver attack is **decided by the coin** (#77).
- **No retreat** from her fight, with a warning before entering the hall.
- **New enemies:** a **goblin archer** (back row, reaches the back row) and a **goblin guard** (shield wall), with more possible after ChatGPT's research (#97).
- **Signposting:** rumours at camp, and signs in the cave (marks, drums, trophies).
- **Victory:** ~~the site is cleared~~ a side quest done (The Queen's Claim, #157): a big moment with a story beat and a bounty at camp, then the way down continues. The cave stays explorable.
- **Proposed numbers** are on #44. **Art** is requested in #99.
- *Built (2026-10-18), placeholder art:*
  - **Four floors.**
    - Floor 3 says goblin marks and drums on arrival, and its rooms carry crude stakes and bone piles.
    - Floor 4 uses its own fortress theme (`themes/fortress.tres`).
    - Its farthest room becomes the **queen's hall**, every way in barred by a gate (`scripts/fortress.gd`).
  - **The gate:**
    - Walking into it offers the fight: two guards and an archer.
    - Winning breaks it for good (`gate_broken`). Every later layout leaves the hall's ways open.
  - **The hall:**
    - Stepping in warns "no turning back". Declining steps back out.
    - Going in starts the queen fight with **Retreat disabled**: the queen at the back and two guards in front.
  - **The queen** (32 health, 3–6 damage):
    - She calls one more guard, screeches (+15 strain for everyone), and raises her cleaver: **the coin decides**, heads it misses, tails it hits double and injures.
    - Below half health she's **enraged**: she steps to the front, does +2 damage, and swings the cleaver more.
  - **Guards** (12 health) form a **shield wall**: while one stands in front, goblins behind take half damage. They sometimes brace (shield up).
  - **Archers** (8 health) stand at the back and reach the back row.
  - **Floor 4 groups** mix guards, archers and goblins.
  - **Victory:**
    - "The goblin queen is dead" screen, with the full victory illustration. **Decided 2026-10-25 (#157):** it stays a big moment but isn't final. The text ends by pointing deeper ("the way down continues"), worded for whether the lower water gate has been seen yet.
    - Contracts stop, and a **50g bounty** is paid at camp. Commander Vael only asks about the way down.
    - The hall stays empty, and exploring goes on.
  - **Camp rumours** at the fire and the cave path track progress. After the gate breaks or the queen dies, they turn towards the way down rather than treating her as the last thing left.
  - **Simulated** (`tools/balance_sim.gd`, simple play): a fresh party of three beats the queen 92% of the time in about 11 rounds, losing about 36 of 66 health. The gate fight costs about 16.
  - The old "end the expedition at the bottom" stand-in is gone.

**Decided and built 2026-10-18:**
- **Main heroes fall unconscious, not dead (#83).**
  - Mara is a main hero. At 0 health she's carried: she can't act, but stays in the party.
  - A draught goes to her first, and a rest brings her round.
  - In a full wipe the recruits are lost and she wakes at camp with 1 health and a deep wound.
  - The rule lives in `Companion.is_unconscious()` / main.gd `_main_heroes_wake_at_camp()`, so a permanent-loss rule can replace it.
- **The scouts' routes (#79; revised by the owner 2026-10-20):** a floor's route opens after **two expeditions reach that floor**. Floors 2, 3 and 4 each have their own route, and the deeper the floor, the higher the price: **20g, 35g and 50g a trip**. These are first guesses, to tune by playtest.
  - Reaching a deeper floor counts toward every route above it.
  - The cave path lists each open route and shows progress toward the next one.
  - This replaces the single floor-2 route at 40g, which the playtest bot never found worth buying (balance proposal 7).
- **Room contents (#46):** enemies **ambush** and aren't shown.
  - Chests, objects and rest spots stand in their rooms. An unresolved trap shows once spotted (#94: keen eyes, Trap sense, a boon, or the light); resolved remains are visible to everyone.
  - The goblin stash opens its cairn, the abandoned pack has a searched variant, and the strongbox has its own closed/opened iron-box art.
  - Every current room event has art. [Resolved-state props](docs/room-prop-states.md) distinguish spent workings, idol niche, pool, rest spots, traps and the iron strongbox; state survives revisiting and saving. Stone/fortress stairs use dedicated artwork; cave roots/pit and opening daylight keep their existing look.
- **Settings (#52):** master, music and effects volume (separate audio buses), fullscreen on computers, screen flashes on/off, and text size (Normal / Large / Larger, scaling the whole interface).
  - Saved to `user://settings.cfg`.
  - Reachable from the title, the Pack and the camp.

**Decided 2026-10-18 (#95): choosing a starting hero.**
- **The choice:** three main heroes. **Mara** (now the **rogue**), **Corin** (a crude, quick-tempered soldier of the king's vanguard, the **brawler**) and a new **healer**.
- **The opening:** all three share the escape, each in their own voice, portrait, starting weapon and one-line backstory.
- **Unpicked heroes** don't exist in that game.
- **Proposed main-hero traits** (on #95): Mara's **Keen eyes** (traps show), Corin's **Grudge** (+1 damage against goblins), the healer's **Field medic** (healing items heal more; one dressing-free binding per expedition).
- **Portraits** are requested in #103.
- *Built (2026-10-18):*
  - **New game asks "Who wakes in the dark?"** Each hero's card shows a portrait, role, one-line backstory and trait. The chosen hero starts alone; the others don't exist in that game.
  - **Mara, the rogue:** 80% to hit, acts early, a sling when unarmed. **Keen eyes:** traps show in their rooms.
  - **Corin, the brawler:** 26 health, starts with a broken short sword. **Grudge:** +1 damage against goblins. Crude, angry lines.
  - **Sister Alwen, the healer:** 18 health, starts with a cracked walking staff. **Field medic:** healing items heal half again as much, and once a trip she binds an injury without a dressing (a button in the Pack).
  - **The opening** starts each at half health, with their own lines, and the drop step names their broken weapon. Hints use each hero's pronouns.
  - Corin and Alwen use recruit faces as placeholders until #103.

**Decided 2026-10-18 (#47, #93, from ChatGPT's research #97, `docs/stats-monsters-xp-research.md`):**
- **Attributes:** Strength, Dexterity, Vitality and Resolve (Wits later).
- **Levels 1–4** for the cave: XP 80 / 220 / 440; talents at 2 and 4, +1 attribute at 3, +2 health per level, chosen at camp.
- **XP:** full awards for every active hero; a **per-floor campaign limit** on fight XP, plus one-off awards for the gate, the queen and clearing the cave.
- **Recruits** arrive one level behind, with catch-up XP.
- **Main heroes** keep their traits, with stat profiles: Mara Dexterity, Corin Strength/Vitality, Alwen Resolve.
- **First new monsters:** great rat, webspinner, goblin drummer.
- **Armour:** one body slot. Padded coat −1 (28g) and leather jerkin −2 with −2 initiative (48g).
- *Built (2026-10-18):*
  - **Derived numbers:** maximum health = 12 + 4×Vitality + role/personal offsets + 2 per level. Accuracy is a role base + 4% per Dexterity above 2. Speed is a role base + 2 per Dexterity above 2.
    - Strength adds to force weapons and fists (a light knife ignores a weak arm; a sling ignores Strength).
    - Resolve scales strain *gains* only.
    - Calibrated so every role and hero keeps today's level-1 numbers. The same sword is now 4–6 for Corin but 2–4 for Mara.
  - **XP:** 4 per threat point (rat 1, spider 2, great rat 2, goblin/archer/webspinner 3, guard/drummer 4). Per-floor limits are 60/80/110/90. The gate gives 40 and the queen 80+40, outside those limits.
    - Level-ups are chosen in the tent (**Training**). Cards show the level and a "+" when ready.
    - Recruits join one level below the best hero and double-earn until they catch up.
  - **Talents** (two to choose from at levels 2 and 4, by role):
    - Warden: Bulwark or Stalwart, then Iron hide or Steel nerves.
    - Scout: Sharp ears or Quick hands, then Slip past or Trap sense. (Owner playtest, 2026-10-25: hearing fights first is a Scout skill to unlock, not something everyone has early on.)
    - Rogue: Deadeye or Quick hands, then Slip the web or Opening shot.
    - Brawler: Heavy hands or Thick skull, then Berserker or Unbreakable.
    - Healer: Steady hands or Steel nerves, then Triage or Herbalist.
  - **Armour:** a body slot in the Pack (compared before and after). The smith sells the padded coat (−1) and the leather jerkin (−2, 2 slower). Armour applies after guarding, minimum 1.
  - **New monsters** (tinted/scaled placeholders):
    - great rat: rushes for +2, then catches its breath; floors 1–2;
    - webspinner: back row, webs 60% of the time, no venom; floors 2–3;
    - goblin drummer: back row, its beat gives the others +1 on their next hit; floors 3–4.
  - **Balance:** with Mara's lower Strength, a fresh level-1 party beats the queen 87% of the time in simulation; levels and armour lift that.

The suggested retreat flow is to return through the dungeon to its entrance before reaching camp, with discovered shortcuts potentially easing later returns. Travel costs, escape exceptions, refuge services, recovery timing, and prices still need design decisions. Rest spots inside the dungeon remain distinct from the outside refuge.

**Cave-camp staff and equipment (2026-10-16):** the owner wants a blacksmith sent from a nearby village and a nurse for the cave area. The smith is an apprentice, explaining the limited selection of quality items; the starting location should offer very basic equipment. The [updated campsite design](docs/campsite-design.md) proposes a sixth clickable smith area and places the nurse in the treatment tent. Exact stock, repair/crafting mechanics, NPC identities and later-site availability remain open. The original five-area interaction study predates this addition.

### Continuity and escalation proposals

**Decided 2026-10-17 (#26):** items stored at camp survive a full party wipe. The current expedition ends, and the player continues the same campaign with new recruits, recruited at the campfire. The tent provides the stash and party preparation. What happens to carried/equipped items, recruitment costs/availability, cross-site stash access and other campaign/dungeon state remains open; this decision does not reset the campaign or imply automatic resurrection. See [the campsite flow](docs/campsite-design.md).

Keeping companions, scars, equipment, relationships, and important discoveries across sites would give the campaign emotional continuity: the people approaching the castle are the ones who began at the cave campfire. This is a preferred design proposal, not a finalized save/persistence or permanent-death rule.

Escalation should introduce new hazards, tactics, and preparation needs as well as stronger enemies. An initially local problem could reveal evidence of a larger threat, providing a reason to travel onward; the specific story is open.

Open campaign questions: what counts as completing a site, whether old sites remain accessible, whether moving on is reversible, how revisits affect procedural layouts and cleared encounters, and what carries forward between sites and expeditions.

## Companions and strain

**Decided 2026-10-17 (#8):** the game starts with **one hero**. Their companions were killed in the dungeon and they need to make it out. The party has **three hero slots**; the others fill later (e.g. campfire recruitment, #26). Party state carries between floors, and any effect with a duration (such as healing over time) is completed in full when the party changes floor.

Each companion has a distinct role, personality, vulnerability, and reason to enter the dungeon. Portrait cards communicate physical and emotional condition.

**Exploring perks by role — owner decision 2026-10-25 (#101):** each role brings something to an expedition beyond fighting. The perks are built in, not chosen, and show on the recruit's card.
- **Brawler — Strong back:** +2 pack slots, and heaves rubble out of a blocked passage without a spade or pick (the same time a tool takes).
- **Warden — Steady presence:** while a Warden stands, everyone's nerves fray 15% slower.
- **Scout:** its own talents (Sharp ears, Slip past, Trap sense).
- **Fixer (new recruit role) — Eye for value:** treasure sells for 25% more, there's 10% off at the merchant, and one more recruit waits by the fire.
  - Weak in a fight: low damage, and a sling from the back row.
  - Placeholder silhouette until its portraits arrive (#163).
- **The bot** can recruit a Fixer like any other role. Corin, as a Brawler, also gets the +2 slots.

**Camp screens without scrolling (owner, 2026-10-25):**
- **Your tent:** one short training line per hero (level-up choices when one is ready), then **Rest** with a single line about what it does. There's no day count, because the day shows on the main screen. A **Store** button opens the stash: the stash on the left, the pack on the right, on the same Field kit view as the merchant. One tap moves one item, or all the gold.
- **Quartermaster at the mine path (#296):** Garran's Supplies / Routes / Talk desk shows the current quest brief, who can go and who stays with the nurse, the standing allowance and its permanent upgrades, and scout-route progress/prices. Choosing a route opens preparation without spending; the fee is paid once on Enter, with Back returning free. Existing costs, allowance rules and scout unlocks remain.
- **The campfire** now holds the quest list (briefs and floors), the king's contract, and every "Talk to…" prompt. The news marker shows there, for the moment.
  - It fits without scrolling too. The quest lines are in small print, and the camp's chatter shows only when nothing else is waiting. The recruits are compact cards side by side (four fit, with a Fixer in the party): face, name, role, health and damage, the role's perk, strength and weakness in a word each, and **Invite**. Their personality and full details are on hover. The party sits on one line, with **Dismiss** beside each recruit.

**After the first iPad playtest (owner, 2026-10-25):**
- **Free torches:** every return to camp tops the party up to 3 torches for free. Gold was too scarce to keep buying them, and that blocked progress past floor 2. More torches and the lantern still cost gold. The results screen says so.
- **Banter:** now and then, at most once every 30 steps, a hero voices the party's most pressing need: failing light, hunger, frayed nerves, then a wound. Each of the six voices has its own lines.
- **Right-click** an item in the pack to use it, or to put gear on or take it off, without opening its actions.
- **With light,** the map reveals one more tile around the party, past open neighbours only, never through rock.
- **The ? button** has a gold edge, and the tutorial's gold ring circles it while a monster's first-sight tip is up.
- **Tips name nothing early:** a tip must not name creatures the player hasn't met (the Flare tip had named the lamp-eater).

**Reading a hero's condition (#64, 2026-10-25):**
- **Icons:** the cards already show nerves, hunger, injuries and boons as icons. Each icon says what it does and what helps, but only on hover.
- **Tap a card:** tapping or clicking a hero's card reads all of that hero's conditions out in words, across the top of the screen. This gives touch players the same route as hover.
- **First-time tips:** the first time nerves fray, hunger sets in, an injury lands or the light starts failing, a tip explains what it does and what helps.
- **Messages:** a long message wraps and stays up long enough to read.

**Personality/fear ideas recorded 2026-10-17 (#27):** explore lawful, neutral and lawless outlooks alongside individual values/boundaries; useful mixed-party synergies with disagreements and pair trust; fear as readable temporary strain; and modest class-bounded recruit variation (initially one strength, weakness and particular fear). See [the discussion notes](docs/hero-personality-and-fear.md) for examples, neutral-party trade-offs and open rules. These are proposals to develop, not implemented mechanics or finalized numerical balance. Courage can use the proposed Resolve attribute rather than a duplicate stat; the lone-survivor opening remains unchanged.

*Implementation:* heroes are `Companion` resources in `data/companions/` (name, role, motive, personality, vulnerability, portrait, health, effects over time). The placeholder starting survivor is **Mara**, the guide from the portrait concepts, starting wounded (14/20). One step = one unit of time.

**Decided 2026-10-17 (#8): the survivor starts on the deepest floor, where the companions died, and must climb out to the campsite.** On the deepest floor the generator puts the survivor's start in the room farthest from the way up (where the way down would be on other floors); the game opens there with "Your companions lie still. Find the way out." Reaching the way up on the first floor leads out toward camp (the campsite itself is #17/#18). **Decided 2026-10-17 (#30):** the companions' **bodies are in the starting room**; Mara is **hurt, confused and panicking** to leave. The escape is **brief — shorter than three full floors** — and doubles as a **tutorial** introducing the controls, setting and character.

**Refined 2026-10-17 (#30):** the escape is **one hand-built stretch of winding hallways**, separate from the main cave. There is **no map** during it, so the hallways need not fit together geometrically — a turn may lead somewhere that would overlap on a real map, but it plays as one continuous run. **Mara starts bleeding**: she loses health periodically as she walks (untreatable in the opening) and in **2–3 brief fights**, a rat first to teach combat. **When her health is low enough, the daylight exit appears**; she **cannot die** in the opening. About **3–5 minutes**. She is **Panicking without random bolting**, and **short just-in-time hints** teach the controls. Later expeditions explore the generated cave from the top.

*Implemented (#30), tuned by simulation:* `scripts/opening_generator.gd` builds the bodies room and a single long winding one-tile hallway (about 180–225 tiles, far more than needed) with two webs and three fights. Mara starts Panicking (80 strain) at 14/20 and faces down the room toward the way out, ChatGPT's two fallen companions in view. She bleeds 1 health every 12 time and fights a **starved rat, another starved rat and a small spider** (gentler tutorial versions). Daylight appears 4 tiles ahead once she is at **3 health or less and has fought at least twice**; her health can't drop below 2. Simulated: about 33–42 steps and 2–3 fights. No minimap or map; hints show for moving, turning, the web, the first fight and the Pack, worded for keyboard or touch. Leaving shows the results ("You stagger out into the daylight, alone."); the next expedition enters the generated cave at floor 1.

**Revised after the first playtest (#56, owner 2026-10-17):** about **5 minutes**, always **3 fights**. Mara wakes looking at the floor; the view lifts as her eyes open and close a few times, revealing the bodies before the line about them. She starts **bloodied and dirty but not panicking** — **panic sets in after fight 2**, with a hint explaining it (she hits less often and less hard; light, food and rest calm her). Movement is slower in the opening, and tearing through a web is a slower push. The hallway became a **maze full of left / straight / right choices, dead ends and loops** (lost, against the clock), with a web across the bodies room's doorway. **Fights come after distance walked** (steps 20, 44 and 68), so no branch avoids them; daylight opens a few steps ahead once all three are won and she's at 3 health or less (or after 130 steps regardless). Leaving shows **"Barely survived"** and leads to camp; later this screen will show gold retrieved and enemies slain. Simulated: about 75 steps; fights 1–2 about 2–3 rounds, fight 3 (now panicking) about 7 — fight length overall is for the combat discussion (#60).

**Hero dialogue (#57):** heroes speak in a small box above the portrait cards while their portrait talks. Lines come from a per-hero library (`data/dialogue/*.tres`) by situation — waking, the bodies, bleeding, finding the exit, being lost, webs, fights, being hurt, panic, darkness, daylight — picked at random without repeating the last line, with a short cooldown. In the opening Mara remarks that she's bleeding early on and later that she needs to find the exit.

**Torch tutorial (#58, #59, owner 2026-10-17):** the opening has **no lantern** - a dying **fire** lights the bodies room, and torches are Mara's only light until camp. She starts holding a **broken knife**. **Searching the bodies** (walk onto each) gives **two torches** and her companion's **iron sword**. Hints then walk her through the Pack: **equip the sword**, **drop the broken knife** (dropping destroys an item), and **light a torch**. Until a torch is lit she **won't leave the room** ("It's too dark..."). A torch burns about 58 time (50 until 2026-10-25), so the first one **burns out between fights 2 and 3** and she lights the spare. In **fight 3 the spider strikes first** (and may poison her) and a hint offers **Item > Throw torch**: the spider flees the flames, but it was her last torch - **darkness brings panic**, explained by a hint. Daylight opens soon after (10 steps after the last fight, or once she's weak). At camp she gets a **lantern**; the torch is put out.

*Systems added:* weapons as `Equipment` resources (`data/gear/`; a hero's attack comes from their weapon), carried gear with Equip/Drop in the Pack; the party's light can be the lantern, a held torch (burns down, `Supplies.Source`) or nothing; torches are a supply (`data/items/torch.tres`) lit from the Pack; **Throw torch** in combat makes the target flee and uses up the held torch.

**Revised after the second playtest (#69, owner 2026-10-17):**
- **Waking:** a slightly slower wake-up, and she keeps blinking for a few seconds after she's up.
- **Start:** Mara is at **10/20**, **bleeding** (a red-drop icon on her card) with blood and dirt on her portrait, and carries **nothing**. She's restocked at camp. Only her card shows: no empty slots during the escape.
- **Solid props:** the bodies, the fire and chests are **solid**. Face one and walk into it to search or open it.
- **Tutorial cards:** hints are **centred cards**:
  - movement cards wait for the move;
  - Pack steps hold her still until the Pack is open ("Press I...") and then say what to do there;
  - explanations (bleeding, the first fight, panic, the forced throw) **pause** until "Got it" (or Enter).
  - While the Pack, a chest or a fight is open, the card moves aside.
- **Pacing:** a first stretch of maze is free to explore, closed off by a **second web**. The fights start 6 steps past it.
- **Chest:** after fight 1 a **chest** appears: in a niche cut beside her if the wall allows, otherwise in the nearest dead end ahead. A card explains it when she sees it. Its window sits next to the Pack:
  - **drag** an item across, **tap** it, or use the **take-all icon**;
  - it holds a **restorative draught** (her first healing) and a dressing;
  - a card then has her drink the draught.
- **Torch:** it no longer burns down in the opening. Instead, a few steps after fight 2 she **trips** (the view lurches down), the torch dies, and she must light the spare before she'll move.
- **Spider:** fight 3's spider **can't be beaten by attacking**. Blows glance off (0–1 damage), it never falls and shows no health, and it bites her repeatedly.
  - After her first swing a card teaches **Item > Throw torch**.
  - If she's at **4 health or less** without throwing, the game pauses and **only the throw is allowed**.
  - That was her last torch, so panic follows.
- **Daylight:** when it opens, every side passage off the path to it is **walled up**, so it can't be avoided.
- **Mara:** new lines for exploring, the second web, the chest, tripping, glancing blows, the forced throw and the fire, plus more for the existing moments.
- **Bleeding feedback (#71):** every point lost to bleeding flashes **red at the screen edges** and plays a **heartbeat**.
  - The weaker she is, the stronger the flash and the faster the heartbeat (not louder).
  - Below half health the edges stay **darker** between ticks, closing in.
  - Both stop when bleeding stops. `Main.screen_flashes` turns the flash off, for Settings (#52).
- **Art requests for ChatGPT:** a broken knife icon, broken armour (an armour slot is for later), and a chest; the chest is a plain box for now.

**Decided 2026-10-17 (#11): injuries.** Two to start, both liked by the owner: a **deep wound** (lowers maximum health) and a **limp** (each step costs extra time). An injury can only be **temporarily** eased in the field (e.g. a dressing) and is **properly treated at camp**.

*Implemented (#11):* `Injury` resources in `data/injuries/` — deep wound (max health −5) and limp (+1 time per step; the party moves at the slowest hero's pace). A clean dressing (3 time, survivor starts with 2) binds one injury so it stops hindering until camp; `Companion.treat_injuries()` is the camp treatment for the nurse to call later. Traps currently hurt (3) and have a 50% chance of a random injury, as a placeholder until #16. Injuries show as icons on the card (white band when dressed), in the Pack screen, and can drive portrait overlays (`blood`, `bandage`) once that art exists.

**Decided 2026-10-17 (#12): strain** rises from **time, darkness, lost health, injury and hunger**, and high strain causes **panicking and lost effectiveness**.

*Implemented (#12), numbers to tune in `scripts/strain.gd`:* strain 0–100 per hero, in four states — Steady (<25), Uneasy, Shaken (50+), Panicking (75+) — with effectiveness 100/90/75/60% for combat to use (#14). Per time unit it rises a little from time, more in a dim or dark lantern, with missing health, with each hindering injury, and when hungry (80+ time since eating) or starving (160+); a bright lantern eases it. Damage (+1.5 per health lost) and new injuries (+10) spike it; eating (−5) and resting (−20) relieve it. Panicking heroes sometimes bolt in a random direction instead of the step asked for (8% per step; 15% until 2026-11-22, 12% until 2026-11-23). The card shows a strain bar, a border that warms from neutral to red, a darker portrait, the `pallor` overlay from Shaken, and a tremor when Panicking; messages announce state changes. Mara starts Shaken (55) and not yet fed (hunger 60). Fear/Resolve (docs/hero-personality-and-fear.md) can plug into these rules later.

Strain should affect decisions and behaviour, rather than exist only as a number. Possible reactions include hesitation, requests to retreat, recklessness, and disagreement. Personal motives can make a particular discovery especially tempting to one person.

Trust, promises, and unequal sacrifices are possible ways to deepen this system, not yet mandatory features. Serious refusals or loss of control should have readable warning signs and opportunities for the player to respond.

Health and injuries carry beyond a battle. Stress, disease, and enduring quirks are candidate systems; avoid implementing all of them before the basic loop is proven. Close calls and lasting consequences should create attachment through play.

## Combat

Combat is turn-based. The room view becomes the battlefield while heroes remain represented by their portrait cards. Positioning, protection, and cooperation matter, and injuries or strain affect available tactics.

**Presentation study (#13, #31):** [desktop](art/expedition-v1/combat-desktop.png) and [landscape phone](art/expedition-v1/combat-phone.png) show enemies in the first-person cave with three portrait slots along the bottom and Attack / Defend / Item actions. These are static layout studies, not implemented combat or approved encounter balance; see [the art handoff](art/expedition-v1/README.md).

Exploration knowledge can provide an advantage or help avoid an unnecessary fight. Fighting should offer worthwhile gains while carrying lasting costs.

Possible objectives include defeating an enemy, protecting a companion, recovering an object, or holding a threat back while clearing an exit. Retreat should involve a meaningful decision; its exact mechanics remain open.

**Decided 2026-10-17 (#14, #15):** a hero's turn offers **attack, defend, or use an item**; a **magic system comes later**. Retreat is not decided — the owner's idea is that retreating moves the party to a random nearby spot at a cost of time and light. The cave's first enemies are **rats, spiders and goblins**, with room for more ideas.

*Implemented (#14), numbers to tune:* stepping onto an encounter starts a fight with the enemies standing ahead in the first-person view (ChatGPT's cave-v1 sprites), laid out as in the #13 study. Everyone acts in initiative order (ties go to the party); each round costs 1 time, so the lantern burns and strain builds. **Attack** hits on the hero's accuracy × strain effectiveness, plus a light bonus (bright +10%, dim −10%, out −25%; enemies see in the dark) — the lantern is a real advantage. **Defend** halves damage until the hero's next turn and draws enemy attacks, so a defender protects the others. **Item** offers only items marked usable in combat (the oil flask; food and healing stay outside combat). **Retreat** trials the owner's idea: the party flees 3–6 steps to a random spot, losing 6 time; the enemies stay, at full strength. Damage, strain and injuries (5% per hit from rats/spiders, 12% from goblins) carry back into exploration. Encounters never field more enemies than the party has heroes. **A fight fills its room** (owner, after playtesting the first build): entering any part of that room starts it, so fights can't be stepped around by accident; the survivor's opening room is kept empty, and retreat always lands outside the fight's room. Doorway warnings and visible enemies were considered and set aside for now. Falling offers a restart until #17's endings.

*Enemy tactics (#15):* each enemy introduces itself with a hint when a fight starts.
- **Rat — darting:** goes for the weakest hero (a defender still covers them); when below half health it may flee (40%), and a fight where every enemy fled is won.
- **Spider — webs and venom:** opens by webbing someone (their next action −25% to hit); its bite poisons for 1 damage at the start of the victim's next two turns (a new bite refreshes, never stacks); it drops from above, so defending doesn't draw it.
- **Goblin — cunning:** flanks whoever isn't defending; when at half health or less it may raise a shield (40%), halving damage until its next turn.

Deeper floors mix them (depth 1 mostly single rats; depth 3 pairs and trios like goblin + spider + rat), never more enemies than heroes. Simulated lone Mara at her start: rat 98% win, spider 74%, goblin 79%. A healthy party of three wins everything for now, losing ~2 / 3 / 5 health per fight on depths 1 / 2 / 3 — tune once recruits and equipment exist. More enemy ideas welcome (owner); candidates: a bat swarm that buffets the lantern (burns oil), a blind cave crawler that hunts by sound, spore-releasing mould that raises strain.

**Decided 2026-10-17 (#60): making fights strategic.**
- **Enemy intentions:** each enemy shows its **next action, but not its target**. For example, *winding up a heavy blow*, *spinning a web*, *raising a shield*.
- **Shorter fights, with length by enemy:** quick skirmishes for small creatures, longer fights for tougher ones. Damage rises on both sides, so each fight costs something.
  - Proposed: rat 1–2 rounds, spider 2–3, goblin 3–5.
  - Every enemy has at least one intention worth reacting to; for example, Defend halves a goblin's heavy blow.
- *Implemented (first pass):*
  - Every enemy plans its next move and shows it under its name, as an action without a target: rat *lunging* / *darting back*, spider *spinning a web* / *poised to bite*, goblin *swinging* / *winding up a heavy blow* / *raising a shield*.
  - A heavy blow hits double, but **Defend turns it aside completely**; a goblin never winds up twice in a row.
  - Retuned: rat 4 health (1–3 damage), spider 6 (0.75 accuracy), goblin 10 (2–4).
  - Simulated lone Mara with the iron sword: rat about 2 rounds / 2.6 health lost; spider about 3 / 2.4; goblin about 4 / 7.7 when only attacking, about 5 / 6.1 when defending against heavy blows.
  - The first-fight card explains intentions.
- **Positioning:** heroes and enemies get **front and back rows** once recruits exist (#72). Front takes most melee and blocks melee reach to the back; some attackers reach past. Moving costs a turn.
- **Later:**
  - deciding before a fight, such as sneaking past or striking first (#73);
  - **light as a weapon** stays an idea (#74);
  - the opening's torch throw is unchanged.

*Coin flip (#77, built 2026-10-18; owner: one coin, rare high-stakes moments, odds bent by traits or trinkets, no turning down):*
- The coin shows what heads (always the good side) and tails mean, and the odds. The player presses **Flip**, watches it spin and land, then continues. Once it's up there's no backing out.
- **Rigged strongbox** (floors 2+, rare): heads gives 15 gold and a valuable; tails, a spring-needle (−4 health, strain) and nothing inside.
- **Goblin killing blow:** a rare new intention (about 10% of goblin turns), *lining up a killing blow*.
  - Heads, it misses. Tails, it hits for double its maximum, past any guard, and leaves an injury.
  - Defending the target adds 20% to heads.
- **Luck:** the recruit strength **Lucky** adds 10% to heads (the party's luckiest counts). Heads is capped at 85%.
- **Art:** the coin is drawn (crown and skull) and the sound is a placeholder until there's art (#96).

*Rows (#72, built 2026-10-18):*
- **Each hero has a row,** kept between fights:
  - **front** takes melee and shields the back;
  - **back** is safe from melee, but attacks only with **reach**: a Scout's sling, or the simple spear.
  - Scouts start at the back; everyone else at the front.
  - **Move** swaps rows and costs the turn.
- **Enemies:** spiders hang back (melee reaches them only once the front enemies are down) and drop on anyone, back row included. Rats and goblins stand in front and reach only the front row.
- **A row standing alone** counts as the front, so a lone hero or a lone enemy always fights normally.
- **On screen:** cards show "front"/"back" when there's company. Back-row enemy tags say [back], and out-of-reach enemies are dimmed with Attack disabled.

*Full-party balance (#49, 2026-10-18):*
- **Group size:** parties meet groups close to their size (at least heroes − 1, never more than heroes standing). A full party may meet one extra enemy on floor 3.
- **Bigger groups by floor:**
  - floor 1 adds rat + spider and three rats;
  - floor 2 adds spider pairs, goblin + spider and mixed trios;
  - floor 3 adds goblin pairs, goblin + goblin + spider, and groups of four.
- **Simulated** (`tools/balance_sim.gd`; Mara with the iron sword plus a Warden and a Brawler, simple play), health lost per fight out of about 66:

  | Party | Floor 1 | Floor 2 | Floor 3 |
  | --- | --- | --- | --- |
  | Three heroes | 4 | 6 | 15 |
  | Lone hero | 2 | 2 | 3.5 |

  - Wins stay near 100% with simple play. The pressure is attrition across a floor rather than losing single fights.

**Decided 2026-10-16 (#13): enemies appear in the first-person view.** A dedicated formation layout may be explored later. Do not assume the movement or combat of Greed & Darkness is the target. The owner likes its art styling but envisions these systems differently. Three party positions and a compact action set are starting proposals, not settled rules.

**New monsters — decided 2026-10-21 (#140, art #141):**

- **Why:** the late floors are almost all goblins, and the new rewards (boons, trinkets, finer gear) have made them easier. The careful bot wins 30, 30 and 27 of 30, against 24, 29 and 21 before.
- **The plan:** new monsters first, then elite foes and light depth scaling, tuned until the bot wins about 24 of 30.
- **The breach family:** **the monsters that came up through the breach after the gas** become a third family of foes from floor 3, foreshadowing the deeper layers:
  - **Gas-bloat:** bursts gas over the party when killed. Kill it from the back row, or burst it early with a thrown torch.
  - **Lamp-eater:** its bite drains oil or snuffs a torch.
  - **Hollow miner:** the town's gassed shift, risen, which the owner likes. It grabs a hero, and may carry a pick.
  - **Breach hound:** hunts in pairs, going for the weakest.
- **From the #97 catalogue:**
  - Cave bat: swoops, then lands.
  - Rock beetle: curls up.
  - Venom spider.
  - Broodmother: optional mini-boss.
  - Goblin brute: wind-up, blow, recover.
  - Goblin trapper: snare.
  - Gate captain: optional mini-boss.
- **Priority:** the cave bat, goblin brute, gas-bloat and hollow miner. The art request (`docs/monster-art-brief.md`) covers the whole set, with poses, effects and icons.
- **Built 2026-10-21, on tinted placeholders until the art arrives** (`tools/story/build_monsters.gd`):
  - **Cave bat** (floors 1–2; 5 health): starts in the air, where only reach can hit it unless nothing stands in front of it. Its swoop reaches the back row, then it lands, bites the front, and rises again.
  - **Goblin brute** (floors 3–4; 18 health, 3–5 damage): swings, winds up a double blow that a braced hero turns aside, then catches its breath. Blows land 2 harder while it recovers.
  - **Gas-bloat** (floor 3; 6 health): it puffs at the front.
    - Killed up close, it bursts: 2 damage to the front row, 1 to the back, and nerves fray.
    - Killed from the back row, the gas mostly rolls past.
    - A thrown torch sets it off in a flash that scorches the other foes for 3 and the party for 1.
    - Hurt, it swells, and tears open on its next turn.
  - **Hollow miner** (floor 3; 16 health): grabs an exposed hero, who loses their next turn struggling free unless someone hits the miner first (#143). It swings its pick at whoever it holds, and drops a pick 20% of the time.
- **The rest of the catalogue, built 2026-10-22** on #141's art (numbers from #97, plus first guesses for the lamp-eater and breach hound):
  - **Rock beetle** (floor 2): bites, then curls up. While curled, a blow does at most 1.
  - **Venom spider** (floors 2–3): its poison burns 2 a turn instead of 1.
  - **Goblin trapper** (floors 2–4): lays a snare, so the caught hero acts last next round, then throws a knife that reaches the back row.
  - **Lamp-eater** (floor 3): drinks 12 oil, or 12 of a held torch's life. In the dark, it bites instead.
  - **Breach hound** (floor 3, in pairs or threes): goes for the weakest hero, and hits 1 harder while another hound stands.
  - **Broodmother** (a lair on floors 2–3, #145): calls two hatchlings once, her bite poisons, and below half health she rages (+2 damage, applied once: #144).
  - **Gate captain** (a lair on floors 3–4, #145): its horn braces an ally, then it winds up a heavy blow.
  - **Mini-boss lairs — owner decision 2026-10-25 (#145):**
    - **Out of the random tables:** the Broodmother and the gate captain are no longer drawn in ordinary fights. Before, a lone hero met the Broodmother in a quarter of floor-2 fights, while a full party never did.
    - **Where:** about half of floors 2–4 hold one lair, a side room stamped into rock like a quest package, so it's never on the only route to the stairs.
      - A Broodmother nest on floors 2–3.
      - A captain's post on floors 3–4.
      - A new day's floor re-rolls the lairs, and a beaten lair stays beaten.
    - **Warning:** its threshold warns, with **Go in** or **Back away**; backing away costs nothing.
    - **Light scaling: adventuring solo should be high risk.**
      - The Broodmother calls her two hatchlings whatever the party's size; a full party also meets a spider.
      - The captain comes with a goblin; a full party also meets an archer.
      - Lairs have no random elites.
    - **Reward:** a win pays a magic weapon or armour (rare one time in four) and 10 + 5 × depth gold, besides the fight's usual XP and drops.
  - **Flare — owner decision 2026-10-25 (#74):**
    - **The action:** under Item, **Flare** takes the hero's turn (from either row).
    - **Cost:** 10 lantern oil, or 15 of a lit torch's time. It isn't offered in the dark or with under 10 oil.
    - **Effect by foe:**
      - Beasts that fear fire are blinded and lose their next action, and a bat in the air drops to the ground.
      - Goblins and hollow miners squint: −20% to hit on their next action.
      - Lamp-eaters drink it.
      - Gas-bloats ignore it; only a thrown torch sets one off.
    - **Shown:** blinded and squinting foes carry a torch mark on their tag and say so on their line, and the ? card says how each monster takes a flare.
    - **Throw torch** stays as the all-in move.
  - **Hearing them first — owner decision 2026-10-25 (#73):**
    - **When:** only with a Scout who has **Sharp ears** (a level-2 talent; owner playtest 2026-10-25, which found it too frequent for everyone and too much to learn early). With one, about 40% of ordinary fights are heard before they notice the party, as it reaches their room. Rolled once per fight, so backing away and coming back finds them as they were. Ambushes from events, lairs, quest fights, the gate and the queen are unchanged.
    - **The warning** names what's ahead ("Ahead, unaware of you: two goblins and a goblin archer.") and offers:
      - **Fight:** as usual.
      - **Strike first:** the whole party acts before them in round one. One time in four, a loose stone gives you away and they act first instead.
      - **Back away:** step back; they stay where they are, unaware.
      - **Slip past:** only with a standing Scout who has the **Slip past** talent, a level-4 choice that builds on Sharp ears. It costs 2 time and +4 nerves each. Odds are 75%, minus 10% for each hero beyond the first, plus 10% in dim light or darkness. Unseen, the party is past them for this trip, with no XP or loot. Seen, they act first.
    - A first-time tip explains the choice.
  - **Creature territory, first trial — lamp-eaters (#149, owner chose 2026-10-25):**
    - **Where and how often:** an old lamp store, placed by chance on 2 floors in 5 on floors 2–3, as a side room. Nothing outside the room hints at it yet.
    - **The clue, before anything is decided:** every lamp is dead and the oil licked dry, moth-wings drift in the dust, and something "drinks light". Sealed oil flasks still glint on a high shelf.
    - **The choices:**
      - **Go in, light held high:** three oil flasks, and two lamp-eaters drop on you.
      - **Hood the light and creep in:** everyone's nerves fray (+6) for one flask. One time in three, a lamp-eater follows the hidden light anyway.
      - **Leave it:** free. The store waits for a return.
    - **Art:** it reuses the "old workings" prop for now; a dead-lamp rack is requested from ChatGPT.
    - **Next:** record whether players read the threat and choose deliberately, before trying the other candidates (the miner discovery and the goblin patrol).
- **Art:** ChatGPT's art (#141) is connected, including the special poses (the bat landed, the brute's wind-up and recovery, the bloat swelling and bursting, the miner's grab), the gas cloud, and the new intent and status icons.
- **Elites and depth scaling — tuned 2026-10-21** (`CombatState.prepare`, shared by the game and the playtest bot):
  - **Depth:** foes on floor 2 have +5% health and damage, floor 3 +15% and floor 4 +25%, rounded. The queen and the guards she calls are included, so she has 40 health and 4–8 damage.
    - Retuned 2026-10-25 after the free torches made the bot win 28/30/25. Two runs at these settings gave 28/27/21 and, with floor 4 at +30%, 23/28/19 — the gentler +25% was kept.
    - The spread between heroes (Corin 27–30, Alwen 19–21) is larger than the overall level's error, and is worth its own look.
  - **Elites:** from floor 2, some foes become elites.
    - Chances: 12% each on floor 2 (at most one per fight), 18% on floor 3 and 22% on floor 4 (at most two). (10/15/20% before the 2026-10-25 retune.)
    - Types: Hardened (half again as much health), Savage (+1 damage), Swift (acts sooner) and Venomous (its hits poison).
    - An elite has an orange nameplate, stands a little larger, and is worth a little more XP.
    - Each elite kind also has its own mark on the tag (#147): a heart for Hardened, a blood drop for Savage, chevrons for Swift, and venom for Venomous. The selected enemy's line spells it out.
  - **States at a glance (#147):** the tags also mark a bat in the air, a curled beetle, a miner holding someone and a venom spider's stronger poison. The selected enemy's line says it in words, for touch and keyboard. Tags stay on screen and above the action panel, even on a phone with Larger text.
    - Set fights (the gate and the queen) have no elites.
  - **Elites carry the drops:** an elite's chance of a trinket or gear is ×3, and any elite can drop. An ordinary tougher foe's chance is ×0.5.
  - **Where a find comes from (#148):** each monster has its own line for gear or a trinket found on it. Goblins have stolen it; rats drag things to their nests, and a bat leaves them under its roost; spiders wrap old meals in webbing; a burst bloat had swallowed it; a hollow miner still wears its last shift's kit. Only the words changed: drop odds, elite multipliers and full-pack offers are as before. The miner's pick keeps its own "clatters free" line.
  - **Bot results** (30 campaigns per hero): Mara 24, Corin 26, Alwen 19, against a target of about 24 and the pre-#133 baseline of 24, 29 and 21. Floor-3 and fortress wipes are back.

## Resources, rewards, and uncertainty

**Decided 2026-10-16 (#10):**

- **Time is the primary resource.** Every step costs time.
- **Lantern oil burns over time, and its level matters.** A high oil level gives more light and a greater advantage but burns proportionately faster; a low level burns slower but gives less light and less advantage. Managing the flame is a trade-off, not just a meter running down.
- **Food and healing are used outside combat.** Their effects generally take time to fully apply, or apply after a camp/rest event, rather than instantly.
- **Supplies live in a backpack/inventory screen**, not on the main HUD. Keep the HUD visually quiet.

*Implemented (#10), starting values from the economy research, all tunable:* 1 time per step (turns, bumps and menus are free). Lantern holds 100 oil; burn scales from 0.45/step nearly empty to 1.35/step full (a full tank lasts ~120 steps; loosened from 0.5/1.5 on 2026-10-25, when the bot spent a third of its steps in darkness); light brightness and reach scale with oil, and an empty lantern leaves a faint glow so the exit is never locked. Oil flasks refill without waste (a part-used flask is kept). Rations heal every hero 4 over 20 time; a restorative draught heals the most hurt hero 10 over 20 time. A rest at a rest spot (once per spot, asks first) takes 20 time and completes all pending effects. The survivor starts with 3 flasks, 2 rations, 1 draught. Supplies are shown in a Pack screen (Pack button / I), not on the HUD. Dressings wait for the injury mechanic (#11); pack capacity is not limited yet.

**Decided 2026-10-17 (#65): changing floors spends the remaining healing time.**
- Effects still finish between floors (the #8 rule), but the time they still needed passes first: oil burns, hunger and strain tick. The arrival message says how long the party waited.
- Before: a draught plus a quick trip down and back up gave 10 health in 3 time and 4.5 oil, against 21 time and 28.5 oil for resting. Now it's 22 time and 29.8 oil.
- Healing costs the same anywhere, and a rest spot stays better because it also eases strain.

Other candidate resources: health and carrying capacity. Treasure can compete with provisions for space. Recovery consumes resources or requires safety.

Rewards include treasure, equipment, knowledge, shortcuts, and safe resting places. Discoveries should change future options, not simply add score.

Unknown encounters should offer suggestive evidence while retaining uncertainty. Players should often understand the type of risk they are accepting without knowing the precise outcome. Avoid making repeated arbitrary punishment the main source of difficulty.

*Implemented (#16):* chests, traps, strange objects and rest spots are **room events**, data files in `data/events/` (RoomEvent → EventChoice → EventOutcome). Arriving shows a **clue** that hints at the risk; choices such as search, step carefully, touch or rest spend time, and an always-present **Leave it** keeps the event for later. Investigations ("prod it first", "study it") cost time, add to the clue and keep the event open. Outcomes are picked by weight and can hurt, heal over time, change strain, injure, spill or add lamp oil, give supplies, rest, or spring an **ambush** fight. Each event has a depth range (goblin stash, hollow floor and old campsite only from depth 2). The generator's content mix shifts with depth: deeper floors have more fights and traps and fewer rest spots. First set: abandoned pack, goblin stash, tripwire, hollow floor, pale idol, still pool, dry alcove, old campsite. No gold yet, so rewards are supplies.

**Traps — owner decision 2026-10-25 (#94):**
- **Spotted or sprung:** a trap someone spots offers its choices: step over, disarm, or leave it. One no one spots springs as the party walks in, on the hero in front, with the shared fall (the camera pitches to the floor, a thud, a slow rise; first made for the opening's trip).
- **Who spots:** Mara's keen eyes, a boon, or a Scout's **Trap sense** see every trap. (Trap sense is a level-4 choice; it replaced the copied Slip the web, which Mara keeps.) Otherwise it's the light: 50% bright, 35% steady, 15% dim, none in the dark. It's rolled once per trap as the party comes near.
- **The traps:**
  - **Tripwire:** stones fall, 3 damage.
  - **Hollow floor:** 4 damage.
  - **Bell wire** (floor 2 and down): it rings, so the next fight on that floor can't be heard first and acts first.
  - **Snare:** a limp.
  - **Dart plate** (floor 2 and down): 3 damage, with the red flash.
- **Art:** the snare and dart plate borrow the tripwire and hollow-floor props until their own arrive (#159).
- **Tip:** a first-time tip explains it the first time a trap springs.

**Starter-cave economy research (2026-10-17, #25):** see [the sourced research and connected paper prototype](docs/starter-cave-economy-research.md) for proposed attributes, XP, rats/spiders/goblins, basic equipment, treasure budgets, delayed healing, camp services, recruitment and worked expedition costs. It separates the wounded survivor's opening escape from the later recruited-party budget, identifies missing reward/rest guarantees in the current generator and explains the connection between finite encounters and recovery safeguards. These are recommendations for owner review, not approved mechanics or playtested balance; individual death/loss rules, cave persistence, combat rules and exact values remain open. The confirmed #8 lone-survivor/timed-effect and #26 stash/recruitment decisions are preserved. No gameplay implementation is included.

### Pack space, boons and banes, and items that open choices — decided 2026-10-21 (#133)

The core of the game is tradeoffs. Shrines and gambles leave lasting boons and banes, and carrying the right item opens a better choice. Every slot in the pack is a choice too.

- **Pack space:**
  - Each hero adds 4 slots, never fewer than 8 in all, so a party of 1, 2 or 3 carries 8, 8 or 12. The minimum of 8 is Claude's addition: with 4 slots, a lone hero's starting kit would fill the pack.
  - A slot holds one stack of one kind: most supplies 5, treasure, draughts, holy water and antidotes 3, and a pick or spade 1. A piece of spare gear fills a slot.
  - Gold, the lantern, a lit torch and what heroes wear take no space. The camp stash has no limit.
  - When a find doesn't fit, it's shown beside the pack like a chest. Tapping a stack in the pack leaves it there, so the player swaps or walks away. The Pack shows the space used and has a Drop button on each supply.
  - The merchant, the smith and the stash won't hand over what doesn't fit. A party that shrinks may find its pack over-full: nothing is lost, but nothing more fits until something goes.
  - **A limp costs 2 slots** (#104, 2026-10-22). This stacks with its extra step time, and lasts until the limp is dressed or treated. The Pack shows how many slots a limp is costing.
  - **Spare gear** that doesn't fit, whether from events, fights, chests or a hollow miner's pick, is offered beside the pack like supplies, rather than lost.
- **Items that open choices:**
  - **Pick:** a tool, kept. Works a seam, breaks rock, smashes a cursed stone.
  - **Spade:** a tool, kept. Digs out a buried cache.
  - **Holy water:** used up. Lifts a bane, blesses a defiled shrine.
  - **Antidote:** used up. Cures spider venom in a fight, makes a fouled well safe.
  - A spade or pick also hacks through a blocked passage, taking 4 time.
  - Without the item, the choice shows greyed, for example "needs a spade", so players learn what to bring.
  - All four are sold by the merchant.
- **Boons and banes** (`data/boons/`, built by `tools/story/build_shrines.gd`):
  - An event outcome grants one to the hero who acted, or to everyone.
  - Strong ones last a number of fights, through camp. Mild ones last until the end of the trip.
  - They show on the card, with what they do and how long they last.
  - The nurse lifts a bane for 20 gold.
  - Effects:
    - damage
    - hit chance
    - maximum health
    - how fast nerves fray
    - how much healing heals
    - how fast the lantern burns
    - seeing traps
    - drawing ambushes
- **First events**, which use placeholder props until #132:
  - **A miners' shrine** offers a favour for an offering: a ration, 10 gold or a flask of oil. Praying is free and might calm you.
  - **A defiled shrine** can be studied first. Holy water blesses everyone. A pick smashes it, but something may notice. Touching it is a coin toss between power with a sting and withering.
  - **A fouled well** is safe with an antidote; drinking it without one is a gamble.
  - **A buried cache:** a spade digs it out cleanly, a pick wrecks some of it but finds ore, and bare hands risk a crushed hand.

### Trinkets — decided 2026-10-21 (#135)

Trinkets are wearable boons. They use the same effect list as boons and banes, so shrines and trinkets share one system.

- **Slot:** one per hero to start. A second slot could later be a talent, for example for a merchant or treasure-hunter class.
- **Swapping:** any time outside a fight.
- **Tiers** (on the quality ladder below; a trinket has no base numbers, so it starts at magic):
  - **Magic:** a benefit and a drawback.
  - **Rare:** two benefits.
  - **Unique:** a playstyle buff.
- **Showing effects:** a trinket's effects show when found, except a cursed one's hidden bane.
- **Wear it or sell it:** the jewellery in the treasure tables can be worn. Taken off, it goes back to the pack as treasure, so it still sells and still takes space.
  - Magic: the silver leaf brooch, the campaign medal, the silver sprig locket, the amber tear pendant and the gold signet.
  - Rare: the gilt reliquary.
- **Uniques**, from quests, the fortress and later layers only. For now the queen's hoard gives one.
  - **Bloodstone:** +2 damage below half health.
  - **Moth-wing brooch:** ±10% to hit in bright or dim light.
  - **Slinger's thumb-ring:** +1 damage from the back row.
  - **Ember ring:** thrown torches burn 3 more.
  - **Gambler's knucklebone:** coin flips favour you, but ambushes come more often.
  - **Shield-bearer's token:** defending steadies everyone's nerves.
- **Cursed trinkets:** the black pearl ring, the bone-white charm and the goblin gold torc.
  - They pass for magic trinkets. Once worn they reveal a bane (Marked, Withering or Sickness), and they won't come off or be swapped.
  - Holy water or the nurse (20g) cleanses one for good, leaving the good part.
- **Where they drop:** tougher foes (10+ health) have a 12% chance to leave magic jewellery, or rare from floor 3. From floor 2, a quarter of those drops are cursed.
- **Built with** `tools/story/build_trinkets.gd` into `data/trinkets/`. Icons borrow the jewellery art until new ones are drawn.

### The back slot — owner request 2026-10-21

Each hero has a back slot for a backpack, a cloak or a cape, worn and taken off from the Pack outside fights.

- **Backpacks** add pack slots while worn. Carried and unworn, a backpack takes a slot like any spare gear.
  - **Leather satchel:** +2 slots (25g).
  - **Miner's frame pack:** +4 slots, but slower by 1 in fights (45g).
- **Cloaks and capes** carry an effect, counted like a trinket's.
  - **Oilcloth cloak:** nerves fray 10% slower, and the lantern burns 10% slower (20g).
  - **Heavy wool cape:** +2 maximum health (18g).
- **Taking off a backpack** can leave the pack over-full. Nothing is lost, but nothing more fits until something goes.
- **Where to get them:** the smith sells all four.
- **Built with** `tools/story/build_back_gear.gd`. They have no icons yet.

### Item quality and borders — decided 2026-10-21

Every item's icon is framed by its quality, in the Pack, chests, the shops and on the cards (`scripts/quality.gd`).

| Quality | Border | Meaning |
|---|---|---|
| Common | none | the base item, as the smith sells it |
| Fine | pale bronze, thin | slightly better base numbers |
| Magic | blue | better base numbers plus one modifier |
| Rare | cold silver, with corner studs | better base numbers plus two modifiers |
| Unique | amber gold, thick, with a slow glint (none with screen flashes off) | named, with a playstyle effect |
| Cursed | violet, once worn | passes for its apparent tier until then |

- **Not just colour:** border weight and the studs differ too, and the tier is named in the item's text.
- **Jewellery** shows its trinket's tier.
- **Weapons and armour** follow the same ladder; see below.

### Finer weapons and armour — decided 2026-10-21

Found weapons and armour are the smith's common pieces made better, generated when they drop (`scripts/gear_gen.gd`). There are no drawbacks: those belong to trinkets, and cursed gear may come later.

- **Fine:** a weapon gets +1 maximum damage ("Sharpened") or +5% to hit ("Balanced"). Armour gets +2 maximum health ("Reinforced").
- **Magic:** fine, plus one modifier, which names the piece ("Keen iron sword", "Riveted knife of steady nerves").
- **Rare:** fine, plus a prefix and a suffix modifier ("Keen iron sword of the lamplighter").
- **Weapon modifiers:**
  - Keen: +5% to hit.
  - Heavy: +1 damage.
  - Of steady nerves: nerves fray 15% slower.
  - Of the lamplighter: +5% to hit in bright light, -5% in dim.
  - Of the back rank: +1 damage from the back row. Reach weapons only.
- **Armour modifiers:**
  - Warded: +2 maximum health.
  - Lamp-hooked: the lantern burns 10% slower.
  - Of calm: nerves fray 15% slower.
  - Of mending: healing +20%.
  - Of the mole: traps show. Rare only.
- **Drops** come from chests and from tougher foes (10+ health):

| Floor | Chance per chest | Chance per tougher foe | Quality |
|---|---|---|---|
| 1 | 10% | 6% | fine |
| 2 | 10% | 6% | 70% fine, 30% magic |
| 3 | 15% | 8% | 75% magic, 25% rare |
| 4 | 15% | 8% | 60% magic, 40% rare |

- **Prices:** better pieces sell for more, at ×1.5 for fine, ×2.5 for magic and ×4 for rare the base price.
- **The smith** sells common gear. **The forge** (2026-10-22) is the camp project that adds fine gear:
  - After the iron project, the smith offers to build a proper forge for 60 gold.
  - Once built, he also sells fine versions of each of his weapons and armour, one of each a day, at the fine price.
- **Cursed gear** (2026-10-22): from floor 2, one in ten magic drops hides a bane (Withering, Marked, Sickness or Shaking hands).
  - It shows only its good modifier until worn, then won't be swapped or put away.
  - Holy water or the nurse lifts the curse for good, and the piece stays.
- **Uniques:** unique weapons and armour are named one-offs for the story, and come later.

## Visual and audio direction

**Menus and skill layout — owner review 2026-11-21 (#268/#269):** use
Reliquary brass for the gothic menu direction. A button against the left edge
is flat on the left and beveled on the right; central buttons bevel both ends;
right-edge buttons mirror the left. Skill paths use the landscape width:
shared class improvements above, named-character personal traits below.
Descriptions use the backpack's hover/tap cards beside the source, with no
permanent right-hand description column. Reviewed concepts and approval record:
[skill-tree-concept.md](docs/skill-tree-concept.md). New skill values, extra
personal traits and unlock conditions are still proposals.

**Owner-approved camp/menu direction, 2026-11-21 (#271/#272, following
#269):** Reliquary brass is the shared live menu treatment. Outside button
edges stay flat and inward corners bevel; central controls bevel both ends.
The player's tent is viewed from its entrance, with a cot on the left for
Rest, a central chest for storage and a rough table with paper for later
statistics. The painting is approved and interaction highlights are subtle.
Equipment art stays inside the physical cloth roll. Hover/tap briefs put
damage/hit chance or the corresponding equipment summary directly beneath
the name, with no second item picture or replacement instructions. Handoff:
[player-tent-and-brass.md](docs/player-tent-and-brass.md).

Dark, gritty, grounded medieval fantasy. Stained stone, corroded metal, worn supplies, oppressive spaces, and scarce lantern light. Charcoal, dirty parchment, muted teal, rusty brown, and warm amber form the initial palette. Keep essential threats and interface elements readable.

The current visual baseline is **simple, shadow-heavy pixel environments with detailed, expressive character portraits and limited, deliberate animation**. Use bold room shapes, sparse textures, a restrained palette, and one clear encounter focal point. The owner preferred this reduced-detail direction over the intricate painted and densely textured pixel mockups. Exact environment resolution and production workflow remain open.

**Enemy detail direction (2026-10-17, #32):** the owner likes the creature designs but wants simpler enemies for consistency and lower requirements. Follow [the enemy art guide](docs/enemy-art-direction.md): silhouette-led shapes, sparse texture, shared lighting/palettes and registered poses. Its proposed 128px canvas and colour limits have a simpler goblin study for review; the detailed nine-pose set remains preserved as reference, not the final production style.

**Monster horror progression (owner, 2026-10-22, #150–#152):** keep the art dark and gritty throughout the mine. As the party approaches the final floor/objective, monsters become increasingly grotesque and disconnected from reality: recognizable animals give way to wrong anatomy, impossible bodies, then beings whose space, scale or presence cannot be reconciled. The existing breach hounds provide a visual bridge. Use a distinct silhouette, one dominant impossibility and a revealing pose or environmental cue to communicate each design in 2D. The most abstract creatures should retain disturbing physicality. [The enemy art guide](docs/enemy-art-direction.md#descent-into-the-grotesque--owner-direction-2026-10-22) records the stages and review criteria. The new requests are concept exploration; exact floor assignments, the final entity, the relic's nature and production methods remain open. Existing runtime detail and animation budgets continue to apply to later production.

Suggested economical approach:

- Reusable walls, doors, floors, and props assembled into fixed first-person room views.
- Brief transitions between grid steps rather than fully animated travel.
- Enemy sprites with a few purposeful frames and clear silhouettes.
- Portrait variants that communicate condition and emotion.
- Sound, light flicker, restrained particles, and impact effects to support limited animation.
- Placeholder sound (#7) is generated, project-owned audio wired through each environment theme: looping ambience, varied footsteps, a bump, and a passage-opening sound (web tear in the cave, door creak in stone). Real recordings replace them by swapping files in the theme.

Pixel art is not automatically cheap: consistency, readable expressions, viewpoints, and animation frame counts determine workload. Choose a coherent pixel scale before producing final assets. Use Greed & Darkness as a visual reference, not a source of copied assets or a requirement to reproduce its animation technique.

The interface should preserve the two elements the owner particularly liked: expressive companion portraits and the exploration map. Sound, writing, and reactions should make losses and moments of relief feel personal. Increasingly grotesque and unreal monster design is established above; exact graphic detail and other content boundaries remain undecided.

**Navigation/menu study (2026-10-17, #37):** [shared interface proposals](docs/navigation-interface-design.md) compare Field kit (quiet exploration controls, dark worn panels, parchment documents) with Field journal (persistent book tabs and paper-led windows). The owner selected Field kit. **Updated direction (#61):** [Pack slots and the hero window](docs/pack-and-hero-window-design.md) records image-only inventory slots with hover/touch details; Equipment opens by default, Status is a tab in the same window, and portrait selection changes the inspected hero while retaining the active tab. A browser study demonstrates all three screens, explicit actions and navigation. Slot counts/categories remain visual proposals. The previous [labelled-row Godot study](docs/pack-screen-design.md) (#39) is preserved; the live Pack and global theme have not yet adopted the revision.

**Exploration HUD refinement (#62):** After liking the Pack/hero study, the owner requested a backpack icon immediately to the right of the portraits, a gear icon for Settings and a visible dwindling light source. The [HUD guide](docs/exploration-hud-design.md) and interactive study demonstrate one compact source-aware indicator: lantern reservoir/oil or torch life, with clear band/percentage readouts and controls that remain readable in darkness. This updates the earlier no-fuel-HUD suggestion. Item stocks remain in Pack; icon navigation retains accessible names, hover/focus labels and touch access. The live HUD is unchanged by this design task.

**Title/typography study (2026-10-17, #38):** The owner accepted the [title-screen concept and type roles](docs/title-screen-and-typography.md): Cinzel SemiBold for the title/major headings and Source Sans 3 for actions/body text. The cave background is generated separately; title/menu use actual bundled fonts with licences and reusable Godot resources. Desktop/phone captures and a specimen are provided; Depths remains a working release name. *Implemented (#18):* the title is now the game's first screen; Begin expedition starts the lone-survivor opening, Settings is shown disabled until settings exist, and Quit appears on desktop only. Before every later expedition a preparation screen shows the party's cards and condition, the lantern and the pack, then Enter the cave. These live screens and the isolated #39 Pack preview use the fonts; adoption across other screens remains separate work.

### Mine dressing and mood — implemented 2026-10-20 (#128, #129)

- **Dressing** (`scripts/dressing.gd`) scatters ChatGPT's cave-v1 pieces over each mine floor. The scatter is seeded by site and depth, so a floor looks the same each visit. Cells with stairs, doors or events stay clear.
  - Floor 1: pit props along straight drifts, rails, chalk marks and webs.
  - Floor 2: damp, fungus and natural rock. Completed as the Fungal Caverns
    (2026-10-25), with matched fungal-stone surfaces and a sparse theme-specific
    roots/moss/fungus dresser; [integration and review](docs/fungal-caverns.md).
  - Floors 3–4: goblin daubs, trophies, litter and lit wall torches.
- **Purely cosmetic:** dressing never blocks a cell. A lit torch's glow is mood only and doesn't count as light.
- **Ambience** (`scripts/ambience.gd`) is pure atmosphere and changes no rules:
  - Low fog drifts over the floor.
  - Swirling darkness creeps in from the screen edges as the light fails (Dim a little, Out fully) or nerves fray (Uneasy to Panicking). It draws back when things improve.
  - With the light low or nerves bad, eyes sometimes open at the far end of the passage ahead, beyond the lantern. More rarely a shadow passes. Either one goes when you move or turn.
  - Dust hangs in a good lantern's light.
  - All of it stands aside in fights, the opening and at camp. With screen flashes off, the darkness holds still and the dust is left out.
- **Landmarks** (`scripts/landmarks.gd`, #117, first trial 2026-10-20) give each floor up to two set pieces you can recognise from the view alone. They're built from the dressing, mood lights and decorative fortress props, and can't be searched or used, so they never look like events.
  - **The old working face** (floors 1–2): a dead-end drift with timber frames, rails, broken rock and chalk tallies.
  - **The dripping hall** (floors 1–3): a room hung with stalactites and drips over wide puddles, under a cold blue light.
  - **The pale grotto** (floors 2–3): fungus glowing on every wall and pale mushrooms, under a green light.
  - **The trophy crossing** (floors 3–4): a goblin junction with strung trophies, a torch on either side and their mark.
  - **The root-choked junction** (floors 2–3, #132's art): root curtains from the roof, roots down the walls and a root across the floor, with the way through still open.
  - **The king's lost cache** (floors 1–2, #132's art): broken crates and a split barrel by the walls, a fallen royal banner, rubble and spilled grain. Nothing in it can be taken.
  - The name shows the first time the party walks in. From then on, a small inked diamond marks it on the map, and it's listed under Discoveries.
  - Placement is seeded like the dressing. A landmark never shares a room with the stairs, and never sits where the party arrives.

### Show, don't tell — decided 2026-10-18 (#105)

Guidance and results are shown as pictures rather than sentences.

- **Combat:** there is no text log.
  - A hero's hit draws a slash over the enemy, then a large damage number. Misses say "miss"; glancing blows show the armour mark.
  - An enemy's hit draws claw marks and a red number on that hero's card.
  - Webs, venom, guarding, drumming and the like pop as icons.
- **Enemy tags:** the intention icon, the name and a health bar. The words appear on hover.
- **Conditions:** webbed, venom and defending sit as icons on the party cards. The selected target shows the chance to hit.
- **Tutorial cards:** one short line, plus an icon. A pulsing gold ring marks the button to press.
- **Room events:** the story line stays. What changed shows as icon-and-number chips.
- **Art:** the new icons are placeholders in `art/ui/visual105-v1/` until ChatGPT replaces them.

### Floor 5, the Drowned Galleries — built 2026-10-27 (slice 2, placeholder art)

Built from the [slice-2 plan](docs/story-slice-2-plan.md); checked by `tools/galleries_check.gd`.

- **The way down:**
  - The lower water gate (floor 4) now ends in a stair to floor 5, the moment it's seen.
  - On later days, the stair is a small package (`gate_stair.tres`).
  - Floor 5 has no way further down yet.
- **Deep water:**
  - About 40% of floor 5's passages run deep. Rooms, doors and contents stay dry.
  - Each step through deep water costs 1 extra time, 1.5 strain for everyone, and 2 extra torch time (it gutters). A lantern is unaffected.
- **Foes:** the breach creatures hold the water: hollow miners, hounds, lamp-eaters and bloats, with the odd brute or venom spider.
  - Depth scale: +35%.
  - Elites: 25%, at most 2.
  - Wanderers: as on floor 3.
  - The new monsters join when #166's art lands.
- **The Dry Passage (Vael):**
  - The commander asks for it once the gate is seen.
  - The main sluice, a package on floor 5, turns with 4 time and a little strain.
  - Turning it drains the galleries at once, and they stay drained on every later day.
  - An ending card then says the reservoir below is as far as the mine goes for now.
- **The Black Fletching (the smith):** once the gate is seen, the apprentice finds a black feather in your pack. It's dark-elf work, made to look like goblin.
- **The Wounded Keeper (hidden, floor 5):**
  - A dark elf in a dry alcove.
  - **Helping her** (a draught or a dressing): she reads the map and admits her people ambushed the vanguard, to keep what sleeps below asleep.
  - **Walking away:** she's gone.
  - After helping her, the party argues over her at the fire, which settles the black fletching.
- **Placeholder look until #166:**
  - Floor 5 reuses the cave's surfaces, so it doesn't look different yet.
  - The water is a dark, glossy sheet over the floor.
  - The sluice borrows the lower gate's prop, and the keeper a fallen-body prop.

### Floor 6 and the deep monsters — built 2026-10-27 (slice 2, placeholder art)

Checked by `tools/galleries_check.gd` and `tools/deep_monsters_check.gd`. Art is in #166 (monsters) and #168 (floor 6).

**Floor 6, the Black Reservoir:**
- **The way down:** opening the sluice on floor 5 turns it into a stair down at once (`sluice_stair.tres` on later days). The commander's *Black Reservoir* quest starts then.
- **Deep water:** about 60% of the passages run deep, and the floor looks darker than floor 5. Foes are scaled +45%, elites appear on 28% (at most 2), and wanderers come sooner than on floor 5.
- **The flow gate:** hauling its chains drains the reservoir for good and ends the slice. A card shows a carved shaft going down toward the heartbeat, and says this is as far as the mine goes for now. There's no stair below floor 6 yet.
- **The old stonework:** laying a hand on it plays **the first vision** (blue tint): something vast curled asleep below, turning toward you. The main hero says one line after it.
- **The ending:**
  - Back at camp, Vael hears the story.
  - **Tell him everything,** and he smiles: "Alive. Good."
  - **Keep some of it back,** and he knows there's more.
  - Either way, the choice is saved for slice 3, and more soldiers arrive.

**The deep monsters** (#150's concepts):
- **Underhound** (floors 5–6; 12 health, 2–4): bites, then its jaw slides forward for a long lunge at the back row (+2 damage). Defending blunts it.
- **Borrowed Pack** (floors 5–6; 24 health, 1–3): three heads, one hide, and a bite for each head still living. Each head lost, at every third of its health, costs it a turn off balance.
- **Marrow Shepherd** (floor 6 mini-boss, in a lair; 30 health, 3–5):
  - Every other turn it births an **unfinished hound** (5 health, a weak pack hound), three in all.
  - A full party also meets an Underhound.
  - Its lair is placed by chance, like the Broodmother's.

### Recruit memories — owner 2026-10-26 (#118)

Each hero keeps up to **three memories**, newest first. Each is a fact the game saw, saved with the hero:
- **Rescued:** pulled from a hollow miner's grip by a friend's blow ("Pulled from the hollow miner's grip by Mara").
- **Close call:** came through a won fight on 2 health or less.
- **Slew:** was there when a mini-boss or the queen fell.
- **Lost:** came back from a trip someone didn't.

A newer memory of the same kind about the same one replaces the older.

**Where they show:**
- **The hero window:** a "Remembers" list with the day of each.
- **Homecoming quotes:** grief comes first; otherwise a memory made this trip ("We killed the Broodmother. Remember that, when it's dark."), then wounds, then relief.

**New moments, in every voice:**
- **A friend falls mid-fight:** someone still standing cries out their name.
- **A hero becomes ready to advance:** they say so after the fight, in place of the usual victory line.

### Wandering monsters — owner 2026-10-26

Fights used to sit only in rooms. Now lingering on a floor draws wanderers too (`scripts/wanderers.gd`, shared with the playtest bot):

- **Quiet spell on arrival,** then a chance per time unit that rises the longer the party stays. Deeper floors stir sooner and more often:

  | Floor | Quiet | Chance at first | Rises | At most |
  |---|---|---|---|---|
  | 1 | 60 | 2% | +1% per 20 time | 6% |
  | 2 | 50 | 3% | +1% per 20 time | 8% |
  | 3 | 40 | 4% | +1% per 20 time | 10% |

- Resting and using items count as time on the floor. Taking the stairs resets the clock; after a wanderer there's a 40-time breather.
- **Warning:** a sound ("Claws scrape somewhere behind you"), then they arrive three steps later — time to reach the stairs or make ready. Never on a room's content; they wait a step.
- **Noisy events stir them at once:** a rung bell wire, the tripwire's falling stones, the goblin charm clattering (`EventOutcome.stirs`, or `alarm`).
- **What comes:** the floor's usual groups, never elites; normal XP from the floor's allowance and purses, no chest. In the dark they act first. A Scout with Sharp ears may hear them first: Fight, Strike first, or (with the talent) Slip past.
- None in the tutorial or the fortress. The clock isn't saved: a loaded game starts the floor's quiet spell again.

### Healing and the tutorial — owner 2026-10-26

- **Rations** heal each hero 2 health over 20 time (was 4). At 4 gold for 12 health across a party of three they out-healed the 12-gold draught; now they are mainly food, with a little healing.
- **The tutorial chest** holds only the restorative draught. The linen dressing is gone from the tutorial; injuries and dressings are met in the mine proper.

### First-time tips — implemented 2026-10-25

After the opening, each newer system is explained once, by a "Got it" card, the first time it matters:

- **The first sight of each monster** shows that monster's own intro line (#146). Monsters the opening already taught, and those whose intro is only scenery, are skipped.
  - **Reading it again (#146):** a **?** beside the selected enemy's move (or the ? or F1 key) opens a small card above the actions that says how that enemy fights. It stays open as you pick other enemies, until you press ? again. It costs no turn and can't trigger an attack. It's a card rather than a taller panel, so the enemy tags keep their room. The first-sight tip says the ? is there.
- **Elites:** what Hardened, Savage, Swift and Venomous mean.
- **A full pack:** how to leave something to make room, and that a backpack adds space while a limp takes some away.
- **A greyed event choice:** it needs a pick, spade, holy water or antidote.
- **A blessing, a bane, or cursed gear** is explained when it first lands, including how a curse is lifted.

A fight with several new things shows one card at a time. The cards never appear at camp. Which tips have been seen is kept in the settings file, so a new campaign doesn't repeat them. The forge needs no card, because the smith's offer already explains it.

## Reusable environment materials

Use a library of coordinated wall, floor, and ceiling textures applied to reusable geometry. Keep surfaces low-resolution, sparsely detailed, and consistent in colour and intended pixel scale. Combine material families with room shapes, props, and lighting for identity. Stains, cracks, moss, and symbols can later be separate variations or overlays.

**Campfire visual (#63):** [campfire-v1](art/features/campfire-v1/README.md) supplies a fixed stone/log base and six-frame flame loop on 128px canvases, with separate solid/flame lighting and a warm local light. Claude's #59 opening hook loads it automatically; more maze placements remain with visible room contents (#46). The graphic does not add rest, healing, fuel, checkpoint or recruitment rules.

**Torch art (#68):** [torch-v1](art/props/torch-v1/README.md) adds a rough wooden torch with soot-darkened cloth, a live 64px Pack icon and reusable steady/dim/unlit presentation sharing the campfire flame library. The neutral solid body remains fixed as the flame shrinks. Held-art positioning stays with the shared interface work; this adds no torch mechanics or tuning changes.

**Opening equipment/chests (#70):** [tutorial art handoff](docs/opening-tutorial-art.md) supplies a broken-knife icon, damaged padded-armour icon and coordinated closed/open/empty wooden chest states. Chest drawings share a 128px canvas, floor pivot and palette; the knife's existing resource uses its damaged image. The other assets are ready for their implementation hooks, without new armour, loot or lighting rules.

**Cave event props (#75):** [room-prop art handoff](docs/cave-room-prop-art.md) supplies a torn pack with closed/searched states, a small worn pale idol, still black water on a horizontal floor card and a cold hearth with torn bedroll/tin cup. Reusable 128px scenes match the existing event clues. Select by event identity during visible-contents work (#46); the art adds no rewards, safety, light, collisions or event rules.

The first test set lives in `art/textures/stone-v1/`: two 64 × 64 wall variants, one floor, one ceiling, and shared Godot materials. The existing prototype now uses them. This is a production-direction test, not a final resolution commitment. Windows import and a rendered corridor were checked; larger-room tiling, physical texel-scale consistency, seam cleanup, and phone appearance still need review.

### Environment-specific doors and stairs

Doors and stairs are reusable gameplay roles with appearances suited to each site. The owner intends these differences to be primarily visual, rather than requiring a new movement or interaction system for each environment.

| Gameplay role | Cave presentation ideas | Built-environment examples |
| --- | --- | --- |
| Passage barrier / door | Thick spider webs, tangled roots, or a dirt obstruction | Wooden door, iron gate, stone slab |
| Route upward | Dirt mound, rising natural passage, or climbable roots | Staircase or ladder |
| Route downward | Pit, sloping tunnel, or root-lined shaft | Descending stairs or hatch |

The cave examples preserve the owner's direction; exact assets and interactions are not yet specified. Webs can be visually cleared rather than swinging open, while still using the shared passage-barrier state. Natural ascents and descents can use the shared floor-transition behaviour.

Keep gameplay state separate from presentation: blocked/cleared passage, interaction availability, destination, and return linkage should not depend on whether the artwork depicts a door, web, staircase, or pit. A site's presentation can supply appropriate visuals, labels, and simple transition effects without changing the underlying rules.

Maintain clear navigation cues and consistent map meanings. A decorative pit must not be mistaken for a usable descent, and a passage disguised by roots must still be recognisable as interactable. Visual pits do not imply one-way travel or falling damage. Special requirements such as burning webs, cutting roots, tools, or resource costs are future mechanics requiring a separate decision; they are not implied by this visual direction.

This is guidance for the doors/stairs work already underway (#3 and #4), not a request to replace or duplicate it. The first implementation can remain generic and gain environment-specific appearances later.

**Implemented (#3, #4):** gameplay uses four roles — closed passage (cleared by stepping into it), blocked passage (can't pass yet), way down, way up. An `EnvironmentTheme` resource (`themes/cave.tres`, `themes/stone.tres`) supplies each role's name, messages, placeholder colour, and an optional scene for real art, plus the site's wall/floor/ceiling materials. The cave theme currently uses spider webs, tangled roots, a pit, and hanging roots; the stone theme uses doors, a barred door, and stairs. Taking a way down or up asks for confirmation first, and floors remember their state when revisited. Adding environment art means assigning scenes in a theme, not changing game code.

## Portrait system — direction recorded 2026-10-16

### Canvas, identity, and pose

- Use a **192 × 192 pixel canvas** as the current portrait working standard, subject to checking readability on Windows and iPhone.
- Keep detailed, expressive pixel portraits against simpler environments.
- Preserve each character's individual face, hair, and personality; a reusable body does not mean a shared generic face.
- Keep each character's pose, framing and facial registration fixed across outfits, expressions, and animation frames. Author neutral character colours/form separately from directional illumination; lighting passes must stay registered across variants. The current Mara sample looks slightly toward image right rather than directly at the player; use this as the initial pose reference, not a requirement that every character have an identical face angle.
- Prepare bases without a hood or outer equipment and with minimal plain clothing, leaving shoulders and neckline accessible for outfit layers.

### Layer structure and clothing

Build editable layered masters and export aligned full-canvas transparent layers. Do not trim or independently resize components. Share layer names, pixel scale, lighting-pass conventions and attachment conventions across characters.

**Separate illumination (owner direction, 2026-10-17, #35):** keep neutral character/outfit/expression art separate from incident highlights and directional/cast shadows. A character should support warm, dim and neutral lighting without a permanent lantern glow. See [the portrait lighting contract and migration audit](docs/portrait-lighting.md). Current Mara and merchant art has baked lighting and needs a source-art pass; the existing renderer does not yet implement independent lighting. Keep conditions and essential UI readability independent of scene illumination.

The intended structure includes background, back hair, body/neck, character head/face, eyes/brows, mouth, clothing, front hair, accessories, and condition layers. Exact ordering depends on the garment: a hood or cloak may need back and front pieces, and hair may need to overlap a collar. Reconstruct hidden pixels rather than relying on visible fragments from a flattened image.

Outfits should fit a known body template and neck/shoulder attachment points. Start with deliberate complete outfit sets rather than unrestricted combinations of every hairstyle, hood, collar, and armour piece. Validate overlap and clipping before adding variants.

### Reusable body templates

Adopt reusable upper-body templates to reduce later clothing work while retaining character-specific heads. The owner's planning target is **three body types for female characters and three for male characters**. Lean, average, and broad are proposed build labels; exact proportions and attachment geometry are not yet defined.

These are head-and-shoulders portrait templates, not a commitment to six full-body animation rigs. An outfit fitted to a template can be reused by characters using that template, with checks for head, neck, hair, and pose compatibility. Each additional template still requires an outfit fitting and validation pass.

The proposed validation step is one body template, two distinct character heads, and a shared outfit before producing the full six-template library. The template count is a planning target, not a requirement to create all six for the first playable.

**First reuse proof (#84, 2026-10-17):** [recruit portrait kit](docs/recruit-portrait-kit.md) supplies an older Warden and younger Scout with distinct neutral heads sharing the exact same covered-body/linen and padded-jerkin textures. Six PortraitSets cover neutral animated and static worried/exhausted expressions; both have four condition layers and separate authored upper-left light masks. This validates one clothed bust/socket at 192px and 96px, not all six body families.

**Recruit roster (#82, 2026-10-17):** [nine recruit faces](docs/recruit-roster.md) expands that same body/outfit to three each for Warden, Scout and Brawler, with different ages, genders and appearances. Seven new heads join the original two; all provide neutral blink/talk, static worried/exhausted expressions, four condition layers and separate upper-left lighting coverage. The combined catalog maps stable visual IDs to animated resources and flat fallbacks for Claude's recruit assignment. Brawlers have rough faces/old scars and the same basic garment; appearance grants no equipment or traits. This art task does not wire the live candidates or migrate Mara (#36).

### Condition layers

- Dirt, blood, bruises, and similar temporary marks use independently controlled overlays.
- Scars use persistent appearance overlays; how they are earned and carried between expeditions depends on unresolved gameplay persistence rules.
- Bandages are separate accessories that can cover wounds.
- Sunken cheeks, pallor, and other changes to facial condition use coordinated shading layers or replacement face variants rather than arbitrary dark marks.
- Condition placement must remain compatible with facial expressions and the character's fixed pose. Wounds should transition to healed scars where appropriate; bandages cover injuries. Avoid blindly stacking every effect until the face becomes unreadable.

### Simple animation

Use interchangeable pixel drawings rather than deforming a single face. Initial candidates are three blink states, a small set of speaking mouth frames, and coordinated eye/brow/mouth expression sets such as neutral, worried, angry, and exhausted. Speaking frames must remain compatible with the current expression. Full lip-sync is not required for the initial test.

Frame counts and expression coverage are proposals, not completed assets. Build and check one blink, a short speaking cycle, one outfit swap, and one condition overlay before expanding. Generated concepts require alignment and pixel cleanup; independently generating every frame risks identity and feature drift.

### Existing prototype and limits

`art/concepts/portraits/mara-base-192-v2.png` is the unhooded pose reference. `art/concepts/portraits/mara-layered-v1/` contains a 192 × 192 OpenRaster wardrobe test, separate transparent PNGs, a combined preview, and a README.

**In game (#9):** a `PortraitSet` resource (`scripts/portrait_set.gd`, e.g. `data/portraits/mara.tres`) lists a character's aligned 192 × 192 layers in the order above — background, back pieces, body template, head, eyes, mouth, clothing, front pieces — plus named condition overlays (e.g. "blood", "bandage") and optional `blink_frames` / `talk_frames`. `scripts/portrait_view.gd` stacks the layers and animates by swapping drawings: automatic blinks every few seconds, `talk(seconds)`, and `hurt()` (red flash and small shake, no art needed). Reusing a body or outfit means pointing several sets at the same image. Blinking and talking stay inactive until frames are drawn. Portrait cards (name, health bar, condition icons) sit bottom-left, one per party slot, with empty slots faint.

The wardrobe test demonstrates a tunic toggle and provides neutral eye/mouth replacement patches. It is **not a finished layered animation master**: hair, body, face, and original underlayer remain combined in its base image; blink, speech, scar, dirt, and fatigue variants are not implemented. The next production step is proper separation and hidden-area reconstruction.

## Proposed first playable

Build the **cave + campsite** as a complete initial loop before expanding into a multi-site campaign:

- A small cave dungeon with a completion objective and a route back to the campsite. Three compact floors remain a scope proposal, not a fixed requirement.
- A minimal campsite where the party can recover, replenish supplies, and prepare another attempt. Include retreat and re-entry; do not require a town or travel system for this first version.
- Three companions with distinct actions and visible conditions.
- A small reusable selection of encounters and enemy types.
- Basic supplies, health, one persistent injury mechanic, and a few strain states.
- Grid navigation, a readable map, turn-based combat, and expedition outcomes.

Prototype art can be placeholders. Validate decisions and readability before commissioning or generating a large asset set. Extensive diseases, quirks, relationship simulation, town management, and large content libraries are outside this initial proposal.

Success criteria:

- Players feel tempted to continue while understanding why someone wants to leave.
- Encounters change later decisions and allow more than one reasonable response.
- Deeper floors require better judgement as well as sufficient resources.
- Combat and exploration affect the same party condition and resource economy.
- Players can understand navigation, threats, and companion condition without fighting the interface.

## Open decisions

1. ~~Target platform and engine~~ — decided: Godot 4, Windows and iPhone, **landscape only** on phone (#6). Still open: minimum supported devices.

   **Phone layout check (#6, 2026-10-16):** the UI is laid out at 648px tall and stretched to the screen, widening on longer phones. Measured at iPhone SE (16:9), iPhone 15/16 and Pro Max (~2.17:1) shapes in the editor: touch-pad buttons come out at 51–58pt (Apple's minimum is 44pt); default text is 20px (≈12pt on SE) so legends stay legible; the HUD sits inside iOS's safe area so the camera cutout, rounded corners and home bar don't cover the map or controls. Not yet tried on a real iPhone (#20).
2. ~~Movement scheme~~ — decided: forward/back/turn. Each step costs time (#10). Still open: strafing and room-transition presentation.
3. Combat: enemies in first-person view (#13). Still open: targeting, positions, action economy, and retreat rules.
4. Opening: decided (#30) — bodies in the room, brief tutorial escape. Still open: trust and relationships. Strain states, player agency, and the role of trust or relationships.
5. Partly decided (#26): stored items survive a party wipe and the campaign continues with new recruits from the campfire. Still open: carried/equipped item losses or recovery, currency, recruitment costs/availability, cross-site stash access, and persistence of injuries, knowledge, relationships, shortcuts and dungeon state. Carrying surviving companions' history between sites remains a proposal.
6. Per-site floor count, expedition duration, difficulty curve, completion objectives, refuge recovery/services, and transitions/revisits between sites. First site: cave + campsite; later castle/portal escalation is campaign direction rather than a finalized destination list.
7. Coherent clue placement in procedural floors. (Navigability is guaranteed by the generator: rooms are joined incrementally, so every floor cell is reachable — #1.)
8. Environment resolution, final portrait cleanup/export workflow, animation budget, body-template proportions, and horror boundaries. Portrait working canvas is 192 × 192; see the portrait-system section for agreed direction and remaining proposals.
9. Story (#122): what the relic is, who the knight commander really is, who caused the ambush (#107), how many major characters there are, and the dark elves' true aim. Quest log, missable quests and rewards (#123).

## References and concept history

- **Darkest Dungeon:** party strain, preparation, attachment, lasting costs, tactical cooperation. Inspiration rather than a recreation target.
- **Fear & Hunger:** vulnerability, consequential encounters, dangerous curiosity, and knowledge as progression.
- **Greed & Darkness:** dark pixel-art atmosphere and first-person presentation; movement and combat are not the intended template.
- Prior conversation mockups explored a flooded chapel, strained party portraits, and a map, then a grittier exploration/combat interface. They are mood and layout studies, not final assets or binding specifications; image files have not yet been added to this repository.
- Earlier title candidates included What Knowledge Costs and Below the Last Light. No release title has been chosen.
