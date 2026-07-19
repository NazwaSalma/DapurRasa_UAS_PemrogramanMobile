import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/api_recipe_model.dart';

class ApiService {
  // ========================================================
  // KONFIGURASI API
  // ========================================================
  static const String mealDbUrl = 'https://www.themealdb.com/api/json/v1/1';
  
  // TODO: Daftar di https://spoonacular.com/food-api untuk mendapatkan API Key
  // Masukkan API Key Anda di bawah ini:
  static const String spoonacularKey = 'INSERT_SPOONACULAR_API_KEY_HERE';
  static const String spoonacularUrl = 'https://api.spoonacular.com/recipes';

  // ========================================================
  // AMBIL DAFTAR RESEP (GABUNGAN)
  // ========================================================
  static Future<List<ApiRecipe>> fetchRecipes() async {
    List<ApiRecipe> combinedRecipes = [];

    // 1. Fetch dari TheMealDB (Pencarian umum, misal awalan huruf 'c' atau kosong)
    try {
      final mealDbRes = await http.get(Uri.parse('$mealDbUrl/search.php?s='));
      if (mealDbRes.statusCode == 200) {
        final data = json.decode(mealDbRes.body);
        if (data['meals'] != null) {
          final List meals = data['meals'];
          combinedRecipes.addAll(meals.map((json) => ApiRecipe.fromJsonMealDB(json)));
        }
      }
    } catch (e) {
      print('MealDB fetch error: $e');
    }

    // 2. Fetch dari Spoonacular (Resep Indonesia)
    if (spoonacularKey != 'INSERT_SPOONACULAR_API_KEY_HERE' && spoonacularKey.isNotEmpty) {
      try {
        final spoonRes = await http.get(Uri.parse('$spoonacularUrl/complexSearch?cuisine=indonesian&addRecipeInformation=true&number=10&apiKey=$spoonacularKey'));
        if (spoonRes.statusCode == 200) {
          final data = json.decode(spoonRes.body);
          if (data['results'] != null) {
            final List results = data['results'];
            combinedRecipes.addAll(results.map((json) => ApiRecipe.fromJsonSpoonacular(json)));
          }
        }
      } catch (e) {
        print('Spoonacular fetch error: $e');
      }
    }

    if (combinedRecipes.isEmpty) {
      throw Exception('Gagal memuat resep dari kedua API');
    }

    // Acak urutan agar campur
    combinedRecipes.shuffle();
    return combinedRecipes;
  }

  // ========================================================
  // PENCARIAN RESEP (GABUNGAN)
  // ========================================================
  static Future<List<ApiRecipe>> searchRecipes(String query) async {
    List<ApiRecipe> combinedRecipes = [];

    // 1. TheMealDB Search
    try {
      final mealDbRes = await http.get(Uri.parse('$mealDbUrl/search.php?s=$query'));
      if (mealDbRes.statusCode == 200) {
        final data = json.decode(mealDbRes.body);
        if (data['meals'] != null) {
          final List meals = data['meals'];
          combinedRecipes.addAll(meals.map((json) => ApiRecipe.fromJsonMealDB(json)));
        }
      }
    } catch (e) {
      print('MealDB search error: $e');
    }

    // 2. Spoonacular Search
    if (spoonacularKey != 'INSERT_SPOONACULAR_API_KEY_HERE' && spoonacularKey.isNotEmpty) {
      try {
        final spoonRes = await http.get(Uri.parse('$spoonacularUrl/complexSearch?query=$query&addRecipeInformation=true&number=10&apiKey=$spoonacularKey'));
        if (spoonRes.statusCode == 200) {
          final data = json.decode(spoonRes.body);
          if (data['results'] != null) {
            final List results = data['results'];
            combinedRecipes.addAll(results.map((json) => ApiRecipe.fromJsonSpoonacular(json)));
          }
        }
      } catch (e) {
        print('Spoonacular search error: $e');
      }
    }

    return combinedRecipes;
  }

