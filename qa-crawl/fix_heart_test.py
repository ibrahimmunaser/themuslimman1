from pathlib import Path

p = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\test\iman_heart_test.dart"
)
s = p.read_text(encoding="utf-8")

# The heart has 10 spare points, so two prayers must come back to unfill it.
old_off = "await _heart.setPrayer('isha', false);\n      expect(_heart.celebrationPending, isFalse);"
assert s.count(old_off) == 1
s = s.replace(
    old_off,
    "await _heart.setPrayer('isha', false);\n"
    "      await _heart.setPrayer('maghrib', false);\n"
    "      expect(_heart.celebrationPending, isFalse);",
)
old_on = "await _heart.setPrayer('isha', true);\n      expect(_heart.celebrationPending, isTrue);"
assert s.count(old_on) == 1
s = s.replace(
    old_on,
    "await _heart.setPrayer('isha', true);\n"
    "      await _heart.setPrayer('maghrib', true);\n"
    "      expect(_heart.celebrationPending, isTrue);",
)
pair = "await _heart.setPrayer('isha', false);\n      await _heart.setPrayer('isha', true);\n      expect(_heart.celebrationPending, isFalse);"
assert s.count(pair) == 2
s = s.replace(
    pair,
    "await _heart.setPrayer('isha', false);\n"
    "      await _heart.setPrayer('maghrib', false);\n"
    "      expect(_heart.today.isFull, isFalse);\n"
    "      await _heart.setPrayer('isha', true);\n"
    "      await _heart.setPrayer('maghrib', true);\n"
    "      expect(_heart.today.isFull, isTrue);\n"
    "      expect(_heart.celebrationPending, isFalse);",
)

# The short wait before it starts is a real timer in these tests.
wait_a = "await tester.runAsync(fill);\n        await tester.pump();\n        await tester.pump(const Duration(milliseconds: 700));"
assert s.count(wait_a) == 1
s = s.replace(
    wait_a,
    "await tester.runAsync(fill);\n"
    "        await tester.runAsync(\n"
    "          () => Future<void>.delayed(const Duration(milliseconds: 800)),\n"
    "        );\n"
    "        await tester.pump();",
)
wait_b = "await tester.runAsync(fill);\n      await tester.pump();\n      await tester.pump(const Duration(milliseconds: 700));"
assert s.count(wait_b) == 1
s = s.replace(
    wait_b,
    "await tester.runAsync(fill);\n"
    "      await tester.runAsync(\n"
    "        () => Future<void>.delayed(const Duration(milliseconds: 800)),\n"
    "      );\n"
    "      await tester.pump();",
)
p.write_text(s, encoding="utf-8")
print("ok")
