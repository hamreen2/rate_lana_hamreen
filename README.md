# Rate Lana and Hamreen

A live feedback app: students scan a QR code, choose **Lana Sardar** or **Hamreen Ahmad**, give 1 to 5 stars and an optional comment. The projector screen shows each person's average, vote count and comments in real time.

- Front end: Flutter web (two screens: `#/` rate form, `#/wall` live results)
- Back end: Supabase (table `person_feedback`, Row Level Security, Realtime)
- Hosting: GitHub Pages, built by GitHub Actions on every push to `main`

Database: `supabase/setup.sql`. The Supabase URL and public key are in `lib/config.dart` (the public key is safe to publish; never put a secret key here).

Run locally: `flutter run -d chrome`
