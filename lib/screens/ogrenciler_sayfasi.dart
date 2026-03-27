import 'dart:async';
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class OgrencilerSayfasi extends StatefulWidget {
  const OgrencilerSayfasi({super.key});

  @override
  State<OgrencilerSayfasi> createState() => _OgrencilerSayfasiState();
}

class _OgrencilerSayfasiState extends State<OgrencilerSayfasi> {
  List<dynamic> liste = [];
  List<dynamic> filtre = [];
  List<dynamic> siniflar = [];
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
      final ogrenciler = await ApiService().getList("Ogrenciler");
      final sinifListesi = await ApiService().getList("Siniflar");

      if (!mounted) return;

      setState(() {
        liste = ogrenciler;
        filtre = List.from(ogrenciler);
        siniflar = sinifListesi;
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
          final ad = (e['adSoyad'] ?? '').toString().toLowerCase();
          final no = (e['okulNo'] ?? '').toString().toLowerCase();
          final arama = kelime.toLowerCase();
          return ad.contains(arama) || no.contains(arama);
        }).toList();
      }
    });
  }

  Future<void> _sil(int id) async {
    final onay = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text("Öğrenci Sil"),
        content: const Text("Bu öğrenciyi silmek istiyor musun?"),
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

    final s = await ApiService().delete("OgrenciSil", id);

    if (!mounted) return;

    if (s) {
      await _yenile();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Öğrenci silindi")),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Silme başarısız")),
      );
    }
  }

  Future<void> _form({Map<String, dynamic>? o}) async {
    final c1 = TextEditingController(text: o?['adSoyad']?.toString() ?? "");
    final c2 = TextEditingController(text: o?['okulNo']?.toString() ?? "");
    int? selectedSinifId = o?['sinifId'];

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: Text(o == null ? "Yeni Öğrenci" : "Öğrenci Düzenle"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: c1,
                  decoration: const InputDecoration(labelText: "Ad Soyad"),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: c2,
                  decoration: const InputDecoration(labelText: "Okul No"),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<int>(
                  value: selectedSinifId,
                  decoration: const InputDecoration(labelText: "Sınıf Seç"),
                  items: siniflar.map<DropdownMenuItem<int>>((s) {
                    return DropdownMenuItem<int>(
                      value: s['id'],
                      child: Text(s['sinifAdi']),
                    );
                  }).toList(),
                  onChanged: (value) {
                    setDialogState(() {
                      selectedSinifId = value;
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
                    c2.text.trim().isEmpty ||
                    selectedSinifId == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Tüm alanları doldur")),
                  );
                  return;
                }

                final body = {
                  "id": o?['id'] ?? 0,
                  "adSoyad": c1.text.trim(),
                  "okulNo": c2.text.trim(),
                  "sinifId": selectedSinifId,
                };

                bool s;
                if (o == null) {
                  s = await ApiService().post("OgrenciEkle", body);
                } else {
                  s = await ApiService().put("OgrenciGuncelle", o['id'], body);
                }

                if (!mounted) return;

                Navigator.pop(dialogContext);

                if (s) {
                  await _yenile();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Kaydedildi")),
                  );
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text("Kayıt başarısız")),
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
        title: const Text("Öğrenci Yönetimi"),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onChanged: _ara,
              decoration: InputDecoration(
                hintText: "Öğrenci ara...",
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
                    ? const Center(child: Text("Kayıt bulunamadı"))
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
                                  child: Icon(Icons.person),
                                ),
                                title: Text(item['adSoyad'] ?? "İsimsiz"),
                                subtitle: Text(
                                  "No: ${item['okulNo']} | Sınıf: ${item['sinif'] ?? '-'}",
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit,
                                          color: Colors.blue),
                                      onPressed: () => _form(o: item),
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
        onPressed: () => _form(),
        child: const Icon(Icons.person_add),
      ),
    );
  }
}