#!/usr/bin/env python3
import json

with open("contraindications_seed.json", "r", encoding="utf-8") as f:
    contras = json.load(f)

# Add Aldactone (Spironolactone) for Böbrek Yetmezliği
new_contra = {
    "rxcui": "9997",
    "condition": "Böbrek Yetmezliği",
    "risk_level": "Contraindicated",
    "description": "Spironolactone is a potassium-sparing diuretic. In patients with severe renal impairment, it can cause rapid, life-threatening hyperkalemia."
}

# Check if already exists
exists = False
for c in contras:
    if c["rxcui"] == new_contra["rxcui"] and c["condition"] == new_contra["condition"]:
        exists = True
        break

if not exists:
    contras.append(new_contra)
    with open("contraindications_seed.json", "w", encoding="utf-8") as f:
        json.dump(contras, f, ensure_ascii=False, indent=2)
    print("Added Spironolactone contraindication.")
else:
    print("Spironolactone contraindication already exists.")