  // ========================================================
  // AMBIL DETAIL RESEP
  // ========================================================
  static Future<ApiRecipeDetail> fetchRecipeDetail(String key) async {
    if (key.startsWith('mealdb_')) {
      // API TheMealDB
      final id = key.replaceAll('mealdb_', '');
      final response = await http.get(Uri.parse('$mealDbUrl/lookup.php?i=$id'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['meals'] != null && data['meals'].isNotEmpty) {
          return ApiRecipeDetail.fromJsonMealDB(data['meals'][0]);
        }
      }
      throw Exception('Detail tidak ditemukan di TheMealDB');
      
    } else if (key.startsWith('spoon_')) {
      // API Spoonacular
      final id = key.replaceAll('spoon_', '');
      if (spoonacularKey == 'INSERT_SPOONACULAR_API_KEY_HERE' || spoonacularKey.isEmpty) {
        throw Exception('API Key Spoonacular belum diisi');
      }
      
      final response = await http.get(Uri.parse('$spoonacularUrl/$id/information?apiKey=$spoonacularKey'));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return ApiRecipeDetail.fromJsonSpoonacular(data);
      }
      throw Exception('Detail tidak ditemukan di Spoonacular');
      
    } else {
      throw Exception('Format Key API tidak dikenal: $key');
    }
  }

  // ========================================================
  // PENCARIAN BERDASARKAN KATEGORI
  // ========================================================
  static Future<List<ApiRecipe>> fetchRecipesByCategory(String categoryId) async {
    List<ApiRecipe> combinedRecipes = [];

    String mealDbQuery = '';
    String spoonQuery = '';

    switch (categoryId.toLowerCase()) {
      case 'sarapan':
        mealDbQuery = 'filter.php?c=Breakfast';
        spoonQuery = 'complexSearch?type=breakfast';
        break;
      case 'makan siang':
      case 'makan malam':
        mealDbQuery = 'filter.php?c=Beef';
        spoonQuery = 'complexSearch?type=main course';
        break;
      case 'cemilan':
        mealDbQuery = 'filter.php?c=Starter';
        spoonQuery = 'complexSearch?type=snack';
        break;
      case 'minuman':
        mealDbQuery = 'search.php?s=drink';
        spoonQuery = 'complexSearch?type=beverage';
        break;
      case 'seafood':
        mealDbQuery = 'filter.php?c=Seafood';
        spoonQuery = 'complexSearch?query=seafood';
        break;
      case 'vegetarian':
        mealDbQuery = 'filter.php?c=Vegetarian';
        spoonQuery = 'complexSearch?diet=vegetarian';
        break;
      case 'dessert':
        mealDbQuery = 'filter.php?c=Dessert';
        spoonQuery = 'complexSearch?type=dessert';
        break;
      case 'bakar':
        mealDbQuery = 'search.php?s=grill';
        spoonQuery = 'complexSearch?query=grilled';
        break;
      case 'sup':
        mealDbQuery = 'search.php?s=soup';
        spoonQuery = 'complexSearch?type=soup';
        break;
      default:
        mealDbQuery = 'filter.php?c=Chicken';
        spoonQuery = 'complexSearch?cuisine=indonesian';
        break;
    }

    // 1. TheMealDB Filter
    try {
      final mealDbRes = await http.get(Uri.parse('$mealDbUrl/$mealDbQuery'));
      if (mealDbRes.statusCode == 200) {
        final data = json.decode(mealDbRes.body);
        if (data['meals'] != null) {
          final List meals = data['meals'];
          combinedRecipes.addAll(meals.take(10).map((json) => ApiRecipe.fromJsonMealDB(json)));
        }
      }
    } catch (e) {
      print('MealDB category error: $e');
    }

    // 2. Spoonacular Filter
    if (spoonacularKey != 'INSERT_SPOONACULAR_API_KEY_HERE' && spoonacularKey.isNotEmpty) {
      try {
        final spoonRes = await http.get(Uri.parse('$spoonacularUrl/$spoonQuery&addRecipeInformation=true&number=10&apiKey=$spoonacularKey'));
        if (spoonRes.statusCode == 200) {
          final data = json.decode(spoonRes.body);
          if (data['results'] != null) {
            final List results = data['results'];
            combinedRecipes.addAll(results.map((json) => ApiRecipe.fromJsonSpoonacular(json)));
          }
        }
      } catch (e) {
        print('Spoonacular category error: $e');
      }
    }

    combinedRecipes.shuffle();
    return combinedRecipes;
  }
}
