"""Построить граф происхождения данных dbt (data lineage).

Граф строится по manifest.json, который создаёт `dbt docs generate`.
Показываются источники и модели с рёбрами `source()` и `ref()`; временные
модели отмечены пунктиром. Проверки не являются слоем данных, поэтому в
узлы не выносятся, а показаны числом рядом с моделью.

Внешние модели dbt не хранят статистику, поэтому готовый HTML-отчёт dbt не
даёт картинки, и граф рисуется отдельно в SVG.
"""

import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TARGET = ROOT / "dbt" / "target"
OUT = ROOT / "reports" / "figures" / "dbt_lineage.svg"

LAYER_ORDER = ["source", "staging", "mart", "metrics"]
LAYER_TITLES = {
    "source": "Источник",
    "staging": "Подготовленный слой",
    "mart": "Витрина",
    "metrics": "Показатели",
}
PALETTE = {
    "source": ("#2F4858", "#DCE6EA"),
    "staging": ("#4E6D5B", "#E4EDE6"),
    "mart": ("#7A5C2E", "#F2E9DA"),
    "metrics": ("#5B4E8C", "#E8E4F2"),
}


def main():
    manifest = json.loads((TARGET / "manifest.json").read_text(encoding="utf-8"))
    sources = manifest.get("sources", {})
    models = {k: v for k, v in manifest.get("nodes", {}).items() if k.startswith("model.")}
    tests = {k: v for k, v in manifest.get("nodes", {}).items() if k.startswith("test.")}
    nodes = {**sources, **models}

    def layer_of(node_id, node):
        if node_id.startswith("source."):
            return "source"
        path = node.get("original_file_path", "").replace("\\", "/")
        if "/staging/" in path:
            return "staging"
        if "/marts/" in path:
            return "mart"
        return "metrics"

    def label_of(node_id, node):
        if node_id.startswith("source."):
            return f"raw.{node.get('name', '')}"
        return node.get("name", "")

    # Рёбра графа: зависимости модели от источников и других моделей.
    edges = set()
    for node_id, node in nodes.items():
        for dep in node.get("depends_on", {}).get("nodes", []):
            if dep in nodes:
                edges.add((dep, node_id))
    edges = sorted(edges)

    # Число проверок на модель для подписи справа от узла.
    tests_per_model = {k: 0 for k in nodes}
    for node in tests.values():
        for dep in node.get("depends_on", {}).get("nodes", []):
            if dep in nodes:
                tests_per_model[dep] += 1

    layers = {name: [] for name in LAYER_ORDER}
    for node_id, node in nodes.items():
        layers[layer_of(node_id, node)].append(node_id)
    for name in layers:
        layers[name].sort(key=lambda n: label_of(n, nodes[n]))
    active = [n for n in LAYER_ORDER if layers[n]]

    # Узлы каждого слоя центрируются по вертикали относительно самого длинного слоя.
    box_w, box_h, gap_x, gap_y = 230, 46, 70, 18
    margin_x, margin_y, title_h = 48, 84, 46
    tallest = max(len(layers[n]) for n in active)
    total_h = tallest * (box_h + gap_y) - gap_y
    positions = {}
    for li, lay in enumerate(active):
        col = layers[lay]
        x = margin_x + li * (box_w + gap_x)
        offset = (total_h - (len(col) * (box_h + gap_y) - gap_y)) / 2
        for ri, node_id in enumerate(col):
            y = margin_y + title_h + offset + ri * (box_h + gap_y)
            positions[node_id] = (x, y, lay)

    width = int(margin_x * 2 + len(active) * (box_w + gap_x) - gap_x)
    height = int(margin_y + title_h + total_h + 46)
    subtitle = (
        f"Проект itad_labs: {len(sources)} источник, {len(models)} моделей, "
        f"{len(tests)} проверок, снимок 2026-11-12"
    )

    p = [
        f'<svg xmlns="http://www.w3.org/2000/svg" width="{width}" height="{height}" '
        f'viewBox="0 0 {width} {height}" font-family="Segoe UI, Arial, sans-serif">',
        f'<rect width="{width}" height="{height}" fill="#FFFFFF"/>',
        '<defs><marker id="arrow" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" '
        'markerHeight="7" orient="auto-start-reverse">'
        '<path d="M 0 0 L 10 5 L 0 10 z" fill="#98A2B3"/></marker></defs>',
        f'<text x="{margin_x}" y="40" font-size="23" font-weight="600" fill="#1F2933">'
        "Граф происхождения данных dbt</text>",
        f'<text x="{margin_x}" y="64" font-size="13.5" fill="#52606D">{subtitle}</text>',
    ]

    for li, lay in enumerate(active):
        x = margin_x + li * (box_w + gap_x)
        p.append(
            f'<text x="{x}" y="{margin_y + 6}" font-size="12.5" font-weight="600" '
            f'letter-spacing="0.6" fill="#3E4C59">{LAYER_TITLES[lay].upper()}</text>'
        )

    # Рёбра рисуются до узлов, чтобы линии уходили под прямоугольники.
    for src, dst in edges:
        sx, sy, _ = positions[src]
        dx, dy, _ = positions[dst]
        forward = dx >= sx
        x1 = sx + box_w if forward else sx
        x2 = dx if forward else dx + box_w
        y1, y2 = sy + box_h / 2, dy + box_h / 2
        mid = (x1 + x2) / 2
        p.append(
            f'<path d="M {x1} {y1} C {mid} {y1}, {mid} {y2}, {x2} {y2}" fill="none" '
            f'stroke="#AEB8C2" stroke-width="1.5" marker-end="url(#arrow)"/>'
        )

    for node_id, (x, y, lay) in positions.items():
        node = nodes[node_id]
        stroke, fill = PALETTE[lay]
        ephemeral = node.get("config", {}).get("materialized") == "ephemeral"
        dash = ' stroke-dasharray="5 4"' if ephemeral else ""
        p.append(
            f'<rect x="{x}" y="{y}" width="{box_w}" height="{box_h}" rx="8" '
            f'fill="{fill}" stroke="{stroke}" stroke-width="1.5"{dash}/>'
        )
        label = label_of(node_id, node)
        p.append(
            f'<text x="{x + 15}" y="{y + box_h / 2 + 5.5}" font-size="14.5" '
            f'font-weight="600" fill="{stroke}">{label}</text>'
        )
        kind = "временная" if ephemeral else "parquet"
        p.append(
            f'<text x="{x + box_w - 15}" y="{y + box_h / 2 + 5}" font-size="11.5" '
            f'fill="#6B7280" text-anchor="end">{kind}</text>'
        )
        count = tests_per_model.get(node_id, 0)
        if count:
            p.append(
                f'<g><circle cx="{x + box_w + 17}" cy="{y + box_h / 2}" r="12.5" '
                f'fill="#FFFFFF" stroke="{stroke}" stroke-width="1.4"/>'
                f'<text x="{x + box_w + 17}" y="{y + box_h / 2 + 4}" font-size="11.5" '
                f'font-weight="600" fill="{stroke}" text-anchor="middle">{count}</text></g>'
            )

    legend_y = height - 18
    p.append(
        f'<text x="{margin_x}" y="{legend_y}" font-size="11.5" fill="#7B8794">'
        "Число в круге - количество проверок модели. "
        "Пунктирная рамка - временная модель, которая выполняется внутри сборки "
        "и не сохраняется в хранилище.</text>"
    )
    p.append("</svg>")

    OUT.parent.mkdir(parents=True, exist_ok=True)
    OUT.write_text("\n".join(p), encoding="utf-8")
    print(f"written {OUT} ({OUT.stat().st_size} bytes)")
    print(f"nodes={len(positions)} edges={len(edges)} tests={len(tests)}")
    for lay in active:
        print(f"  {lay:8s} {len(layers[lay]):2d}: {', '.join(label_of(n, nodes[n]) for n in layers[lay])}")


if __name__ == "__main__":
    sys.exit(main())
