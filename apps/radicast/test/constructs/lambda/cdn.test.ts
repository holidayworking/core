import { CloudFrontClient, CreateInvalidationCommand } from "@aws-sdk/client-cloudfront";
import { expectFailure } from "@core/utils/test";
import { mockClient } from "aws-sdk-client-mock";
import { beforeEach, expect, test } from "vite-plus/test";

import { invalidateCache } from "../../../lib/constructs/lambda/cdn.ts";

const cloudFrontMock = mockClient(CloudFrontClient);

beforeEach(() => {
  cloudFrontMock.reset();
});

test("creates an invalidation for the given paths", async () => {
  cloudFrontMock.on(CreateInvalidationCommand).resolves({});

  const result = await invalidateCache("E123EXAMPLE", [
    "/yuna78mhz/index.rss",
    "/radirer/index.rss",
  ]);

  expect(result.isSuccess()).toBe(true);
  const calls = cloudFrontMock.commandCalls(CreateInvalidationCommand);
  expect(calls).toHaveLength(1);
  expect(calls[0]?.args[0]?.input).toStrictEqual({
    DistributionId: "E123EXAMPLE",
    InvalidationBatch: {
      Paths: {
        Quantity: 2,
        Items: ["/yuna78mhz/index.rss", "/radirer/index.rss"],
      },
      CallerReference: expect.any(String),
    },
  });
});

test("uses a different caller reference for each call in the same second", async () => {
  cloudFrontMock.on(CreateInvalidationCommand).resolves({});

  await invalidateCache("E123EXAMPLE", ["/yuna78mhz/index.rss"]);
  await invalidateCache("E123EXAMPLE", ["/radirer/index.rss"]);

  const [first, second] = cloudFrontMock
    .commandCalls(CreateInvalidationCommand)
    .map((call) => call.args[0].input.InvalidationBatch?.CallerReference);
  expect(first).not.toBe(second);
});

test("returns Failure when the invalidation fails", async () => {
  cloudFrontMock.on(CreateInvalidationCommand).rejects(new Error("access denied"));

  const result = await invalidateCache("E123EXAMPLE", ["/yuna78mhz/index.rss"]);

  expect(expectFailure(result).message).toBe("access denied");
});
