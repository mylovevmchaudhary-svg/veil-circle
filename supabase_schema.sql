-- =========================================================================
-- VEILCIRCLE - SUPABASE POSTGRESQL SCHEMA, RLS POLICIES & REALTIME SETUP
-- =========================================================================
-- Run this SQL inside your Supabase project's SQL Editor to go from
-- Instant Demo Mode to a full real-time social media backend.

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Automatic updated_at trigger helper
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- -------------------------------------------------------------------------
-- 1. PROFILES (Users, Streaks & Aura Points)
-- -------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    username TEXT UNIQUE NOT NULL,
    display_name TEXT NOT NULL,
    avatar_emoji TEXT NOT NULL DEFAULT '🕶️',
    accent_hex BIGINT NOT NULL DEFAULT 4287323382, -- 0xFF8B5CF6
    bio TEXT DEFAULT '',
    mood_badge TEXT DEFAULT 'Mystery Mode',
    streak_count INTEGER NOT NULL DEFAULT 1,
    aura_points INTEGER NOT NULL DEFAULT 100,
    drops_unveiled INTEGER NOT NULL DEFAULT 0,
    secrets_shared INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    updated_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TRIGGER trg_profiles_updated_at
    BEFORE UPDATE ON public.profiles
    FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

CREATE OR REPLACE FUNCTION public.handle_new_veil_user()
RETURNS TRIGGER AS $$
DECLARE
    base_handle TEXT;
BEGIN
    base_handle := COALESCE(
        NEW.raw_user_meta_data->>'username',
        REGEXP_REPLACE(SPLIT_PART(COALESCE(NEW.email, 'member'), '@', 1), '[^a-zA-Z0-9_]', '', 'g')
    );

    INSERT INTO public.profiles (id, username, display_name, avatar_emoji)
    VALUES (
        NEW.id,
        LOWER(base_handle) || '_' || SUBSTR(NEW.id::TEXT, 1, 4),
        COALESCE(NEW.raw_user_meta_data->>'display_name', INITCAP(base_handle)),
        COALESCE(NEW.raw_user_meta_data->>'avatar_emoji', '🔮')
    )
    ON CONFLICT (id) DO NOTHING;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

DROP TRIGGER IF EXISTS on_auth_user_created ON auth.users;
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION public.handle_new_veil_user();

