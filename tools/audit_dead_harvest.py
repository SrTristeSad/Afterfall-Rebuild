"""Gera inventário estático dos arquivos rastreados do repositório-base.
Não modifica o repositório auditado. Executar: python tools/audit_dead_harvest.py ../Dead-Harvest
"""
from pathlib import Path
import csv
import re
import subprocess
import sys

source = Path(sys.argv[1]).resolve()
target = Path(__file__).resolve().parents[1]
migration = {
    "game/player_movement.gd": "actors/player/movement.gd",
    "game/terrain.gd": "systems/world/terrain.gd",
    "game/rural_bridge.gd": "systems/world/rural_bridge.gd",
    "game/rural_paths.gd": "systems/world/rural_paths.gd",
    "game/day_cycle.gd": "systems/environment/day_cycle.gd",
    "game/vegetation_visuals.gd": "systems/environment/vegetation_visuals.gd",
    "game/wounds.gd": "systems/survival/wounds.gd",
    "game/furniture_art.gd": "systems/world/furniture_art.gd",
    "game/terrain.gdshader": "shaders/terrain.gdshader",
    "game/tree_wind.gdshader": "shaders/tree_wind.gdshader",
    "game/underwater_lighting.gdshaderinc": "shaders/underwater_lighting.gdshaderinc",
    "game/world.gd": "components/model_fit.gd (somente a lógica de ajuste de escala)",
}
tree = subprocess.check_output(["git", "-C", str(source), "ls-tree", "-r", "-l", "HEAD"], text=True)
dest = target / "docs" / "dead_harvest_inventory.tsv"
with dest.open("w", encoding="utf-8", newline="") as file:
    writer = csv.writer(file, delimiter="\t", lineterminator="\n")
    writer.writerow(["arquivo_origem", "sha", "bytes", "classificacao_preliminar", "destino_ou_motivo", "referencias_res"])
    for line in tree.splitlines():
        attrs, name = line.split("\t", 1)
        _, _, sha, size = attrs.split()
        refs = ""
        physical = source / name
        if name.endswith((".gd", ".gdshader", ".gdshaderinc", ".tscn", ".godot")) and physical.is_file():
            content = physical.read_text(encoding="utf-8", errors="replace")
            refs = ";".join(sorted(set(re.findall(r'res://[^"\'\s)]+', content))))
        if name in migration:
            classification, reason = "adaptado/reaproveitado", migration[name]
        elif name.startswith(("assets/", "licenses/")) and (target / name).is_file():
            classification, reason = "reaproveitado", name
        elif re.search(r"network|multiplayer|social|competition|resident|objectives|starter_guide|\bmine|mineral|\bmining", name, re.I):
            classification, reason = "excluido/revisar", "multiplayer, progressão compulsória ou mineração; não copiar diretamente"
        elif name.startswith("assets/"):
            classification, reason = "asset candidato", "verificar licença individual, dependências e adequação visual"
        elif name.startswith("tests/"):
            classification, reason = "teste legado", "adaptar apenas contratos compatíveis"
        elif name.startswith("game/"):
            classification, reason = "candidato", "avaliar dependências e integração por sistema"
        else:
            classification, reason = "referencia", "documentação, configuração ou ferramenta do legado"
        writer.writerow([name,sha,size,classification,reason,refs or "-"])
print(f"Inventário: {len(tree.splitlines())} arquivos; {dest}")
