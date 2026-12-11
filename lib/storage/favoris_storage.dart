import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/lieu_favori.dart';


//Sauvegarde et chargement des lieux favoris
class FavorisStorage {
  static const String _cleFavoris = 'lieux_favoris';

  Future<List<LieuFavori>> chargerFavoris() async {
    final preferences = await SharedPreferences.getInstance();
    final donnees = preferences.getString(_cleFavoris);

    if (donnees == null) {
      return [];
    }

    final List<dynamic> listeJson = jsonDecode(donnees);

    return listeJson.map((element) {
      return LieuFavori.fromJson(
        Map<String, dynamic>.from(element as Map),
      );
    }).toList();
  }

  Future<void> sauvegarderFavoris(List<LieuFavori> favoris) async {
    final preferences = await SharedPreferences.getInstance();

    final donnees = jsonEncode(
      favoris.map((favori) => favori.toJson()).toList(),
    );

    await preferences.setString(_cleFavoris, donnees);
  }
}