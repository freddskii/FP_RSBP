# Food Allergy and Menu Safety — Final Project RSBP (Kelompok 7)

**Anggota Kelompok:**
1. 5025241038 — Danish Faiq Ibad Yuadi
2. 5025241061 — Ahmad Satrio Arrohman
3. 5025241066 — Naufal Daffa Alfa Zain
4. 5025241100 — Liem, Alfred Haryanto

**Pasangan Model:** A — Rule-based (SWI-Prolog) & B — Ontologi (Protégé + SPARQL)

## 1. Deskripsi Domain

Domain yang dimodelkan adalah keamanan menu restoran bagi pelanggan yang memiliki alergi makanan. Sistem menghubungkan hidangan, komponen, bahan, alergen, dan pelanggan untuk menyimpulkan status keamanan suatu hidangan bagi pelanggan tertentu ke dalam tiga kemungkinan: **Tidak Aman**, **Belum Diketahui**, atau **Aman (menurut data)**.

Cakupan domain meliputi 12 hidangan, 37 bahan, 23 komponen, 8 alergen, dan 11 pelanggan. Domain ini tidak mencakup diagnosis medis, tingkat keparahan reaksi alergi, penanganan darurat, nilai gizi, kontaminasi silang, maupun proses pemesanan dan pembayaran.

Tiga status keamanan didefinisikan sebagai berikut:

| Status | Kondisi |
| :--- | :--- |
| **Tidak Aman** | Terdapat bahan dalam hidangan yang mengandung alergen milik pelanggan |
| **Belum Diketahui** | Tidak ditemukan kecocokan alergen, tetapi ada komponen hidangan yang komposisinya belum lengkap |
| **Aman (menurut data)** | Tidak ditemukan kecocokan alergen dan seluruh komponen serta bahan tercatat lengkap |

## 2. Sumber Pengetahuan

| Sumber | Penerbit | Penggunaan |
| :--- | :--- | :--- |
| Peraturan BPOM No. 31 Tahun 2018 tentang Label Pangan Olahan | BPOM (via JDIH BPK) | Dasar ketentuan alergen pada label (Pasal 49) |
| Peraturan BPOM No. 20 Tahun 2021, perubahan atas No. 31/2018 | BPOM (via JDIH BPK) | Daftar jenis alergen pada Pasal 49 yang telah diubah |
| CXS 1-1985, *General Standard for the Labelling of Pre-packaged Foods* | Codex Alimentarius, FAO/WHO | Pembanding daftar alergen internasional |
| Tabel Komposisi Pangan Indonesia (2020) | Kementerian Kesehatan RI | Acuan penamaan bahan pangan |

Daftar 8 alergen yang digunakan (kacang tanah, kedelai, telur, ikan, krustasea, moluska, gandum/gluten, dan susu) telah dicocokkan dengan **PerBPOM No. 20/2021 Pasal 49 ayat (3)**. Sumber CXS 1-1985 dan TKPI 2020 digunakan sebagai acuan awal, tetapi tidak diverifikasi ulang secara menyeluruh dalam proyek ini.

## 3. Konsep dan Relasi Utama

### a. Class dan Instance

| Class | Contoh Instance | Atribut Awal |
| :--- | :--- | :--- |
| Dish (Hidangan) | Gado-gado, nasi goreng, soto ayam | nama, kategori |
| Component (Komponen) | Saus kacang, kuah soto, sambal rumahan | nama, komposisiLengkap |
| Ingredient (Bahan) | Kacang tanah, telur, terasi | nama |
| Allergen (Alergen) | Kacang tanah, telur, krustasea, kedelai, gandum | nama, sumberAcuan |
| Customer (Pelanggan) | Ani, Budi, Citra | nama |

### b. Relasi Utama

1. hasComponent: Dish $\rightarrow$ Component
2. containsIngredient: Component $\rightarrow$ Ingredient
3. containsAllergen: Ingredient $\rightarrow$ Allergen
4. allergicTo: Customer $\rightarrow$ Allergen
5. unsafeFor (hasil inferensi): Dish $\rightarrow$ Customer

### c. Aturan Inferensi

* **Tidak Aman:** ada bahan dalam hidangan yang mengandung alergen milik pelanggan.
* **Belum Diketahui:** tidak ada kecocokan alergen, tetapi ada komponen yang komposisinya belum lengkap.
* **Aman (menurut data):** tidak ada kecocokan alergen dan seluruh komponen tercatat lengkap.

