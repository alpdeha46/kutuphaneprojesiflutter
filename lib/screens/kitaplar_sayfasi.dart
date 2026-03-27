import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class KitaplarSayfasi extends StatefulWidget {
  const KitaplarSayfasi({super.key});

  @override
  State<KitaplarSayfasi> createState() => _KitaplarSayfasiState();
}

class _KitaplarSayfasiState extends State<KitaplarSayfasi> {
  List<dynamic> liste = [];
  List<dynamic> filtre = [];
  List<dynamic> kategoriler = [];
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
      final kitaplar = await ApiService().getList("Kitaplar");
      final kategoriListesi = await ApiService().getList("Kategoriler");

      if (!mounted) return;

      setState(() {
        liste = kitaplar;
        filtre = List.from(kitaplar);
        kategoriler = kategoriListesi;
        yukleniyor = false;
      });
    } catch (e) {
      if (!mounted) return;
      if (!silent) {
        setState(() => yukleniyor = false);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Veri çekme hatası: $e")),
        );
      }
    }
  }

  void _ara(String kelime) {
    setState(() {
      if (kelime.trim().isEmpty) {
        filtre = List.from(liste);
      } else {
        filtre = liste.where((e) {
          final ad = (e['ad'] ?? '').toString().toLowerCase();
          final yazar = (e['yazar'] ?? '').toString().toLowerCase();
          final kategori = (e['kategori'] ?? '').toString().toLowerCase();
          final arama = kelime.toLowerCase();
          return ad.contains(arama) ||
              yazar.contains(arama) ||
              kategori.contains(arama);
        }).toList();
      }
    });
  }

  Future<void> _sil(int id) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Kitap Sil"),
        content: const Text("Bu kitabı silmek istiyor musun?"),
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

    final s = await ApiService().delete("KitapSil", id);

    if (!mounted) return;

    if (s) {
      await _yenile();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kitap silindi")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Kitap silinemedi")),
      );
    }
  }

  Future<void> _form({Map<String, dynamic>? k}) async {
    final c1 = TextEditingController(text: k?['ad']?.toString() ?? "");
    final c2 = TextEditingController(text: k?['yazar']?.toString() ?? "");
    final c3 = TextEditingController(text: (k?['stokAdedi'] ?? '').toString());
    final c4 =
        TextEditingController(text: (k?['sayfaSayisi'] ?? '').toString());

    int? selectedKategoriId = k?['kategoriId'];

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(k == null ? "Yeni Kitap" : "Kitap Düzenle"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: c1,
                  decoration: const InputDecoration(labelText: "Kitap Adı"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: c2,
                  decoration: const InputDecoration(labelText: "Yazar"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: c3,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Stok Adedi"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: c4,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: "Sayfa Sayısı"),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: selectedKategoriId,
                  decoration: const InputDecoration(labelText: "Kategori Seç"),
                  items: kategoriler.map<DropdownMenuItem<int>>((kat) {
                    return DropdownMenuItem<int>(
                      value: kat['id'],
                      child: Text(kat['ad']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedKategoriId = value;
                    });
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text("İptal"),
            ),
            ElevatedButton(
              onPressed: () async {
                if (c1.text.trim().isEmpty ||
                    c3.text.trim().isEmpty ||
                    c4.text.trim().isEmpty ||
                    selectedKategoriId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Zorunlu alanları doldur")),
                  );
                  return;
                }

                final body = {
                  "id": k?['id'] ?? 0,
                  "ad": c1.text.trim(),
                  "yazar": c2.text.trim(),
                  "stokAdedi": int.tryParse(c3.text.trim()) ?? 0,
                  "sayfaSayisi": int.tryParse(c4.text.trim()) ?? 0,
                  "kategoriId": selectedKategoriId,
                };

                bool s;
                if (k == null) {
                  s = await ApiService().post("KitapEkle", body);
                } else {
                  s = await ApiService().put("KitapGuncelle", k['id'], body);
                }

                if (!mounted) return;

                Navigator.pop(dialogContext);

                if (s) {
                  await _yenile();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Kitap kaydedildi")),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Kitap kaydedilemedi")),
                  );
                }
              },
              child: const Text("Kaydet"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Kitap Yönetimi"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _ara,
              decoration: InputDecoration(
                hintText: "Kitap ara...",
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
                    ? const Center(child: Text("Kitap bulunamadı"))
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
                                leading: const CircleAvatar(
                                  child: Icon(Icons.book),
                                ),
                                title: Text(item['ad'] ?? ''),
                                subtitle: Text(
                                  "Yazar: ${item['yazar'] ?? '-'}\n"
                                  "Kategori: ${item['kategori'] ?? '-'} | "
                                  "Stok: ${item['stokAdedi'] ?? 0} | "
                                  "Sayfa: ${item['sayfaSayisi'] ?? 0}",
                                ),
                                isThreeLine: true,
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () => _form(k: item),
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
        backgroundColor: Colors.orange,
        onPressed: () => _form(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }
}