import { Success, toFailure } from "@core/utils";
import sharp from "sharp";

import { readWatermark } from "./exif.ts";
import { toWatermarkOverlays } from "./watermark.ts";

// One invocation converts one image: extra worker threads only contend for the same vCPU,
// and the cache would hold pixels that no later invocation reuses.
sharp.concurrency(1);

sharp.cache(false);

// Keeps the base64 body under the 6 MB limit of a Lambda function URL response.
const MAX_EDGE = 2560;

const decode = (image: Uint8Array) => sharp(image, { autoOrient: true });

const toResult = async (render: () => Promise<Buffer>) => {
  try {
    return new Success(await render());
  } catch (e) {
    return toFailure(e);
  }
};

export const toWebp = (image: Uint8Array, width: number) =>
  toResult(() => decode(image).resize({ width, withoutEnlargement: true }).webp().toBuffer());

export const toWatermarkedWebp = (image: Uint8Array) =>
  toResult(async () => {
    const pipeline = decode(image);
    const { exif } = await pipeline.metadata();
    // The band is laid out on the resized pixels, as the photo is displayed rather than stored.
    const { data, info } = await pipeline
      .resize({ fit: "inside", height: MAX_EDGE, width: MAX_EDGE, withoutEnlargement: true })
      .raw()
      .toBuffer({ resolveWithObject: true });
    const resized = sharp(data, { raw: info });
    const overlays = await toWatermarkOverlays(readWatermark(exif), info);
    return await (overlays.length > 0 ? resized.composite(overlays) : resized).webp().toBuffer();
  });
