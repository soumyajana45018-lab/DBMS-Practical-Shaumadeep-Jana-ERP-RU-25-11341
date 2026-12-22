-- Name: Shaumadeep Jana
-- Roll Number / ERP: ERP-RU-25-11341
-- Unit Number: 5
-- Question Number: 5.2
-- Practical Title: Automated Audit Trail Using Triggers

DROP TABLE IF EXISTS Product_Audit, Product CASCADE;

CREATE TABLE Product (
    product_id INT PRIMARY KEY,
    product_name VARCHAR(100) NOT NULL,
    price NUMERIC(10,2) NOT NULL CHECK (price >= 0),
    stock INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE Product_Audit (
    audit_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INT NOT NULL,
    operation_type VARCHAR(10) NOT NULL,
    old_name VARCHAR(100),
    new_name VARCHAR(100),
    old_price NUMERIC(10,2),
    new_price NUMERIC(10,2),
    old_stock INT,
    new_stock INT,
    changed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    changed_by TEXT NOT NULL DEFAULT CURRENT_USER
);

CREATE OR REPLACE FUNCTION log_product_change()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
    IF TG_OP = 'UPDATE' THEN
        INSERT INTO Product_Audit
            (product_id, operation_type, old_name, new_name,
             old_price, new_price, old_stock, new_stock, changed_by)
        VALUES
            (OLD.product_id, 'UPDATE', OLD.product_name, NEW.product_name,
             OLD.price, NEW.price, OLD.stock, NEW.stock, CURRENT_USER);
        RETURN NEW;
    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO Product_Audit
            (product_id, operation_type, old_name, new_name,
             old_price, new_price, old_stock, new_stock, changed_by)
        VALUES
            (OLD.product_id, 'DELETE', OLD.product_name, NULL,
             OLD.price, NULL, OLD.stock, NULL, CURRENT_USER);
        RETURN OLD;
    END IF;
    RETURN NULL;
END;
$$;

CREATE TRIGGER product_update_audit
AFTER UPDATE ON Product
FOR EACH ROW EXECUTE FUNCTION log_product_change();

CREATE TRIGGER product_delete_audit
AFTER DELETE ON Product
FOR EACH ROW EXECUTE FUNCTION log_product_change();

INSERT INTO Product VALUES
(1, 'Keyboard', 1200.00, 25),
(2, 'Mouse', 600.00, 40);

UPDATE Product
SET price = 1250.00, stock = 22
WHERE product_id = 1;

DELETE FROM Product WHERE product_id = 2;

SELECT audit_id, product_id, operation_type,
       old_price, new_price, old_stock, new_stock,
       changed_at, changed_by
FROM Product_Audit
ORDER BY audit_id;

-- Role setup: execute as a superuser/database owner.
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'product_admin') THEN
        CREATE ROLE product_admin;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'inventory_manager') THEN
        CREATE ROLE inventory_manager;
    END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'read_only_auditor') THEN
        CREATE ROLE read_only_auditor;
    END IF;
END
$$;

GRANT ALL PRIVILEGES ON Product, Product_Audit TO product_admin;
GRANT USAGE, SELECT ON SEQUENCE product_audit_audit_id_seq TO product_admin;

GRANT SELECT, INSERT, UPDATE ON Product TO inventory_manager;
GRANT SELECT ON Product, Product_Audit TO read_only_auditor;
GRANT USAGE, SELECT ON SEQUENCE product_audit_audit_id_seq TO product_admin;

-- Demonstration of access policy:
-- inventory_manager has no DELETE grant on Product.
-- read_only_auditor has SELECT only and cannot INSERT/UPDATE/DELETE.
