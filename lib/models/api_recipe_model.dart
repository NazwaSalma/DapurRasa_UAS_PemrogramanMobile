import 'dart:math';

String _getDifficulty(String id) {
  final numericId = int.tryParse(id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  final levels = ['Mudah', 'Menengah', 'Sulit'];
  return levels[Random(numericId).nextInt(levels.length)];
}

String _getRandomTime(String id) {
  final numericId = int.tryParse(id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  final times = [15, 20, 30, 45, 60, 90];
  return '${times[Random(numericId).nextInt(times.length)]} Menit';
}

String _getRandomPortion(String id) {
  final numericId = int.tryParse(id.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
  return '${Random(numericId).nextInt(4) + 2} Porsi';
}

class ApiRecipe {
  final String title;
  final String thumb;
  final String key;
  final String times;
  final String portion;
  final String difficulty;

  ApiRecipe({
    required this.title,
    required this.thumb,
    required this.key,
    required this.times,
    required this.portion,
    required this.difficulty,
  });

  factory ApiRecipe.fromJson(Map<String, dynamic> json) {
    return ApiRecipe(
      title: json['title'] ?? '',
      thumb: json['thumb'] ?? '',
      key: json['key'] ?? '',
      times: json['times'] ?? '',
      portion: json['portion'] ?? '',
      difficulty: json['dificulty'] ?? json['difficulty'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'thumb': thumb,
      'key': key,
      'times': times,
      'portion': portion,
      'difficulty': difficulty,
    };
  }

  factory ApiRecipe.fromMap(Map<String, dynamic> map) {
    return ApiRecipe(
      title: map['title'] ?? '',
      thumb: map['thumb'] ?? '',
      key: map['key'] ?? '',
      times: map['times'] ?? '',
      portion: map['portion'] ?? '',
      difficulty: map['difficulty'] ?? '',
    );
  }

  factory ApiRecipe.fromJsonMealDB(Map<String, dynamic> json) {
    final idStr = json['idMeal'].toString();
    return ApiRecipe(
      title: json['strMeal'] ?? '',
      thumb: json['strMealThumb'] ?? '',
      key: 'mealdb_$idStr',
      times: _getRandomTime(idStr),
      portion: _getRandomPortion(idStr),
      difficulty: _getDifficulty(idStr),
    );
  }

  factory ApiRecipe.fromJsonSpoonacular(Map<String, dynamic> json) {
    final idStr = json['id'].toString();
    return ApiRecipe(
      title: json['title'] ?? '',
      thumb: json['image'] ?? '',
      key: 'spoon_$idStr',
      times: json['readyInMinutes'] != null ? '${json['readyInMinutes']} Menit' : _getRandomTime(idStr),
      portion: json['servings'] != null ? '${json['servings']} Porsi' : _getRandomPortion(idStr),
      difficulty: _getDifficulty(idStr),
    );
  }
}

class ApiRecipeDetail {
  final String title;
  final String thumb;
  final String servings;
  final String times;
  final String difficulty;
  final String desc;
  final List<String> ingredients;
  final List<String> steps;

  ApiRecipeDetail({
    required this.title,
    required this.thumb,
    required this.servings,
    required this.times,
    required this.difficulty,
    required this.desc,
    required this.ingredients,
    required this.steps,
  });

  factory ApiRecipeDetail.fromJson(Map<String, dynamic> json) {
    return ApiRecipeDetail(
      title: json['title'] ?? '',
      thumb: json['thumb'] ?? '',
      servings: json['servings'] ?? '',
      times: json['times'] ?? '',
      difficulty: json['dificulty'] ?? '',
      desc: json['desc'] ?? '',
      ingredients: json['ingredient'] != null ? List<String>.from(json['ingredient']) : [],
      steps: json['step'] != null ? List<String>.from(json['step']) : [],
    );
  }

  factory ApiRecipeDetail.fromJsonMealDB(Map<String, dynamic> json) {
    List<String> parsedIngredients = [];
    for (int i = 1; i <= 20; i++) {
      final ingredient = json['strIngredient$i'];
      final measure = json['strMeasure$i'];
      if (ingredient != null && ingredient.toString().trim().isNotEmpty) {
        final measureStr = measure != null ? measure.toString().trim() : '';
        parsedIngredients.add('$measureStr $ingredient'.trim());
      }
    }

    List<String> parsedSteps = [];
    if (json['strInstructions'] != null) {
      parsedSteps = json['strInstructions']
          .toString()
          .split(RegExp(r'\r\n|\n|\r'))
          .where((s) {
            final cleaned = s.trim().toLowerCase();
            if (cleaned.isEmpty) return false;
            if (RegExp(r'^step\s*\d+\.?$').hasMatch(cleaned)) return false;
            if (RegExp(r'^\d+\.?$').hasMatch(cleaned)) return false;
            return true;
          })
          .map((s) {
            // Hilangkan awalan seperti "1. ", "0. ", "Step 1: "
            return s.trim().replaceFirst(RegExp(r'^(?:step\s*)?\d+[\.\)\-\:]+\s*', caseSensitive: false), '');
          })
          .where((s) => s.isNotEmpty)
          .toList();
    }

    final idStr = json['idMeal'].toString();
    return ApiRecipeDetail(
      title: json['strMeal'] ?? '',
      thumb: json['strMealThumb'] ?? '',
      servings: _getRandomPortion(idStr),
      times: _getRandomTime(idStr),
      difficulty: _getDifficulty(idStr),
      desc: json['strCategory'] != null ? 'Kategori: ${json['strCategory']}' : '',
      ingredients: parsedIngredients,
      steps: parsedSteps,
    );
  }

  factory ApiRecipeDetail.fromJsonSpoonacular(Map<String, dynamic> json) {
    List<String> parsedIngredients = [];
    if (json['extendedIngredients'] != null) {
      for (var ing in json['extendedIngredients']) {
        parsedIngredients.add(ing['original'] ?? '');
      }
    }

    List<String> parsedSteps = [];
    if (json['analyzedInstructions'] != null && json['analyzedInstructions'].isNotEmpty) {
      final instructions = json['analyzedInstructions'][0];
      if (instructions['steps'] != null) {
        for (var step in instructions['steps']) {
          String stepText = step['step'] ?? '';
          stepText = stepText.trim().replaceFirst(RegExp(r'^(?:step\s*)?\d+[\.\)\-\:]+\s*', caseSensitive: false), '');
          if (stepText.isNotEmpty) {
            parsedSteps.add(stepText);
          }
        }
      }
    }

    // Strip HTML from summary
    String summary = json['summary'] ?? '';
    summary = summary.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), '');

    final idStr = json['id'].toString();
    return ApiRecipeDetail(
      title: json['title'] ?? '',
      thumb: json['image'] ?? '',
      servings: json['servings'] != null ? '${json['servings']} Porsi' : _getRandomPortion(idStr),
      times: json['readyInMinutes'] != null ? '${json['readyInMinutes']} Menit' : _getRandomTime(idStr),
      difficulty: _getDifficulty(idStr),
      desc: summary,
      ingredients: parsedIngredients,
      steps: parsedSteps,
    );
  }
}
