import 'dart:convert';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final store = LocalStore(await SharedPreferences.getInstance());
  await store.ensureSeedData();
  runApp(DhafsCakeesApp(store: store));
}

class DhafsCakeesApp extends StatelessWidget {
  const DhafsCakeesApp({super.key, required this.store});

  final LocalStore store;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "Dhaf's Cakees",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFB9334C),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFFFF7FA),
        useMaterial3: true,
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
      home: store.currentUser == null
          ? LoginPage(store: store)
          : HomePage(store: store),
    );
  }
}

class LocalStore {
  LocalStore(this._prefs);

  static const _usersKey = 'users';
  static const _cakesKey = 'cakes';
  static const _sessionKey = 'session_user_id';

  final SharedPreferences _prefs;

  UserAccount? get currentUser {
    final userId = _prefs.getString(_sessionKey);
    if (userId == null) return null;
    for (final user in users) {
      if (user.id == userId) return user;
    }
    return null;
  }

  List<UserAccount> get users {
    final raw = _prefs.getString(_usersKey);
    if (raw == null || raw.isEmpty) return [];
    return (jsonDecode(raw) as List)
        .map((item) => UserAccount.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  List<CakeItem> get cakes {
    final raw = _prefs.getString(_cakesKey);
    if (raw == null || raw.isEmpty) return [];
    return (jsonDecode(raw) as List)
        .map((item) => CakeItem.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> ensureSeedData() async {
    if (cakes.isNotEmpty) return;
    await saveCakes([
      CakeItem(
        id: 'cake-1',
        title: 'Chocolate Fudge Cake',
        price: '75000',
        description: 'Cake cokelat lembut dengan topping ganache.',
        note: 'Best seller untuk ulang tahun.',
        imageUrl:
            'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=900',
        location: 'Gresik',
      ),
      CakeItem(
        id: 'cake-2',
        title: 'Strawberry Cream Cake',
        price: '85000',
        description: 'Cake vanilla dengan cream dan stroberi segar.',
        note: 'Ready ukuran 16 cm dan 20 cm.',
        imageUrl:
            'https://images.unsplash.com/photo-1464349095431-e9a21285b5f3?w=900',
        location: 'Surabaya',
      ),
      CakeItem(
        id: 'cake-3',
        title: 'Mini Bento Cake',
        price: '35000',
        description: 'Bento cake kecil untuk hadiah personal.',
        note: 'Bisa custom tulisan sederhana.',
        imageUrl:
            'https://images.unsplash.com/photo-1586985289688-ca3cf47d3e6e?w=900',
        location: 'Lamongan',
      ),
    ]);
  }

  Future<String?> register(UserAccount user) async {
    final existing = users;
    final emailExists = existing.any(
      (item) => item.email.toLowerCase() == user.email.toLowerCase(),
    );
    if (emailExists) return 'Email sudah terdaftar.';
    existing.add(user);
    await saveUsers(existing);
    return null;
  }

  Future<String?> login(String email, String password) async {
    for (final user in users) {
      if (user.email.toLowerCase() == email.toLowerCase() &&
          user.password == password) {
        await _prefs.setString(_sessionKey, user.id);
        return null;
      }
    }
    return 'Email atau password salah.';
  }

  Future<void> logout() async {
    await _prefs.remove(_sessionKey);
  }

  Future<void> saveUsers(List<UserAccount> data) async {
    await _prefs.setString(
      _usersKey,
      jsonEncode(data.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> updateCurrentUser(UserAccount updated) async {
    final data = users;
    final index = data.indexWhere((item) => item.id == updated.id);
    if (index != -1) {
      data[index] = updated;
      await saveUsers(data);
    }
  }

  Future<void> saveCakes(List<CakeItem> data) async {
    await _prefs.setString(
      _cakesKey,
      jsonEncode(data.map((item) => item.toJson()).toList()),
    );
  }

  Future<void> addCake(CakeItem cake) async {
    final data = cakes..add(cake);
    await saveCakes(data);
  }

  Future<void> updateCake(CakeItem cake) async {
    final data = cakes;
    final index = data.indexWhere((item) => item.id == cake.id);
    if (index != -1) {
      data[index] = cake;
      await saveCakes(data);
    }
  }

  Future<void> deleteCake(String id) async {
    final data = cakes..removeWhere((item) => item.id == id);
    await saveCakes(data);
  }
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.password,
    required this.phone,
    required this.birthDate,
    required this.role,
  });

  final String id;
  final String name;
  final String email;
  final String password;
  final String phone;
  final String birthDate;
  final String role;

  UserAccount copyWith({
    String? name,
    String? email,
    String? password,
    String? phone,
    String? birthDate,
    String? role,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      phone: phone ?? this.phone,
      birthDate: birthDate ?? this.birthDate,
      role: role ?? this.role,
    );
  }

  factory UserAccount.fromJson(Map<String, dynamic> json) {
    return UserAccount(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      password: json['password'] ?? '',
      phone: json['phone'] ?? '',
      birthDate: json['birthDate'] ?? '',
      role: json['role'] ?? 'Pembeli',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'password': password,
      'phone': phone,
      'birthDate': birthDate,
      'role': role,
    };
  }
}

class CakeItem {
  const CakeItem({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.note,
    required this.imageUrl,
    required this.location,
  });

  final String id;
  final String title;
  final String price;
  final String description;
  final String note;
  final String imageUrl;
  final String location;

  factory CakeItem.fromJson(Map<String, dynamic> json) {
    return CakeItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      price: json['price'] ?? '',
      description: json['description'] ?? '',
      note: json['note'] ?? '',
      imageUrl: json['imageUrl'] ?? '',
      location: json['location'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'note': note,
      'imageUrl': imageUrl,
      'location': location,
    };
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key, required this.store});

  final LocalStore store;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() => _isLoading = true);
    final error = await widget.store.login(_email.text.trim(), _password.text);
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      showSnack(context, error);
      return;
    }

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => HomePage(store: widget.store)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Masuk ke Dhaf\'s Cakees',
      child: Column(
        children: [
          AppTextField(
            controller: _email,
            label: 'Email',
            icon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _password,
            label: 'Password',
            icon: Icons.lock_outline,
            obscureText: true,
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _isLoading ? null : _login,
            icon: _isLoading
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.login),
            label: const Text('Login'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
          const SizedBox(height: 8),
          TextButton(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => RegisterPage(store: widget.store),
                ),
              );
            },
            child: const Text('Buat akun baru'),
          ),
        ],
      ),
    );
  }
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key, required this.store});

  final LocalStore store;

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Tambahkan GlobalKey untuk manajemen Form
  final _formKey = GlobalKey<FormState>();
  
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _phone = TextEditingController();
  final _birthDate = TextEditingController();
  String _role = 'Penjual';
  bool _isLoading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _phone.dispose();
    _birthDate.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(2005, 1, 1),
      firstDate: DateTime(1950),
      lastDate: DateTime.now(),
    );
    if (date != null) {
      _birthDate.text =
          '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    }
  }

  Future<void> _register() async {
    // Validasi semua field yang ada di dalam Form
    // Jika ada yang tidak valid, proses akan berhenti dan field akan berwarna merah
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);
    final error = await widget.store.register(
      UserAccount(
        id: createId(),
        name: _name.text.trim(),
        email: _email.text.trim(),
        password: _password.text,
        phone: _phone.text.trim(),
        birthDate: _birthDate.text.trim(),
        role: _role,
      ),
    );
    if (!mounted) return;
    setState(() => _isLoading = false);

    if (error != null) {
      showSnack(context, error);
      return;
    }

    showSnack(context, 'Akun berhasil dibuat. Silakan login.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AuthShell(
      title: 'Buat Akun Baru',
      // Bungkus Column dengan Form
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            AppTextField(
              controller: _name,
              label: 'Nama',
              icon: Icons.person_outline,
              keyboardType: TextInputType.name,
              textInputAction: TextInputAction.next, // Menampilkan tombol Next di keyboard
              validator: (value) => value == null || value.trim().isEmpty ? 'Nama wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _email,
              label: 'Email',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress, // Memastikan keyboard memiliki simbol @
              textInputAction: TextInputAction.next,
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Email wajib diisi';
                if (!value.contains('@')) return 'Format email tidak valid';
                return null;
              },
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _password,
              label: 'Password',
              icon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.next,
              validator: (value) => value == null || value.isEmpty ? 'Password wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _phone,
              label: 'Nomor HP',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone, // Menampilkan Numpad
              textInputAction: TextInputAction.done, // Menampilkan tombol Done/Selesai
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Nomor HP wajib diisi';
                final pattern = RegExp(r'^\+?\d{7,15}$');
                if (!pattern.hasMatch(value.trim())) {
                  return 'Nomor HP tidak valid (7-15 digit angka)';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _birthDate,
              label: 'Tanggal lahir',
              icon: Icons.calendar_today_outlined,
              readOnly: true,
              onTap: _pickDate,
              validator: (value) => value == null || value.isEmpty ? 'Tanggal lahir wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _role,
              decoration: const InputDecoration(
                labelText: 'Role',
                prefixIcon: Icon(Icons.group_outlined),
              ),
              items: const [
                DropdownMenuItem(value: 'Penjual', child: Text('Penjual')),
                DropdownMenuItem(value: 'Pembeli', child: Text('Pembeli')),
              ],
              onChanged: (value) => setState(() => _role = value ?? 'Penjual'),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _isLoading ? null : _register,
              icon: _isLoading
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.person_add_alt),
              label: const Text('Register'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.store});

  final LocalStore store;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String _query = '';

  List<CakeItem> get _filteredCakes {
    final query = _query.toLowerCase();
    if (query.isEmpty) return widget.store.cakes;
    return widget.store.cakes
        .where((cake) =>
            cake.title.toLowerCase().contains(query) ||
            cake.location.toLowerCase().contains(query))
        .toList();
  }

  bool get _isSeller => widget.store.currentUser?.role == 'Penjual';

