// Edge Function «plan-ai»: ИИ-помощник планировщика. Ключ Anthropic хранится в секрете ANTHROPIC_API_KEY.
// Вызывать могут только вошедшие пользователи (проверка JWT включена по умолчанию).
const CORS = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
};
const MODEL = Deno.env.get("PLAN_AI_MODEL") || "claude-sonnet-5-5";

Deno.serve(async (req) => {
  if (req.method === "OPTIONS") return new Response("ok", { headers: CORS });
  const json = (b: unknown, s = 200) =>
    new Response(JSON.stringify(b), { status: s, headers: { ...CORS, "Content-Type": "application/json" } });
  try {
    const key = Deno.env.get("ANTHROPIC_API_KEY");
    if (!key) return json({ error: "Ключ ANTHROPIC_API_KEY не задан в секретах" }, 500);
    const { prompt, images } = await req.json();
    if (typeof prompt !== "string" || !prompt || prompt.length > 20000) return json({ error: "Некорректный запрос" }, 400);
    const content: unknown[] = [];
    for (const im of (Array.isArray(images) ? images : []).slice(0, 3)) {
      if (im?.data && im?.type && String(im.data).length < 9_000_000) {
        content.push({ type: "image", source: { type: "base64", media_type: im.type, data: im.data } });
      }
    }
    content.push({ type: "text", text: prompt });
    const r = await fetch("https://api.anthropic.com/v1/messages", {
      method: "POST",
      headers: { "x-api-key": key, "anthropic-version": "2023-06-01", "content-type": "application/json" },
      body: JSON.stringify({ model: MODEL, max_tokens: 8000, messages: [{ role: "user", content }] }),
    });
    const d = await r.json();
    if (!r.ok) return json({ error: d?.error?.message || "Ошибка ИИ " + r.status }, 502);
    const text = (d.content || []).filter((c: { type: string }) => c.type === "text").map((c: { text: string }) => c.text).join("");
    return json({ text });
  } catch (e) {
    return json({ error: String(e) }, 500);
  }
});
