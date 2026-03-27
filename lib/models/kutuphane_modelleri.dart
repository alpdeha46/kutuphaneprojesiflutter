class Kitap {
  int id; String ad, yazar; int stokAdedi;
  Kitap({required this.id, required this.ad, required this.yazar, required this.stokAdedi});
  factory Kitap.fromJson(Map<String, dynamic> j) => Kitap(id: j['id'] ?? 0, ad: j['ad'] ?? '', yazar: j['yazar'] ?? '', stokAdedi: j['stokAdedi'] ?? 0);
}

class Ogrenci {
  int id; String adSoyad, okulNo, sinif;
  Ogrenci({required this.id, required this.adSoyad, required this.okulNo, required this.sinif});
  factory Ogrenci.fromJson(Map<String, dynamic> j) => Ogrenci(id: j['id'] ?? 0, adSoyad: j['adSoyad'] ?? '', okulNo: j['okulNo'] ?? '', sinif: j['sinif'] ?? '');
}

class Kategori {
  int id; String ad;
  Kategori({required this.id, required this.ad});
  factory Kategori.fromJson(Map<String, dynamic> j) => Kategori(id: j['id'] ?? 0, ad: j['ad'] ?? '');
}

class Sinif {
  int id; String sinifAdi;
  Sinif({required this.id, required this.sinifAdi});
  factory Sinif.fromJson(Map<String, dynamic> j) => Sinif(id: j['id'] ?? 0, sinifAdi: j['sinifAdi'] ?? '');
}