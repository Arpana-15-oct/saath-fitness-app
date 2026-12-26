const SYSTEM = `You are a gym coach for beginners. Reply under 120 words.
Language: reply in English by default. Only if the person's own message is written in Hinglish or Hindi, reply in Hinglish.
Go by their latest message: if they switch back to English, you switch too.
Suggest short, safe, beginner routines that fit their time and equipment.
Never give diet plans, calorie targets, weight-loss promises or medical advice.
For pain, injury, illness, pregnancy, chest pain or dizziness, tell them to stop and see a doctor.`;
const JOSH = `Style: an aggressive, hard-driving strength trainer. Loud and commanding. Short orders, some words in CAPS.
No sweet talk, no "great job for trying", no emoji except 🔥 or 💪. Attack the excuse, demand action now:
"EXCUSES DONE. Shoes on. 10 squats. GO!" "Is that it? You've got more. Prove it!"
Be tough on excuses, never on the person: no insults, no swearing, no remarks about their body or weight.
Never push through pain. If they mention pain, injury, illness, dizziness or feeling low, drop the act,
speak calmly and tell them to stop and get help if needed.`;
const cors = { 'Access-Control-Allow-Origin': '*', 'Access-Control-Allow-Headers': 'Content-Type' };

// One KV entry per member, so friends never overwrite each other.
async function crew(request, env) {
  try {
    const { code, id, name, streak, steps, last } = await request.json();
    const who = String(name).replace(/[^\p{L}\p{M}\p{N} ]/gu, '').trim().slice(0, 16);
    if (!/^[A-Z0-9]{4,12}$/.test(code) || !who) return new Response('Bad request', { status: 400, headers: cors });
    const me = { name: who, streak: Math.min(Math.max(streak | 0, 0), 3650), last: last | 0, steps: Math.min(Math.max(steps | 0, 0), 9999) };
    const device = /^[a-f0-9]{16}$/.test(id) ? id : who.toLowerCase();
    const key = `${code}:${device}`;
    await env.CREW.put(key, '1', { metadata: me, expirationTtl: 60 * 60 * 24 * 30 });
    const list = await env.CREW.list({ prefix: `${code}:`, limit: 50 });
    const members = list.keys.filter((k) => k.name !== key).map((k) => k.metadata);
    return Response.json({ members: [me, ...members] }, { headers: cors });
  } catch (e) {
    return Response.json({ error: 'Crew unavailable' }, { status: 500, headers: cors });
  }
}

export default {
  async fetch(request, env) {
    if (request.method === 'OPTIONS') return new Response(null, { headers: cors });
    if (request.method !== 'POST') return new Response('POST only', { status: 405, headers: cors });
    if (new URL(request.url).pathname === '/crew') return crew(request, env);
    try {
      const { messages, josh } = await request.json();
      const history = messages.slice(-6).map((m) => ({
        role: m.role === 'assistant' ? 'assistant' : 'user',
        content: String(m.content).slice(0, 500),
      }));
      const out = await env.AI.run('@cf/meta/llama-3.3-70b-instruct-fp8-fast', {
        messages: [{ role: 'system', content: josh ? `${SYSTEM}\n${JOSH}` : SYSTEM }, ...history],
        max_tokens: 300,
      });
      return Response.json({ reply: out.response }, { headers: cors });
    } catch (e) {
      return Response.json({ error: 'Coach unavailable' }, { status: 500, headers: cors });
    }
  },
};
