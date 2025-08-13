import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final AuthService _authService = AuthService();
  User? user;
  bool _processing = false;

  @override
  void initState() {
    super.initState();
    user = FirebaseAuth.instance.currentUser;
    // listen to auth changes (optional)
    FirebaseAuth.instance.authStateChanges().listen((u) {
      setState(() => user = u);
    });
  }

  Future<void> _confirmLogout() async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Konfirmasi Logout'),
        content: const Text('Apakah Anda yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Logout')),
        ],
      ),
    );

    if (yes != true) return;
    await _logout();
  }

  Future<void> _logout() async {
    setState(() => _processing = true);
    try {
      await _authService.signOut();
      // setelah logout, arahkan ke halaman login dan hilangkan history
      Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Logout gagal: $e')));
    } finally {
      if (mounted) setState(() => _processing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final displayName = user?.displayName ?? 'Pengguna';
    final email = user?.email ?? 'Tidak tersedia';
    final photo = user?.photoURL;

    return Scaffold(
      appBar: AppBar(title: const Text('Profile')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              // foto & nama
              CircleAvatar(
                radius: 44,
                backgroundColor: Colors.grey[200],
                backgroundImage:
                    photo != null ? NetworkImage(photo) as ImageProvider : null,
                child: photo == null
                    ? Text(
                        displayName.isNotEmpty
                            ? displayName[0].toUpperCase()
                            : 'U',
                        style: const TextStyle(fontSize: 28))
                    : null,
              ),
              const SizedBox(height: 12),
              Text(displayName,
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(email, style: TextStyle(color: Colors.grey[700])),
              const SizedBox(height: 20),

              // info singkat (opsional)
              Card(
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
                  child: Row(
                    children: [
                      const Icon(Icons.email, size: 20),
                      const SizedBox(width: 12),
                      Expanded(child: Text('Email terdaftar')),
                      SizedBox(
                        width: MediaQuery.of(context).size.width / 2,
                        child: Text(email,
                            style:
                                const TextStyle(fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // tombol Logout
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: _processing ? null : _confirmLogout,
                  icon: _processing
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                              color: Colors.white, strokeWidth: 2))
                      : const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.redAccent),
                ),
              ),

              const SizedBox(height: 12),
              // tombol tambahan (opsional): lihat janji, edit profile, dll
              OutlinedButton(
                onPressed: () {
                  // contoh: arahkan ke halaman appointment list (jika ada)
                  Navigator.pushNamed(context, '/appointments');
                },
                child: const Text('Lihat Janji Saya'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
