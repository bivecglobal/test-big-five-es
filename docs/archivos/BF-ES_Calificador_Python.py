#!/usr/bin/env python3
"""
CALIFICADOR OFICIAL EN PYTHON — TEST DE PERSONALIDAD BIG FIVE (BF-ES / IPIP-NEO-120)
BIVEC Open Lab · https://somosbivec.com/test-big-five-es/ · DOI: https://doi.org/10.5281/zenodo.25072172
Autor: Jaime Alexander Imbaquingo Castro (2026) · ORCID: 0009-0001-3526-946X
Licencia del código: MIT · Manual y baremos BF-ES: CC BY-SA 4.0 · Reactivos IPIP-NEO-120: dominio público (CC0 1.0)

Uso rápido desde terminal (Python 3 estándar, cero dependencias externas):
    python BF-ES_Calificador_Python.py entrada.csv salida_bfes.csv --baremo general

Requisito del CSV de entrada:
    Columnas i1, i2, ..., i120 con respuestas enteras del 1 al 5 (vacíos = omitidos).
    Cualquier columna adicional (ID, edad, sexo, grupo) se conserva en el archivo de salida.
"""

import argparse
import csv
import math
import statistics
import sys
from typing import Dict, List, Optional, Tuple

NEG_ITEMS = {
    9, 19, 24, 30, 39, 40, 48, 49, 51, 53, 54, 60, 62, 67, 68, 69, 70, 73, 74, 75,
    78, 79, 80, 81, 83, 84, 85, 88, 89, 90, 92, 94, 96, 97, 98, 99, 100, 101, 102,
    103, 104, 105, 106, 107, 108, 109, 110, 111, 113, 114, 115, 116, 118, 119, 120,
}

FACETS: List[Tuple[str, Tuple[int, int, int, int]]] = [
    ("N1_Ansiedad", (1, 31, 61, 91)),
    ("N2_Enojo", (6, 36, 66, 96)),
    ("N3_Depresion", (11, 41, 71, 101)),
    ("N4_Autoconsciencia", (16, 46, 76, 106)),
    ("N5_Inmoderacion", (21, 51, 81, 111)),
    ("N6_Vulnerabilidad", (26, 56, 86, 116)),
    ("E1_Cordialidad", (2, 32, 62, 92)),
    ("E2_Gregarismo", (7, 37, 67, 97)),
    ("E3_Asertividad", (12, 42, 72, 102)),
    ("E4_NivelActividad", (17, 47, 77, 107)),
    ("E5_BusquedaEmociones", (22, 52, 82, 112)),
    ("E6_Alegria", (27, 57, 87, 117)),
    ("O1_Imaginacion", (3, 33, 63, 93)),
    ("O2_InteresesArtist", (8, 38, 68, 98)),
    ("O3_Emocionalidad", (13, 43, 73, 103)),
    ("O4_Aventura", (18, 48, 78, 108)),
    ("O5_Intelecto", (23, 53, 83, 113)),
    ("O6_Liberalismo", (28, 58, 88, 118)),
    ("A1_Confianza", (4, 34, 64, 94)),
    ("A2_Moralidad", (9, 39, 69, 99)),
    ("A3_Altruismo", (14, 44, 74, 104)),
    ("A4_Cooperacion", (19, 49, 79, 109)),
    ("A5_Modestia", (24, 54, 84, 114)),
    ("A6_Empatia", (29, 59, 89, 119)),
    ("C1_Autoeficacia", (5, 35, 65, 95)),
    ("C2_Orden", (10, 40, 70, 100)),
    ("C3_SentidoDeber", (15, 45, 75, 105)),
    ("C4_OrientacionLogro", (20, 50, 80, 110)),
    ("C5_Autodisciplina", (25, 55, 85, 115)),
    ("C6_Cautela", (30, 60, 90, 120)),
]

DOMAINS: List[Tuple[str, str, List[str]]] = [
    ("N", "PD_N_Neuroticismo", [f[0] for f in FACETS[0:6]]),
    ("E", "PD_E_Extraversion", [f[0] for f in FACETS[6:12]]),
    ("O", "PD_O_Apertura", [f[0] for f in FACETS[12:18]]),
    ("A", "PD_A_Amabilidad", [f[0] for f in FACETS[18:24]]),
    ("C", "PD_C_Responsabilidad", [f[0] for f in FACETS[24:30]]),
]

# Baremos operativos BF-ES v1.3.0 (N = 2.518 en 15 paises)
NORMS: Dict[str, Dict[str, Tuple[float, float]]] = {
    "general": {
        "N": (64.27, 14.42),
        "E": (83.42, 13.09),
        "O": (86.62, 11.17),
        "A": (87.25, 11.65),
        "C": (88.23, 13.73),
    },
    "varones": {
        "N": (61.91, 13.79),
        "E": (83.07, 13.08),
        "O": (85.55, 11.24),
        "A": (85.37, 11.57),
        "C": (87.77, 13.84),
    },
    "mujeres": {
        "N": (67.03, 14.67),
        "E": (83.82, 13.10),
        "O": (87.87, 10.96),
        "A": (89.44, 11.35),
        "C": (88.77, 13.58),
    },
}


