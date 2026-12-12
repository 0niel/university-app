import { readBoundedJson } from "../_shared/request_body.ts";

const feed = "https://mirea.ninja/hot.json?page=0";
const ttl = 60_000;

async function load(fetcher: typeof fetch): Promise<string> {
  const response = await fetcher(feed, {
    headers: { Accept: "application/json" },
    redirect: "error",
    signal: AbortSignal.timeout(8_000),
  });
  if (!response.ok) {
    await response.body?.cancel();
    throw new Error("Forum unavailable");
  }
  const data = await readBoundedJson(response, 512 * 1024);
  const list = data.topic_list;
  if (
    !Array.isArray(data.users) || !list || typeof list !== "object" ||
    !("topics" in list) || !Array.isArray(list.topics)
  ) {
    throw new Error("Invalid topic list");
  }
  return JSON.stringify({ users: data.users, topic_list: list });
}

export function createForumHandler(fetcher: typeof fetch = fetch) {
  let cached: { value: string; expires: number } | undefined;
  let pending: Promise<string> | undefined;

  async function getFeed() {
    if (cached && Date.now() < cached.expires) return cached.value;
    pending ??= load(fetcher).then((value) => {
      cached = { value, expires: Date.now() + ttl };
      return value;
    }).finally(() => {
      pending = undefined;
    });
    return await pending;
  }

  return async (request: Request): Promise<Response> => {
    if (request.method !== "GET") {
      return new Response(null, { status: 405, headers: { Allow: "GET" } });
    }
    if (new URL(request.url).search) {
      return Response.json({ error: "Unexpected parameters" }, { status: 400 });
    }
    try {
      return new Response(await getFeed(), {
        headers: {
          "Content-Type": "application/json; charset=utf-8",
          "Cache-Control": "private, max-age=60",
        },
      });
    } catch {
      return Response.json({ error: "Forum unavailable" }, { status: 502 });
    }
  };
}
