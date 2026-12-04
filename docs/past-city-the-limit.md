# The past city: the limit (H07)

Claude, 2026-12-03, at the owner's request ("Design H07"). **A proposal for the
owner's review; nothing here is built.** It follows the built donor reveal
([H05–H06](past-city-donor-reveal.md)) and closes chapter 3, *Dependence exposed*.
The beat map's H07 ([beat map](playable-story-beat-map.md)) asks for one thing above
all: **show that donor abuse and awakening are related but different problems.**

H05 taught the player that the healing costs donors. H07 teaches the second, larger
danger in the [approved story](approved-relic-story.md): every permanent connection,
however gentle and fair, strengthens the sleeping god's hold. Even a clinic that
takes only volunteers is part of it. And the Keepers, who warn about this, have
been keeping a share of the flow for themselves.

**What the player should feel:** "Stopping the abuse isn't enough. Everyone who's
connected is part of the danger, and the people warning us aren't clean either."

## The pulse: how chapter 3's last act begins

Built today: once H05 is over, a row says treatment sites have started failing
together and the Keepers are asking questions. H07 starts there.

The next time the party arrives on the Square, the city feels a **pulse**: every
connected basin runs cold, then too warm, at the same moment, and people who were
treated look up together as if someone had said their name.

- **Heroes the Sanctuary strengthened feel it too.** The card names them: "Mara and
  Rook feel it under the breastbone." It's a line of text only, with no penalty: the
  approved story rules out harming them after the fact for an uninformed choice. It
  should still make the player uneasy about their gifts.
- If the clinic was connected in H04, its healer reports that her patients seized all
  at once. Even the people who took only volunteers felt it.
- A Keeper comes to the Square for the first time: **the Keeper representative**, the
  beat map's recurring role (name open; working label "the Keeper"). A plain grey
  mantle, and a face that's older than it looks. Their ancestry stays open: the story
  doc (2026-12-03) says the city's dark-elf founders aren't to be identified with the
  Keepers. They ask for the party's help, because
  the party has walked parts of the network nobody else has.

## H07, "The limit": the Keepers' Watch

One story mission, one attempt, like every story mission.

- **Who asks:** the Keeper. "Something is listening down the channels. I need to
  know how many places it can hear through. Come and see what I measure."
- **The floor:** the Keepers' Watch in the past (new area `past_watch`): older dark
  fitted stone with deep recesses, the same place the party searched as a ruin (the
  boundary controls, the Sealed Temple's second find). Cavern looks for now, as in
  the present. **No vampires or soldiers.** The enemies are things the pulse is drawing
  up from below (the City's Choir of One and Hollow Interval: the sleeper's
  influence, not altered patients). They come thicker near the instrument.
- **What's down there:**
  1. **The boundary instrument:** the working original of the controls found in
     the ruins. The Keeper reads it aloud. One mark for each permanent connection in
     the city: the Court's baths, the Sanctuary, the clinic if it was connected. The
     marks have been climbing for years, and the last one, this week, made the whole
     instrument hum. "It isn't the donors. Each connection, however gentle, is a
     place it can hear us from. Enough of them, and it wakes."
  2. **The Keepers' own chamber:** behind a door the Keeper didn't mean to show
     them. A quiet room, a small steady flow, and a list of names going back
     centuries. The Keeper's name is near the top. They're three hundred years old,
     sustained by the flow they ask everyone else to limit. They don't deny it:
     "Someone has to remember how this works."
- **The choice** at the instrument, after both are seen:

  | Choice | What happens | What it costs |
  |---|---|---|
  | **Cut a connection** | The Keeper shows the party how to seal one site at the instrument: the clinic if it was connected, otherwise one of the Court's bath-houses. The hum drops. | The people who used it lose their healing. If it's the clinic, the poor wards go back to ordinary medicine and its healer won't forgive the party. If it's the baths, the Court is angered. Keepers: trusted. |
  | **Move the patients** | The party helps carry the clinic's patients (or the bath-house's) to the Keepers' small flow at the Watch. Nobody loses their healing outright, but the small flow is slower, and the site stays connected. | The hum doesn't drop. The Keepers think the party flinched. The public-healing movement is grateful. |
  | **Make the Keepers give theirs up** | Confront the Keeper over the chamber. They seal their own chamber: one connection fewer, and the Keepers will age from now on. | The Keepers resent it, and the Keeper pays personally (the approved story: severance costs the Keepers their renewal too). The movement hears of it and grows bolder. |

