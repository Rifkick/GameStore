// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// ==========================================================
// 1. INITIALIZATION & SHORTCUT VIA GLOBAL VARIABLE
// ==========================================================
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // TODO: Ganti dengan URL dan Anon Key dari Dashboard Supabase-mu (Settings > API)
  await Supabase.initialize(
    url: 'https://bfrxdzxqqztyvorjyvgp.supabase.co',
    anonKey: 'sb_publishable_7PcT_MKRwwY5lqRIKHVH1g_uot3xFHY',
  );

  runApp(const GameUnduhApp());
}

// Shortcut agar panggil client Supabase lebih ringkas
final supabase = Supabase.instance.client;

// ==========================================================
// 2. GAME MODEL - Terintegrasi dengan format JSON Supabase
// ==========================================================
class Game {
  final String id; // Berubah dari string biasa menjadi UUID dari DB
  final String title;
  final String iconUrl; // Menggunakan URL gambar dari internet/storage bucket
  final String genre;
  final int ageRating;
  final String shortDesc;
  final String longDesc;
  final String developer;
  final String releaseYear;
  final double rating;
  final int reviews;
  final bool isFree;
  final List<String> features;
  final List<String> tags;
  final List<String> screenshots;
  final String downloadLink;

  Game({
    required this.isFree,
    required this.id,
    required this.title,
    required this.iconUrl,
    required this.genre,
    required this.ageRating,
    required this.shortDesc,
    required this.longDesc,
    required this.developer,
    required this.releaseYear,
    required this.rating,
    required this.reviews,
    required this.features,
    required this.tags,
    required this.screenshots,
    required this.downloadLink,
  });

  // Factory untuk convert data dari baris tabel Supabase menjadi Object Dart
  factory Game.fromJson(Map<String, dynamic> json) {
    return Game(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      iconUrl: json['icon_url'] ?? '',
      genre: json['genre'] ?? 'Unknown',
      ageRating: json['age_rating'] ?? 0,
      shortDesc: json['short_desc'] ?? '',
      longDesc: json['long_desc'] ?? '',
      // Jika profile developer direlasikan, ambil nama usernamenya, jika tidak tampilkan default
      developer: json['profiles'] != null ? json['profiles']['username'] : 'External Dev',
      releaseYear: json['release_year'] ?? '',
      rating: (json['rating'] ?? 0.0).toDouble(),
      reviews: json['reviews_count'] ?? 0,
      features: List<String>.from(json['features'] ?? []),
      tags: List<String>.from(json['tags'] ?? []),
      screenshots: List<String>.from(json['screenshots'] ?? []),
      isFree: json['is_free'] ?? true,
      downloadLink: json['download_link'] ?? '',
    );
  }
}

// ==========================================================
// 3. ROOT APP
// ==========================================================
class GameUnduhApp extends StatelessWidget {
  const GameUnduhApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'GAME STORE GRATIS',
      theme: ThemeData(
        brightness: Brightness.dark,
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        colorScheme: const ColorScheme.dark(
          primary: Colors.deepPurpleAccent,
          secondary: Colors.greenAccent,
        ),
      ),
      home: const AuthApp(),
    );
  }
}

// ==========================================================
// 4. AUTH APP - Memantau Session Login secara Real-Time
// ==========================================================
class AuthApp extends StatelessWidget {
  const AuthApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Memantau status login user menggunakan StreamBuilder bawaan Supabase Auth
    return StreamBuilder<AuthState>(
      stream: supabase.auth.onAuthStateChange,
      builder: (context, snapshot) {
        final session = snapshot.data?.session;
        
        // Jika user sudah login (session tidak null), langsung bawa ke GameListScreen
        if (session != null) {
          return GameListScreen(userEmail: session.user.email ?? 'No Email');
        }
        
        // Jika belum login atau logout, arahkan ke LoginPage
        return const LoginPage();
      },
    );
  }
}

