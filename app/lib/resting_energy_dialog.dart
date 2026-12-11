import 'package:flutter/material.dart';

import 'resting_energy.dart';

class RestingEnergyDialog extends StatefulWidget {
  const RestingEnergyDialog({super.key});

  @override
  State<RestingEnergyDialog> createState() => _RestingEnergyDialogState();
}

class _RestingEnergyDialogState extends State<RestingEnergyDialog> {
  final _form = GlobalKey<FormState>();
  final _age = TextEditingController();
  final _height = TextEditingController();
  final _weight = TextEditingController();
  RestingEnergyEquation? _equation;
  int? _estimate;
  bool _eligible = false;

  @override
  void dispose() {
    _age.dispose();
    _height.dispose();
    _weight.dispose();
    super.dispose();
  }

  void _calculate() {
    if (!_form.currentState!.validate()) return;
    setState(() {
      _estimate = estimateRestingEnergy(
        age: int.tryParse(_age.text.trim()),
        kg: double.tryParse(_weight.text.trim()),
        cm: double.tryParse(_height.text.trim()),
        equation: _equation!,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('Resting energy estimate'),
      content: Form(
        key: _form,
        onChanged: () {
          if (_estimate != null) setState(() => _estimate = null);
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'The Mifflin–St Jeor equation (1990) estimates energy use at rest. '
              'Daily intake also depends on activity and individual needs.',
            ),
            const SizedBox(height: 8),
            const Text(
              'Ask a clinician for guidance if you are pregnant, breastfeeding '
              'or have a medical condition that affects your nutrition needs.',
            ),
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(
                'I am 19–78 and none of those circumstances apply.',
              ),
              value: _eligible,
              onChanged: (value) => setState(() {
                _eligible = value ?? false;
                _estimate = null;
                if (!_eligible) {
                  _age.clear();
                  _height.clear();
                  _weight.clear();
                  _equation = null;
                }
              }),
            ),
            if (_eligible) ...[
              TextFormField(
                controller: _age,
                decoration: const InputDecoration(labelText: 'Age in years'),
                keyboardType: TextInputType.number,
                validator: (value) =>
                    isRestingEnergyAgeSupported(
                      int.tryParse((value ?? '').trim()),
                    )
                    ? null
                    : 'Enter an age from 19 to 78.',
              ),
              TextFormField(
                controller: _height,
                decoration: const InputDecoration(labelText: 'Height in cm'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) =>
                    isRestingEnergyHeightSupported(
                      double.tryParse((value ?? '').trim()),
                    )
                    ? null
                    : 'Enter a height from 120 to 230 cm.',
              ),
              TextFormField(
                controller: _weight,
                decoration: const InputDecoration(labelText: 'Weight in kg'),
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                validator: (value) =>
                    isRestingEnergyMassSupported(
                      double.tryParse((value ?? '').trim()),
                    )
                    ? null
                    : 'Enter a weight from 30 to 300 kg.',
              ),
              DropdownButtonFormField<RestingEnergyEquation>(
                initialValue: _equation,
                decoration: const InputDecoration(
                  labelText: 'Equation coefficient',
                ),
                items: [
                  for (final equation in RestingEnergyEquation.values)
                    DropdownMenuItem(
                      value: equation,
                      child: Text(equation.label),
                    ),
                ],
                onChanged: (value) => setState(() {
                  _equation = value;
                  _estimate = null;
                }),
                validator: (value) =>
                    value == null ? 'Select a coefficient.' : null,
              ),
            ],
            if (_estimate case final kcal?) ...[
              const SizedBox(height: 16),
              Semantics(
                liveRegion: true,
                child: Text('Estimated resting energy: $kcal kcal/day'),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Close'),
        ),
        FilledButton(
          onPressed: _eligible ? _calculate : null,
          child: const Text('Calculate'),
        ),
      ],
    );
  }
}