- **The three outcomes:**
  - **Done:** one of the three choices, then back up to the Square.
  - **Abandoned:** the Keepers act alone, and harder. They seal the clinic (or the
    baths) themselves, without moving anyone, and patients die in the night. The
    facts are still learned: the Keeper tells the party what they found.
  - **Beaten:** carried out, as always. The Keepers act alone, as above.
- **Chapter 4 begins** once H07 is resolved: the card for *Siege* (the breach opens
  at the outer ward; barricades on the Square). Chapter 4 itself is a later design.

## A second count: connections

H05 introduced the first count: **renewals**, the city's draw on its donors. H07
introduces the second: **connections**, how many permanent links the network has.
They're deliberately separate, which is the point of H07.

| | Renewals (donors) | Connections (awakening) |
|---|---|---|
| What raises it | Every amplified treatment, gift and rescue | Connecting the clinic (H04); later, any new site |
| What lowers it | Nothing: what was drawn stays drawn | Cutting a site, or the Keepers giving up their chamber (H07) |
| What it does later | Fewer defenders at the breach (H08), fewer reach shelter (H09), Decimus's fate | How much comes up through the breach (H08), how close the god is to waking at the finale |
| Endings | Layer 2: how bound the party is to the relic | Layer 2 and 3: shared use grows it; containment and severance cut it |

Starting value: 3 (the Court's baths, the Sanctuary, the Keepers' chamber), +1 if
the clinic was connected. Placeholder numbers. Like renewals, it's never shown as a
score. The instrument shows it as marks, and later the breach shows it as creatures.

## Faction standings after H07

H03–H07 have now each touched a faction. A small record keeps them for chapters 4–5
and the endings, as words, not points:

- **The Court:** hostile, exposed, bargained or promised (H05), angered (H07 baths).
- **The Keepers:** trusted (cut), wary (moved), resentful (confronted), or acting
  alone (abandoned/beaten).
- **The public-healing movement:** grateful (moved), bold (confronted), betrayed
  (clinic cut), or as the clinic left it (H04).

## Building it

| Need | Reused | New |
|---|---|---|
| The pulse | The chapter card on the Square | Text naming gifted heroes (`past["gifts"]`) |
| The Keeper | City-map rows, conversation text | Name, later a portrait (ChatGPT, #352 part B adds it) |
| The mission | Story-mission pattern (`PastCity.MISSIONS`, one attempt) | Area `past_watch`; quest `past_limit`; package with the instrument and the chamber |
| The choice | Event choices with quest flags | `past["links"]`, `past["factions"]` |
| Chapter 4's card | `advance_chapter` | The siege card |

About the size of H05.

## Decisions for the owner

1. **The pulse touches the gifted heroes** as a line of text only, with no penalty
   (recommended)? Or a small lasting effect, such as hearing the pulse at camp?
2. **The Keeper's name and ancestry.** Working label "the Keeper"; three hundred
   years old. Ancestry open (not assumed to be one of the city's dark-elf founders).
3. **The three choices:** cut a connection, move the patients, or make the Keepers
   give up their chamber (recommended as written)?
4. **Abandoned or beaten:** the Keepers cut a site themselves, harshly, and people die
   (recommended: it makes walking away cost something)? Or nothing changes?
5. **The second count (connections),** kept separate from renewals (recommended:
   it's what H07 is for)?
