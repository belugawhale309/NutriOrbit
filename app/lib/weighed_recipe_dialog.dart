import 'package:flutter/material.dart';

import 'food_diary.dart';

class WeighedRecipeDialog extends StatefulWidget {
  const WeighedRecipeDialog({
    required this.catalog,
    this.initialTitle = '',
    super.key,
  });

  final List<CatalogFood> catalog;
  final String initialTitle;

  @override
  State<WeighedRecipeDialog> createState() => _WeighedRecipeDialogState();
}

class _IngredientDraft {
  CatalogFood? food;
  double? grams;
}

class _WeighedRecipeDialogState extends State<WeighedRecipeDialog> {
  final _form = GlobalKey<FormState>();
  final _ingredients = [_IngredientDraft()];
  late String _title = widget.initialTitle;
  double? _yield;

  void _save() {
    if (!_form.currentState!.validate()) return;
    Navigator.pop(
      context,
      WeighedRecipe(
        title: _title,
        ingredients: [
          for (final item in _ingredients)
            (food: item.food!, grams: item.grams!),
        ],
        cookedGrams: _yield!,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      scrollable: true,
      title: const Text('New weighed recipe'),
      content: Form(
        key: _form,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'Match each ingredient to its preparation and weigh it in grams. '
              'Include oil, accompaniments, and everything else you eat.',
            ),
            TextFormField(
              initialValue: widget.initialTitle,
              decoration: const InputDecoration(labelText: 'Recipe name'),
              textCapitalization: TextCapitalization.sentences,
              maxLength: 80,
              onChanged: (value) => _title = value,
              validator: (value) => WeighedRecipe.validTitle(value ?? '')
                  ? null
                  : 'Enter a recipe name up to 80 characters.',
            ),
            for (final (index, ingredient) in _ingredients.indexed)
              Column(
                key: ObjectKey(ingredient),
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Divider(),
                  DropdownButtonFormField<CatalogFood>(
                    initialValue: ingredient.food,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: 'Ingredient ${index + 1}',
                    ),
                    items: [
                      for (final food in widget.catalog)
                        DropdownMenuItem(
                          value: food,
                          child: Text(
                            food.title,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (food) => setState(() => ingredient.food = food),
                    validator: (food) =>
                        food == null ? 'Select an ingredient.' : null,
                  ),
                  if (ingredient.food case final food?)
                    Text('${food.description} · FDC ${food.id}'),
                  TextFormField(
                    decoration: InputDecoration(
                      labelText: 'Ingredient ${index + 1} grams',
                    ),
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (value) =>
                        ingredient.grams = double.tryParse(value.trim()),
                    validator: (_) => FoodDiary.validPortion(ingredient.grams)
                        ? null
                        : 'Enter more than 0 and up to 10,000 g.',
                  ),
                  if (_ingredients.length > 1)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: () =>
                            setState(() => _ingredients.remove(ingredient)),
                        child: Text('Remove ingredient ${index + 1}'),
                      ),
                    ),
                ],
              ),
            if (_ingredients.length < WeighedRecipe.maxIngredients)
              Align(
                alignment: Alignment.centerLeft,
                child: TextButton.icon(
                  onPressed: () =>
                      setState(() => _ingredients.add(_IngredientDraft())),
                  icon: const Icon(Icons.add),
                  label: const Text('Add ingredient'),
                ),
              ),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Cooked yield in grams',
                helperText: 'Weigh the entire finished recipe.',
                helperMaxLines: 2,
              ),
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              onChanged: (value) => _yield = double.tryParse(value.trim()),
              validator: (_) => WeighedRecipe.validYield(_yield)
                  ? null
                  : 'Enter a cooked yield from 1 to 10,000 g.',
            ),
            const SizedBox(height: 12),
            const Text(
              'Estimates assume the listed ingredients are retained. '
              'Draining liquid or discarding oil can change the result.',
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        FilledButton(onPressed: _save, child: const Text('Save recipe')),
      ],
    );
  }
}
