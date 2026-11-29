#!/usr/bin/env bash
# systemd-free dev db: create sqlite file and schema
DB_DIR="$HOME/.local/share/inventory"
mkdir -p "$DB_DIR"
python3 - "$DB_DIR/inventory.db" <<'PY'
import sqlite3, sys
con = sqlite3.connect(sys.argv[1])
con.execute("create table if not exists items(id integer primary key, name text, qty integer)")
con.executemany("insert into items(name, qty) values (?, ?)", [("bolts", 100), ("nuts", 250)])
con.commit()
print("rows:", con.execute("select count(*) from items").fetchone()[0])
PY
