import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:convert';
import '../../data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/custom_header.dart';
import '../../models/api_recipe_model.dart';

class ProfilPage extends StatefulWidget {
  final List<ApiRecipe> favoriteRecipes;
  final String username;
  final String email;
  final String? photoUrl;
  final void Function(String page) onNavigate;
  final String activePage;
  final VoidCallback onLogout;
  final VoidCallback onGoToPengaturan;
  final VoidCallback onGoToBantuan;
  final void Function(String nama, String email, String? photoUrl) onUpdateProfile;

  const ProfilPage({
    super.key,
    required this.favoriteRecipes,
    required this.username,
    required this.email,
    this.photoUrl,
    required this.onNavigate,
    required this.activePage,
    required this.onLogout,
    required this.onGoToPengaturan,
    required this.onGoToBantuan,
    required this.onUpdateProfile,
  });

  @override
  State<ProfilPage> createState() => _ProfilPageState();
}

class _ProfilPageState extends State<ProfilPage> {
  bool editMode = false;
  int _currentRating = 0;
  bool _hasRated = false;

  late String nama;
  late String email;
  String? photoUrl;

  late final TextEditingController namaController;
  late final TextEditingController emailController;

  @override
  void initState() {
    super.initState();
    nama = widget.username;
    email = widget.email;
    photoUrl = widget.photoUrl;
    namaController = TextEditingController(text: nama);
    emailController = TextEditingController(text: email);
  }

