import os

base_dir = '/Users/niyazimertisiksal/Medfect/medflow_flutter/lib/screens'
for filename in ['profile_screen.dart', 'home_screen.dart', 'analysis_screen.dart']:
    filepath = os.path.join(base_dir, filename)
    with open(filepath, 'r', encoding='utf-8') as f:
        content = f.read()
    
    # Fix the typo
    content = content.replace('UserProfilee', 'UserProfile')
    content = content.replace('ProfileeScreen', 'ProfileScreen')
    
    with open(filepath, 'w', encoding='utf-8') as f:
        f.write(content)
