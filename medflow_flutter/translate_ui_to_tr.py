#!/usr/bin/env python3
import os

TRANSLATIONS = {
    # profile_screen.dart
    'Profile saved to your device. This data is never sent to the server.': 'Profil cihazınıza kaydedildi. Bu veriler asla sunucuya gönderilmez.',
    'Patient Profile': 'Hasta Profili',
    'Stored only on your device': 'Yalnızca cihazınızda saklanır',
    'In accordance with GDPR, your health data is sensitive personal data. ': 'KVKK Madde 6 uyarınca sağlık verileriniz özel nitelikli kişisel veridir. ',
    'This information is used solely for on-device clinical synthesis and ': 'Bu bilgiler yalnızca cihaz üstü klinik sentez için kullanılır ve ',
    'is never transmitted to any server.': 'hiçbir sunucuya iletilmez.',
    'Demographics': 'Demografik Bilgiler',
    'Full Name': 'Ad Soyad',
    'Age': 'Yaş',
    'Weight (kg)': 'Kilo (kg)',
    'Gender': 'Cinsiyet',
    'Organ Functions': 'Organ Fonksiyonları',
    'Kidney Function': 'Böbrek Fonksiyonu',
    'Liver Function': 'Karaciğer Fonksiyonu',
    'Chronic Diseases': 'Kronik Hastalıklar',
    'Allergies': 'Alerjiler',
    'Add Allergy': 'Alerji Ekle',
    'Save Profile': 'Profili Kaydet',
    'E.g., Penicillin, Aspirin...': 'Örn: Penisilin, Aspirin...',
    'Cancel': 'İptal',
    'Add': 'Ekle',
    'Search for chronic diseases...': 'Kronik hastalık ara...',

    # home_screen.dart
    'Search Drug': 'İlaç Ara',
    'Analysis History': 'Geçmiş Analizler',
    'Settings': 'Ayarlar',
    'GDPR Compliant\\nData stays on your device': 'KVKK & GDPR Uyumlu\\nVeriler cihazınızda kalır',
    'Soon': 'Yakında',
    'Profile': 'Profil',
    'Search drug name, active ingredient or class...': 'İlaç adı, etken madde veya sınıf ara...',
    'No results': 'Sonuç yok',
    'Search for drugs to analyze': 'Sorgulamak istediğiniz ilaçları arayın',
    'Selected Drugs': 'Seçilen İlaçlar',
    ' DRUGS TO ANALYZE': ' İLACI ANALİZ ET',
    'Loading drug database...': 'İlaç veri tabanı yükleniyor...',
    'Could not connect to server': 'Sunucuya Bağlanılamadı',
    'Make sure the Backend API is running.': 'Backend API çalıştığından emin olun.',
    'Try Again': 'Tekrar Dene',
    ' Analysis': ' Analiz',

    # analysis_screen.dart
    'CRITICAL WARNING': 'KRİTİK UYARI',
    'CAUTION': 'DİKKAT',
    'MONITORING REQUIRED': 'İZLEM GEREKLİ',
    'SAFE': 'GÜVENLİ',
    '🛑 CRITICAL POLYPHARMACY WARNING: Concurrent use of $drugCount drugs detected. ': '🛑 KRİTİK POLİFARMASİ UYARISI: Aynı anda $drugCount ilaç kullanımı tespit edildi. ',
    'This level of polypharmacy exponentially increases the risk of adverse reactions. ': 'Bu düzeyde çoklu ilaç kullanımı advers reaksiyon riskini katlanarak artırır. ',
    'Clinical pharmacist consultation is strongly recommended.': 'Klinik eczacı konsültasyonu şiddetle önerilir.',
    '⚠️ POLYPHARMACY WARNING: Concurrent use of $drugCount drugs detected. ': '⚠️ POLİFARMASİ UYARISI: Aynı anda $drugCount ilaç kullanımı tespit edildi. ',
    'Using 5 or more drugs simultaneously increases the risk of unexpected interactions. ': '5 ve üzeri eş zamanlı ilaç kullanımı beklenmedik etkileşim riskini artırır. ',
    'Regular medication review under physician supervision is recommended.': 'Hekim gözetiminde düzenli ilaç gözden geçirmesi önerilir.',
    '⚠️ SAME CLASS WARNING: ${entry.value.join(", ")} belong to the same pharmacological class ': '⚠️ AYNI SINIF UYARISI: ${entry.value.join(", ")} ilaçları aynı farmakolojik sınıfa ',
    '(${entry.key}). Concurrent use increases the risk of adverse effects.': '(${entry.key}) aittir. Eş zamanlı kullanım advers etki riskini artırır.',
    '🛑 AGE RESTRICTION: ${drug.brandName} (${drug.genericName}) ': '🛑 YAŞ KISITLAMASI: ${drug.brandName} (${drug.genericName}) ',
    'is not suitable for patients under ${drug.minAge} years of age. ': '${drug.minAge} yaş altı hastalarda kullanıma uygun değildir. ',
    'Your profile age: ${profile.age}. Pediatric alternatives should be considered.': 'Profilinizdeki yaş: ${profile.age}. Pediatrik alternatif değerlendirilmelidir.',
    '⚠️ Your profile information is incomplete. Please fill out your profile for a personalized analysis.': '⚠️ Profil bilgileriniz eksik. Kişiselleştirilmiş analiz için lütfen profilinizi doldurun.',
    'INFO:': 'BİLGİ:',
    'Clinical Analysis Report': 'Klinik Analiz Raporu',
    'Interaction Risk: ': 'Etkileşim Riski: ',
    'Drug Interactions': 'İlaç Etkileşimleri',
    'On-Device Synthesis': 'Cihaz Üstü Sentez',
    'AI Synthesis': 'Yapay Zekâ Sentezi',
    'No Risk Found': 'Risk Bulunamadı',
    'No major interaction has been reported for this drug combination.': 'Bu ilaç kombinasyonu için bilinen bir majör etkileşim raporlanmamıştır.',
    'Interaction Mechanism': 'Etkileşim Mekanizması',
    'Recommended Action': 'Tavsiye Edilen Aksiyon',
    'Personalized Clinical Synthesis': 'Kişiselleştirilmiş Klinik Sentez',
    "On-Device Synthesis processes the patient's chronic disease, age, and organ function data locally WITHOUT SENDING it to the server, generating personalized contraindication and safety warnings.": "Cihaz Üstü Sentez, girmiş olduğunuz hastanın kronik hastalık, yaş ve organ fonksiyon verilerini sunucuya GÖNDERMEDEN cihazınızda işleyerek size özel kontrendikasyon ve güvenlik uyarıları üretir.",
    'Profile Data Matches': 'Profil Verisi Eşleşmeleri',
    'Appears Safe': 'Güvenli Görünüyor',
    'No contraindications conflicting with your profile were detected.': 'Profilinizle çelişen bir kontrendikasyon tespit edilmedi.',
    'AI Analysis Report': 'Yapay Zekâ Analiz Raporu',
    'This report was generated by the Llama-3 model and does not constitute medical advice.': 'Bu rapor Llama-3 modeli tarafından oluşturulmuştur ve tıbbi tavsiye yerine geçmez.',
    'Detailed Report': 'Detaylı Rapor',
    'Data Sources': 'Veri Kaynakları',
    'Analysis Time: ': 'Analiz Süresi: ',
}

def process_file(filepath):
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    for en, tr in TRANSLATIONS.items():
        content = content.replace(en, tr)
        
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)

base_dir = '/Users/niyazimertisiksal/Medfect/medflow_flutter/lib/screens'
for filename in ['profile_screen.dart', 'home_screen.dart', 'analysis_screen.dart']:
    process_file(os.path.join(base_dir, filename))

print("Flutter UI translation back to TR complete.")
