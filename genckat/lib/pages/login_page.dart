import 'package:flutter/material.dart';

// LoginPage StatefulWidget olarak tanımlanıyor (durum yönetimi için)
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Form kontrol değişkenleri
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isOfficial = false; // Yetkili girişi kontrolü
  bool _isLoading = false; // Yükleme durumu

  @override
  void dispose() {
    // Controller'ları temizliyoruz
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Giriş butonu fonksiyonu
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);
      // Burada Firebase Auth ile giriş işlemi yapılacak
      // Simüle edilmiş gecikme
      Future.delayed(const Duration(seconds: 2), () {
        setState(() => _isLoading = false);
        // Başarılı giriş sonrası harita sayfasına yönlendirme
        Navigator.pushNamed(context, '/map');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GENÇKAT - Giriş Yap'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Email Input Alanı
                TextFormField(
                  controller: _emailController,
                  decoration: const InputDecoration(
                    labelText: 'Email Adresi',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Lütfen email adresinizi girin';
                    } else if (!value.contains('@')) {
                      return 'Geçerli bir email adresi girin';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // Şifre Input Alanı
                TextFormField(
                  controller: _passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Şifre',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Lütfen şifrenizi girin';
                    } else if (value.length < 6) {
                      return 'Şifre en az 6 karakter olmalı';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                // Yetkili Girişi Switch
                SwitchListTile(
                  title: const Text('Yetkili Girişi'),
                  value: _isOfficial,
                  onChanged: (value) => setState(() => _isOfficial = value),
                ),
                const SizedBox(height: 30),
                // Giriş Butonu
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submitForm,
                    child: _isLoading
                        ? const CircularProgressIndicator()
                        : const Text('GİRİŞ YAP'),
                  ),
                ),
                // Kayıt Ol Butonu
                TextButton(
                  onPressed: () {},
                  child: const Text('Hesabınız yok mu? Kayıt olun'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
