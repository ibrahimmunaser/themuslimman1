import json
from pathlib import Path

root = Path(r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app")
pack = json.loads((root / "assets" / "i18n" / "id.json").read_text(encoding="utf-8"))
ui = pack["ui"]
keys = [
    "navQuran", "navSalah", "qiblaShort", "continuePartNamed", "nextPrayer",
    "prayerTimesUnavailable", "welcomeTour", "alreadyLearningPrompt",
    "oneTimePayment", "getFullAccess", "includedCancelAnytime",
    "createAccountSyncDevices", "forgotPasswordPrompt", "sendResetLink",
    "resetLinkSent", "resetLinkHint", "backToSignIn", "resetEmailFailed",
    "freePartStartDescription", "getTheFullCourse", "lockedNavBody",
    "currentPassword", "enterCurrentPassword", "newPasswordField",
    "atLeast8Chars", "confirmNewPassword", "reenterNewPassword",
    "passwordsMatch", "passwordsDontMatch", "updatePasswordButton",
    "passwordUpdatedSuccess", "saving", "couldNotUpdatePassword",
    "currentPlan", "individualPlan", "familyPlan", "lifetimeAccess",
    "renewsOn", "cancelsOn", "billedViaAppStore", "billedViaPlayStore",
    "accountSettings", "exitGuestMode", "exitGuestModeQuestion",
    "faqQPayment", "faqAPayment", "legalLastUpdated", "couldNotOpenEmailApp",
    "namesListed", "namesAlsoIn", "hijriMonth8", "imanHeartQuran",
    "navSeerah", "account", "duaTabTitle",
]
for k in keys:
    v = ui.get(k)
    print(f"{k}: {v!r}"[:160])
