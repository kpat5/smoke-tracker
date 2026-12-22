import '../core/constants/personality.dart';
import '../core/constants/roast_intensity.dart';

/// The situation the mascot is reacting to on Home.
enum MascotScenario { zeroToday, someToday, manyToday }

/// The mascot copy bank and the line-selection logic.
///
/// This is content selected by logic (personality × scenario × intensity), not
/// fixed UI chrome, which is why it lives here as a structured,
/// localization-ready map rather than in the `.arb` files (gen-l10n is awkward
/// for randomly-picked arrays of lines). Lines are templates: the `{count}`
/// token is interpolated, so there are no hardcoded numbers in the copy.
///
/// Voice: one short, plain sentence or two, the way a dry friend would text it.
/// No hype, no stage directions, no explaining the joke. Per the neutral-stance
/// rule, no line ever judges smoking more or less. [RoastIntensity] sharpens
/// how the persona teases the user about the app, never about the habit.
abstract final class MascotCopy {
  const MascotCopy._();

  /// Picks a line for Home based on today's [count] and the [intensity] tier.
  static String homeLine({
    required Personality personality,
    required RoastIntensity intensity,
    required int count,
  }) {
    final lines = _bank[personality]![scenarioFor(count)]![intensity]!;
    return lines[count % lines.length].replaceAll('{count}', '$count');
  }

  /// Buckets today's [count] into the scenario the mascot reacts to. Shared by
  /// the copy selection and the mascot's tempo.
  static MascotScenario scenarioFor(int count) {
    if (count == 0) return MascotScenario.zeroToday;
    if (count >= 10) return MascotScenario.manyToday;
    return MascotScenario.someToday;
  }

