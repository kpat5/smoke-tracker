# Smoke Tracker — Design Doc

## 1. Visual Direction (validated)

Warm cream background, rounded white cards, mild-orange accent color for the primary CTA button and active nav state. Two mascot shape directions were mocked up and both read well against this palette:

- **1a — Blob mascot:** a soft, simple rounded shape. Easier to animate/re-skin across the 4 personalities since the form is minimal.
- **1b — Wisp mascot:** a layered smoke-curl shape with a small secondary puff, slightly more distinctive and on-theme (literally shaped like smoke) but more complex to illustrate and re-skin 4 ways.

**Decided:** neither shape. The mascots are hand-inked stick figures (see section 2).

## 2. Mascot Art Direction

**Current direction:** each personality is a hand-inked stick figure with its own costume, colour and looping scene, played across the full width of Home. Ash is slung in a hammock, Ember waters a wilting flower, Blaze sprints through a confetti storm, Cinder loses a fight with a tin can, and Winston flips a top hat. The loops run 16 to 20 seconds and end where they begin. Nobody smokes, on any platform, to stay within the Google Play and App Store tobacco rules. The scenes live in `mobile/lib/features/home/widgets/persona_acts.dart`. The original brief is kept below.

The mockups currently use a generic emoji-style smiley face as a placeholder. **This needs to be replaced with an actual illustrated character** with its own distinct linework, expressions, and color treatment — not a system emoji — so the mascot reads as a designed character with a personality, not a placeholder smiley. Each of the 4 personalities (below) should get its own expression/pose/color variant of whichever base shape (blob or wisp) is chosen, so switching personality in settings visibly changes the character, not just the copy.

## 3. Mascot Personalities & Copy Bank

One flexible mascot character with **4 selectable personality skins**, chosen at onboarding and changeable anytime in settings. A **roast intensity** slider (mild / medium / savage) modulates wit within whichever personality is chosen — but at no setting does any personality cross into judgment about quitting or continuing (see the neutral-stance rule in `mvp-project-brief.md`).

**Speech:** personas talk in speech bubbles during their scene. The first line of each loop is about today's count; the rest go with the action, such as Winston greeting a lamp post. Logging a cigarette gets a spoken reply straight away.

**Voice:** one or two short, plain sentences, the way a dry friend would text. No hype, no all-caps, no explaining the joke. Roast intensity goes from a gentle nudge to properly rude, always about the user and never about the habit. No line promotes smoking or argues against it.

| Persona | Voice | Example |
|---|---|---|
| Ash | Barely awake, says the minimum | "4 today. The bird was more of an event." |
| Ember | Warm and a bit shy | "4 today. You look like you've got a story." |
| Blaze | Quick, always losing the thread | "3 today. I had a speech. It's gone." |
| Cinder | Short fuse, annoyed at being bothered | "4 today. The can started it." |
| Winston | Courteous and dry | "4 today. I tipped my hat each time." |

The full bank is in `mobile/lib/state/mascot_copy.dart`.

## 4. Screens & Flow

**Onboarding (once):**
Four swipeable, skippable pages laid out like Home, each hosted by a persona: what Drag is (Winston), what it does (Blaze), no judgement (Cinder), and pick your persona with a live preview. The pick opens Home. Price and roast intensity stay in Settings.

**Home (Tab 1):**
One picture in the persona's colours. The persona's scene plays edge to edge with their speech bubbles in the sky above, and the ground below carries today's count, hand-drawn tally marks and spend. Then price and trigger (changing the price or its currency here saves it to Settings, so it holds for every later log; the trigger is for one log only), one large "I just smoked" button, and a smaller "Log earlier ›" link. There is no entries list on Home, so the one-tap action stays the point of the screen.

**Entries (Tab 2) — new:**
The full scrollable log, in the persona's colours. The persona peeks over the ground at the top with a line about it. Below, each day has its name, tally marks and spend, then an inked sheet of entries: each row shows the trigger's icon and name, time, any note, and cost. Tapping a row opens it for edit (time, trigger, note) or delete. This is also the natural home for a search/filter control later (by trigger tag, by date range) without crowding Home.

**Quick-log modal:**
Two depths. Tap once = saved instantly with `occurredAt = now`. Expand for more: time picker (shortcuts for "earlier today" / "yesterday" + full picker), trigger tag chips, optional note. All fields beyond the single tap are optional. Accessible from both the Home CTA and the "Log earlier ›" link (the latter opens it pre-expanded to the time picker).

**Stats (Tab 3):**
Time-range switch (week / month / all-time) → charts for count over time, cost over time, breakdown by trigger tag, time-of-day/day-of-week patterns. Weekly recap (shareable card) surfaces here, either auto-prompted when a new week completes or generated on demand.

**Settings (Tab 4):**
Laid out like Home: the persona's scene plays on top, and picking another portrait or roast intensity below changes it on the spot. Choose to give the price per cigarette, or per pack with the number in it, and edit it and its currency (with a note that past entries keep their original cost and currency; totals never add different currencies together) → change mascot personality/roast intensity anytime → export data as CSV → delete account/data → short "why this app is neutral" statement.

**Bottom nav: Home / Entries / Stats / Settings** — four tabs total, so the entries list gets its own dedicated space instead of competing with Home's single-action purpose.
