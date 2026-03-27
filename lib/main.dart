import 'package:flutter/material.dart';
import 'screens/kitaplar_sayfasi.dart';
import 'screens/ogrenciler_sayfasi.dart';
import 'screens/kategoriler_sayfasi.dart';
import 'screens/siniflar_sayfasi.dart';
import 'services/api_service.dart';

void main() {
  runApp(const KutuphaneApp());
}

class KutuphaneApp extends StatelessWidget {
  const KutuphaneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Kütüphane Projesi',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.indigo,
      ),
      home: const Dashboard(),
    );
  }
}

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late Future<Map<String, dynamic>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = ApiService().getStats();
  }

  void _refreshStats() {
    setState(() {
      _statsFuture = ApiService().getStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kütüphane Pro Projesi"),
        centerTitle: true,
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _statsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final s = snapshot.data ??
              {
                "kitapSayisi": 0,
                "ogrenciSayisi": 0,
                "kategoriSayisi": 0,
                "sinifSayisi": 0,
              };

          return GridView.count(
            padding: const EdgeInsets.all(15),
            crossAxisCount: 2,
            crossAxisSpacing: 15,
            mainAxisSpacing: 15,
            children: [
              _kutu(
                context,
                "Kitaplar",
                "${s['kitapSayisi']}",
                Icons.book,
                Colors.orange,
                const KitaplarSayfasi(),
              ),
              _kutu(
                context,
                "Öğrenciler",
                "${s['ogrenciSayisi']}",
                Icons.people,
                Colors.blue,
                const OgrencilerSayfasi(),
              ),
              _kutu(
                context,
                "Kategoriler",
                "${s['kategoriSayisi']}",
                Icons.category,
                Colors.green,
                const KategorilerSayfasi(),
              ),
              _kutu(
                context,
                "Sınıflar",
                "${s['sinifSayisi']}",
                Icons.school,
                Colors.red,
                const SiniflarSayfasi(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _kutu(
    BuildContext context,
    String baslik,
    String sayi,
    IconData icon,
    Color renk,
    Widget page,
  ) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () async {
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => page),
        );
        _refreshStats();
      },
      child: Card(
        color: renk,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              baslik,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              sayi,
              style: const TextStyle(color: Colors.white70, fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}