## 4. Rancangan Model A: Rule-based (SWI-Prolog)

### a. Representasi Fakta

Model A menggunakan fakta Prolog yang dibangkitkan secara otomatis oleh build.py dari file CSV di direktori data/ ke dalam prolog/data.pl. Fakta mencakup:

1. allergen/1, ingredient/1, component/1, dish/1, customer/1
2. nama/2 untuk label setiap entitas
3. sumber_acuan/2 untuk referensi regulasi tiap alergen
4. contains_allergen/2, contains_ingredient/2, has_component/2, allergic_to/2
5. komposisi_lengkap/2 (boolean) pada komponen
6. kategori/2 pada hidangan

### b. Aturan Inferensi

Aturan ditulis manual di prolog/rules.pl:

```prolog
% Inference rules (hand-written). Facts come from data.pl.

:- discontiguous allergen/1, ingredient/1, component/1, dish/1, customer/1, nama/2.

% unsafe_because(Dish, Customer, Component, Ingredient, Allergen)
unsafe_because(D, C, K, I, A) :-
    has_component(D, K),
    contains_ingredient(K, I),
    contains_allergen(I, A),
    allergic_to(C, A).

unsafe_for(D, C) :-
    dish(D), customer(C),
    once(unsafe_because(D, C, _, _, _)).

% A dish has incomplete data if any component is not recorded as complete.
incomplete(D) :-
    dish(D),
    once(( has_component(D, K), \+ komposisi_lengkap(K, true) )).

% status(Dish, Customer, Status): exactly one status per pair.
status(D, C, Status) :-
    dish(D), customer(C),
    (   unsafe_for(D, C) -> S = tidak_aman
    ;   incomplete(D)    -> S = belum_diketahui
    ;   S = aman
    ),
    Status = S.
```

Urutan prioritas status adalah tidak_aman > belum_diketahui > aman. Dengan demikian, hidangan yang tidak aman tetap berstatus tidak_aman meskipun memiliki komponen yang belum lengkap.

### c. Query dan Pengujian

* prolog/main.pl memuat data.pl dan rules.pl, mendefinisikan 8 competency question (CQ1–CQ8), serta menyediakan predikat run/1 dan run_all untuk menjalankan query dan menampilkan jawaban.
* Pengujian otomatis menggunakan plunit di prolog/tests.pl, berisi **11 test**: CQ1–CQ8, unsafe_beats_incomplete, new_customer_hana, dan one_status_per_pair. Test terakhir memverifikasi bahwa setiap pasangan (dish, customer) memiliki tepat satu status.

## 5. Rancangan Model B: Ontologi (Protégé + SPARQL)

### a. Class dan Properti

Ontologi ontology/menu.ttl juga dibangkitkan oleh build.py dari CSV yang sama, sehingga fakta kedua model selalu konsisten. Ontologi mendefinisikan 5 class yang saling *disjoint*: :Dish, :Component, :Ingredient, :Allergen, dan :Customer.

Object property yang digunakan:

| Properti | Domain $\rightarrow$ Range | Keterangan |
| :--- | :--- | :--- |
| :hasComponent | :Dish $\rightarrow$ :Component | — |
| :containsIngredient | :Component $\rightarrow$ :Ingredient | — |
| :containsAllergen | :Ingredient $\rightarrow$ :Allergen | — |
| :allergicTo | :Customer $\rightarrow$ :Allergen | — |
| :allergenOfCustomer | :Allergen $\rightarrow$ :Customer | owl:inverseOf :allergicTo |
| :unsafeFor | :Dish $\rightarrow$ :Customer | Aturan inferensi melalui owl:propertyChainAxiom |

Aturan inferensi "Tidak Aman" pada OWL diformalkan sebagai *property chain*:
hasComponent o containsIngredient o containsAllergen o allergenOfCustomer SubPropertyOf: unsafeFor

Dengan aturan tersebut, reasoner (HermiT) dapat menyimpulkan :unsafeFor dari rantai hasComponent, containsIngredient, containsAllergen, dan allergicTo. Datatype property yang digunakan adalah :komposisiLengkap (boolean, functional), :kategori (string), dan :sumberAcuan (string).

