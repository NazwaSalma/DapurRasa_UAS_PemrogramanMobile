import 'package:flutter/material.dart';
import '../../data.dart';

import '../../services/api_service.dart';
import '../../models/api_recipe_model.dart';

/// Detail page bisa menampilkan Recipe (dari API) atau UserRecipe (resep user)
class DetailPage extends StatefulWidget {
  // ── Dari API (Recipe) ─────────────────────────────────────
  final String? recipeKey;
  final bool isFavorit;
  final VoidCallback onToggleFavorit;
  final Function? onLongPressFavorit;
  final VoidCallback onBack;

  // ── Dari User (UserRecipe) ────────────────────────────────
  final UserRecipe? userRecipe;

  const DetailPage({
    super.key,
    this.recipeKey,
    this.userRecipe,
    this.isFavorit = false,
    required this.onToggleFavorit,
    this.onLongPressFavorit,
    required this.onBack,
  }) : assert(recipeKey != null || userRecipe != null,
            'Either recipeKey or userRecipe must be provided');

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  Future<ApiRecipeDetail>? _apiRecipeFuture;
  late bool _isFavoritLocal;

  @override
  void initState() {
    super.initState();
    _isFavoritLocal = widget.isFavorit;
    if (widget.recipeKey != null) {
      _apiRecipeFuture = ApiService.fetchRecipeDetail(widget.recipeKey!);
    }
  }

  // ── Helpers untuk unifikasi kedua model ──────────────────
  String _getName(ApiRecipeDetail? api) => api?.title ?? widget.userRecipe!.name;
  String _getCategory(ApiRecipeDetail? api) => widget.userRecipe?.category ?? 'Resep API';
  String _getDescription(ApiRecipeDetail? api) => api?.desc ?? widget.userRecipe!.description;
  String _getImage(ApiRecipeDetail? api) => api?.thumb ?? widget.userRecipe!.imageUrl;
  String _getDuration(ApiRecipeDetail? api) => api?.times ?? '${widget.userRecipe!.duration}m';
  List<String> _getBahan(ApiRecipeDetail? api) => api?.ingredients ?? widget.userRecipe!.bahan;
  List<String> _getLangkah(ApiRecipeDetail? api) => api?.steps ?? widget.userRecipe!.langkah;
  String _getPorsi(ApiRecipeDetail? api) => api?.servings ?? '${widget.userRecipe?.porsi ?? 2} Porsi';
  String _getKesulitan(ApiRecipeDetail? api) => api?.difficulty ?? widget.userRecipe?.tingkatKesulitan ?? 'Mudah';
  bool get _isUserRecipe => widget.userRecipe != null;

