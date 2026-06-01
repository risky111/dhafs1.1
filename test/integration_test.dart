// import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dhafs_cakees_local/main.dart';

Future<LocalStore> createStore() async {
  final prefs = await SharedPreferences.getInstance();
  final store = LocalStore(prefs);
  await store.ensureSeedData();
  return store;
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('1. Alur Auth sistem: register -> login -> logout',
      (tester) async {
    final store = await createStore();

    final user = const UserAccount(
      id: 'u-sys-1',
      name: 'Syaikhu',
      email: 'syaikhu@mail.com',
      password: 'password123',
      phone: '08123456',
      birthDate: '',
      role: 'Penjual',
    );

    expect(await store.register(user), isNull);
    expect(store.users.any((u) => u.email == user.email), isTrue);

    expect(await store.login(user.email, user.password), isNull);
    expect(store.currentUser?.name, 'Syaikhu');

    await tester.pumpWidget(DhafsCakeesApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Halo, Syaikhu'), findsOneWidget);

    await store.logout();
    await tester.pumpWidget(DhafsCakeesApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Masuk ke Dhaf\'s Cakees'), findsOneWidget);
  });

  testWidgets('2. Alur sistem CRUD cake untuk penjual', (tester) async {
    final store = await createStore();

    final seller = const UserAccount(
      id: 'u-seller-1',
      name: 'Admin',
      email: 'admin@mail.com',
      password: '123',
      phone: '0812345678',
      birthDate: '',
      role: 'Penjual',
    );

    await store.register(seller);
    expect(await store.login(seller.email, seller.password), isNull);

    final cake = const CakeItem(
      id: 'cake-sys-1',
      title: 'Kue Lapis Legit',
      price: '150000',
      description: 'Enak',
      note: 'Test cake',
      imageUrl: '',
      location: 'Surabaya',
    );

    await store.addCake(cake);
    expect(store.cakes.any((c) => c.id == cake.id), isTrue);

    await store.deleteCake(cake.id);
    expect(store.cakes.where((c) => c.id == cake.id), isEmpty);
  });

  testWidgets('3. Alur sistem update profile: edit nama user', (tester) async {
    final store = await createStore();

    final user = const UserAccount(
      id: 'u-user-1',
      name: 'User Lama',
      email: 'user@mail.com',
      password: '123',
      phone: '0812345678',
      birthDate: '',
      role: 'Pembeli',
    );

    await store.register(user);
    expect(await store.login(user.email, user.password), isNull);

    final updated = user.copyWith(name: 'User Baru');
    await store.updateCurrentUser(updated);

    expect(store.users.firstWhere((u) => u.id == user.id).name,
        'User Baru');

    await tester.pumpWidget(DhafsCakeesApp(store: store));
    await tester.pumpAndSettle();
    expect(find.text('Halo, User Baru'), findsOneWidget);
  });
}