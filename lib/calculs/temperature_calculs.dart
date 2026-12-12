import '../models/temperature_annuelle.dart';

double calculerMoyenne(List<TemperatureAnnuelle> temperatures) {
  if (temperatures.isEmpty) {
    return 0;
  }

  final somme = temperatures.fold<double>(
    0,
    (total, t) => total + t.temperature,
  );
  return somme / temperatures.length;
}

double calculerRechauffement(List<TemperatureAnnuelle> temperatures) {
  if (temperatures.length < 20) {
    return 0;
  }

  final premieresAnnees = temperatures.take(10).toList();
  final dernieresAnnees = temperatures.skip(temperatures.length - 10).toList();

  return calculerMoyenne(dernieresAnnees) - calculerMoyenne(premieresAnnees);
}

// pour diciner la droite y= ax+b ; a est la pente b est l'ordoné a lorigine !
/* la pente est n * somme (xy)- somme x -somme y tout cela sur n somme ² - (somme x)²
 n : nombre d observations 
 somme x :somme des annes
 somme y : sommes des temps
 somme xy: somme des produit année * temp
 somme X2 sommes des anne au carré
*/
double calculerPente(List<TemperatureAnnuelle> temperatures) {
  if (temperatures.length < 2) {
    return 0;
  }
  final n = temperatures.length;
  final sommeX = temperatures.fold<int>(
    0,
    (total, t) => total + t.annee,
  ); // imposible de derctemen utiliser reduce il ne son pas du meme type
  final sommeY = temperatures.fold<double>(
    0,
    (total, t) => total + t.temperature,
  );
  final sommeXY = temperatures.fold<double>(
    0,
    (total, t) => total + t.annee * t.temperature,
  );
  final sommeX2 = temperatures.fold<double>(
    0,
    (total, t) => total + t.annee * t.annee,
  );
  final denominateur = n * sommeX2 - sommeX * sommeX;
  if (denominateur == 0) {
    return 0;
  }
  return (n * sommeXY - sommeX * sommeY) / denominateur;
}

// trover l'ordoné a l'origine par la régression linéaire par la méthode des moindres carrés
double calculerOrdonneeOrigine(List<TemperatureAnnuelle> temperatures) {
  if (temperatures.isEmpty) return 0;

  final moyenneX =
      temperatures.fold<double>(0, (total, t) => total + t.annee) /
      temperatures.length;

  final moyenneY = calculerMoyenne(temperatures);

  return moyenneY - calculerPente(temperatures) * moyenneX;
}
