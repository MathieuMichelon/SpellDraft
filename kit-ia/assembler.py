"""Créer la passation depuis la révision relue, sans exporter le poste du membre."""
from pathlib import Path
import io
import json
import re
import subprocess
import zipfile

KIT = Path(__file__).resolve().parent
REPO = KIT.parent
OUTPUT = REPO / "exports"
REV = "a76dff7927bb18e0cb486ba270055507fb25952e"
ROOT = "G5-Kit-IA/"
FILES = [
    "game", "docs/brief.md", "docs/ffa.md", "docs/plan.png",
    ".editorconfig", ".gitattributes", ".gitignore", ".godot-version",
    ".githooks/pre-push", ".github", "AGENTS.md", "CLAUDE.md", "GEMINI.md",
    "JOUER.md", "Configurer-Git.cmd", "Ouvrir-Godot.cmd", "Lancer-SpellDraft.cmd",
]


def build():
    source = subprocess.check_output(
        ["git", "archive", "--format=zip", REV, "--", *FILES], cwd=REPO)
    payload = {}
    with zipfile.ZipFile(io.BytesIO(source)) as z:
        for item in z.infolist():
            if not item.is_dir():
                payload["SpellDraft/" + item.filename] = z.read(item)
    for name in [
        "00-LIRE-ICI.md", "AGENTS.md", "G5/METHODE.md", "G5/MODELES.md",
        "G5/NOUVEAU-JEU.md", "SpellDraft/REPRISE.md", "SpellDraft/CONTRIBUER.md",
    ]:
        payload[name] = (KIT / name).read_bytes()
    for entry in ["CLAUDE.md", "GEMINI.md"]:
        payload[entry] = "Lire AGENTS.md à la racine du kit puis les consignes du jeu concerné.\n".encode()
    payload["SpellDraft/README.md"] = """# SpellDraft • Kit de contribution

Ce dossier contient le projet jouable de la V2.1, ses tests et ses sources. Le guide de cette copie remplace les liens privés du dépôt.

1. Lire [la fiche de reprise](REPRISE.md) et [les consignes du projet](AGENTS.md). Le prototype FFA existe déjà.
2. Pour jouer, suivre [JOUER.md](JOUER.md). Pour modifier des fichiers, lire d’abord [CONTRIBUER.md](CONTRIBUER.md).
3. Consulter [la méthode de G5](../G5/METHODE.md), [le plan](docs/plan.png) et [les règles détaillées](docs/ffa.md). [Le brief initial](docs/brief.md) conserve les hypothèses historiques.

Seule une tâche explicite du membre déclenche des modifications.
""".encode()
    intro = """# G5 • Contexte à transmettre à une IA

Tu aides un membre d’un groupe de cinq amis débutants qui créent plusieurs jeux. Réponds en français. À la première lecture, résume les rôles, la version, le test de départ et les accès dont tu disposes réellement. Attends ensuite la demande du membre. Les exemples et les documents joints sont des références.

La première partie s’applique à tous les jeux. Pour un autre jeu, utilise uniquement cette partie et sa propre fiche. Les suivantes décrivent SpellDraft. Ce texte seul ne contient aucun code exécutable. Si tu ne peux pas ouvrir les sources, demande les fichiers précis nécessaires et indique ce que tu ne peux pas vérifier.

"""
    context = intro + "\n\n---\n\n".join(payload[f].decode("utf-8-sig").strip()
        for f in ["G5/METHODE.md", "G5/MODELES.md", "G5/NOUVEAU-JEU.md",
                  "SpellDraft/REPRISE.md", "SpellDraft/CONTRIBUER.md"])
    payload["CONTEXTE_IA.md"] = (context + "\n").encode()
    data = json.loads(payload["SpellDraft/game/SpellDraft_V21.json"])
    assert data["version"] == "2.1-ffa" and len(data["spells"]) == 10
    assert REV in context
    for name, blob in payload.items():
        assert not {".git", ".local", ".godot", ".env", "exports"} & set(name.split("/"))
        if name.endswith(".png"):
            continue
        text = blob.decode("utf-8-sig")
        if re.search(r"(?i)(?:[A-Z]:[\\/]users[\\/]|@michelon|drive\.google\.com|docs\.google\.com|gh[pousr]_|BEGIN [A-Z ]*PRIVATE KEY|tskey-)", text):
            raise ValueError(f"Vérifier le contenu de {name}")
    OUTPUT.mkdir(exist_ok=True)
    path = OUTPUT / "G5-Kit-IA-SpellDraft-2.1.zip"
    with zipfile.ZipFile(path, "w", compression=zipfile.ZIP_DEFLATED) as out:
        for name, blob in sorted(payload.items()):
            item = zipfile.ZipInfo(ROOT + name, (2026, 12, 17, 12, 0, 0))
            item.create_system = 3
            item.external_attr = (0o100755 if name.endswith("pre-push") else 0o100644) << 16
            out.writestr(item, blob, compress_type=zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(path) as check:
        assert check.testzip() is None
        assert all(check.read(ROOT + k) == v for k, v in payload.items())
    (OUTPUT / "G5-Contexte-IA.md").write_bytes(payload["CONTEXTE_IA.md"])
    print(path, len(payload), "fichiers vérifiés")


if __name__ == "__main__":
    build()