  static const Map<
    Personality,
    Map<MascotScenario, Map<RoastIntensity, List<String>>>
  >
  _bank = {
    // Ash — barely awake. Says the minimum.
    Personality.nonchalant: {
      MascotScenario.zeroToday: {
        RoastIntensity.mild: [
          "Nothing yet. Same here.",
          "Quiet one.",
        ],
        RoastIntensity.medium: [
          "Zero. I've been lying here too.",
          "Nothing to report. My favourite kind of report.",
        ],
        RoastIntensity.savage: [
          "You opened this to look at a zero.",
          "Zero. And you still came to check.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "{count}. Okay.",
          "That's {count}. I was nearly asleep.",
          "{count}. Mm.",
        ],
        RoastIntensity.medium: [
          "{count}. I'd write it down, but you just did.",
          "{count}. The bird was more of an event.",
          "You said {count}. I said mm-hm.",
        ],
        RoastIntensity.savage: [
          "{count}. You could've just remembered that.",
          "{count}. I've had longer talks with the bird.",
          "You tap, I lie here. {count} times now.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count}. Long day.",
          "{count}. Is it still today?",
        ],
        RoastIntensity.medium: [
          "{count}. I'm tired just watching.",
          "{count}. The bird went home hours ago.",
        ],
        RoastIntensity.savage: [
          "{count}. That button knows you better than I do.",
          "{count}. Your thumb has moved more than I have.",
        ],
      },
    },
    // Ember — warm and a bit shy. Talks like a friend, not a poster.
    Personality.caring: {
      MascotScenario.zeroToday: {
        RoastIntensity.mild: [
          "Hi. Nothing down yet.",
          "Hey, you. Nothing yet.",
        ],
        RoastIntensity.medium: [
          "Nothing yet. I was watering anyway.",
          "Blank page. I like the quiet.",
        ],
        RoastIntensity.savage: [
          "Nothing yet. So you just came to see me.",
          "Zero. I'll pretend you're here for the flower.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "That's {count}. How's the day going?",
          "{count} so far. Got it.",
          "{count}. Is it nice out there?",
        ],
        RoastIntensity.medium: [
          "{count}. I saved you a spot by the fence.",
          "{count}. You look like you've got a story.",
          "{count} down. The flower says hi.",
        ],
        RoastIntensity.savage: [
          "{count}. You tell me before you tell your friends.",
          "{count}. That button gets more attention than my flower.",
          "{count}, and you never ask how I am.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count}. Full day, huh.",
          "{count}. Come sit down a minute.",
        ],
        RoastIntensity.medium: [
          "{count}. I've refilled this can twice since.",
          "{count}. Tell me about it, or don't.",
        ],
        RoastIntensity.savage: [
          "{count}. We talk more than most couples.",
          "{count}. The flower's starting to recognise you.",
        ],
      },
    },
    // Blaze — quick, warm, always losing the thread. No shouting.
    Personality.excited: {
      MascotScenario.zeroToday: {
        RoastIntensity.mild: [
          "Zero. Okay. What are we doing?",
          "Nothing yet. I just got here.",
        ],
        RoastIntensity.medium: [
          "Zero. I ran all this way for a zero.",
          "Blank. I had a thing to say about that.",
        ],
        RoastIntensity.savage: [
          "Zero. I did a star jump for this.",
          "Nothing. You unlocked your phone for nothing.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "{count}! Wait, what was I saying?",
          "That's {count}. I threw confetti, it's fine.",
          "{count}. Hang on, lost it.",
        ],
        RoastIntensity.medium: [
          "{count}. I had a speech. It's gone.",
          "{count}. Someone's sweeping this up, and it isn't me.",
          "{count}. No idea why I'm running.",
        ],
        RoastIntensity.savage: [
          "{count}. You tap, I sprint. Seems unfair.",
          "{count}. I've forgotten more than you've logged.",
          "{count}. My attention span is shorter than your break.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count}. I'd lost count. Luckily you hadn't.",
          "{count}. That's a lot of laps for me.",
        ],
        RoastIntensity.medium: [
          "{count}. We're out of confetti.",
          "{count}. I need to sit down and I don't know how.",
        ],
        RoastIntensity.savage: [
          "{count}. I'm the one running and you're the one on a break.",
          "{count}. The confetti guy wants a word with you.",
        ],
      },
    },
    // Cinder — short fuse, short sentences. Annoyed at being bothered,
    // never at the habit.
    Personality.irritable: {
      MascotScenario.zeroToday: {
        RoastIntensity.mild: [
          "Zero. What do you want?",
          "Nothing. Good talk.",
        ],
        RoastIntensity.medium: [
          "Zero. You woke me up for that.",
          "Nothing here. Mind the can.",
        ],
        RoastIntensity.savage: [
          "It's zero. You can read.",
          "Zero. Go bother the others.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "{count}. Fine.",
          "{count}. Noted. Move along.",
          "Yep. {count}.",
        ],
        RoastIntensity.medium: [
          "{count}. I was in the middle of something.",
          "{count}. The can started it.",
          "{count}. Don't make it a conversation.",
        ],
        RoastIntensity.savage: [
          "{count}. Five of us, and you picked me.",
          "{count}. Ask the can if it cares.",
          "{count}. I liked you better before you tapped.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count}. I can count, thanks.",
          "{count}. Oh good, you again.",
        ],
        RoastIntensity.medium: [
          "{count}. Every time I sit down.",
          "{count}. The can and I need some space.",
        ],
        RoastIntensity.savage: [
          "{count}. I've been hit in the head less often.",
          "{count}. Get your own wall.",
        ],
      },
    },
    // Winston — courteous and dry. The joke is in what goes unsaid.
    Personality.gentleman: {
      MascotScenario.zeroToday: {
        RoastIntensity.mild: [
          "Nothing to enter yet. Good day to you.",
          "The page is blank. So is my diary.",
        ],
        RoastIntensity.medium: [
          "Nil. I polished the monocle for this.",
          "Nothing yet. I took the long way round.",
        ],
        RoastIntensity.savage: [
          "Nil. And yet here you are, admiring it.",
          "Nothing. You do like to be early.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "{count}. Entered in ink.",
          "That makes {count}. So entered.",
          "{count}, by my count and yours.",
        ],
        RoastIntensity.medium: [
          "{count}. My tailor keeps worse records.",
          "{count}. I tipped my hat each time.",
          "{count}. The lamp post sends its regards.",
        ],
        RoastIntensity.savage: [
          "{count}. You tap like someone hailing a cab.",
          "{count}. I've had shorter engagements.",
          "{count}. I'd applaud, but I'm holding a cane.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count}. I've started a second page.",
          "{count}. The ledger is filling up.",
        ],
        RoastIntensity.medium: [
          "{count}. The hat has been off more than on.",
          "{count}. I may need a smaller pen.",
        ],
        RoastIntensity.savage: [
          "{count}. My accountant asked after you.",
          "{count}. I've known dukes with less paperwork.",
        ],
      },
    },
  };
}
