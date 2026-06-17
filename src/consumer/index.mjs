const { TELEGRAM_BOT_TOKEN, TELEGRAM_CHAT_ID } = process.env;

export const handler = async (event) => {
  for (const record of event.Records) {
    const signal = JSON.parse(record.body);
    await sendTelegram(formatMessage(signal));
  }
};

async function sendTelegram(text) {
  const res = await fetch(
    `https://api.telegram.org/bot${TELEGRAM_BOT_TOKEN}/sendMessage`,
    {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ chat_id: TELEGRAM_CHAT_ID, text, parse_mode: "HTML" }),
    }
  );
  if (!res.ok) {
    const err = await res.text();
    throw new Error(`Telegram API error ${res.status}: ${err}`);
  }
}

function formatMessage(signal) {
  const lines = ["<b>TradingView Alert</b>"];
  if (signal.symbol)  lines.push(`Symbol: <code>${signal.symbol}</code>`);
  if (signal.action)  lines.push(`Action: <b>${signal.action.toUpperCase()}</b>`);
  if (signal.price)   lines.push(`Price: ${signal.price}`);
  if (signal.message) lines.push(`\n${signal.message}`);
  if (signal.received_at) lines.push(`\n<i>${signal.received_at}</i>`);
  return lines.join("\n");
}
