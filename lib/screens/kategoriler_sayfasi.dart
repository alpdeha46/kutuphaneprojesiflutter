import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class KategorilerSayfasi extends StatefulWidget {
  const KategorilerSayfasi({super.key});

  @override
  State<KategorilerSayfasi> createState() => _KategorilerSayfasiState();
}

class _KategorilerSayfasiState extends State<KategorilerSayfasi> {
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
      final v = await ApiService().getList("Kategoriler");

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
          SnackBar(content: Text("Kategori verileri alınamadı: $e")),
        );
      }
    }
  }

  void _ara(String value) {
    setState(() {
      if (value.trim().isEmpty) {
        filtre = List.from(liste);
      } else {
        filtre = liste.where((k) {
          return (k['ad'] ?? '')
              .toString()
              .toLowerCase()
              .contains(value.toLowerCase());
        }).toList();
      }
    });
  }

  Future<void> _sil(int id) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Kategori Sil"),
        content: const Text("Bu kategoriyi silmek istiyor musun?"),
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

    final s = await ApiService().delete("KategoriSil", id);

    if (!mounted) return;

    if (s) {
      await _yenile();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kategori silindi")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kategori silinemedi")),
      );
    }
  }

  Future<void> _form({Map<String, dynamic>? data}) async {
    final c1 = TextEditingController(text: data?['ad']?.toString() ?? "");

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        title: Text(data == null ? "Yeni Kategori" : "Kategori Güncelle"),
        content: TextField(
          controller: c1,
          decoration: const InputDecoration(labelText: "Kategori Adı"),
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
                  const SnackBar(content: Text("Kategori adı boş olamaz")),
                );
                return;
              }

              final body = {
                "id": data?['id'] ?? 0,
                "ad": c1.text.trim(),
              };

              bool s;
              if (data == null) {
                s = await ApiService().post("KategoriEkle", body);
              } else {
                s = await ApiService().put("KategoriGuncelle", data['id'], body);
              }

              if (!mounted) return;

              Navigator.pop(dialogContext);

              if (s) {
                await _yenile();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Kategori kaydedildi")),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Kategori kaydedilemedi")),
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
        title: const Text("Kategori Yönetimi"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _ara,
              decoration: InputDecoration(
                hintText: "Kategori ara...",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            child: yukleniyor
                ? const Center(child: CircularProgressIndicator())
                : filtre.isEmpty
                    ? const Center(child: Text("Kategori bulunamadı"))
                    : RefreshIndicator(
                        onRefresh: _yenile,
                        child: ListView.builder(
                          itemCount: filtre.length,
                          itemBuilder: (c, i) {
                            final item = filtre[i];
                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              child: ListTile(
                                leading: const Icon(Icons.label,
                                    color: Colors.green),
                                title: Text(
                                  item['ad'] ?? '',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(
                                    "Kitap Sayısı: ${item['kitapSayisi'] ?? 0}"),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () => _form(data: item),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete,
                                          color: Colors.red),
                                      onPressed: () => _sil(item['id']),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.green,
        onPressed: () => _form(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}