  @override
  Widget build(BuildContext context) {
    if (_isUserRecipe) {
      return _buildContent(null);
    }

    return FutureBuilder<ApiRecipeDetail>(
      future: _apiRecipeFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: CircularProgressIndicator(color: Color(0xFFf28a3f))),
          );
        }
        if (snapshot.hasError) {
          return Scaffold(
            backgroundColor: Colors.white,
            body: Center(child: Text('Gagal memuat resep:\n${snapshot.error}')),
          );
        }
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: Text('Resep tidak ditemukan')));
        }
        return _buildContent(snapshot.data);
      },
    );
  }

  Widget _buildContent(ApiRecipeDetail? apiRecipe) {
    final screenHeight = MediaQuery.of(context).size.height;
    final imageHeight = screenHeight * 0.42;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── Scrollable body ───────────────────────────────────────────
          SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              children: [
                // ── Hero image (full-bleed to top) ────────────────────
                SizedBox(
                  height: imageHeight,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _getImage(apiRecipe).isNotEmpty
                          ? Image.network(
                              _getImage(apiRecipe),
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFFf2f4f9),
                                child: const Icon(Icons.restaurant,
                                    color: Colors.grey, size: 60),
                              ),
                            )
                          : Container(
                              color: const Color(0xFFf2f4f9),
                              child: const Icon(Icons.restaurant,
                                  color: Colors.grey, size: 60),
                            ),
                      // gradient overlay (bottom of image → white card)
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        height: 80,
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                              colors: [
                                Colors.white,
                                Colors.white.withValues(alpha: 0),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Content card (rounded top, overlaps image) ─────────
                Transform.translate(
                  offset: const Offset(0, -28),
                  child: Container(
                    width: double.infinity,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(28),
                        topRight: Radius.circular(28),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(20, 24, 20, 40),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Category + Favorit ───────────────────────
                          Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 5),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFfff5ec),
                                  borderRadius: BorderRadius.circular(20),
                                  border: Border.all(
                                      color: const Color(0xFFf28a3f)
                                          .withValues(alpha: 0.3)),
                                ),
                                child: Text(
                                  _getCategory(apiRecipe),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFFf28a3f),
                                  ),
                                ),
                              ),
                              const Spacer(),
                              if (!_isUserRecipe)
                                GestureDetector(
                                  onTap: () {
                                    widget.onToggleFavorit();
                                    setState(() {
                                      _isFavoritLocal = !_isFavoritLocal;
                                    });
                                  },
                                  onLongPress: widget.onLongPressFavorit == null ? null : () async {
                                    final dynamic result = await widget.onLongPressFavorit!();
                                    if (result is bool && mounted) {
                                      setState(() {
                                        _isFavoritLocal = result;
                                      });
                                    }
                                  },
                                  child: Container(
                                    width: 36,
                                    height: 36,
                                    decoration: BoxDecoration(
                                      color: _isFavoritLocal
                                          ? const Color(0xFFfff0e6)
                                          : const Color(0xFFF5F5F5),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _isFavoritLocal
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      size: 18,
                                      color: _isFavoritLocal
                                          ? const Color(0xFFf28a3f)
                                          : const Color(0xFF9b9b9b),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                          const SizedBox(height: 12),

                          // ── Name ─────────────────────────────────────
                          Text(
                            _getName(apiRecipe),
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              color: Color(0xFF1a1a1a),
                              letterSpacing: 0.2,
                              height: 1.3,
                            ),
                          ),
                          const SizedBox(height: 14),

                          // ── Stats cards ───────────────────────────────
                          _buildStatsRow(apiRecipe),
                          const SizedBox(height: 18),

                          // ── Description ───────────────────────────────
                          if (_getDescription(apiRecipe).isNotEmpty) ...[
                            Text(
                              _getDescription(apiRecipe),
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.black.withValues(alpha: 0.55),
                                height: 1.65,
                              ),
                            ),
                            const SizedBox(height: 22),
                          ],

                          // ── Bahan card ────────────────────────────────
                          if (_getBahan(apiRecipe).isNotEmpty) ...[
                            _buildSectionCard(
                              icon: Icons.shopping_basket_outlined,
                              iconColor: const Color(0xFF2b8905),
                              title: 'Bahan-bahan',
                              child: Column(
                                children: _getBahan(apiRecipe).asMap().entries.map((e) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 7,
                                          height: 7,
                                          margin: const EdgeInsets.only(
                                              top: 5, right: 10),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFf28a3f),
                                            shape: BoxShape.circle,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            e.value,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF3a3a3a),
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],

                          // ── Cara Membuat card ─────────────────────────
                          if (_getLangkah(apiRecipe).isNotEmpty) ...[
                            _buildSectionCard(
                              icon: Icons.format_list_numbered,
                              iconColor: const Color(0xFF2b8905),
                              title: 'Cara Membuat',
                              child: Column(
                                children: _getLangkah(apiRecipe).asMap().entries.map((e) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 14),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          width: 26,
                                          height: 26,
                                          margin: const EdgeInsets.only(
                                              right: 12, top: 1),
                                          decoration: const BoxDecoration(
                                            color: Color(0xFF2b8905),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Center(
                                            child: Text(
                                              '${e.key + 1}',
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 11,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            e.value,
                                            style: const TextStyle(
                                              fontSize: 13,
                                              color: Color(0xFF3a3a3a),
                                              height: 1.6,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                            const SizedBox(height: 28),
                          ],

                          // ── Favorit button (only for API recipes) ─────
                          if (!_isUserRecipe)
                            GestureDetector(
                              onTap: widget.onToggleFavorit,
                              child: Container(
                                width: double.infinity,
                                height: 52,
                                decoration: BoxDecoration(
                                  color: widget.isFavorit
                                      ? const Color(0xFFe07030)
                                      : const Color(0xFFf28a3f),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFFf28a3f)
                                          .withValues(alpha: 0.35),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      widget.isFavorit
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      size: 18,
                                      color: Colors.white,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      widget.isFavorit
                                          ? 'Hapus dari Favorit'
                                          : 'Tambahkan ke Favorit',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ── Floating back button (always on top) ────────────
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  _buildFloatingButton(
                    onTap: widget.onBack,
                    child: const Icon(Icons.arrow_back,
                        size: 20, color: Color(0xFF1a1a1a)),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ── Stats Row ─────────────────────────────────────────────────────────────

  Widget _buildStatsRow(ApiRecipeDetail? apiRecipe) {
    return Row(
      children: [
        _buildStatCard(
          icon: Icons.access_time_outlined,
          value: _getDuration(apiRecipe),
          label: 'Waktu',
          color: const Color(0xFF2b8905),
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          icon: Icons.people_outline,
          value: _getPorsi(apiRecipe),
          label: 'Porsi',
          color: const Color(0xFFf28a3f),
        ),
        const SizedBox(width: 10),
        _buildStatCard(
          icon: Icons.bar_chart,
          value: _getKesulitan(apiRecipe),
          label: 'Kesulitan',
          color: _getKesulitanColor(_getKesulitan(apiRecipe)),
        ),
      ],
    );
  }

  Color _getKesulitanColor(String kesulitan) {
    if (kesulitan == 'Sedang' || kesulitan == 'Menengah') return const Color(0xFFf5a623); // Kuning/Oranye
    if (kesulitan == 'Sulit') return const Color(0xFFe05a2b); // Merah
    return const Color(0xFF2b8905); // Hijau untuk Mudah
  }

  Widget _buildStatCard({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(height: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 9,
                color: Colors.black.withValues(alpha: 0.45),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Section Card ──────────────────────────────────────────────────────────

  Widget _buildSectionCard({
    required IconData icon,
    required Color iconColor,
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8EF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFf0e8d8)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: iconColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 17, color: iconColor),
              ),
              const SizedBox(width: 10),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF1a1a1a),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1, color: Color(0xFFf0e8d8)),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  // ── Floating button ───────────────────────────────────────────────────────

  Widget _buildFloatingButton({
    required VoidCallback onTap,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
