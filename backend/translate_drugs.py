#!/usr/bin/env python3
import json
import re

with open("drugs_seed.json", "r", encoding="utf-8") as f:
    drugs = json.load(f)

class_translations = {
    "Analjezik": "Analgesic",
    "Ağrı Kesici": "Painkiller",
    "Antibiyotik": "Antibiotic",
    "Antidepresan": "Antidepressant",
    "Antipsikotik": "Antipsychotic",
    "Antihipertansif": "Antihypertensive",
    "Antidiyabetik": "Antidiabetic",
    "Antihistaminik": "Antihistamine",
    "Anti-inflamatuar": "Anti-inflammatory",
    "Kas Gevşetici": "Muscle Relaxant",
    "Mide Koruyucu": "Gastric Protector",
    "Kan Sulandırıcı": "Blood Thinner",
    "Genel İlaç Sınıfı": "General Drug Class",
    "Proton Pompa İnhibitörü": "Proton Pump Inhibitor",
    "Antikoagülan": "Anticoagulant",
    "Statin": "Statin",
    "Beta Bloker": "Beta Blocker",
    "Kalsiyum Kanal Blokörü": "Calcium Channel Blocker",
    "Diüretik": "Diuretic"
}

effect_translations = {
    "Mide Bulantısı": "Nausea",
    "Baş Ağrısı": "Headache",
    "Karın Ağrısı": "Abdominal Pain",
    "Uyku Hali": "Drowsiness",
    "Kilo Alımı": "Weight Gain",
    "Kanamaya Eğilim": "Bleeding Tendency",
    "Kas Ağrısı": "Muscle Pain",
    "Kalp Çarpıntısı": "Palpitations",
    "Sersemlik": "Dizziness",
    "Bilinmiyor / Çoklu etki": "Unknown / Multiple effects",
    "Kurdeşen": "Hives",
    "İshal": "Diarrhea",
    "Kabızlık": "Constipation"
}

def translate_str(s, trans_dict):
    for k, v in trans_dict.items():
        # case insensitive replace?
        pattern = re.compile(re.escape(k), re.IGNORECASE)
        s = pattern.sub(v, s)
    return s

for drug in drugs:
    if "drug_class" in drug:
        drug["drug_class"] = translate_str(drug["drug_class"], class_translations)
    if "side_effects" in drug:
        new_effects = []
        for eff in drug["side_effects"]:
            new_effects.append(translate_str(eff, effect_translations))
        drug["side_effects"] = new_effects

with open("drugs_seed.json", "w", encoding="utf-8") as f:
    json.dump(drugs, f, ensure_ascii=False, indent=2)

print("Translated drugs_seed.json to English.")