Future<void> _logout() async {
    // 1. Tampilkan dialog konfirmasi sebelum logout
    final bool? confirm = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Konfirmasi Logout'),
          content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
          actions: [
            // Safe action (Fokus default/warna reguler)
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            // Destructive action (Diberi warna merah sesuai catatan UAT)
            TextButton(
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    // 2. Jika user menekan sembarang tempat atau memilih "Batal", hentikan proses
    if (confirm != true) return;

    // 3. Jika "Logout" ditekan, lanjutkan proses
    await widget.store.logout();
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => LoginPage(store: widget.store)),
    );
  }

  Future<void> _openForm([CakeItem? cake]) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CakeFormPage(store: widget.store, cake: cake),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _openProfile() async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => ProfilePage(store: widget.store)),
    );
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Dhaf's Cakees"),
        actions: [
          IconButton(
            tooltip: 'Profile',
            onPressed: _openProfile,
            icon: const Icon(Icons.account_circle_outlined),
          ),
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: _isSeller
          ? FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Tambah'),
            )
          : null,
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
        children: [
          Text(
            'Halo, ${user?.name ?? 'User'}',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 4),
          Text(
            _isSeller
                ? 'Kelola katalog cake lokal Anda.'
                : 'Temukan cake favorit dari katalog lokal.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 16),
          TextField(
            onChanged: (value) => setState(() => _query = value),
            decoration: const InputDecoration(
              hintText: 'Cari cake atau lokasi',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 16),
          if (_filteredCakes.isEmpty)
            const EmptyState(message: 'Belum ada cake yang cocok.')
          else
            ..._filteredCakes.map(
              (cake) => CakeCard(
                cake: cake,
                isSeller: _isSeller,
                onTap: () => Navigator.of(context)
                    .push(
                      MaterialPageRoute(
                        builder: (_) => DetailPage(
                          store: widget.store,
                          cake: cake,
                          isSeller: _isSeller,
                        ),
                      ),
                    )
                    .then((_) => setState(() {})),
                onEdit: () => _openForm(cake),
                onDelete: () async {
                  // Tampilkan dialog konfirmasi hapus
                  final bool? confirm = await showDialog<bool>(
                    context: context,
                    builder: (BuildContext context) {
                      return AlertDialog(
                        title: const Text('Hapus Cake'),
                        content: Text('Apakah Anda yakin ingin menghapus "${cake.title}"? Tindakan ini tidak dapat dibatalkan.'),
                        actions: [
                          // Safe action
                          TextButton(
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Batal'),
                          ),
                          // Destructive action (Warna merah)
                          TextButton(
                            style: TextButton.styleFrom(foregroundColor: Colors.red),
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Hapus'),
                          ),
                        ],
                      );
                    },
                  );

                  // Jika konfirmasi bernilai true (tombol Hapus ditekan), jalankan penghapusan
                  if (confirm == true) {
                    await widget.store.deleteCake(cake.id);
                    if (mounted) setState(() {});
                  }
                },
              ),
            ),
        ],
      ),
    );
  }
}

