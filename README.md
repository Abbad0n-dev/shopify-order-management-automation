# Shopify Order Management & Recovery Automation

An n8n portfolio project that processes Shopify order webhooks, stores orders in PostgreSQL, synchronizes Google Sheets, and sends Telegram notifications. Built and tested with a Shopify demo store and a local Docker-based n8n instance.

## Architecture

```mermaid
flowchart TD
  A[Shopify webhook] --> B{HMAC valid?}
  B -->|No| C[HTTP 401]
  B -->|Yes| D{Order valid?}
  D -->|No| E[Log validation error in Sheets]
  E --> F[HTTP 200 and manager alert]
  D -->|Yes| G[PostgreSQL insert]
  G --> H[HTTP 200]
  H --> I{New order?}
  I -->|Yes| J[Google Sheets]
  J --> K[Mark Sheets saved]
  K --> L[Telegram notification]
  L --> M[Mark notification sent in DB and Sheets]
  I -->|No| N[Stop]
  R[Scheduled recovery] --> S[Read pending orders from PostgreSQL]
  S --> T[Recover missing Sheets writes and notifications]
  U[Error trigger] --> V[Telegram system alert]
```

## Features

- Raw-body HMAC verification with timing-safe comparison.
- String-based Shopify order IDs to avoid numeric precision loss.
- Basic order validation and a separate validation-error log.
- Parameterized SQL and primary-key deduplication.
- Webhook acknowledgment after database insertion for valid orders.
- Independent delivery statuses and scheduled recovery of pending orders older than five minutes.
- Centralized execution-error notifications.

## Setup

1. Run n8n and PostgreSQL. Create a dedicated database and execute `schema.sql`.
2. Import the three JSON files from `workflows/`. They are intentionally inactive and contain no credential bindings.
3. Configure PostgreSQL, Google Service Account, Telegram bot and Shopify HMAC credentials in n8n. The Code node requires access to the Node.js `crypto` module (configure the appropriate built-in module allowlist for your deployment).
4. Create a Google spreadsheet with tabs `Orders` and `Validation Errors`. Share it with the service account. Replace `YOUR_SPREADSHEET_ID` in all Sheets nodes and reselect the tabs if necessary. Format order IDs as plain text.
5. Set the first row of `Orders` to: `order_id, customer_name, email, total, payment_status, currency, notification_status, created_at`.
6. Set the first row of `Validation Errors` to: `order_id, customer_name, email, total, payment_status, error_at, error_reason, error_status, currency`.
7. Replace `YOUR_TELEGRAM_CHAT_ID` in all Telegram nodes. Assign the imported error handler in the main and recovery workflow settings.
8. Confirm the recovery interval (five minutes), timezone (Europe/Prague for Sheets timestamps), and test each workflow before publishing. Configure Shopify to send order-creation webhooks to the public HTTPS production webhook URL, using the matching signing secret.

## Demonstrated tests

The original workflows were tested with signed synthetic orders, repeated order IDs, invalid email, invalid HMAC, pending-order recovery and a real demo-store order. A repeated recovery run after successful delivery produced no additional notification in the final test. The sanitized exports have not been re-imported or executed in a fresh environment.

## Limitations and production hardening

This is a tested portfolio prototype, not an exactly-once delivery system. Concurrent recovery executions can select the same pending order; add atomic claiming or leases before high-volume deployment. Telegram delivery can repeat if sending succeeds but the status update fails. A failed final Sheets status update may leave the spreadsheet stale even when PostgreSQL reports success; add reconciliation. Sheets matching requires consistent ID formatting. Validation is intentionally basic and should be adapted to store rules (including orders without email). Validation-error logging and alerts have separate failure modes. Measure webhook acknowledgment latency against Shopify's deadline and review privacy, access controls, retention and monitoring before production use.

## Stack

n8n · Shopify · PostgreSQL · Google Sheets · Telegram · Docker · JavaScript · SQL · Webhooks · HMAC

## Workflow Screenshots

### Main Order Processing
![Main Workflow](screenshots/01-main-workflow.jpg)

### Automated Order Recovery
![Recovery Workflow](screenshots/02-recovery-workflow.jpg)

### Global Error Handling
![Global Error Handler](screenshots/03-global-error-handler.jpg)

### Successful Shopify Order Execution
![Successful Execution](screenshots/04-successful-execution.jpg)

## Telegram Notifications

### New Order Received
![New Order](screenshots/05-telegram-new-order.jpg)

### Automated Order Recovery
![Recovered Order](screenshots/06-telegram-recovery.jpg)

### Validation Error Alert
![Validation Error](screenshots/07-telegram-validation-error.jpg)