// ==========================================================
// 5. LOGIN PAGE
// ==========================================================
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  Future<void> _handleLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Semua field harus diisi!')),
      );
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Eksekusi login ke Supabase Auth
      await supabase.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Berhasil Login!')),
        );
      }
    } on AuthException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message), backgroundColor: Colors.red),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Terjadi kesalahan jaringan'), backgroundColor: Colors.red),
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Colors.deepPurpleAccent.withOpacity(0.3),
                  Colors.deepPurpleAccent.withOpacity(0.1),
                ],
              ),
            ),
          ),
          SingleChildScrollView(
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.games_outlined, size: 80, color: Colors.deepPurpleAccent),
                  const SizedBox(height: 20),
                  const Text(
                    'GAME STORE GRATIS',
                    style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                  const SizedBox(height: 10),
                  const Text('Unduh Game Premium Gratis!', style: TextStyle(color: Colors.white70, fontSize: 14)),
                  const SizedBox(height: 50),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 30),
                    child: Column(
                      children: [
                        TextField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: InputDecoration(
                            hintText: 'Email Address',
                            prefixIcon: const Icon(Icons.email, color: Colors.deepPurpleAccent),
                            filled: true,
                            fillColor: Colors.white10,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _passwordController,
                          obscureText: _obscurePassword,
                          decoration: InputDecoration(
                            hintText: 'Password',
                            prefixIcon: const Icon(Icons.lock, color: Colors.deepPurpleAccent),
                            suffixIcon: IconButton(
                              icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.deepPurpleAccent),
                              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                            ),
                            filled: true,
                            fillColor: Colors.white10,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                          ),
                        ),
                        const SizedBox(height: 30),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.deepPurpleAccent,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                            ),
                            onPressed: _isLoading ? null : _handleLogin,
                            child: _isLoading
                                ? const CircularProgressIndicator(color: Colors.white)
                                : const Text('LOGIN', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white)),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text('Belum punya akun? ', style: TextStyle(color: Colors.white70)),
                            GestureDetector(
                              onTap: () {
                                Navigator.push(context, MaterialPageRoute(builder: (context) => const RegisterPage()));
                              },
                              child: const Text('Daftar Sekarang', style: TextStyle(color: Colors.greenAccent, fontWeight: FontWeight.bold)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// 6. REGISTER PAGE
// ==========================================================
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _isLoading = false;

  Future<void> _handleRegister() async {
    if (_usernameController.text.isEmpty ||
        _emailController.text.isEmpty ||
        _passwordController.text.isEmpty ||
        _confirmPasswordController.text.isEmpty) {
      _showSnackbar('Semua field harus diisi!');
      return;
    }
    if (_passwordController.text != _confirmPasswordController.text) {
      _showSnackbar('Password tidak cocok!');
      return;
    }
    if (_passwordController.text.length < 6) {
      _showSnackbar('Password minimal 6 karakter!');
      return;
    }

    setState(() => _isLoading = true);
    try {
      // Registrasi akun ke Supabase Auth dengan menyisipkan metadata username
      await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
        data: {
          'username': _usernameController.text.trim(),
          'role': 'player' // Set default role user baru sebagai player
        },
      );
      
      if (mounted) {
        _showSnackbar('Registrasi Berhasil! Silakan cek email / langsung login.');
        Navigator.pop(context);
      }
    } on AuthException catch (error) {
      _showSnackbar(error.message, isError: true);
    } catch (_) {
      _showSnackbar('Terjadi kesalahan tidak terduga', isError: true);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnackbar(String message, {bool isError = false}) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), backgroundColor: isError ? Colors.red : null),
    );
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrasi Akun'), centerTitle: true, backgroundColor: const Color(0xFF0F0F0F), elevation: 0),
      body: Stack(
        children: [
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Colors.deepPurpleAccent.withOpacity(0.3), Colors.deepPurpleAccent.withOpacity(0.1)],
              ),
            ),
          ),
          SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  const Icon(Icons.app_registration_outlined, size: 60, color: Colors.deepPurpleAccent),
                  const SizedBox(height: 20),
                  const Text('Buat Akun Baru', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white)),
                  const SizedBox(height: 30),
                  TextField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      hintText: 'Username',
                      prefixIcon: const Icon(Icons.person, color: Colors.deepPurpleAccent),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      hintText: 'Email',
                      prefixIcon: const Icon(Icons.email, color: Colors.deepPurpleAccent),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      hintText: 'Password',
                      prefixIcon: const Icon(Icons.lock, color: Colors.deepPurpleAccent),
                      suffixIcon: IconButton(
                        icon: Icon(_obscurePassword ? Icons.visibility_off : Icons.visibility, color: Colors.deepPurpleAccent),
                        onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      ),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _confirmPasswordController,
                    obscureText: _obscureConfirm,
                    decoration: InputDecoration(
                      hintText: 'Konfirmasi Password',
                      prefixIcon: const Icon(Icons.lock, color: Colors.deepPurpleAccent),
                      suffixIcon: IconButton(
                        icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: Colors.deepPurpleAccent),
                        onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                      ),
                      filled: true,
                      fillColor: Colors.white10,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 30),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.greenAccent,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                      ),
                      onPressed: _isLoading ? null : _handleRegister,
                      child: _isLoading
                          ? const CircularProgressIndicator(color: Colors.black)
                          : const Text('DAFTAR', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black87)),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ==========================================================
