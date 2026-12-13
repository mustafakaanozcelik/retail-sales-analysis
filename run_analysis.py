"""Load the Kaggle CSVs, run the numbered SQLite queries and export results."""

import csv
from datetime import datetime
from decimal import Decimal
from pathlib import Path
import sqlite3


ROOT = Path(__file__).resolve().parent
RAW = ROOT / 'data' / 'raw'
OUTPUT = ROOT / 'data' / 'processed'
SQL = ROOT / 'sql'
RESULTS = (
    'weekly_sales', 'monthly_sales', 'store_performance', 'department_performance',
    'holiday_comparison', 'largest_declines', 'decline_comparison', 'data_quality',
)


def read_csv(filename):
    with (RAW / filename).open(encoding='utf-8-sig', newline='') as source:
        yield from csv.DictReader(source)


def week_date(value):
    return datetime.strptime(value, '%d/%m/%Y').date().isoformat()


def holiday(value):
    return {'FALSE': 0, 'TRUE': 1}[value.upper()]


def numeric(value):
    return None if value in ('NA', '') else float(value)


def load(db):
    db.executescript((SQL / '01_model.sql').read_text(encoding='utf-8'))
    feature_fields = ('Temperature', 'Fuel_Price', 'CPI', 'Unemployment',
                      'MarkDown1', 'MarkDown2', 'MarkDown3', 'MarkDown4', 'MarkDown5')
    with db:
        db.executemany('INSERT INTO stores VALUES (?, ?, ?)', (
            (int(row['Store']), row['Type'], int(row['Size']))
            for row in read_csv('stores data-set.csv')
        ))
        db.executemany('INSERT INTO features VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)', (
            (int(row['Store']), week_date(row['Date']), holiday(row['IsHoliday']),
             *(numeric(row[field]) for field in feature_fields))
            for row in read_csv('Features data set.csv')
        ))
        db.executemany('INSERT INTO sales VALUES (?, ?, ?, ?, ?)', (
            (int(row['Store']), int(row['Dept']), week_date(row['Date']),
             holiday(row['IsHoliday']), int(Decimal(row['Weekly_Sales']) * 100))
            for row in read_csv('sales data-set.csv')
        ))

    mismatches, = db.execute('''
        SELECT COUNT(*) FROM sales JOIN features USING (store_id, week_date)
        WHERE sales.is_holiday <> features.is_holiday
    ''').fetchone()
    if mismatches:
        raise ValueError(f'{mismatches} sales rows disagree with the features holiday flag')


def export(cursor, name):
    with (OUTPUT / f'{name}.csv').open('w', encoding='utf-8', newline='') as target:
        writer = csv.writer(target)
        writer.writerow(column[0] for column in cursor.description)
        writer.writerows(cursor)


def main():
    OUTPUT.mkdir(parents=True, exist_ok=True)
    lines = (SQL / '02_analysis.sql').read_text(encoding='utf-8').splitlines()
    statements = [part.strip() for part in '\n'.join(
        line for line in lines if not line.lstrip().startswith('--')
    ).split(';') if part.strip()]
    with sqlite3.connect(':memory:') as db:
        load(db)
        for name, statement in zip(RESULTS, statements, strict=True):
            export(db.execute(statement), name)
        export(db.execute('''
            SELECT s.week_date AS Week, substr(s.week_date, 1, 7) AS Month,
                   s.store_id AS Store, st.store_type AS StoreType,
                   s.department_id AS Department,
                   CASE s.is_holiday WHEN 1 THEN 'Tatil' ELSE 'Normal' END AS Holiday,
                   s.sales_cents / 100.0 AS Sales
            FROM sales s JOIN stores st USING (store_id)
            ORDER BY s.week_date, s.store_id, s.department_id
        '''), 'report_sales')
    print(f'Wrote {len(RESULTS) + 1} CSVs to {OUTPUT.relative_to(ROOT)}')


if __name__ == '__main__':
    main()
