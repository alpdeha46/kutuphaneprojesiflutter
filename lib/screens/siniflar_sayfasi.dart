import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class SiniflarSayfasi extends StatefulWidget {
  const SiniflarSayfasi({super.key});

  @override
  State<SiniflarSayfasi> createState() => _SiniflarSayfasiState();
}

class _SiniflarSayfasiState extends State<SiniflarSayfasi> {
  List<dynamic> liste = [];
  List<dynamic> filtre = [];
  bool yukleniyor = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _yenile();

    _timer = Timer.periodic(const Duration(seconds: 5), (_) {
      _yenile(silent: true);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _yenile({bool silent = false}) async {
    if (!silent && mounted) {
      setState(() => yukleniyor = true);
    }

    try {
      final v = await ApiService().getList("Siniflar");

      if (!mounted) return;

      setState(() {
        liste = v;
        filtre = List.from(v);
        yukleniyor = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (!silent) {
        setState(() => yukleniyor = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Sınıf verileri alınamadı: $e")),
        );
      }
    }
  }

  Future<void> _sil(int id) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Sınıf Sil"),
        content: const Text("Bu sınıfı silmek istiyor musun?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text("Sil"),
          ),
        ],
      ),
    );

    if (onay != true) return;

    final s = await ApiService().delete("SinifSil", id);

    if (!mounted) return;

    if (s) {
      await _yenile();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sınıf silindi")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Sınıf silinemedi")),
      );
    }
  }

  Future<void> _form({Map<String, dynamic>? data}) async {
    final c1 = TextEditingController(text: data?['sinifAdi']?.toString() ?? "");

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(data == null ? "Yeni Sınıf" : "Sınıfı Düzenle"),
        content: TextField(
          controller: c1,
          decoration: const InputDecoration(labelText: "Sınıf Adı (Örn: 10-A)"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("İptal"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (c1.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Sınıf adı boş olamaz")),
                );
                return;
              }

              final body = {
                "id": data?['id'] ?? 0,
                "sinifAdi": c1.text.trim(),
              };

              bool s;
              if (data == null) {
                s = await ApiService().post("SinifEkle", body);
              } else {
                s = await ApiService().put("SinifGuncelle", data['id'], body);
              }

              if (!mounted) return;

              Navigator.pop(dialogContext);

              if (s) {
                await _yenile();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Sınıf kaydedildi")),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Sınıf kaydedilemedi")),
                );
              }
            },
            child: const Text("Kaydet"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Sınıf Yönetimi"),
        centerTitle: true,
      ),
      body: yukleniyor
          ? const Center(child: CircularProgressIndicator())
          : filtre.isEmpty
              ? const Center(child: Text("Sınıf bulunamadı"))
              : RefreshIndicator(
                  onRefresh: _yenile,
                  child: GridView.builder(
                    padding: const EdgeInsets.all(10),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      childAspectRatio: 1.3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: filtre.length,
                    itemBuilder: (c, i) {
                      final item = filtre[i];
                      return Card(
                        color: Colors.redAccent,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              item['sinifAdi'] ?? '',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              "Öğrenci: ${item['ogrenciSayisi'] ?? 0}",
                              style: const TextStyle(color: Colors.white70),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit,
                                      color: Colors.white70),
                                  onPressed: () => _form(data: item),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete,
                                      color: Colors.white),
                                  onPressed: () => _sil(item['id']),
                                ),
                              ],
                            )
                          ],
                        ),
                      );
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.red,
        onPressed: () => _form(),
        child: const Icon(Icons.school, color: Colors.white),
      ),
    );
  }
}