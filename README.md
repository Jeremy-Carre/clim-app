# climapp

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

# clim-app

## Commande de compilation 

flutter run --dart-define=MAP_KEY=NOTRE_CLE

## Détections incendies

5 jours par requêtes, boucle while pour pouvoir couvrir une plus longe période

## Utilisation de l'intelligence artificielle

ChatGPT a été utilisé comme outil d'assistance au développement, notamment pour comprendre certaines notions, proposer des cas de tests unitaires et expliquer les formules mathématiques de la régression linéaire.

### Calculs solaires

Hypothèses :

- Rendement des panneaux : 20 %.
- Ratio de performance (PR) : 80 %.
- Panneaux horizontaux.
- Année de 365 jours.

Formules :

- Production mensuelle = ensoleillement journalier × jours du mois × surface × 0,20 × 0,80.
- Production annuelle = somme des productions mensuelles.
- Puissance crête (kWc) = surface × 0,20.
- Surface (m²) = puissance crête / 0,20.

Source : NASA POWER (ALLSKY_SFC_SW_DWN).
## Calcul de la rentabilité solaire

La rentabilité est calculée à partir de la production annuelle
estimée des panneaux photovoltaïques.

### Économies annuelles

Économies = Production annuelle × Taux d'autoconsommation × Prix du kWh

### Revenus de la revente

Revenus = Production annuelle × (1 - Taux d'autoconsommation) × Tarif de revente

### Gain annuel

Gain annuel = Économies + Revenus

### Coût de l'installation

Coût = Puissance crête (kWc) × 2500 €

L'utilisateur peut remplacer cette estimation par son propre devis.

### Temps d'amortissement

Temps d'amortissement (années) = Coût de l'installation / Gain annuel

Si le gain annuel est nul ou négatif, l'amortissement est impossible.

### Hypothèses et sources

- Prix de l'électricité : API de la CRE via data.gouv.fr,
  tarif réglementé TTC, option Base, 6 kVA.
- Coût de l'installation : 2500 €/kWc, référence le sujet 
- Taux d'autoconsommation par défaut : 50 %.
- Tarif de revente de référence : 0,04 €/kWh
  (CRE, délibération du 29 avril 2026, référence à confirmer).

Les paramètres économiques sont modifiables par l'utilisateur.

Les calculs supposent une production et des tarifs constants.
