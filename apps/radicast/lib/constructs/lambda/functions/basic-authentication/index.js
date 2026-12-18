import cf from "cloudfront";

const kvsId = "KVS_ID";

const kvsHandle = cf.kvs(kvsId);

const unauthorized = {
  statusCode: 401,
  statusDescription: "Unauthorized",
  headers: { "www-authenticate": { value: "Basic" } },
};

// oxlint-disable-next-line no-unused-vars
async function handler(event) {
  const request = event.request;
  const headers = request.headers;

  if (
    typeof headers.authorization === "undefined" ||
    typeof headers.authorization.value === "undefined"
  ) {
    return unauthorized;
  }

  const encoded = headers.authorization.value.split(" ")[1];
  const decoded = typeof encoded === "undefined" ? "" : Buffer.from(encoded, "base64").toString();
  const separator = decoded.indexOf(":");
  if (separator < 1) {
    return unauthorized;
  }
  const userRequest = decoded.slice(0, separator);
  const passRequest = decoded.slice(separator + 1);

  const exist = await kvsHandle.exists(userRequest);
  if (!exist) {
    return unauthorized;
  }

  const passStore = await kvsHandle.get(userRequest);
  if (passStore !== passRequest) {
    return unauthorized;
  }

  return request;
}
