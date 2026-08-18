# TeamQA Platform

A shared QA testing tool for a team: sign in, enter a website URL, and (in later
phases) get automated test case generation and real test execution — functional/UI,
performance, accessibility, and basic security checks.

**Status: Phase 1 of the build.** What's working right now:
- Team accounts (sign up, log in) — the first person to sign up becomes admin,
  everyone after is a regular QA member
- A shared Projects workspace — every logged-in teammate sees the same project list
- A Team page listing everyone with access

**Not built yet** (planned next, in order): the web analyzer/crawler, automated
test case generation, real test execution (Playwright + Lighthouse + security
checks), defects, and reports. Nothing here fakes results — those phases will only
show Passed/Failed once real automation actually runs.

---

## Option A: Deploy it for your team (recommended, since this is a shared tool)

The whole point of this platform is one URL your team shares — that means it needs
to run on a real server, not someone's laptop. The easiest way, with no server
management required, is **Render**:

1. Push this project to a GitHub repository (if you don't have one yet: create a
   free account at github.com, create a new repository, and follow GitHub's
   instructions to push this folder to it).
2. Go to https://render.com, sign up (free), and click **New → Blueprint**.
3. Connect your GitHub repo. Render will read `render.yaml` in this project and
   automatically set up three things: a Postgres database, the backend API, and
   the frontend site.
4. Click **Apply**. First deploy takes a few minutes.
5. Once deployed, Render gives you two URLs, e.g.:
   - `https://teamqa-frontend.onrender.com` ← this is what you share with your team
   - `https://teamqa-backend.onrender.com` ← the API, used internally by the frontend
6. **Important:** open `render.yaml` and check the `CLIENT_ORIGIN` and `VITE_API_URL`
   values match the actual URLs Render assigned (Render sometimes appends a random
   suffix if the name is taken). Update them in the Render dashboard under each
   service's Environment tab if they don't match, then redeploy.
7. Share the frontend URL with your team — everyone signs up with their own account
   and lands in the same shared workspace.

Render's free tier is fine to try this out; it sleeps after inactivity (a first
request after idle takes ~30s to wake up). For always-on team use, upgrade the
web service plans (a few dollars/month each) in the Render dashboard.

## Option B: Run it locally (for development/testing before you deploy)

**Prerequisites:** Node.js 18+, and a Postgres database reachable from your
machine — either install Postgres locally, or grab a free connection string from
a hosted provider (Neon, Supabase) and skip installing Postgres entirely.

1. Unzip this project.
2. If you're using a hosted Postgres instead of installing it locally: open
   `backend/.env.example`, note you'll need to copy it to `backend/.env` and set
   `DATABASE_URL` to your connection string (the startup script creates `.env`
   for you automatically on first run — just edit it afterward if needed).
3. Windows: double-click `start.bat`. Mac/Linux: `./start.sh` (run `chmod +x start.sh`
   once first).
4. It installs dependencies, applies the database schema, starts both servers, and
   opens `http://localhost:3000`.

---

## Project structure

```
teamqa-platform/
├── render.yaml          # One-click deploy config for Render
├── start.sh / start.bat # Local dev startup
├── backend/              # Node.js + Express + Postgres
│   ├── src/
│   │   ├── server.js     # App entrypoint
│   │   ├── config.js     # Env var loading
│   │   ├── db/           # schema.sql, migration script, connection pool
│   │   ├── middleware/   # JWT auth
│   │   └── routes/       # auth, projects
│   └── .env.example
└── frontend/              # React + Vite
    └── src/
        ├── pages/         # Login, Signup, Dashboard, Team
        ├── AuthContext.jsx
        ├── Shell.jsx      # Sidebar layout
        └── api.js
```

## What's next

Tell me when you're ready for Phase 2 (the web analyzer — enter a URL, crawl it
with Playwright, discover pages/forms/buttons) and I'll build it the same way:
implemented, tested end-to-end, then handed to you.
