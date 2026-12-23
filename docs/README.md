# Docs

The plan this code follows: [BIGSHOR Product & Technical Blueprint](https://claude.ai/artifact/Wuu5fym6RcutE5X8ekXYzZ).

## Where each part of the blueprint lives

| Blueprint section | Code |
| --- | --- |
| Database design | `supabase/migrations/20261202000100_core_schema.sql` |
| Privacy and safety rules | `supabase/migrations/20261202000300_security_and_logic.sql` (row-level security, blocking, attendee opt-in) |
| Ticket booking and payments | `create_order_with_hold`, `settle_payment`, `supabase/functions/checkout-create`, `razorpay-webhook` |
| Refunds and cancellations | `request_cancellation`, `cancel_event`, `queue_full_refunds`, `supabase/functions/refund-worker` |
| Organizer payouts | `compute_due_payouts`, `supabase/functions/payout-run` |
| QR tickets and check-in | `supabase/functions/_shared/qr.ts`, `ticket-qr`, `scan-ticket`, `check_in_ticket` |
| Networking and chat | `send_connection_request`, `respond_to_connection`, `start_direct_conversation`, `apps/customer_mobile/lib/features/connect` |
| Admin moderation | `supabase/migrations/20261202000500_admin_review.sql`, `apps/admin_web` |
| Design system | `packages/design-tokens/tokens.json` |
| Account deletion | `close_my_account`, `supabase/functions/account-delete` |
| Scheduled jobs | `supabase/migrations/20261202000400_scheduled_jobs.sql` |

## Decisions worth knowing

- The payment webhook, not the app, decides that an order is paid. The app only shows "your tickets will appear in a moment".
- Stock is held by locking the ticket tier row while seats are reserved, always in the same order, so parallel buyers cannot oversell or deadlock. `scripts/test-concurrency.sh` proves it with 500 buyers.
- People are hidden from attendee lists unless they opt in for that event, and only ticket holders see the list.
- Direct messages need an accepted connection. Blocking removes visibility both ways.