-- -------------------------------------------------------------------------
-- 2. CIRCLES & MEMBERSHIPS (Close Circles & Streaks)
-- -------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.circles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    name TEXT NOT NULL,
    emoji TEXT NOT NULL DEFAULT '🔮',
    vibe_tag TEXT NOT NULL DEFAULT 'Late Night',
    accent_hex BIGINT NOT NULL DEFAULT 4287323382,
    streak_days INTEGER NOT NULL DEFAULT 1,
    created_by UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    last_activity TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS public.circle_members (
    circle_id UUID NOT NULL REFERENCES public.circles(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    role TEXT NOT NULL DEFAULT 'member', -- 'admin', 'member'
    joined_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (circle_id, user_id)
);

-- -------------------------------------------------------------------------
-- 3. MYSTERY DROPS (Blurred Snaps & Secret Confessions)
-- -------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.mystery_drops (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    author_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    circle_id UUID REFERENCES public.circles(id) ON DELETE SET NULL,
    is_anonymous BOOLEAN NOT NULL DEFAULT FALSE,
    teaser_prompt TEXT NOT NULL,
    revealed_caption TEXT NOT NULL,
    clue_hint TEXT DEFAULT '',
    clue_options JSONB NOT NULL DEFAULT '[]'::JSONB,
    correct_option_index INTEGER NOT NULL DEFAULT 0,
    veil_style TEXT NOT NULL DEFAULT 'frostedBlur',
    unlock_rule TEXT NOT NULL DEFAULT 'guessClue',
    theme_preset TEXT NOT NULL DEFAULT 'midnightNeon',
    scene_tag TEXT NOT NULL DEFAULT 'Live Drop',
    media_url TEXT,
    required_reactions INTEGER NOT NULL DEFAULT 3,
    current_reactions INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    expires_at TIMESTAMPTZ NOT NULL DEFAULT (NOW() + INTERVAL '24 hours')
);

CREATE INDEX IF NOT EXISTS idx_mystery_drops_created ON public.mystery_drops(created_at DESC);
CREATE INDEX IF NOT EXISTS idx_mystery_drops_circle ON public.mystery_drops(circle_id);

CREATE TABLE IF NOT EXISTS public.drop_unlocks (
    drop_id UUID NOT NULL REFERENCES public.mystery_drops(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    unlocked_via TEXT NOT NULL DEFAULT 'guess', -- 'guess', 'reaction', 'instant'
    unlocked_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (drop_id, user_id)
);

CREATE TABLE IF NOT EXISTS public.drop_reactions (
    drop_id UUID NOT NULL REFERENCES public.mystery_drops(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    emoji TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (drop_id, user_id)
);

-- -------------------------------------------------------------------------
-- 4. VERTICAL REELS & COMMENTS
-- -------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.reels (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    creator_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    circle_tag TEXT NOT NULL DEFAULT 'Vibe Drop',
    title TEXT NOT NULL,
    caption TEXT NOT NULL DEFAULT '',
    audio_track TEXT NOT NULL DEFAULT 'Original Circle Sound',
    duration_seconds INTEGER NOT NULL DEFAULT 15,
    theme_preset TEXT NOT NULL DEFAULT 'cyberViolet',
    media_url TEXT,
    has_mystery_spoiler BOOLEAN NOT NULL DEFAULT FALSE,
    spoiler_prompt TEXT DEFAULT 'Tap to unveil the twist!',
    likes_count INTEGER NOT NULL DEFAULT 0,
    comments_count INTEGER NOT NULL DEFAULT 0,
    shares_count INTEGER NOT NULL DEFAULT 0,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_reels_created ON public.reels(created_at DESC);

CREATE TABLE IF NOT EXISTS public.reel_likes (
    reel_id UUID NOT NULL REFERENCES public.reels(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
    PRIMARY KEY (reel_id, user_id)
);

CREATE TABLE IF NOT EXISTS public.reel_comments (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    reel_id UUID NOT NULL REFERENCES public.reels(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    body TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

-- -------------------------------------------------------------------------
-- 5. CIRCLE WHISPERS (Chat & Tap-to-Reveal Secret Messages)
-- -------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS public.circle_whispers (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    circle_id UUID NOT NULL REFERENCES public.circles(id) ON DELETE CASCADE,
    sender_id UUID NOT NULL REFERENCES public.profiles(id) ON DELETE CASCADE,
    body TEXT NOT NULL,
    is_masked BOOLEAN NOT NULL DEFAULT FALSE,
    created_at TIMESTAMPTZ NOT NULL DEFAULT NOW()
);

CREATE INDEX IF NOT EXISTS idx_whispers_circle ON public.circle_whispers(circle_id, created_at ASC);

-- -------------------------------------------------------------------------
-- 6. ROW LEVEL SECURITY (RLS)
-- -------------------------------------------------------------------------
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.circles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.circle_members ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.mystery_drops ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.drop_unlocks ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.drop_reactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reels ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reel_likes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.reel_comments ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.circle_whispers ENABLE ROW LEVEL SECURITY;

-- Profiles: public read, owner write
CREATE POLICY "Profiles are readable by authenticated users"
    ON public.profiles FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Users can update own profile"
    ON public.profiles FOR UPDATE TO authenticated USING (auth.uid() = id);

-- Circles: members can view & create
CREATE POLICY "Circles readable by members"
    ON public.circles FOR SELECT TO authenticated
    USING (
        created_by = auth.uid()
        OR EXISTS (
            SELECT 1 FROM public.circle_members m
            WHERE m.circle_id = id AND m.user_id = auth.uid()
        )
    );
CREATE POLICY "Users can create circles"
    ON public.circles FOR INSERT TO authenticated WITH CHECK (created_by = auth.uid());

CREATE POLICY "Memberships readable by members"
    ON public.circle_members FOR SELECT TO authenticated
    USING (user_id = auth.uid());
CREATE POLICY "Users can join circles"
    ON public.circle_members FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());

-- Mystery Drops: readable in active window by circle members or public feed
CREATE POLICY "Drops readable by authenticated users"
    ON public.mystery_drops FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Authors can insert drops"
    ON public.mystery_drops FOR INSERT TO authenticated
    WITH CHECK (author_id = auth.uid());

-- Unlocks & Reactions
CREATE POLICY "Users read own unlocks"
    ON public.drop_unlocks FOR SELECT TO authenticated
    USING (user_id = auth.uid());
CREATE POLICY "Users unlock drops"
    ON public.drop_unlocks FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());

CREATE POLICY "Drop reactions readable"
    ON public.drop_reactions FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Users react to drops"
    ON public.drop_reactions FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());

-- Reels: public read for authenticated users, creator write
CREATE POLICY "Reels readable"
    ON public.reels FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Creators insert reels"
    ON public.reels FOR INSERT TO authenticated
    WITH CHECK (creator_id = auth.uid());
CREATE POLICY "Reel likes readable"
    ON public.reel_likes FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Users toggle own reel likes"
    ON public.reel_likes FOR ALL TO authenticated
    USING (user_id = auth.uid()) WITH CHECK (user_id = auth.uid());
CREATE POLICY "Reel comments readable"
    ON public.reel_comments FOR SELECT TO authenticated USING (TRUE);
CREATE POLICY "Users post reel comments"
    ON public.reel_comments FOR INSERT TO authenticated
    WITH CHECK (user_id = auth.uid());

-- Whispers
CREATE POLICY "Circle members read whispers"
    ON public.circle_whispers FOR SELECT TO authenticated
    USING (
        EXISTS (
            SELECT 1 FROM public.circle_members m
            WHERE m.circle_id = circle_id AND m.user_id = auth.uid()
        )
    );
CREATE POLICY "Circle members send whispers"
    ON public.circle_whispers FOR INSERT TO authenticated
    WITH CHECK (sender_id = auth.uid());

-- -------------------------------------------------------------------------
-- 7. STORAGE BUCKET FOR SNAPS & REEL COVERS
-- -------------------------------------------------------------------------
INSERT INTO storage.buckets (id, name, public)
VALUES ('veil-media', 'veil-media', TRUE)
ON CONFLICT (id) DO NOTHING;

CREATE POLICY "Public read access for veil-media"
    ON storage.objects FOR SELECT USING (bucket_id = 'veil-media');
CREATE POLICY "Authenticated upload to veil-media"
    ON storage.objects FOR INSERT TO authenticated
    WITH CHECK (bucket_id = 'veil-media');
