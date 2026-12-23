import { assertEquals } from "jsr:@std/assert@1";
import { clip, htmlToText, httpsUrl } from "./html.ts";

Deno.test("decodes named, decimal and hex entities", () => {
  assertEquals(htmlToText("<p>Food &amp; Fun &#8211; Asha&#8217;s &#x20B9;500 night&hellip;</p>"), "Food & Fun – Asha’s ₹500 night…");
});
Deno.test("an escaped tag stays text and is not decoded twice", () => {
  assertEquals(htmlToText("&amp;lt;b&amp;gt;"), "&lt;b&gt;");
});
Deno.test("drops scripts and keeps words apart", () => {
  assertEquals(htmlToText("<script>x()</script><p>One</p><p>Two</p>"), "One Two");
});
Deno.test("clips at a word", () => assertEquals(clip("one two three four", 12), "one two…"));
Deno.test("only https links", () => {
  assertEquals(httpsUrl("https://news.bigshor.com/a"), "https://news.bigshor.com/a");
  for (const bad of ["http://a.com", "javascript:alert(1)", "nope", null]) assertEquals(httpsUrl(bad), null);
});
