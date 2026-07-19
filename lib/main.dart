import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'services/notification_service.dart';
import 'firebase_options.dart';
import 'data.dart';
import 'services/firebase_auth_service.dart';
import 'services/firestore_service.dart';
import 'models/api_recipe_model.dart';
import 'pages/auth/login_page.dart';
import 'pages/auth/register_page.dart';
import 'pages/home/home_page.dart';
import 'pages/recipe/detail_page.dart';
import 'pages/recipe/favorit_page.dart';
import 'pages/recipe/kategori_page.dart';
import 'pages/profile/profil_page.dart';
import 'pages/recipe/resepku_page.dart';
import 'pages/profile/pengaturan_page.dart';
import 'pages/profile/bantuan_faq_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  runApp(const DapurRasaApp());
}

class DapurRasaApp extends StatelessWidget {
  const DapurRasaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Dapur Rasa',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.montserratTextTheme(),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2b8905)),
        useMaterial3: true,
      ),
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(color: Color(0xFF2b8905)),
              ),
            );
          }
          if (snapshot.hasData) {
            return const AppShell();
          }
          return const AuthWrapper();
        },
      ),
    );
  }
}

class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  bool isLogin = true;

  void toggleView() {
    setState(() {
      isLogin = !isLogin;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (isLogin) {
      return LoginPage(
        onGoRegister: toggleView,
      );
    } else {
      return RegisterPage(
        onGoLogin: toggleView,
      );
    }
  }
}

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  final FirestoreService _firestoreService = FirestoreService();
  String get currentUserId => FirebaseAuth.instance.currentUser?.uid ?? '';

  String screen = 'home';
  String activePage = 'home';
  bool isLoadingData = true;
  
  List<FavoritFolder> favoritFolders = [];
  List<UserRecipe> userRecipes = [];

  List<String> get favorites {
    return favoritFolders.expand((f) => f.recipes.map((r) => r.key)).toSet().toList();
  }
  ApiRecipe? selectedRecipe;

  // ── User Account ──────────────────────────────────────────────────────────
  String? currentPhotoUrl;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (currentUserId.isEmpty) return;
    
    await NotificationService().loadNotifications(currentUserId);
    
    final folders = await _firestoreService.getFavoritFolders(currentUserId);
    final recipes = await _firestoreService.getUserRecipes(currentUserId);
    final prefs = await SharedPreferences.getInstance();
    final savedPhoto = prefs.getString('profile_photo_$currentUserId');
    
    if (mounted) {
      setState(() {
        currentPhotoUrl = savedPhoto;
        if (folders.isEmpty) {
          final defaultFolder = FavoritFolder(
            id: 'default_tersimpan', 
            name: 'Tersimpan', 
            recipes: []
          );
          favoritFolders = [defaultFolder];
          _firestoreService.saveFavoritFolder(currentUserId, defaultFolder);
        } else {
          // Deduplicate folders by name to clean up any past duplicates
          final Map<String, FavoritFolder> uniqueFolders = {};
          for (var f in folders) {
            if (!uniqueFolders.containsKey(f.name)) {
              uniqueFolders[f.name] = f;
            } else {
              // Combine recipes if a duplicate folder name is found
              final existing = uniqueFolders[f.name]!;
              final allRecipes = [...existing.recipes, ...f.recipes];
              final Map<String, ApiRecipe> uniqueRecipes = {};
              for (var r in allRecipes) {
                uniqueRecipes[r.key] = r;
              }
              existing.recipes.clear();
              existing.recipes.addAll(uniqueRecipes.values);
              // Delete the duplicate document from Firestore
              _firestoreService.deleteFavoritFolder(currentUserId, f.id);
              // Save the merged folder
              _firestoreService.saveFavoritFolder(currentUserId, existing);
            }
          }
          favoritFolders = uniqueFolders.values.toList();
        }
        userRecipes = recipes;
        isLoadingData = false;
      });
    }
  }

  // ── Favorites ────────────────────────────────────────────────────────────

  void handleToggleFavorit(ApiRecipe recipe) {
    setState(() {
      final isSaved = favorites.contains(recipe.key);
      if (isSaved) {
        for (var folder in favoritFolders) {
          if (folder.recipes.any((r) => r.key == recipe.key)) {
            folder.recipes.removeWhere((r) => r.key == recipe.key);
            _firestoreService.saveFavoritFolder(currentUserId, folder);
          }
        }
      } else {
        if (favoritFolders.isNotEmpty) {
          // Hanya tambahkan ke folder pertama ("Tersimpan") jika belum ada di folder lain
          if (!favoritFolders.any((f) => f.recipes.any((r) => r.key == recipe.key))) {
            favoritFolders[0].recipes.add(recipe);
            _firestoreService.saveFavoritFolder(currentUserId, favoritFolders[0]);
          }
        }
      }
    });
  }

  Future<bool> handleLongPressFavorit(BuildContext context, ApiRecipe recipe) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (ctx) => _buildCollectionSheet(ctx, recipe),
    );
    // After bottom sheet closes, return the updated saved status
    return favoritFolders.any((f) => f.recipes.any((r) => r.key == recipe.key));
  }

  Widget _buildCollectionSheet(BuildContext context, ApiRecipe recipe) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(20),
          topRight: Radius.circular(20),
        ),
      ),
      padding: const EdgeInsets.only(top: 12, bottom: 20),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFd9d9d9),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Save to collection',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1a1a1a),
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFf0f0f0)),
            // List of folders
            ...favoritFolders.map((folder) {
              final isExist = folder.recipes.any((r) => r.key == recipe.key);
              return ListTile(
                leading: const Icon(Icons.folder, color: Color(0xFFf28a3f)),
                title: Text(folder.name, style: const TextStyle(fontSize: 14)),
                trailing: isExist ? const Icon(Icons.check_circle, color: Color(0xFF2b8905)) : null,
                onTap: () {
                  setState(() {
                    if (isExist) {
                      folder.recipes.removeWhere((r) => r.key == recipe.key);
                      _firestoreService.saveFavoritFolder(currentUserId, folder);
                    } else {
                      // Hapus dari folder lain dulu (hanya boleh ada di satu folder)
                      for (var f in favoritFolders) {
                        if (f.recipes.any((r) => r.key == recipe.key)) {
                          f.recipes.removeWhere((r) => r.key == recipe.key);
                          _firestoreService.saveFavoritFolder(currentUserId, f);
                        }
                      }
                      folder.recipes.add(recipe);
                      _firestoreService.saveFavoritFolder(currentUserId, folder);
                    }
                  });
                  Navigator.pop(context);
                },
              );
            }),
            const Divider(height: 1, color: Color(0xFFf0f0f0)),
            // Create new collection
            ListTile(
              leading: const Icon(Icons.add, color: Color(0xFF1a1a1a)),
              title: const Text('Create new collection', style: TextStyle(fontSize: 14)),
              onTap: () {
                Navigator.pop(context);
                _showCreateFolderDialog(recipe);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateFolderDialog([ApiRecipe? recipeToSave]) {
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
                final isExist = favoritFolders.any((f) => f.name.toLowerCase() == folderName.toLowerCase());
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

                final newFolder = FavoritFolder(
                  id: DateTime.now().millisecondsSinceEpoch.toString(),
                  name: folderName,
                  recipes: recipeToSave != null ? [recipeToSave] : [],
                );
                setState(() {
                  // Jika folder baru ini langsung menyimpan resep, hapus resep tersebut dari folder lain
                  if (recipeToSave != null) {
                    for (var f in favoritFolders) {
                      if (f.recipes.any((r) => r.key == recipeToSave.key)) {
                        f.recipes.removeWhere((r) => r.key == recipeToSave.key);
                        _firestoreService.saveFavoritFolder(currentUserId, f);
                      }
                    }
                  }
                  favoritFolders.add(newFolder);
                });
                _firestoreService.saveFavoritFolder(currentUserId, newFolder);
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

  // ── Navigation ────────────────────────────────────────────────────────────

  void handleSelectRecipe(ApiRecipe recipe) {
    setState(() {
      selectedRecipe = recipe;
      screen = 'detail';
    });
  }

  void handleNavigate(String page) {
    setState(() {
      activePage = page;
      screen = page;
    });
  }

  void handleBack() {
    setState(() {
      screen = activePage;
    });
  }

  // ── User Recipe CRUD ─────────────────────────────────────────────────────

  void handleAddRecipe(UserRecipe recipe) {
    setState(() {
      userRecipes = [...userRecipes, recipe];
    });
    _firestoreService.saveUserRecipe(currentUserId, recipe);
  }

  void handleEditRecipe(UserRecipe updated) {
    setState(() {
      userRecipes = userRecipes
          .map((r) => r.id == updated.id ? updated : r)
          .toList();
    });
    _firestoreService.saveUserRecipe(currentUserId, updated);
  }

  void handleDeleteRecipe(String id) {
    setState(() {
      userRecipes = userRecipes.where((r) => r.id != id).toList();
    });
    _firestoreService.deleteUserRecipe(currentUserId, id);
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    Widget content;

    if (screen == 'detail' && selectedRecipe != null) {
      content = DetailPage(
        recipeKey: selectedRecipe!.key,
        isFavorit: favorites.contains(selectedRecipe!.key),
        onToggleFavorit: () => handleToggleFavorit(selectedRecipe!),
        onLongPressFavorit: () => handleLongPressFavorit(context, selectedRecipe!),
        onBack: handleBack,
      );
    } else if (screen == 'favorit') {
      content = FavoritPage(
        favoritFolders: favoritFolders,
        onToggleFavorit: (recipe) => handleToggleFavorit(recipe),
        onLongPressFavorit: (recipe) => handleLongPressFavorit(context, recipe),
        onSelectRecipe: handleSelectRecipe,
        onNavigate: handleNavigate,
        activePage: activePage,
        onCreateFolder: (name) {
          final newFolder = FavoritFolder(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            name: name,
            recipes: [],
          );
          setState(() {
            favoritFolders.add(newFolder);
          });
          _firestoreService.saveFavoritFolder(currentUserId, newFolder);
        },
        onDeleteFolder: (id) {
          setState(() {
            favoritFolders.removeWhere((f) => f.id == id);
          });
          _firestoreService.deleteFavoritFolder(currentUserId, id);
        },
        onEditFolder: (id, newName) {
          setState(() {
            final idx = favoritFolders.indexWhere((f) => f.id == id);
            if (idx != -1) {
              favoritFolders[idx].name = newName;
              _firestoreService.saveFavoritFolder(currentUserId, favoritFolders[idx]);
            }
          });
        },
      );
    } else if (screen == 'kategori') {
      content = KategoriPage(
        favorites: favorites,
        onToggleFavorit: (recipe) => handleToggleFavorit(recipe),
        onLongPressFavorit: (recipe) => handleLongPressFavorit(context, recipe),
        onSelectRecipe: handleSelectRecipe,
        onNavigate: handleNavigate,
        activePage: activePage,
      );
    } else if (screen == 'resepku') {
      content = ResepkuPage(
        userRecipes: userRecipes,
        onAdd: handleAddRecipe,
        onEdit: handleEditRecipe,
        onDelete: handleDeleteRecipe,
        onNavigate: handleNavigate,
        activePage: activePage,
      );
    } else if (screen == 'profil') {
      final user = FirebaseAuth.instance.currentUser;
      final currentUsername = user?.displayName ?? 'Pengguna';
      final currentEmail = user?.email ?? '';
      final finalPhotoUrl = currentPhotoUrl ?? user?.photoURL;

      content = ProfilPage(
        favoriteRecipes: favoritFolders
            .expand((f) => f.recipes)
            .fold<Map<String, ApiRecipe>>(<String, ApiRecipe>{}, (map, recipe) {
              map[recipe.key] = recipe;
              return map;
            })
            .values
            .toList(),
        username: currentUsername,
        email: currentEmail,
        photoUrl: finalPhotoUrl,
        onNavigate: handleNavigate,
        activePage: activePage,
        onLogout: () async {
          await FirebaseAuth.instance.signOut();
          // The StreamBuilder will automatically rebuild and show AuthWrapper
        },
        onGoToPengaturan: () {
          setState(() => screen = 'pengaturan');
        },
        onGoToBantuan: () {
          setState(() => screen = 'bantuan');
        },
        onUpdateProfile: (nama, email, photoUrl) async {
          try {
            await user?.updateDisplayName(nama);
            if (photoUrl != null) {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('profile_photo_$currentUserId', photoUrl);
              setState(() {
                currentPhotoUrl = photoUrl;
              });
            }
            await user?.reload();
            setState(() {});
          } catch (e) {
            debugPrint("Gagal update profil: $e");
          }
        },
      );
    } else if (screen == 'pengaturan') {
      final user = FirebaseAuth.instance.currentUser;
      final currentEmail = user?.email ?? '';
      content = PengaturanPage(
        currentPassword: '',
        onBack: handleBack,
        onChangePassword: (_) async {
          try {
            await FirebaseAuth.instance.sendPasswordResetEmail(email: currentEmail);
            debugPrint("Email reset password berhasil dikirim");
            NotificationService().addNotification(
              currentUserId,
              title: 'Keamanan Akun',
              message: 'Tautan untuk menyetel ulang sandi telah dikirim ke email Anda.',
              type: 'security',
            );
          } catch (e) {
            debugPrint("Gagal kirim reset password: $e");
          }
        },
        onDeleteAccount: () async {
          try {
            await user?.delete();
          } catch (e) {
            debugPrint("Gagal hapus akun: $e");
          }
        },
      );
    } else if (screen == 'bantuan') {
      content = BantuanFaqPage(
        onBack: () => setState(() => screen = 'profil'),
      );
    } else {
      final user = FirebaseAuth.instance.currentUser;
      final currentUsername = user?.displayName ?? 'Pengguna';
      content = HomePage(
      favorites: favorites,
      onToggleFavorit: (id) => handleToggleFavorit(id),
      onLongPressFavorit: (id) => handleLongPressFavorit(context, id),
      onSelectRecipe: handleSelectRecipe,
      onNavigate: handleNavigate,
      activePage: activePage,
      username: currentUsername,
      photoUrl: currentPhotoUrl,
      );
    }

    return WillPopScope(
      onWillPop: () async {
        if (screen != activePage) {
          handleBack();
          return false;
        } else if (activePage != 'home') {
          handleNavigate('home');
          return false;
        }
        return true; // exit the app
      },
      child: content,
    );
  }
}
