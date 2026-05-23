import os

fixes = {
    'UserProfil': 'UserProfile',
    'AnalizResponse': 'AnalysisResponse',
    '_ProfilScreenState': '_ProfileScreenState',
    'minYaş': 'minAge',
    'userYaş': 'userAge',
    '_userProfil': '_userProfile',
    'ProfilScreen': 'ProfileScreen'
}

base_dir = '/Users/niyazimertisiksal/Medfect/medflow_flutter/lib/screens'
for filename in ['profile_screen.dart', 'home_screen.dart', 'analysis_screen.dart']:
    filepath = os.path.join(base_dir, filename)
    if os.path.exists(filepath):
        with open(filepath, 'r', encoding='utf-8') as f:
            content = f.read()
        
        for bad, good in fixes.items():
            content = content.replace(bad, good)
            
        with open(filepath, 'w', encoding='utf-8') as f:
            f.write(content)

print("Fixed class and variable name typos.")
