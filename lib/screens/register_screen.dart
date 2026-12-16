import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/user_model.dart';

class HalamanRegister extends StatefulWidget {
  const HalamanRegister({super.key});

  @override
  State<HalamanRegister> createState() => _HalamanRegisterState();
}

class _HalamanRegisterState extends State<HalamanRegister>
    with SingleTickerProviderStateMixin {
  static const Color _hijau = Color(0xFF064E3B);
  static const Color _emas = Color(0xFFD4AF37);

  final TextEditingController _namaController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  String _roleTerpilih = 'pelanggan';
  bool _memuat = false;

  // Getaran kartu saat ada input yang salah
  late final AnimationController _getar = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 450),
  );

  @override
  void dispose() {
    _namaController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    _getar.dispose();
    super.dispose();
  }

  void _tampilkanError(String pesan) {
    _getar.forward(from: 0);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(pesan), backgroundColor: Colors.red.shade700),
    );
  }

  Future<void> _prosesDaftar() async {
    if (_memuat) return;

    final nama = _namaController.text.trim();
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    if (nama.isEmpty || username.isEmpty || password.isEmpty) {
      _tampilkanError('Semua kolom wajib diisi!');
      return;
    }

    final sudahAda = daftarUser.any(
      (u) => u.username.toLowerCase() == username.toLowerCase(),
    );

    if (sudahAda) {
      _tampilkanError('Username sudah digunakan, pilih yang lain.');
      return;
    }

    // Tampilkan indikator loading sebentar agar terasa responsif
    setState(() => _memuat = true);
    await Future.delayed(const Duration(milliseconds: 900));
    if (!mounted) return;

    daftarUser.add(
      UserModel(
        nama: nama,
        username: username,
        password: password,
        role: _roleTerpilih,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pendaftaran berhasil! Silakan login.'),
        backgroundColor: Color(0xFF064E3B),
      ),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _hijau,
      body: Stack(
        children: [
          const Positioned.fill(child: _LatarLayarPenuh()),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 72, 24, 32),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 440),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // ===== Logo + nama toko =====
                      _MasukBertahap(
                        scaleAwal: 0.6,
                        durasi: const Duration(milliseconds: 800),
                        child: _Melayang(
                          child: Container(
                            width: 84,
                            height: 84,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.97),
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: _emas.withValues(alpha: 0.85),
                                width: 1.4,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.25),
                                  blurRadius: 24,
                                  offset: const Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Image.asset(
                              'assets/images/logo_kriya_borneo.png',
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.eco,
                                color: _hijau,
                                size: 44,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const _MasukBertahap(
                        delay: Duration(milliseconds: 200),
                        child: Text(
                          'Kriya Borneo',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      const _MasukBertahap(
                        delay: Duration(milliseconds: 300),
                        child: Text(
                          'WARISAN • KREATIVITAS • BORNEO',
                          style: TextStyle(
                            color: Color(0xFFE8D49A),
                            fontSize: 10,
                            letterSpacing: 1.8,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(height: 26),

                      // ===== Kartu form =====
                      _MasukBertahap(
                        delay: const Duration(milliseconds: 350),
                        offsetY: 0.12,
                        durasi: const Duration(milliseconds: 750),
                        child: AnimatedBuilder(
                          animation: _getar,
                          builder: (context, child) {
                            final v = _getar.value;
                            final dx = math.sin(v * math.pi * 6) * 8 * (1 - v);
                            return Transform.translate(
                              offset: Offset(dx, 0),
                              child: child,
                            );
                          },
                          child: Container(
                            padding: const EdgeInsets.all(24),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.97),
                              borderRadius: BorderRadius.circular(26),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.28),
                                  blurRadius: 40,
                                  offset: const Offset(0, 18),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const _MasukBertahap(
                                  delay: Duration(milliseconds: 550),
                                  child: Text(
                                    'Buat Akun Baru',
                                    style: TextStyle(
                                      fontSize: 22,
                                      fontWeight: FontWeight.w800,
                                      color: _hijau,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                const _MasukBertahap(
                                  delay: Duration(milliseconds: 620),
                                  child: Text(
                                    'Pilih peran akun sesuai kebutuhan akses Anda',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                _MasukBertahap(
                                  delay: const Duration(milliseconds: 700),
                                  child: _FieldKriya(
                                    controller: _namaController,
                                    label: 'Nama Lengkap',
                                    ikon: Icons.badge_outlined,
                                    aksi: TextInputAction.next,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _MasukBertahap(
                                  delay: const Duration(milliseconds: 790),
                                  child: _FieldKriya(
                                    controller: _usernameController,
                                    label: 'Username',
                                    ikon: Icons.person_outline,
                                    aksi: TextInputAction.next,
                                  ),
                                ),
                                const SizedBox(height: 14),
                                _MasukBertahap(
                                  delay: const Duration(milliseconds: 880),
                                  child: _FieldKriya(
                                    controller: _passwordController,
                                    label: 'Password',
                                    ikon: Icons.lock_outline,
                                    password: true,
                                    aksi: TextInputAction.done,
                                    onSubmitted: (_) => _prosesDaftar(),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                const _MasukBertahap(
                                  delay: Duration(milliseconds: 960),
                                  child: Text(
                                    'Daftar Sebagai:',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _MasukBertahap(
                                  delay: const Duration(milliseconds: 1020),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: _KartuRole(
                                          judul: 'Pelanggan',
                                          sub: 'Belanja & pesan produk',
                                          ikon: Icons.shopping_bag_outlined,
                                          aktif: _roleTerpilih == 'pelanggan',
                                          onTap: () => setState(
                                            () => _roleTerpilih = 'pelanggan',
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: _KartuRole(
                                          judul: 'Admin',
                                          sub: 'Kelola toko & pesanan',
                                          ikon: Icons
                                              .admin_panel_settings_outlined,
                                          aktif: _roleTerpilih == 'admin',
                                          onTap: () => setState(
                                            () => _roleTerpilih = 'admin',
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                _MasukBertahap(
                                  delay: const Duration(milliseconds: 1100),
                                  child: _TombolDaftar(
                                    memuat: _memuat,
                                    onTap: _prosesDaftar,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                _MasukBertahap(
                                  delay: const Duration(milliseconds: 1180),
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Sudah punya akun?',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey.shade600,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: _memuat
                                            ? null
                                            : () => Navigator.pop(context),
                                        style: TextButton.styleFrom(
                                          foregroundColor: _hijau,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 6,
                                          ),
                                          minimumSize: const Size(0, 32),
                                        ),
                                        child: const Text(
                                          'Masuk',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          // ===== Tombol kembali melayang =====
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: _MasukBertahap(
                delay: const Duration(milliseconds: 150),
                child: _TombolKembali(onTap: () => Navigator.maybePop(context)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================
// ====================  KOMPONEN FORM  =======================
// ============================================================

/// Kolom input: border emas + bayangan saat fokus, ikon berubah warna,
/// dan tombol lihat/sembunyikan untuk password.
class _FieldKriya extends StatefulWidget {
  const _FieldKriya({
    required this.controller,
    required this.label,
    required this.ikon,
    this.password = false,
    this.aksi = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String label;
  final IconData ikon;
  final bool password;
  final TextInputAction aksi;
  final ValueChanged<String>? onSubmitted;

  @override
  State<_FieldKriya> createState() => _FieldKriyaState();
}

class _FieldKriyaState extends State<_FieldKriya> {
  final FocusNode _fokus = FocusNode();
  bool _lihat = false;

  @override
  void initState() {
    super.initState();
    _fokus.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _fokus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final f = _fokus.hasFocus;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        boxShadow: f
            ? [
                BoxShadow(
                  color: const Color(0xFFD4AF37).withValues(alpha: 0.35),
                  blurRadius: 16,
                  offset: const Offset(0, 5),
                ),
              ]
            : const [],
      ),
      child: TextField(
        controller: widget.controller,
        focusNode: _fokus,
        obscureText: widget.password && !_lihat,
        textInputAction: widget.aksi,
        onSubmitted: widget.onSubmitted,
        decoration: InputDecoration(
          labelText: widget.label,
          floatingLabelStyle: const TextStyle(
            color: Color(0xFF064E3B),
            fontWeight: FontWeight.w600,
          ),
          filled: true,
          fillColor: f ? const Color(0xFFFFFDF5) : const Color(0xFFF8FAFC),
          prefixIcon: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Icon(
              widget.ikon,
              key: ValueKey(f),
              color: f ? const Color(0xFF064E3B) : Colors.grey.shade600,
            ),
          ),
          suffixIcon: widget.password
              ? IconButton(
                  tooltip: _lihat ? 'Sembunyikan' : 'Lihat password',
                  icon: Icon(
                    _lihat
                        ? Icons.visibility_off_outlined
                        : Icons.visibility_outlined,
                    color: Colors.grey.shade600,
                  ),
                  onPressed: () => setState(() => _lihat = !_lihat),
                )
              : null,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide(color: Colors.grey.shade300),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFD4AF37), width: 2),
          ),
        ),
      ),
    );
  }
}

/// Kartu pilihan peran (Pelanggan / Admin) dengan transisi halus.
class _KartuRole extends StatelessWidget {
  const _KartuRole({
    required this.judul,
    required this.sub,
    required this.ikon,
    required this.aktif,
    required this.onTap,
  });

  final String judul;
  final String sub;
  final IconData ikon;
  final bool aktif;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 280),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: aktif ? const Color(0xFFFFF7DB) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: aktif ? const Color(0xFFD4AF37) : Colors.grey.shade300,
              width: aktif ? 2 : 1,
            ),
            boxShadow: aktif
                ? [
                    BoxShadow(
                      color: const Color(0xFFD4AF37).withValues(alpha: 0.3),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    ),
                  ]
                : const [],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 280),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: aktif
                          ? const Color(0xFFD4AF37)
                          : Colors.grey.shade200,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      ikon,
                      size: 20,
                      color: aktif ? Colors.black87 : Colors.grey.shade700,
                    ),
                  ),
                  const Spacer(),
                  AnimatedScale(
                    scale: aktif ? 1 : 0,
                    duration: const Duration(milliseconds: 260),
                    curve: Curves.easeOutBack,
                    child: const Icon(
                      Icons.check_circle,
                      size: 20,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                judul,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                  color: aktif ? const Color(0xFF064E3B) : Colors.black87,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                sub,
                style: TextStyle(fontSize: 11, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tombol utama: menekan sedikit saat diklik + indikator loading.
class _TombolDaftar extends StatefulWidget {
  const _TombolDaftar({required this.memuat, required this.onTap});

  final bool memuat;
  final VoidCallback onTap;

  @override
  State<_TombolDaftar> createState() => _TombolDaftarState();
}

class _TombolDaftarState extends State<_TombolDaftar> {
  bool _tekan = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: AnimatedScale(
        scale: _tekan ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: GestureDetector(
          onTapDown: (_) => setState(() => _tekan = true),
          onTapUp: (_) => setState(() => _tekan = false),
          onTapCancel: () => setState(() => _tekan = false),
          onTap: widget.memuat ? null : widget.onTap,
          child: Container(
            height: 52,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF064E3B), Color(0xFF0B6B52)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF064E3B).withValues(alpha: 0.4),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            alignment: Alignment.center,
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 250),
              child: widget.memuat
                  ? const SizedBox(
                      key: ValueKey('loading'),
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.6,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Daftar Sekarang',
                      key: ValueKey('teks'),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Tombol kembali bulat semi-transparan di atas latar.
class _TombolKembali extends StatefulWidget {
  const _TombolKembali({required this.onTap});
  final VoidCallback onTap;

  @override
  State<_TombolKembali> createState() => _TombolKembaliState();
}

class _TombolKembaliState extends State<_TombolKembali> {
  bool _hover = false;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topLeft,
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        onEnter: (_) => setState(() => _hover = true),
        onExit: (_) => setState(() => _hover = false),
        child: GestureDetector(
          onTap: widget.onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: _hover ? 0.28 : 0.16),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
            ),
            child: AnimatedSlide(
              duration: const Duration(milliseconds: 200),
              offset: Offset(_hover ? -0.08 : 0, 0),
              child: const Icon(Icons.arrow_back, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ====================  KODE ANIMASI  ========================
// ============================================================

/// Masuk bertahap: fade + geser naik (+ membesar jika scaleAwal < 1).
class _MasukBertahap extends StatefulWidget {
  const _MasukBertahap({
    required this.child,
    this.delay = Duration.zero,
    this.durasi = const Duration(milliseconds: 600),
    this.offsetY = 0.15,
    this.scaleAwal = 1,
  });

  final Widget child;
  final Duration delay;
  final Duration durasi;
  final double offsetY;
  final double scaleAwal;

  @override
  State<_MasukBertahap> createState() => _MasukBertahapState();
}

class _MasukBertahapState extends State<_MasukBertahap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.durasi,
  );
  late final Animation<double> _fade = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOut,
  );
  late final Animation<Offset> _slide = Tween<Offset>(
    begin: Offset(0, widget.offsetY),
    end: Offset.zero,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutCubic));
  late final Animation<double> _scale = Tween<double>(
    begin: widget.scaleAwal,
    end: 1,
  ).animate(CurvedAnimation(parent: _c, curve: Curves.easeOutBack));

  @override
  void initState() {
    super.initState();
    Future.delayed(widget.delay, () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: ScaleTransition(scale: _scale, child: widget.child),
      ),
    );
  }
}

/// Melayang naik-turun pelan (untuk logo).
class _Melayang extends StatefulWidget {
  const _Melayang({required this.child});
  final Widget child;

  @override
  State<_Melayang> createState() => _MelayangState();
}

class _MelayangState extends State<_Melayang>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2800),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final curve = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: curve,
      child: widget.child,
      builder: (_, child) =>
          Transform.translate(offset: Offset(0, -6 * curve.value), child: child),
    );
  }
}

// ---------- Latar layar penuh ----------
class _Partikel {
  final double x, r, phase, alpha;
  final int k; // kelipatan bulat supaya animasi loop mulus
  final bool emas;
  _Partikel(this.x, this.r, this.phase, this.alpha, this.k, this.emas);
}

final List<_Partikel> _partikel = () {
  final rnd = math.Random(11);
  return List.generate(
    44,
    (_) => _Partikel(
      rnd.nextDouble(),
      1.2 + rnd.nextDouble() * 2.8,
      rnd.nextDouble(),
      0.25 + rnd.nextDouble() * 0.5,
      1 + rnd.nextInt(3),
      rnd.nextDouble() < 0.4,
    ),
  );
}();

class _LatarLayarPenuh extends StatefulWidget {
  const _LatarLayarPenuh();

  @override
  State<_LatarLayarPenuh> createState() => _LatarLayarPenuhState();
}

class _LatarLayarPenuhState extends State<_LatarLayarPenuh>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 20),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: _LatarPainter(_c),
        child: const SizedBox.expand(),
      ),
    );
  }
}

class _LatarPainter extends CustomPainter {
  final Animation<double> anim;
  _LatarPainter(this.anim) : super(repaint: anim);

  void _glow(Canvas c, Offset o, double r, Color col, double al) {
    c.drawCircle(
      o,
      r,
      Paint()
        ..shader = RadialGradient(
          colors: [col.withValues(alpha: al), col.withValues(alpha: 0)],
        ).createShader(Rect.fromCircle(center: o, radius: r)),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final a = t * 2 * math.pi;
    final w = size.width, h = size.height;
    final rect = Offset.zero & size;

    // Gradasi dasar yang bergeser pelan
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment(-1, -1 + 0.4 * math.sin(a)),
          end: Alignment(1, 1 - 0.4 * math.cos(a)),
          colors: const [
            Color(0xFF042F24),
            Color(0xFF0B6B52),
            Color(0xFF064E3B),
          ],
          stops: const [0, 0.55, 1],
        ).createShader(rect),
    );

    // Pendar emas & hijau muda
    _glow(
      canvas,
      Offset(w * (0.18 + 0.1 * math.sin(a)), h * (0.22 + 0.1 * math.cos(a))),
      math.max(w, h) * 0.38,
      const Color(0xFFD4AF37),
      0.20,
    );
    _glow(
      canvas,
      Offset(w * (0.85 + 0.07 * math.cos(a)), h * (0.7 + 0.12 * math.sin(a))),
      math.max(w, h) * 0.45,
      const Color(0xFF34D399),
      0.18,
    );
    _glow(
      canvas,
      Offset(w * (0.5 + 0.12 * math.sin(a + 2)), h * 1.02),
      math.max(w, h) * 0.35,
      const Color(0xFFD4AF37),
      0.12,
    );

    // Pola belah ketupat tipis (terinspirasi anyaman)
    final motif = Paint()
      ..color = Colors.white.withValues(alpha: 0.045)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 46.0;
    for (double y = 20; y < h + step; y += step) {
      for (double x = 20; x < w + step; x += step) {
        final p = Path()
          ..moveTo(x, y - 8)
          ..lineTo(x + 8, y)
          ..lineTo(x, y + 8)
          ..lineTo(x - 8, y)
          ..close();
        canvas.drawPath(p, motif);
      }
    }

    // Garis lengkung emas yang bergoyang pelan
    final garis = Paint()
      ..color = const Color(0xFFD9BC70).withValues(alpha: 0.12)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    for (var i = 0; i < 6; i++) {
      final x = w * (0.05 + i * 0.075) + math.sin(a + i) * 10;
      final path = Path()
        ..moveTo(x, 0)
        ..quadraticBezierTo(x - 40, h * 0.5, x + 10, h);
      canvas.drawPath(path, garis);
    }

    // Partikel melayang naik
    for (final p in _partikel) {
      final prog = (t * p.k + p.phase) % 1.0;
      final y = h * (1.05 - 1.1 * prog);
      final x = p.x * w + math.sin((t * p.k + p.phase) * 2 * math.pi) * 14;
      final al = (math.sin(prog * math.pi) * p.alpha).clamp(0.0, 1.0);
      canvas.drawCircle(
        Offset(x, y),
        p.r,
        Paint()
          ..color = (p.emas ? const Color(0xFFD4AF37) : Colors.white)
              .withValues(alpha: al),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LatarPainter old) => false;
}
