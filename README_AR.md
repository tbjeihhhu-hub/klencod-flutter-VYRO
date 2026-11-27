# VYRO recovery project

This is a Flutter source project assembled from the `main.dart` source provided in chat and the Supabase project details supplied by the user.

## Included in this recovery package
- Flutter app entry point and dark VYRO UI
- Supabase email/password sign-up and sign-in
- Video upload to the `vyro-videos` bucket (50 MB client-side check)
- Feed playback from `public.videos`
- Like/unlike records in `public.video_likes`
- SQL schema and RLS policies in `supabase/vyro_setup.sql`

## Setup
1. Open the folder in a Flutter IDE.
2. Run `flutter pub get`.
3. In Supabase Dashboard, open SQL Editor and run `supabase/vyro_setup.sql`.
4. Confirm the Storage bucket exists and is named exactly `vyro-videos`. The upload/delete policies already created in your dashboard should remain enabled.
5. In Supabase Authentication settings, configure email confirmation as desired.
6. Run on Android.

## Important limitations
- This package does not include the user's private GitHub repository history, Firebase config files, signing keys, or existing app icons because they were not accessible in this chat.
- The app currently implements email auth, upload, feed playback, and likes. Search, comments, follows, messaging, notifications, profile editing, moderation, and production-grade video transcoding are not implemented yet.
- Supabase publishable key is embedded in the app; this is expected for a client key. Never embed a Supabase secret/service-role key.
- Public bucket means anyone with a video URL can view it. Upload/delete are restricted by the storage policies.
- Please test with a non-critical test account before production.
