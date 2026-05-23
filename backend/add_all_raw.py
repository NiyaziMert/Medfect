#!/usr/bin/env python3
import json
import hashlib

def generate_rxcui(name):
    # Produce a unique numeric string for unknown RxCUIs
    return str(int(hashlib.sha1(name.encode('utf-8')).hexdigest(), 16))[:8]

with open("raw_drugs.txt", "r", encoding="utf-8") as f:
    lines = [line.strip() for line in f if line.strip()]

with open("drugs_seed.json", "r", encoding="utf-8") as f:
    drugs = json.load(f)

existing_brands = {d["brand_name"].lower(): d for d in drugs}

added = 0
for raw_name in lines:
    low_name = raw_name.lower()
    if low_name not in existing_brands:
        # Create a generic entry for this drug
        new_drug = {
            "brand_name": raw_name,
            "generic_name": raw_name + " (Etken Madde)", # Placeholder
            "drug_class": "Genel İlaç Sınıfı",
            "rxcui": generate_rxcui(raw_name),
            "atc": "A00",
            "side_effects": ["Bilinmiyor / Çoklu etki"],
            "min_age": 0
        }
        drugs.append(new_drug)
        existing_brands[low_name] = new_drug
        added += 1

with open("drugs_seed.json", "w", encoding="utf-8") as f:
    json.dump(drugs, f, ensure_ascii=False, indent=2)

print(f"Toplam eklenen yeni ilaç: {added}. Toplam ilaç sayısı: {len(drugs)}.")
