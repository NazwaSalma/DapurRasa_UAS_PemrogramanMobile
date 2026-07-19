import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../data.dart';
import '../../models/api_recipe_model.dart';
import '../../services/api_service.dart';
import '../recipe/detail_page.dart';

List<String> globalRecentSearches = [];

class SearchOverlay extends StatefulWidget {
  final List<String> favorites;
  final void Function(ApiRecipe recipe) onToggleFavorit;
  final Function? onLongPressFavorit;
  final void Function(ApiRecipe recipe) onSelectRecipe;

  const SearchOverlay({
    super.key,
    required this.favorites,
    required this.onToggleFavorit,
    this.onLongPressFavorit,
    required this.onSelectRecipe,
  });

  @override
  State<SearchOverlay> createState() => _SearchOverlayState();
}

class _SearchOverlayState extends State<SearchOverlay> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  List<ApiRecipe> _results = [];
  bool _isSearching = false;
  late Set<String> _localFavorites;

  @override
  void initState() {
    super.initState();
    _localFavorites = Set.from(widget.favorites);
    _loadHistory();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNode.requestFocus();
    });
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      globalRecentSearches = prefs.getStringList('search_history') ?? [];
    });
  }

  Future<void> _saveHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('search_history', globalRecentSearches);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _onSearchChanged(String query) async {
    final trimQuery = query.trim();
    if (trimQuery.isEmpty) {
      setState(() {
        _isSearching = false;
        _results = [];
      });
      return;
    }
    setState(() {
      _isSearching = true;
    });

    try {
      final list = await ApiService.searchRecipes(trimQuery);
      if (mounted) {
        setState(() {
          _results = list;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _results = [];
        });
      }
    }
  }

  void _onSearchSubmit(String query) {
    if (query.trim().isEmpty) return;
    setState(() {
      if (!globalRecentSearches.contains(query)) {
        globalRecentSearches.insert(0, query);
        if (globalRecentSearches.length > 6) {
          globalRecentSearches.removeLast();
        }
        _saveHistory();
      }
    });
    _onSearchChanged(query);
  }

  void _tapKeyword(String keyword) {
    _controller.text = keyword;
    _controller.selection = TextSelection.fromPosition(
      TextPosition(offset: keyword.length),
    );
    _onSearchSubmit(keyword);
  }

  void _clearRecent(String item) {
    setState(() {
      globalRecentSearches.remove(item);
      _saveHistory();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // ── Search Header ─────────────────────────────────────────────
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () {
                      if (_isSearching || _controller.text.isNotEmpty) {
                        _controller.clear();
                        _onSearchChanged('');
                      } else {
                        Navigator.pop(context);
                      }
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.arrow_back,
                        size: 18,
                        color: Color(0xFF1a1a1a),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F5F5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const SizedBox(width: 12),
                          Icon(
                            Icons.search,
                            size: 18,
                            color: Colors.black.withValues(alpha: 0.4),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              onChanged: _onSearchChanged,
                              onSubmitted: _onSearchSubmit,
                              textInputAction: TextInputAction.search,
                              decoration: InputDecoration(
                                hintText: 'Cari resep, kategori...',
                                hintStyle: TextStyle(
                                  fontSize: 13,
                                  color: Colors.black.withValues(alpha: 0.4),
                                ),
                                border: InputBorder.none,
                                isDense: true,
                                contentPadding: EdgeInsets.zero,
                              ),
                              style: const TextStyle(
                                fontSize: 13,
                                color: Color(0xFF1a1a1a),
                              ),
                            ),
                          ),
                          if (_controller.text.isNotEmpty)
                            GestureDetector(
                              onTap: () {
                                _controller.clear();
                                _onSearchChanged('');
                              },
                              child: Padding(
                                padding: const EdgeInsets.only(right: 10),
                                child: Icon(
                                  Icons.cancel,
                                  size: 18,
                                  color: Colors.black.withValues(alpha: 0.35),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 8),
            const Divider(height: 1, color: Color(0xFFF0F0F0)),

            // ── Body ──────────────────────────────────────────────────────
            Expanded(
              child: _isSearching
                  ? _buildSearchResults()
                  : _buildDefaultContent(),
            ),
          ],
        ),
      ),
    );
  }

  // ─── Default (no query) ───────────────────────────────────────────────────

  Widget _buildDefaultContent() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
      children: [
        // Pencarian Terakhir
        if (globalRecentSearches.isNotEmpty) ...[
          const Text(
            'Pencarian Terakhir',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1a1a1a),
            ),
          ),
          const SizedBox(height: 12),
          ...globalRecentSearches.map(
            (item) => _buildRecentItem(item),
          ),
          const SizedBox(height: 24),
        ],

        // Kata Kunci Populer
        const Text(
          'Kata Kunci Populer',
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Color(0xFF1a1a1a),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: POPULAR_KEYWORDS
              .map((keyword) => _buildKeywordChip(keyword))
              .toList(),
        ),
      ],
    );
  }

  Widget _buildRecentItem(String item) {
    return Column(
      children: [
        GestureDetector(
          onTap: () => _tapKeyword(item),
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                Icon(
                  Icons.access_time_outlined,
                  size: 18,
                  color: Colors.black.withValues(alpha: 0.35),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    item,
                    style: const TextStyle(
                      fontSize: 14,
                      color: Color(0xFF1a1a1a),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: () => _clearRecent(item),
                  child: Icon(
                    Icons.close,
                    size: 16,
                    color: Colors.black.withValues(alpha: 0.3),
                  ),
                ),
              ],
            ),
          ),
        ),
        const Divider(height: 1, color: Color(0xFFF0F0F0)),
      ],
    );
  }

  Widget _buildKeywordChip(String keyword) {
    return GestureDetector(
      onTap: () => _tapKeyword(keyword),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF5EC),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: const Color(0xFFf28a3f).withValues(alpha: 0.3),
          ),
        ),
        child: Text(
          keyword,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: Color(0xFFf28a3f),
          ),
        ),
      ),
    );
  }

  // ─── Search Results ───────────────────────────────────────────────────────

  Widget _buildSearchResults() {
    if (_results.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 56,
              color: Colors.black.withValues(alpha: 0.15),
            ),
            const SizedBox(height: 16),
            const Text(
              'Resep tidak ditemukan',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF9b9b9b),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Coba kata kunci lain',
              style: TextStyle(
                fontSize: 13,
                color: Colors.black.withValues(alpha: 0.4),
              ),
            ),
          ],
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
      itemCount: _results.length,
      separatorBuilder: (_, __) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final recipe = _results[index];
        final isFav = _localFavorites.contains(recipe.key);
        return GestureDetector(
          onTap: () {
            if (_controller.text.trim().isNotEmpty) {
              final query = _controller.text.trim();
              if (!globalRecentSearches.contains(query)) {
                globalRecentSearches.insert(0, query);
                if (globalRecentSearches.length > 6) {
                  globalRecentSearches.removeLast();
                }
                _saveHistory();
              }
            }
            
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DetailPage(
                  recipeKey: recipe.key,
                  isFavorit: _localFavorites.contains(recipe.key),
                  onToggleFavorit: () {
                    widget.onToggleFavorit(recipe);
                    if (mounted) {
                      setState(() {
                        if (_localFavorites.contains(recipe.key)) {
                          _localFavorites.remove(recipe.key);
                        } else {
                          _localFavorites.add(recipe.key);
                        }
                      });
                    }
                  },
                  onLongPressFavorit: widget.onLongPressFavorit != null
                      ? () async {
                          final dynamic result = await widget.onLongPressFavorit!(recipe);
                          if (result is bool && mounted) {
                            setState(() {
                              if (result) {
                                _localFavorites.add(recipe.key);
                              } else {
                                _localFavorites.remove(recipe.key);
                              }
                            });
                          }
                          return result;
                        }
                      : null,
                  onBack: () => Navigator.pop(context),
                ),
              ),
            ).then((_) {
              if (mounted) setState(() {});
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(14),
                    bottomLeft: Radius.circular(14),
                  ),
                  child: SizedBox(
                    width: 90,
                    height: 80,
                    child: Image.network(
                      recipe.thumb,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        color: const Color(0xFFf2f4f9),
                        child: const Icon(Icons.restaurant, color: Colors.grey),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          recipe.difficulty,
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFFf28a3f),
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          recipe.title,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF1a1a1a),
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            Icon(Icons.access_time_outlined,
                                size: 12,
                                color: Colors.black.withValues(alpha: 0.4)),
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
                ),
                GestureDetector(
                  onTap: () {
                    widget.onToggleFavorit(recipe);
                    setState(() {
                      if (_localFavorites.contains(recipe.key)) {
                        _localFavorites.remove(recipe.key);
                      } else {
                        _localFavorites.add(recipe.key);
                      }
                    });
                  },
                  onLongPress: widget.onLongPressFavorit == null ? null : () async {
                    final dynamic result = await widget.onLongPressFavorit!(recipe);
                    if (result is bool && mounted) {
                      setState(() {
                        if (result) {
                          _localFavorites.add(recipe.key);
                        } else {
                          _localFavorites.remove(recipe.key);
                        }
                      });
                    }
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(right: 14),
                    child: Icon(
                      isFav ? Icons.favorite : Icons.favorite_border,
                      size: 20,
                      color: isFav
                          ? const Color(0xFFf28a3f)
                          : const Color(0xFFd9d9d9),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
