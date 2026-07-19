import 'package:flutter/material.dart';
import '../../data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/custom_header.dart';
import 'add_edit_recipe_page.dart';
import 'detail_page.dart';

class ResepkuPage extends StatefulWidget {
  final List<UserRecipe> userRecipes;
  final void Function(UserRecipe recipe) onAdd;
  final void Function(UserRecipe recipe) onEdit;
  final void Function(String id) onDelete;
  final void Function(String page) onNavigate;
  final String activePage;

  const ResepkuPage({
    super.key,
    required this.userRecipes,
    required this.onAdd,
    required this.onEdit,
    required this.onDelete,
    required this.onNavigate,
    required this.activePage,
  });

  @override
  State<ResepkuPage> createState() => _ResepkuPageState();
}

class _ResepkuPageState extends State<ResepkuPage> {
  String _activeTab = 'semua'; // 'semua' | 'published' | 'draft' | 'list'
  String? _activePlaylistCategory;

  List<UserRecipe> get _filteredRecipes {
    if (_activeTab == 'draft') {
      return widget.userRecipes.where((r) => r.status == 'draft').toList();
    } else if (_activeTab == 'published') {
      return widget.userRecipes.where((r) => r.status == 'published').toList();
    } else if (_activeTab == 'list' && _activePlaylistCategory != null) {
      return widget.userRecipes.where((r) => r.category == _activePlaylistCategory).toList();
    }
    return widget.userRecipes;
  }

  void _openAdd() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditRecipePage(
          onSave: (recipe) => widget.onAdd(recipe),
        ),
      ),
    );
  }

  void _openEdit(UserRecipe recipe) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditRecipePage(
          recipe: recipe,
          onSave: (updated) => widget.onEdit(updated),
        ),
      ),
    );
  }

  void _openDetail(UserRecipe recipe) {
    if (recipe.status != 'published') return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPage(
          userRecipe: recipe,
          onToggleFavorit: () {},
          onBack: () => Navigator.pop(context),
        ),
      ),
    );
  }

  void _confirmDelete(UserRecipe recipe) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text(
          'Hapus Resep?',
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
        ),
        content: Text(
          'Resep "${recipe.name}" akan dihapus secara permanen.',
          style: const TextStyle(
            fontSize: 13,
            height: 1.5,
            color: Color(0xFF72706d),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text(
              'Batal',
              style: TextStyle(color: Color(0xFF9b9b9b)),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDelete(recipe.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFff4444),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              'Hapus',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _filteredRecipes;

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      bottomNavigationBar: BottomNav(
        active: widget.activePage,
        onNavigate: widget.onNavigate,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openAdd,
        backgroundColor: const Color(0xFFf28a3f),
        elevation: 4,
        shape: const CircleBorder(),
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Header ─────────────────────────────────────────────────
          CustomHeader(
            title: 'Resep Saya',
            subtitle: 'Karya masakanmu',
            leading: _activeTab == 'list' && _activePlaylistCategory != null
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _activePlaylistCategory = null;
                      });
                    },
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                  )
                : null,
          ),

          // ── Tab Filter ─────────────────────────────────────────────
          if (_activePlaylistCategory == null)
            Container(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: [
                    _buildTab('semua', 'Semua'),
                    const SizedBox(width: 10),
                    _buildTab('published', 'Dipublikasi'),
                    const SizedBox(width: 10),
                    _buildTab('draft', 'Draft'),
                    const SizedBox(width: 10),
                    _buildTab('list', 'List'),
                  ],
                ),
              ),
            ),

          // ── Dynamic Content ───────────────────────────────────────────
          Expanded(
            child: _activeTab == 'list' && _activePlaylistCategory == null
                ? _buildPlaylistView()
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                        child: Text(
                          '${filtered.length} resep',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.black.withValues(alpha: 0.5),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Expanded(
                        child: filtered.isEmpty
                            ? _buildEmpty()
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 0, 20, 100),
                                physics: const BouncingScrollPhysics(),
                                itemCount: filtered.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 16),
                                itemBuilder: (context, index) {
                                  return _buildRecipeCard(filtered[index]);
                                },
                              ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String value, String label) {
    final isActive = _activeTab == value;
    return GestureDetector(
      onTap: () => setState(() {
        _activeTab = value;
        _activePlaylistCategory = null; // Reset category when switching tabs
      }),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFFf28a3f) : Colors.white,
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: isActive ? const Color(0xFFf28a3f) : const Color(0xFFd9d9d9),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: isActive ? Colors.white : const Color(0xFF9b9b9b),
          ),
        ),
      ),
    );
  }

  Widget _buildPlaylistView() {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
      physics: const BouncingScrollPhysics(),
      itemCount: CATEGORIES.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.1,
      ),
      itemBuilder: (context, index) {
        final category = CATEGORIES[index];
        final count = widget.userRecipes.where((r) => r.category == category.label).length;

        return GestureDetector(
          onTap: () {
            setState(() {
              _activePlaylistCategory = category.label;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: Color(category.bgValue),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    category.icon,
                    color: Colors.white,
                    size: 26,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  category.label,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  '$count resep',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecipeCard(UserRecipe recipe) {
    final isDraft = recipe.status == 'draft';
    final isPublished = recipe.status == 'published';

    return GestureDetector(
      onTap: isPublished ? () => _openDetail(recipe) : null,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 16,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            // Image
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 90,
                height: 90,
                child: recipe.imageUrl.isNotEmpty
                    ? Image.network(
                        recipe.imageUrl,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) =>
                            _buildImagePlaceholder(recipe.category),
                      )
                    : _buildImagePlaceholder(recipe.category),
              ),
            ),
            const SizedBox(width: 14),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF1E5),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          recipe.category,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFf28a3f),
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      if (isDraft) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 6, vertical: 4),
                          decoration: BoxDecoration(
                            color: const Color(0xFF9b9b9b).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: const Text(
                            'Draft',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF9b9b9b),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    recipe.name,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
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
                        size: 14,
                        color: Colors.black.withValues(alpha: 0.4),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '${recipe.duration} menit',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.black.withValues(alpha: 0.5),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            // Actions (edit + delete)
            Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                GestureDetector(
                  onTap: () => _openEdit(recipe),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFf2f4f9),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      size: 18,
                      color: Color(0xFF2b8905),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: () => _confirmDelete(recipe),
                  child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFfff0f0),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.delete_outline,
                      size: 18,
                      color: Color(0xFFff4444),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFFf28a3f).withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.receipt_long_rounded,
              size: 40,
              color: Color(0xFFf28a3f),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'Belum Ada Resep',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1a1a1a),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Mulai kreasikan resep andalanmu sekarang',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImagePlaceholder(String category) {
    return Container(
      color: const Color(0xFFf2f4f9),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.restaurant_menu,
              color: Color(0xFFd9d9d9),
              size: 28,
            ),
            const SizedBox(height: 4),
            Text(
              category,
              style: const TextStyle(
                fontSize: 9,
                color: Color(0xFF9b9b9b),
                fontWeight: FontWeight.w600,
              ),
            )
          ],
        ),
      ),
    );
  }
}