// 7. GAME LIST SCREEN - Mengambil Data & Favorit Real-Time
// ==========================================================
class GameListScreen extends StatefulWidget {
  final String userEmail;

  const GameListScreen({super.key, required this.userEmail});

  @override
  State<GameListScreen> createState() => _GameListScreenState();
}

class _GameListScreenState extends State<GameListScreen> {
  String _selectedCategory = 'All';
  String _searchQuery = '';
  String _sortOption = 'Recommended';
  int _currentIndex = 0;

  // Menyimpan ID Game yang difavoritkan oleh user aktif
  final Set<String> _favoriteGameIds = {};
  List<Game> _allGames = [];
  bool _isGamesLoading = true;

  final List<String> _categories = ['All', 'Action', 'RPG', 'Adventure', 'FPS', 'Horror', 'Battle Royale'];
  final List<String> _sortOptions = ['Recommended', 'Rating', 'Terbaru'];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  // Mengambil katalog game dan daftar favorit user dari Supabase secara paralel
  Future<void> _loadData() async {
    setState(() => _isGamesLoading = true);
    await Future.wait([
      _fetchGamesFromSupabase(),
      _fetchFavoritesFromSupabase(),
    ]);
    if (mounted) setState(() => _isGamesLoading = false);
  }

  // Query mengambil seluruh data game dengan join data profile developernya
  Future<void> _fetchGamesFromSupabase() async {
    try {
      final data = await supabase
          .from('games')
          .select('*, profiles(username)')
          .order('title', ascending: true);
      
      _allGames = (data as List).map((json) => Game.fromJson(json)).toList();
    } catch (e) {
      debugPrint("Gagal memuat katalog game: $e");
    }
  }

  // Query mengambil daftar ID game favorit milik user saat ini
  Future<void> _fetchFavoritesFromSupabase() async {
    try {
      final userId = supabase.auth.currentUser?.id;
      if (userId == null) return;

      final data = await supabase
          .from('favorites')
          .select('game_id')
          .eq('user_id', userId);

      _favoriteGameIds.clear();
      for (var row in (data as List)) {
        _favoriteGameIds.add(row['game_id'].toString());
      }
    } catch (e) {
      debugPrint("Gagal memuat list favorit: $e");
    }
  }

  // Menambah atau menghapus favorit langsung tersinkron ke tabel database
  Future<void> _toggleFavorite(Game game) async {
    final userId = supabase.auth.currentUser?.id;
    if (userId == null) return;

    final isCurrentlyFav = _favoriteGameIds.contains(game.id);

    // Optimistic UI Update (Biarkan UI berubah dulu tanpa nunggu response server biar terasa responsif)
    setState(() {
      if (isCurrentlyFav) {
        _favoriteGameIds.remove(game.id);
      } else {
        _favoriteGameIds.add(game.id);
      }
    });

    try {
      if (isCurrentlyFav) {
        // Hapus dari database jika sebelumnya sudah ada
        await supabase
            .from('favorites')
            .delete()
            .eq('user_id', userId)
            .eq('game_id', game.id);
      } else {
        // Tambahkan ke database jika belum ada
        await supabase
            .from('favorites')
            .insert({'user_id': userId, 'game_id': game.id});
      }
    } catch (e) {
      // Rollback status jika request database gagal
      _loadData();
      debugPrint("Gagal update favorit ke server: $e");
    }
  }

