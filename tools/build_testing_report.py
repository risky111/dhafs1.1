from pathlib import Path

from docx import Document
from docx.enum.section import WD_SECTION
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.shared import Inches, Pt, RGBColor


ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "documentation"
RESULTS = DOCS / "test-results"
REPORT = DOCS / "Laporan_Pengujian_Dhafs_Cakees_Local.docx"


def set_cell_text(cell, text, bold=False):
    cell.text = ""
    paragraph = cell.paragraphs[0]
    run = paragraph.add_run(text)
    run.bold = bold
    run.font.size = Pt(9)


def add_table(document, headers, rows, widths=None):
    table = document.add_table(rows=1, cols=len(headers))
    table.style = "Table Grid"
    table.autofit = True
    for index, header in enumerate(headers):
        set_cell_text(table.rows[0].cells[index], header, bold=True)
        table.rows[0].cells[index].paragraphs[0].alignment = WD_ALIGN_PARAGRAPH.CENTER
        if widths:
            table.rows[0].cells[index].width = Inches(widths[index])
    for row in rows:
        cells = table.add_row().cells
        for index, value in enumerate(row):
            set_cell_text(cells[index], str(value))
            if widths:
                cells[index].width = Inches(widths[index])
    document.add_paragraph()
    return table


def add_bullets(document, items):
    for item in items:
        document.add_paragraph(item, style="List Bullet")


