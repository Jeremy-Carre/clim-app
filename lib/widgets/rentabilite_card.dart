import 'package:material_ui/material_ui.dart';

class RentabiliteCard extends StatelessWidget {
  final String titre;
  final double valeur;
  final String unite;
  final IconData icone;
  final Color couleur;

  const RentabiliteCard({
    super.key,
    required this.titre,
    required this.valeur,
    required this.unite,
    required this.icone,
    required this.couleur,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            Icon(icone, color: couleur, size: 32),
            const SizedBox(height: 8),
            Text(titre, textAlign: TextAlign.center),
            const SizedBox(height: 8),
            if (valeur.isFinite)
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: valeur),
                duration: const Duration(milliseconds: 800),
                curve: Curves.easeOut,
                builder: (context, value, child) {
                  return Text(
                    '${value.toStringAsFixed(2)} $unite',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: couleur,
                    ),
                  );
                },
              )
            else
              const Text('Impossible'),
          ],
        ),
      ),
    );
  }
}
