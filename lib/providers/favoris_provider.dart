import 'package:material_ui/material_ui.dart';
import '../models/lieu_favori.dart';
import '../storage/favoris_storage.dart';

// Gérer les favoris et synchroniser les changements avec le stockage
class FavorisProvider extends ChangeNotifier {
  final FavorisStorage _storage = FavorisStorage();

  List<LieuFavori> _favoris = [];
  List<LieuFavori> get favoris => _favoris;

  bool _chargement = true;
  bool get chargement => _chargement;

  Future<void> chargerFavoris() async {
    _chargement = true;
    notifyListeners();

    try {
      _favoris = await _storage.chargerFavoris();
    } finally {
      _chargement = false;
      notifyListeners();
    }
  }

  Future<void> ajouterFavori(LieuFavori lieu) async {
    final existe = _favoris.any(
      (favori) =>
          favori.latitude == lieu.latitude &&
          favori.longitude == lieu.longitude,
    );

    if (existe) return;

    _favoris = [..._favoris, lieu];
    await _storage.sauvegarderFavoris(_favoris);
    notifyListeners();
  }

  Future<void> supprimerFavori(LieuFavori lieu) async {
    _favoris = _favoris.where((favori) {
      return favori.latitude != lieu.latitude ||
          favori.longitude != lieu.longitude;
    }).toList();

    await _storage.sauvegarderFavoris(_favoris);
    notifyListeners();
  }
}
