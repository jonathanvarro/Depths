# The past city, chapter 2 and the donor reveal

Claude, 2026-12-03, at the owner's request ("Design chapter 2"). **A proposal for the
owner's review; nothing here is built.** The owner's answers (end of this doc) settle its open questions. It continues the built first slice
([crossing design](past-city-crossing-design.md), section "Built") and covers the beat
map's H03–H06 ([beat map](playable-story-beat-map.md)): chapter 2, *First losses*, and
the first half of chapter 3, *Dependence exposed*, where the player learns what the
Sanctuary's healing costs. H07 (the limit) and later chapters come after this.

It follows the [approved story](approved-relic-story.md), including the renewal rule
(lasting gains stay, sacrifices stay) and the owner's wish that the cost is discovered
after the benefit. Where ChatGPT's [compact rules](past-city-expedition-rules.md) and
[opening chapter](past-city-opening-chapter.md) disagree with what was built, this doc
picks one answer and lists it under "Decisions for the owner".

**What the player should feel:** chapter 2, "this power is saving people, but not
everyone gets it"; chapter 3, "I've been using it too, and now I know who paid".

## 1. One new rule first: the Sanctuary's lasting gift

The story asks for renewal that is tempting through small **permanent** gains, with
a limit. Today the Sanctuary only heals. The proposal:

- **Healing stays as built:** "Be treated" heals everything, lasting injuries too,
  as often as you like, until the reveal (section 4).