class CakeCard extends StatelessWidget {
  const CakeCard({
    super.key,
    required this.cake,
    required this.isSeller,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final CakeItem cake;
  final bool isSeller;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AspectRatio(
              aspectRatio: 16 / 9,
              child: Image.network(
                cake.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFFFE3EA),
                  child: const Icon(Icons.cake_outlined, size: 52),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          cake.title,
                          style:
                              Theme.of(context).textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                        ),
                      ),
                      Text(
                        'Rp ${cake.price}',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    cake.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.location_on_outlined, size: 18),
                      const SizedBox(width: 4),
                      Expanded(child: Text(cake.location)),
                      if (isSeller) ...[
                        IconButton(
                          tooltip: 'Edit',
                          onPressed: onEdit,
                          icon: const Icon(Icons.edit_outlined),
                        ),
                        IconButton(
                          tooltip: 'Hapus',
                          onPressed: onDelete,
                          icon: const Icon(Icons.delete_outline),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetailPage extends StatelessWidget {
  const DetailPage({
    super.key,
    required this.store,
    required this.cake,
    required this.isSeller,
  });

  final LocalStore store;
  final CakeItem cake;
  final bool isSeller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(cake.title)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: AspectRatio(
              aspectRatio: 16 / 10,
              child: Image.network(
                cake.imageUrl,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFFFE3EA),
                  child: const Icon(Icons.cake_outlined, size: 64),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            cake.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Rp ${cake.price}',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.w800,
                ),
          ),
          const SizedBox(height: 16),
          InfoTile(icon: Icons.notes_outlined, text: cake.description),
          InfoTile(icon: Icons.info_outline, text: cake.note),
          InfoTile(icon: Icons.location_on_outlined, text: cake.location),
          if (isSeller) ...[
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => CakeFormPage(store: store, cake: cake),
                  ),
                );
              },
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Edit Cake'),
            ),
          ],
        ],
      ),
    );
  }
}

