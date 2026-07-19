import 'package:flutter/material.dart';

class PengaturanPage extends StatefulWidget {
  final String currentPassword;
  final VoidCallback onBack;
  final void Function(String newPassword) onChangePassword;
  final VoidCallback onDeleteAccount;

  const PengaturanPage({
    super.key,
    required this.currentPassword,
    required this.onBack,
    required this.onChangePassword,
    required this.onDeleteAccount,
  });

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  bool pushNotif = true;
  bool emailNotif = false;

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
                    onPressed: widget.onBack,
                    icon: const Icon(Icons.arrow_back, color: Color(0xFF2b2b2b)),
                  ),
                  const Text(
                    'Pengaturan',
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
                    // ── NOTIFIKASI ──
                    _buildSectionLabel('NOTIFIKASI'),
                    const SizedBox(height: 8),
                    _buildCard([
                      _buildToggleTile(
                        icon: Icons.notifications_outlined,
                        iconColor: const Color(0xFFf28a3f),
                        title: 'Push Notifikasi',
                        subtitle: 'Terima notifikasi resep baru',
                        value: pushNotif,
                        onChanged: (v) => setState(() => pushNotif = v),
                      ),
                      const Divider(height: 0, color: Color(0xFFf2f4f9)),
                      _buildToggleTile(
                        icon: Icons.email_outlined,
                        iconColor: const Color(0xFFf28a3f),
                        title: 'Email Notifikasi',
                        subtitle: 'Terima update via email',
                        value: emailNotif,
                        onChanged: (v) => setState(() => emailNotif = v),
                      ),
                    ]),

                    const SizedBox(height: 20),

                    // ── TAMPILAN ──
                    _buildSectionLabel('TAMPILAN'),
                    const SizedBox(height: 8),
                    _buildCard([
                      _buildNavTile(
                        icon: Icons.language,
                        iconColor: const Color(0xFF2b8905),
                        title: 'Bahasa',
                        trailing: const Text(
                          'Bahasa Indonesia',
                          style: TextStyle(fontSize: 12, color: Color(0xFF9b9b9b)),
                        ),
                        onTap: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Saat ini hanya mendukung Bahasa Indonesia')),
                          );
                        },
                      ),
                    ]),

                    const SizedBox(height: 20),

                    // ── TENTANG ──
                    _buildSectionLabel('TENTANG'),
                    const SizedBox(height: 8),
                    _buildCard([
                      _buildNavTile(
                        icon: Icons.shield_outlined,
                        iconColor: const Color(0xFFf28a3f),
                        title: 'Kebijakan Privasi',
                        onTap: () => _showInfoPage(context, 'Kebijakan Privasi', _kebijakanPrivasi),
                      ),
                      const Divider(height: 0, color: Color(0xFFf2f4f9)),
                      _buildNavTile(
                        icon: Icons.description_outlined,
                        iconColor: const Color(0xFF7A5CFF),
                        title: 'Syarat & Ketentuan',
                        onTap: () => _showInfoPage(context, 'Syarat & Ketentuan', _syaratKetentuan),
                      ),
                    ]),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Versi Aplikasi',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.black.withValues(alpha: 0.5),
                            ),
                          ),
                          const Text(
                            '1.0.0',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFFf28a3f),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ── AKUN ──
                    _buildSectionLabel('AKUN'),
                    const SizedBox(height: 8),
                    _buildCard([
                      _buildNavTile(
                        icon: Icons.lock_outline,
                        iconColor: const Color(0xFFf28a3f),
                        title: 'Ganti Password',
                        onTap: () => _showChangePasswordFlow(context),
                      ),
                      const Divider(height: 0, color: Color(0xFFf2f4f9)),
                      _buildNavTile(
                        icon: Icons.delete_outline,
                        iconColor: const Color(0xFFEF5350),
                        title: 'Hapus Akun',
                        subtitle: 'Tindakan ini tidak dapat diurungkan',
                        onTap: () => _showDeleteAccountFlow(context),
                      ),
                    ]),

                    const SizedBox(height: 24),

                    Center(
                      child: Text(
                        'DapurRasa v1.0.0 · © 2024 DapurRasa',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black.withValues(alpha: 0.35),
                        ),
                      ),
                    ),

                    const SizedBox(height: 12),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Helpers ──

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

  Widget _buildCard(List<Widget> children) {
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
      child: Column(children: children),
    );
  }

  Widget _buildToggleTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 18, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF2b2b2b))),
                if (subtitle != null)
                  Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.black.withValues(alpha: 0.4))),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: const Color(0xFFf28a3f),
          ),
        ],
      ),
    );
  }

  Widget _buildNavTile({
    required IconData icon,
    required Color iconColor,
    required String title,
    String? subtitle,
    Widget? trailing,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Color(0xFF2b2b2b))),
                  if (subtitle != null)
                    Text(subtitle, style: TextStyle(fontSize: 11, color: Colors.black.withValues(alpha: 0.4))),
                ],
              ),
            ),
            trailing ?? const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9b9b9b)),
          ],
        ),
      ),
    );
  }

  // ── Change Password Flow ──

  void _showChangePasswordFlow(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Ganti Password', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: const Text(
          'Kami akan mengirimkan tautan (magic link) untuk mengatur ulang password ke email Anda. Lanjutkan?',
          style: TextStyle(fontSize: 13),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dCtx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF9b9b9b))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dCtx);
              widget.onChangePassword('');
              
              showDialog(
                context: ctx,
                builder: (succCtx) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 60, height: 60,
                        decoration: const BoxDecoration(color: Color(0xFFE8F5E9), shape: BoxShape.circle),
                        child: const Icon(Icons.check, color: Color(0xFF2b8905), size: 32),
                      ),
                      const SizedBox(height: 16),
                      const Text('Terkirim!', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const SizedBox(height: 4),
                      const Text(
                        'Silakan periksa kotak masuk atau folder spam email Anda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 13, color: Color(0xFF72706d)),
                      ),
                    ],
                  ),
                  actions: [
                    Center(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(succCtx),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2b8905),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: const Text('OK', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFf28a3f),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Kirim', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  // ── Delete Account Flow ──

  void _showDeleteAccountFlow(BuildContext ctx) {
    showDialog(
      context: ctx,
      builder: (dCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 60, height: 60,
              decoration: const BoxDecoration(color: Color(0xFFFFEBEE), shape: BoxShape.circle),
              child: const Icon(Icons.warning_amber_rounded, color: Color(0xFFEF5350), size: 32),
            ),
            const SizedBox(height: 16),
            const Text('Hapus Akun?', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 8),
            const Text(
              'Tindakan ini tidak dapat diurungkan. Semua data Anda akan dihapus secara permanen.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Color(0xFF72706d), height: 1.5),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(dCtx),
                  child: const Text('Batal', style: TextStyle(color: Color(0xFF9b9b9b), fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(dCtx);
                    widget.onDeleteAccount();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFEF5350),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  ),
                  child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ── Info Pages ──

  void _showInfoPage(BuildContext ctx, String title, String content) {
    Navigator.push(
      ctx,
      MaterialPageRoute(
        builder: (_) => Scaffold(
          backgroundColor: const Color(0xFFFFF8EF),
          appBar: AppBar(
            title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF2b2b2b),
            elevation: 0.5,
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                content,
                style: const TextStyle(fontSize: 13, color: Color(0xFF3a3a3a), height: 1.7),
              ),
            ),
          ),
        ),
      ),
    );
  }

  static const _kebijakanPrivasi = '''
Kebijakan Privasi DapurRasa

Terakhir diperbarui: 1 Januari 2024

1. Informasi yang Kami Kumpulkan
Kami mengumpulkan informasi yang Anda berikan secara langsung kepada kami, seperti nama, alamat email, dan data profil lainnya saat Anda membuat akun.

2. Penggunaan Informasi
Informasi yang kami kumpulkan digunakan untuk:
- Menyediakan dan memelihara layanan kami
- Mempersonalisasi pengalaman Anda
- Mengirim notifikasi terkait resep dan pembaruan

3. Penyimpanan Data
Data Anda disimpan dengan aman menggunakan enkripsi standar industri. Kami tidak menjual data pribadi Anda kepada pihak ketiga.

4. Hak Anda
Anda memiliki hak untuk:
- Mengakses data pribadi Anda
- Memperbarui atau mengoreksi data Anda
- Menghapus akun dan data Anda

5. Hubungi Kami
Jika Anda memiliki pertanyaan tentang kebijakan privasi ini, silakan hubungi kami di support@dapurrasa.id.
''';

  static const _syaratKetentuan = '''
Syarat & Ketentuan DapurRasa

Terakhir diperbarui: 1 Januari 2024

1. Penerimaan Syarat
Dengan menggunakan aplikasi DapurRasa, Anda menyetujui syarat dan ketentuan yang berlaku.

2. Akun Pengguna
- Anda bertanggung jawab atas keamanan akun Anda
- Username dan password minimal 6 karakter
- Satu email hanya dapat digunakan untuk satu akun

3. Konten Pengguna
- Resep yang Anda buat adalah milik Anda
- Anda tidak diperkenankan mengunggah konten yang melanggar hukum
- Kami berhak menghapus konten yang melanggar ketentuan

4. Penggunaan Layanan
- Layanan ini disediakan "sebagaimana adanya"
- Kami tidak menjamin ketersediaan layanan 24/7
- Kami berhak memodifikasi atau menghentikan layanan

5. Batasan Tanggung Jawab
DapurRasa tidak bertanggung jawab atas kerugian yang timbul dari penggunaan aplikasi ini.

6. Perubahan Syarat
Kami berhak mengubah syarat ini sewaktu-waktu. Perubahan akan diinformasikan melalui aplikasi.
''';
}
