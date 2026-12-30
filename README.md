# EVO Café — Ordering & Operations Platform

A production ordering and operations platform built for a real café client in Egypt.
Customers scan a QR code, browse an Arabic RTL menu, and order from their table or
PlayStation room. Staff run the whole café — menu, rooms, billing, inventory, sales
and shifts — from a role-based dashboard.

**Live menu:** https://evo-caffe-menu.vercel.app/

> This repository is a public showcase / case study. The production source code is
> private client work, so no production code, data, credentials, or internal
> operational details are included here. Screenshots use sample orders.

![Desktop](screenshots/desktop.png)

| Menu home | Featured & categories | Cart |
|---|---|---|
| ![Mobile home](screenshots/mobile-hero.png) | ![Featured items](screenshots/mobile-featured.png) | ![Menu and cart](screenshots/mobile-menu-cart.png) |

| Item detail | Order sheet | Order sent |
|---|---|---|
| ![Item detail](screenshots/mobile-item-detail.png) | ![Order sheet](screenshots/mobile-order-sheet.png) | ![Order success](screenshots/mobile-order-done.png) |

## The problem

The café needed more than a digital menu. Orders had to reach staff instantly with
the right table/room number, prices had to be editable by the owner without a
developer, PlayStation rooms are billed by the minute with different rates, and the
owner needed stock, costs, sales and shift totals — on free-tier infrastructure,
working even when the café Wi-Fi drops.

## What was built

### Customer side
- Arabic RTL QR menu: 15 categories, ~170 items, prices and descriptions in Arabic
- Search that tolerates Arabic spelling variants (diacritics, أ/ا, ة/ه, ى/ي)
- Featured items strip and "مميز" (featured) badges, item detail sheet with sizes,
  quantity and per-item notes
- Two-step cart ordering with a required table or room number; orders are delivered
  to staff on Telegram, with a WhatsApp fallback if the API is unreachable
- Live order-status tracking for the customer (accepted / preparing / ready),
  driven by staff actions on the Telegram message
- Print mode with QR code, Open Graph share preview, fully responsive

### Staff side
- Dashboard with admin and cashier roles and configurable per-action permissions
- Menu management: prices, availability, hidden items — applied to the live menu
  without a redeploy
- PlayStation room sessions billed by the exact minute: rate matrix by room type
  and player count, switching billed per time segment, VIP pricing, pause/resume,
  and item voids that require a reason and stay on the bill as struck-through
- Inventory with recipes per item/size, stock costs, automatic deduction, sales
  and takeaway records, blind stock counts
- Shift operations: attendance, expenses, salary advances, cash reconciliation
- Audit log for voids, price changes, VIP toggles and controller switches
- Offline mode: banner, cached state, actions queued in the browser and synced on
  reconnect with conflict handling, plus a service worker
- White-label settings (brand, colors, currency, labels, room types, receipt text)
  so the same system can be deployed for other cafés

## Architecture

```mermaid
flowchart LR
    C[Customer phone<br/>QR menu, Arabic RTL] -->|order| API[Vercel serverless<br/>order API]
    API -->|validate prices<br/>rate limit| DB[(Supabase / PostgreSQL<br/>RLS)]
    API --> TG[Telegram group<br/>staff notification]
    TG -->|status buttons<br/>webhook| API
    C -->|poll order status| API
    S[Staff dashboard<br/>admin / cashier roles] --> DB
    S -->|offline queue| S
    C -->|menu, public read<br/>cached fallback| DB
```

- **Frontend:** feature-based plain HTML/CSS/JavaScript, no build step. The static
  menu ships as a fallback; the database-driven menu loads on top and is cached, so
  the menu still opens if the database is unavailable.
- **Backend:** Vercel serverless functions for orders and the Telegram webhook.
  Bot tokens and secrets live only in environment variables, never in the client.
- **Database:** Supabase/PostgreSQL with 17 versioned SQL migrations, row-level
  security (public read for the menu, staff-only writes), and staff roles enforced
  in the database, not just hidden in the UI.
- **Security:** server-side price validation (client-sent prices are never trusted),
  per-IP rate limiting tuned for shared café Wi-Fi, webhook secret verification,
  security headers, and a Content-Security-Policy in report-only mode.

See [`examples/`](examples/) for simplified, illustrative excerpts of the data model
and order flow — written for this showcase, not copied from production.

## Engineering decisions worth noting

- **Telegram as the staff notification channel** instead of building a kitchen
  display first: staff already had phones, delivery is instant, and inline buttons
  on the message became the order-status control surface.
- **Per-segment billing:** when a room switches between single/duo play or VIP
  mid-session, each time segment keeps its own rate instead of repricing the whole
  session — matching how the café actually charges.
- **Voids stay visible:** a voided item remains on the bill struck-through with a
  required reason, which keeps cash reconciliation honest.
- **Offline-first staff app:** café Wi-Fi is unreliable, so closing a session
  offline queues locally and syncs with conflict handling rather than failing.
- **Free-tier constraints shaped the design:** static-first menu with a cached
  fallback, serverless functions instead of an always-on server, and scheduled
  backups with a restore script.

## Known limits / next steps

- No automated test suite or CI yet — the billing and offline-sync logic is where
  tests would land first
- CSP is report-only; enforcing it needs the inline scripts moved out
- English language toggle for the customer menu
- Kitchen/bar display and low-stock push notifications

## Stack

JavaScript · HTML/CSS · Supabase / PostgreSQL (RLS) · Vercel serverless ·
Telegram Bot API · WhatsApp deep links · Service workers

---

Built by [Metwaly Mohamed](https://github.com/Mtwlii) — full-stack developer
(React, Next.js, TypeScript, Node.js, NestJS).
