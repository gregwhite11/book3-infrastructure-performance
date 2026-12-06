-- SQL Server Infrastructure Performance Optimization (Greg White)
-- Chapter 19: Security Configuration and Its Performance Impact
-- Section: Transparent Data Encryption (TDE)
-- As printed in the book. Read it and test it on a non-production server before you rely on it.

-- Measure TDE status and encryption performance indicators
SELECT 
    db.name AS database_name,
    db.is_encrypted,
    dek.encryption_state,
    CASE dek.encryption_state
        WHEN 0 THEN 'No encryption key'
        WHEN 1 THEN 'Unencrypted'
        WHEN 2 THEN '🟡 Encryption in progress'
        WHEN 3 THEN '🟢 Encrypted'
        WHEN 4 THEN '🟡 Key change in progress'
        WHEN 5 THEN '🟡 Decryption in progress'
        WHEN 6 THEN '🟡 Protection change in progress'
        ELSE 'Unknown'
    END AS encryption_status,
    dek.encryptor_type,
    dek.key_algorithm,
    dek.key_length
FROM sys.databases db
LEFT JOIN sys.dm_database_encryption_keys dek ON db.database_id = dek.database_id
WHERE db.database_id > 4
ORDER BY db.name;