### b. Penanganan Status di SPARQL

OWL menganut *open-world assumption*, sehingga reasoner tidak dapat menyimpulkan bahwa suatu hidangan "Aman" atau "Belum Diketahui" hanya karena tidak ditemukan alergen. Oleh karena itu, status "Aman" dan "Belum Diketahui" ditentukan melalui query SPARQL (sparql/cq1.rq sampai sparql/cq8.rq) dengan pola:

1. **Tidak Aman:** EXISTS atas jalur hasComponent/containsIngredient/containsAllergen yang cocok dengan allergicTo pelanggan, atau *property path* langsung.
2. **Belum Diketahui:** FILTER NOT EXISTS { ?komponen :komposisiLengkap true } pada salah satu komponen hidangan.
3. **Aman:** tidak memenuhi kedua kondisi di atas.

Contohnya, CQ4 menentukan status gado-gado bagi Ani:

```sparql
PREFIX : <http://example.org/menu#>
PREFIX rdfs: <http://www.w3.org/2000/01/rdf-schema#>

SELECT ?status WHERE {
  BIND(
    IF(EXISTS { :gado_gado :hasComponent ?k1 . ?k1 :containsIngredient ?i . ?i :containsAllergen ?a . :ani :allergicTo ?a },
      "Tidak Aman",
      IF(EXISTS { :gado_gado :hasComponent ?k2 . FILTER NOT EXISTS { ?k2 :komposisiLengkap true } },
        "Belum Diketahui",
        "Aman"))
    AS ?status)
}
```

## 6. Data Aktual

Jumlah entitas pada basis pengetahuan saat ini:

| Entitas | Jumlah |
| :--- | :--- |
| Alergen | 8 |
| Bahan | 37 |
| Komponen | 23 |
| Hidangan | 12 |
| Pelanggan | 11 |

Tiga komponen memiliki komposisiLengkap = false, yaitu sambal_rumahan, tepung_bumbu_instan, dan topping_rumahan. Ketiga komponen inilah yang memunculkan status belum_diketahui pada hidangan terkait.

Daftar pelanggan terdiri atas tiga pelanggan awal (ani alergi kacang tanah, budi alergi telur, citra alergi krustasea) dan delapan pelanggan tambahan yang mencakup alergi tunggal maupun ganda:

| ID | Nama | Alergen |
| :--- | :--- | :--- |
| dewi | Dewi | Kedelai |
| eko | Eko | Gandum (gluten) |
| fajar | Fajar | Susu |
| gina | Gina | Ikan, moluska |
| hana | Hana | Kacang tanah |
| indra | Indra | Kedelai, gandum |
| joko | Joko | Telur, susu |
| kartika | Kartika | Ikan, krustasea |

## 7. Hasil Competency Questions

| Kode | Pertanyaan | Jenis | Jawaban Model A | Jawaban Model B | Cocok |
| :--- | :--- | :--- | :--- | :--- | :--- |
| **CQ1** | Apa saja komponen gado-gado? | Fakta | sayuran_rebus, pelengkap_gado_gado, saus_kacang | Pelengkap gado-gado, Saus kacang, Sayuran rebus | Ya |
| **CQ2** | Bahan apa saja yang terdapat dalam saus kacang? | Fakta | kacang_tanah, gula_merah, cabai, bawang_putih, garam | Bawang putih, Cabai, Garam, Gula merah, Kacang tanah | Ya |
| **CQ3** | Alergen apa yang dimiliki Budi? | Fakta | alergen_telur | Telur | Ya |
| **CQ4** | Apakah gado-gado tidak aman bagi Ani? | Inferensi | tidak_aman | Tidak Aman | Ya |
| **CQ5** | Hidangan apa saja yang tidak aman bagi Budi? | Inferensi | gado_gado, nasi_goreng, soto_ayam, mi_goreng, pempek | Gado-gado, Mi goreng, Nasi goreng, Pempek, Soto ayam | Ya |
| **CQ6** | Apakah gado-gado aman bagi Citra? | Inferensi | aman | Aman | Ya |
| **CQ7** | Apakah soto ayam aman bagi Citra jika komposisi sambal rumahan tidak diketahui? | Informasi tidak lengkap | belum_diketahui | Belum Diketahui | Ya |
| **CQ8** | Hidangan apa saja yang statusnya belum dapat dipastikan untuk Citra? | Informasi tidak lengkap | soto_ayam, ayam_goreng_tepung, es_campur | Ayam goreng tepung, Es campur, Soto ayam | Ya |

