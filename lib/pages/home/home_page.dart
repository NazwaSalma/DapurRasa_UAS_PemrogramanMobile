import 'dart:async';
import 'package:flutter/material.dart';
import '../../data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/custom_header.dart';
import '../search/search_overlay.dart';
import '../../models/api_recipe_model.dart';
import '../../services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../services/notification_service.dart';
import 'notification_sheet.dart';

class HomePage extends StatefulWidget {
  final List<String> favorites;
  final void Function(ApiRecipe recipe) onToggleFavorit;
  final void Function(ApiRecipe recipe)? onLongPressFavorit;
  final void Function(ApiRecipe recipe) onSelectRecipe;
  final void Function(String page) onNavigate;
  final String activePage;
  final String username;
  final String? photoUrl;

  const HomePage({
    super.key,
    required this.favorites,
    required this.onToggleFavorit,
    this.onLongPressFavorit,
    required this.onSelectRecipe,
    required this.onNavigate,
    required this.activePage,
    required this.username,
    this.photoUrl,
  });

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final PageController _bannerController = PageController();
  int _currentBanner = 0;
  Timer? _bannerTimer;

  late Future<List<ApiRecipe>> _popularFuture;
  late Future<List<ApiRecipe>> _latestFuture;

  @override
  void initState() {
    super.initState();
    _popularFuture = _fetchPopular();
    _latestFuture = _fetchLatest();
    _startBannerTimer();
  }

  Future<List<ApiRecipe>> _fetchPopular() async {
    final list = await ApiService.fetchRecipes();
    // Simulate popular by taking the first few
    return list.take(5).toList();
  }

  Future<List<ApiRecipe>> _fetchLatest() async {
    final list = await ApiService.fetchRecipes();
    return list;
  }

