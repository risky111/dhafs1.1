import 'package:dhafs_cakees_local/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Integration Testing - LocalStore dan SharedPreferences', () {
    test('IT-01 data cake tersimpan dan dapat dibaca dari storage baru',
        () async {
      SharedPreferences.setMockInitialValues({});
      final firstStore = LocalStore(await SharedPreferences.getInstance());
      await firstStore.addCake(
        const CakeItem(
          id: 'cake-persist',
          title: 'Persistent Cake',
          price: '90000',
          description: 'Data tersimpan di SharedPreferences',
          note: 'Integration test',
          imageUrl: 'https://example.com/persist.jpg',
          location: 'Surabaya',
        ),
      );

      final secondStore = LocalStore(await SharedPreferences.getInstance());

      expect(secondStore.cakes.length, 1);
      expect(secondStore.cakes.first.title, 'Persistent Cake');
    });

    test('IT-02 register, login, update profile, dan logout terintegrasi',
        () async {
      SharedPreferences.setMockInitialValues({});
      final store = LocalStore(await SharedPreferences.getInstance());
      const user = UserAccount(
        id: 'user-flow',
        name: 'Flow User',
        email: 'flow@dhafs.test',
        password: 'password123',
        phone: '08123456789',
        birthDate: '2005-06-21',
        role: 'Penjual',
      );

      expect(await store.register(user), isNull);
      expect(await store.login(user.email, user.password), isNull);
      expect(store.currentUser?.name, 'Flow User');

      await store.updateCurrentUser(user.copyWith(name: 'Updated User'));
      expect(store.currentUser?.name, 'Updated User');

      await store.logout();
      expect(store.currentUser, isNull);
    });
  });
}