Kedua model memberikan jawaban yang konsisten untuk seluruh CQ. Pada CQ8, capcay tidak termasuk belum_diketahui bagi Citra karena mengandung udang yang memicu status tidak_aman.

## 8. Analisis Perbandingan

### 8.1 Tabel Perbandingan

| Aspek | Model A: SWI-Prolog | Model B: Protégé + SPARQL |
| :--- | :--- | :--- |
| **Representasi** | Fakta dan aturan Horn (data.pl, rules.pl) | OWL 2 DL: class, properti, individu, property chain (menu.ttl) |
| **Semantik** | Closed-World Assumption (CWA) | Open-World Assumption (OWA) |
| **Mekanisme inferensi** | Rule unsafe_because/5, unsafe_for/2, status/3 | Reasoner HermiT melalui owl:propertyChainAxiom untuk :unsafeFor |
| **Status Tidak Aman** | Disimpulkan langsung oleh aturan Prolog | Disimpulkan oleh reasoner, atau ditelusuri dengan *property path* di SPARQL |
| **Status Belum Diketahui** | *Negation as failure*: \+ komposisi_lengkap(K, true) | FILTER NOT EXISTS { ?komponen :komposisiLengkap true } |
| **Status Aman** | Kasus sisa pada status/3 setelah dua kondisi sebelumnya gagal | Ditentukan di SPARQL; reasoner OWL tidak dapat menyimpulkannya dari ketiadaan bukti |
| **Pengujian** | PLUnit otomatis, 11 test | Verifikasi manual hasil query di Protégé terhadap jawaban yang diharapkan |
| **Kekuatan utama** | Ringkas, CWA memungkinkan status "Aman" disimpulkan otomatis, mudah diuji | Standar formal, interoperabel, inferensi dapat dijelaskan reasoner |
| **Keterbatasan** | Tidak standar untuk interoperabilitas; bergantung pada kelengkapan data | OWA tidak dapat menyimpulkan "Aman"/"Belum Diketahui" dari ketiadaan bukti; status harus ditentukan di SPARQL |

### 8.2 Pembahasan

Perbedaan mendasar kedua model terletak pada asumsi dunia tertutup versus terbuka. Pada SWI-Prolog, ketiadaan fakta dianggap sebagai kebenaran negatif (*closed-world assumption*). Karena itu, aturan incomplete/1 dapat langsung memeriksa \+ komposisi_lengkap(K, true), dan status aman muncul sebagai kasus sisa ketika tidak ditemukan alergen yang cocok serta seluruh komponen lengkap. Satu predikat status/3 dengan urutan prioritas tertentu sudah cukup untuk merepresentasikan ketiga status.

Sebaliknya, OWL menganut *open-world assumption*: ketiadaan suatu pernyataan tidak berarti pernyataan tersebut salah. Reasoner HermiT dapat membuktikan :unsafeFor melalui *property chain* karena inferensi ini bersifat monoton, tetapi tidak dapat menyimpulkan bahwa suatu hidangan aman atau belum diketahui hanya karena alergen tidak tercatat.

Oleh sebab itu, Model B memisahkan dua hal: inferensi :unsafeFor ditangani oleh reasoner OWL, sedangkan klasifikasi tiga status (termasuk negasi dan penanganan data tidak lengkap) ditangani melalui query SPARQL menggunakan EXISTS, FILTER NOT EXISTS, dan BIND(IF(...)).

Dari segi pemeliharaan, kedua model sama-sama menggunakan satu sumber data CSV yang dikonversi oleh build.py menjadi prolog/data.pl dan ontology/menu.ttl. Dengan demikian, konsistensi fakta terjaga dan penambahan entitas, seperti delapan pelanggan baru, cukup dilakukan pada data/customers.csv lalu menjalankan ulang build.py. Perbedaan penamaan properti (snake_case di Prolog, camelCase di OWL) tidak memengaruhi kesamaan fakta karena keduanya dihasilkan dari sumber yang sama.

