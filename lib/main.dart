import 'package:climapp/models/temperature_mods.dart';
import 'package:climapp/pages/fire_page.dart';
import 'package:climapp/pages/solar_page.dart';
import 'package:climapp/pages/temperature_page.dart';
import 'package:climapp/providers/temperature_mode_provider.dart';
import 'package:climapp/widgets/location_map.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:climapp/providers/location_provider.dart';
import 'package:climapp/providers/favoris_provider.dart';
import 'package:climapp/pages/favoris_page.dart';

import 'pages/rentabilite_page.dart';
import 'providers/solar_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocationProvider()),
        ChangeNotifierProvider(create: (_) => TemperatureModeProvider()),
        ChangeNotifierProvider(
          create: (_) => FavorisProvider()..chargerFavoris(),
        ),
        ChangeNotifierProvider(create: (_) => SolarProvider()),
      ],
      child: const MyApp(darkMode: false),
    ),
  );
}

class MyApp extends StatefulWidget {
  final bool darkMode;
  const MyApp({super.key, required this.darkMode});
  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late bool _darkMode;
  Icon navigationModIcon = Icon(Icons.dark_mode);
  String themText = 'Activer le mode sombre';
  int currentPageIndex = 0;
  void toogleNavigationTheme(bool value) {
    setState(() {
      navigationModIcon = (value)
          ? Icon(Icons.light_mode)
          : Icon(Icons.dark_mode);

      themText = (value) ? 'Activer le mode clair' : 'Activer le mode sombre';
      _darkMode = value;
    });
  }

  @override
  void initState() {
    super.initState();
    _darkMode = widget.darkMode;
  }

  @override
  Widget build(BuildContext context) {
    final temperatureProvider = context.watch<TemperatureModeProvider>();

    return MaterialApp(
      title: 'Clim-App',
      debugShowCheckedModeBanner: false,
      theme: _darkMode ? ThemeData.dark() : ThemeData.light(),
      home: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.blueGrey,
          title: const Text(
            "Clim-App",
            style: TextStyle(fontStyle: FontStyle.italic),
          ),
        ),
        drawer: Drawer(
          child: ListView(
            padding: .zero,
            children: <Widget>[
              const DrawerHeader(
                decoration: BoxDecoration(color: Colors.blueGrey),
                child: Text(
                  'Paramétres',
                  style: TextStyle(fontStyle: FontStyle.italic),
                ),
              ),
              SwitchListTile(
                title: Text(themText),
                value: _darkMode,
                onChanged: toogleNavigationTheme,
                secondary: navigationModIcon,
              ),
              ListTile(
                title: Text('Unité de température'),
                trailing: SegmentedButton(
                  segments: const <ButtonSegment<TemperatureMods>>[
                    ButtonSegment<TemperatureMods>(
                      value: TemperatureMods.celsius,
                      label: Text('°C'),
                    ),
                    ButtonSegment<TemperatureMods>(
                      value: TemperatureMods.fahrenheit,
                      label: Text('°F'),
                    ),
                  ],
                  selected: {temperatureProvider.mod},
                  onSelectionChanged: (selection) {
                    temperatureProvider.setMode(selection.first);
                  },
                ),
              ),
              Builder(
                //Builder sinon la page ne marchait pas
                builder: (context) => ListTile(
                  leading: const Icon(Icons.favorite),
                  title: const Text('Mes favoris'),
                  onTap: () {
                    Navigator.of(context).pop();
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const FavorisPage()),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        body: Column(
          children: [
            const Expanded(flex: 2, child: LocationMap()),
            Expanded(
              flex: 3,
              child: IndexedStack(
                index: currentPageIndex,
                children: [
                  TemperaturePage(title: 'Évolution des températures'),
                  FirePage(title: "Détections des incendies"),
                  SolarPage(title: "Production énergie solaire"),
                  RentabilitePage(title: 'Rentabilité solaire'),
                ],
              ),
            ),
          ],
        ),
        bottomNavigationBar: NavigationBar(
          onDestinationSelected: (int index) {
            setState(() {
              currentPageIndex = index;
            });
          },
          indicatorColor: Colors.blueGrey,
          selectedIndex: currentPageIndex,
          destinations: const <Widget>[
            NavigationDestination(
              selectedIcon: Icon(Icons.thermostat),
              icon: Icon(Icons.thermostat_outlined),
              label: 'Température',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.fire_extinguisher),
              icon: Icon(Icons.fire_extinguisher_outlined),
              label: 'Incendies',
            ),
            NavigationDestination(
              selectedIcon: Icon(Icons.solar_power),
              icon: Icon(Icons.solar_power_outlined),
              label: 'Solaire',
            ),
            NavigationDestination(
              icon: Icon(Icons.savings_outlined),
              selectedIcon: Icon(Icons.savings),
              label: 'Rentabilité',
            ),
          ],
        ),
      ),
    );
  }
}
