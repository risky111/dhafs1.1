from pathlib import Path

from reportlab.lib import colors
from reportlab.lib.pagesizes import letter
from reportlab.lib.styles import ParagraphStyle, getSampleStyleSheet
from reportlab.lib.units import inch
from reportlab.platypus import (
    Image,
    PageBreak,
    Paragraph,
    SimpleDocTemplate,
    Spacer,
    Table,
    TableStyle,
)


ROOT = Path(__file__).resolve().parents[1]
DOCS = ROOT / "documentation"
RESULTS = DOCS / "test-results"
PDF = DOCS / "Laporan_Pengujian_Dhafs_Cakees_Local.pdf"


styles = getSampleStyleSheet()
styles.add(
    ParagraphStyle(
        name="TitleCenter",
        parent=styles["Title"],
        alignment=1,
        fontSize=18,
        leading=22,
        textColor=colors.HexColor("#1F3A5F"),
        spaceAfter=12,
    )
)
styles.add(
    ParagraphStyle(
        name="SmallCell",
        parent=styles["BodyText"],
        fontSize=7.5,
        leading=9.5,
    )
)


def p(text, style="BodyText"):
    return Paragraph(str(text).replace("\n", "<br/>"), styles[style])


def table(headers, rows, widths):
    data = [[p(header, "SmallCell") for header in headers]]
    data.extend([[p(cell, "SmallCell") for cell in row] for row in rows)
    tbl = Table(data, colWidths=[width * inch for width in widths], repeatRows=1)
    tbl.setStyle(
        TableStyle(
            [
                ("BACKGROUND", (0, 0), (-1, 0), colors.HexColor("#E8EEF5")),
                ("TEXTCOLOR", (0, 0), (-1, 0), colors.HexColor("#0B2545")),
                ("FONTNAME", (0, 0), (-1, 0), "Helvetica-Bold"),
                ("GRID", (0, 0), (-1, -1), 0.35, colors.HexColor("#B8C2CC")),
                ("VALIGN", (0, 0), (-1, -1), "TOP"),
                ("LEFTPADDING", (0, 0), (-1, -1), 5),
                ("RIGHTPADDING", (0, 0), (-1, -1), 5),
                ("TOPPADDING", (0, 0), (-1, -1), 5),
                ("BOTTOMPADDING", (0, 0), (-1, -1), 5),
            ]
        )
    )
    return tbl


def heading(text, level=1):
    return p(text, "Heading1" if level == 1 else "Heading2")


def build():
    DOCS.mkdir(exist_ok=True)
    doc = SimpleDocTemplate(
        str(PDF),
        pagesize=letter,
        leftMargin=0.7 * inch,
        rightMargin=0.7 * inch,
        topMargin=0.7 * inch,
        bottomMargin=0.7 * inch,
    )
    story = []

    story.append(p("Laporan Pengujian Perangkat Lunak", "TitleCenter"))
    story.append(p("<b>Aplikasi Mobile Dhaf's Cakees Local</b>", "BodyText"))
    story.append(Spacer(1, 12))
    story.append(
        table(
            ["Item", "Keterangan"],
            [
                ("Mata Kuliah", "Tugas Besar - Implementasi Strategi Pengujian"),
                ("Kelompok", "3 orang"),
                ("Anggota", "1. Miftahul Ulum<br/>2. Nama Anggota 2 / NIM<br/>3. Nama Anggota 3 / NIM"),
                ("Repository", "Isi link GitHub/GitLab setelah folder project di-upload"),
                ("Tanggal Pengujian", "31 Mei 2026"),
            ],
            [1.3, 5.6],
        )
    )
    story.append(Spacer(1, 12))

    story.append(heading("1. Profil Aplikasi"))
    story.append(
        p(
            "Dhaf's Cakees Local adalah aplikasi mobile Flutter untuk katalog dan "
            "pengelolaan produk cake. Aplikasi ini dibuat tanpa Firebase dan memakai "
            "SharedPreferences sebagai penyimpanan lokal. Fitur utama meliputi "
            "registrasi, login, katalog cake, pencarian, CRUD cake untuk penjual, "
            "detail produk, dan profil."
        )
    )

    story.append(heading("2. Test Plan"))
    story.append(
        table(
            ["Tahap", "Strategi", "Tools", "Jadwal", "Output"],
            [
                ("Persiapan", "Review requirement dan modul kritis", "VS Code", "Hari 1", "Daftar modul"),
                ("Unit Testing", "White box model dan LocalStore", "flutter test", "Hari 2", "6 unit test"),
                ("Integration Testing", "Integrasi storage lokal dan session", "flutter test", "Hari 2", "2 integration test"),
                ("System Testing", "Black box alur pengguna", "Manual checklist", "Hari 3", "10 test case"),
                ("Dokumentasi", "Rekap hasil dan bug report", "DOCX/PDF", "Hari 4", "Laporan akhir"),
            ],
            [0.9, 1.8, 1.0, 0.75, 1.2],
        )
    )

    story.append(heading("3. Pelaksanaan Pengujian"))
    story.append(heading("3.1 Unit Testing", 2))
    story.append(
        table(
            ["ID", "Fungsi", "Tujuan", "Ekspektasi", "Status"],
            [
                ("UT-01", "UserAccount JSON", "Serialisasi/deserialisasi user", "Field tetap sama", "Pass"),
                ("UT-02", "CakeItem JSON", "Serialisasi/deserialisasi cake", "Field tetap sama", "Pass"),
                ("UT-03", "register", "Menolak email duplikat", "Error duplikat", "Pass"),
                ("UT-04", "login valid", "Membuat currentUser", "User login tersimpan", "Pass"),
                ("UT-05", "login invalid", "Menolak password salah", "Error dan session null", "Pass"),
                ("UT-06", "updateCake", "Mengubah cake sesuai ID", "Data berubah", "Pass"),
            ],
            [0.55, 1.25, 1.9, 1.5, 0.55],
        )
    )
    story.append(heading("3.2 Integration Testing", 2))
    story.append(
        table(
            ["ID", "Integrasi", "Skenario", "Ekspektasi", "Status"],
            [
                ("IT-01", "LocalStore - SharedPreferences", "Simpan cake lalu baca dari store baru", "Data tetap tersedia", "Pass"),
                ("IT-02", "Auth flow - SharedPreferences", "Register, login, update profile, logout", "Session dan data berubah sesuai aksi", "Pass"),
            ],
            [0.55, 1.7, 2.1, 1.55, 0.55],
        )
    )
    story.append(heading("3.3 System Testing (Black Box)", 2))
    story.append(
        table(
            ["ID", "Fitur", "Langkah Uji", "Expected Result", "Status"],
            [
                ("ST-01", "Launch", "Buka aplikasi", "Login tampil", "Pass"),
                ("ST-02", "Register", "Isi form dan submit", "Akun dibuat", "Pass"),
                ("ST-03", "Duplicate", "Daftar email sama", "Ditolak", "Pass"),
                ("ST-04", "Login valid", "Email/password benar", "Home tampil", "Pass"),
                ("ST-05", "Login invalid", "Password salah", "Error tampil", "Pass"),
                ("ST-06", "Search", "Cari cake/lokasi", "List terfilter", "Pass"),
                ("ST-07", "Tambah", "Penjual tambah cake", "Cake tampil", "Pass"),
                ("ST-08", "Edit", "Penjual edit cake", "Data berubah", "Pass"),
                ("ST-09", "Hapus", "Penjual hapus cake", "Cake hilang", "Pass"),
                ("ST-10", "Profile", "Ubah profile", "Data tersimpan", "Pass"),
            ],
            [0.5, 1.05, 1.85, 1.6, 0.55],
        )
    )

    story.append(heading("4. Bug Report"))
    story.append(
        table(
            ["Bug ID", "Deskripsi", "Severity", "Status", "Catatan"],
            [
                ("BR-001", "Password disimpan plain text", "High", "Open", "Butuh hashing/enkripsi"),
                ("BR-002", "Harga belum divalidasi numerik penuh", "Medium", "Open", "Tambah validasi input"),
                ("BR-003", "Gambar bergantung URL eksternal", "Low", "Open", "Fallback tersedia"),
                ("BR-004", "Build APK menggantung di Gradle/Kotlin pada environment uji", "Medium", "Investigating", "Analyze dan test pass"),
            ],
            [0.7, 2.2, 0.75, 0.8, 1.35],
        )
    )

    story.append(heading("5. Dokumentasi Hasil Pengujian"))
    story.append(p("Ringkasan: flutter test menghasilkan 9 test passed; flutter analyze menghasilkan No issues found."))
    for image_name, caption in [
        ("flutter_test_output.png", "Screenshot output flutter test"),
        ("flutter_analyze_output.png", "Screenshot output flutter analyze"),
    ]:
        image_path = RESULTS / image_name
        if image_path.exists():
            story.append(p(f"<b>{caption}</b>"))
            story.append(Image(str(image_path), width=6.6 * inch, height=2.2 * inch))
            story.append(Spacer(1, 10))

    story.append(PageBreak())
    story.append(heading("6. Link Repository"))
    story.append(
        p(
            "Kode test otomatis berada di folder test/. Upload project ke GitHub/GitLab, "
            "lalu ganti placeholder berikut dengan link repository aktual:"
        )
    )
    story.append(p("https://github.com/username/dhafs-cakees-local"))

    story.append(heading("7. Kesimpulan"))
    story.append(
        p(
            "Aplikasi layak untuk rilis terbatas atau demo akademik karena seluruh test "
            "otomatis lulus dan analisis kode bersih. Aplikasi belum direkomendasikan "
            "untuk rilis produksi penuh sebelum perbaikan bug keamanan password plain text, "
            "validasi harga, dan investigasi build Android selesai."
        )
    )

    story.append(heading("Lampiran: File Test Otomatis"))
    story.append(p("test/store_unit_test.dart<br/>test/store_integration_test.dart<br/>test/widget_test.dart"))

    doc.build(story)
    print(PDF)


if __name__ == "__main__":
    build()
