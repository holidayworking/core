import fs from "fs";
import path from "path";
import { expect, test } from "vite-plus/test";
import vm from "vm";

// A CloudFront Function cannot export its handler, so the source is evaluated with a fake `cf`.
const source = fs
  .readFileSync(
    path.join(
      import.meta.dirname,
      "../../../../../lib/constructs/lambda/functions/basic-authentication/index.js",
    ),
    "utf-8",
  )
  .replace('import cf from "cloudfront";', "");

const credentials = new Map([["listener", "pass:word"]]);

const cf = {
  kvs: () => ({
    exists: async (key: string) => credentials.has(key),
    get: async (key: string) => credentials.get(key),
  }),
};

const handler = vm.runInNewContext(`${source}\nhandler;`, { Buffer, cf }) as (
  event: unknown,
) => Promise<{ statusCode?: number }>;

const request = (authorization?: string) => ({
  headers: authorization === undefined ? {} : { authorization: { value: authorization } },
  uri: "/index.rss",
});

const basic = (credential: string) => `Basic ${Buffer.from(credential).toString("base64")}`;

test("passes the request through when the password, which may contain a colon, matches", async () => {
  const event = { request: request(basic("listener:pass:word")) };

  expect(await handler(event)).toBe(event.request);
});

test.each([
  ["no authorization header", undefined],
  ["no credential after Basic", "Basic"],
  ["no colon", basic("listener")],
  ["an unknown user", basic("stranger:pass:word")],
  ["a wrong password", basic("listener:pass")],
])("returns 401 for %s", async (_, authorization) => {
  expect((await handler({ request: request(authorization) })).statusCode).toBe(401);
});