class CakeFormPage extends StatefulWidget {
  const CakeFormPage({super.key, required this.store, this.cake});

  final LocalStore store;
  final CakeItem? cake;

  @override
  State<CakeFormPage> createState() => _CakeFormPageState();
}

class _CakeFormPageState extends State<CakeFormPage> {
  // 1. Tambahkan GlobalKey untuk Form State
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _price;
  late final TextEditingController _description;
  late final TextEditingController _note;
  late final TextEditingController _imageUrl;
  late final TextEditingController _location;

  @override
  void initState() {
    super.initState();
    final cake = widget.cake;
    _title = TextEditingController(text: cake?.title ?? '');
    _price = TextEditingController(text: cake?.price ?? '');
    _description = TextEditingController(text: cake?.description ?? '');
    _note = TextEditingController(text: cake?.note ?? '');
    _imageUrl = TextEditingController(text: cake?.imageUrl ?? '');
    _location = TextEditingController(text: cake?.location ?? '');
  }

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _description.dispose();
    _note.dispose();
    _imageUrl.dispose();
    _location.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    // 2. Jalankan validasi Form
    if (!_formKey.currentState!.validate()) {
      return; // Berhenti jika ada field yang tidak valid (merah)
    }

    // Mengambil nilai teks yang sudah bersih dari spasi berlebih
    final titleText = _title.text.trim();
    final priceText = _price.text.trim();

    // Menentukan lokasi default jika input dikosongkan
    const String defaultLocation = 'Gresik, Jawa Timur, Indonesia';
    final String finalLocation = _location.text.trim().isEmpty
        ? defaultLocation
        : _location.text.trim();

    // Mempersiapkan data untuk disimpan
    final cake = CakeItem(
      id: widget.cake?.id ?? createId(),
      title: titleText,
      price: priceText, 
      description: _description.text.trim(),
      note: _note.text.trim(),
      imageUrl: _imageUrl.text.trim().isEmpty
          ? 'https://images.unsplash.com/photo-1578985545062-69928b1d9587?w=900'
          : _imageUrl.text.trim(),
      location: finalLocation,
    );

    // Simpan ke database / state management
    if (widget.cake == null) {
      await widget.store.addCake(cake);
    } else {
      await widget.store.updateCake(cake);
    }