def parse_item(val: Optional[str]) -> Optional[float]:
    if val is None:
        return None
    s = str(val).strip()
    if not s:
        return None
    try:
        x = float(s.replace(",", "."))
    except ValueError:
        return None
    return x if 1.0 <= x <= 5.0 else None


def round_half_up(x: float) -> int:
    return int(math.floor(x + 0.5))


def calc_longstring(raw_vals: List[Optional[float]]) -> Optional[int]:
    vals = [v for v in raw_vals if v is not None]
    if not vals:
        return None
    best = cur = 1
    for i in range(1, len(vals)):
        if vals[i] == vals[i - 1]:
            cur += 1
            if cur > best:
                best = cur
        else:
            cur = 1
    return best


def score_row(row: Dict[str, str], baremo: str = "general") -> Dict[str, object]:
    norm = NORMS[baremo]
    raw = [parse_item(row.get(f"i{i}")) for i in range(1, 121)]
    proc = [
        (6.0 - v if (v is not None and idx in NEG_ITEMS) else v)
        for idx, v in enumerate(raw, start=1)
    ]

    res: Dict[str, object] = dict(row)

    # 30 facetas primarias (rango 4-20; prorratea si falta max. 1 item)
    facet_scores: Dict[str, Optional[int]] = {}
    for fname, indices in FACETS:
        vals = [proc[i - 1] for i in indices if proc[i - 1] is not None]
        score = round_half_up((sum(vals) / len(vals)) * 4.0) if len(vals) >= 3 else None
        facet_scores[fname] = score
        res[fname] = "" if score is None else score

    # 5 macrodominios (rango 24-120), POMP (0-100 %) y Puntuacion T
    for code, pd_col, fnames in DOMAINS:
        fvals = [facet_scores[f] for f in fnames if facet_scores[f] is not None]
        pd = round_half_up((sum(fvals) / len(fvals)) * 6.0) if len(fvals) >= 5 else None
        res[pd_col] = "" if pd is None else pd
        if pd is not None:
            mean_ref, sd_ref = norm[code]
            res[f"POMP_{code}"] = round(((pd - 24.0) / 96.0) * 100.0, 2)
            res[f"T_{code}"] = round(50.0 + 10.0 * ((pd - mean_ref) / sd_ref), 2)
        else:
            res[f"POMP_{code}"] = ""
            res[f"T_{code}"] = ""

    # Indicadores de calidad de respuesta
    valid_raw = [v for v in raw if v is not None]
    omissions = 120 - len(valid_raw)
    ls = calc_longstring(raw)
    irv = round(statistics.stdev(valid_raw), 3) if len(valid_raw) >= 2 else None
    is_valid = (
        omissions <= 10
        and ls is not None
        and ls <= 15
        and irv is not None
        and 0.25 <= irv <= 1.60
    )

    res["Total_Omisiones"] = omissions
    res["LongString"] = "" if ls is None else ls
    res["IRV_VarianzaIntraSujeto"] = "" if irv is None else irv
    res["Validez_Protocolo"] = "Conforme" if is_valid else "Revisar"
    return res


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Calificador oficial BF-ES (IPIP-NEO-120) — BIVEC Open Lab"
    )
    parser.add_argument("entrada", help="Ruta del CSV de entrada con columnas i1..i120")
    parser.add_argument("salida", help="Ruta del CSV calificado de salida")
    parser.add_argument(
        "--baremo",
        choices=["general", "varones", "mujeres"],
        default="general",
        help="Baremo operativo de referencia v1.3.0 (por defecto: general)",
    )
    args = parser.parse_args()

    with open(args.entrada, "r", encoding="utf-8-sig", newline="") as fin:
        reader = csv.DictReader(fin)
        if not reader.fieldnames:
            print("Error: el archivo CSV no tiene encabezados.", file=sys.stderr)
            return 1
        missing = [f"i{i}" for i in range(1, 121) if f"i{i}" not in reader.fieldnames]
        if missing:
            print(f"Error: faltan columnas de reactivos: {', '.join(missing[:10])}", file=sys.stderr)
            return 1

        extra_cols = (
            [f[0] for f in FACETS]
            + [d[1] for d in DOMAINS]
            + [f"POMP_{d[0]}" for d in DOMAINS]
            + [f"T_{d[0]}" for d in DOMAINS]
            + ["Total_Omisiones", "LongString", "IRV_VarianzaIntraSujeto", "Validez_Protocolo"]
        )
        out_fields = list(reader.fieldnames) + [c for c in extra_cols if c not in reader.fieldnames]
        rows = [score_row(r, args.baremo) for r in reader]

    with open(args.salida, "w", encoding="utf-8", newline="") as fout:
        writer = csv.DictWriter(fout, fieldnames=out_fields)
        writer.writeheader()
        writer.writerows(rows)

    print(f"OK: {len(rows)} protocolo(s) calificado(s) con baremo '{args.baremo}' -> {args.salida}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
