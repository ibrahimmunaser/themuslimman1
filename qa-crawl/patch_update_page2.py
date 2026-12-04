import io
p = r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\lib\features\onboarding\screens\intro_screen.dart"
s = io.open(p, encoding="utf-8").read()
def rep(a, b):
    global s
    assert s.count(a) == 1, a
    s = s.replace(a, b)

# one bottom inset instead of two
rep("""        body: SafeArea(
          child: Column(
            children: [
              const SizedBox(height: 12),""", """        body: SafeArea(
          bottom: false,
          minimum: EdgeInsets.only(bottom: bottomSystemInset(context)),
          child: Column(
            children: [
              const SizedBox(height: 12),""")
rep("""                  padding: EdgeInsets.fromLTRB(
                    24,
                    8,
                    24,
                    16 + bottomSystemInset(context),
                  ),""", "                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),")

a = s.index("            for (var i = 0; i < rows.length; i++)")
b = s.index("          ],\n        ),\n      ),\n    );\n  }\n}\n\nclass _UpdateRow")
s = s[:a] + """            for (var r = 0; r < 2; r++)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var c = 0; c < 2; c++) ...[
                        if (c == 1) const SizedBox(width: 10),
                        Expanded(
                          child: _UpdateRow(
                            icon: rows[r * 2 + c].$1,
                            title: rows[r * 2 + c].$2,
                            body: rows[r * 2 + c].$3,
                          )
                              .animate()
                              .fadeIn(
                                delay: (950 + (r * 2 + c) * 140).ms,
                                duration: 380.ms,
                              )
                              .slideY(
                                begin: 0.2,
                                end: 0,
                                curve: Curves.easeOutCubic,
                              ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
""" + s[b:]

a = s.index("      child: Row(\n        children: [\n          Container(\n            width: 40,")
b = s.index("/// The logo inside a slowly turning")
s = s[:a] + """      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppColors.gold.withValues(alpha: 0.14),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.gold, size: 18),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12.5,
              height: 1.35,
            ),
          ),
        ],
      ),
    );
  }
}

""" + s[b:]
rep("padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),", "padding: const EdgeInsets.fromLTRB(12, 12, 12, 12),")
rep("padding: const EdgeInsets.fromLTRB(28, 8, 28, 8),", "padding: const EdgeInsets.fromLTRB(22, 8, 22, 8),")
io.open(p, "w", encoding="utf-8", newline="").write(s)
print("ok")
