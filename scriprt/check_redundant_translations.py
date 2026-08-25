import os
import re

# Path to your Flutter project root (edit this)
PROJECT_PATH = "../lib"

# File containing your translations (edit if needed)
TRANSLATIONS_FILE = os.path.join(PROJECT_PATH, "../lib/I10n/app_translations.dart")

def extract_persian_keys(file_path):
    """Extract all Persian keys from the 'fa' map in AppTranslations."""
    with open(file_path, "r", encoding="utf-8") as f:
        content = f.read()

    # Match Persian map keys (e.g., 'home': 'خانه',)
    pattern = re.compile(r"'(\w+)'\s*:\s*'[^']*'", re.UNICODE)
    
    # Narrow down to only the Persian map
    fa_section = re.search(r"'fa'\s*:\s*\{([\s\S]*?)\}", content)
    if not fa_section:
        print("❌ Couldn't find 'fa' section in translations file.")
        return []
    
    return pattern.findall(fa_section.group(1))

def count_key_references(project_path, key):
    """Count how many times a translation key appears in the project."""
    count = 0
    for root, _, files in os.walk(project_path):
        for file in files:
            if file.endswith((".dart", ".html", ".js", ".ts", ".yaml")):
                try:
                    with open(os.path.join(root, file), "r", encoding="utf-8") as f:
                        text = f.read()
                        # Match both 'key' and "key"
                        count += len(re.findall(rf"['\"]{re.escape(key)}['\"]", text))
                except Exception:
                    continue
    return count

def main():
    print("🔍 Scanning for redundant Persian translation keys...\n")

    keys = extract_persian_keys(TRANSLATIONS_FILE)
    if not keys:
        print("⚠️ No Persian keys found.")
        return

    for key in keys:
        refs = count_key_references(PROJECT_PATH, key)
        if refs < 3:
            print(f"⚠️ Key '{key}' is referenced only {refs} times → possibly redundant.")

    print("\n✅ Scan complete.")

if __name__ == "__main__":
    main()
