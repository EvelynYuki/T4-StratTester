import os
import shutil

MAPS = {
    "Nacht Der Untoten":    "prototype",
    "Verruckt":             "asylum",
    "Shi No Numa":          "sumpf",
    "Der Riese":            "factory",
}

CWD = os.path.dirname(os.path.abspath(__file__))
RAW_DIR = os.path.abspath(os.path.join(CWD, "..", "raw"))
MODS_DIR = os.path.abspath(os.path.join(CWD, "..", "mods"))

COMMON_DIR = os.path.join(CWD, "st_common")
OVERRIDES_DIR = os.path.join(CWD, "st_overrides")

def copy_tree(src, dst):
    if not os.path.exists(src):
        print(f"WARNING: {src} does not exist, skipping.")
        return
    for root, _, files in os.walk(src):
        rel = os.path.relpath(root, src)
        target_root = os.path.join(dst, rel) if rel != "." else dst
        os.makedirs(target_root, exist_ok=True)
        for f in files:
            shutil.copy2(os.path.join(root, f), os.path.join(target_root, f))

def main():
    print("Which map do you want to preprocess?")
    for i, (name, key) in enumerate(MAPS.items(), start=1):
        print(f"{i}. {name} ({key})")

    choice = input("Enter map: ").strip()
    try:
        idx = int(choice) - 1
        map_name, map_id = list(MAPS.items())[idx]
    except (ValueError, IndexError):
        print("Invalid choice.")
        return

    print(f"\nPreprocessing for {map_name} ({map_id})…")

    mod_target = os.path.join(MODS_DIR, f"{map_id}_strattester")

    if os.path.exists(mod_target):
        print(f"Cleaning {mod_target}")
        shutil.rmtree(mod_target)

    print(f"Copying into {RAW_DIR}")
    copy_tree(COMMON_DIR, RAW_DIR)
    copy_tree(os.path.join(OVERRIDES_DIR, map_id), RAW_DIR)

    print(f"Copying into {mod_target}")
    copy_tree(COMMON_DIR, mod_target)
    copy_tree(os.path.join(OVERRIDES_DIR, map_id), mod_target)

    print("\nRaw and mod folders copied successfully.")

if __name__ == "__main__":
    main()