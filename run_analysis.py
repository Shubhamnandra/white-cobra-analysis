"""Runs every query in sql/02_analysis.sql and saves each result as a CSV in results/."""
import csv, pathlib, re, sqlite3, sys
db = sqlite3.connect(sys.argv[1] if len(sys.argv) > 1 else "white_cobra.db")
out = pathlib.Path("results"); out.mkdir(exist_ok=True)
parts = re.split(r"-- name: (\w+)\n", pathlib.Path("sql/02_analysis.sql").read_text())[1:]
for name, sql in zip(parts[::2], parts[1::2]):
    if name == "views":
        db.executescript(sql); continue
    cur = db.execute(sql)
    head = [d[0] for d in cur.description]; rows = cur.fetchall()
    with open(out / f"{name}.csv", "w", newline="", encoding="utf-8") as f:
        w = csv.writer(f); w.writerow(head); w.writerows(rows)
    print(f"\n{name}\n{head}"); [print(r) for r in rows]
