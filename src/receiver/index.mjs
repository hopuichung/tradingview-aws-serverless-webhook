import { SQSClient, SendMessageCommand } from "@aws-sdk/client-sqs";

const sqs = new SQSClient({});
const { WEBHOOK_SECRET, SQS_QUEUE_URL } = process.env;

export const handler = async (event) => {
  let body;
  try {
    body = JSON.parse(event.body || "{}");
  } catch {
    return response(400, { error: "Invalid JSON" });
  }

  if (!body.token || body.token !== WEBHOOK_SECRET) {
    return response(401, { error: "Unauthorized" });
  }

  const { token: _removed, ...signal } = body;
  signal.received_at = new Date().toISOString();

  await sqs.send(new SendMessageCommand({
    QueueUrl: SQS_QUEUE_URL,
    MessageBody: JSON.stringify(signal),
  }));

  return response(200, { status: "queued" });
};

const response = (statusCode, body) => ({
  statusCode,
  headers: { "Content-Type": "application/json" },
  body: JSON.stringify(body),
});
