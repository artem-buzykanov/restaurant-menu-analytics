# Выгрузка данных: PostgreSQL → CSV для дашборда в Yandex DataLens
import psycopg2
import pandas as pd

conn = psycopg2.connect(
    host="localhost",
    dbname="menu",
    user="postgres",
    password="ваш_пароль"   # свой пароль в репозиторий не выкладывать
)

queries = {
    "1_kpi":         "SQL запросы/1_kpi.sql",
    "2_categories":  "SQL запросы/2_categories.sql",
    "4_abc":         "SQL запросы/4_abc.sql",
    "5_menu_matrix": "SQL запросы/5_menu_matrix.sql",
}

for name, path in queries.items():
    with open(path, encoding="utf-8") as f:
        sql = f.read()
    df = pd.read_sql(sql, conn)
    df.to_csv(f"Данные для дашборда/{name}.csv", index=False, encoding="utf-8")
    print(f"{name}: {len(df)} строк сохранено")

conn.close()