  void _startBannerTimer() {
    _bannerTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!mounted) return;
      if (_bannerController.hasClients) {
        final next = (_currentBanner + 1) % 4;
        _bannerController.animateToPage(
          next,
          duration: const Duration(milliseconds: 400),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    super.dispose();
  }

  void _openSearch() {
    Navigator.push(
      context,
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            SearchOverlay(
          favorites: widget.favorites,
          onToggleFavorit: widget.onToggleFavorit,
          onLongPressFavorit: widget.onLongPressFavorit,
          onSelectRecipe: widget.onSelectRecipe,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 200),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      bottomNavigationBar: BottomNav(
        active: widget.activePage,
        onNavigate: widget.onNavigate,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(),
              _buildSearchBar(),
              const SizedBox(height: 16),
              _buildFeaturedBanner(),
              const SizedBox(height: 24),
              _buildSectionPopular(),
              const SizedBox(height: 24),
              _buildSectionLatest(),
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }

  // ─── Header ─────────────────────────────────────────────────────────────────

  Widget _buildHeader() {
    return CustomHeader(
      title: '${widget.username}!',
      subtitle: 'Selamat datang kembali 👋',
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          GestureDetector(
            onTap: () {
              final uid = FirebaseAuth.instance.currentUser?.uid;
              if (uid != null) {
                showModalBottomSheet(
                  context: context,
                  backgroundColor: Colors.transparent,
                  isScrollControlled: true,
                  builder: (ctx) => NotificationSheet(currentUserId: uid),
                );
              }
            },
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.2),
                shape: BoxShape.circle,
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  const Icon(
                    Icons.notifications_outlined,
                    size: 20,
                    color: Colors.white,
                  ),
                  ValueListenableBuilder(
                    valueListenable: NotificationService().notifications,
                    builder: (context, notifs, child) {
                      final unreadCount = NotificationService().unreadCount;
                      if (unreadCount == 0) return const SizedBox.shrink();
                      return Positioned(
                        top: 10,
                        right: 10,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              image: (widget.photoUrl != null && widget.photoUrl!.isNotEmpty)
                  ? DecorationImage(
                      image: NetworkImage(widget.photoUrl!),
                      fit: BoxFit.cover,
                    )
                  : null,
            ),
            child: (widget.photoUrl == null || widget.photoUrl!.isEmpty)
                ? Center(
                    child: Text(
                      widget.username.isNotEmpty
                          ? widget.username[0].toUpperCase()
                          : 'U',
                      style: const TextStyle(
                        color: Color(0xFF2b8905),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  // ─── Search Bar ─────────────────────────────────────────────────────────────

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: GestureDetector(
        onTap: _openSearch,
        child: Container(
          height: 48,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 10,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              const SizedBox(width: 14),
              Icon(
                Icons.search,
                size: 20,
                color: Colors.black.withValues(alpha: 0.4),
              ),
              const SizedBox(width: 10),
              Text(
                'Cari resep, kategori...',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black.withValues(alpha: 0.4),
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  // ─── Featured Banner ─────────────────────────────────────────────────────────

  Widget _buildFeaturedBanner() {
    return FutureBuilder<List<ApiRecipe>>(
      future: _popularFuture,
      builder: (context, snapshot) {
        if (!snapshot.hasData || snapshot.data!.isEmpty) return const SizedBox(height: 175);
        
        final featuredRecipes = snapshot.data!.take(4).toList();

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(
                  height: 175,
                  child: PageView.builder(
                    controller: _bannerController,
                    itemCount: featuredRecipes.length,
                    onPageChanged: (i) => setState(() => _currentBanner = i),
                    itemBuilder: (context, index) {
                      final recipe = featuredRecipes[index];
                      return GestureDetector(
                        onTap: () => widget.onSelectRecipe(recipe),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(
                              recipe.thumb,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                color: const Color(0xFF2b8905),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    Colors.transparent,
                                    Colors.black.withValues(alpha: 0.7),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              left: 16,
                              bottom: 16,
                              right: 16,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFf28a3f),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Text(
                                      'Pilihan Editor',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    recipe.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w800,
                                      letterSpacing: 0.3,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    'Waktu: ${recipe.times} • ${recipe.portion}',
                                    style: TextStyle(
                                      color: Colors.white.withValues(alpha: 0.85),
                                      fontSize: 11,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                featuredRecipes.length,
                (index) => AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  height: 4,
                  width: _currentBanner == index ? 14 : 4,
                  decoration: BoxDecoration(
                    color: _currentBanner == index
                        ? const Color(0xFFf28a3f)
                        : const Color(0xFFd9d9d9),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  // ─── Section Header ───────────────────────────────────────────────────────

  Widget _buildSectionHeader(
      String title, String emoji, VoidCallback? onLihatSemua) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Text(
            emoji,
            style: const TextStyle(fontSize: 18),
          ),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1a1a1a),
              letterSpacing: 0.2,
            ),
          ),
          const Spacer(),
          if (onLihatSemua != null)
            GestureDetector(
              onTap: onLihatSemua,
              child: const Text(
                'Lihat Semua',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFFf28a3f),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ─── Resep Populer ────────────────────────────────────────────────────────

  Widget _buildSectionPopular() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Resep Populer',
          '🔥',
          () => widget.onNavigate('kategori'),
        ),
        const SizedBox(height: 14),
        FutureBuilder<List<ApiRecipe>>(
          future: _popularFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return SizedBox(
                height: 210,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: 4,
                  itemBuilder: (_, __) => _buildSkeletonCard(),
                ),
              );
            }
            final recipes = snapshot.data ?? [];
            return SizedBox(
              height: 210,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: recipes.length,
                itemBuilder: (context, index) {
                  return _buildPopularCard(recipes[index]);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildPopularCard(ApiRecipe recipe) {
    final isFav = widget.favorites.contains(recipe.key);
    return GestureDetector(
      onTap: () => widget.onSelectRecipe(recipe),
      child: Container(
        width: 155,
        margin: const EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image + category badge
            SizedBox(
              height: 120,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    recipe.thumb,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFf2f4f9),
                      child: const Icon(Icons.restaurant,
                          color: Colors.grey, size: 32),
                    ),
                  ),
                  if (recipe.difficulty.isNotEmpty)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: const Color(0xFFf28a3f),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          recipe.difficulty,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => widget.onToggleFavorit(recipe),
                      onLongPress: () => widget.onLongPressFavorit?.call(recipe),
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          size: 13,
                          color: isFav
                              ? const Color(0xFFf28a3f)
                              : const Color(0xFF9b9b9b),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1a1a1a),
                      height: 1.3,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(
                        Icons.access_time_outlined,
                        size: 12,
                        color: Colors.black.withValues(alpha: 0.4),
                      ),
                      const SizedBox(width: 3),
                      Text(
                        recipe.times,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.black.withValues(alpha: 0.5),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Resep Terbaru ────────────────────────────────────────────────────────

  Widget _buildSectionLatest() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          'Resep Terbaru',
          '✨',
          () => widget.onNavigate('kategori'),
        ),
        const SizedBox(height: 14),
        FutureBuilder<List<ApiRecipe>>(
          future: _latestFuture,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: 4,
                  gridDelegate:
                      const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 0.8,
                  ),
                  itemBuilder: (_, __) =>
                      _buildSkeletonCard(height: double.infinity),
                ),
              );
            }
            final recipes = snapshot.data ?? [];
            return Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: recipes.length,
                gridDelegate:
                    const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 0.78,
                ),
                itemBuilder: (context, index) {
                  return _buildLatestCard(recipes[index]);
                },
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLatestCard(ApiRecipe recipe) {
    final isFav = widget.favorites.contains(recipe.key);
    return GestureDetector(
      onTap: () => widget.onSelectRecipe(recipe),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 14,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            Expanded(
              flex: 6,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    recipe.thumb,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: const Color(0xFFf2f4f9),
                      child: const Icon(Icons.restaurant,
                          color: Colors.grey, size: 32),
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => widget.onToggleFavorit(recipe),
                      onLongPress: () => widget.onLongPressFavorit?.call(recipe),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.92),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          isFav ? Icons.favorite : Icons.favorite_border,
                          size: 14,
                          color: isFav
                              ? const Color(0xFFf28a3f)
                              : const Color(0xFF9b9b9b),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      recipe.difficulty,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFFf28a3f),
                        letterSpacing: 0.3,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      recipe.title,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: Color(0xFF1a1a1a),
                        height: 1.3,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(
                          Icons.access_time_outlined,
                          size: 11,
                          color: Colors.black.withValues(alpha: 0.4),
                        ),
                        const SizedBox(width: 2),
                        Text(
                          recipe.times,
                          style: TextStyle(
                            fontSize: 10,
                            color: Colors.black.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Skeleton Loading ─────────────────────────────────────────────────────

  Widget _buildSkeletonCard({double height = 210}) {
    return Container(
      width: 155,
      height: height == double.infinity ? null : height,
      margin: const EdgeInsets.only(right: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          Expanded(
            flex: 6,
            child: Container(
              decoration: const BoxDecoration(
                color: Color(0xFFf0f0f0),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(14),
                  topRight: Radius.circular(14),
                ),
              ),
            ),
          ),
          Expanded(
            flex: 4,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                      height: 10,
                      width: double.infinity,
                      color: const Color(0xFFf0f0f0)),
                  const SizedBox(height: 6),
                  Container(
                      height: 10,
                      width: 80,
                      color: const Color(0xFFf0f0f0)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
