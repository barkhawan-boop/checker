# Checker license server

Checker is a Cloudflare Worker with a D1 database. It serves the admin panel
from `public/` and the installer API from `src/index.js`.

## Deploy

```bash
npm install -g wrangler
wrangler login
wrangler d1 create checker_db
```

Copy the returned database ID into `wrangler.toml`, replacing
`REPLACE_WITH_YOUR_D1_DATABASE_ID`, then load the schema and deploy:

```bash
wrangler d1 execute checker_db --remote --file=./schema.sql
wrangler secret put ADMIN_TOKEN
wrangler deploy
```

Open the Worker URL, paste the same `ADMIN_TOKEN` into the dashboard, and
create the product. For this MyApp Player release use:

```text
App name: MyApp Player
App key: 100
Price: 25000
Currency: IQD
```

For a focused serial-generation screen, open `/fib-serials.html` after
deployment. It generates batches, copies them, and downloads the CSV used for
FIB issuance.

The app key identifies the product. It is not the customer serial; every
generated code is a separate customer serial.

## Activation flow

The dashboard generates codes and exports them to CSV. After confirming a
25,000 IQD payment in FIB, give the customer one code.

The installer calls:

```http
POST /api/activate
Content-Type: application/json

{"appKey":"100","code":"CUSTOMER-CODE","hwid":"STABLE-MACHINE-HASH"}
```

An unused or issued code is atomically claimed by the first machine that
submits it. Reinstalling on that same machine succeeds because the hardware
ID matches; a different machine receives a conflict response. The installer
can call `POST /api/verify` on later launches to confirm the code remains
active.

Configure the installer with the deployed Worker URL:

```text
CHECKER_API_URL=https://checker-license.<your-subdomain>.workers.dev
CHECKER_APP_KEY=100
```

Generate the hardware ID on the client as a stable hash of machine identifiers
(for example, motherboard serial plus system-volume ID). The server requires
only that it is non-empty and consistent for that PC.

## FIB integration

FIB is not wired into this ZIP yet. The current safe workflow is to confirm
the payment in FIB, then issue an exported code manually. A future FIB
webhook can be added to record payments and assign an unused code
automatically.

## Admin token

The browser stores the admin token in local storage for convenience. Keep the
dashboard URL and token private; all `/api/admin/*` requests require
`Authorization: Bearer <ADMIN_TOKEN>`.
