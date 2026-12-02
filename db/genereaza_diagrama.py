"""Genereaza diagrama bazei de date direct din MySQL (information_schema).

Rulare (dupa ce ai incarcat db/schema.sql):
    python3 db/genereaza_diagrama.py | dot -Tpng -o docs/diagrame/baza_de_date_mysql.png
Necesita clientul `mysql` si Graphviz (`dot`).
"""
import html
import subprocess
import sys

DB = sys.argv[1] if len(sys.argv) > 1 else "food_delivery"


def query(sql):
    out = subprocess.run(["mysql", "-N", "-B", "-e", sql], check=True,
                         capture_output=True, text=True).stdout
    return [line.split("\t") for line in out.splitlines() if line]


columns = query(f"""
    SELECT table_name, column_name, column_type, is_nullable, column_key
    FROM information_schema.columns
    WHERE table_schema = '{DB}'
    ORDER BY table_name, ordinal_position""")

fks = query(f"""
    SELECT table_name, column_name, referenced_table_name
    FROM information_schema.key_column_usage
    WHERE table_schema = '{DB}' AND referenced_table_name IS NOT NULL""")

# coloane UNIQUE pe o singura coloana -> relatie 1:1
unique_cols = {(t, c) for t, c, _ in query(f"""
    SELECT table_name, MIN(column_name), index_name
    FROM information_schema.statistics
    WHERE table_schema = '{DB}' AND non_unique = 0 AND index_name <> 'PRIMARY'
    GROUP BY table_name, index_name
    HAVING COUNT(*) = 1""")}

fk_cols = {(t, c) for t, c, _ in fks}
nullable = {(t, c) for t, c, _, n, _ in columns if n == "YES"}

tables = {}
for t, c, ctype, n, key in columns:
    tables.setdefault(t, []).append((c, ctype, n, key))

print('digraph food_delivery {')
print('  graph [rankdir=LR, splines=polyline, nodesep=0.5, ranksep=1.1, bgcolor="white",')
print(f'         label="{DB} (MySQL) - generat din information_schema", labelloc=t, fontname="Helvetica", fontsize=18];')
print('  node [shape=plain, fontname="Helvetica", fontsize=11];')
print('  edge [color="#5b7fa6", penwidth=1.3, arrowsize=0.8];')

for t, cols in tables.items():
    rows = []
    for c, ctype, n, key in cols:
        is_pk = key == "PRI"
        is_fk = (t, c) in fk_cols
        if is_pk:
            icon, color = "PK", "#c9a100"
        elif is_fk:
            icon, color = "FK", "#c0392b"
        else:
            icon, color = ("&#9671;" if n == "YES" else "&#9670;"), "#3a87c8"
        name = f"<B>{c}</B>" if is_pk else c
        rows.append(
            f'<TR><TD ALIGN="LEFT" BORDER="0"><FONT COLOR="{color}" POINT-SIZE="9">{icon}</FONT></TD>'
            f'<TD ALIGN="LEFT" BORDER="0">{name}</TD>'
            f'<TD ALIGN="LEFT" BORDER="0"><FONT COLOR="#555555">{html.escape(ctype.upper())}</FONT></TD></TR>')
    label = (
        '<<TABLE BORDER="1" CELLBORDER="0" CELLSPACING="0" CELLPADDING="3" COLOR="#7a9cc6" BGCOLOR="#f4f7fb">'
        f'<TR><TD COLSPAN="3" BGCOLOR="#6c95c8" ALIGN="LEFT"><FONT COLOR="white"><B>{t}</B></FONT></TD></TR>'
        + "".join(rows) + '</TABLE>>')
    print(f'  {t} [label={label}];')

# Notatie crow's foot: "mai multe" la tabelul cu FK
for t, c, ref in fks:
    head = "teeodot" if (t, c) in unique_cols else "crowodot"  # 0..1 sau 0..*
    tail = "teeodot" if (t, c) in nullable else "teetee"       # 0..1 sau exact 1
    print(f'  {ref} -> {t} [dir=both, arrowtail={tail}, arrowhead={head}, xlabel="{c}", fontsize=9, fontcolor="#777777"];')

print('}')