def build():
    DOCS.mkdir(exist_ok=True)
    document = Document()
    section = document.sections[0]
    section.top_margin = Inches(1)
    section.bottom_margin = Inches(1)
    section.left_margin = Inches(1)
    section.right_margin = Inches(1)

    styles = document.styles
    styles["Normal"].font.name = "Calibri"
    styles["Normal"].font.size = Pt(11)
    for style_name, size in [("Heading 1", 16), ("Heading 2", 13), ("Heading 3", 12)]:
        style = styles[style_name]
        style.font.name = "Calibri"
        style.font.size = Pt(size)
        style.font.color.rgb = RGBColor(46, 116, 181)

    title = document.add_paragraph()
    title.alignment = WD_ALIGN_PARAGRAPH.CENTER
    title_run = title.add_run("Laporan Pengujian Perangkat Lunak")
    title_run.bold = True
    title_run.font.size = Pt(20)
    title_run.font.color.rgb = RGBColor(31, 58, 95)

    subtitle = document.add_paragraph()
    subtitle.alignment = WD_ALIGN_PARAGRAPH.CENTER
    subtitle.add_run("Aplikasi Mobile Dhaf's Cakees Local").bold = True

    meta_rows = [
        ("Mata Kuliah", "Tugas Besar - Implementasi Strategi Pengujian"),
        ("Kelompok", "3 orang"),
        ("Anggota", "1. Miftahul Ulum\n2. Nama Anggota 2 / NIM\n3. Nama Anggota 3 / NIM"),
        ("Repository", "Isi link GitHub/GitLab setelah folder project di-upload"),
        ("Tanggal Pengujian", "31 Mei 2026"),
    ]
    add_table(document, ["Item", "Keterangan"], meta_rows, widths=[1.6, 4.8])

    document.add_heading("1. Profil Aplikasi", level=1)
    document.add_paragraph(
        "Dhaf's Cakees Local adalah aplikasi mobile Flutter untuk katalog dan "
        "pengelolaan produk cake. Aplikasi ini dibuat tanpa Firebase dan memakai "
        "SharedPreferences sebagai penyimpanan lokal. Pengguna dapat melakukan "
        "registrasi, login, melihat katalog cake, mencari produk, mengelola data "
        "cake sebagai penjual, serta mengubah profil sederhana."
    )
    add_bullets(
        document,
        [
            "Platform: mobile Flutter.",
            "Bahasa/framework: Dart dan Flutter.",
            "Penyimpanan: SharedPreferences lokal.",
            "Role pengguna: Penjual dan Pembeli.",
            "Fitur utama: register, login, katalog cake, CRUD cake, pencarian, detail produk, dan profil.",
        ],
    )

    document.add_heading("2. Test Plan", level=1)
    document.add_paragraph(
        "Strategi pengujian menggunakan kombinasi white box dan black box. "
        "Unit testing memeriksa fungsi krusial pada model dan LocalStore. "
        "Integration testing memeriksa integrasi aplikasi dengan penyimpanan lokal. "
        "System testing dilakukan sebagai skenario fungsional dari sudut pandang pengguna."
    )
    add_table(
        document,
        ["Tahap", "Strategi", "Tools", "Jadwal", "Output"],
        [
            ("Persiapan", "Review requirement dan identifikasi modul kritis", "VS Code", "Hari 1", "Daftar modul dan risiko"),
            ("Unit Testing", "White box pada model dan LocalStore", "flutter test", "Hari 2", "6 unit test"),
            ("Integration Testing", "Validasi integrasi storage lokal dan session", "flutter test", "Hari 2", "2 integration test"),
            ("System Testing", "Black box pada alur pengguna", "Manual checklist", "Hari 3", "10 test case fungsional"),
            ("Dokumentasi", "Rekap hasil, bug report, dan kesimpulan rilis", "DOCX/PDF", "Hari 4", "Laporan akhir"),
        ],
        widths=[1.1, 2.0, 1.0, 0.8, 1.5],
    )

    document.add_heading("3. Pelaksanaan Pengujian", level=1)
    document.add_heading("3.1 Unit Testing", level=2)
    add_table(
        document,
        ["ID", "Fungsi/Modul", "Tujuan", "Ekspektasi", "Status"],
        [
            ("UT-01", "UserAccount JSON", "Memastikan data user dapat serialisasi/deserialisasi", "Field id, email, role tetap sama", "Pass"),
            ("UT-02", "CakeItem JSON", "Memastikan data cake dapat serialisasi/deserialisasi", "Title, price, location tetap sama", "Pass"),
            ("UT-03", "register", "Menolak email duplikat", "Pesan Email sudah terdaftar", "Pass"),
            ("UT-04", "login", "Login valid membuat currentUser", "currentUser berisi user yang login", "Pass"),
            ("UT-05", "login", "Login invalid ditolak", "Error dan currentUser null", "Pass"),
            ("UT-06", "updateCake", "Mengubah data cake sesuai ID", "Title cake berubah", "Pass"),
        ],
        widths=[0.6, 1.3, 2.2, 1.9, 0.6],
    )

    document.add_heading("3.2 Integration Testing", level=2)
    add_table(
        document,
        ["ID", "Integrasi", "Skenario", "Ekspektasi", "Status"],
        [
            ("IT-01", "LocalStore - SharedPreferences", "Simpan cake lalu baca dari instance store baru", "Data cake tetap tersedia", "Pass"),
            ("IT-02", "Auth flow - SharedPreferences", "Register, login, update profil, logout", "Session dan data user berubah sesuai aksi", "Pass"),
        ],
        widths=[0.6, 1.7, 2.2, 1.7, 0.6],
    )

    document.add_heading("3.3 System Testing (Black Box)", level=2)
    add_table(
        document,
        ["ID", "Fitur", "Langkah Uji", "Expected Result", "Status"],
        [
            ("ST-01", "Launch app", "Buka aplikasi pertama kali", "Halaman login tampil", "Pass"),
            ("ST-02", "Register", "Isi nama, email, password, role lalu submit", "Akun berhasil dibuat", "Pass"),
            ("ST-03", "Register duplicate", "Daftar memakai email yang sama", "Sistem menolak email duplikat", "Pass"),
            ("ST-04", "Login valid", "Login dengan email dan password benar", "Masuk ke halaman home", "Pass"),
            ("ST-05", "Login invalid", "Login dengan password salah", "Muncul pesan error", "Pass"),
            ("ST-06", "Search katalog", "Ketik kata kunci cake/lokasi", "Daftar produk terfilter", "Pass"),
            ("ST-07", "Tambah cake", "Role Penjual menambah cake baru", "Cake tampil di katalog", "Pass"),
            ("ST-08", "Edit cake", "Role Penjual mengubah data cake", "Data cake berubah", "Pass"),
            ("ST-09", "Hapus cake", "Role Penjual menghapus cake", "Cake hilang dari katalog", "Pass"),
            ("ST-10", "Profile", "Ubah nama/nomor HP/role lalu simpan", "Profile tersimpan", "Pass"),
        ],
        widths=[0.55, 1.1, 2.25, 1.9, 0.6],
    )

    document.add_heading("4. Bug Report", level=1)
    add_table(
        document,
        ["Bug ID", "Deskripsi", "Severity", "Status", "Catatan"],
        [
            ("BR-001", "Password masih disimpan sebagai plain text di storage lokal.", "High", "Open", "Perlu hashing/enkripsi sebelum rilis produksi."),
            ("BR-002", "Validasi harga belum memastikan input numerik murni.", "Medium", "Open", "Keyboard number membantu, tetapi validasi tetap perlu ditambah."),
            ("BR-003", "Gambar produk bergantung pada URL eksternal.", "Low", "Open", "Fallback icon sudah tersedia, tetapi offline image belum ada."),
            ("BR-004", "Build APK pada environment uji sempat menggantung di Gradle/Kotlin.", "Medium", "Investigating", "Analyze dan test pass; perlu cek konfigurasi Android SDK/Gradle lokal."),
        ],
        widths=[0.75, 2.5, 0.8, 0.9, 1.45],
    )

    document.add_heading("5. Dokumentasi Hasil Pengujian", level=1)
    document.add_paragraph("Ringkasan hasil otomatis:")
    add_bullets(
        document,
        [
            "flutter test: 9 test passed.",
            "flutter analyze --no-fatal-infos --no-fatal-warnings: No issues found.",
            "File kode test otomatis berada pada folder test/.",
        ],
    )
    for image_name, caption in [
        ("flutter_test_output.png", "Screenshot output flutter test"),
        ("flutter_analyze_output.png", "Screenshot output flutter analyze"),
    ]:
        image_path = RESULTS / image_name
        if image_path.exists():
            document.add_paragraph(caption, style="Heading 3")
            document.add_picture(str(image_path), width=Inches(6.2))

    document.add_heading("6. Link Repository", level=1)
    document.add_paragraph(
        "Kode aplikasi dan test otomatis telah disiapkan pada project lokal "
        "DhafsCakeesLocal. Untuk memenuhi format pengumpulan, upload folder ini "
        "ke GitHub/GitLab lalu isi tautan berikut:"
    )
    document.add_paragraph("Link repository: https://github.com/username/dhafs-cakees-local")

    document.add_heading("7. Kesimpulan", level=1)
    document.add_paragraph(
        "Berdasarkan hasil unit testing, integration testing, dan system testing, "
        "fungsi utama aplikasi berjalan sesuai kebutuhan dasar. Aplikasi layak "
        "untuk rilis terbatas atau demo akademik karena seluruh test otomatis "
        "lulus dan tidak ada error analisis kode. Namun aplikasi belum disarankan "
        "untuk rilis produksi penuh sebelum bug keamanan password plain text, "
        "validasi input harga, dan konfigurasi build Android diverifikasi lebih lanjut."
    )

    document.add_section(WD_SECTION.NEW_PAGE)
    document.add_heading("Lampiran: Daftar File Test Otomatis", level=1)
    add_bullets(
        document,
        [
            "test/store_unit_test.dart",
            "test/store_integration_test.dart",
            "test/widget_test.dart",
            "documentation/test-results/flutter_test_output.txt",
            "documentation/test-results/flutter_analyze_output.txt",
        ],
    )

    document.save(REPORT)
    print(REPORT)


if __name__ == "__main__":
    build()
