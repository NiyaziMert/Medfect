#!/usr/bin/env python3
import json

diseases_en = [
    "Polycystic Ovary Syndrome (PCOS)", "Type 1 Diabetes", "Type 2 Diabetes", "Essential Hypertension", "Hypotension", "Chronic Renal Failure",
    "Chronic Hepatic Failure", "Fatty Liver Disease (NASH/NAFLD)", "Cirrhosis", "Asthma", "COPD", "Chronic Coronary Artery Disease",
    "Congestive Heart Failure", "Cardiac Arrhythmia", "Atrial Fibrillation", "Hypercholesterolemia", "Hypertriglyceridemia",
    "Hashimoto's Thyroiditis", "Graves' Disease (Hyperthyroidism)", "Hypothyroidism", "Rheumatoid Arthritis", "Osteoarthritis",
    "Ankylosing Spondylitis", "Systemic Lupus Erythematosus (SLE)", "Psoriasis", "Chronic Urticaria", "Atopic Dermatitis (Eczema)",
    "Celiac Disease", "Ulcerative Colitis", "Crohn's Disease", "Irritable Bowel Syndrome (IBS)", "Chronic Gastritis", "Peptic Ulcer",
    "GERD", "Migraine", "Cluster Headache", "Chronic Epilepsy", "Multiple Sclerosis (MS)", "Parkinson's Disease", "Alzheimer's Disease",
    "Vascular Dementia", "Major Depressive Disorder", "Generalized Anxiety Disorder", "Bipolar Disorder", "Schizophrenia", "Panic Disorder",
    "ADHD", "Chronic Insomnia", "Fibromyalgia", "Chronic Fatigue Syndrome", "Gout", "Osteoporosis", "Glaucoma", "Dry Eye Syndrome",
    "Macular Degeneration", "Chronic Sinusitis", "Allergic Rhinitis", "Chronic Venous Insufficiency", "Deep Vein Thrombosis (DVT)",
    "Peripheral Artery Disease", "Autoimmune Hepatitis", "Primary Sclerosing Cholangitis", "Chronic Pancreatitis", "Cystic Fibrosis",
    "Sarcoidosis", "Pulmonary Hypertension", "Chronic Anemia", "Thalassemia Minor", "Autoimmune Hemolytic Anemia", "Hemophilia",
    "Von Willebrand Disease", "ITP", "Essential Thrombocythemia", "Leukopenia", "Lymphedema", "Chronic Kidney Stone Disease",
    "Nephrotic Syndrome", "BPH (Enlarged Prostate)", "Chronic Prostatitis", "Overactive Bladder", "Chronic Cystitis", "Endometriosis",
    "Uterine Fibroids", "Premature Menopause", "Chronic Pelvic Pain Syndrome", "Addison's Disease", "Cushing's Syndrome", "Hyperparathyroidism",
    "Hypoparathyroidism", "Acromegaly", "Diabetes Insipidus", "Scleroderma", "Sjögren's Syndrome", "Behçet's Disease", "FMF", "Myasthenia Gravis",
    "ALS", "Huntington's Disease", "Essential Tremor", "Narcolepsy", "Restless Legs Syndrome", "Tinnitus", "Meniere's Disease",
    "Chronic Otitis Media", "Alopecia Areata", "Vitiligo", "Hidradenitis Suppurativa", "Raynaud's Phenomenon", "Chronic Venous Ulcer",
    "Sleep Apnea (OSAS)", "Barrett's Esophagus", "Gallstones", "Chronic Anal Fissure", "Hemorrhoids", "Atherosclerosis", "Chronic Myelitis",
    "Neuropathic Pain", "Spinal Stenosis", "Lumbar Disc Herniation", "Cervical Disc Herniation", "Paget's Disease", "Trigeminal Neuralgia"
]

dart_path = "/Users/niyazimertisiksal/Medfect/medflow_flutter/lib/models/user_profile.dart"
with open(dart_path, "r", encoding="utf-8") as f:
    dart_code = f.read()

import re
new_array_content = "  static const List<String> availableDiseases = [\n"
for d in diseases_en:
    # Use double quotes to prevent syntax errors with single quotes inside diseases like Crohn's
    new_array_content += f'    "{d}",\n'
new_array_content += "  ];"

dart_code = re.sub(r"  static const List<String> availableDiseases = \[.*?\];", new_array_content, dart_code, flags=re.DOTALL)

with open(dart_path, "w", encoding="utf-8") as f:
    f.write(dart_code)

print("Fixed quotes in Dart file.")
