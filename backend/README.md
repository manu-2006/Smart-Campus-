# Backend setup (Supabase)

1. Create a new Supabase project (Pro plan before real launch).
2. Open SQL Editor, paste `001_smart_campus.sql`, run it.
3. Authentication settings: enable Email OTP, turn off password sign-in, set OTP expiry to 10 minutes, enable CAPTCHA and rate limits.
4. Add classes: insert into classes (id, course, sem) values ('MCA-3','MCA',3), ...
5. Create the first HOD: sign in once with the HOD email, then in SQL run
   update profiles set role='admin', status='approved' where email='hod@yourcollege.edu';
   (If the profile row does not exist, insert it with the user's id from auth.users.)
6. Edge Functions to add next (service role, never in the app):
   - create-faculty: admin only, creates the auth user and profile with role 'faculty'
   - qr-token: returns a signed code that changes every 10 seconds for one session
   - verify-attendance: checks distance, face match and the registered phone, then calls mark_attendance
7. App changes: replace the in-memory data in index.html with supabase-js calls (auth, tables, storage).
   Scoping is enforced by the policies in the SQL file, so the app only asks for data and the database decides.

## Push notifications
- The app already has the settings, the permission request and a native Android bridge (window.Android.notify).
- To reach phones when the app is closed, run `002_push.sql`, create a Firebase project, add `google-services.json`
  and the Firebase Messaging library to the Android app, then deploy the `send-push` Edge Function.

## End-to-end encryption
- Messages between a student and a teacher are encrypted in the app with AES-256-GCM. The key comes from an ECDH (P-256) exchange.
- Each device keeps its private key; only the public key and the ciphertext go to the server (`003_e2ee_and_requests.sql`).
- On Android, keep the private key in the Android Keystore. On the web, keep it as a non-extractable key in IndexedDB (the demo does this).
- Not end-to-end encrypted by design: assignments, submissions, complaints and attendance. Teachers and the HOD must read them, so they use TLS in transit and encryption at rest instead.
- Add multi-device support by giving each device its own key and encrypting to every device key.
