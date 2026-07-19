import 'package:flutter/material.dart';
import '../../data.dart';
import '../../widgets/bottom_nav.dart';
import '../../widgets/custom_header.dart';
import '../../widgets/recipe_card.dart';
import '../../models/api_recipe_model.dart';

class FavoritPage extends StatefulWidget {
  final List<FavoritFolder> favoritFolders;
  final void Function(ApiRecipe recipe) onToggleFavorit;
  final void Function(ApiRecipe recipe)? onLongPressFavorit;
  final void Function(ApiRecipe recipe) onSelectRecipe;
  final void Function(String page) onNavigate;
  final String activePage;
  final void Function(String name) onCreateFolder;
  final void Function(String id)? onDeleteFolder;
  final void Function(String id, String newName)? onEditFolder;

  const FavoritPage({
    super.key,
    required this.favoritFolders,
    required this.onToggleFavorit,
    this.onLongPressFavorit,
    required this.onSelectRecipe,
    required this.onNavigate,
    required this.activePage,
    required this.onCreateFolder,
    this.onDeleteFolder,
    this.onEditFolder,
  });

  @override
  State<FavoritPage> createState() => _FavoritPageState();
}

class _FavoritPageState extends State<FavoritPage> {
  FavoritFolder? _activeFolder;

  void _showEditFolderDialog(FavoritFolder folder) {
    final TextEditingController ctrl = TextEditingController(text: folder.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Edit Nama Folder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(
            hintText: 'Nama Folder Baru',
            hintStyle: TextStyle(fontSize: 13, color: Colors.black.withValues(alpha: 0.4)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF9b9b9b))),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty && ctrl.text.trim() != folder.name) {
                widget.onEditFolder?.call(folder.id, ctrl.text.trim());
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2b8905),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(FavoritFolder folder) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Hapus Folder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: Text('Yakin ingin menghapus folder "${folder.name}" beserta isinya?', style: const TextStyle(fontSize: 13)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF9b9b9b))),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDeleteFolder?.call(folder.id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Hapus', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _showCreateFolderDialog() {
    final TextEditingController ctrl = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Buat Folder', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(
            hintText: 'Nama Folder',
            hintStyle: TextStyle(fontSize: 13, color: Colors.black.withValues(alpha: 0.4)),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal', style: TextStyle(color: Color(0xFF9b9b9b))),
          ),
          ElevatedButton(
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                final folderName = ctrl.text.trim();
                
                // Cek duplikasi nama folder
                final isExist = widget.favoritFolders.any((f) => f.name.toLowerCase() == folderName.toLowerCase());
                if (isExist) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Folder "$folderName" sudah ada!'),
                      backgroundColor: Colors.red,
                      behavior: SnackBarBehavior.floating,
                    ),
                  );
                  return; // Jangan tutup dialog, biarkan user ganti nama
                }

                widget.onCreateFolder(folderName);
              }
              Navigator.pop(ctx);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2b8905),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('Simpan', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EF),
      body: Column(
        children: [
          CustomHeader(
            title: _activeFolder == null ? 'Favorit Resep' : 'Folder Favorit',
            subtitle: _activeFolder == null ? 'Koleksi resep kesukaanmu' : _activeFolder!.name,
            leading: _activeFolder != null
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        _activeFolder = null;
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
                    child: _activeFolder == null ? _buildFolderGrid() : _buildRecipeList(),
                  ),
                ),
                if (_activeFolder == null)
                  Positioned(
                    bottom: 80,
                    right: 20,
                    child: GestureDetector(
                      onTap: _showCreateFolderDialog,
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: const Color(0xFFf28a3f),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.add,
                          size: 28,
                          color: Colors.white,
                        ),
                      ),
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

  Widget _buildFolderGrid() {
    if (widget.favoritFolders.isEmpty) {
      return const Center(child: Text('Belum ada folder'));
    }

    return GridView.builder(
      physics: const BouncingScrollPhysics(),
      itemCount: widget.favoritFolders.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.2,
      ),
      itemBuilder: (context, index) {
        final folder = widget.favoritFolders[index];
        final count = folder.recipes.length;
        final isDefault = folder.name == 'Tersimpan';

        return GestureDetector(
          onTap: () {
            setState(() {
              _activeFolder = folder;
            });
          },
          child: Container(
            decoration: BoxDecoration(
              color: const Color(0xFFFFF8EF),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFf28a3f).withValues(alpha: 0.3)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Stack(
              children: [
                Positioned(
                  bottom: -10,
                  right: -10,
                  child: Icon(
                    Icons.folder,
                    size: 80,
                    color: const Color(0xFFf28a3f).withValues(alpha: 0.1),
                  ),
                ),
                if (!isDefault)
                  Positioned(
                    top: 12,
                    right: 12,
                    child: Row(
                      children: [
                        GestureDetector(
                          onTap: () {
                            if (widget.onEditFolder != null) {
                              _showEditFolderDialog(folder);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: const Color(0xFFf28a3f).withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.edit, color: Color(0xFFf28a3f), size: 20),
                          ),
                        ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            if (widget.onDeleteFolder != null) {
                              _showDeleteConfirmDialog(folder);
                            }
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red.withValues(alpha: 0.1),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.delete_outline, color: Colors.red, size: 20),
                          ),
                        ),
                      ],
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        folder.name,
                        style: const TextStyle(
                          color: Color(0xFF1a1a1a),
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFf28a3f).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '$count resep',
                          style: const TextStyle(
                            color: Color(0xFFf28a3f),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildRecipeList() {
    // Find latest active folder data from widget.favoritFolders
    final currentFolder = widget.favoritFolders.firstWhere((f) => f.id == _activeFolder!.id, orElse: () => _activeFolder!);
    final recipesInFolder = currentFolder.recipes;

    if (recipesInFolder.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.receipt_long, size: 60, color: Color(0xFFd9d9d9)),
            const SizedBox(height: 16),
            Text(
              'Belum ada resep di folder ini',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF72706d),
                fontSize: 16,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              currentFolder.name,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF2b8905),
                fontSize: 14,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              '${recipesInFolder.length} resep',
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
            itemCount: recipesInFolder.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.78,
            ),
            itemBuilder: (context, index) {
              final recipe = recipesInFolder[index];
              return RecipeCard(
                recipe: recipe,
                isFavorit: currentFolder.recipes.any((r) => r.key == recipe.key),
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
