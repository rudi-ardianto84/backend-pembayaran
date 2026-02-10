-- Initial database schema for backend-pembayaran

-- Orders table
CREATE TABLE IF NOT EXISTS orders (
    id TEXT PRIMARY KEY, -- pesanan_id dari Android
    backend_order_id TEXT UNIQUE, -- order_id dari Midtrans
    nama_user TEXT NOT NULL,
    nama_barisan TEXT NOT NULL,
    nomor_barisan INTEGER NOT NULL,
    menu JSON NOT NULL,
    catatan TEXT,
    total_harga INTEGER NOT NULL,
    status TEXT DEFAULT 'MENUNGGU_PEMBAYARAN',
    payment_status TEXT DEFAULT 'pending',
    snap_token TEXT,
    qr_string TEXT,
    telegram_message_id TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CHECK(status IN ('MENUNGGU_PEMBAYARAN', 'LUNAS', 'DIPROSES', 'SELESAI', 'DIBATALKAN')),
    CHECK(payment_status IN ('pending', 'settlement', 'capture', 'deny', 'cancel', 'expire', 'failure'))
);

-- Transactions table for payment logs
CREATE TABLE IF NOT EXISTS transactions (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    order_id TEXT NOT NULL,
    transaction_id TEXT,
    transaction_status TEXT,
    payment_type TEXT,
    gross_amount INTEGER,
    fraud_status TEXT,
    signature_key TEXT,
    settlement_time DATETIME,
    raw_response JSON,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders (id)
);

-- Logs table for system logs
CREATE TABLE IF NOT EXISTS logs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    level TEXT NOT NULL,
    message TEXT NOT NULL,
    meta JSON,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Indexes for better performance
CREATE INDEX IF NOT EXISTS idx_orders_status ON orders(status);
CREATE INDEX IF NOT EXISTS idx_orders_created_at ON orders(created_at);
CREATE INDEX IF NOT EXISTS idx_orders_backend_order_id ON orders(backend_order_id);
CREATE INDEX IF NOT EXISTS idx_transactions_order_id ON transactions(order_id);
CREATE INDEX IF NOT EXISTS idx_transactions_created_at ON transactions(created_at);
CREATE INDEX IF NOT EXISTS idx_logs_created_at ON logs(created_at);

-- Trigger to update updated_at timestamp
CREATE TRIGGER IF NOT EXISTS update_orders_timestamp 
AFTER UPDATE ON orders 
BEGIN
    UPDATE orders SET updated_at = CURRENT_TIMESTAMP WHERE id = NEW.id;
END;