class UserModel {
  final String nama;
  final String username;
  final String password;
  final String role; // 'admin' atau 'pelanggan'

  // ID produk yang difavoritkan pengguna ini.
  // Tetap tersimpan selama aplikasi berjalan (tidak hilang saat logout).
  final Set<String> favorit = {};

  UserModel({
    required this.nama,
    required this.username,
    required this.password,
    required this.role,
  });
}

// Menyimpan akun terdaftar selama aplikasi berjalan + 2 akun default
final List<UserModel> daftarUser = [
  UserModel(
    nama: 'Admin Kriya Borneo',
    username: 'admin',
    password: 'admin123',
    role: 'admin',
  ),
  UserModel(
    nama: 'Siti Aminah',
    username: 'pelanggan',
    password: '123456',
    role: 'pelanggan',
  ),
];

// Menyimpan data pengguna yang sedang login
UserModel? currentUser;