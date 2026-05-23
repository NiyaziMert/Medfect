#!/usr/bin/env python3
import os

TRANSLATIONS = {
    # profile_screen.dart
    'Profil cihazınıza kaydedildi. Bu veriler asla sunucuya gönderilmez.': 'Profile saved to your device. This data is never sent to the server.',
    'Hasta Profili': 'Patient Profile',
    'Yalnızca cihazınızda saklanır': 'Stored only on your device',
    'KVKK Madde 6 uyarınca sağlık verileriniz özel nitelikli kişisel veridir. ': 'In accordance with GDPR, your health data is sensitive personal data. ',
    'Bu bilgiler yalnızca cihaz üstü klinik sentez için kullanılır ve ': 'This information is used solely for on-device clinical synthesis and ',
    'hiçbir sunucuya iletilmez.': 'is never transmitted to any server.',
    'Demografik Bilgiler': 'Demographics',
    'Ad Soyad': 'Full Name',
    'Yaş': 'Age',
    'Kilo (kg)': 'Weight (kg)',
    'Cinsiyet': 'Gender',
    'Organ Fonksiyonları': 'Organ Functions',
    'Böbrek Fonksiyonu': 'Kidney Function',
    'Karaciğer Fonksiyonu': 'Liver Function',
    'Kronik Hastalıklar': 'Chronic Diseases',
    'Alerjiler': 'Allergies',
    'Alerji Ekle': 'Add Allergy',
    'Profili Kaydet': 'Save Profile',
    'Örn: Penisilin, Aspirin...': 'E.g., Penicillin, Aspirin...',
    'İptal': 'Cancel',
    'Ekle': 'Add',

    # home_screen.dart
    'İlaç Ara': 'Search Drug',
    'Geçmiş Analizler': 'Analysis History',
    'Ayarlar': 'Settings',
    'KVKK & GDPR Uyumlu\\nVeriler cihazınızda kalır': 'GDPR Compliant\\nData stays on your device',
    'Yakında': 'Soon',
    'Profil': 'Profile',
    'İlaç adı, etken madde veya sınıf ara...': 'Search drug name, active ingredient or class...',
    'Sonuç yok': 'No results',
    'Sorgulamak istediğiniz ilaçları arayın': 'Search for drugs to analyze',
    'Seçilen İlaçlar': 'Selected Drugs',
    ' İLACI ANALİZ ET': ' DRUGS TO ANALYZE',
    'İlaç veri tabanı yükleniyor...': 'Loading drug database...',
    'Sunucuya Bağlanılamadı': 'Could not connect to server',
    'Backend API çalıştığından emin olun.': 'Make sure the Backend API is running.',
    'Tekrar Dene': 'Try Again',
    ' Analiz': ' Analysis',

    # analysis_screen.dart
    'KRİTİK UYARI': 'CRITICAL WARNING',
    'DİKKAT': 'CAUTION',
    'İZLEM GEREKLİ': 'MONITORING REQUIRED',
    'GÜVENLİ': 'SAFE',
    '🛑 KRİTİK POLİFARMASİ UYARISI: Aynı anda $drugCount ilaç kullanımı tespit edildi. ': '🛑 CRITICAL POLYPHARMACY WARNING: Concurrent use of $drugCount drugs detected. ',
    'Bu düzeyde çoklu ilaç kullanımı advers reaksiyon riskini katlanarak artırır. ': 'This level of polypharmacy exponentially increases the risk of adverse reactions. ',
    'Klinik eczacı konsültasyonu şiddetle önerilir.': 'Clinical pharmacist consultation is strongly recommended.',
    '⚠️ POLİFARMASİ UYARISI: Aynı anda $drugCount ilaç kullanımı tespit edildi. ': '⚠️ POLYPHARMACY WARNING: Concurrent use of $drugCount drugs detected. ',
    '5 ve üzeri eş zamanlı ilaç kullanımı beklenmedik etkileşim riskini artırır. ': 'Using 5 or more drugs simultaneously increases the risk of unexpected interactions. ',
    'Hekim gözetiminde düzenli ilaç gözden geçirmesi önerilir.': 'Regular medication review under physician supervision is recommended.',
    '⚠️ AYNI SINIF UYARISI: ${entry.value.join(", ")} ilaçları aynı farmakolojik sınıfa ': '⚠️ SAME CLASS WARNING: ${entry.value.join(", ")} belong to the same pharmacological class ',
    '(${entry.key}) aittir. Eş zamanlı kullanım advers etki riskini artırır.': '(${entry.key}). Concurrent use increases the risk of adverse effects.',
    '🛑 YAŞ KISITLAMASI: ${drug.brandName} (${drug.genericName}) ': '🛑 AGE RESTRICTION: ${drug.brandName} (${drug.genericName}) ',
    '${drug.minAge} yaş altı hastalarda kullanıma uygun değildir. ': 'is not suitable for patients under ${drug.minAge} years of age. ',
    'Profilinizdeki yaş: ${profile.age}. Pediatrik alternatif değerlendirilmelidir.': 'Your profile age: ${profile.age}. Pediatric alternatives should be considered.',
    '⚠️ Profil bilgileriniz eksik. Kişiselleştirilmiş analiz için lütfen profilinizi doldurun.': '⚠️ Your profile information is incomplete. Please fill out your profile for a personalized analysis.',
    'BİLGİ:': 'INFO:',
    'Klinik Analiz Raporu': 'Clinical Analysis Report',
    'Etkileşim Riski: ': 'Interaction Risk: ',
    'İlaç Etkileşimleri': 'Drug Interactions',
    'Cihaz Üstü Sentez': 'On-Device Synthesis',
    'Yapay Zekâ Sentezi': 'AI Synthesis',
    'Risk Bulunamadı': 'No Risk Found',
    'Bu ilaç kombinasyonu için bilinen bir majör etkileşim raporlanmamıştır.': 'No major interaction has been reported for this drug combination.',
    'Etkileşim Mekanizması': 'Interaction Mechanism',
    'Tavsiye Edilen Aksiyon': 'Recommended Action',
    'Kişiselleştirilmiş Klinik Sentez': 'Personalized Clinical Synthesis',
    'Cihaz Üstü Sentez, girmiş olduğunuz hastanın kronik hastalık, yaş ve organ fonksiyon verilerini sunucuya GÖNDERMEDEN cihazınızda işleyerek size özel kontrendikasyon ve güvenlik uyarıları üretir.': "On-Device Synthesis processes the patient's chronic disease, age, and organ function data locally WITHOUT SENDING it to the server, generating personalized contraindication and safety warnings.",
    'Profil Verisi Eşleşmeleri': 'Profile Data Matches',
    'Güvenli Görünüyor': 'Appears Safe',
    'Profilinizle çelişen bir kontrendikasyon tespit edilmedi.': 'No contraindications conflicting with your profile were detected.',
    'Yapay Zekâ Analiz Raporu': 'AI Analysis Report',
    'Bu rapor Llama-3 modeli tarafından oluşturulmuştur ve tıbbi tavsiye yerine geçmez.': 'This report was generated by the Llama-3 model and does not constitute medical advice.',
    'Detaylı Rapor': 'Detailed Report',
    'Veri Kaynakları': 'Data Sources',
    'Analiz Süresi: ': 'Analysis Time: ',
    
    # Extra translations
    'Böbrek': 'Renal',
    'Karaciğer': 'Hepatic',
    'Hata: ': 'Error: '
}

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    for tr, en in TRANSLATIONS.items():
        content = content.replace(tr, en)
        
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

base_dir = '/Users/niyazimertisiksal/Medfect/medflow_flutter/lib/screens'
for filename in ['profile_screen.dart', 'home_screen.dart', 'analysis_screen.dart']:
    process_file(os.path.join(base_dir, filename))

print("Flutter UI translation complete.")
