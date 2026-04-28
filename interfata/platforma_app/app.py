from flask import Flask, render_template, request, redirect, url_for, flash
import oracledb

app = Flask(__name__)
app.secret_key = "dev"


DB_USER = "stefiitg"
DB_PASS = "stefi"
DB_DSN = oracledb.makedsn("localhost", 1521, sid="xe")


TABLES = {
    "UTILIZATOR": ["USER_ID", "USERNAME", "EMAIL", "PAROLA", "PRENUME", "NUME"],
    "METODA_PLATA": ["METODA_ID", "TIP_PLATA", "DATA_ADAUGARE", "STATUS"],
    "COMANDA": ["COMANDA_ID", "DATA_PLASARII", "TOTAL", "USER_ID", "METODA_ID"],
    "INSTITUTIE": ["INSTITUTIE_ID", "STRADA", "NR_STRADA", "NUME_INSTITUTIE", "ORAS"],
    "PROFESOR": ["PROFESOR_ID", "DEPARTAMENT", "NR_TELEFON", "NUME", "PRENUME", "INSTITUTIE_ID"],
    "CURS": ["CURS_ID", "TITLU", "AN", "DESCRIERE", "PROFIL", "PRET", "PROFESOR_ID"],
    "LECTIE": ["LECTIE_ID", "TITLU", "DESCRIERE", "CURS_ID"],
    "DETALII_COMANDA": ["COMANDA_ID", "CURS_ID", "PRET_UNITAR"],
}


PK = {
    "UTILIZATOR": ["USER_ID"],
    "METODA_PLATA": ["METODA_ID"],
    "COMANDA": ["COMANDA_ID"],
    "INSTITUTIE": ["INSTITUTIE_ID"],
    "PROFESOR": ["PROFESOR_ID"],
    "CURS": ["CURS_ID"],
    "LECTIE": ["LECTIE_ID"],
    "DETALII_COMANDA": ["COMANDA_ID", "CURS_ID"],
}


NON_EDITABLE = {
    "COMANDA": ["DATA_PLASARII"],
    "METODA_PLATA": ["DATA_ADAUGARE"],
}


NUMERIC_COLS = {
    "COMANDA": {"TOTAL", "USER_ID", "METODA_ID"},
    "INSTITUTIE": {"NR_STRADA"},
    "CURS": {"AN", "PRET", "PROFESOR_ID"},
    "PROFESOR": {"INSTITUTIE_ID"},
    "LECTIE": {"CURS_ID"},
    "DETALII_COMANDA": {"PRET_UNITAR"},
    "UTILIZATOR": {"USER_ID"},
    "METODA_PLATA": {"METODA_ID"},
}


EDITABLE = {}
for t, cols in TABLES.items():
    blocked = set(PK[t]) | set(NON_EDITABLE.get(t, []))
    EDITABLE[t] = [c for c in cols if c not in blocked]


def get_conn():
    return oracledb.connect(user=DB_USER, password=DB_PASS, dsn=DB_DSN)



@app.route("/")
def index():
    return render_template("index.html", tables=sorted(TABLES.keys()))



@app.route("/tabel")
def tabel():
    table = request.args.get("name", "UTILIZATOR").upper()
    if table not in TABLES:
        return "Tabel invalid", 400

    sort_col = request.args.get("sort", "").upper().strip()
    order = request.args.get("order", "ASC").upper().strip()

    if sort_col and sort_col not in TABLES[table]:
        return "Coloană de sortare invalidă", 400
    if order not in ("ASC", "DESC"):
        return "Order invalid", 400

    cols = TABLES[table]
    sql = f"SELECT {', '.join(cols)} FROM {table}"
    if sort_col:
        sql += f" ORDER BY {sort_col} {order}"

    with get_conn() as conn:
        cur = conn.cursor()
        cur.execute(sql)
        rows = cur.fetchall()

    return render_template(
        "tabel.html",
        table=table,
        tables=sorted(TABLES.keys()),
        columns=cols,
        rows=rows,
        sort_col=sort_col,
        order=order,
        pk_cols=PK[table],
    )



@app.route("/delete/<table>", methods=["POST"])
def delete_row(table):
    table = table.upper()
    if table not in TABLES:
        return "Tabel invalid", 400

    pk_cols = PK[table]
    pk_vals = []
    for c in pk_cols:
        v = request.form.get(c)
        if v is None:
            return "Cheie primară lipsă", 400
        pk_vals.append(v)

    where = " AND ".join([f"{c} = :{i+1}" for i, c in enumerate(pk_cols)])
    sql = f"DELETE FROM {table} WHERE {where}"

    try:
        with get_conn() as conn:
            cur = conn.cursor()
            cur.execute(sql, pk_vals)
            conn.commit()
        flash(f"Șters din {table}: {dict(zip(pk_cols, pk_vals))}")
    except oracledb.DatabaseError as e:
        flash(f"Eroare la ștergere: {e}")

    return redirect(url_for("tabel", name=table))



