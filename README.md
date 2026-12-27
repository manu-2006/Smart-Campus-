# Smart Campus: Android app and backend

## Get the APK (about 5 minutes)
1. Create a new private GitHub repository and upload everything in this folder (keep the `.github` folder).
2. Open the repo, then Actions, then "Build APK", then Run workflow.
3. When it finishes, download the `smart-campus-apk` artifact, unzip it, and install `app-debug.apk` on your phone.
   (Allow "install unknown apps" for your browser or file manager.)

The app files live in `app/src/main/assets/index.html`. To update the app, replace that file and run the workflow again.
For a Play Store release you need a signed release build and your own keystore.

## Backend
See `backend/README.md`. Run `backend/001_smart_campus.sql` in a new Supabase project.
