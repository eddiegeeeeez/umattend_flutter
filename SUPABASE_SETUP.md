# UMAttend — Supabase Setup Guide

This guide walks you through setting up the Supabase backend for UMAttend, step by step.

---

## Step 1 — Create Your Supabase Project

1. Go to [https://supabase.com/dashboard](https://supabase.com/dashboard)
2. Click **New Project**
3. Fill in:
   - **Project Name:** `umattend`
   - **Database Password:** Choose a strong password (save this somewhere)
   - **Region:** Pick the closest to Philippines (e.g., `Southeast Asia (Singapore)`)
4. Click **Create new project** and wait ~2 minutes for it to provision

---

## Step 2 — Get Your API Keys

1. In your Supabase dashboard, go to **Project Settings** → **API**
2. Copy these two values:
   - **Project URL** — looks like `https://abcdefghijk.supabase.co`
   - **anon public** key — a long `eyJ...` string

3. Update your `.env` file:

```env
SUPABASE_URL=https://YOUR-PROJECT-ID.supabase.co
SUPABASE_ANON_KEY=eyJ...your-actual-anon-key...
GOOGLE_WEB_CLIENT_ID=your-google-client-id.apps.googleusercontent.com
```

> **Note:** The GOOGLE_WEB_CLIENT_ID is set up in Step 4. You can leave it as placeholder for now.

---

## Step 3 — Create the Database Schema

1. In your Supabase dashboard, go to **SQL Editor**
2. Click **New query**
3. Paste the **entire** SQL below and click **Run**

```sql
-- ============================================================
-- UMAttend Database Schema
-- Run this ONCE in your Supabase SQL Editor
-- ============================================================

-- 1. PROFILES TABLE
-- Stores user profile data, linked to Supabase Auth users
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  email TEXT DEFAULT '',
  full_name TEXT DEFAULT 'Unknown',
  avatar_url TEXT,
  role TEXT DEFAULT 'student' CHECK (role IN ('student', 'organizer', 'admin')),
  is_active BOOLEAN DEFAULT true,
  is_onboarded BOOLEAN DEFAULT false,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- 2. EVENTS TABLE
-- Stores event information
CREATE TABLE IF NOT EXISTS events (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  title TEXT NOT NULL,
  description TEXT,
  venue TEXT NOT NULL,
  start_date TIMESTAMPTZ NOT NULL,
  end_date TIMESTAMPTZ NOT NULL,
  capacity INTEGER,
  status TEXT DEFAULT 'upcoming' CHECK (status IN ('upcoming', 'ongoing', 'ended', 'cancelled')),
  qr_code TEXT,
  creator_id UUID REFERENCES profiles(id) ON DELETE SET NULL,
  attendee_count INTEGER DEFAULT 0,
  cover_image TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- 3. ATTENDANCE RECORDS TABLE
-- Stores check-in/check-out records
CREATE TABLE IF NOT EXISTS attendance_records (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  event_id UUID NOT NULL REFERENCES events(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
  check_in_time TIMESTAMPTZ,
  check_out_time TIMESTAMPTZ,
  status TEXT DEFAULT 'checked_in' CHECK (status IN ('checked_in', 'checked_out', 'absent')),
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ============================================================
-- INDEXES (for performance)
-- ============================================================
CREATE INDEX IF NOT EXISTS idx_events_status ON events(status);
CREATE INDEX IF NOT EXISTS idx_events_creator ON events(creator_id);
CREATE INDEX IF NOT EXISTS idx_events_start_date ON events(start_date);
CREATE INDEX IF NOT EXISTS idx_attendance_event ON attendance_records(event_id);
CREATE INDEX IF NOT EXISTS idx_attendance_user ON attendance_records(user_id);
CREATE INDEX IF NOT EXISTS idx_attendance_status ON attendance_records(status);
CREATE INDEX IF NOT EXISTS idx_attendance_event_user ON attendance_records(event_id, user_id);

-- ============================================================
-- RPC FUNCTION: increment_attendee_count
-- Called by the Flutter app after a successful check-in
-- ============================================================
CREATE OR REPLACE FUNCTION increment_attendee_count(event_id_param UUID)
RETURNS VOID AS $$
BEGIN
  UPDATE events
  SET attendee_count = attendee_count + 1,
      updated_at = now()
  WHERE id = event_id_param;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE events ENABLE ROW LEVEL SECURITY;
ALTER TABLE attendance_records ENABLE ROW LEVEL SECURITY;

-- PROFILES: Users can read all profiles, update only their own
CREATE POLICY "Profiles are viewable by authenticated users"
  ON profiles FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users can insert their own profile"
  ON profiles FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = id);

CREATE POLICY "Users can update their own profile"
  ON profiles FOR UPDATE
  TO authenticated
  USING (auth.uid() = id)
  WITH CHECK (auth.uid() = id);

-- EVENTS: All authenticated users can read events; creators can modify their own
CREATE POLICY "Events are viewable by authenticated users"
  ON events FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Authenticated users can create events"
  ON events FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = creator_id);

CREATE POLICY "Creators can update their own events"
  ON events FOR UPDATE
  TO authenticated
  USING (auth.uid() = creator_id);

CREATE POLICY "Creators can delete their own events"
  ON events FOR DELETE
  TO authenticated
  USING (auth.uid() = creator_id);

-- ATTENDANCE: Users can read all records, insert/update only their own
CREATE POLICY "Attendance records are viewable by authenticated users"
  ON attendance_records FOR SELECT
  TO authenticated
  USING (true);

CREATE POLICY "Users can check in (insert own records)"
  ON attendance_records FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can check out (update own records)"
  ON attendance_records FOR UPDATE
  TO authenticated
  USING (auth.uid() = user_id);

-- ============================================================
-- AUTO-CREATE PROFILE ON SIGNUP (Trigger)
-- Automatically creates a profile row when a new user signs up
-- ============================================================
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
  INSERT INTO profiles (id, email, full_name, avatar_url, role, is_active, created_at, updated_at)
  VALUES (
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', NEW.raw_user_meta_data->>'name', split_part(NEW.email, '@', 1)),
    NEW.raw_user_meta_data->>'avatar_url',
    'student',
    true,
    now(),
    now()
  )
  ON CONFLICT (id) DO UPDATE SET
    email = EXCLUDED.email,
    full_name = COALESCE(EXCLUDED.full_name, profiles.full_name),
    avatar_url = COALESCE(EXCLUDED.avatar_url, profiles.avatar_url),
    updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Drop trigger if it already exists, then create it
DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW
  EXECUTE FUNCTION handle_new_user();
```

4. You should see **"Success. No rows returned"** — that means everything was created

### Verify it worked
- Go to **Table Editor** in the sidebar
- You should see 3 tables: `profiles`, `events`, `attendance_records`

---

## Step 4 — Configure Google OAuth

### 4a. Create Google OAuth Credentials

1. Go to [Google Cloud Console](https://console.cloud.google.com/)
2. Create a new project or select an existing one
3. Go to **APIs & Services** → **OAuth consent screen**
   - Choose **External**
   - Fill in App name: `UMAttend`
   - Add your email as support email
   - Click **Save and Continue** through all steps
4. Go to **APIs & Services** → **Credentials**
5. Click **Create Credentials** → **OAuth client ID**
6. For **Web application**:
   - Name: `UMAttend Web`
   - **Authorized redirect URIs**: Add your Supabase callback URL:
     ```
     https://YOUR-PROJECT-ID.supabase.co/auth/v1/callback
     ```
   - Click **Create**
   - Copy the **Client ID** and **Client Secret**

7. For **Android** (for the mobile app):
   - Application type: **Android**
   - Name: `UMAttend Android`
   - Package name: `com.example.umattend_flutter`
   - SHA-1: Get it by running this in your terminal:
     ```
     keytool -list -v -keystore "%USERPROFILE%\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
     ```
   - Click **Create**

### 4b. Enable Google Provider in Supabase

1. In Supabase dashboard, go to **Authentication** → **Providers**
2. Find **Google** and toggle it **ON**
3. Paste:
   - **Client ID** — the Web client ID from step 4a
   - **Client Secret** — the Web client secret from step 4a
4. Click **Save**

### 4c. Add Redirect URL in Supabase

1. Go to **Authentication** → **URL Configuration**
2. Under **Redirect URLs**, add:
   ```
   io.supabase.umattend://login-callback/
   ```
3. Click **Save**

### 4d. Update Your .env File

```env
SUPABASE_URL=https://YOUR-PROJECT-ID.supabase.co
SUPABASE_ANON_KEY=eyJ...your-actual-anon-key...
GOOGLE_WEB_CLIENT_ID=YOUR-WEB-CLIENT-ID.apps.googleusercontent.com
```

---

## Step 5 — Configure Android Deep Links

For the Google OAuth redirect to return to your app, you need to register the deep link scheme.

1. Open `android/app/src/main/AndroidManifest.xml`
2. Inside the `<activity>` tag for `MainActivity`, add this intent filter:

```xml
<intent-filter>
    <action android:name="android.intent.action.VIEW" />
    <category android:name="android.intent.category.DEFAULT" />
    <category android:name="android.intent.category.BROWSABLE" />
    <data
        android:scheme="io.supabase.umattend"
        android:host="login-callback" />
</intent-filter>
```

---

## Step 6 — Test the Setup

1. Save your `.env` file with the real values
2. Run the app:
   ```bash
   flutter run
   ```
3. You should see the login screen with **"Continue with Google"**
4. Tap it — the browser should open for Google sign-in
5. After signing in, you should be redirected back to the app
6. Check your Supabase **Table Editor** → `profiles` — your user should appear

---

## Quick Checklist

- [ ] Supabase project created
- [ ] API URL and anon key copied to `.env`
- [ ] SQL schema executed in SQL Editor (3 tables + indexes + RLS + trigger)
- [ ] Google Cloud OAuth credentials created (Web + Android)
- [ ] Google provider enabled in Supabase Auth
- [ ] Redirect URL `io.supabase.umattend://login-callback/` added in Supabase
- [ ] `GOOGLE_WEB_CLIENT_ID` set in `.env`
- [ ] Deep link intent filter added to `AndroidManifest.xml`
- [ ] `flutter run` — login works

---

## Troubleshooting

| Issue | Solution |
|-------|----------|
| "Google sign-in was cancelled" | Check that redirect URL matches exactly in both Supabase and the code |
| Profile not created after sign-in | Verify the `handle_new_user` trigger exists: SQL Editor → check `auth.users` trigger |
| "Failed to load events" | Check RLS policies are created — events table needs SELECT policy for authenticated |
| App crashes on startup | Verify `.env` has real values, not placeholders |
| OAuth redirect doesn't return to app | Add the intent filter to `AndroidManifest.xml` (Step 5) |
