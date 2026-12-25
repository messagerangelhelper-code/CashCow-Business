# CashCow Business

Quotes, invoices, customers and more for small businesses. Part of CashCow All Access Business.

- `web/` — the app (Render static site): `index.html` owner dashboard, `doc.html` the customer's quote or invoice page (accept, pay by card).
- `supabase/migrations/` — database tables (`biz_accounts`, `biz_customers`, `biz_documents`).
- Server code lives in the CashCow API (`business.py` in the CashCow- repo), routes under `/api/biz/`.
- Card payments use Stripe Connect: each business connects its own Stripe account and is paid directly.
