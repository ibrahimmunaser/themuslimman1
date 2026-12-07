import { describe, it, expect } from "vitest";
import { formatSeerahContent } from "@/lib/text-formatter";

describe("formatSeerahContent all-caps heading heuristic", () => {
  it("still turns an all-caps English line into an H2", () => {
    expect(formatSeerahContent("KEY TAKEAWAYS")).toContain('<h2 class="seerah-h2">KEY TAKEAWAYS</h2>');
  });

  it("does not turn a bullet in a caseless script into an H2 just because it has a Latin token", () => {
    const html = formatSeerahContent("- **AH（希吉拉之后）：** 伊斯兰农历可追溯到先知的迁移。");
    expect(html).not.toContain("seerah-h2");
    expect(html).toContain("seerah-li");
    expect(html).toContain("<strong>AH（希吉拉之后）：</strong>");
  });

  it("does not promote a Chinese bullet containing [R] to a heading", () => {
    const html = formatSeerahContent("- 阿布伯克尔 [R] 与阿里 [R] 一起离开。");
    expect(html).not.toContain("seerah-h2");
  });
});
