# The past city: the donor reveal (H05–H06)

Claude, 2026-12-03, at the owner's request ("Design H05–H06"). **Owner approved the recommendations on 2026-12-03 and it is built** (see "Built" below). It continues the built chapter 2
([chapter 2 doc](past-city-chapter-two.md), "Built" and "Owner's answers") and
replaces that doc's first sketch of H05–H06 (sections 4–5), which used the mother
as the willing donor. The owner has since kept her separate.

It follows the [approved story](approved-relic-story.md): benefits come before
the explanation, nobody is harmed after the fact for an earlier uninformed choice,
and the cost comes from one consistent process. It also follows the
[endings outline](story-endings-outline.md): what happens here feeds the endings.

**What the player should feel:** "I've been using it too, and now I know who paid."
Then, at the next recovery: "Do I keep using it?"

## Where chapter 3 stands when H05 begins

Built: the chapter 3 card (checkpoints; orderlies leading grey-faced people in
through the Sanctuary's side door). The Square now has one stall, and the side door
is locked and watched.

New in this design: two people the party already knows are missing.

- **The stallholder, Decimus,** who has weighed the party's coins since chapter 1.
  His son is in the watch. Decimus has gone in through the side door to give, so
  that if his son is carried back wounded he'll be treated first. His wife, Livia,
  minds the last stall and asks the party to find him. He's **the willing donor**.
- **One of the party's own rescues.** If H03 was done, Brennus (one of the two
  defenders the party carried out) hasn't returned to the walls: "the defence needs
  it," the orderlies told him. If H03 failed, it's a boy from the refugee tents
  instead. He's **the coerced donor**.

## H05, "Behind the Sanctuary"

One story mission, one attempt, like the others.

- **Who asks:** Livia at the stall ("Find him. Just tell me he's well"). If the
  clinic was connected or funded in H04, its healer adds that her missing patients
  went the same way, and she shows the party the service channel the clinic's pipe
  runs beside. That gives an easier way in: the first locked door is already open.
