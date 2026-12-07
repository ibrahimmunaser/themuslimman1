import 'package:flutter_test/flutter_test.dart';
import 'package:seerah_app/features/dua_library/data/dua_myself_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test(
    'a single du\'a length is 30 or 60 seconds, and unset until chosen',
    () async {
      SharedPreferences.setMockInitialValues({});
      expect(await DuaMyselfStore.individualSeconds(), isNull);
      await DuaMyselfStore.setIndividualSeconds(60);
      expect(await DuaMyselfStore.individualSeconds(), 60);
      await DuaMyselfStore.setIndividualSeconds(30);
      expect(await DuaMyselfStore.individualSeconds(), 30);
      // Anything else is read as not chosen, or coerced to 30.
      SharedPreferences.setMockInitialValues({
        DuaMyselfStore.individualSecondsKey: 45,
      });
      expect(await DuaMyselfStore.individualSeconds(), isNull);
      await DuaMyselfStore.setIndividualSeconds(45);
      expect(await DuaMyselfStore.individualSeconds(), 30);
    },
  );
}
