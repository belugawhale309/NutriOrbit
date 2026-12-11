#!/usr/bin/env python3
"""Build the NutriOrbit catalog subset from the USDA SR Legacy CSV archive."""

import argparse
import csv
import hashlib
import io
import json
import math
from pathlib import Path
import zipfile

ARCHIVE_SHA256 = "b80817294b8850530aaedf2e515c02593b1824f763a0ff356e5c2081643e6fd0"
FOODS = {
    "167747": ("Raw lemon juice", ["lemon juice"]),
    "168914": ("Cooked rice noodles", ["rice noodles"]),
    "168933": ("Dry semolina", ["rava", "sooji", "suji", "ரவை"]),
    "169655": ("Granulated sugar", ["sugar", "சர்க்கரை"]),
    "170000": ("Raw onion", ["onion", "வெங்காயம்"]),
    "170394": ("Boiled carrots", ["carrot", "கேரட்"]),
    "170397": ("Boiled cauliflower", ["gobi", "cauliflower", "காலிஃபிளவர்"]),
    "170420": ("Boiled green peas", ["matar", "green peas", "பட்டாணி"]),
    "170438": ("Boiled potato flesh", ["aloo", "potato", "உருளைக்கிழங்கு"]),
    "170457": ("Raw tomato", ["tomato", "தக்காளி"]),
    "170923": ("Cumin seed", ["jeera", "cumin", "சீரகம்"]),
    "171265": ("Whole milk, 3.25%", ["whole milk", "பால்"]),
    "171890": ("Brewed coffee", ["black coffee", "காபி"]),
    "173227": ("Brewed black tea", ["black tea", "தேநீர்"]),
    "174256": ("Raw dry mung beans", ["whole moong", "pachai payaru", "பச்சைப்பயறு"]),
    "174288": ("Chickpea flour", ["besan", "gram flour", "கடலை மாவு"]),
    "167763": ("Raw tamarind", ["tamarind pulp", "puli", "புளி"]),
    "168106": ("Papad", ["papadam", "appalam", "அப்பளம்"]),
    "168463": ("Boiled spinach", ["spinach", "pasalai keerai", "பசலைக்கீரை"]),
    "168871": ("Cooked millet", ["millet", "siruthaniyam", "சிறுதானியம்"]),
    "169229": ("Boiled eggplant", ["aubergine", "brinjal", "kathirikai", "கத்தரிக்காய்"]),
    "169261": ("Boiled okra", ["ladies finger", "vendakkai", "வெண்டைக்காய்"]),
    "169757": ("Cooked white rice", ["long-grain rice", "sadham", "சாதம்"]),
    "169997": ("Raw coriander leaves", ["cilantro", "kothamalli", "கொத்தமல்லி"]),
    "170169": ("Raw coconut meat", ["coconut flesh", "thengai", "தேங்காய்"]),
    "170929": ("Ground mustard seed", ["mustard", "kadugu", "கடுகு"]),
    "171016": ("Sesame cooking oil", ["gingelly oil", "nallennai", "நல்லெண்ணெய்"]),
    "171284": ("Plain whole-milk yogurt", ["yoghurt", "thayir", "தயிர்"]),
    "171844": ("Plain chapati or roti", ["chapathi", "roti", "சப்பாத்தி", "ரொட்டி"]),
    "171845": ("Plain naan", ["naan", "நான்"]),
    "172421": ("Boiled lentils", ["lentil", "paruppu", "பருப்பு"]),
    "172231": ("Ground turmeric", ["turmeric", "manjal", "மஞ்சள்"]),
    "172437": ("Boiled pigeon peas", ["red gram", "toor dal", "thuvaram paruppu", "துவரம் பருப்பு"]),
    "173424": ("Boiled eggs", ["hard-boiled egg", "cooked egg", "vegavaitha muttai", "முட்டை", "வேகவைத்த முட்டை"]),
    "173757": ("Boiled chickpeas", ["garbanzo", "chana", "kondakadalai", "கொண்டைக்கடலை"]),
    "174075": ("Whole-wheat chapati or roti", ["chapathi", "roti", "சப்பாத்தி", "ரொட்டி"]),
    "174076": ("Whole-wheat paratha", ["paratha", "பராத்தா"]),
    "174077": ("Whole-wheat naan", ["naan", "நான்"]),
    "174257": ("Boiled mung beans", ["whole green gram", "pasipayaru", "பாசிப்பயறு"]),
    "174284": ("Raw red lentils", ["masoor dal", "masoor", "மைசூர் பருப்பு"]),
}
NUTRIENTS = {
    "1008": "energyKcal",
    "1003": "proteinG",
    "1004": "fatG",
    "1005": "carbohydrateG",
    "1079": "fibreG",
    "1093": "sodiumMg",
}


def csv_rows(archive, file_name):
    matches = [name for name in archive.namelist() if Path(name).name == file_name]
    if len(matches) != 1:
        raise ValueError(f"Expected exactly one {file_name} in the archive")
    with archive.open(matches[0]) as stream:
        yield from csv.DictReader(io.TextIOWrapper(stream, encoding="utf-8-sig"))


def export(archive_path):
    with archive_path.open("rb") as stream:
        digest = hashlib.file_digest(stream, "sha256").hexdigest()
    if digest != ARCHIVE_SHA256:
        raise ValueError("The archive does not match the pinned USDA SR Legacy release")

    with zipfile.ZipFile(archive_path) as archive:
        descriptions = {
            row["fdc_id"]: row["description"]
            for row in csv_rows(archive, "food.csv")
            if row["fdc_id"] in FOODS
        }
        amounts = {food_id: {} for food_id in FOODS}
        for row in csv_rows(archive, "food_nutrient.csv"):
            food_id, nutrient_id = row["fdc_id"], row["nutrient_id"]
            if food_id in FOODS and nutrient_id in NUTRIENTS:
                name = NUTRIENTS[nutrient_id]
                if name in amounts[food_id]:
                    raise ValueError(f"Duplicate nutrient {name} for FDC {food_id}")
                amounts[food_id][name] = float(row["amount"])
        portions = {food_id: [] for food_id in FOODS}
        for row in csv_rows(archive, "food_portion.csv"):
            food_id = row["fdc_id"]
            if food_id not in portions:
                continue
            # SR Legacy uses the modifier column for these household units.
            label = row["modifier"]
            grams = float(row["gram_weight"])
            amount = float(row["amount"])
            if (not math.isfinite(amount) or amount <= 0 or row["measure_unit_id"] != "9999"
                    or row["portion_description"] or row["footnote"]
                    or not label.strip()
                    or not math.isfinite(grams) or not 0 < grams <= 10000):
                raise ValueError(f"Review portion {row['id']} for FDC {food_id}")
            portions[food_id].append({
                "id": int(row["id"]),
                "amount": amount,
                "unit": label,
                "grams": grams,
            })

    rows = []
    for food_id, (title, aliases) in FOODS.items():
        if amounts[food_id].keys() != set(NUTRIENTS.values()):
            raise ValueError(f"Missing nutrient data for FDC {food_id}")
        rows.append({
            "fdcId": int(food_id),
            "title": title,
            "description": descriptions[food_id],
            "aliases": aliases,
            "per100G": dict(sorted(amounts[food_id].items())),
            "portions": portions[food_id],
        })
    return rows


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    payload = export(args.archive)
    args.output.write_text(json.dumps(payload, indent=2, ensure_ascii=False, allow_nan=False) + "\n", encoding="utf-8")
