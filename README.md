# LiveBMKode AdminWEB

Standalone admin backoffice for managing customers, subscription packages, and announcements, connected directly to the shared MongoDB Atlas database used by the main desktop application.

## Features

- Create, edit, and delete customer accounts with password and expiration management.
- Manage subscription packages and usage quotas.
- Publish announcements synced directly to client applications.

## Tech Stack

- **Runtime:** Node.js
- **Database:** MongoDB (`mongodb`)
- **Deployment:** Render (`render.yaml`)

## Getting Started

1. Install dependencies:

```bash
npm install
```

2. Copy `.env.example` to `.env` and configure your MongoDB connection string and admin credentials.
3. Start the admin server:

```bash
npm start
```

Then open `http://localhost:4140` in your browser.
