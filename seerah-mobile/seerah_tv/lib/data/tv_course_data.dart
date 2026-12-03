/// The real 100-part Seerah course, grouped into 8 eras — ported from
/// seerah_app/lib/core/data/parts_data.dart (ERAS/PARTS), which is itself
/// static const data (not an API response), so it's copied here verbatim
/// rather than fetched. English-only for now: the phone app's per-language
/// titles/subtitles (titleAr, kPartTitlesFr, CoursePacks) aren't ported yet
/// — see the TV app's language-picker task.
class TvEra {
  final String id;
  final String name;

  const TvEra({required this.id, required this.name});
}

class TvPart {
  final int partNumber;
  final String title;
  final String subtitle;
  final String era;

  const TvPart({
    required this.partNumber,
    required this.title,
    required this.subtitle,
    required this.era,
  });
}

const List<TvEra> TV_ERAS = [
  TvEra(id: 'pre-islamic', name: 'Pre-Islamic Arabia'),
  TvEra(id: 'birth-early-life', name: 'Birth & Early Life'),
  TvEra(id: 'early-revelation', name: 'Beginning of Revelation'),
  TvEra(id: 'makkah-persecution', name: 'Makkah — Persecution'),
  TvEra(id: 'hijrah', name: 'The Hijrah'),
  TvEra(id: 'madinah', name: 'Madinah Period'),
  TvEra(id: 'campaigns', name: 'Major Campaigns'),
  TvEra(id: 'final-years', name: 'Final Years'),
];

