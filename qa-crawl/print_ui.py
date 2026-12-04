import json
ui = json.load(open(r"seerah-mobile/seerah_app/assets/i18n/id.json", encoding="utf-8"))["ui"]
keys = [
    "navSeerah", "navProgress", "navHome", "navLessons", "navResources",
    "navReference", "lessons", "resources", "references", "reference",
    "freeSample", "searchPartsEllipsis", "noPartsFound", "tryDifferentSearch",
    "briefing", "keyFacts", "flashcards", "quiz", "progress", "settings",
    "studied", "completed", "parts", "back", "cancel", "close", "retry",
    "continueLabel", "welcomeTitleLine1", "briefingPartN", "keyFactsPartN",
    "flashcardsPartN", "quizPartN", "flashcardQuestion", "flashcardAnswer",
    "quizUnavailable", "flashcardsUnavailable",
    "myProgressTitle", "courseMap", "quickLinks", "learningTips",
    "partsStudied", "quizzesLabel", "quizzesPassed", "quizHistory",
    "seeAllScores", "certificate", "viewRequirements", "unlockFullProgress",
    "deepenUnderstanding", "familyHousehold", "wivesOfProphet",
    "childrenOfProphet", "timelineOfSeerah", "battlesExpeditions",
    "miraclesAndSigns", "placesAndMaps", "tribesAndLineage",
    "noResultsFound", "historicalNote", "freeSample", "navSeerah",
]
for k in keys:
    print(f"{k}: {ui.get(k, 'MISSING')}")
