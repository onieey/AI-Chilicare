# ChiliCare AI – web app (live camera + your YOLOv11-seg model)

Folder ini ialah apps penuh. Tiada model dimasukkan — upload best.onnx sendiri di Model → Versions,
selepas itu pengesanan berjalan terus dalam peranti.

## A. Uji di laptop (webcam)
1. Buka terminal dalam folder `ChiliCare-web`.
2. Jalankan:  `python -m http.server 8000`
3. Buka `http://localhost:8000` dalam Chrome/Edge, tekan **Live**, benarkan kamera.

> Jangan buka `index.html` dengan double-click (file://) – kamera dan model perlukan alamat http.

## B. Guna di telefon (perlu HTTPS)
Pilih satu (percuma):
- **Cloudflare Pages**: dash.cloudflare.com → Workers & Pages → Create → Pages → *Upload assets* → seret folder `ChiliCare-web` → Deploy.
- **Vercel**: vercel.com → Add New → Project → seret folder (atau `npx vercel` dalam folder).
- **Netlify Drop**: app.netlify.com/drop → seret folder.

Buka link HTTPS di telefon → benarkan kamera → menu browser → **Add to Home Screen**.
Selepas buka sekali, apps & model disimpan dalam telefon dan boleh digunakan tanpa internet.

## C. Tukar model selepas latih semula
`yolo export model=runs/segment/<run>/weights/best.pt format=onnx imgsz=640`
Upload best.onnx baharu di Model → Versions (Add a model), kemudian padam versi lama
(atau upload terus dalam apps: Model → Versions).

Tip: tambah `?frame` pada URL untuk lihat paparan simulator (Desktop / Tablet / Phone).

## D. Sign in dengan Google + sync (Supabase)
1. supabase.com → New project `chilicare` → region Southeast Asia (Singapore).
2. SQL Editor → tampal isi `supabase-setup.sql` → Run.
3. Google Cloud Console (console.cloud.google.com) → APIs & Services → OAuth consent screen (External, isi nama app + email) → Credentials → Create credentials → OAuth client ID → Web application.
   - Authorized redirect URI: salin dari Supabase → Authentication → Providers → Google (bentuk `https://<projek>.supabase.co/auth/v1/callback`).
4. Salin Client ID + Client Secret ke Supabase → Authentication → Providers → Google → Enable → Save.
5. Supabase → Authentication → URL Configuration: Site URL = link Cloudflare anda (cth `https://chilicare.pages.dev`), Redirect URLs = link yang sama + `/**`.
6. Isi `SB_URL` dan `SB_KEY` dalam index.html (Project Settings → API: Project URL + anon/publishable key).
7. Buka app → Settings → Account & sync → Continue with Google.

Yang di-sync: imbasan + keputusan AI, lokasi, tetapan, foto penuh (bucket `photos`, 1 GB percuma). Projek percuma tidur selepas 7 hari tidak digunakan — buka Supabase dashboard → Restore jika berlaku.
