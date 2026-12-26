-- SUM(bigint) produces numeric. A valid balance can exceed a single entry's
-- range, so preserve that type for both reads and DENY overdraft checks.
-- Changing a view column's type requires recreating the view and its grant.
DROP VIEW v_account_balance;

CREATE VIEW v_account_balance AS
SELECT
    a.id AS account_id,
    a.account_code,
    a.account_type,
    a.currency_code,
    COALESCE(SUM(CASE
        WHEN (a.account_type IN ('ASSET', 'EXPENSE') AND e.side = 'DEBIT')
          OR (a.account_type IN ('LIABILITY', 'EQUITY', 'REVENUE') AND e.side = 'CREDIT')
        THEN e.amount_minor_units
        ELSE -e.amount_minor_units
    END), 0) AS balance_minor_units
FROM ledger_account a
LEFT JOIN ledger_entry e ON e.account_id = a.id
GROUP BY a.id, a.account_code, a.account_type, a.currency_code;

GRANT SELECT ON TABLE v_account_balance TO ledger_app;
