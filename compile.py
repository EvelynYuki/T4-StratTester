import os
import subprocess
import shutil

VERSION = "2.1"

MOD_NAMES = {
    "Nacht Der Untoten":    "prototype",
    "Verruckt":             "asylum",
    "Shi No Numa":          "sumpf",
    "Der Riese":            "factory",
}

CWD = os.path.dirname(os.path.abspath(__file__))
RAW_DIR = os.path.abspath(os.path.join(CWD, "..", "raw"))
ZONE_SOURCE_DIR = os.path.abspath(os.path.join(CWD, "..", "zone_source"))
MODS_DIR = os.path.abspath(os.path.join(CWD, "..", "mods"))
LINKER_PATH = os.path.join(CWD, "..", "bin", "linker_pc.exe")
_7ZIP_PATH = os.path.join(CWD, "..", "bin", "7za.exe")

MOD_LANGUAGE = "english"
ZONE_DIR = os.path.join(CWD, "..", "zone", MOD_LANGUAGE)
MOD_FF_PATH = os.path.join(ZONE_DIR, "mod.ff")

COMMON_DIR = os.path.join(CWD, "common")
OVERRIDES_DIR = os.path.join(CWD, "overrides")

LOCALAPPDATA = os.environ.get("LOCALAPPDATA") or ""
PLUTO_MODS_DIR = os.path.join(LOCALAPPDATA, "Plutonium", "storage", "t4", "mods")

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

def copy_mod_fastfile(mod_folder_name):
    target_path = os.path.join(MODS_DIR, mod_folder_name, "mod.ff")
    if not os.path.exists(MOD_FF_PATH):
        raise FileNotFoundError(f"Fastfile not found at {MOD_FF_PATH}. Did linker build succeed?")
    
    # remove old ones
    if os.path.exists(target_path):
        os.remove(target_path)
    
    shutil.copy2(MOD_FF_PATH, target_path)

# since the launcher did this before
# we have to replicate its behavior
def generate_iwd_listfile(mod_folder_name):
    mod_path = os.path.join(MODS_DIR, mod_folder_name)
    listfile_path = os.path.join(mod_path, f"{mod_folder_name}.files")
    lines = []

    for root, _, files in os.walk(mod_path):
        rel_root = os.path.relpath(root, mod_path)
        for f in files:
            # no fastfiles or iwds
            if f.lower() == "mod.ff" or f.lower().endswith(".iwd"):
                continue

            rel_path = f if rel_root == "." else os.path.join(rel_root, f)
            lines.append(rel_path)

    with open(listfile_path, "w", encoding="utf-8") as lf:
        lf.write("\n".join(lines))
        
    return listfile_path

def build_iwd(mod_folder_name):
    mod_path = os.path.join(MODS_DIR, mod_folder_name)
    iwd_path = os.path.join(mod_path, f"mod.iwd")

    # delete existing iwd of the same name
    if os.path.exists(iwd_path):
        os.remove(iwd_path)
    
    listfile_path = generate_iwd_listfile(mod_folder_name)
    print(f"Building mod.iwd")
    
    # the launcher uses 7zip to make iwds, as i expected
    # just copied the command from the launcher console
    subprocess.run(
        [
            _7ZIP_PATH,
            "a", iwd_path,
            "-tzip", "-r", f"@{os.path.basename(listfile_path)}"
        ],
        cwd=mod_path,
        check=True,
    )

# the activision folder is lame, steam is cheating any how
def move_to_pluto(mod_folder_name):
    destination_root = PLUTO_MODS_DIR
    pluto_mod_folder = os.path.join(destination_root, mod_folder_name)
    os.makedirs(destination_root, exist_ok=True)
    
    # remove the old mod folder
    if os.path.exists(pluto_mod_folder):
        shutil.rmtree(pluto_mod_folder)
        
    mod_path = os.path.join(MODS_DIR, mod_folder_name)
    ff_path = os.path.join(mod_path, "mod.ff")
    iwd_path = os.path.join(mod_path, f"mod.iwd")
    
    # create it and then copy mod.ff and mod.iwd to it
    os.makedirs(pluto_mod_folder, exist_ok=True)
    shutil.copy2(ff_path, pluto_mod_folder)
    shutil.copy2(iwd_path, pluto_mod_folder)

def build_mod(map_name, map_id):
    mod_folder_name = f"^5Strat Tester ^2- v{VERSION} - ^3{map_name}"
    mod_target = os.path.join(MODS_DIR, mod_folder_name)
    print(f"Preprocessing {mod_folder_name}\n")

    if os.path.exists(mod_target):
        shutil.rmtree(mod_target)

    # need to move these into zone_source
    mod_csv_path = os.path.join(OVERRIDES_DIR, map_id, "mod.csv")
    shutil.copy2(mod_csv_path, ZONE_SOURCE_DIR)

    # common and overrides need to go into raw/
    # i have no idea why waw linker does this
    copy_tree(COMMON_DIR, RAW_DIR)
    copy_tree(os.path.join(OVERRIDES_DIR, map_id), RAW_DIR)

    # common and overrides need to go into the mod folder as well
    # see this is actually something that makes sense
    copy_tree(COMMON_DIR, mod_target)
    copy_tree(os.path.join(OVERRIDES_DIR, map_id), mod_target)

    print("Copied to raw and mods successfully.\n")

    # now we can link it
    subprocess.run(
        [
            LINKER_PATH,
            "-nopause",
            "-language", MOD_LANGUAGE,
            "-moddir", mod_folder_name,
            "mod",
        ],
        cwd=CWD,
        check=True,
    )

    # for some reason the linker puts it in zone
    copy_mod_fastfile(mod_folder_name)
    build_iwd(mod_folder_name)
    move_to_pluto(mod_folder_name)

def main():
    print("Which mod do you want to build?\n")
    
    for i, (name, key) in enumerate(MOD_NAMES.items(), start=1):
        print(f"{i}. {name} ({key})")
        
    print("5. Compile all mods")

    choice = input("\nEnter number: ").strip()

    if choice == "5":
        for map_name, map_id in MOD_NAMES.items():
            build_mod(map_name, map_id)
        return

    try:
        id = int(choice) - 1
        map_name, map_id = list(MOD_NAMES.items())[id]
    except (ValueError, IndexError):
        print("Invalid choice.\n")
        return

    build_mod(map_name, map_id)

if __name__ == "__main__":
    main()