  List<Game> get _filteredGames {
    final list = _allGames.where((game) {
      final matchesCategory = _selectedCategory == 'All' || game.genre == _selectedCategory;
      final matchesSearch = game.title.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesCategory && matchesSearch;
    }).toList();

    switch (_sortOption) {
      case 'Rating':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'Terbaru':
        list.sort((a, b) => b.releaseYear.compareTo(a.releaseYear));
        break;
      default:
        list.sort((a, b) => a.title.compareTo(b.title));
    }
    return list;
  }

  void _showDownloadLink(Game game) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E1E),
        title: Text(
          game.isFree ? '🎮 Download Gratis' : '🛒 Beli di Steam',
          style: const TextStyle(color: Colors.white),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Game: ${game.title}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
            const SizedBox(height: 8),
            Text(
              game.isFree
                  ? 'Kamu akan diarahkan ke website resmi game ini.'
                  : 'Kamu akan diarahkan ke halaman Steam game ini.',
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
              child: Text(
                game.downloadLink,
                style: TextStyle(
                  color: game.isFree ? Colors.greenAccent : const Color(0xFF66C0F4),
                  fontSize: 11,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: game.isFree ? Colors.deepPurpleAccent : const Color(0xFF1B2838),
              foregroundColor: Colors.white,
            ),
            icon: Icon(game.isFree ? Icons.download : Icons.open_in_new, size: 18),
            label: Text(game.isFree ? 'Download Sekarang' : 'Buka di Steam'),
            onPressed: () {
              Navigator.pop(context);
              // Buka URL di tab baru (Flutter Web)
              html.window.open(game.downloadLink, '_blank');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildGameCard(Game game) {
    final isFavorite = _favoriteGameIds.contains(game.id);
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => DetailGamePage(
              game: game,
              isFavorite: isFavorite,
              onFavoriteToggle: () => _toggleFavorite(game),
              onDownload: () => _showDownloadLink(game),
            ),
          ),
        ).then((_) => _loadData()); // Muat ulang data saat kembali dari halaman detail jika ada update
      },
      child: Card(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: game.iconUrl.startsWith('http')
                        ? Image.network(
                            game.iconUrl,
                            fit: BoxFit.cover,
                            loadingBuilder: (context, child, loadingProgress) {
                              if (loadingProgress == null) return child;
                              return Container(
                                color: Colors.deepPurple.withOpacity(0.2),
                                child: const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent, strokeWidth: 2)),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.deepPurple.withOpacity(0.2),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.sports_esports, size: 40, color: Colors.deepPurpleAccent),
                                  const SizedBox(height: 4),
                                  Text(game.title[0], style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                ],
                              ),
                            ),
                          )
                        : Container(
                            color: Colors.deepPurple.withOpacity(0.2),
                            child: const Icon(Icons.sports_esports, size: 40, color: Colors.deepPurpleAccent),
                          ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: Icon(isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.pinkAccent, size: 20),
                        onPressed: () => _toggleFavorite(game),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 12,
                    left: 12,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: game.isFree ? Colors.greenAccent : const Color(0xFF1B2838),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        game.isFree ? 'GRATIS' : 'STEAM',
                        style: TextStyle(
                          color: game.isFree ? Colors.black87 : Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(game.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 6),
                  Text(game.shortDesc, style: const TextStyle(fontSize: 11, color: Colors.white70), maxLines: 2, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.star, color: Colors.amber[300], size: 14),
                          const SizedBox(width: 4),
                          Text('${game.rating}', style: const TextStyle(color: Colors.white70, fontSize: 10)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
                        child: Text('${game.ageRating}+', style: const TextStyle(fontSize: 10, color: Colors.white70)),
                      ),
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

  Widget _buildStoreView() {
    final filteredGames = _filteredGames;
    final currentUsername = supabase.auth.currentUser?.userMetadata?['username'] ?? 'User';

    return RefreshIndicator(
      onRefresh: _loadData,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Halo, $currentUsername!', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text('Total ${filteredGames.length} game gratis tersedia', style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 14),
                TextField(
                  onChanged: (v) => setState(() => _searchQuery = v),
                  decoration: InputDecoration(
                    hintText: 'Cari game impianmu...',
                    prefixIcon: const Icon(Icons.search, color: Colors.deepPurpleAccent),
                    filled: true,
                    fillColor: Colors.white10,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(category),
                          selected: _selectedCategory == category,
                          selectedColor: Colors.deepPurpleAccent,
                          backgroundColor: Colors.white10,
                          onSelected: (_) => setState(() => _selectedCategory = category),
                        ),
                      );
                    },
                  ),
                ),
                Row(
                  children: [
                    const Text('Urutkan: ', style: TextStyle(color: Colors.white70)),
                    const SizedBox(width: 8),
                    DropdownButton<String>(
                      value: _sortOption,
                      dropdownColor: const Color(0xFF111111),
                      items: _sortOptions.map((opt) => DropdownMenuItem(value: opt, child: Text(opt))).toList(),
                      onChanged: (val) {
                        if (val != null) setState(() => _sortOption = val);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: _isGamesLoading
                ? const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent))
                : filteredGames.isEmpty
                    ? const Center(child: Text('Game tidak ditemukan...', style: TextStyle(color: Colors.white70)))
                    : GridView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12),
                        itemCount: filteredGames.length,
                        itemBuilder: (context, index) => _buildGameCard(filteredGames[index]),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildFavoriteView() {
    final favoriteGames = _allGames.where((game) => _favoriteGameIds.contains(game.id)).toList();
    if (_isGamesLoading) {
      return const Center(child: CircularProgressIndicator(color: Colors.deepPurpleAccent));
    }
    if (favoriteGames.isEmpty) {
      return const Center(child: Text('Belum ada favorit. Tambahkan game favoritmu.', style: TextStyle(color: Colors.white70)));
    }
    return GridView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, childAspectRatio: 0.68, crossAxisSpacing: 12, mainAxisSpacing: 12),
      itemCount: favoriteGames.length,
      itemBuilder: (context, index) => _buildGameCard(favoriteGames[index]),
    );
  }

  Widget _buildAccountView() {
    final currentUsername = supabase.auth.currentUser?.userMetadata?['username'] ?? 'User';
    final favCount = _allGames.where((g) => _favoriteGameIds.contains(g.id)).length;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              radius: 50,
              backgroundColor: Colors.deepPurpleAccent,
              child: Text(currentUsername[0].toUpperCase(), style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold, color: Colors.white)),
            ),
            const SizedBox(height: 20),
            Text(currentUsername, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(widget.userEmail, style: const TextStyle(color: Colors.white70)),
            const SizedBox(height: 40),
            Card(
              color: const Color(0xFF111111),
              child: ListTile(
                leading: const Icon(Icons.favorite, color: Colors.pinkAccent),
                title: const Text('Total Favorit'),
                trailing: Text('$favCount', style: const TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () => supabase.auth.signOut(), // Triggers stream status to logout instantly
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Text('LOGOUT', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final titles = ['GAME STORE', 'FAVORIT', 'AKUN'];
    return Scaffold(
      appBar: AppBar(title: Text(titles[_currentIndex]), centerTitle: true, elevation: 0),
      body: IndexedStack(
        index: _currentIndex,
        children: [_buildStoreView(), _buildFavoriteView(), _buildAccountView()],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        backgroundColor: const Color(0xFF111111),
        selectedItemColor: Colors.deepPurpleAccent,
        unselectedItemColor: Colors.white70,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.storefront), label: 'Store'),
          BottomNavigationBarItem(icon: Icon(Icons.favorite), label: 'Favorit'),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}

// ==========================================================
// 8. DETAIL GAME PAGE
// ==========================================================
class DetailGamePage extends StatefulWidget {
  final Game game;
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final VoidCallback onDownload;

  const DetailGamePage({
    super.key,
    required this.game,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.onDownload,
  });

  @override
  State<DetailGamePage> createState() => _DetailGamePageState();
}

class _DetailGamePageState extends State<DetailGamePage> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 320,
                pinned: true,
                backgroundColor: const Color(0xFF0F0F0F),
                actions: [
                  IconButton(
                    icon: Icon(widget.isFavorite ? Icons.favorite : Icons.favorite_border, color: Colors.pinkAccent),
                    onPressed: widget.onFavoriteToggle,
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      widget.game.iconUrl.startsWith('http')
                          ? Image.network(
                              widget.game.iconUrl,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: Colors.deepPurple.withOpacity(0.3),
                                child: const Icon(Icons.sports_esports, size: 80, color: Colors.deepPurpleAccent),
                              ),
                            )
                          : Container(
                              color: Colors.deepPurple.withOpacity(0.3),
                              child: const Icon(Icons.sports_esports, size: 80, color: Colors.deepPurpleAccent),
                            ),
                      Container(color: Colors.black26),
                    ],
                  ),
                  title: Text(widget.game.title, style: const TextStyle(fontSize: 16)),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabDelegate(
                  const TabBar(
                    indicatorColor: Colors.deepPurpleAccent,
                    tabs: [Tab(text: 'INFO'), Tab(text: 'FITUR')],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [_buildInfoTab(), _buildFeatureTab()],
          ),
        ),
        bottomNavigationBar: Padding(
          padding: const EdgeInsets.all(16),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
    // Warna beda: hijau untuk gratis, biru Steam untuk berbayar
              backgroundColor: widget.game.isFree
                  ? Colors.deepPurpleAccent
                  : const Color(0xFF1B2838), // warna Steam
              minimumSize: const Size(double.infinity, 55),
            ),
            onPressed: widget.onDownload,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  widget.game.isFree ? Icons.download : Icons.shopping_cart,
                  color: Colors.white,
                ),
                const SizedBox(width: 8),
                Text(
                  widget.game.isFree
                      ? 'UNDUH SEKARANG (GRATIS)'
                      : 'BELI DI STEAM',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );  
  }

  Widget _buildInfoTab() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(widget.game.genre, style: const TextStyle(fontSize: 18, color: Colors.deepPurpleAccent)),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(12)),
                child: Text('${widget.game.ageRating}+', style: const TextStyle(color: Colors.white70)),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.star, color: Colors.amber[300], size: 18),
              const SizedBox(width: 4),
              Text('${widget.game.rating}', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(width: 8),
              Text('(${widget.game.reviews} review)', style: const TextStyle(color: Colors.white70, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 16),
          Text(widget.game.longDesc, style: const TextStyle(height: 1.6, color: Colors.white70)),
          const SizedBox(height: 20),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: widget.game.tags
                .map((tag) => Chip(label: Text(tag), backgroundColor: Colors.white10, labelStyle: const TextStyle(color: Colors.white70)))
                .toList(),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _infoBadge('Developer', widget.game.developer),
              const SizedBox(width: 12),
              _infoBadge('Tahun', widget.game.releaseYear),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoBadge(String title, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: Colors.white10, borderRadius: BorderRadius.circular(14)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(color: Colors.white54, fontSize: 12)),
            const SizedBox(height: 6),
            Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureTab() {
    return ListView.builder(
      padding: const EdgeInsets.all(20),
      itemCount: widget.game.features.length,
      itemBuilder: (context, index) => Card(
        color: const Color(0xFF121212),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ListTile(
          leading: const Icon(Icons.flash_on, color: Colors.deepPurpleAccent),
          title: Text(widget.game.features[index], style: const TextStyle(color: Colors.white)),
        ),
      ),
    );
  }
}

// ==========================================================
// 9. TAB DELEGATE HELPER
// ==========================================================
class _TabDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;
  _TabDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;
  @override
  double get maxExtent => tabBar.preferredSize.height;
  @override
  Widget build(context, double shrinkOffset, bool overlapsContent) => Container(color: const Color(0xFF0F0F0F), child: tabBar);
  @override
  bool shouldRebuild(_TabDelegate oldDelegate) => false;
}