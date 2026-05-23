#!/usr/bin/env python3
"""Add min_age restrictions to drugs that are not suitable for children."""
import json

with open("drugs_seed.json") as f:
    drugs = json.load(f)

# Map of drug classes/names to minimum age
AGE_RULES = {
    # NSAIDs - generally 12+ (some 15+)
    "Apranax": 12, "Apranax Fort": 15, "Majezik": 15, "Arveles": 18,
    "Voltaren": 14, "Voltaren SR": 18, "Cataflam": 14, "Dikloron": 14,
    "Etol": 18, "Etol Fort": 18, "Dexday": 18, "Dexiren": 18,
    "Melox": 15, "Tilcotil": 18, "Brexin": 18, "Nimelid": 12,
    # Opioids
    "Contramal": 18, "Tramadolor": 18, "Durogesic Flaster": 18,
    "Aldolan": 18,
    # Benzodiazepines
    "Xanax": 18, "Diazem": 18, "Rivotril": 18, "Notta": 18,
    # SSRIs/SNRIs
    "Paxil": 18, "Lustral": 18, "Cipralex": 18, "Citoles": 18,
    "Selectra": 18, "Faverin": 18, "Efexor": 18, "Duloxx": 18,
    "Prozac": 18, "Redepra": 18,
    # Antipsychotics
    "Seroquel": 18, "Zyprexa": 18, "Abilify": 18, "Cedrina": 18,
    "Leponex": 18, "Melleril": 18,
    # TCAs
    "Laroxyl": 18, "Anafranil": 18,
    # Beta-blockers
    "Beloc": 12, "Beloc ZOK": 12, "Concor": 12, "Vasoxen": 12,
    # ACE Inhibitors / ARBs
    "Delix": 18, "Kapril": 18, "Coversyl": 18, "Karvea": 18,
    "Atacand": 18, "Olmetec": 18, "Co-Diovan": 18, "Comandor": 18,
    # Statins
    "Lipitor": 18, "Crestor": 18, "Ator": 18, "Rosuvas": 18,
    "Lescol": 18,
    # Diabetes
    "Diamicron": 18, "Amaryl": 18, "Januvia": 18,
    "Diaformin": 18, "Glifor": 18, "Matofin": 18, "Glucophage": 18,
    "Jardiance": 18, "Forxiga": 18, "Galvus": 18,
    # Anticoagulants
    "Coumadin": 18, "Xarelto": 18, "Eliquis": 18, "Pradaxa": 18,
    "Lovenox": 18, "Oxapar": 18,
    # Fluoroquinolones - contraindicated in children (tendon damage)
    "Cipro": 18, "Siprobel": 18, "Tavanic": 18, "Factive": 18,
    # Tetracyclines - teeth staining in children
    "Tetradox": 8, "Monodox": 8,
    # Corticosteroids (systemic)
    "Deltacortril": 12, "Prednol": 12, "Dekort": 12,
    # Retinoids
    "Roaccutane": 12,
    # CNS stimulants
    "Ritalin": 6, "Concerta": 6,
    # ED drugs
    "Viagra": 18, "Cialis": 18, "Levitra": 18,
    # Oral contraceptives
    "Yasmin": 15, "Diane-35": 15,
    # Triptans
    "Relpax": 18, "Maxalt": 18, "Zomig": 18, "Avamigran": 18,
    # Muscle relaxants
    "Sirdalud": 18, "Muscoflex": 15, "Muscoril": 15,
    # Immunosuppressants
    "Methotrexate": 18, "Imuran": 18, "Sandimmun Neoral": 18,
    "Prograf": 18,
    # PPI (some)
    "Nexium": 12, "Lansor": 15, "Pantpas": 18, "Pulcet": 15,
    # Prokinetics
    "Motilium": 12,
    # Antiemetics
    "Metpamid": 18,
    # Bisphosphonates
    "Bonviva": 18, "Fosamax": 18,
    # Biologics
    "Humira": 18, "Enbrel": 18, "Remicade": 18, "Cosentyx": 18,
    # Wellbutrin
    "Wellbutrin": 18,
    # Remeron
    "Remeron": 18,
    # MS
    "Copaxone": 18, "Gilenya": 18,
}

updated = 0
for drug in drugs:
    name = drug["brand_name"]
    if name in AGE_RULES:
        drug["min_age"] = AGE_RULES[name]
        updated += 1
    elif "min_age" not in drug:
        drug["min_age"] = 0

with open("drugs_seed.json", "w", encoding="utf-8") as f:
    json.dump(drugs, f, ensure_ascii=False, indent=2)

print(f"Yaş kısıtlaması eklenen: {updated}, Toplam ilaç: {len(drugs)}")
