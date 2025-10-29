DO $$ BEGIN
    CREATE TABLE IF NOT EXISTS pools (
        id VARCHAR PRIMARY KEY,
        token_a TEXT NOT NULL,
        token_b TEXT NOT NULL,
        reserve_a DECIMAL(36,18) NOT NULL DEFAULT '0',
        reserve_b DECIMAL(36,18) NOT NULL DEFAULT '0',
        fee INTEGER NOT NULL DEFAULT 30,
        total_liquidity DECIMAL(36,18) NOT NULL DEFAULT '0',
        created_at TIMESTAMP NOT NULL DEFAULT NOW()
    );

    CREATE TABLE IF NOT EXISTS balances (
        id VARCHAR PRIMARY KEY,
        wallet_address TEXT NOT NULL,
        token TEXT NOT NULL,
        encrypted_value TEXT NOT NULL,
        last_updated TIMESTAMP NOT NULL DEFAULT NOW()
    );

    CREATE TABLE IF NOT EXISTS transactions (
        id VARCHAR PRIMARY KEY,
        wallet_address TEXT NOT NULL,
        type TEXT NOT NULL,
        from_token TEXT NOT NULL,
        to_token TEXT NOT NULL,
        amount TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        tx_hash TEXT,
        timestamp TIMESTAMP NOT NULL DEFAULT NOW(),
        encrypted BOOLEAN NOT NULL DEFAULT TRUE
    );

    CREATE TABLE IF NOT EXISTS limit_orders (
        id VARCHAR PRIMARY KEY,
        wallet_address TEXT NOT NULL,
        token_in TEXT NOT NULL,
        token_out TEXT NOT NULL,
        amount_in DECIMAL(36,18) NOT NULL,
        limit_price DECIMAL(36,18) NOT NULL,
        status TEXT NOT NULL DEFAULT 'active',
        created_at TIMESTAMP NOT NULL DEFAULT NOW(),
        executed_at TIMESTAMP
    );

    -- Create indexes
    CREATE INDEX IF NOT EXISTS pools_token_pair_idx ON pools(token_a, token_b);
    CREATE INDEX IF NOT EXISTS balances_wallet_idx ON balances(wallet_address);
    CREATE INDEX IF NOT EXISTS balances_wallet_token_idx ON balances(wallet_address, token);
    CREATE INDEX IF NOT EXISTS transactions_wallet_idx ON transactions(wallet_address);
    CREATE INDEX IF NOT EXISTS transactions_timestamp_idx ON transactions(timestamp);
    CREATE INDEX IF NOT EXISTS limit_orders_wallet_idx ON limit_orders(wallet_address);
    CREATE INDEX IF NOT EXISTS limit_orders_status_idx ON limit_orders(status);
    CREATE INDEX IF NOT EXISTS limit_orders_created_at_idx ON limit_orders(created_at);
END $$;