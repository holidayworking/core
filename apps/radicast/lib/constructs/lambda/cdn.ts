import { CloudFrontClient, CreateInvalidationCommand } from "@aws-sdk/client-cloudfront";
import { Success, toFailure } from "@core/utils";
import { randomUUID } from "crypto";

const client = new CloudFrontClient({});

export const invalidateCache = async (distributionId: string, paths: string[]) => {
  try {
    await client.send(
      new CreateInvalidationCommand({
        DistributionId: distributionId,
        InvalidationBatch: {
          Paths: {
            Quantity: paths.length,
            Items: paths,
          },
          CallerReference: randomUUID(),
        },
      }),
    );
    return new Success("");
  } catch (e) {
    return toFailure(e);
  }
};
