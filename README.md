# School1 🏫 — India's School Super App

A full-stack Progressive Web App (PWA) for Indian schools.

## Stack
- **Frontend**: React + Vite + PWA (deployable to Vercel for free)
- **Backend**: Supabase (PostgreSQL + Auth + Realtime + Edge Functions)
- **Auth**: Phone OTP (no password needed)
- **Notifications**: In-app realtime (Supabase Realtime)

---

## Setup in 4 Steps

### Step 1 — Create Supabase Project
1. Go to [supabase.com](https://supabase.com) → New Project
2. Choose a region close to India (Singapore or Mumbai)
3. Go to **SQL Editor** → paste the entire contents of `supabase_schema.sql` → Run
4. Go to **Authentication** → Providers → enable **Phone** (uses Twilio for OTP)
5. Go to **Settings → API** → copy `Project URL` and `anon public` key

### Step 2 — Configure Environment
```bash
cp .env.example .env
# Edit .env and paste your Supabase URL and anon key
```

### Step 3 — Run Locally
```bash
npm install
npm run dev
# Open http://localhost:5173
```

### Step 4 — Deploy to Vercel (free)
1. Push this folder to a GitHub repo
2. Go to [vercel.com](https://vercel.com) → Import repo
3. Add environment variables:
   - `VITE_SUPABASE_URL` = your Supabase project URL
   - `VITE_SUPABASE_ANON_KEY` = your anon key
4. Deploy → get a live URL instantly

### Install as App (PWA)
- **Android**: Open the URL in Chrome → tap "Add to Home Screen"
- **iOS**: Open in Safari → Share → "Add to Home Screen"

---

## User Roles & Flow

```
School Admin
  ├── Approves teachers
  ├── Approves parents
  ├── Manages students & fees
  └── Views school-wide attendance

Teacher (approved by Admin)
  ├── Takes period-wise attendance
  ├── Sends messages to parents
  ├── Approves/rejects leave requests
  ├── Records nursery pickup logs
  └── Sends report cards & exam timetables

Parent (approved by Teacher/Admin)
  ├── Views child's attendance
  ├── Receives school messages
  ├── Submits leave requests
  ├── Views report cards & exam schedule
  └── Gets pickup notifications
```

## Supabase Phone OTP Setup (for real SMS)
1. In Supabase → Authentication → Providers → Phone → Enable
2. Connect a Twilio account (free trial gives you test credits)
3. For Indian numbers, use country code +91

## Future: Native App
Once you validate with real schools, wrap this PWA using:
- **Capacitor** (easiest — wraps web app into Android/iOS native)
- Or rebuild in **React Native** for full native experience

---

Made with ❤️ for India 🇮🇳
