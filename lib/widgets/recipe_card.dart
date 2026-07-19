import 'package:flutter/material.dart';
import '../data.dart';

import '../models/api_recipe_model.dart';

class RecipeCard extends StatelessWidget {
  final ApiRecipe recipe;
  final bool isFavorit;
  final VoidCallback onToggleFavorit;
  final VoidCallback? onLongPressFavorit;
  final VoidCallback onPress;

  const RecipeCard({
    super.key,
    required this.recipe,
    required this.isFavorit,
    required this.onToggleFavorit,
    this.onLongPressFavorit,
    required this.onPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPress,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.07),
              blurRadius: 20,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image
            SizedBox(
              height: 130,
              width: double.infinity,
              child: Stack(
                children: [
                  Container(
                    color: const Color(0xFFf2f4f9),
                    width: double.infinity,
                    height: double.infinity,
                    child: Image.network(
                      recipe.thumb,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onToggleFavorit,
                      onLongPress: onLongPressFavorit,
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Icon(
                          isFavorit ? Icons.favorite : Icons.favorite_border,
                          size: 14,
                          color: isFavorit
                              ? const Color(0xFFf07837)
                              : const Color(0xFF9b9b9b),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Info
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    recipe.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: Color(0xFF605a5a),
                      height: 1.4,
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFf2f4f9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      recipe.times,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF1b1a1a).withValues(alpha: 0.5),
                        letterSpacing: 0.5,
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
  }
}
