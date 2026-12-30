# Order flow (illustrative)

Simplified sketch of the production flow, written for this showcase.

```text
Customer (QR menu)
  |  POST /api/order  { table_or_room, items: [{ id, qty, note }] }
  v
Order API (serverless)
  1. Rate-limit per IP (tuned for shared café Wi-Fi)
  2. Re-price every item from the database — client prices are ignored
  3. Insert the order with a per-order access key
  4. Send a Telegram message to staff with inline status buttons
  v
Staff tap "Preparing" / "Ready" in Telegram
  |  webhook (secret-verified) updates the order status
  v
Customer page polls status with the per-order key and shows progress

Failure path: if the API is unreachable, the menu offers a WhatsApp
deep link with the order pre-filled, so ordering never hard-fails.
```

Key points:

- The bot token never reaches the browser; only the serverless function holds it.
- The customer can only read their own order, via the per-order key — there is no
  public list of orders.
- Prices on the bill always come from the database at order time, so a tampered
  client cannot change what they pay.
