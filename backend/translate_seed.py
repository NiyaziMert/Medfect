#!/usr/bin/env python3
import json

with open("contraindications_seed.json", "r", encoding="utf-8") as f:
    contras = json.load(f)

translations = {
    "Mide Ülseri": "Peptic Ulcer",
    "Böbrek Yetmezliği": "Renal Impairment",
    "Karaciğer Yetmezliği": "Hepatic Impairment",
    "Astım": "Asthma",
    "Epilepsi": "Epilepsy",
    "Gut": "Gout",
    "Hipertansiyon": "Hypertension",
    "Kalp Yetmezliği": "Heart Failure",
    "Diyabet (Tip 2)": "Diabetes (Type 2)",
    "Kronik Bronşit": "Chronic Bronchitis",
    "Tiroid Hastalığı": "Thyroid Disease",
    "Depresyon": "Depression",
    "Anksiyete Bozukluğu": "Anxiety Disorder"
}

updated = 0
for c in contras:
    cond = c.get("condition")
    if cond in translations:
        c["condition"] = translations[cond]
        updated += 1

with open("contraindications_seed.json", "w", encoding="utf-8") as f:
    json.dump(contras, f, ensure_ascii=False, indent=2)

print(f"Translated {updated} contraindications to English.")
