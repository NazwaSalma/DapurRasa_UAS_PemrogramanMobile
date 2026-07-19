import 'package:flutter/material.dart';
import 'models/api_recipe_model.dart';

class Recipe {
  final int id;
  final String name;
  final String category;
  final String image;
  final String description;
  final List<String> bahan;
  final List<String> caraMembuat;
  final bool isFavorit;
  final double rating;
  final int duration; // in minutes
  final bool isFeatured;

  const Recipe({
    required this.id,
    required this.name,
    required this.category,
    required this.image,
    required this.description,
    required this.bahan,
    required this.caraMembuat,
    this.isFavorit = false,
    this.rating = 4.5,
    this.duration = 30,
    this.isFeatured = false,
  });
}

class UserRecipe {
  String id;
  String name;
  String category;
  String imageUrl;   // URL atau base64 (web: data URI)
  int duration;
  int porsi;
  String tingkatKesulitan; // 'Mudah' | 'Sedang' | 'Sulit'
  int kalori;
  String description;
  List<String> bahan;
  List<String> langkah;
  String status; // 'draft' or 'published'

  UserRecipe({
    required this.id,
    required this.name,
    required this.category,
    this.imageUrl = '',
    required this.duration,
    this.porsi = 2,
    this.tingkatKesulitan = 'Mudah',
    this.kalori = 0,
    this.description = '',
    List<String>? bahan,
    List<String>? langkah,
    this.status = 'draft',
  })  : bahan = bahan ?? [],
        langkah = langkah ?? [];

  UserRecipe copyWith({
    String? id,
    String? name,
    String? category,
    String? imageUrl,
    int? duration,
    int? porsi,
    String? tingkatKesulitan,
    int? kalori,
    String? description,
    List<String>? bahan,
    List<String>? langkah,
    String? status,
  }) {
    return UserRecipe(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      imageUrl: imageUrl ?? this.imageUrl,
      duration: duration ?? this.duration,
      porsi: porsi ?? this.porsi,
      tingkatKesulitan: tingkatKesulitan ?? this.tingkatKesulitan,
      kalori: kalori ?? this.kalori,
      description: description ?? this.description,
      bahan: bahan ?? List<String>.from(this.bahan),
      langkah: langkah ?? List<String>.from(this.langkah),
      status: status ?? this.status,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'imageUrl': imageUrl,
      'duration': duration,
      'porsi': porsi,
      'tingkatKesulitan': tingkatKesulitan,
      'kalori': kalori,
      'description': description,
      'bahan': bahan,
      'langkah': langkah,
      'status': status,
    };
  }

  factory UserRecipe.fromMap(Map<String, dynamic> map) {
    return UserRecipe(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      category: map['category'] ?? '',
      imageUrl: map['imageUrl'] ?? '',
      duration: map['duration'] ?? 0,
      porsi: map['porsi'] ?? 2,
      tingkatKesulitan: map['tingkatKesulitan'] ?? 'Mudah',
      kalori: map['kalori'] ?? 0,
      description: map['description'] ?? '',
      bahan: List<String>.from(map['bahan'] ?? []),
      langkah: List<String>.from(map['langkah'] ?? []),
      status: map['status'] ?? 'draft',
    );
  }
}

class CategoryItem {
  final String id;
  final String label;
  final int colorValue;
  final int bgValue;
  final IconData icon;

  const CategoryItem({
    required this.id,
    required this.label,
    required this.colorValue,
    required this.bgValue,
    required this.icon,
  });
}

class FavoritFolder {
  final String id;
  String name;
  final List<ApiRecipe> recipes;

  FavoritFolder({
    required this.id,
    required this.name,
    required this.recipes,
  });

  FavoritFolder copyWith({
    String? id,
    String? name,
    List<ApiRecipe>? recipes,
  }) {
    return FavoritFolder(
      id: id ?? this.id,
      name: name ?? this.name,
      recipes: recipes ?? this.recipes,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'recipes': recipes.map((r) => r.toMap()).toList(),
    };
  }

  factory FavoritFolder.fromMap(Map<String, dynamic> map) {
    return FavoritFolder(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      recipes: List<ApiRecipe>.from(
        (map['recipes'] ?? []).map((x) => ApiRecipe.fromMap(x)),
      ),
    );
  }
}