const List<TvPart> TV_PARTS = [
  // Pre-Islamic Arabia
  TvPart(
    partNumber: 1,
    title: 'The Pre-Islamic Arabian Context',
    subtitle: 'Setting the Stage',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 2,
    title: 'Arab Tribes and Their Migrations',
    subtitle: 'Origins of a People',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 3,
    title: 'Political Structures in Pre-Islamic Yemen',
    subtitle: 'Kingdoms of the South',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 4,
    title: 'The Kingdom of Hirah',
    subtitle: 'A Persian-Arab Buffer State',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 5,
    title: 'The Ghassanids of Syria',
    subtitle: 'Arab Clients of Byzantium',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 6,
    title: "Makkah's Guardians Before Islam",
    subtitle: 'Custodianship of the Sacred City',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 7,
    title: 'From Monotheism to Idolatry',
    subtitle: 'How Arabia Lost the Faith of Ibrahim ﷺ',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 8,
    title: 'The Religious Landscape of Pre-Islamic Arabia',
    subtitle: 'A Complex Tapestry of Belief',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 9,
    title: 'Pre-Islamic Arabian Society',
    subtitle: 'Tribes, Honor, and Custom',
    era: 'pre-islamic',
  ),
  TvPart(
    partNumber: 10,
    title: 'The Socio-Economic World Before Islam',
    subtitle: 'Poverty, Trade, and Ethics',
    era: 'pre-islamic',
  ),

  // Birth & Early Life
  TvPart(
    partNumber: 11,
    title: 'The Lineage of the Prophet ﷺ',
    subtitle: 'A Noble Chain of Ancestry',
    era: 'birth-early-life',
  ),
  TvPart(
    partNumber: 12,
    title: 'The Family of Hashim',
    subtitle: 'Custodians of Makkah',
    era: 'birth-early-life',
  ),
  TvPart(
    partNumber: 13,
    title: 'The Early Life of the Prophet ﷺ',
    subtitle: 'A Childhood Under Divine Care',
    era: 'birth-early-life',
  ),
  TvPart(
    partNumber: 14,
    title: 'The Character of Muhammad ﷺ Before Prophethood',
    subtitle: 'Al-Ameen — The Trustworthy One',
    era: 'birth-early-life',
  ),

  // Early Revelation
  TvPart(
    partNumber: 15,
    title: 'The First Revelation',
    subtitle: 'Iqra! — The Night That Changed the World',
    era: 'early-revelation',
  ),
  TvPart(
    partNumber: 16,
    title: 'The Nature of Prophetic Revelation',
    subtitle: 'How the Quran Was Sent Down',
    era: 'early-revelation',
  ),
  TvPart(
    partNumber: 17,
    title: 'The Early Phases of the Call to Islam',
    subtitle: 'A Secret Mission in Makkah',
    era: 'early-revelation',
  ),
  TvPart(
    partNumber: 18,
    title: 'The Islamic Call and the Establishment of Prayer',
    subtitle: 'The First Rituals of Worship',
    era: 'early-revelation',
  ),
  TvPart(
    partNumber: 19,
    title: 'The Transition to Open Preaching',
    subtitle: 'Taking the Message Public',
    era: 'early-revelation',
  ),
  TvPart(
    partNumber: 20,
    title: 'The Public Proclamation in Makkah',
    subtitle: 'Quraysh Hears the Call',
    era: 'early-revelation',
  ),

  // Makkah Persecution
  TvPart(
    partNumber: 21,
    title: "Quraysh's Opposition Strategies",
    subtitle: 'How They Fought the Message',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 22,
    title: 'The Persecution of Early Muslims',
    subtitle: 'A Price Paid for Faith',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 23,
    title: 'Early Muslim Strategies: Secrecy and Migration',
    subtitle: 'Surviving in Makkah',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 24,
    title: "Quraysh's Campaign Against Islam in Abyssinia",
    subtitle: 'The Diplomatic Battle Abroad',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 25,
    title: 'The Escalation of Hostilities in Makkah',
    subtitle: 'When Words Were No Longer Enough',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 26,
    title: 'The Conversions of Hamzah and Umar رضي الله عنهما',
    subtitle: 'Two Giants Embrace Islam',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 27,
    title: "Quraysh's Shifting Strategies and Clan Politics",
    subtitle: 'The Internal Dynamics of Opposition',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 28,
    title: 'The Quraysh Boycott of Banu Hashim',
    subtitle: 'Three Years of Siege and Starvation',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 29,
    title: 'The Final Negotiations in Makkah',
    subtitle: "Quraysh's Last Attempts at Compromise",
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 30,
    title: 'The Year of Grief',
    subtitle: 'The Death of Khadijah and Abu Talib',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 31,
    title: 'The Journey to Taif',
    subtitle: 'Rejection and Divine Mercy',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 32,
    title: "Pre-Hijrah Da'wah in Makkah",
    subtitle: 'Seeking a New Home for Islam',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 33,
    title: 'The Eleventh Year of Prophethood',
    subtitle: 'On the Eve of the Great Change',
    era: 'makkah-persecution',
  ),
  TvPart(
    partNumber: 34,
    title: "The Isra and Mi'raj",
    subtitle: 'The Night Journey and Ascension',
    era: 'makkah-persecution',
  ),

  // Hijrah
  TvPart(
    partNumber: 35,
    title: 'The First Pledge of Aqabah',
    subtitle: 'Yathrib Answers the Call',
    era: 'hijrah',
  ),
  TvPart(
    partNumber: 36,
    title: 'The Second Pledge of Aqabah',
    subtitle: 'A Covenant of Protection',
    era: 'hijrah',
  ),
  TvPart(
    partNumber: 37,
    title: 'The Quraysh Plot and the Decision to Migrate',
    subtitle: 'The Night of Departure',
    era: 'hijrah',
  ),
  TvPart(
    partNumber: 38,
    title: 'The Migration to Madinah',
    subtitle: 'A Journey That Changed the World',
    era: 'hijrah',
  ),

  // Madinah
  TvPart(
    partNumber: 39,
    title: 'The Foundation of the Madinan Community',
    subtitle: 'Building a New Civilization',
    era: 'madinah',
  ),
  TvPart(
    partNumber: 40,
    title: 'The Foundation of Islamic Society in Madinah',
    subtitle: 'Brotherhood, Mosque, and Market',
    era: 'madinah',
  ),
  TvPart(
    partNumber: 41,
    title: 'The Charter and Ethical Foundations of Madinah',
    subtitle: 'A New Social Order',
    era: 'madinah',
  ),
  TvPart(
    partNumber: 42,
    title: 'The Pact of Madinah',
    subtitle: 'Islam and Inter-Community Relations',
    era: 'madinah',
  ),
  TvPart(
    partNumber: 43,
    title: 'The Transition to Armed Defense',
    subtitle: 'When Fighting Became Lawful',
    era: 'madinah',
  ),
  TvPart(
    partNumber: 44,
    title: 'Pre-Badr Military and Political Developments',
    subtitle: 'The Stage Is Set',
    era: 'madinah',
  ),

  // Campaigns
  TvPart(
    partNumber: 45,
    title: 'The Battle of Badr',
    subtitle: 'The Day of Criterion',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 46,
    title: 'The Battle of Badr: A Redefinition of Loyalty',
    subtitle: 'Who Stood With Allah?',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 47,
    title: 'The Aftermath of Badr',
    subtitle: 'Prisoners, Ransom, and Consequences',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 48,
    title: 'The Strategic Environment After Badr',
    subtitle: 'A Changed Landscape',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 49,
    title: 'The Political and Social Landscape After Badr',
    subtitle: "Madinah's New Reality",
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 50,
    title: 'Post-Badr Conflicts: Banu Qaynuqa and the Sawiq Expedition',
    subtitle: 'The Embers of Opposition',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 51,
    title: 'Early Community Actions in the Third Year AH',
    subtitle: 'Consolidating the Ummah',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 52,
    title: 'Military Confrontations Preceding Uhud',
    subtitle: 'Quraysh Prepares for Revenge',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 53,
    title: 'The Battle of Uhud: Mobilization and Strategy',
    subtitle: 'The Armies Gather',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 54,
    title: 'Preparations for the Battle of Uhud',
    subtitle: "The Prophet's Army Takes Shape",
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 55,
    title: 'Force Dispositions at Uhud',
    subtitle: 'Strategy at the Foot of the Mountain',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 56,
    title: 'The Opening of the Battle of Uhud',
    subtitle: 'A Decisive Engagement Begins',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 57,
    title: 'The Great Reversal at Uhud',
    subtitle: 'How Victory Became Defeat',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 58,
    title: 'The Defense of the Prophet ﷺ at Uhud',
    subtitle: 'Hearts That Would Not Waver',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 59,
    title: 'The Aftermath of the Battle of Uhud',
    subtitle: 'Grief, Lessons, and Resolve',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 60,
    title: "The Expedition of Hamra' al-Asad",
    subtitle: 'A Display of Strength After Defeat',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 61,
    title: 'Post-Uhud Military Engagements',
    subtitle: 'The Battles That Followed',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 62,
    title: 'Military and Diplomatic Developments in Years 4–5 AH',
    subtitle: 'The Landscape Continues to Shift',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 63,
    title: 'The Battle of the Confederates',
    subtitle: 'Ten Thousand at the Gates of Madinah',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 64,
    title: 'The Expedition Against Banu Quraydhah',
    subtitle: 'Accountability and Justice',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 65,
    title: 'The Ghazwah of Banu al-Mustaliq',
    subtitle: 'Hypocrisy Exposed',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 66,
    title: 'Strategic and Diplomatic Operations in 6 AH',
    subtitle: 'Maneuvering Before Hudaybiyah',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 67,
    title: 'The Treaty of al-Hudaybiyah',
    subtitle: 'A Clear Victory in Disguise',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 68,
    title: 'The Socio-Political Impact of Hudaybiyah',
    subtitle: 'A Treaty That Transformed Arabia',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 69,
    title: 'Post-Hudaybiyah Strategy and Diplomatic Outreach',
    subtitle: 'Islam Goes Global',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 70,
    title: 'Correspondence with Egypt: The Muqawqas',
    subtitle: 'Letters to the Powerful',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 71,
    title: "Letters to Kisra and Yemen's Leadership",
    subtitle: 'East and South Receive the Call',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 72,
    title: 'The Prophetic Letter to Heraclius',
    subtitle: 'Caesar Is Confronted with Islam',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 73,
    title: 'Correspondence with al-Bahrayn',
    subtitle: 'The Eastern Arabian Response',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 74,
    title: 'Correspondence with Yamamah',
    subtitle: 'The Heart of Arabia Addressed',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 75,
    title: 'The Letter to al-Harith al-Ghassani',
    subtitle: 'Syria Hears the Call',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 76,
    title: 'Prophetic Diplomacy: The Kings of Oman',
    subtitle: 'The Sea Kingdom Receives the Message',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 77,
    title: 'The Dhu Qarad Expedition',
    subtitle: "Defending Madinah's Outskirts",
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 78,
    title: 'The Conquest of Khaybar',
    subtitle: 'The Fortresses Fall',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 79,
    title: 'The Khaybar Campaign: Strategic Analysis',
    subtitle: 'A New Phase of Strength',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 80,
    title: 'Conquest of Khaybar: Aftermath and Legacy',
    subtitle: 'What Khaybar Changed',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 81,
    title: 'Post-Coalition Military Campaigns',
    subtitle: 'Clearing the Path to Makkah',
    era: 'campaigns',
  ),
  TvPart(
    partNumber: 82,
    title: 'Northern Expeditions in the 8th Year AH',
    subtitle: 'Setting the Stage for the Great Conquest',
    era: 'campaigns',
  ),

  // Final Years
  TvPart(
    partNumber: 83,
    title: 'The Road to the Conquest of Makkah',
    subtitle: 'The Treaty Broken, the Time Has Come',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 84,
    title: 'The Conquest of Makkah',
    subtitle: 'Twenty Years Come Full Circle',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 85,
    title: "The Battles of Hunayn and Ta'if",
    subtitle: 'Pride Before the Fall, Mercy in Victory',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 86,
    title: "The Distribution at al-Ji'ranah",
    subtitle: "Wisdom in Victory's Aftermath",
    era: 'final-years',
  ),
  TvPart(
    partNumber: 87,
    title: 'Post-Hunayn: The Hawazin Delegation',
    subtitle: 'Mercy and Forgiveness',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 88,
    title: 'Strategic Consolidation in the 9th Year AH',
    subtitle: 'A Peninsula United Under Islam',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 89,
    title: 'The Tabuk Expedition: A Response to Byzantium',
    subtitle: 'Marching North to the Frontier',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 90,
    title: 'The Tabuk Expedition: Jaysh al-Usrah',
    subtitle: 'The Army of Hardship',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 91,
    title: 'The Tabuk Expedition: Consequences and Revelations',
    subtitle: 'What Tabuk Revealed',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 92,
    title: "The Proclamation of Bara'ah",
    subtitle: 'The Ninth Year Hajj and the End of Shirk in Makkah',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 93,
    title: "The Prophet's Military Campaigns: Leadership and Ethics",
    subtitle: 'A Legacy of Justice',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 94,
    title: 'The Mass Embrace of Islam',
    subtitle: 'All of Arabia Enters the Faith',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 95,
    title: 'The Year of Delegations',
    subtitle: 'The Tribes Come to Madinah',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 96,
    title: 'The Impact and Legacy of the Islamic Call',
    subtitle: 'A Mission That Reshaped the World',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 97,
    title: 'The Farewell Pilgrimage',
    subtitle: 'The Final Hajj of the Prophet ﷺ',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 98,
    title: 'The Expedition of Usamah ibn Zayd',
    subtitle: 'A Final Command to His Companions',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 99,
    title: 'The Final Days of the Prophet ﷺ',
    subtitle: 'The Beloved Departs',
    era: 'final-years',
  ),
  TvPart(
    partNumber: 100,
    title: 'The Household of the Prophet ﷺ',
    subtitle: 'Those He Left Behind',
    era: 'final-years',
  ),
];

List<TvPart> getPartsByEra(String era) =>
    TV_PARTS.where((p) => p.era == era).toList();

List<Map<String, dynamic>>? _eraGroupsCache;

/// [TV_ERAS]/[TV_PARTS] are static const data that never changes at
/// runtime, so this only needs to be computed once instead of on every
/// rebuild of the home screen.
List<Map<String, dynamic>> getTvEraGroups() {
  return _eraGroupsCache ??= TV_ERAS
      .map((era) {
        return {'era': era, 'parts': getPartsByEra(era.id)};
      })
      .where((g) => (g['parts'] as List).isNotEmpty)
      .toList();
}