  @override
  void didUpdateWidget(covariant ProfilPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.username != widget.username) {
      nama = widget.username;
      namaController.text = nama;
    }
    if (oldWidget.email != widget.email) {
      email = widget.email;
      emailController.text = email;
    }
    if (oldWidget.photoUrl != widget.photoUrl) {
      photoUrl = widget.photoUrl;
    }
  }

  @override
  void dispose() {
    namaController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void toggleEditMode() {
    setState(() {
      if (editMode) {
        nama = namaController.text;
        email = emailController.text;
        widget.onUpdateProfile(nama, email, photoUrl);
      } else {
        namaController.text = nama;
        emailController.text = email;
      }
      editMode = !editMode;
    });
  }

  @override
  Widget build(BuildContext context) {
    final totalFavorit = widget.favoriteRecipes.length;
    final totalResep = "1000+"; // Representasi mendekati maksimal dari API

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      bottomNavigationBar: BottomNav(
        active: widget.activePage,
        onNavigate: widget.onNavigate,
      ),
      body: SafeArea(
        child: Column(
          children: [
            CustomHeader(
              title: 'Profil',
              subtitle: 'Pengaturan akun',
              trailing: GestureDetector(
                onTap: toggleEditMode,
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    editMode ? Icons.check : Icons.edit,
                    size: 17,
                    color: Colors.white,
                  ),
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  children: [
                    _buildProfileCard(),

                    const SizedBox(height: 16),

                    Row(
                      children: [
                        Expanded(
                          child: _StatCard(
                            value: totalResep,
                            label: 'Total Resep',
                            color: const Color(0xFF2b8905),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            value: totalFavorit.toString(),
                            label: 'Favorit',
                            color: const Color(0xFFf28a3f),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _StatCard(
                            value: CATEGORIES.length.toString(),
                            label: 'Kategori',
                            color: const Color(0xFF9b9b9b),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    _buildFavoritePreview(),

                    const SizedBox(height: 16),

                    _buildMenu(),

                    const SizedBox(height: 16),

                    _buildRatingCard(),

                    const SizedBox(height: 16),

                    _buildLogoutButton(),

                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildProfileCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              // Photo with edit pencil
              Stack(
                children: [
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      color: const Color(0xFF2b8905),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.15),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                      image: photoUrl != null
                          ? DecorationImage(
                              image: NetworkImage(photoUrl!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: photoUrl == null
                        ? const Icon(Icons.person, size: 32, color: Colors.white)
                        : null,
                  ),
                    if (editMode)
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickImage,
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: const Color(0xFFf28a3f),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Icon(Icons.edit, size: 12, color: Colors.white),
                          ),
                        ),
                      ),
                ],
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (editMode)
                      TextField(
                        controller: namaController,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2b2b2b),
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.only(bottom: 4),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF2b8905)),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFF2b8905)),
                          ),
                        ),
                      )
                    else
                      Text(
                        nama,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFF2b2b2b),
                        ),
                      ),

                    const SizedBox(height: 4),

                    if (editMode)
                      TextField(
                        controller: emailController,
                        keyboardType: TextInputType.emailAddress,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF72706d),
                        ),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.only(bottom: 4),
                          enabledBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFd9d9d9)),
                          ),
                          focusedBorder: UnderlineInputBorder(
                            borderSide: BorderSide(color: Color(0xFFd9d9d9)),
                          ),
                        ),
                      )
                    else
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF72706d),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          if (editMode) ...[
            const SizedBox(height: 16),
            GestureDetector(
              onTap: toggleEditMode,
              child: Container(
                width: double.infinity,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFF2b8905),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(
                  child: Text(
                    'Simpan Perubahan',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final pickedFile = await picker.pickImage(source: ImageSource.gallery);
      
      if (pickedFile != null) {
        final bytes = await pickedFile.readAsBytes();
        final base64String = base64Encode(bytes);
        final mimeType = pickedFile.mimeType ?? 'image/jpeg';
        final dataUrl = 'data:$mimeType;base64,$base64String';
        
        setState(() {
          photoUrl = dataUrl;
        });
      }
    } catch (e) {
      debugPrint("Gagal memilih gambar: $e");
    }
  }

  Widget _buildFavoritePreview() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: Column(
        children: [
          Row(
            children: [
              const Icon(Icons.favorite, size: 18, color: Color(0xFFf28a3f)),
              const SizedBox(width: 8),
              const Expanded(
                child: Text(
                  'Resep Favorit',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF2b2b2b),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () => widget.onNavigate('favorit'),
                child: const Text(
                  'Lihat Semua',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF2b8905),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.favoriteRecipes.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text(
                'Belum ada resep favorit',
                style: TextStyle(fontSize: 12, color: Color(0xFF9b9b9b)),
              ),
            )
          else
            SizedBox(
              height: 88,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: widget.favoriteRecipes
                    .take(4)
                    .map<Widget>(
                      (r) => Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: SizedBox(
                          width: 80,
                          child: Column(
                            children: [
                              Container(
                                width: 80,
                                height: 58,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFf2f4f9),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.network(
                                  r.thumb,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return const Center(
                                      child: Icon(Icons.image, color: Colors.grey, size: 20),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                r.title,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF605a5a),
                                  height: 1.2,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMenu() {
    final menuItems = [
      _MenuItem(
        icon: Icons.settings_outlined,
        label: 'Pengaturan',
        color: const Color(0xFF2b8905),
        onTap: widget.onGoToPengaturan,
      ),
      _MenuItem(
        icon: Icons.help_outline,
        label: 'Bantuan & FAQ',
        color: const Color(0xFF9b9b9b),
        onTap: widget.onGoToBantuan,
      ),
    ];

    return Container(
      width: double.infinity,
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
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: menuItems.asMap().entries.map((entry) {
          final i = entry.key;
          final item = entry.value;
          return Column(
            children: [
              GestureDetector(
                onTap: item.onTap,
                behavior: HitTestBehavior.opaque,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
                  child: Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: item.color.withValues(alpha: 0.13),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(item.icon, size: 18, color: item.color),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.label,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Color(0xFF2b2b2b),
                          ),
                        ),
                      ),
                      const Icon(Icons.chevron_right, size: 18, color: Color(0xFF9b9b9b)),
                    ],
                  ),
                ),
              ),
              if (i < menuItems.length - 1)
                const Divider(height: 0, color: Color(0xFFf2f4f9)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRatingCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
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
      child: Column(
        children: [
          const Row(
            children: [
              Icon(Icons.star, size: 18, color: Color(0xFFf28a3f)),
              SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Beri Penilaian Aplikasi',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    color: Color(0xFF2b2b2b),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (_hasRated)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Text(
                'Terima kasih atas penilaian Anda! 💚',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2b8905),
                ),
              ),
            )
          else ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                5,
                (index) => GestureDetector(
                  onTap: () {
                    setState(() {
                      _currentRating = index + 1;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Icon(
                      index < _currentRating ? Icons.star : Icons.star_border,
                      size: 32,
                      color: const Color(0xFFf28a3f),
                    ),
                  ),
                ),
              ),
            ),
            if (_currentRating > 0) ...[
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () {
                  setState(() {
                    _hasRated = true;
                  });
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Penilaian berhasil dikirim!'),
                      backgroundColor: Color(0xFF2b8905),
                    ),
                  );
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF2b8905),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Center(
                    child: Text(
                      'Kirim Penilaian',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  Widget _buildLogoutButton() {
    return GestureDetector(
      onTap: widget.onLogout,
      child: Container(
        width: double.infinity,
        height: 50,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFff1414), width: 2),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.logout, size: 18, color: Color(0xFFff1414)),
            SizedBox(width: 8),
            Text(
              'Keluar',
              style: TextStyle(
                color: Color(0xFFff1414),
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String value;
  final String label;
  final Color color;

  const _StatCard({
    required this.value,
    required this.label,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 78,
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 22,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFF72706d),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuItem {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  _MenuItem({required this.icon, required this.label, required this.color, required this.onTap});
}
