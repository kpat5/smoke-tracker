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
/// rule, no line ever promotes smoking or argues against it: nobody celebrates a
/// number, pities it, or calls it high or low. [RoastIntensity] sets how hard
/// the persona goes at the user, up to properly rude, but never at the habit.
abstract final class MascotCopy {
  const MascotCopy._();

  /// Picks a line for Home based on today's [count] and the [intensity] tier.
  static String homeLine({
    required Personality personality,
    required RoastIntensity intensity,
    required int count,
  }) {
    final lines = _bank[personality]![scenarioFor(count)]![intensity]!;
    // A zero would always land on the first line, so those take turns by day.
    final turn = count == 0 ? DateTime.now().day : count;
    return lines[turn % lines.length].replaceAll('{count}', '$count');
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
          "Never mind. New idea!",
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

  /// What the persona says when they look in on the Entries tab.
  static String entriesLine(Personality personality, {required bool empty}) =>
      switch (personality) {
        Personality.nonchalant =>
          empty ? "Blank. I relate." : "It's all here. I skimmed it.",
        Personality.caring =>
          empty
              ? "Nothing here yet. I dusted it anyway."
              : "I put your days in order. Someone had to.",
        Personality.excited =>
          empty
              ? "It's empty! Or I'm holding it wrong."
              : "I read all of it! What was it about?",
        Personality.irritable =>
          empty
              ? "Blank page. Stop staring at it."
              : "Snooping on yourself. Classy.",
        Personality.gentleman =>
          empty
              ? "A blank book. How very you."
              : "Your memoirs. The plot is thin.",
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
          "Zero. I was asleep anyway.",
        ],
        RoastIntensity.medium: [
          "Zero. I've been lying here too.",
          "Zero. You could've asked the bird.",
        ],
        RoastIntensity.savage: [
          "Zero. You opened an app to look at nothing. Busy life.",
          "Nothing here. Much like your group chat.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "{count} today. Okay.",
          "{count} today. I was nearly asleep.",
          "{count} today. Mm.",
        ],
        RoastIntensity.medium: [
          "{count} today. The bird was more of an event.",
          "You said {count} today. I said mm-hm.",
          "{count} today. I'd react, but I'm lying down.",
        ],
        RoastIntensity.savage: [
          "{count} today. I've met hammocks with more personality.",
          "{count} today. You're the dullest part of my nap.",
          "{count} today. I'd remember you, but I'd have to try.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. Noted, eyes closed.",
          "{count} today. I heard you.",
        ],
        RoastIntensity.medium: [
          "{count} today. The bird left. I think it was you.",
          "{count} today. You keep tapping. I keep lying here.",
        ],
        RoastIntensity.savage: [
          "{count} today. You're why I pretend to be asleep.",
          "{count} today. Even the bird has somewhere to be.",
        ],
      },
    },
    // Ember — warm and a bit shy. At savage, says awful things kindly.
    Personality.caring: {
      MascotScenario.zeroToday: {
        RoastIntensity.mild: [
          "Hi. Nothing down yet.",
          "Hey, you. Nothing yet.",
        ],
        RoastIntensity.medium: [
          "Nothing yet. I was watering anyway.",
          "Blank page. The flower's been asking about you.",
        ],
        RoastIntensity.savage: [
          "Zero. So you came just to talk. Is nobody else in?",
          "Nothing yet. I told the flower you had friends. It laughed.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "{count} so far today. Got it.",
          "{count} today. How's the day going?",
          "{count} today. Is it nice out there?",
        ],
        RoastIntensity.medium: [
          "{count} today. The flower says hi.",
          "{count} today. You never ask about the flower.",
          "{count} today. You look like you've got a story.",
        ],
        RoastIntensity.savage: [
          "{count} today. I say this with love: the flower's better company.",
          "{count} today. I defend you to the others. It's exhausting.",
          "{count} today. You'd be my favourite if the plant died.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. All written down.",
          "{count} today. I'm keeping up, promise.",
        ],
        RoastIntensity.medium: [
          "{count} today. I've refilled this can twice since.",
          "{count} today. The flower knows your footsteps now.",
        ],
        RoastIntensity.savage: [
          "{count} today. It's not me, love. It's you.",
          "{count} today. I've run out of nice things to say about you.",
        ],
      },
    },
    // Blaze — quick, warm, always losing the thread. No shouting, and never
    // celebrates a number.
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
          "Zero. I forget everything, and you're the forgettable one.",
          "Nothing. You unlocked your phone for this. Bold.",
        ],
      },
      MascotScenario.someToday: {
        RoastIntensity.mild: [
          "{count} today. Wait, what was I saying?",
          "{count} today. Or was that my shoe size?",
          "{count} today. Hang on, lost it.",
        ],
        RoastIntensity.medium: [
          "{count} today. I had a speech. It's gone.",
          "{count} today. No idea why I'm running.",
          "{count} today. I knew your name a second ago.",
        ],
        RoastIntensity.savage: [
          "{count} today. I've forgotten you twice since you opened this.",
          "{count} today. I lost my train of thought. You never had one.",
          "{count} today. I had a roast ready, then I got bored of you.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. I'd lost count. You hadn't.",
          "{count} today. Did I already say that?",
        ],
        RoastIntensity.medium: [
          "{count} today. I need to sit down and I don't know how.",
          "{count} today. I had a joke here. Have you seen it?",
        ],
        RoastIntensity.savage: [
          "{count} today. That button gets more commitment than your exes did.",
          "{count} today. I'll forget you by lunch. Can't wait.",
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
          "It's zero. Reading isn't your thing, is it?",
          "Zero. Go bother someone who likes you. Take your time.",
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
          "{count} today. The can has more charm, and I kick it.",
          "{count} today. Five of us, and you picked me. Terrible taste.",
          "{count} today. I've kicked things I respect more than you.",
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
          "{count} today. I'd rather take the can to the head.",
          "{count} today. Get your own wall. And your own friends.",
        ],
      },
    },
    // Winston — courteous and dry. The politer it sounds, the worse it is.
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
          "Nil. A blank page. I see the resemblance.",
          "Nothing. How like your conversation.",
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
          "{count} today. I adjusted the monocle. Still {count}.",
          "{count} today. The lamp post sends its regards.",
        ],
        RoastIntensity.savage: [
          "{count} today. I've met lamp posts with better conversation.",
          "{count} today. I'd insult you properly, but I doubt you'd follow.",
          "{count} today. The monocle improves everything but you.",
        ],
      },
      MascotScenario.manyToday: {
        RoastIntensity.mild: [
          "{count} today. I've started a second page.",
          "{count} today. The ledger remains impeccable.",
        ],
        RoastIntensity.medium: [
          "{count} today. I may need a smaller pen.",
          "{count} today. The ink and I are on first-name terms.",
        ],
        RoastIntensity.savage: [
          "{count} today. I've sat through shorter operas, and liked them more.",
          "{count} today. I was raised not to say what I think of you.",
        ],
      },
    },
  };
}