class FeaturedBanner {
  final String title;
  final String subtitle;
  final String image;
  final String badge;

  const FeaturedBanner({
    required this.title,
    required this.subtitle,
    required this.image,
    this.badge = 'Featured',
  });
}

const List<FeaturedBanner> FEATURED_BANNERS = [
  FeaturedBanner(
    title: 'Masakan Nusantara',
    subtitle: 'Jelajahi cita rasa dari seluruh Indonesia',
    image:
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=800',
  ),
  FeaturedBanner(
    title: 'Rendang Istimewa',
    subtitle: 'Resep otentik khas Minangkabau',
    image:
        'https://images.unsplash.com/photo-1613653739328-e86ebd77c9c8?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=800',
  ),
  FeaturedBanner(
    title: 'Dessert Manis',
    subtitle: 'Nikmati manisnya kreasi kue terbaik',
    image:
        'https://images.unsplash.com/photo-1551024709-8f23befc6f87?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=800',
  ),
];

const List<Recipe> RECIPES = [
  Recipe(
    id: 1,
    name: 'Nasi Goreng Spesial',
    category: 'Makan Siang',
    image:
        'https://images.unsplash.com/photo-1512058564366-18510be2db19?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Nasi goreng khas Indonesia dengan bumbu spesial dan telur mata sapi yang menggugah selera.',
    bahan: [
      '2 piring nasi putih',
      '2 butir telur',
      '3 siung bawang putih',
      '4 siung bawang merah',
      '2 sdm kecap manis',
      'Garam & merica secukupnya',
      'Minyak goreng secukupnya',
    ],
    caraMembuat: [
      'Haluskan bawang putih dan bawang merah.',
      'Tumis bumbu halus hingga harum dan kecoklatan.',
      'Masukkan nasi, aduk rata dengan bumbu.',
      'Tambahkan kecap manis, garam, dan merica.',
      'Sajikan dengan telur mata sapi dan lalapan.',
    ],
    isFavorit: true,
    rating: 4.8,
    duration: 20,
    isFeatured: true,
  ),
  Recipe(
    id: 2,
    name: 'Rendang Daging Sapi',
    category: 'Makan Malam',
    image:
        'https://images.unsplash.com/photo-1613653739328-e86ebd77c9c8?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Rendang khas Padang dengan bumbu rempah yang kaya dan daging sapi yang empuk bercita rasa tinggi.',
    bahan: [
      '500 gr daging sapi, potong kotak',
      '400 ml santan kental',
      '5 lembar daun jeruk',
      '2 batang serai',
      'Bumbu rendang siap pakai',
      'Garam dan gula secukupnya',
    ],
    caraMembuat: [
      'Tumis bumbu rendang hingga harum.',
      'Masukkan daging sapi, aduk hingga berubah warna.',
      'Tambahkan santan, daun jeruk, dan serai.',
      'Masak dengan api kecil hingga santan menyusut dan bumbu meresap.',
    ],
    isFavorit: true,
    rating: 4.9,
    duration: 120,
    isFeatured: true,
  ),
  Recipe(
    id: 3,
    name: 'Nasi Uduk Betawi',
    category: 'Sarapan',
    image:
        'https://images.unsplash.com/photo-1547592180-85f173990554?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Nasi uduk khas Betawi dengan santan dan rempah pilihan, disajikan dengan lauk-pauk pelengkap.',
    bahan: [
      '2 cangkir beras',
      '400 ml santan',
      '2 lembar daun salam',
      '1 batang serai',
      '3 cm lengkuas',
      'Garam secukupnya',
    ],
    caraMembuat: [
      'Cuci beras bersih, tiriskan.',
      'Masak beras dengan santan dan semua rempah.',
      'Aduk rata, masak hingga matang dan pulen.',
      'Sajikan dengan lauk pilihan dan bawang goreng.',
    ],
    isFavorit: false,
    rating: 4.6,
    duration: 30,
  ),
  Recipe(
    id: 4,
    name: 'Martabak Manis Coklat',
    category: 'Dessert',
    image:
        'https://images.unsplash.com/photo-1551024709-8f23befc6f87?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Martabak manis dengan isian coklat lumer yang menggugah selera sebagai camilan istimewa.',
    bahan: [
      '200 gr tepung terigu',
      '2 butir telur',
      '200 ml susu cair',
      '3 sdm gula pasir',
      'Coklat meses secukupnya',
      'Margarin secukupnya',
    ],
    caraMembuat: [
      'Buat adonan dari tepung, telur, susu, dan gula.',
      'Tuang adonan ke dalam teflon anti lengket.',
      'Masak sampai permukaan berlubang-lubang.',
      'Beri isian coklat meses, lipat dan sajikan.',
    ],
    isFavorit: false,
    rating: 4.5,
    duration: 35,
  ),
  Recipe(
    id: 5,
    name: 'Ayam Goreng Lengkuas',
    category: 'Makan Siang',
    image:
        'https://images.unsplash.com/photo-1666239308347-4292ea2ff777?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Ayam goreng gurih dengan bumbu lengkuas yang harum dan kaya rempah. Cocok untuk lauk sehari-hari.',
    bahan: [
      '1 ekor ayam, potong sesuai selera',
      '3 siung bawang putih',
      '5 siung bawang merah',
      '3 cm lengkuas, memarkan',
      '2 lembar daun salam',
      'Garam secukupnya',
      'Minyak goreng secukupnya',
    ],
    caraMembuat: [
      'Haluskan bawang putih, bawang merah, dan lengkuas.',
      'Lumuri ayam dengan bumbu halus dan garam. Diamkan 30 menit.',
      'Panaskan minyak, goreng ayam hingga matang keemasan.',
      'Angkat, tiriskan, dan sajikan dengan lalapan.',
    ],
    isFavorit: false,
    rating: 4.7,
    duration: 45,
    isFeatured: true,
  ),
  Recipe(
    id: 6,
    name: 'Udang Saus Padang',
    category: 'Makan Malam',
    image:
        'https://images.unsplash.com/photo-1766566959672-257837bc6c76?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Udang segar dengan saus Padang yang pedas dan gurih, menggugah selera dengan cita rasa nusantara.',
    bahan: [
      '500 gr udang segar, bersihkan',
      '5 siung bawang merah',
      '3 siung bawang putih',
      '3 buah cabai merah besar',
      '2 sdm saus tiram',
      '1 sdm kecap manis',
    ],
    caraMembuat: [
      'Haluskan bawang merah, bawang putih, dan cabai merah.',
      'Tumis bumbu halus hingga harum dan matang.',
      'Masukkan udang, aduk rata.',
      'Tambahkan saus tiram dan kecap manis.',
      'Masak hingga udang matang dan saus mengental.',
    ],
    isFavorit: true,
    rating: 4.8,
    duration: 25,
  ),
  Recipe(
    id: 7,
    name: 'Puding Coklat Lapis',
    category: 'Dessert',
    image:
        'https://images.unsplash.com/photo-1606966432378-4ac261b24773?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Puding coklat berlapis dengan tekstur lembut dan rasa manis yang sempurna sebagai penutup.',
    bahan: [
      '2 bungkus agar-agar plain',
      '100 gr coklat bubuk',
      '800 ml susu cair',
      '150 gr gula pasir',
      '2 butir telur, kocok lepas',
      'Vanili secukupnya',
    ],
    caraMembuat: [
      'Campurkan agar-agar, coklat bubuk, gula, dan susu. Aduk rata.',
      'Masak dengan api sedang sambil terus diaduk hingga mendidih.',
      'Tambahkan telur kocok dan vanili, aduk cepat.',
      'Tuang ke cetakan, dinginkan hingga set. Sajikan dingin.',
    ],
    isFavorit: false,
    rating: 4.4,
    duration: 60,
  ),
  Recipe(
    id: 8,
    name: 'Sop Ikan Kuah Bening',
    category: 'Makan Siang',
    image:
        'https://images.unsplash.com/photo-1655740005902-2436216b82b8?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Sop ikan dengan kuah bening segar, bercita rasa ringan namun kaya nutrisi untuk keluarga.',
    bahan: [
      '500 gr ikan kakap, potong',
      '3 siung bawang putih',
      '5 siung bawang merah',
      '2 cm jahe, memarkan',
      'Tomat dan daun bawang',
      'Garam dan merica secukupnya',
    ],
    caraMembuat: [
      'Tumis bawang merah, bawang putih, dan jahe hingga harum.',
      'Tambahkan air, didihkan.',
      'Masukkan ikan, tomat, dan bumbu. Masak hingga ikan matang.',
      'Taburi daun bawang, sajikan hangat.',
    ],
    isFavorit: false,
    rating: 4.3,
    duration: 30,
  ),
  Recipe(
    id: 9,
    name: 'Klepon Pandan',
    category: 'Dessert',
    image:
        'https://images.unsplash.com/photo-1680169590313-9a14f3cd8148?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Klepon tradisional dengan isian gula merah dan taburan kelapa parut yang menggugah selera.',
    bahan: [
      '200 gr tepung ketan',
      'Pewarna hijau / jus pandan',
      '100 gr gula merah, serut',
      'Kelapa parut secukupnya',
      'Garam secukupnya',
    ],
    caraMembuat: [
      'Campur tepung ketan dengan air pandan dan garam. Uleni hingga kalis.',
      'Ambil adonan, isi dengan gula merah serut, bulatkan.',
      'Rebus dalam air mendidih hingga mengambang.',
      'Gulingkan pada kelapa parut. Sajikan.',
    ],
    isFavorit: false,
    rating: 4.6,
    duration: 45,
  ),
  Recipe(
    id: 10,
    name: 'Bubur Ayam Spesial',
    category: 'Sarapan',
    image:
        'https://images.unsplash.com/photo-1547592180-85f173990554?crop=entropy&cs=tinysrgb&fit=max&fm=jpg&w=600',
    description:
        'Bubur ayam lembut dengan topping ayam suwir, cakwe, dan kerupuk yang gurih.',
    bahan: [
      '1 cangkir beras',
      '500 gr ayam kampung',
      'Jahe & daun bawang',
      'Bawang goreng',
      'Kecap & saus sambal',
      'Garam & merica',
    ],
    caraMembuat: [
      'Masak beras dengan kaldu ayam hingga menjadi bubur lembut.',
      'Rebus ayam, suwir-suwir dagingnya.',
      'Sajikan bubur dengan ayam suwir di atasnya.',
      'Beri kecap, saus, dan bawang goreng.',
    ],
    isFavorit: false,
    rating: 4.7,
    duration: 45,
  ),
];

