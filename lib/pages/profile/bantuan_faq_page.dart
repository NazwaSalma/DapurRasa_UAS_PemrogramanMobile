import 'package:flutter/material.dart';

class BantuanFaqPage extends StatelessWidget {
  final VoidCallback onBack;

  const BantuanFaqPage({
    super.key,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      body: SafeArea(
        child: Column(
          children: [
            // ── App Bar ──
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF2b2b2b)),
                  ),
                  const Text(
                    'Bantuan & FAQ',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2b2b2b),
                    ),
                  ),
                ],
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // ── Header ──
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF2b8905), Color(0xFF4CAF50)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Icon(Icons.help_outline, size: 40, color: Colors.white),
                          SizedBox(height: 8),
                          Text(
                            'Pusat Bantuan',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            'Temukan jawaban untuk pertanyaan umum',
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    _buildSectionLabel('PERTANYAAN UMUM'),
                    const SizedBox(height: 8),

                    _buildFaqCard([
                      _FaqItem(
                        question: 'Bagaimana cara membuat resep baru?',
                        answer: 'Buka menu "Resepku" di navigasi bawah, lalu klik tombol "+" (tambah) di sudut kanan bawah layar. Isi semua informasi resep seperti nama, kategori, bahan-bahan, dan cara membuat. Setelah selesai, klik "Simpan" untuk menyimpan resep Anda.',
                      ),
                      _FaqItem(
                        question: 'Bagaimana cara menyimpan resep ke favorit?',
                        answer: 'Tekan ikon hati (❤️) pada kartu resep untuk menyimpan ke folder "Tersimpan" secara otomatis. Jika Anda ingin memilih folder tertentu, tekan dan tahan ikon hati untuk membuka menu pilihan folder.',
                      ),
                      _FaqItem(
                        question: 'Bagaimana cara membuat folder favorit baru?',
                        answer: 'Buka menu "Favorit" di navigasi bawah, lalu klik tombol "+" di pojok kanan atas. Masukkan nama folder yang diinginkan, lalu klik "Simpan".',
                      ),
                      _FaqItem(
                        question: 'Bagaimana cara mengedit resep yang sudah dibuat?',
                        answer: 'Buka resep yang ingin diedit dari menu "Resepku", lalu buka detail resep tersebut. Di halaman detail, klik ikon edit (pensil) untuk masuk ke mode edit.',
                      ),
                      _FaqItem(
                        question: 'Bagaimana cara mengganti password?',
                        answer: 'Buka menu "Profil" → "Pengaturan" → "Ganti Password". Masukkan password lama Anda, kemudian masukkan password baru dan konfirmasinya. Klik "Simpan Password" untuk menyimpan perubahan.',
                      ),
                      _FaqItem(
                        question: 'Apakah saya bisa menghapus akun saya?',
                        answer: 'Ya, Anda dapat menghapus akun melalui "Profil" → "Pengaturan" → "Hapus Akun". Perlu diingat bahwa tindakan ini tidak dapat diurungkan dan semua data Anda akan dihapus secara permanen.',
                      ),
                      _FaqItem(
                        question: 'Bagaimana cara mengubah foto profil?',
                        answer: 'Buka menu "Profil", klik ikon edit (pensil) di pojok kanan atas header. Pada mode edit, akan muncul ikon pensil kecil di sudut foto profil Anda. Klik ikon tersebut untuk memasukkan URL foto baru.',
                      ),
                      _FaqItem(
                        question: 'Bagaimana cara mencari resep?',
                        answer: 'Pada halaman Beranda, klik kolom pencarian di bawah header. Anda dapat mengetikkan nama resep, bahan, atau kategori. Anda juga bisa menggunakan kata kunci populer yang tersedia.',
                      ),
                    ]),

                    const SizedBox(height: 20),

                    _buildSectionLabel('MASIH BUTUH BANTUAN?'),
                    const SizedBox(height: 8),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.mail_outline, size: 32, color: Color(0xFFf28a3f)),
                          const SizedBox(height: 8),
                          const Text(
                            'Hubungi Kami',
                            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Color(0xFF2b2b2b)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kirim pertanyaan atau saran ke email kami',
                            style: TextStyle(fontSize: 12, color: Colors.black.withValues(alpha: 0.5)),
                          ),
                          const SizedBox(height: 12),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Email: support@dapurrasa.id')),
                              );
                            },
                            child: Container(
                              width: double.infinity,
                              height: 44,
                              decoration: BoxDecoration(
                                color: const Color(0xFFf28a3f),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Center(
                                child: Text(
                                  'support@dapurrasa.id',
                                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: Colors.black.withValues(alpha: 0.4),
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildFaqCard(List<_FaqItem> items) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: items.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              Theme(
                data: ThemeData().copyWith(dividerColor: Colors.transparent),
                child: ExpansionTile(
                  tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  leading: Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: const Color(0xFFf28a3f).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.question_mark, size: 14, color: Color(0xFFf28a3f)),
                  ),
                  title: Text(
                    item.question,
                    style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF2b2b2b)),
                  ),
                  children: [
                    Text(
                      item.answer,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.black.withValues(alpha: 0.6),
                        height: 1.6,
                      ),
                    ),
                  ],
                ),
              ),
              if (i < items.length - 1)
                const Divider(height: 0, color: Color(0xFFf2f4f9)),
            ],
          );
        }).toList(),
      ),
    );
  }
}

class _FaqItem {
  final String question;
  final String answer;

  _FaqItem({required this.question, required this.answer});
}
