import assert from "node:assert/strict";
import { createForumHandler } from "./handler.ts";

const endpoint = "https://example.test/functions/v1/forum-hot";
const page = { users: [], topic_list: { topics: [{ id: 1 }] } };

Deno.test("only requests the public hot list and shares concurrent loads", async () => {
  let calls = 0;
  const handler = createForumHandler((input, init) => {
    calls++;
    const request = new Request(input, init);
    assert.equal(request.url, "https://mirea.ninja/hot.json?page=0");
    assert.equal(request.method, "GET");
    assert.equal(request.redirect, "error");
    assert.equal(request.headers.has("authorization"), false);
    assert.equal(request.headers.has("cookie"), false);
    return Promise.resolve(Response.json({ ...page, extra: true }));
  });
  const request = new Request(endpoint, {
    headers: { authorization: "Bearer example", cookie: "session=example" },
  });
  const results = await Promise.all([handler(request), handler(request)]);
  results.push(await handler(request));
  for (const response of results) assert.deepEqual(await response.json(), page);
  assert.equal(calls, 1);
});

Deno.test("rejects alternate destinations and writes before fetching", async () => {
  let calls = 0;
  const handler = createForumHandler(() => {
    calls++;
    return Promise.resolve(Response.json(page));
  });
  const query = new Request(endpoint + "?url=https://example.test");
  assert.equal((await handler(query)).status, 400);
  const post = new Request(endpoint, { method: "POST" });
  assert.equal((await handler(post)).status, 405);
  assert.equal(calls, 0);
});

Deno.test("errors and invalid responses never replace a fresh feed", async () => {
  const responses = [
    new Response(null, { status: 503 }),
    Response.json({}),
    new Response("x".repeat(512 * 1024 + 1)),
    Response.json(page),
  ];
  const handler = createForumHandler(() => Promise.resolve(responses.shift()!));
  const request = new Request(endpoint);
  for (let i = 0; i < 3; i++) {
    assert.equal((await handler(request)).status, 502);
  }
  assert.deepEqual(await (await handler(request)).json(), page);
});