@app.route("/edit/<table>", methods=["GET"])
def edit_form(table):
    table = table.upper()
    if table not in TABLES:
        return "Tabel invalid", 400

    pk_cols = PK[table]
    cols = TABLES[table]
    editable_cols = EDITABLE[table]

    pk_vals = []
    for c in pk_cols:
        v = request.args.get(c)
        if v is None:
            return "Cheie primară lipsă", 400
        pk_vals.append(v)

    where = " AND ".join([f"{c} = :{i+1}" for i, c in enumerate(pk_cols)])
    sql = f"SELECT {', '.join(cols)} FROM {table} WHERE {where}"

    with get_conn() as conn:
        cur = conn.cursor()
        cur.execute(sql, pk_vals)
        row = cur.fetchone()

    if not row:
        return "Înregistrare inexistentă", 404

    data = dict(zip(cols, row))
    readonly_cols = [c for c in cols if c not in editable_cols and c not in pk_cols]

    return render_template(
        "edit.html",
        table=table,
        pk_cols=pk_cols,
        editable_cols=editable_cols,
        readonly_cols=readonly_cols,
        data=data
    )



@app.route("/edit/<table>", methods=["POST"])
def edit_save(table):
    table = table.upper()
    if table not in TABLES:
        return "Tabel invalid", 400

    pk_cols = PK[table]
    editable_cols = EDITABLE[table]

    pk_vals = []
    for c in pk_cols:
        v = request.form.get(c)
        if v is None:
            return "Cheie primară lipsă", 400
        pk_vals.append(v)

    new_vals = []
    set_parts = []
    for col in editable_cols:
        raw = request.form.get(col, "")

        if col in NUMERIC_COLS.get(table, set()):
            raw = raw.strip()
            if raw == "":
                val = None
            else:
                raw = raw.replace(",", ".")
                val = float(raw) if "." in raw else int(raw)
        else:
            val = raw

        set_parts.append(f"{col} = :{len(new_vals)+1}")
        new_vals.append(val)

    set_clause = ", ".join(set_parts)
    where_clause = " AND ".join([f"{c} = :{len(new_vals)+i+1}" for i, c in enumerate(pk_cols)])
    sql = f"UPDATE {table} SET {set_clause} WHERE {where_clause}"
    params = new_vals + pk_vals

    try:
        with get_conn() as conn:
            cur = conn.cursor()
            cur.execute(sql, params)
            conn.commit()
        flash(f"Actualizat {table}: {dict(zip(pk_cols, pk_vals))}")
    except oracledb.DatabaseError as e:
        flash(f"Eroare la update: {e}")

    return redirect(url_for("tabel", name=table))



@app.route("/cerere/complexa")
def cerere_complexa():
    sql = """
    SELECT u.username, 
       c.comanda_id, c.total,
       cu.titlu AS titlu, cu.profil,
       dc.pret_unitar
FROM Utilizator u
JOIN Comanda c ON c.user_id = u.user_id
JOIN Detalii_Comanda dc ON dc.comanda_id = c.comanda_id
JOIN Curs cu ON cu.curs_id = dc.curs_id
WHERE c.total > 200
  AND cu.profil='informatica'


    """

    with get_conn() as conn:
        cur = conn.cursor()
        cur.execute(sql)
        rows = cur.fetchall()
        columns = [d[0] for d in cur.description]

    return render_template(
        "tabel.html",
        table="Cerere complexă",
        tables=sorted(TABLES.keys()),
        columns=columns,
        rows=rows,
        sort_col="",
        order="ASC",
        pk_cols=[]  # fără edit/delete pe rezultatul cererii
    )

@app.route("/grupare/having")
def grupare_having():
    sql = """
   SELECT u.username, count(d.curs_id) AS nr_cursuri_cumparate
FROM Utilizator u
JOIN Comanda c ON u.user_id = c.user_id
JOIN Detalii_Comanda d on d.comanda_id=c.comanda_id
GROUP BY u.username
HAVING count(d.curs_id) > 1

    """

    with get_conn() as conn:
        cur = conn.cursor()
        cur.execute(sql)
        rows = cur.fetchall()
        columns = [d[0] for d in cur.description]

    return render_template(
        "tabel.html",
        table="Grupare ",
        tables=sorted(TABLES.keys()),
        columns=columns,
        rows=rows,
        sort_col="",
        order="ASC",
        pk_cols=[]
    )

if __name__ == "__main__":
    app.run(debug=True)
