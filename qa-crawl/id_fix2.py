import json
from pathlib import Path

path = Path(
    r"c:\Users\abe\Documents\Websites\Seerah\seerah-mobile\seerah_app\assets\i18n\id.json"
)
pack = json.loads(path.read_text(encoding="utf-8"))
ui = pack["ui"]
more = {
    "navQuran": "Al-Qur'an",
    "navSalah": "Salat",
    "qiblaShort": "Kiblat",
    "continuePartNamed": "Lanjutkan Bagian {n}: {title}",
    "nextPrayer": "Salat berikutnya",
    "prayerTimesUnavailable": "Atur lokasi Anda untuk melihat waktu salat",
    "welcomeTour": "Tur selamat datang",
    "alreadyLearningPrompt": "Sudah belajar di perangkat lain?",
    "oneTimePayment": "Pembayaran satu kali",
    "getFullAccess": "Dapatkan Akses Penuh",
    "includedCancelAnytime": "Batalkan kapan saja, tanpa ikatan",
    "createAccountSyncDevices": "Buat akun untuk sinkron di semua perangkat (opsional)",
    "forgotPasswordPrompt": "Masukkan email Anda dan kami akan mengirim tautan atur ulang",
    "sendResetLink": "Kirim Tautan Atur Ulang",
    "resetLinkSent": "Jika ada akun dengan email ini, Anda akan menerima tautan untuk mengatur ulang kata sandi.",
    "resetLinkHint": "Periksa folder spam, dan pastikan emailnya benar.",
    "backToSignIn": "Kembali ke Masuk",
    "resetEmailFailed": "Tidak dapat mengirim email atur ulang. Silakan coba lagi.",
    "freePartStartDescription": "Mulai dari Wahyu Pertama — malam di Gua Hira — lalu ikuti Seerah sebagai satu kisah yang tersambung.",
    "getTheFullCourse": "Dapatkan kursus lengkap",
    "lockedNavBody": "Pilih paket untuk membuka Pelajaran, Sumber daya, Referensi, dan Kemajuan — Wahyu Pertama (Bagian 15) tetap gratis.",
    "currentPassword": "Kata sandi saat ini",
    "enterCurrentPassword": "Masukkan kata sandi saat ini",
    "newPasswordField": "Kata sandi baru",
    "atLeast8Chars": "Minimal 8 karakter",
    "confirmNewPassword": "Konfirmasi kata sandi baru",
    "reenterNewPassword": "Masukkan lagi kata sandi baru",
    "passwordsMatch": "Kata sandi cocok",
    "passwordsDontMatch": "Kata sandi tidak cocok",
    "updatePasswordButton": "Perbarui Kata Sandi",
    "passwordUpdatedSuccess": "Kata sandi berhasil diperbarui.",
    "saving": "Menyimpan…",
    "couldNotUpdatePassword": "Tidak dapat memperbarui kata sandi. Silakan coba lagi.",
    "currentPlan": "Paket saat ini",
    "individualPlan": "Paket individu",
    "familyPlan": "Paket keluarga",
    "lifetimeAccess": "Akses seumur hidup",
    "renewsOn": "Diperpanjang {date}",
    "cancelsOn": "Berakhir {date}",
    "billedViaAppStore": "Ditagih melalui App Store — lihat Pengaturan untuk jumlah pastinya.",
    "billedViaPlayStore": "Ditagih melalui Google Play — lihat langganan Anda untuk jumlah pastinya.",
    "accountSettings": "Pengaturan akun",
    "exitGuestMode": "Keluar dari mode tamu",
    "exitGuestModeQuestion": "Keluar dari mode tamu?",
    "faqQPayment": "Pilihan pembayaran apa yang tersedia?",
    "faqAPayment": "Anda dapat melihat harga dan mengatur paket kapan saja dari Penagihan & Langganan di Akun.",
    "legalLastUpdated": "Terakhir diperbarui: {date}",
    "couldNotOpenEmailApp": "Tidak dapat membuka aplikasi email. Silakan kirim email ke {email}.",
}
added = 0
for k, v in more.items():
    if ui.get(k) != v:
        ui[k] = v
        added += 1
path.write_text(
    json.dumps(pack, ensure_ascii=False, separators=(",", ":")),
    encoding="utf-8",
)
print("set", added)
