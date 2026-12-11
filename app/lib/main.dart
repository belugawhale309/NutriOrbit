import 'package:flutter/material.dart';

import 'hydration_log.dart';

void main() => runApp(const NutriOrbit());

class NutriOrbit extends StatelessWidget {
  const NutriOrbit({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = ColorScheme.fromSeed(
      seedColor: const Color(0xff8ae8bc),
      brightness: Brightness.dark,
      surface: const Color(0xff101c24),
    );
    return MaterialApp(
      title: 'NutriOrbit',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorScheme: colors, useMaterial3: true),
      home: const OrbitHome(),
    );
  }
}

enum OrbitPage {
  today('Today', Icons.today_outlined),
  hydration('Hydration', Icons.water_drop_outlined);

  const OrbitPage(this.label, this.icon);
  final String label;
  final IconData icon;
}

class OrbitHome extends StatefulWidget {
  const OrbitHome({super.key});

  @override
  State<OrbitHome> createState() => _OrbitHomeState();
}

class _OrbitHomeState extends State<OrbitHome> {
  final _log = HydrationLog();
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  OrbitPage _page = OrbitPage.today;

  void _navigate(int index) => setState(() => _page = OrbitPage.values[index]);

  Future<void> _selectDate() async {
    final now = DateUtils.dateOnly(DateTime.now());
    final day = await showDatePicker(
      context: context,
      initialDate: _day,
      firstDate: DateTime(1900),
      lastDate: _day.isAfter(now) ? _day : now,
    );
    if (mounted && day != null) setState(() => _day = day);
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 780;
    final date = MaterialLocalizations.of(context).formatFullDate(_day);
    final total = _log.totalFor(_day);
    final today = _page == OrbitPage.today;
    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: EdgeInsets.all(wide ? 36 : 16),
          children: [
            Text(_page.label, style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: _selectDate,
                icon: const Icon(Icons.calendar_month_outlined),
                label: Text(date),
              ),
            ),
            const SizedBox(height: 24),
            _GlassPanel(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const ExcludeSemantics(child: _Orbit()),
                  const SizedBox(height: 24),
                  Text(
                    'Water logged',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Semantics(
                    liveRegion: true,
                    child: Text(
                      '$total mL',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                  ),
                  const SizedBox(height: 24),
                  if (today)
                    FilledButton.icon(
                      onPressed: () => _navigate(OrbitPage.hydration.index),
                      icon: const Icon(Icons.add),
                      label: const Text('Log water'),
                    )
                  else
                    Wrap(
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        for (final amount in [200, 500])
                          FilledButton(
                            onPressed: () =>
                                setState(() => _log.adjust(_day, amount)),
                            child: Text('Add $amount mL'),
                          ),
                        OutlinedButton(
                          onPressed: total == 0
                              ? null
                              : () => setState(() => _log.adjust(_day, -200)),
                          child: const Text('Remove up to 200 mL'),
                        ),
                      ],
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'This session’s entries clear when the app closes or reloads.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('NutriOrbit')),
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: _page.index,
              onDestinationSelected: _navigate,
              destinations: [
                for (final page in OrbitPage.values)
                  NavigationDestination(
                    icon: Icon(page.icon),
                    label: page.label,
                  ),
              ],
            ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xff182e35), Color(0xff101c24)],
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
          ),
        ),
        child: SafeArea(
          child: wide
              ? Row(
                  children: [
                    NavigationRail(
                      selectedIndex: _page.index,
                      onDestinationSelected: _navigate,
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final page in OrbitPage.values)
                          NavigationRailDestination(
                            icon: Icon(page.icon),
                            label: Text(page.label),
                          ),
                      ],
                    ),
                    Expanded(child: content),
                  ],
                )
              : content,
        ),
      ),
    );
  }
}

class _GlassPanel extends StatelessWidget {
  const _GlassPanel({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: const Color(0xf2263b45),
        border: Border.all(color: const Color(0xff476571)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x40000000),
            blurRadius: 32,
            offset: Offset(0, 16),
          ),
        ],
      ),
      child: Padding(padding: const EdgeInsets.all(24), child: child),
    );
  }
}

class _Orbit extends StatelessWidget {
  const _Orbit();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 88,
      height: 88,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          center: Alignment(-0.42, -0.55),
          radius: 0.95,
          colors: [Color(0xffe4fff6), Color(0xff83dbc4), Color(0xff204b68)],
          stops: [0, 0.42, 1],
        ),
        boxShadow: [BoxShadow(color: Color(0x6058dcb7), blurRadius: 24)],
      ),
    );
  }
}
