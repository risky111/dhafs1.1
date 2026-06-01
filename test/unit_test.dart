import 'package:dhafs_cakees_local/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('15 Fungsi Unit Testing Dhaf\'s Cakees', () {
    late LocalStore store;

    // Objek dummy untuk pengujian
    const dummyUser = UserAccount(
        id: 'u1',
        name: 'Andi',
        email: 'andi@mail.com',
        password: '123',
        phone: '0812',
        birthDate: '2000-01-01',
        role: 'Penjual');
    const dummyCake = CakeItem(
        id: 'c1',
        title: 'Brownies',
        price: '50000',
        description: 'Enak',
        note: '-',
        imageUrl: 'url',
        location: 'Gresik');

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      store = LocalStore(prefs);
    });

    // 1. Fungsi createId()
    group('1. createId()', () {
      test('1.1 Memastikan ID tidak kosong', () {
        expect(createId(), isNotEmpty);
      });
      test('1.2 Memastikan ID hanya berupa angka (String format)', () {
        final id = createId();
        expect(int.tryParse(id), isNotNull);
      });
      test('1.3 Memastikan ID yang dihasilkan unik', () {
        expect(createId(), isNot(equals(createId())));
      });
    });

    // 2. Fungsi UserAccount.copyWith()
    group('2. UserAccount.copyWith()', () {
      test('2.1 Mengubah atribut sesuai parameter (misal name)', () {
        final modified = dummyUser.copyWith(name: 'Budi');
        expect(modified.name, 'Budi');
      });
      test('2.2 Mengembalikan objek identik jika tanpa parameter', () {
        final same = dummyUser.copyWith();
        expect(same.name, dummyUser.name);
      });
      test('2.3 Atribut lain tetap utuh saat hanya satu yang diubah', () {
        final modified = dummyUser.copyWith(name: 'Budi');
        expect(modified.email, dummyUser.email);
        expect(modified.id, dummyUser.id);
      });
    });

    // 3. Fungsi UserAccount.fromJson()
    group('3. UserAccount.fromJson()', () {
      test('3.1 Membentuk objek dari JSON yang valid', () {
        final map = {'id': '1', 'name': 'Andi', 'role': 'Admin'};
        final user = UserAccount.fromJson(map);
        expect(user.name, 'Andi');
      });
      test('3.2 Menangani key null dengan default string kosong', () {
        final map = <String, dynamic>{'id': null, 'name': null};
        final user = UserAccount.fromJson(map);
        expect(user.name, '');
        expect(user.id, '');
      });
      test('3.3 Memberikan nilai default "Pembeli" jika role kosong', () {
        final map = <String, dynamic>{};
        final user = UserAccount.fromJson(map);
        expect(user.role, 'Pembeli');
      });
    });

    // 4. Fungsi UserAccount.toJson()
    group('4. UserAccount.toJson()', () {
      test('4.1 Map memuat semua key yang diwajibkan', () {
        final json = dummyUser.toJson();
        expect(json.keys, containsAll(['id', 'name', 'email', 'role']));
      });
      test('4.2 Nilai map persis sama dengan atribut objek', () {
        final json = dummyUser.toJson();
        expect(json['email'], dummyUser.email);
      });
      test('4.3 Hasil toJson bisa direverse secara identik oleh fromJson', () {
        final json = dummyUser.toJson();
        final backToObject = UserAccount.fromJson(json);
        expect(backToObject.id, dummyUser.id);
      });
    });

    // 5. Fungsi CakeItem.fromJson()
    group('5. CakeItem.fromJson()', () {
      test('5.1 Membentuk objek yang valid dari JSON lengkap', () {
        final map = {'id': '1', 'title': 'Lapis'};
        final cake = CakeItem.fromJson(map);
        expect(cake.title, 'Lapis');
      });
      test('5.2 Menangani json data kosong dengan string fallback', () {
        final cake = CakeItem.fromJson(<String, dynamic>{});
        expect(cake.price, '');
      });
      test('5.3 Tidak exception walau JSON dari sumber tidak utuh', () {
        final map = {'id': '1', 'description': null};
        expect(() => CakeItem.fromJson(map), returnsNormally);
      });
    });

    // 6. Fungsi CakeItem.toJson()
    group('6. CakeItem.toJson()', () {
      test('6.1 Menghasilkan map dengan kelengkapan key', () {
        final map = dummyCake.toJson();
        expect(map.containsKey('price'), true);
      });
      test('6.2 Nilai yang diekspor berformat tipe data valid', () {
        final map = dummyCake.toJson();
        expect(map['title'], isA<String>());
      });
      test('6.3 Parse ulang dari Map identik dengan data asli', () {
        final map = dummyCake.toJson();
        final recreated = CakeItem.fromJson(map);
        expect(recreated.id, dummyCake.id);
      });
    });

    // 7. Fungsi LocalStore.ensureSeedData()
    group('7. ensureSeedData()', () {
      test('7.1 Menambah 3 item kue saat data kosong', () async {
        await store.ensureSeedData();
        expect(store.cakes.length, 3);
      });
      test('7.2 Abaikan penambahan jika sudah ada data', () async {
        await store.addCake(dummyCake);
        await store.ensureSeedData();
        expect(store.cakes.length, 1);
      });
      test('7.3 Data inisial spesifik memiliki ID "cake-1"', () async {
        await store.ensureSeedData();
        expect(store.cakes.first.id, 'cake-1');
      });
    });

    // 8. Fungsi LocalStore.register()
    group('8. register()', () {
      test('8.1 Berhasil mendaftar (return null) & simpan data', () async {
        final error = await store.register(dummyUser);
        expect(error, isNull);
        expect(store.users.length, 1);
      });
      test('8.2 Gagal duplikasi email ("Email sudah terdaftar.")', () async {
        await store.register(dummyUser);
        final error = await store.register(dummyUser);
        expect(error, 'Email sudah terdaftar.');
      });
      test('8.3 Case-insensitive pada validasi email', () async {
        await store.register(dummyUser); // email: andi@mail.com
        final upperCaseEmail = dummyUser.copyWith(email: 'ANDI@MAIL.COM');
        final error = await store.register(upperCaseEmail);
        expect(error, 'Email sudah terdaftar.');
      });
    });

    // 9. Fungsi LocalStore.login()
    group('9. login()', () {
      test('9.1 Login berhasil, mengembalikan null', () async {
        await store.register(dummyUser);
        final error = await store.login('andi@mail.com', '123');
        expect(error, isNull);
      });
      test('9.2 Gagal jika password salah', () async {
        await store.register(dummyUser);
        final error = await store.login('andi@mail.com', 'salah');
        expect(error, 'Email atau password salah.');
      });
      test('9.3 Login case-insensitive pada email', () async {
        await store.register(dummyUser);
        final error = await store.login('ANDI@MAIL.COM', '123');
        expect(error, isNull);
        expect(store.currentUser?.id, dummyUser.id);
      });
    });

    // 10. Fungsi LocalStore.logout()
    group('10. logout()', () {
      test('10.1 Menghapus ID dari session key di backend/shared prefs',
          () async {
        await store.register(dummyUser);
        await store.login('andi@mail.com', '123');
        await store.logout();
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('session_user_id'), isNull);
      });
      test('10.2 Fungsi currentUser menjadi null', () async {
        await store.register(dummyUser);
        await store.login('andi@mail.com', '123');
        await store.logout();
        expect(store.currentUser, isNull);
      });
      test('10.3 Tidak crash saat dipanggil walau tidak ada session', () async {
        expect(() async => await store.logout(), returnsNormally);
      });
    });

    // 11. Fungsi LocalStore.saveUsers()
    group('11. saveUsers()', () {
      test('11.1 Menimpa list data user secara fisik di preferences', () async {
        await store.saveUsers([dummyUser]);
        expect(store.users.length, 1);
      });
      test('11.2 Bisa memulihkan integritas data yang baru di-save', () async {
        await store.saveUsers([dummyUser]);
        expect(store.users.first.email, dummyUser.email);
      });
      test('11.3 Berhasil menyimpan empty list (menghapus paksa)', () async {
        await store.saveUsers([dummyUser]);
        await store.saveUsers([]);
        expect(store.users, isEmpty);
      });
    });

    // 12. Fungsi LocalStore.updateCurrentUser()
    group('12. updateCurrentUser()', () {
      test('12.1 Update mengubah data spesifik tanpa menambah length list',
          () async {
        await store.register(dummyUser);
        final updated = dummyUser.copyWith(name: 'Update');
        await store.updateCurrentUser(updated);
        expect(store.users.length, 1);
        expect(store.users.first.name, 'Update');
      });
      test('12.2 Abaikan (tidak error) jika ID user tidak ada', () async {
        const ghostUser = UserAccount(
          id: 'xxx',
          name: 'Andi',
          email: 'andi@mail.com',
          password: '123',
          phone: '0812',
          birthDate: '2000-01-01',
          role: 'Penjual',
        );
        await store.updateCurrentUser(ghostUser);
        expect(store.users, isEmpty);
      });
      test('12.3 Data user lain di list tidak terpengaruh', () async {
        const user2 = UserAccount(
          id: 'u2',
          name: 'Zaki',
          email: 'zaki@m.com',
          password: '123',
          phone: '0812',
          birthDate: '2000-01-01',
          role: 'Penjual',
        );
        await store.register(dummyUser);
        await store.register(user2);
        await store.updateCurrentUser(dummyUser.copyWith(name: 'Andi Baru'));
        final checkUser2 = store.users.firstWhere((u) => u.id == 'u2');
        expect(checkUser2.name, 'Zaki');
      });
    });

    // 13. Fungsi LocalStore.addCake()
    group('13. addCake()', () {
      test('13.1 Menambah satu cake list secara sukses', () async {
        await store.addCake(dummyCake);
        expect(store.cakes.length, 1);
      });
      test('13.2 Objek tersimpan tidak korup parameternya', () async {
        await store.addCake(dummyCake);
        expect(store.cakes.last.title, dummyCake.title);
      });
      test('13.3 Dapat dipanggil saat array cake awal kosong', () async {
        final emptyState = store.cakes;
        expect(emptyState, isEmpty);
        await store.addCake(dummyCake);
        expect(store.cakes.isNotEmpty, true);
      });
    });

    // 14. Fungsi LocalStore.updateCake()
    group('14. updateCake()', () {
      test('14.1 Sukses mengganti field spesifik jika ID match', () async {
        await store.addCake(dummyCake);
        final edited = CakeItem(
            id: dummyCake.id,
            title: 'Baru',
            price: '99',
            description: '',
            note: '',
            imageUrl: '',
            location: '');
        await store.updateCake(edited);
        expect(store.cakes.first.title, 'Baru');
      });
      test('14.2 Tidak memodifikasi list jika ID tidak ditemukan', () async {
        await store.addCake(dummyCake);
        final fakeEdit = CakeItem(
            id: 'xxx',
            title: 'Baru',
            price: '99',
            description: '',
            note: '',
            imageUrl: '',
            location: '');
        await store.updateCake(fakeEdit);
        expect(store.cakes.first.title, dummyCake.title);
      });
      test('14.3 Panjang list tidak bertambah saat disisipkan data update',
          () async {
        await store.addCake(dummyCake);
        final edited = dummyCake; // misal harga ganti
        await store.updateCake(edited);
        expect(store.cakes.length, 1);
      });
    });

    // 15. Fungsi LocalStore.deleteCake()
    group('15. deleteCake()', () {
      test('15.1 Hapus item spesifik, array list berkurang 1', () async {
        await store.addCake(dummyCake);
        await store.deleteCake(dummyCake.id);
        expect(store.cakes, isEmpty);
      });
      test('15.2 Objek ditarget benar-benar hilang dari storage', () async {
        await store.addCake(dummyCake);
        await store.deleteCake(dummyCake.id);
        final hit = store.cakes.where((e) => e.id == dummyCake.id);
        expect(hit, isEmpty);
      });
      test('15.3 Tidak error & tidak hapus data lain jika ID ngawur', () async {
        await store.addCake(dummyCake);
        await store.deleteCake('ghost_id');
        expect(store.cakes.length, 1);
      });
    });
  });
}
