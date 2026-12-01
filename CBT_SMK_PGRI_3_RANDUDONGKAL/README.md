# CBT SMK PGRI 3 RANDUDONGKAL

Starter aplikasi CBT online berbasis HTML/CSS/JavaScript, Supabase, dan Netlify.

## Isi paket
- `index.html`, `style.css`, `app.js`: antarmuka dan alur CBT.
- `config.js`: konfigurasi Supabase.
- `supabase_schema.sql`: tabel, relasi, dan Row Level Security awal.
- `netlify.toml`: konfigurasi deploy Netlify.

## Instalasi
1. Buat project di https://supabase.com dan catat Project URL serta anon/publishable key.
2. Buka SQL Editor pada Supabase, jalankan seluruh isi `supabase_schema.sql`.
3. Buka `config.js`, ganti `YOUR-PROJECT` dan `YOUR_SUPABASE_ANON_OR_PUBLISHABLE_KEY` dengan data project Anda. Jangan pernah menaruh `service_role` key di frontend.
4. Di Supabase > Authentication > Providers, aktifkan Email. Untuk akun sekolah, administrator membuat akun melalui Authentication > Users (Invite/Add user).
5. Setelah membuat user Auth, tambahkan profil melalui SQL Editor (ganti UUID dan data):
   ```sql
   insert into public.profiles(id,full_name,role,class_name)
   values ('UUID-DARI-AUTH','Nama Guru','guru',null);
   ```
   Role dapat `admin`, `guru`, atau `siswa`. Buat satu profil admin pertama secara manual.
6. Uji lokal dengan server statis (misalnya VS Code Live Server), atau unggah seluruh isi folder ke Netlify.
7. Di Netlify pilih Add new site > Deploy manually, lalu seret folder hasil ekstrak ZIP. Tambahkan domain sekolah bila tersedia.

## Penggunaan
- Guru/admin: login, buat ujian, lalu buka Bank Soal untuk menambahkan soal pilihan ganda.
- Siswa: login, pilih Ujian Saya, masukkan token, lalu mulai.
- Monitoring/Hasil: guru/admin dapat melihat status, skor, dan jumlah peringatan.
- Akun tidak dibatasi oleh kode aplikasi; kapasitas nyata bergantung pada kuota Supabase, paket hosting, dan beban bersamaan.

## Penting sebelum dipakai untuk ujian resmi
Paket ini adalah starter yang dapat dijalankan setelah konfigurasi, bukan sistem pengawasan yang kebal kecurangan. Browser tidak dapat mencegah siswa memakai ponsel/perangkat lain. Deteksi pindah tab/fullscreen hanya mencatat indikasi dan bisa memiliki false positive.
Untuk produksi, wajib:
- Pindahkan validasi token, penilaian, serta kunci jawaban ke Supabase Edge Functions/RPC. Saat ini skema starter masih mengizinkan pengguna terautentikasi membaca `correct_answer`; jangan gunakan untuk ujian berisiko tinggi sebelum diperkeras.
- Buat endpoint aman untuk provisioning akun massal; jangan membagikan service-role key ke browser.
- Tambahkan rate limiting, backup, audit log, pembatasan percobaan, dan uji beban sesuai jumlah peserta.
- Tambahkan dukungan essay dan import Excel jika diperlukan; versi awal ini menyediakan pilihan ganda.
- Pertimbangkan mode kiosk/managed devices di perangkat sekolah untuk pengawasan lebih kuat.

## Troubleshooting
- "Profil belum dibuat": buat baris pada `profiles` dengan UUID yang sama seperti Auth user.
- "Invalid API key": periksa URL dan anon/publishable key di `config.js`.
- Data tidak tampil: pastikan SQL schema sudah dijalankan dan role profil benar.
