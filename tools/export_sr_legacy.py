#!/usr/bin/env python3
"""Build the NutriOrbit catalog subset from the USDA SR Legacy CSV archive."""

import argparse
import csv
import hashlib
import io
import json
from pathlib import Path
import zipfile

ARCHIVE_SHA256 = "b80817294b8850530aaedf2e515c02593b1824f763a0ff356e5c2081643e6fd0"
FOODS = {
    "171844": ("Plain chapati or roti", ["chapathi", "roti", "சப்பாத்தி", "ரொட்டி"]),
    "171845": ("Plain naan", ["naan", "நான்"]),
    "172421": ("Boiled lentils", ["lentil", "paruppu", "பருப்பு"]),
    "172437": ("Boiled pigeon peas", ["red gram", "toor dal", "thuvaram paruppu", "துவரம் பருப்பு"]),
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
        })
    return rows


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("archive", type=Path)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    payload = export(args.archive)
    args.output.write_text(json.dumps(payload, indent=2, ensure_ascii=False, allow_nan=False) + "\n", encoding="utf-8")