- **A lasting gift, once per story mission.** After each story mission resolves
  (done or failed), the Sanctuary can strengthen **one** hero once: **+2 maximum
  health** (a placeholder number), kept for good (`Companion.hp_bonus`, which levels
  and new expeditions don't reset). Ten story missions at most means +20 health
  across the whole party at most. Patrols, rests, crossings and reloads never give
  another. An unused gift doesn't pile up: the next mission replaces it.
- **Being carried out** heals as built and uses up that mission's gift if it's
  still unused (rescue is never a free upgrade).
- **Every amplified treatment is counted** (the built `treatments`, plus a new
  `drawn` for gifts). The player can't see the count until the reveal.

## 2. Chapter 2, "First losses"

**Starts when** the medicine errand is resolved (delivered or failed). A short card on
the Square: wounded defenders are carried past the fountain; an orderly asks people to
make room by the Sanctuary. Something has come up through the outer ward.

**The city map changes** (the list screen until the painted map arrives):

| Place | Chapter 1 | Chapter 2 |
|---|---|---|
| The Square | Stalls, haggling | Refugee tents where half the stalls were. The stall sells food and dressings only (oil and torches go to the watch). |
| The Sanctuary | A short queue | Wounded defenders go first. The party is still treated: "you fight for us." |
| The outer ward | Patrol | Patrol, plus H03 |
| The Public Infirmary | (not shown) | Opens: H04 |
| The mother and baby | At the fountain (new, see section 6) | At the fountain, the baby well. She now brings water to the queue. |

Both story missions are offered at once, in either order. **Chapter 3 starts when both
are resolved.** Neither has to succeed.

### H03, "A defence that works": the outer ward

- **Who asks:** a watch sergeant at the ward gate. Defenders are cut off in a cellar
  beyond the barricade; bring them back.
- **The mission:** a short floor in the outer ward (the existing `past_ward` area,
  with its own story site, like the errand). Find the cut-off defenders, then walk
  them back to the stairs. They follow the party as an **escort**, reusing the Rest
  Area builders' escort (`CombatState.escort`): foes can strike them, and the party
  can shield them. Two or three wounded defenders; at least one must reach the stairs.
- **Done:** back on the Square, the defenders are taken straight into the Sanctuary,
  ahead of the queue (the Court pays for its soldiers). A resident's daughter with a
  bad wound waits outside, turned away. **The choice:**
  1. **Let the triage stand.** The defenders are healed; the girl waits. Records
     `ward = "triage"`.
  2. **Give her your place.** She's treated now, and the party gives up this
     mission's lasting gift. Records `ward = "gave"`.
  3. **Pay the lodging house's healer for her** (40 gold): she's treated the
     ordinary way and will limp. Records `ward = "paid"`.
  The sergeant you fought beside (`defender`) survives in every case.
- **Failed (carried out):** the defenders are lost and the ward falls back to the
  barricade (`ward = "lost"`); the patrol goes on "at the barricade" instead. The
  sergeant is missing.
- **What it shows:** the Court's healing works, and the Court decides who gets it.

### H04, "Open the doors": the public clinic

- **Who asks:** the public-healing movement (the third faction; its name is still open)
  at the Public Infirmary, the same building whose routing records the party found in
  the ruins. Their clinic serves the poor wards with ordinary medicine, because the
  Sanctuary's channel stops at the Court's districts.
- **The mission:** a short floor in the waterworks under the Infirmary (new area
  `past_clinic`, Galleries/City looks). Carry a bronze channel fitting to the junction
  where the clinic's pipe was capped. Creatures are coming up the channels, more as
  the party gets close: a first hint that the network draws things.
- **At the junction, the choice:**
  1. **Connect the clinic.** Families in the poor wards are healed. Records
     `clinic = "connected"`. (Later, in H07, the clinic is one of the linked
     failures: wide sharing is dangerous even without abuse.)
  2. **Fund ordinary medicine instead** (60 gold, paid on return): the clinic stays
     off the network and stocked. Records `clinic = "funded"`.
  3. **Look closer first.** The seal at the cap has the same marks as the Keepers'
     boundary controls in the ruins, and they're warm. This adds a journal line
     (`clinic_seal`) and then asks 1 or 2. It costs nothing; it's for players who
     are already suspicious.
- **The clinic's healer** sees the party off with a line that matters later: "We take
  no one who doesn't offer. That's the whole difference." The movement is humane
  before it's shown to be flawed.
- **Failed (carried out):** the fitting is lost; the clinic stays capped and
  unfunded (`clinic = "lost"`).

## 3. Chapter 3 begins, "Dependence exposed"

**Starts when** H03 and H04 are both resolved. The card: checkpoints at the Square,
orderlies escorting grey-faced people into the Sanctuary's side door.

- The Square: checkpoints, donor escorts. The stall sells food only.
- **The mother is gone from the fountain.** A neighbour has the baby and says she
  "went to give, for him", and hasn't come back. Her shawl is on the fountain's rim.
  This is the absence the owner asked for; nobody says "donor" yet.
- The Sanctuary: treatment as before; a locked rear wing.

## 4. H05, "Behind the Sanctuary": the reveal

*Superseded 2026-12-03 by the [donor reveal design](past-city-donor-reveal.md): the mother is no longer the willing donor.*

- **The way in:** the neighbour asks the party to find the mother. Or, if the party
  helped the clinic, its healer asks them to find a missing patient. Either leads to
  the Sanctuary's rear service wing (new area `past_rear_wing`, a short floor under
  the temple: Jail/Undercroft looks, its doors locked with the existing key puzzles).
- **What's down there:**
  - **The donor rolls.** Cots, bronze basins, channels running to the temple above.
  - **The mother, a willing donor.** Weak, still giving for her son's continued
    renewal. She won't leave: "He's alive. That's what I bought." The player can
    sit with her and leave her be, or carry her out against her wish (she goes back;
    nothing is gained). **Her fate stays open** for later chapters.
  - **A coerced donor:** the sergeant from H03 if he's alive ("they said the
    defence needs it"); otherwise a refugee from the Square's tents.
  - **The ledger.** It lists the party's own treatments, by name: "Visitors from the
    archway: N renewals, drawn from the rolls", with the dates, every carried-out
    rescue included. **This is where the hidden cost lands.** It's a record of the
    Court's process, not an invented victim per click, and it changes nothing in
    the heroes' bodies (the beat map forbids retroactive damage).
  - **A blood-starved noble** keeps the rolls: the first Court vampire the party
    meets in the past. The existing `blood_noble` enemy fits, so the party connects
    the Undercroft's vampires to the people they're meeting.
