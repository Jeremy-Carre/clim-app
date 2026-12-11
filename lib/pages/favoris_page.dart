import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../providers/favoris_provider.dart';
import '../providers/location_provider.dart';

class FavorisPage extends StatelessWidget {
  const FavorisPage({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FavorisProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mes lieux favoris'),
      ),
      body: provider.chargement
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : provider.favoris.isEmpty
              ? const Center(
                  child: Text('Aucun lieu favori pour le moment.'),
                )
              : ListView.builder(
                  itemCount: provider.favoris.length,
                  itemBuilder: (context, index) {
                    final lieu = provider.favoris[index];

                    return ListTile(
                      leading: const Icon(
                        Icons.location_on,
                        color: Colors.red,
                      ),
                      title: Text(lieu.nom),
                      subtitle: Text(
                        '${lieu.latitude.toStringAsFixed(4)}, '
                        '${lieu.longitude.toStringAsFixed(4)}',
                      ),
                      onTap: () {
                        context.read<LocationProvider>().setLocationValues(
                            latitude: lieu.latitude,
                            longitude: lieu.longitude,
                            name: lieu.nom,
                            );
                            Navigator.of(context).pop();
                            },
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline),
                        tooltip: 'Supprimer des favoris',
                        onPressed: () async {
                          await context
                              .read<FavorisProvider>()
                              .supprimerFavori(lieu);

                          if (!context.mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Favori supprimé.'),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
    );
  }
}
