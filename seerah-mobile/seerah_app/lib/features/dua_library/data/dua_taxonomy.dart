/// The full "Duas & Dhikr" navigation taxonomy: section → category →
/// subcategory. This is the complete structure the user specified — every
/// category/subcategory is browsable now, even where [kDuaEntries] (see
/// after_salah_content.dart and friends) hasn't seeded real content for it
/// yet. Subcategory screens show an honest "coming soon" state instead of
/// empty-looking lists when that's the case.
///
/// "For Loved Ones" (saved people, reminders, rotation) stays its own
/// existing feature — see salah/models/dua.dart and
/// salah/screens/dua_reminders_screen.dart — and is NOT duplicated here;
/// it's surfaced as its own entry point alongside this browser, per the
/// user's "keep your saved people ... feature here" instruction.
///
/// Labels are English-only for now. Localizing these ~70 short labels into
/// all 15 app languages is a separate, lower-stakes follow-up (ordinary UI
/// strings, not sacred text) — tracked, not done in this pass, so it
/// doesn't dilute attention from getting the actual du'a content right.
library;

import '../models/dua_library_models.dart';

const kDuaTaxonomy = <DuaSection>[
  DuaSection(
    id: 'daily_life',
    title: 'Daily Life',
    categories: [
      DuaCategory(
        id: 'sleep_waking',
        title: 'Sleep & Waking',
        subcategories: [
          DuaSubcategory(id: 'before_sleeping', title: 'Before sleeping'),
          DuaSubcategory(id: 'upon_waking', title: 'Upon waking'),
          DuaSubcategory(
            id: 'waking_during_night',
            title: 'Waking during the night',
          ),
          DuaSubcategory(
            id: 'after_frightening_dream',
            title: 'After a frightening dream',
          ),
        ],
      ),
      DuaCategory(
        id: 'bathroom',
        title: 'Bathroom',
        subcategories: [
          DuaSubcategory(
            id: 'before_entering_bathroom',
            title: 'Before entering',
          ),
          DuaSubcategory(id: 'after_leaving_bathroom', title: 'After leaving'),
        ],
      ),
      DuaCategory(
        id: 'wudu',
        title: 'Wudu',
        subcategories: [
          DuaSubcategory(id: 'before_wudu', title: 'Before wudu'),
          DuaSubcategory(id: 'after_wudu', title: 'After completing wudu'),
        ],
      ),
      DuaCategory(
        id: 'clothing',
        title: 'Clothing',
        subcategories: [
          DuaSubcategory(id: 'getting_dressed', title: 'Getting dressed'),
          DuaSubcategory(
            id: 'wearing_new_clothes',
            title: 'Wearing new clothes',
          ),
        ],
      ),
      DuaCategory(
        id: 'home',
        title: 'Home',
        subcategories: [
          DuaSubcategory(id: 'leaving_home', title: 'Leaving home'),
          DuaSubcategory(id: 'entering_home', title: 'Entering home'),
        ],
      ),
      DuaCategory(
        id: 'food_drink',
        title: 'Food & Drink',
        subcategories: [
          DuaSubcategory(id: 'before_eating', title: 'Before eating'),
          DuaSubcategory(
            id: 'forgot_bismillah',
            title: 'Forgetting to say Bismillah',
          ),
          DuaSubcategory(id: 'after_eating', title: 'After eating'),
          DuaSubcategory(
            id: 'someone_feeds_you',
            title: 'When someone feeds you',
          ),
          DuaSubcategory(id: 'breaking_the_fast', title: 'Breaking the fast'),
        ],
      ),
      DuaCategory(
        id: 'travel',
        title: 'Travel',
        subcategories: [
          DuaSubcategory(id: 'riding_in_vehicle', title: 'Riding in a vehicle'),
          DuaSubcategory(id: 'starting_a_journey', title: 'Starting a journey'),
          DuaSubcategory(id: 'stopping_somewhere', title: 'Stopping somewhere'),
          DuaSubcategory(id: 'returning_home_travel', title: 'Returning home'),
        ],
      ),
    ],
  ),
  DuaSection(
    id: 'prayer_remembrance',
    title: 'Prayer & Remembrance',
    categories: [
      DuaCategory(
        id: 'morning_evening',
        title: 'Morning & Evening',
        subcategories: [
          DuaSubcategory(id: 'morning_adhkar', title: 'Morning adhkar'),
          DuaSubcategory(id: 'evening_adhkar', title: 'Evening adhkar'),
        ],
      ),
      DuaCategory(
        id: 'everyday_dhikr',
        title: 'Everyday Dhikr',
        subcategories: [
          DuaSubcategory(id: 'praising_allah', title: 'Praising Allah'),
          DuaSubcategory(id: 'glorifying_allah', title: 'Glorifying Allah'),
          DuaSubcategory(
            id: 'declaring_oneness',
            title: 'Declaring His oneness',
          ),
          DuaSubcategory(
            id: 'sending_blessings_prophet',
            title: 'Sending blessings upon the Prophet \u06de',
          ),
        ],
      ),
      DuaCategory(
        id: 'adhan',
        title: 'Adhan',
        subcategories: [
          DuaSubcategory(
            id: 'responding_to_adhan',
            title: 'Responding to the adhan',
          ),
          DuaSubcategory(id: 'after_the_adhan', title: 'After the adhan'),
        ],
      ),
      DuaCategory(
        id: 'mosque',
        title: 'Mosque',
        subcategories: [
          DuaSubcategory(id: 'going_to_mosque', title: 'Going to the mosque'),
          DuaSubcategory(id: 'entering_mosque', title: 'Entering'),
          DuaSubcategory(id: 'leaving_mosque', title: 'Leaving'),
        ],
      ),
      DuaCategory(
        id: 'within_salah',
        title: 'Within Salah',
        subcategories: [
          DuaSubcategory(
            id: 'opening_supplications',
            title: 'Opening supplications',
          ),
          DuaSubcategory(id: 'bowing', title: 'Bowing'),
          DuaSubcategory(id: 'rising_from_bowing', title: 'Rising from bowing'),
          DuaSubcategory(id: 'prostration', title: 'Prostration'),
          DuaSubcategory(
            id: 'between_prostrations',
            title: 'Between prostrations',
          ),
          DuaSubcategory(
            id: 'before_final_salam',
            title: 'Before the final salam',
          ),
        ],
      ),
      DuaCategory(
        id: 'after_salah',
        title: 'After Salah',
        subcategories: [
          DuaSubcategory(
            id: 'seeking_forgiveness_after_salah',
            title: 'Seeking forgiveness',
          ),
          DuaSubcategory(
            id: 'tasbih_tahmid_takbir',
            title: 'Tasbih, tahmid, and takbir',
          ),
          DuaSubcategory(
            id: 'other_adhkar_after_salah',
            title: 'Other established adhkar',
          ),
        ],
      ),
    ],
  ),
  DuaSection(
    id: 'personal_needs',
    title: 'Personal Needs',
    categories: [
      DuaCategory(
        id: 'forgiveness_repentance',
        title: 'Forgiveness & Repentance',
        subcategories: [
          DuaSubcategory(
            id: 'seeking_forgiveness',
            title: 'Seeking forgiveness',
          ),
          DuaSubcategory(
            id: 'repenting_from_sins',
            title: 'Repenting from sins',
          ),
        ],
      ),
      DuaCategory(
        id: 'guidance_faith',
        title: 'Guidance & Faith',
        subcategories: [
          DuaSubcategory(id: 'steadfastness', title: 'Steadfastness'),
          DuaSubcategory(id: 'guidance', title: 'Guidance'),
          DuaSubcategory(id: 'sincerity', title: 'Sincerity'),
          DuaSubcategory(id: 'help_with_worship', title: 'Help with worship'),
        ],
      ),
      DuaCategory(
        id: 'knowledge',
        title: 'Knowledge',
        subcategories: [
          DuaSubcategory(
            id: 'beneficial_knowledge',
            title: 'Beneficial knowledge',
          ),
          DuaSubcategory(
            id: 'seeking_increase_knowledge',
            title: 'Seeking increase in knowledge',
          ),
        ],
      ),
      DuaCategory(
        id: 'provision_debt',
        title: 'Provision & Debt',
        subcategories: [
          DuaSubcategory(id: 'halal_provision', title: 'Halal provision'),
          DuaSubcategory(
            id: 'blessings_in_provision',
            title: 'Blessings in provision',
          ),
          DuaSubcategory(id: 'relief_from_debt', title: 'Relief from debt'),
        ],
      ),
      DuaCategory(
        id: 'worry_distress',
        title: 'Worry & Distress',
        subcategories: [
          DuaSubcategory(id: 'anxiety', title: 'Anxiety'),
          DuaSubcategory(id: 'sadness', title: 'Sadness'),
          DuaSubcategory(id: 'hardship', title: 'Hardship'),
          DuaSubcategory(id: 'anger', title: 'Anger'),
        ],
      ),
      DuaCategory(
        id: 'health_healing',
        title: 'Health & Healing',
        subcategories: [
          DuaSubcategory(id: 'asking_for_healing', title: 'Asking for healing'),
          DuaSubcategory(
            id: 'experiencing_pain',
            title: 'When experiencing pain',
          ),
          DuaSubcategory(
            id: 'visiting_someone_sick',
            title: 'Visiting someone sick',
          ),
        ],
      ),
      DuaCategory(
        id: 'protection',
        title: 'Protection',
        subcategories: [
          DuaSubcategory(
            id: 'protection_from_harm',
            title: 'Protection from harm',
          ),
          DuaSubcategory(
            id: 'seeking_refuge_from_evil',
            title: 'Seeking refuge from evil',
          ),
          DuaSubcategory(
            id: 'protection_for_children',
            title: 'Protection for children',
          ),
        ],
      ),
      DuaCategory(
        id: 'gratitude_happiness',
        title: 'Gratitude & Happiness',
        subcategories: [
          DuaSubcategory(id: 'thanking_allah', title: 'Thanking Allah'),
          DuaSubcategory(
            id: 'receiving_good_news',
            title: 'Receiving good news',
          ),
        ],
      ),
      DuaCategory(
        id: 'marriage_family',
        title: 'Marriage & Family',
        subcategories: [
          DuaSubcategory(id: 'righteous_spouse', title: 'A righteous spouse'),
          DuaSubcategory(
            id: 'righteous_offspring',
            title: 'Righteous offspring',
          ),
          DuaSubcategory(
            id: 'blessings_for_newlyweds',
            title: 'Blessings for newlyweds',
          ),
        ],
      ),
      DuaCategory(
        id: 'decisions',
        title: 'Decisions',
        subcategories: [DuaSubcategory(id: 'istikhara', title: 'Istikhara')],
      ),
    ],
  ),
  DuaSection(
    id: 'special_occasions',
    title: 'Special Occasions',
    categories: [
      DuaCategory(
        id: 'ramadan_fasting',
        title: 'Ramadan & Fasting',
        subcategories: [
          DuaSubcategory(
            id: 'breaking_the_fast_ramadan',
            title: 'Breaking the fast',
          ),
          DuaSubcategory(id: 'laylat_al_qadr', title: 'Laylat al-Qadr'),
          DuaSubcategory(
            id: 'invited_while_fasting',
            title: 'When invited to eat while fasting',
          ),
        ],
      ),
      DuaCategory(
        id: 'hajj_umrah',
        title: 'Hajj & Umrah',
        subcategories: [
          DuaSubcategory(id: 'talbiyah', title: 'Talbiyah'),
          DuaSubcategory(id: 'safa_marwah', title: 'At Safa and Marwah'),
          DuaSubcategory(id: 'at_arafah', title: 'At Arafah'),
          DuaSubcategory(
            id: 'other_pilgrimage_supplications',
            title: 'Other established pilgrimage supplications',
          ),
        ],
      ),
      DuaCategory(
        id: 'death_bereavement',
        title: 'Death & Bereavement',
        subcategories: [
          DuaSubcategory(
            id: 'on_hearing_of_death',
            title: 'On hearing of a death',
          ),
          DuaSubcategory(id: 'for_the_deceased', title: 'For the deceased'),
          DuaSubcategory(id: 'funeral_prayer', title: 'Funeral prayer'),
          DuaSubcategory(id: 'visiting_graves', title: 'Visiting graves'),
          DuaSubcategory(
            id: 'offering_condolences',
            title: 'Offering condolences',
          ),
        ],
      ),
      DuaCategory(
        id: 'weather_nature',
        title: 'Weather & Nature',
        subcategories: [
          DuaSubcategory(id: 'when_rain_falls', title: 'When rain falls'),
          DuaSubcategory(id: 'after_rain', title: 'After rain'),
          DuaSubcategory(id: 'strong_wind', title: 'Strong wind'),
          DuaSubcategory(id: 'thunder', title: 'Thunder'),
        ],
      ),
      DuaCategory(
        id: 'social_situations',
        title: 'Social Situations',
        subcategories: [
          DuaSubcategory(
            id: 'sneezing_and_responding',
            title: 'Sneezing and responding',
          ),
          DuaSubcategory(id: 'thanking_someone', title: 'Thanking someone'),
          DuaSubcategory(
            id: 'responding_to_kindness',
            title: 'Responding to kindness',
          ),
          DuaSubcategory(id: 'ending_a_gathering', title: 'Ending a gathering'),
        ],
      ),
    ],
  ),
];