    if (!mounted) return;
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.cake == null ? 'Tambah Cake' : 'Edit Cake'),
      ),
      // 3. Bungkus ListView dengan widget Form
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            AppTextField(
              controller: _title,
              label: 'Nama cake',
              icon: Icons.cake_outlined,
              textInputAction: TextInputAction.next,
              // Validator untuk memastikan nama tidak kosong
              validator: (value) => 
                  value == null || value.trim().isEmpty ? 'Nama cake wajib diisi' : null,
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _price,
              label: 'Harga',
              icon: Icons.payments_outlined,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              // Validator untuk harga (tidak boleh kosong & wajib angka)
              validator: (value) {
                if (value == null || value.trim().isEmpty) return 'Harga wajib diisi';
                final numericPattern = RegExp(r'^[0-9]+$');
                if (!numericPattern.hasMatch(value.trim())) {
                  return 'Hanya boleh memasukkan angka';
                }
                return null;
              },
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _description,
              label: 'Deskripsi',
              icon: Icons.description_outlined,
              maxLines: 3,
              textInputAction: TextInputAction.newline, // Karena multiline, gunakan newline
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _note,
              label: 'Keterangan',
              icon: Icons.info_outline,
              maxLines: 2,
              textInputAction: TextInputAction.newline, // Karena multiline, gunakan newline
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _imageUrl,
              // Menambahkan keterangan pada label
              label: 'URL gambar (Kosongkan untuk default)',
              icon: Icons.image_outlined,
              keyboardType: TextInputType.url,
              textInputAction: TextInputAction.next,
              // Tambahkan validasi di sini
              validator: (value) {
                // Jika kosong, kembalikan null (valid) karena akan diisi default saat disave
                if (value == null || value.trim().isEmpty) {
                  return null; 
                }
                
                // Jika diisi, pastikan formatnya diawali dengan http atau https
                final urlPattern = RegExp(r'^https?:\/\/');
                if (!urlPattern.hasMatch(value.trim())) {
                  return 'Format URL tidak valid (harus diawali http/https)';
                }
                
                return null;
              },
            ),
            const SizedBox(height: 12),
            AppTextField(
              controller: _location,
              label: 'Lokasi (Kosongkan untuk default)',
              icon: Icons.location_on_outlined,
              textInputAction: TextInputAction.done, // Field terakhir
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.save_outlined),
              label: const Text('Simpan'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(50),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key, required this.store});

  final LocalStore store;

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  late final TextEditingController _name;
  late final TextEditingController _phone;
  late String _role;

  @override
  void initState() {
    super.initState();
    final user = widget.store.currentUser!;
    _name = TextEditingController(text: user.name);
    _phone = TextEditingController(text: user.phone);
    _role = user.role;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final user = widget.store.currentUser!;
    await widget.store.updateCurrentUser(
      user.copyWith(
          name: _name.text.trim(), phone: _phone.text.trim(), role: _role),
    );
    if (!mounted) return;
    showSnack(context, 'Profile disimpan.');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser!;
    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          CircleAvatar(
            radius: 44,
            child: Text(
              user.name.isEmpty ? '?' : user.name[0].toUpperCase(),
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            user.email,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 20),
          AppTextField(
            controller: _name,
            label: 'Nama',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 12),
          AppTextField(
            controller: _phone,
            label: 'Nomor HP',
            icon: Icons.phone_outlined,
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<String>(
            value: _role,
            decoration: const InputDecoration(
              labelText: 'Role',
              prefixIcon: Icon(Icons.group_outlined),
            ),
            items: const [
              DropdownMenuItem(value: 'Penjual', child: Text('Penjual')),
              DropdownMenuItem(value: 'Pembeli', child: Text('Pembeli')),
            ],
            onChanged: (value) => setState(() => _role = value ?? 'Pembeli'),
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _save,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Simpan Profile'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(50),
            ),
          ),
        ],
      ),
    );
  }
}

class AuthShell extends StatelessWidget {
  const AuthShell({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: ListView(
              padding: const EdgeInsets.all(20),
              shrinkWrap: true,
              children: [
                Container(
                  height: 112,
                  width: 112,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFE3EA),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: const Icon(Icons.cake, size: 58),
                ),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 20),
                child,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.icon,
    this.obscureText = false,
    this.readOnly = false,
    this.onTap,
    this.keyboardType,
    this.maxLines = 1,
    this.validator, // Tambahan untuk UAT-F04
    this.textInputAction, // Tambahan untuk UAT-F03
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final bool obscureText;
  final bool readOnly;
  final VoidCallback? onTap;
  final TextInputType? keyboardType;
  final int maxLines;
  final String? Function(String?)? validator;
  final TextInputAction? textInputAction;

  @override
  Widget build(BuildContext context) {
    // Ubah dari TextField menjadi TextFormField
    return TextFormField(
      controller: controller,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      keyboardType: keyboardType,
      textInputAction: textInputAction, // Mengatur navigasi keyboard (Next/Done)
      maxLines: obscureText ? 1 : maxLines,
      validator: validator, // Menerima pesan error validasi
      autovalidateMode: AutovalidateMode.onUserInteraction, // Live validation (error merah muncul saat mengetik)
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
      ),
    );
  }
}

class InfoTile extends StatelessWidget {
  const InfoTile({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 22),
          const SizedBox(width: 10),
          Expanded(child: Text(text.isEmpty ? '-' : text)),
        ],
      ),
    );
  }
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        children: [
          const Icon(Icons.search_off, size: 52),
          const SizedBox(height: 12),
          Text(message),
        ],
      ),
    );
  }
}

String createId() {
  return '${DateTime.now().millisecondsSinceEpoch}${Random().nextInt(9999)}';
}

void showSnack(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text(message)),
  );
}