- **The choice about the coerced donor:**
  1. **Free him.** Fight the noble; he walks out with the party. The Court marks
     the party (`court = "hostile"`): the Sanctuary still treats them (the attendant
     insists), but checkpoints later cost time or a fight.
  2. **Expose it.** Take the ledger to the public-healing movement. He stays for now,
     but the movement's outrage frees him in chapter 4 (`court = "exposed"`).
  3. **Negotiate.** Pay 100 gold or promise the party to the coming breach (H08); he's
     released into the attendant's care (`court = "bargained"`).
- **Failed (carried out):** the Court's own orderlies carry the party out, and treat
  them. The ledger records it. The coerced donor stays (`rear_wing = "lost"`); the
  facts are still learned (the ledger was seen), so the reveal never depends on winning.

## 5. H06, "The next recovery": the first informed choice

The next time the party comes back hurt, the Sanctuary offers three things, **with
the costs written on the buttons**:

| Choice | What it does | What it costs |
|---|---|---|
| **Limited treatment** (the Keepers' small flow) | Half health back, wounds and sickness end. Lasting injuries stay. | Nothing anyone else pays. Free. |
| **Amplified renewal** | Everything heals, injuries too, and this mission's lasting gift if it's unused. | "Drawn from the rolls." Adds to `drawn`. |
| **The lodging house** | As built. | 12 gold. |

- The attendant is sincere, not sinister: "If you refuse, what they gave is wasted."
- Being carried out still uses amplified renewal (rule B), and now the player knows it.
- **What `drawn` does later** (placeholders for chapters 3–4, not built here): the
  city's donors are also its defenders and workers, so a high count means fewer
  defenders at the breach (H08) and fewer people who live to reach shelter (H09). It's
  shown as people, never as a good/evil score.

## 6. Small changes to the built chapter 1

So that chapter 2 has someone to lose:

- **The mother and baby** (from ChatGPT's opening chapter). The first time the
  party visits the Sanctuary, a text scene: a mother waits with a feverish baby; the
  attendant takes him in; he's brought back well. After that, she's a line on the
  Square ("rocking a sleeping baby by the fountain"). No portrait needed yet.
- **The lasting gift** (section 1) applies from chapter 1: the errand opens the first.

## 7. What it reuses, and what's new

| Need | Reused | New |
|---|---|---|
| Three story missions | Quest packages per area (`QuestPackage.area`), short floors (`rooms`), the errand's pattern | Areas `past_clinic`, `past_rear_wing`; quests `past_ward_defence`, `past_clinic`, `past_rear_wing` |
| Escorting defenders | The Rest Area builders' escort | Escort dicts made by the mission, not CampState's builders |
| Choices after missions | `PastCityScreen` rows, conversation pages | A choice row type (two or three buttons) |
| Lasting gift | `Companion.hp_bonus` | A hero picker on the Sanctuary row |
| Chapters | `CampState.past["chapter"]` | `past["gift"]`, `past["drawn"]`, `past["outcomes"]`, `past["people"]` |
| Enemies | City creatures; `blood_noble` | None |
| Art | City, Jail and Galleries looks; #352's Undercroft and vampires when they land | None needed to play |

Rough size: about the same as the first slice again, plus a check in the style of
`tools/past_city_check.gd` that plays every outcome of each mission.

## Built, 2026-12-03 (Claude): chapter 2

Built to the owner's answers above. Numbers are placeholders.

- **Lasting gift** (`PastCity.give_gift`): after each story mission resolves (done,
  abandoned, or the ward's defenders lost), the Sanctuary row offers to strengthen one
  hero for good (`Companion.hp_bonus`). Size `1 + renewals / 3`, at most +4; every
  treatment, gift and rescue counts as a renewal. Being carried out closes an open gift.
  Healing at the Sanctuary stays unlimited.
- **One attempt** (`PastCity.MISSIONS`, `mission_in`, `objective_met`, `abandon`): the
  stair up from a story mission asks first ("Leave them to their fate?"); leaving
  fails it for good and keeps the finds. The medicine errand follows this rule now
  too. The Square's stairs down to story areas are barred unless that mission is
  under way (`barred_stair`); missions are taken on the city map.
- **Chapter 1 additions:** the mother and baby at the first Sanctuary visit, then a
  line on the Square.
- **Chapter 2** (`advance_chapter`, when the errand resolves): tents on the Square,
  the stall sells food and dressings only, defenders first at the Sanctuary.
  - **H03, Beyond the Barricade** (area `past_breach`, package `past_defenders`): find
    Tertia and Brennus; they follow as an escort (`past["escort"]`, struck in fights
    like the Rest Area builders). At least one back up the stair is success; the
    triage choice (let it stand / give your place, which spends the gift / pay a
    healer 40 gold) is made on the city map. All dead, abandoned or beaten: the ward
    falls, and the patrol holds "the barricade" instead.
  - **H04, The Clinic's Water** (area `past_clinic`, package `past_junction`): at the
    capped junction, look closer (the Keepers' marks; free), open it (`connected`), or
    fund ordinary medicine (60 gold, `funded`).
- **Chapter 3** starts with its card when both are resolved; the rest of it (the
  rear wing, the ledger, the informed Sanctuary choice) is the next design to build.
- The patrol now makes a fresh floor every time.
- Check: `tools/past_city_check.gd` (chapter 1 and 2, every outcome).

## Owner's answers, 2026-12-03

These replace the open questions this doc first ended with. Where they differ from
sections 1–6 above, the answers win; the sections get rewritten when chapter 2 is built.

1. **Lasting gifts are small, and grow more tempting the more the relic is used,
   also after the reveal.** Each amplified renewal the party has accepted makes the
   next gift a little bigger (for example +1, +1, +2, +2, +3 health; placeholder
   numbers), and the cost written on the button grows with it. Still one gift per
   story mission.
2. **Healing is tied to story missions unless there are side missions.** The patrol
   is a side mission, so Sanctuary healing stays available between missions, and the
   lasting gift stays tied to story missions.
3. **Story missions are one attempt (no walking back).** Each story mission ends one
   of three ways, and every way is final:

   | Outcome | People in the mission | The party's finds | The Sanctuary |
   |---|---|---|---|
   | **Done** | Saved, then the choice afterwards (triage, clinic, ...) | Kept | Normal |
   | **Abandoned:** the party climbs back up | Lost (defenders die, the clinic stays capped) | Kept | No treatment |
   | **Beaten:** carried out (rule B) | Lost | Lost | Healed by renewal, which draws on a donor |

   Walking away is a real choice: you keep your loot and avoid a renewal, but you
   leave people behind. After the reveal, abandoning can be the more decent choice at
   someone else's expense. To keep it fair, the briefing says plainly that there is
   one attempt, and the stairs up ask before leaving ("Leave the defenders to their
   fate?"). The built medicine errand changes to this rule too (today it stays open).
4. **The mother stays separate from the donor rolls.** H05's willing donor is someone
   else (to be written). The mother's later fate is its own scene.
5. **The patrol stays as built:** a repeatable side mission for XP, gold, equipment
   and gear mastery. It never moves the story and never gives a lasting gift.
6. **The third faction's leader:** "Father [name]" or "The Shepherd" (the owner's
   suggestions). Claude recommends Father [name], because a City enemy is already
   called the Marrow Shepherd. Name still to choose.

Mission outcomes feed the endings: see the [endings outline](story-endings-outline.md).
