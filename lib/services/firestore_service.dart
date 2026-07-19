import 'package:cloud_firestore/cloud_firestore.dart';
import '../data.dart';

class FirestoreService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // ── KELOLA FOLDER FAVORIT ──

  Future<List<FavoritFolder>> getFavoritFolders(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('favoritFolders')
          .get();

      return snapshot.docs.map((doc) => FavoritFolder.fromMap(doc.data())).toList();
    } catch (e) {
      print("Gagal mengambil folder favorit: $e");
      return [];
    }
  }

  Future<void> saveFavoritFolder(String userId, FavoritFolder folder) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('favoritFolders')
          .doc(folder.id)
          .set(folder.toMap());
    } catch (e) {
      print("Gagal menyimpan folder: $e");
    }
  }

  Future<void> deleteFavoritFolder(String userId, String folderId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('favoritFolders')
          .doc(folderId)
          .delete();
    } catch (e) {
      print("Gagal menghapus folder: $e");
    }
  }

  // ── KELOLA RESEPKU (USER RECIPES) ──

  Future<List<UserRecipe>> getUserRecipes(String userId) async {
    try {
      final snapshot = await _db
          .collection('users')
          .doc(userId)
          .collection('userRecipes')
          .get();

      return snapshot.docs.map((doc) => UserRecipe.fromMap(doc.data())).toList();
    } catch (e) {
      print("Gagal mengambil resepku: $e");
      return [];
    }
  }

  Future<void> saveUserRecipe(String userId, UserRecipe recipe) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('userRecipes')
          .doc(recipe.id)
          .set(recipe.toMap());
    } catch (e) {
      print("Gagal menyimpan resepku: $e");
    }
  }

  Future<void> deleteUserRecipe(String userId, String recipeId) async {
    try {
      await _db
          .collection('users')
          .doc(userId)
          .collection('userRecipes')
          .doc(recipeId)
          .delete();
    } catch (e) {
      print("Gagal menghapus resepku: $e");
    }
  }
}
