import 'package:dhafs_cakees_local/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Unit Testing - model dan LocalStore', () {
    test('UT-01 UserAccount dapat dikonversi ke JSON dan kembali', () {
      const user = UserAccount(
        id: 'u-1',
        name: 'Miftahul Ulum',
        email: 'miftahul@student.uisi.ac.id',
        password: 'secret',
        phone: '081335324275',
        birthDate: '2005-06-21',
        role: 'Penjual',
      );

      final decoded = UserAccount.fromJson(user.toJson());

      expect(decoded.id, user.id);
      expect(decoded.email, user.email);
      expect(decoded.role, user.role);
    });

    test('UT-02 CakeItem dapat dikonversi ke JSON dan kembali', () {
      const cake = CakeItem(
        id: 'cake-1',
        title: 'Chocolate Cake',
        price: '75000',
        description: 'Cake cokelat',
        note: 'Ready stock',
        imageUrl: 'https://example.com/cake.jpg',
        location: 'Gresik',
      );

      final decoded = CakeItem.fromJson(cake.toJson());

      expect(decoded.title, 'Chocolate Cake');
      expect(decoded.price, '75000');
      expect(decoded.location, 'Gresik');
    });

    test('UT-03 register menolak email duplikat', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      final user = sampleUser(email: 'seller@dhafs.test');

      expect(await store.register(user), isNull);
      expect(await store.register(user), 'Email sudah terdaftar.');
      expect(store.users.length, 1);
    });

    test('UT-04 login berhasil membuat currentUser', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      await store.register(sampleUser(email: 'buyer@dhafs.test'));

      final error = await store.login('buyer@dhafs.test', 'password123');

      expect(error, isNull);
      expect(store.currentUser?.email, 'buyer@dhafs.test');
    });

    test('UT-05 login gagal jika password salah', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      await store.register(sampleUser(email: 'buyer@dhafs.test'));

      final error = await store.login('buyer@dhafs.test', 'salah');

      expect(error, 'Email atau password salah.');
      expect(store.currentUser, isNull);
    });

    test('UT-06 updateCake mengganti data cake yang sesuai ID', () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      await store.addCake(sampleCake(id: 'cake-edit', title: 'Old Cake'));

      await store.updateCake(sampleCake(id: 'cake-edit', title: 'New Cake'));

      expect(store.cakes.single.title, 'New Cake');
    });
  });
}

UserAccount sampleUser({String email = 'user@dhafs.test'}) {
  return UserAccount(
    id: 'user-${email.hashCode}',
    name: 'User Test',
    email: email,
    password: 'password123',
    phone: '0800000000',
    birthDate: '2005-01-01',
    role: 'Penjual',
  );
}

CakeItem sampleCake({String id = 'cake-1', String title = 'Sample Cake'}) {
  return CakeItem(
    id: id,
    title: title,
    price: '50000',
    description: 'Deskripsi cake untuk test',
    note: 'Catatan test',
    imageUrl: 'https://example.com/cake.jpg',
    location: 'Gresik',
  );
}
