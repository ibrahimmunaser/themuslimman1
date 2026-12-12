import json
from pathlib import Path

pack = json.loads(
    Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\assets\i18n\id.json")
    .read_text(encoding="utf-8")
)
ui = pack["ui"]
for k in [
    "guest", "briefing", "briefings", "flashcards", "featurePracticeReviewDetail",
    "includedNotes", "includedReadingNotes", "completeSeerahOfProphet",
    "completedCourseShareText", "theMuslimMan", "quiz", "slides", "infographics",
    "mindmap", "mindmaps", "practiceReview", "featurePracticeReview",
]:
    print(f"{k}: {ui.get(k)!r}")
