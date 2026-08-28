import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Login Siswa MotivationApp -X-Ian adi nugroho',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLoading = false;
  String _message = '';
  String _quote = '';
  String _quoteAuthor = '';
  bool _isLoggedIn = false;

  // Fungsi Login
  Future<void> _login() async {
    if (_usernameController.text.isEmpty || _passwordController.text.isEmpty) {
      setState(() {
        _message = 'Username dan password harus diisi!';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _message = '';
    });

    try {
      // 🔥 PERHATIAN! Ganti URL sesuai perangkat yang kamu pakai:
      // - Untuk Emulator Android: http://10.0.2.2:3000/login
      // - Untuk Chrome / Web / iOS: http://localhost:3000/login
      // - Untuk Device Fisik: http://[IP-KOMPUTER]:3000/login
      final response = await http.post(
        Uri.parse('http://localhost:3000/login'), // ← Ganti sesuai kebutuhan!
        headers: <String, String>{
          'Content-Type': 'application/json; charset=UTF-8',
        },
        body: jsonEncode(<String, String>{
          'username': _usernameController.text,
          'password': _passwordController.text,
        }),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          _isLoggedIn = true;
          _message = '✅ ${data['message'] ?? 'Login Berhasil!'}';
        });
        await _fetchQuote();
      } else {
        var data = jsonDecode(response.body);
        setState(() {
          _message = '❌ ${data['message'] ?? 'Login Gagal!'}';
        });
      }
    } catch (e) {
      setState(() {
        _message = '❌ Error: Pastikan server berjalan!';
      });
      print('Error: $e');
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  // Fungsi mengambil quote motivasi dari API publik
  Future<void> _fetchQuote() async {
    try {
      final response = await http.get(
        Uri.parse('https://dummyjson.com/quotes/random'),
      );

      if (response.statusCode == 200) {
        var data = jsonDecode(response.body);
        setState(() {
          _quote = data['quote'] ?? 'No quote found.';
          _quoteAuthor = data['author'] ?? 'Unknown';
        });
      } else {
        setState(() {
          _quote = 'Failed to load quote.';
          _quoteAuthor = '';
        });
      }
    } catch (e) {
      setState(() {
        _quote = 'Error loading quote.';
        _quoteAuthor = '';
      });
      print('Error fetching quote: $e');
    }
  }

  // Fungsi Logout
  void _logout() {
    setState(() {
      _isLoggedIn = false;
      _message = '';
      _quote = '';
      _quoteAuthor = '';
      _usernameController.clear();
      _passwordController.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Login Siswa MotivationApp - [X-ian adi nugroho]'), // ← Ganti dengan nama kamu!
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (_isLoggedIn)
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: _logout,
              tooltip: 'Logout',
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Center(
          child: SingleChildScrollView(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Icon(
                  _isLoggedIn ? Icons.verified_user : Icons.lock_outline,
                  size: 80,
                  color: _isLoggedIn ? Colors.green : Colors.blue,
                ),
                const SizedBox(height: 20),
                Text(
                  _isLoggedIn ? 'Selamat Datang!' : 'Masuk ke Aplikasi',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 30),
                
                // Form Login (hanya tampil jika belum login)
                if (!_isLoggedIn) ...[
                  TextField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Username',
                      hintText: 'Masukkan username',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.person),
                    ),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: _passwordController,
                    obscureText: true,
                    decoration: const InputDecoration(
                      labelText: 'Password',
                      hintText: 'Masukkan password',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lock),
                    ),
                    onSubmitted: (_) => _login(),
                    enabled: !_isLoading,
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _login,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        backgroundColor: Colors.blue,
                        foregroundColor: Colors.white,
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2,
                              ),
                            )
                          : const Text(
                              'Login',
                              style: TextStyle(fontSize: 18),
                            ),
                    ),
                  ),
                ],
                
                const SizedBox(height: 20),
                
                // Pesan Status
                if (_message.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _message.contains('✅') 
                          ? Colors.green.shade50 
                          : _message.contains('❌')
                              ? Colors.red.shade50
                              : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: _message.contains('✅') 
                            ? Colors.green 
                            : _message.contains('❌')
                                ? Colors.red
                                : Colors.grey,
                        width: 1,
                      ),
                    ),
                    child: Text(
                      _message,
                      style: TextStyle(
                        color: _message.contains('✅') 
                            ? Colors.green.shade700
                            : _message.contains('❌')
                                ? Colors.red.shade700
                                : Colors.grey.shade700,
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                
                const SizedBox(height: 20),
                
                // Tampilkan Quote (jika sudah login)
                if (_isLoggedIn && _quote.isNotEmpty)
                  Card(
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.format_quote,
                            size: 40,
                            color: Colors.blue,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '"$_quote"',
                            style: const TextStyle(
                              fontSize: 18,
                              fontStyle: FontStyle.italic,
                              height: 1.5,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 10),
                          if (_quoteAuthor.isNotEmpty)
                            Text(
                              '- $_quoteAuthor',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: Colors.grey,
                              ),
                              textAlign: TextAlign.right,
                            ),
                        ],
                      ),
                    ),
                  ),
                  
                const SizedBox(height: 30),
                Text(
                  '🚀 Dibuat dengan Flutter',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade500,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}