- **The floor:** the Sanctuary's rear service wing (new area `past_rear_wing`, a short
  floor under the temple). It uses the Jail/Undercroft looks until ChatGPT's
  Undercroft art arrives (#352). Its checkpoints are the existing key puzzles. The
  enemies are orderlies' creatures and, at the end, a Court vampire.
- **What's down there, in order:**
  1. **The donor rolls:** a long ward of cots and bronze basins, with channels running
     up into the temple. People lie in rows. No one is being hurt in front of the
     player; it's quiet, orderly and wrong.
  2. **Decimus, the willing donor.** Grey and tired, and glad to see them. He won't
     leave: "My boy's on the wall. If they bring him back, he goes first. That's what
     I'm buying." The player can only talk with him and leave him. Whether he lives
     comes later, and depends on how much the city's donors are drawn (section 5).
  3. **Brennus (or the refugee boy), the coerced donor.** Strapped down, protesting
     weakly. This is the H05 choice (below).
  4. **The ledger,** on the warden's desk at the end of the ward. It lists every
     treatment by date and name, and the party's own entries are there: "Visitors
     from the archway: 9 renewals, drawn from the rolls", gifts and rescues included.
     **This is where the hidden cost lands.** It's the Court's record of its own
     process. It names no new victim for each click, and it does nothing to the
     heroes' bodies after the fact (the beat map forbids that). The same page shows
     the Court's officers renewed far more often than anyone else.
  5. **A blood-starved noble** keeps the rolls: the first Court vampire the party
     meets in the past (the existing `blood_noble` enemy). The Undercroft's vampires
     in the present now have a face and a history.
- **The choice about the coerced donor** (at his cot, after the noble's fight or
  instead of it):

  | Choice | What happens now | What it changes later |
  |---|---|---|
  | **Free him** | Fight the noble; he walks out with the party (an escort, like H03). | `court = "hostile"`: the Court remembers. Treatment still happens (the attendant insists), but the Court's people stop helping the party in chapter 4. |
  | **Take the ledger to Father [name]** | He stays for now. The party carries the ledger out. | `court = "exposed"`: the public-healing movement makes it public; in chapter 4 the crowd frees him, and the movement grows stronger (toward the shared-use ending). |
  | **Bargain for him** | Pay 100 gold, or promise the party to the breach (H08). He's released into the attendant's care. | `court = "bargained"`: the Court keeps its rolls, and the party owes it. In H08 the Court holds them to the promise. |

- **The three outcomes** (as every story mission):
  - **Done:** the choice above is made and the party climbs back up.
  - **Abandoned:** the party climbs up before choosing. He stays on the rolls; the
    ledger was still seen if they reached it.
  - **Beaten:** the Court's own orderlies carry the party out, and the Sanctuary
    treats them. The ledger gains another line. He stays on the rolls.
- **The facts are never lost.** If the party never reached the ledger (abandoned or
  beaten early), the attendant tells them anyway in H06, because she believes in
  it. The reveal doesn't depend on winning.

## H06, "The next recovery": the first informed choice

After H05 resolves, the attendant is waiting at the Sanctuary. She doesn't deny any
of it: "Every one of them chose, or was chosen by someone who had the right to. If
you refuse, what they gave is wasted." She's sincere, not sinister.

From then on the Sanctuary row offers three things, **with the cost written on each
button**:

| Choice | What it does | What it costs |
|---|---|---|
| **The Keepers' small flow** | Half health back; bleeding, sickness and venom end. Lasting injuries stay. No gift. | Nothing anyone else pays. Free. |
| **Amplified renewal** | Everything heals, injuries too, and the open lasting gift (which still grows with use). | "Drawn from the rolls: 10 so far." Adds to the count. |
| **The lodging house** | As built: a night's rest, old injuries stay. | 12 gold |

- The small flow is the Keepers' original, regulated use (approved story). It's
  enough to keep going, so refusing amplified renewal never blocks the story.
- **Being carried out** still uses amplified renewal (rule B), and now the player
  knows it. A party that would rather not draw on the rolls has a reason to abandon
  a mission before it goes badly. That's the trade-off the one-attempt rule set up.
- **The gift keeps growing.** The owner wants it more tempting the more the relic
  is used, also after the reveal, so the button can show the next size: "+3 maximum
  health". Bigger temptations, such as a gift paid for by a named companion (the
  owner's +4 / -2 example), belong to chapters 4–5.

## What the count does later

The count of renewals (`treatments`, all of them, before and after the reveal) is
the city's draw on its donors. It's shown as people, never as a good/evil score:

- **Chapter 4, the breach (H08):** the donors are also the city's workers and
  defenders. A high count means fewer defenders on the wall beside the Shield Wall.
- **Chapter 5 (H09):** fewer people strong enough to reach shelter in the sanctuary,
  so fewer of them survive into the present finale.
- **Decimus:** he survives if the count stays low; above a threshold, Livia is
  alone at the stall in chapter 4. Thresholds are placeholders for later tuning.
- **Endings:** the count is layer 2 of the [endings outline](story-endings-outline.md).

## Building it

| Need | Reused | New |
|---|---|---|
| The mission | Story-mission pattern from chapter 2 (`PastCity.MISSIONS`, one attempt, settle) | Area `past_rear_wing`; quest `past_rear_wing`; package with the rolls, the ledger and the cot |
| Locked doors | Key puzzles (`Puzzles`, the Jail's `ensure`) | The healer's open first door |
| The noble | `blood_noble` (VAMPIRE tactic, smells blood) | None |
| Freeing him | H03's escort | None |
| Sanctuary choices | The city map's rows | A third Sanctuary row type; `renew_limited` |
| People | `CampState.past` | `past["court"]`, `past["people"]` (Decimus, the coerced donor) |

About half of chapter 2's size, plus check cases for every outcome.

## Built, 2026-12-03 (Claude)

The owner took the recommendations ("Yes, build it"): Decimus, Brennus, the small flow
as proposed, the H03 girl's mother left out. Father [name] still has no name, so the
game says "the clinic's people" for now.

- `scripts/past_city.gd`: story mission `REAR` (area `past_rear_wing`, Court thralls
  and nobles), `coerced` (Brennus if he came back from H03, else Gaius), `fill_in`
  (the events' names and the ledger's count), `settle` records `past["court"]`
  (hostile / exposed / bargained / promised), `reveal_talk` (H06, once, also after an
  abandoned or beaten H05), `renew_limited` and `drawn_text`.
- Data: events `quest_past_rolls` (Decimus), `quest_past_donor` (the cot: free,
  expose, buy release for 100 gold, promise the breach), `quest_past_ledger`; package
  `past_rolls` (guarded by a blood-starved noble).
- Main: `_past_event_text` fills the H05 events in (a copy); the Sanctuary's
  `sanctuary_small` row; the attendant's piece after the chapter card.
- Simplified: freeing the donor doesn't make him an escort (he walks out with the
  party), and the clinic healer's way in is text only. The noble guards the ward
  whichever choice the party makes. Later effects of the count and of the Court's
  stance (H08/H09, Decimus's fate) are recorded, not used yet.
- Check: `tools/past_city_check.gd` (81 passes).
- Next: [H07, the limit](past-city-the-limit.md) (proposal).

## Decisions for the owner

1. **The willing donor:** Decimus the stallholder, giving so his son in the watch is
   treated first (recommended: someone met since chapter 1)? Or someone else?
2. **The coerced donor:** Brennus, one of the party's own rescues, if H03 succeeded
   (recommended: it makes the Court's "the defence needs it" personal)?
3. **The small flow:** half health, no injury cure, free (recommended)? These are
   placeholder numbers.
4. **The third faction's leader:** "Expose it" needs a name for Father [name].
5. **The girl from H03:** if the triage stood, should her mother also be on the
   rolls, having given to buy her daughter's place? It makes that choice hit harder;
   I'd leave it out to keep the cast small.
