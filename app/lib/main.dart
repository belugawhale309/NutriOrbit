import 'package:flutter/material.dart';

import 'family_diary.dart';
import 'food_diary_page.dart';
import 'resting_energy_dialog.dart';
import 'nutrition_trends.dart';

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
      theme: ThemeData(
        colorScheme: colors,
        useMaterial3: true,
        fontFamilyFallback: const ['Noto Sans Tamil'],
      ),
      home: const OrbitHome(),
    );
  }
}

enum OrbitPage {
  today('Today', Icons.today_outlined),
  hydration('Hydration', Icons.water_drop_outlined),
  family('Family', Icons.people_outline),
  food('Food', Icons.restaurant_outlined),
  trends('Trends', Icons.bar_chart_outlined);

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
  final _family = FamilyDiary();
  FamilyProfile _profile = FamilyDiary.self;
  DateTime _day = DateUtils.dateOnly(DateTime.now());
  OrbitPage _page = OrbitPage.today;

  void _navigate(OrbitPage page) => setState(() => _page = page);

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

  Future<void> _addProfile() async {
    final profile = await showDialog<FamilyProfile>(
      context: context,
      builder: (_) => _ProfileDialog(family: _family),
    );
    if (mounted && profile != null) setState(() => _profile = profile);
  }

  Future<void> _removeProfile(FamilyProfile profile) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Remove ${profile.name}?'),
        content: const Text('This deletes their entries for this session.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Remove profile'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    setState(() {
      _family.remove(profile.id);
      if (_profile.id == profile.id) _profile = FamilyDiary.self;
    });
  }

  Widget _familyPage() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Align(
        alignment: Alignment.centerLeft,
        child: FilledButton.icon(
          onPressed: _addProfile,
          icon: const Icon(Icons.person_add_alt_1_outlined),
          label: const Text('Add profile'),
        ),
      ),
      const SizedBox(height: 16),
      if (_profile.role == ProfileRole.adult)
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton(
            onPressed: () => showDialog<void>(
              context: context,
              builder: (_) => const RestingEnergyDialog(),
            ),
            child: const Text('Estimate resting energy'),
          ),
        ),
      for (final profile in _family.profiles)
        ListTile(
          selected: _profile.id == profile.id,
          leading: Icon(
            profile.role == ProfileRole.child
                ? Icons.child_care_outlined
                : Icons.person_outline,
          ),
          title: Text(profile.name),
          subtitle: Text(
            profile.role == ProfileRole.child ? 'Child habits' : 'Adult diary',
          ),
          trailing: profile.id == FamilyDiary.self.id
              ? null
              : IconButton(
                  tooltip: 'Remove ${profile.name}',
                  onPressed: () => _removeProfile(profile),
                  icon: const Icon(Icons.delete_outline),
                ),
          onTap: () => setState(() => _profile = profile),
        ),
    ],
  );

  Widget _childHabit() => _GlassPanel(
    child: CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: const Text('Drank water'),
      value: _family.waterHabit(_profile.id, _day),
      onChanged: (value) => setState(
        () => _family.setWaterHabit(_profile.id, _day, value ?? false),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 780;
    final date = MaterialLocalizations.of(context).formatFullDate(_day);
    final isAdult = _profile.role == ProfileRole.adult;
    final total = isAdult ? _family.waterTotal(_profile.id, _day) : 0;
    final today = _page == OrbitPage.today;
    final pages = [
      for (final page in OrbitPage.values)
        if (isAdult || (page != OrbitPage.food && page != OrbitPage.trends))
          page,
    ];
    final content = Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 800),
        child: ListView(
          padding: EdgeInsets.all(wide ? 36 : 16),
          children: [
            Text(_page.label, style: Theme.of(context).textTheme.headlineLarge),
            const SizedBox(height: 12),
            if (_page == OrbitPage.family)
              _familyPage()
            else ...[
              Text(
                _profile.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: _selectDate,
                  icon: const Icon(Icons.calendar_month_outlined),
                  label: Text(date),
                ),
              ),
              const SizedBox(height: 24),
              if (_page == OrbitPage.food)
                FoodDiaryPage(date: _day, diary: _family.foodDiary(_profile.id))
              else if (_page == OrbitPage.trends)
                NutritionTrends(
                  endDate: _day,
                  diary: _family.foodDiary(_profile.id),
                )
              else if (!isAdult)
                _childHabit()
              else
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
                          onPressed: () => _navigate(OrbitPage.hydration),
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
                                onPressed: () => setState(
                                  () => _family.adjustWater(
                                    _profile.id,
                                    _day,
                                    amount,
                                  ),
                                ),
                                child: Text('Add $amount mL'),
                              ),
                            OutlinedButton(
                              onPressed: total == 0
                                  ? null
                                  : () => setState(
                                      () => _family.adjustWater(
                                        _profile.id,
                                        _day,
                                        -200,
                                      ),
                                    ),
                              child: const Text('Remove up to 200 mL'),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
            ],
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
              selectedIndex: pages.indexOf(_page),
              onDestinationSelected: (index) => _navigate(pages[index]),
              destinations: [
                for (final page in pages)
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
                      selectedIndex: pages.indexOf(_page),
                      onDestinationSelected: (index) => _navigate(pages[index]),
                      labelType: NavigationRailLabelType.all,
                      destinations: [
                        for (final page in pages)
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

class _ProfileDialog extends StatefulWidget {
  const _ProfileDialog({required this.family});
  final FamilyDiary family;

  @override
  State<_ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<_ProfileDialog> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  ProfileRole _role = ProfileRole.adult;
  bool _consented = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_form.currentState!.validate()) return;
    final profile = widget.family.add(
      name: _name.text,
      role: _role,
      hasConsent: _consented,
    );
    Navigator.pop(context, profile);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Add a family profile'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(labelText: 'Nickname'),
              maxLength: 40,
              validator: (input) => FamilyDiary.validateName(input ?? ''),
            ),
            DropdownButtonFormField<ProfileRole>(
              initialValue: _role,
              decoration: const InputDecoration(labelText: 'Profile type'),
              items: const [
                DropdownMenuItem(
                  value: ProfileRole.adult,
                  child: Text('Adult'),
                ),
                DropdownMenuItem(
                  value: ProfileRole.child,
                  child: Text('Child'),
                ),
              ],
              onChanged: (role) => setState(() {
                _role = role ?? ProfileRole.adult;
                _consented = false;
              }),
            ),
            const SizedBox(height: 12),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                _role == ProfileRole.adult
                    ? 'This adult agrees to a separate diary.'
                    : 'I am this child’s parent or guardian and agree to habit tracking.',
              ),
              value: _consented,
              onChanged: (value) => setState(() => _consented = value ?? false),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _consented ? _submit : null,
          child: const Text('Create profile'),
        ),
      ],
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