const List<CategoryItem> CATEGORIES = [
  CategoryItem(
    id: 'Sarapan',
    label: 'Sarapan',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFFFF8A4C,
    icon: Icons.wb_twilight_rounded,
  ),
  CategoryItem(
    id: 'Makan Siang',
    label: 'Makan Siang',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFFFF6B35,
    icon: Icons.light_mode_outlined,
  ),
  CategoryItem(
    id: 'Makan Malam',
    label: 'Makan Malam',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFF7A5CFF,
    icon: Icons.bedtime_outlined,
  ),
  CategoryItem(
    id: 'Cemilan',
    label: 'Cemilan',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFFFFB238,
    icon: Icons.cookie_outlined,
  ),
  CategoryItem(
    id: 'Minuman',
    label: 'Minuman',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFF42C2FF,
    icon: Icons.local_cafe_outlined,
  ),
  CategoryItem(
    id: 'Seafood',
    label: 'Seafood',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFF26C6DA,
    icon: Icons.set_meal_outlined,
  ),
  CategoryItem(
    id: 'Vegetarian',
    label: 'Vegetarian',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFF66BB6A,
    icon: Icons.eco_outlined,
  ),
  CategoryItem(
    id: 'Dessert',
    label: 'Dessert',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFFEC407A,
    icon: Icons.icecream_outlined,
  ),
  CategoryItem(
    id: 'Bakar',
    label: 'Bakar',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFFEF5350,
    icon: Icons.local_fire_department_outlined,
  ),
  CategoryItem(
    id: 'Sup',
    label: 'Sup',
    colorValue: 0xFFFFFFFF,
    bgValue: 0xFF8D6E63,
    icon: Icons.soup_kitchen_outlined,
  ),
];

const List<String> POPULAR_KEYWORDS = [
  'Ayam',
  'Ikan',
  'Vegetarian',
  'Sup',
  'Cemilan',
  'Dessert',
  'Minuman',
  'Sarapan',
];

const List<String> RECENT_SEARCHES = [
  'Nasi Goreng',
  'Rendang',
  'Soto Ayam',
  'Bakso',
];
