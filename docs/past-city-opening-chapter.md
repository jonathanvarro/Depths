# Past city, chapter one: The Open Fountain

Working title and design proposal, 2026-12-02 (#305/#122). **Not implemented or a
commission for finished art.** Built on the proposed [expedition rules](past-city-expedition-rules.md)
and approved [city identity/story](approved-relic-story.md). This is the opening
H01–H02 chapter, not the later donor reveal or siege. Rules awaiting approval are
assumptions here, not settled mechanics.

**Desired player response:** this is a place worth saving, and its power can help us.

Scope: one navigable bird's-eye overview, four usable sites, three recurring adult
NPC roles plus the baby, one short first-person mission and two resolved outcomes.
Aim for a short first session; a 15–25 minute target is a pacing estimate, not measured.

## Place and people

The overview centres on the familiar fountain outside the sanctuary. Pale stone,
worn red plaster, bronze fittings, shade cloth and water make a humane contrast with
the buried version. The old dark Keeper boundary remains visible below later work.
The city is not displaying exposed donor machinery or obviously sinister symbolism.

| Site | Player action | First-chapter purpose |
|---|---|---|
| Fountain square | Talk to the mother and a civic maintenance worker | Establish ordinary life and introduce the mission. A market can be visible without building a new trade economy. |
| Sanctuary/courtyard | Meet the attendant, witness treatment, choose recovery or renewal; use the return portal | Demonstrate the benefit and give clear navigation home. |
| Lodging house | Review party condition, use ordinary recovery and a separate local chest | Make refusing renewal workable. Explain that roster replacement requires going back to the surface. |
| Maintenance entrance | Read the briefing, prepare and commit to the mission | Enter a short first-person level using existing combat/exploration conventions. |

Recurring roles have no final names or portraits yet:

- **Attendant:** competent, busy and kind. Believes treatment is a civic achievement.
  Does not smirk, threaten or knowingly announce the future donor twist.
- **Mother and baby:** the baby survives an otherwise fatal condition through the
  sanctuary. A later ordinary interaction establishes them beyond their suffering.
  Their eventual cost revelation is outside this chapter, not a mandatory rescue arc.
- **Maintenance worker:** asks for help reaching a colleague stranded in the local
  waterworks. Their pride in the city's services gives civic life a practical voice.

The Court appears through a civic inscription and an orderly; the Keepers through
the older boundary; the shared-access movement through the public clinic's notice.
Do not deliver three faction manifestos on arrival.

## Play sequence

| Step | Player action | Presentation and result |
|---|---|---|
| 1 — Cross | Confirm passage at the existing opened portal. | Arrive at the same temple approach, now inhabited. A brief view identifies the running fountain and welcoming sanctuary. Preserve current expedition levels. |
| 2 — Orient | Select square, sanctuary or lodging in any order. | Short descriptions teach the safe overview and return route. The mother/baby scene waits until sanctuary entry; it does not require the player to navigate immediately to one prescribed hotspot. |
| 3 — Witness | Speak to the attendant at the treatment doorway. | A distressed mother waits; the baby receives treatment and recovers quietly. Later, she sits by the fountain holding a responsive child. No death spectacle and no stat reward for merely watching. |
| 4 — The offer | Inspect party recovery and select one hero for the optional renewal. | Show the actual recovery and lasting improvement clearly, without revealing the hidden donor cost. Preview the selected hero's before/after maximum health. Confirmation consumes this cycle's opportunity once; allow refusal and ordinary treatment. |
| 5 — Meet again | Talk to the mother at the square; ask the worker about the maintenance entrance. | An ordinary exchange about the child or finding a quiet place to sleep gives the family a life beyond the medical scene. The worker offers one practical mission. |
| 6 — Prepare | Read the mission brief and use lodging/pack as needed. | No timer punishes preparation. Warn that beginning this story mission commits to an outcome, and a withdrawal counts as failure. The briefing states both mission objective and known risk. |
| 7 — Enter the channels | Explore a short maintenance level, reach the stranded worker and operate a relief wheel. | Roughly 10–14 useful cells/rooms linked into a compact route, subject to actual map conventions. One controlled fight, a visible blocked route and a readable machinery choice; not a new escort-AI system. |
| 8 — Complete or be recovered | Open the safe route and leave with the worker; or withdraw/be defeated. | Success and failure resolve permanently as below. Defeat returns the party by carried-out rescue; voluntary withdrawal uses the route back without forced treatment unless beaten. |
| 9 — See the outcome | Return to the square and sanctuary. | Worker relationships, the fountain and dialogue reflect the outcome. The mission closes once, a new renewal opportunity becomes available, and chapter two gains a visible lead. No compulsory second treatment. |

### First mission: the lower channels

**Brief:** a civic worker is trapped beyond a damaged maintenance gate. Restore the
relief mechanism and bring them out before the next shift is sent down. No global
countdown: this is a bounded story attempt with tactical pressure inside encounters.

Recommended compact layout:

```text
Entrance/preparation threshold
        |
Blocked maintenance gate ---- side passage with a small creature encounter
        |                                      |
Stranded worker <---- relief-wheel room --------+
        |
Opened safe route back to entrance
```

Use existing creatures as clearly labelled stand-ins until local enemy choices are
agreed. Do not introduce vampires openly into normal civic maintenance merely to reuse
the Undercroft roster. The worker joins the departure outcome once the path is safe;
no autonomous pathfinding/escort combat is required for this design slice.

An optional maintenance recess shows pipes entering an older, sealed wall. It offers
an unexplained visual connection, not a document revealing the entire extraction
system. The living city's apparent order should survive this first mission.

| Outcome | Immediate consequences | Saved story consequence |
|---|---|---|
| Success | The worker returns; the fountain runs normally. Keep earned mission finds; receive a modest single reward. | Record rescued worker and restored route. They can appear later, but do not promise their final survival yet. |
| Withdrawal | The party returns with existing condition; the mission closes. The colleague is reported missing; supply to the fountain is reduced. | Record failed rescue/service disruption; chapter two continues with another accessible route. |
| Defeat | Defenders recover the party; sanctuary renewal is automatic. Lose unbanked mission finds, retain entry equipment under the proposed contract. No rescue stat bonus. | Same failed-rescue state plus rescue treatment recorded. Avoid confirming an unseen death if a later scene needs uncertainty. |

Failure changes a person/service, not an entire district in this introductory mission.
Later failures can lose districts once those stakes have been established. Success
and failure both expose every mandatory chapter-two lead; rewards and relationships
differ. Do not make a lost rescue an accidental campaign softlock.

## What chapter one leaves unanswered

Why can the sanctuary do what surface medicine cannot? Why are some older citizens
still youthful? Where do the bronze service channels go? Who decides treatment priority?
The player has evidence of benefit and ordinary civic pride, not a complete account.

The last beat can be an arriving group of wounded defenders, with the orderly asking
for space near the sanctuary. It introduces chapter two's pressure without turning
chapter one's streets into a battlefield or immediately revealing the donors.

The mother and child remain visible after the mission. Reserve their disappearance
and cost discovery for later. This chapter creates the relationship those scenes need.

## Boundaries and later implementation checks

Use temporary descriptive labels and retained/stand-in assets first. The overview
needs readable phone-scale targets, mouse/keyboard/touch navigation, safe-area layout
and nested Back. No new named companion, painted face, 3D character, currency, full
market or repeatable patrol is required. Nothing here changes existing live files.

Once the rules are approved, a scoped implementation must demonstrate:

- Any party can enter after the one-time opening; crossing and overview visits keep
  levels. Surface return/departure uses the existing reset boundary.
- Renewal previews the correct hero and can apply once per cycle; reloads and repeated
  clicks do not repeat gains. Refusing it leaves the chapter completable.
- Success, withdrawal and defeat each settle once and reach chapter two; rescue loses
  only the specified mission gains, does not clone gear and grants no extra stat bonus.
- Lodging, conditions, local stash, portal return and rescue treatment save/restore
  coherently. An old save with an opened gate can begin the chapter without replaying
  the three district finds.
- The family appears before any later cost reveal, ordinary dialogue can be revisited
  without repeating treatment, and factual introductions survive party changes.
- Real desktop and landscape-phone views are checked; no physical-iPhone performance
  claim follows from desktop captures.

Do not build chapter two, donor machinery or the final sacrifice before this opening
loop is understood and played. The next step is review of the compact rules, followed
by separate scoped implementation work rather than treating this document as code.