Dari segi pengujian, Model A memiliki keunggulan berupa *test suite* otomatis (plunit) yang dapat memverifikasi seluruh CQ dan invarian seperti "satu status per pasangan hidangan-pelanggan". Model B mengandalkan verifikasi hasil query SPARQL terhadap jawaban yang diharapkan di Protégé. Meskipun demikian, Model B lebih unggul dalam hal formalitas dan interoperabilitas karena menggunakan standar OWL dan SPARQL, serta dapat memanfaatkan reasoner untuk menjelaskan inferensi :unsafeFor.

Secara keseluruhan, kedua model saling melengkapi. Prolog cocok untuk representasi aturan yang ringkas dan penentuan status dengan CWA, sedangkan OWL + SPARQL cocok ketika dibutuhkan representasi ontologis formal dan inferensi yang dapat dipertukarkan.

## 9. Tabel Kontribusi Aktual

| NRP | Nama | Kontribusi Aktual | Bukti Artefak |
| :--- | :--- | :--- | :--- |
| 5025241038 | Danish Faiq Ibad Yuadi | Menyusun CQ, class, dan relasi; membangun model pertama (Prolog); menguji CQ1–CQ2 pada kedua model | prolog/rules.pl, prolog/main.pl, sparql/cq1.rq–cq2.rq, prolog/tests.pl |
| 5025241061 | Ahmad Satrio Arrohman | Mengumpulkan dan memverifikasi data menu, bahan, dan alergen; menguji CQ3–CQ4 pada kedua model | data/*.csv, build.py, sparql/cq3.rq–cq4.rq, prolog/tests.pl |
| 5025241066 | Naufal Daffa Alfa Zain | Membangun model kedua (Protégé) dan mengimpor data; menguji CQ5–CQ6 pada kedua model | ontology/menu.ttl, sparql/cq5.rq–cq6.rq, prolog/tests.pl |
| 5025241100 | Liem, Alfred Haryanto | Menyusun aturan inferensi dan kasus data tidak lengkap; menguji CQ7–CQ8 pada kedua model; mengoordinasi laporan | prolog/rules.pl, sparql/cq7.rq–cq8.rq, prolog/tests.pl, laporan/ |

## 10. Kesimpulan

Proyek ini berhasil memodelkan domain keamanan menu bagi pelanggan alergi makanan dalam dua pendekatan yang setara: *rule-based* di SWI-Prolog dan ontologi OWL di Protégé dengan query SPARQL. Kedua model dibangun dari basis data CSV yang sama dan memberikan jawaban yang konsisten untuk delapan competency question, termasuk kasus inferensi alergen dan kasus informasi komposisi yang tidak lengkap.

Perbandingan menunjukkan bahwa SWI-Prolog lebih ringkas dan alami untuk penalaran dengan *closed-world assumption*, khususnya dalam menyimpulkan status "Aman" dan "Belum Diketahui" menggunakan *negation as failure*. Protégé + SPARQL lebih formal dan interoperabel, tetapi karena *open-world assumption*, penentuan status yang bergantung pada ketiadaan bukti perlu dilakukan di lapisan SPARQL. Kombinasi keduanya memberikan gambaran yang jelas tentang peran asumsi semantik dalam perancangan sistem berbasis pengetahuan.

## Referensi

1. Badan Pengawas Obat dan Makanan RI. (2018). *Peraturan BPOM No. 31 Tahun 2018 tentang Label Pangan Olahan*. https://peraturan.bpk.go.id/Details/219910/peraturan-bpom-no-31-tahun-2018
2. Badan Pengawas Obat dan Makanan RI. (2021). *Peraturan BPOM No. 20 Tahun 2021 tentang Perubahan atas Peraturan BPOM No. 31 Tahun 2018 tentang Label Pangan Olahan*. https://peraturan.bpk.go.id/Details/181758/peraturan-bpom-no-20-tahun-2021
3. Codex Alimentarius Commission, FAO/WHO. (1985). *CXS 1-1985: General Standard for the Labelling of Pre-packaged Foods*. https://openknowledge.fao.org/server/api/core/bitstreams/0044961e-fb40-4e0d-9f25-0fcc88d90886/content
4. Kementerian Kesehatan RI. (2020). *Tabel Komposisi Pangan Indonesia (TKPI) 2020*. https://repository.kemkes.go.id/book/668
