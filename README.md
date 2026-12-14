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

## Calcul pour les détections 

latitude comprise entre -90 à 90
longitude comprise entre -180 à 180
rayonKm supérieur à 0 et fini

Terre approximée par une sphère, avec 1° de latitude environ 111,32 km

deltaLatitude = rayonKm / 111.32
deltaLongitude = rayonKm / (111.32 * cos(latitude))

sud = latitude - deltaLatitude    nord = latitude + deltaLatitude
ouest = longitude - deltaLongitude    est = longitude + deltaLongitude

longitude diminue avec la latitude, d'où la division par cos(latitude) : plus on s'éloigne de l'équateur, plus le rectangle s'élargit en degrés pour couvrir la même distance en km.

- Jour le plus actif** : les détections sont regroupées par date calendaire (année, mois, jour, heure ignorée), puis on retient le jour avec le plus grand effectif. En cas d'égalité, c'est le premier jour rencontré dans la liste qui est retourné.
- Détection la plus intense : comparaison sur le champ intensite (Fire Radiative Power). En cas d'égalité, c'est la première détection de la liste qui est conservée.

