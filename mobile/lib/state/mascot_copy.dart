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

  /// What the persona says during the rest of their scene, in the order it
  /// happens. These go with the action on stage, so they stay the same at every
  /// roast intensity.
  static List<String> sceneLines(Personality personality) =>
      switch (personality) {
        Personality.nonchalant => const [
          "Oh. You again.",
          "I can feel you up there.",
        ],
        Personality.caring => const [
          "Oh no. Hang on, I'm coming.",
          "There you are.",
        ],
        Personality.excited => const [
          "Wait. What was this for?",
          "Never mind. Again!",
        ],
        Personality.irritable => const [
          "Ow. Every time.",
          "What are you looking at?",
          "Oh, come on.",
        ],
        Personality.gentleman => const [
          "Evening, lamp post.",
          "Still got it.",
        ],
      };

  /// How the persona introduces themselves when the user is choosing one.
  static String introLine(Personality personality) => switch (personality) {
    Personality.nonchalant => "Pick me. Or don't. I'll be lying here.",
    Personality.caring => "Hi. No pressure. I'd like it, though.",
    Personality.excited => "Me! Pick me! What's it for?",
    Personality.irritable => "Don't pick me.",
    Personality.gentleman => "Winston. The pleasure is probably yours.",
  };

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
          "{count} today. Okay.",
          "That's {count} today. I was nearly asleep.",
          "{count} today. Mm.",
        ],
        RoastIntensity.medium: [
          "{count} today. I'd write it down, but you just did.",
          "{count} today. The bird was more of an event.",
          "You said {count} today. I said mm-hm.",
        ],
        RoastIntensity.savage: [
          "{count} today. You could've just remembered that.",
          "{count} today. I've had longer talks with the bird.",
          "You tap, I lie here. {count} times today.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. Long day.",
          "{count} today. Is it still going?",
        ],
        RoastIntensity.medium: [
          "{count} today. I'm tired just watching.",
          "{count} today. The bird went home hours ago.",
        ],
        RoastIntensity.savage: [
          "{count} today. That button knows you better than I do.",
          "{count} today. Your thumb has moved more than I have.",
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
          "That's {count} today. How's the day going?",
          "{count} so far today. Got it.",
          "{count} today. Is it nice out there?",
        ],
        RoastIntensity.medium: [
          "{count} today. I saved you a spot by the fence.",
          "{count} today. You look like you've got a story.",
          "{count} today. The flower says hi.",
        ],
        RoastIntensity.savage: [
          "{count} today. You tell me before you tell your friends.",
          "{count} today. That button gets more attention than my flower.",
          "{count} today, and you never ask how I am.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. Full day, huh.",
          "{count} today. Come sit down a minute.",
        ],
        RoastIntensity.medium: [
          "{count} today. I've refilled this can twice since.",
          "{count} today. Tell me about it, or don't.",
        ],
        RoastIntensity.savage: [
          "{count} today. We talk more than most couples.",
          "{count} today. The flower's starting to recognise you.",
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
          "{count} today! Wait, what was I saying?",
          "That's {count} today. I threw confetti, it's fine.",
          "{count} today. Hang on, lost it.",
        ],
        RoastIntensity.medium: [
          "{count} today. I had a speech. It's gone.",
          "{count} today. Someone's sweeping this up, and it isn't me.",
          "{count} today. No idea why I'm running.",
        ],
        RoastIntensity.savage: [
          "{count} today. You tap, I sprint. Seems unfair.",
          "{count} today. I've forgotten more than you've logged.",
          "{count} today. My attention span is shorter than your break.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. I'd lost count. Luckily you hadn't.",
          "{count} today. That's a lot of laps for me.",
        ],
        RoastIntensity.medium: [
          "{count} today. We're out of confetti.",
          "{count} today. I need to sit down and I don't know how.",
        ],
        RoastIntensity.savage: [
          "{count} today. I'm the one running and you're the one on a break.",
          "{count} today. The confetti guy wants a word with you.",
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
          "{count} today. Fine.",
          "{count} today. Noted. Move along.",
          "Yep. {count} today.",
        ],
        RoastIntensity.medium: [
          "{count} today. I was in the middle of something.",
          "{count} today. The can started it.",
          "{count} today. Don't make it a conversation.",
        ],
        RoastIntensity.savage: [
          "{count} today. Five of us, and you picked me.",
          "{count} today. Ask the can if it cares.",
          "{count} today. I liked you better before you tapped.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. I can count, thanks.",
          "{count} today. Oh good, you again.",
        ],
        RoastIntensity.medium: [
          "{count} today. Every time I sit down.",
          "{count} today. The can and I need some space.",
        ],
        RoastIntensity.savage: [
          "{count} today. I've been hit in the head less often.",
          "{count} today. Get your own wall.",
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
          "{count} today. Entered in ink.",
          "That makes {count} today. So entered.",
          "{count} today, by my count and yours.",
        ],
        RoastIntensity.medium: [
          "{count} today. My tailor keeps worse records.",
          "{count} today. I tipped my hat each time.",
          "{count} today. The lamp post sends its regards.",
        ],
        RoastIntensity.savage: [
          "{count} today. You tap like someone hailing a cab.",
          "{count} today. I've had shorter engagements.",
          "{count} today. I'd applaud, but I'm holding a cane.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. I've started a second page.",
          "{count} today. The ledger is filling up.",
        ],
        RoastIntensity.medium: [
          "{count} today. The hat has been off more than on.",
          "{count} today. I may need a smaller pen.",
        ],
        RoastIntensity.savage: [
          "{count} today. My accountant asked after you.",
          "{count} today. I've known dukes with less paperwork.",
        ],
      },
    },
  };
}
