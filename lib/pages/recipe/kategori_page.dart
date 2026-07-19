import 'package:flutter/material.dart';
import '../../data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/custom_header.dart';
import '../../widgets/recipe_card.dart';
import '../../models/api_recipe_model.dart';
import '../../services/api_service.dart';

class KategoriPage extends StatefulWidget {
  final List<String> favorites;
  final void Function(ApiRecipe recipe) onToggleFavorit;
  final void Function(ApiRecipe recipe)? onLongPressFavorit;
  final void Function(ApiRecipe recipe) onSelectRecipe;
  final void Function(String page) onNavigate;
  final String activePage;

  const KategoriPage({
    super.key,
    required this.favorites,
    required this.onToggleFavorit,
    this.onLongPressFavorit,
    required this.onSelectRecipe,
    required this.onNavigate,
    required this.activePage,
  });

  @override
  State<KategoriPage> createState() => _KategoriPageState();
}

class _KategoriPageState extends State<KategoriPage> {
  String? activeCategory;
  List<ApiRecipe> _allRecipes = [];
  bool _isLoadingCategory = false;
  List<ApiRecipe> _categoryRecipes = [];

  @override
  void initState() {
    super.initState();
    _loadRecipes();
  }

  Future<void> _loadRecipes() async {
    final recipes = await ApiService.fetchRecipes();
    if (mounted) {
      setState(() {
        _allRecipes = recipes;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          CustomHeader(
            title: activeCategory == null ? 'Kategori Resep' : 'Kategori',
            subtitle: activeCategory == null ? 'Eksplorasi rasa baru' : activeCategory!,
            leading: activeCategory != null
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        activeCategory = null;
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
          Expanded(
            child: Stack(
              children: [
                Positioned.fill(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 84),
                    child: activeCategory == null
                        ? _buildCategoryGrid()
                        : _buildRecipeList(),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: BottomNav(
                    active: widget.activePage,
                    onNavigate: widget.onNavigate,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid() {
    return GridView.builder(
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
        final count = "100+"; // Mock count since we use API

        return GestureDetector(
          onTap: () {
            _fetchCategoryRecipes(category.id);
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

  void _fetchCategoryRecipes(String categoryId) async {
    setState(() {
      activeCategory = categoryId;
      _isLoadingCategory = true;
    });

    try {
      final res = await ApiService.fetchRecipesByCategory(categoryId);
      setState(() {
        _categoryRecipes = res;
        _isLoadingCategory = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingCategory = false;
      });
    }
  }

  Widget _buildRecipeList() {
    if (_isLoadingCategory) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFF2b8905)),
      );
    }

    final filtered = _categoryRecipes;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Resep $activeCategory',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2b8905),
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              '${filtered.length} resep',
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF9b9b9b),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Expanded(
          child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: filtered.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final recipe = filtered[index];
              return RecipeCard(
                recipe: recipe,
                isFavorit: widget.favorites.contains(recipe.key),
                onToggleFavorit: () {
                  widget.onToggleFavorit(recipe);
                },
                onLongPressFavorit: () {
                  widget.onLongPressFavorit?.call(recipe);
                },
                onPress: () {
                  widget.onSelectRecipe(recipe);
                },
              );
            },
          ),
        ),
      ],
    );
  }
}
