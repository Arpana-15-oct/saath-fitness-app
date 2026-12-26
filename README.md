# Saath (built on Flutter-Gym-App)
Live app: (add your link here)

Deploy the server first (Wrangler 4.45 or newer):

    cd worker
    npx wrangler deploy

Then use the URL it prints as COACH_URL (needed for AI Coach and Crew).

Run:
    flutter create . --platforms=web
    flutter pub get
    flutter run -d chrome --dart-define=COACH_URL=https://YOUR-WORKER.workers.dev
Web build for hosting: flutter build web --release --dart-define=COACH_URL=https://YOUR-WORKER.workers.dev (output in build/web)

- Dark/lime theme, 2-minute start, comeback bonus
- Sample exercise routines
- Crew codes are step snapshots, not live sync
- AI Coach: Llama 3.3 on Cloudflare Workers AI; no medical claims
Credit: based on the Flutter-Gym-App project (add original author and link here).
