-- ============================================================
-- PIT TO PORT: WHY DO IRON ORE SHIPS WAIT?
-- Author: Shabab Tahsin
-- Tools:  SQL Server 2019, Power BI
-- Data:   ANTAQ (Brazil's public port data), 2021 to 2025, 11.7 million cargo rows
-- ============================================================

-- THE QUESTION
-- Why do iron ore ships wait at Brazilian ports, and which one fix should be paid for?
--     A. Build one more loading spot
--     B. Load ships faster
--     C. Plan ship arrivals better
--     D. Build up ore before the wet season

-- THE ANSWER
-- C. Ships keep sailing to a queue that's already long, so plan their arrivals first, starting at Ponta da Madeira.

-- CONTENTS
-- Phase 1. Load the data, translate it from Portuguese and understand it
-- Phase 2. Clean the data
-- Phase 3. Shape the data into one ship table
-- Phase 4. Explore the data
-- Phase 5. Answer the question
-- Phase 6. Final tables, views and a stored procedure for Power BI
-- Phase 7. Findings and recommendation

-- HOW TO RUN IT
-- 1. Download the data and change the folder path in Phase 1 (D:\PitToPort\raw)
-- 2. Run the whole file, or highlight one step at a time and press Execute

-- ============================================================
-- PHASE 1: LOAD THE DATA AND UNDERSTAND IT
-- ============================================================

-- 1.1 Create the database, but only if it isn't there already
IF NOT EXISTS (SELECT name FROM sys.databases WHERE name = 'PitToPort')
    CREATE DATABASE PitToPort;
GO

USE PitToPort;
GO


-- 1.2 Load the raw files
-- WHAT: loads all 20 files into 4 raw tables. The data in these tables is never changed after this.
-- WHY TEXT: every column is loaded as text, so one messy value can't stop the load. Types are fixed in Phase 2.
-- NOTE: a table that's already loaded is skipped, so the script is safe to run again.

-- 1.2.1 Visit times: load the original data, still in Portuguese
-- WHAT: how many hours each ship spent waiting, loading and parked.
IF OBJECT_ID('Raw_VisitTimes') IS NULL AND OBJECT_ID('Raw_TemposAtracacao') IS NULL
CREATE TABLE Raw_TemposAtracacao (
    IDAtracacao          VARCHAR(50),
    TEsperaAtracacao     VARCHAR(50),
    TEsperaInicioOp      VARCHAR(50),
    TOperacao            VARCHAR(50),
    TEsperaDesatracacao  VARCHAR(50),
    TAtracado            VARCHAR(50),
    TEstadia             VARCHAR(50)
);
GO

IF OBJECT_ID('Raw_VisitTimes') IS NULL
BEGIN
    TRUNCATE TABLE Raw_TemposAtracacao;

    BULK INSERT Raw_TemposAtracacao
    FROM 'D:\PitToPort\raw\2021\2021TemposAtracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_TemposAtracacao
    FROM 'D:\PitToPort\raw\2022\2022TemposAtracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_TemposAtracacao
    FROM 'D:\PitToPort\raw\2023\2023TemposAtracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_TemposAtracacao
    FROM 'D:\PitToPort\raw\2024\2024TemposAtracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_TemposAtracacao
    FROM 'D:\PitToPort\raw\2025\2025TemposAtracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');
END;
GO


-- 1.2.2 Stoppages: load the original data, still in Portuguese
-- WHAT: every time loading stopped, and why.
IF OBJECT_ID('Raw_Stoppages') IS NULL AND OBJECT_ID('Raw_Paralisacao') IS NULL
CREATE TABLE Raw_Paralisacao (
    IDTemposDescontos       VARCHAR(50),
    IDAtracacao             VARCHAR(50),
    DescricaoTempoDesconto  NVARCHAR(255),
    DTInicio                VARCHAR(50),
    DTTermino               VARCHAR(50)
);
GO

IF OBJECT_ID('Raw_Stoppages') IS NULL
BEGIN
    TRUNCATE TABLE Raw_Paralisacao;

    BULK INSERT Raw_Paralisacao
    FROM 'D:\PitToPort\raw\2021\2021TemposAtracacaoParalisacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Paralisacao
    FROM 'D:\PitToPort\raw\2022\2022TemposAtracacaoParalisacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Paralisacao
    FROM 'D:\PitToPort\raw\2023\2023TemposAtracacaoParalisacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Paralisacao
    FROM 'D:\PitToPort\raw\2024\2024TemposAtracacaoParalisacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Paralisacao
    FROM 'D:\PitToPort\raw\2025\2025TemposAtracacaoParalisacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');
END;
GO


-- 1.2.3 Ship visits: load the original data, still in Portuguese
-- WHAT: each ship visiting a port, with its dates and location.
IF OBJECT_ID('Raw_ShipVisits') IS NULL AND OBJECT_ID('Raw_Atracacao') IS NULL
CREATE TABLE Raw_Atracacao (
    IDAtracacao              VARCHAR(50),
    CDTUP                    VARCHAR(50),
    IDBerco                  VARCHAR(50),
    Berco                    NVARCHAR(255),
    PortoAtracacao           NVARCHAR(255),
    Coordenadas              VARCHAR(100),
    ApelidoInstalacao        NVARCHAR(255),
    ComplexoPortuario        NVARCHAR(255),
    TipoAutoridade           NVARCHAR(255),
    DataAtracacao            VARCHAR(50),
    DataChegada              VARCHAR(50),
    DataDesatracacao         VARCHAR(50),
    DataInicioOperacao       VARCHAR(50),
    DataTerminoOperacao      VARCHAR(50),
    Ano                      VARCHAR(50),
    Mes                      VARCHAR(50),
    TipoOperacao             NVARCHAR(255),
    TipoNavegacao            NVARCHAR(255),
    NacionalidadeArmador     VARCHAR(50),
    FlagMCOperacaoAtracacao  VARCHAR(50),
    Terminal                 NVARCHAR(255),
    Municipio                NVARCHAR(255),
    UF                       NVARCHAR(255),
    SGUF                     VARCHAR(50),
    RegiaoGeografica         NVARCHAR(255),
    RegiaoHidrografica       NVARCHAR(255),
    InstalacaoEmRio          NVARCHAR(255),
    NumeroCapitania          VARCHAR(100),
    NumeroIMO                VARCHAR(100)
);
GO

IF OBJECT_ID('Raw_ShipVisits') IS NULL
BEGIN
    TRUNCATE TABLE Raw_Atracacao;

    BULK INSERT Raw_Atracacao
    FROM 'D:\PitToPort\raw\2021\2021Atracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Atracacao
    FROM 'D:\PitToPort\raw\2022\2022Atracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Atracacao
    FROM 'D:\PitToPort\raw\2023\2023Atracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Atracacao
    FROM 'D:\PitToPort\raw\2024\2024Atracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');

    BULK INSERT Raw_Atracacao
    FROM 'D:\PitToPort\raw\2025\2025Atracacao.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001');
END;
GO


-- 1.2.4 Cargo: load the original data, still in Portuguese
-- WHAT: what each ship carried and how heavy it was.
IF OBJECT_ID('Raw_Cargo') IS NULL AND OBJECT_ID('Raw_Carga') IS NULL
CREATE TABLE Raw_Carga (
    IDCarga                     VARCHAR(50),
    IDAtracacao                 VARCHAR(50),
    Origem                      VARCHAR(50),
    Destino                     VARCHAR(50),
    CDMercadoria                VARCHAR(50),
    TipoOperacaoCarga           VARCHAR(255),
    CargaGeralAcondicionamento  VARCHAR(255),
    ConteinerEstado             VARCHAR(50),
    TipoNavegacao               VARCHAR(255),
    FlagAutorizacao             VARCHAR(50),
    FlagCabotagem               VARCHAR(50),
    FlagCabotagemMovimentacao   VARCHAR(50),
    FlagConteinerTamanho        VARCHAR(50),
    FlagLongoCurso              VARCHAR(50),
    FlagMCOperacaoCarga         VARCHAR(50),
    FlagOffshore                VARCHAR(50),
    FlagTransporteViaInterior   VARCHAR(50),
    PercursoViasInteriores      VARCHAR(255),
    PercursoInteriores          VARCHAR(255),
    STNaturezaCarga             VARCHAR(255),
    STSH2                       VARCHAR(255),
    STSH4                       VARCHAR(255),
    NaturezaCarga               VARCHAR(255),
    Sentido                     VARCHAR(50),
    TEU                         VARCHAR(50),
    QTCarga                     VARCHAR(50),
    VLPesoCargaBruta            VARCHAR(50)
);
GO

IF OBJECT_ID('Raw_Cargo') IS NULL
BEGIN
    TRUNCATE TABLE Raw_Carga;

    BULK INSERT Raw_Carga
    FROM 'D:\PitToPort\raw\2021\2021Carga.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001', TABLOCK);

    BULK INSERT Raw_Carga
    FROM 'D:\PitToPort\raw\2022\2022Carga.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001', TABLOCK);

    BULK INSERT Raw_Carga
    FROM 'D:\PitToPort\raw\2023\2023Carga.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001', TABLOCK);

    BULK INSERT Raw_Carga
    FROM 'D:\PitToPort\raw\2024\2024Carga.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001', TABLOCK);

    BULK INSERT Raw_Carga
    FROM 'D:\PitToPort\raw\2025\2025Carga.csv'
    WITH (FORMAT = 'CSV', FIRSTROW = 2, FIELDTERMINATOR = ';', ROWTERMINATOR = '0x0d0a', CODEPAGE = '65001', TABLOCK);
END;
GO


-- 1.2.5 Translate every name from Portuguese to English
-- WHAT: renames every table and column. The note on each line says what the Portuguese word means.
-- WHY: the rest of the project can then be read in plain English, and anyone can trace a name back to the source.

-- Visit times
IF OBJECT_ID('Raw_TemposAtracacao') IS NOT NULL
BEGIN
    EXEC sp_rename 'Raw_TemposAtracacao.IDAtracacao', 'VisitID', 'COLUMN';                    -- ship visit ID
    EXEC sp_rename 'Raw_TemposAtracacao.TEsperaAtracacao', 'WaitHours', 'COLUMN';             -- hours waiting for a loading spot
    EXEC sp_rename 'Raw_TemposAtracacao.TEsperaInicioOp', 'BeforeLoadingHours', 'COLUMN';     -- hours parked before loading starts
    EXEC sp_rename 'Raw_TemposAtracacao.TOperacao', 'LoadingHours', 'COLUMN';                 -- hours loading
    EXEC sp_rename 'Raw_TemposAtracacao.TEsperaDesatracacao', 'AfterLoadingHours', 'COLUMN';  -- hours parked after loading ends
    EXEC sp_rename 'Raw_TemposAtracacao.TAtracado', 'ParkedHours', 'COLUMN';                  -- total hours in the loading spot
    EXEC sp_rename 'Raw_TemposAtracacao.TEstadia', 'TotalHours', 'COLUMN';                    -- total hours at the port
    EXEC sp_rename 'Raw_TemposAtracacao', 'Raw_VisitTimes';                                   -- the whole table: visit times
END;
GO

-- Stoppages
IF OBJECT_ID('Raw_Paralisacao') IS NOT NULL
BEGIN
    EXEC sp_rename 'Raw_Paralisacao.IDTemposDescontos', 'StoppageID', 'COLUMN';             -- stoppage ID
    EXEC sp_rename 'Raw_Paralisacao.IDAtracacao', 'VisitID', 'COLUMN';                      -- ship visit ID
    EXEC sp_rename 'Raw_Paralisacao.DescricaoTempoDesconto', 'ReasonPortuguese', 'COLUMN';  -- why it stopped
    EXEC sp_rename 'Raw_Paralisacao.DTInicio', 'StoppedAt', 'COLUMN';                       -- when it stopped
    EXEC sp_rename 'Raw_Paralisacao.DTTermino', 'RestartedAt', 'COLUMN';                    -- when it started again
    EXEC sp_rename 'Raw_Paralisacao', 'Raw_Stoppages';                                      -- the whole table: stoppages
END;
GO

-- Ship visits
IF OBJECT_ID('Raw_Atracacao') IS NOT NULL
BEGIN
    EXEC sp_rename 'Raw_Atracacao.IDAtracacao', 'VisitID', 'COLUMN';                     -- ship visit ID
    EXEC sp_rename 'Raw_Atracacao.CDTUP', 'PortCode', 'COLUMN';                          -- port code
    EXEC sp_rename 'Raw_Atracacao.IDBerco', 'BerthID', 'COLUMN';                         -- loading spot ID
    EXEC sp_rename 'Raw_Atracacao.Berco', 'BerthName', 'COLUMN';                         -- loading spot name
    EXEC sp_rename 'Raw_Atracacao.PortoAtracacao', 'PortName', 'COLUMN';                 -- port name
    EXEC sp_rename 'Raw_Atracacao.Coordenadas', 'MapLocation', 'COLUMN';                 -- map location
    EXEC sp_rename 'Raw_Atracacao.ApelidoInstalacao', 'PortNickname', 'COLUMN';          -- port nickname
    EXEC sp_rename 'Raw_Atracacao.ComplexoPortuario', 'PortGroup', 'COLUMN';             -- group of nearby ports
    EXEC sp_rename 'Raw_Atracacao.TipoAutoridade', 'PublicOrPrivate', 'COLUMN';          -- public or private port
    EXEC sp_rename 'Raw_Atracacao.DataAtracacao', 'ParkedAt', 'COLUMN';                  -- when the ship parked at the loading spot
    EXEC sp_rename 'Raw_Atracacao.DataChegada', 'ArrivedAt', 'COLUMN';                   -- when the ship arrived and started waiting
    EXEC sp_rename 'Raw_Atracacao.DataDesatracacao', 'LeftAt', 'COLUMN';                 -- when the ship left the loading spot
    EXEC sp_rename 'Raw_Atracacao.DataInicioOperacao', 'LoadingStarted', 'COLUMN';       -- when loading started
    EXEC sp_rename 'Raw_Atracacao.DataTerminoOperacao', 'LoadingEnded', 'COLUMN';        -- when loading finished
    EXEC sp_rename 'Raw_Atracacao.Ano', 'VisitYear', 'COLUMN';                           -- year
    EXEC sp_rename 'Raw_Atracacao.Mes', 'VisitMonth', 'COLUMN';                          -- month
    EXEC sp_rename 'Raw_Atracacao.TipoOperacao', 'VisitReason', 'COLUMN';                -- why the ship came
    EXEC sp_rename 'Raw_Atracacao.TipoNavegacao', 'TripType', 'COLUMN';                  -- overseas or local trip
    EXEC sp_rename 'Raw_Atracacao.NacionalidadeArmador', 'OwnerNationality', 'COLUMN';   -- ship owner's nationality code
    EXEC sp_rename 'Raw_Atracacao.FlagMCOperacaoAtracacao', 'CargoMovedFlag', 'COLUMN';  -- 1 = cargo was moved
    EXEC sp_rename 'Raw_Atracacao.Terminal', 'TerminalName', 'COLUMN';                   -- terminal name
    EXEC sp_rename 'Raw_Atracacao.Municipio', 'City', 'COLUMN';                          -- city
    EXEC sp_rename 'Raw_Atracacao.UF', 'StateName', 'COLUMN';                            -- state name
    EXEC sp_rename 'Raw_Atracacao.SGUF', 'StateCode', 'COLUMN';                          -- state short code
    EXEC sp_rename 'Raw_Atracacao.RegiaoGeografica', 'Region', 'COLUMN';                 -- region of Brazil
    EXEC sp_rename 'Raw_Atracacao.RegiaoHidrografica', 'RiverRegion', 'COLUMN';          -- river region
    EXEC sp_rename 'Raw_Atracacao.InstalacaoEmRio', 'OnRiver', 'COLUMN';                 -- is the port on a river?
    EXEC sp_rename 'Raw_Atracacao.NumeroCapitania', 'HarbourMasterNumber', 'COLUMN';     -- harbour master number
    EXEC sp_rename 'Raw_Atracacao.NumeroIMO', 'ShipNumber', 'COLUMN';                    -- the ship's own ID number
    EXEC sp_rename 'Raw_Atracacao', 'Raw_ShipVisits';                                    -- the whole table: ship visits
END;
GO

-- Cargo
IF OBJECT_ID('Raw_Carga') IS NOT NULL
BEGIN
    EXEC sp_rename 'Raw_Carga.IDCarga', 'CargoID', 'COLUMN';                              -- cargo row ID
    EXEC sp_rename 'Raw_Carga.IDAtracacao', 'VisitID', 'COLUMN';                          -- ship visit ID (links to the ship visits table)
    EXEC sp_rename 'Raw_Carga.Origem', 'CameFrom', 'COLUMN';                              -- where the cargo came from
    EXEC sp_rename 'Raw_Carga.Destino', 'GoingTo', 'COLUMN';                              -- where the cargo is going
    EXEC sp_rename 'Raw_Carga.CDMercadoria', 'GoodsCode', 'COLUMN';                       -- cargo code (2601 = iron ore)
    EXEC sp_rename 'Raw_Carga.TipoOperacaoCarga', 'CargoMoveType', 'COLUMN';              -- export, import and so on
    EXEC sp_rename 'Raw_Carga.CargaGeralAcondicionamento', 'LooseOrContainer', 'COLUMN';  -- loose or in containers
    EXEC sp_rename 'Raw_Carga.ConteinerEstado', 'ContainerFullOrEmpty', 'COLUMN';         -- container full or empty
    EXEC sp_rename 'Raw_Carga.TipoNavegacao', 'TripType', 'COLUMN';                       -- overseas or local trip
    EXEC sp_rename 'Raw_Carga.FlagAutorizacao', 'ApprovedFlag', 'COLUMN';                 -- S = approved record
    EXEC sp_rename 'Raw_Carga.FlagCabotagem', 'CoastalTripFlag', 'COLUMN';                -- 1 = local coastal trip
    EXEC sp_rename 'Raw_Carga.FlagCabotagemMovimentacao', 'CoastalCargoFlag', 'COLUMN';   -- 1 = counted as coastal cargo
    EXEC sp_rename 'Raw_Carga.FlagConteinerTamanho', 'ContainerSize', 'COLUMN';           -- container size
    EXEC sp_rename 'Raw_Carga.FlagLongoCurso', 'OverseasTripFlag', 'COLUMN';              -- 1 = overseas trip
    EXEC sp_rename 'Raw_Carga.FlagMCOperacaoCarga', 'RealCargoFlag', 'COLUMN';            -- 1 = counts as real cargo movement
    EXEC sp_rename 'Raw_Carga.FlagOffshore', 'OffshoreFlag', 'COLUMN';                    -- 1 = offshore
    EXEC sp_rename 'Raw_Carga.FlagTransporteViaInterior', 'RiverTripFlag', 'COLUMN';      -- 1 = moved by river
    EXEC sp_rename 'Raw_Carga.PercursoViasInteriores', 'RiverRoute1', 'COLUMN';           -- river route type
    EXEC sp_rename 'Raw_Carga.PercursoInteriores', 'RiverRoute2', 'COLUMN';               -- river route type (second column)
    EXEC sp_rename 'Raw_Carga.STNaturezaCarga', 'OneCargoTypeOrShared', 'COLUMN';         -- one cargo type on the ship, or shared
    EXEC sp_rename 'Raw_Carga.STSH2', 'OneProductGroupOrShared', 'COLUMN';                -- same idea, by broad product group
    EXEC sp_rename 'Raw_Carga.STSH4', 'OneProductOrShared', 'COLUMN';                     -- same idea, by exact product
    EXEC sp_rename 'Raw_Carga.NaturezaCarga', 'CargoType', 'COLUMN';                      -- type of cargo, like dry bulk or liquid
    EXEC sp_rename 'Raw_Carga.Sentido', 'Direction', 'COLUMN';                            -- loaded or unloaded
    EXEC sp_rename 'Raw_Carga.TEU', 'ContainerCount', 'COLUMN';                           -- number of containers
    EXEC sp_rename 'Raw_Carga.QTCarga', 'Quantity', 'COLUMN';                             -- quantity
    EXEC sp_rename 'Raw_Carga.VLPesoCargaBruta', 'WeightTonnes', 'COLUMN';                -- weight in tonnes
    EXEC sp_rename 'Raw_Carga', 'Raw_Cargo';                                              -- the whole table: cargo
END;
GO

-- Words inside the data that stay in Portuguese
-- Embarcados    = loaded onto the ship
-- Desembarcados = unloaded
-- Longo Curso   = overseas trip
-- Cabotagem     = trip along the coast
-- Interior      = river trip
-- The stoppage reasons are translated in step 2.5.4


-- 1.2.6 Check every row arrived
-- LOOK FOR: should_be and i_got match on every line.
SELECT 'Ship visits' AS table_name, 481304 AS should_be, COUNT(*) AS i_got FROM Raw_ShipVisits
UNION ALL
SELECT 'Visit times', 481304, COUNT(*) FROM Raw_VisitTimes
UNION ALL
SELECT 'Stoppages', 787452, COUNT(*) FROM Raw_Stoppages
UNION ALL
SELECT 'Cargo', 11733251, COUNT(*) FROM Raw_Cargo;
GO


-- 1.3 Look at how the tables are built
-- WHAT: this lists every column in our four tables, like reading the contents page of a book.
-- LOOK FOR: DATA_TYPE = what kind of data it holds. IS_NULLABLE = YES means blanks are allowed.

SELECT TABLE_NAME,
       ORDINAL_POSITION,   -- the column's place in the table (1st, 2nd, 3rd...)
       COLUMN_NAME,
       DATA_TYPE,
       IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS   -- a built-in list SQL Server keeps about your tables
WHERE TABLE_NAME LIKE 'Raw%'      -- only our raw tables
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO


-- 1.4.1 Look at some real rows
-- WHAT: this shows the first 10 rows of each table, so we can see what the data actually looks like.
-- LOOK FOR: broken letters (like BerÃ§o), extra .0 on the IDs, and NULL (which means the value is missing).

SELECT TOP 10 *
FROM Raw_ShipVisits;        -- ship visits

SELECT TOP 10 *
FROM Raw_VisitTimes;  -- hours for each part of the visit

SELECT TOP 10 *
FROM Raw_Stoppages;      -- loading stoppages

SELECT TOP 10 *
FROM Raw_Cargo;            -- cargo
GO


-- 1.4.2 See the different values in the columns we'll filter on
-- WHAT: soon we'll keep only iron ore that was loaded onto ships going overseas. First we check how those words are written.
-- LOOK FOR: the same thing written two ways, like 2601 and 2601.0.

-- How is the iron ore code written?
SELECT GoodsCode,
       COUNT(*) AS total_rows
FROM Raw_Cargo
WHERE GoodsCode LIKE '2601%'   -- anything that starts with 2601
GROUP BY GoodsCode;

-- Loaded or unloaded?
SELECT Direction,
       COUNT(*) AS total_rows
FROM Raw_Cargo
GROUP BY Direction;

-- Overseas or local trip?
SELECT TripType,
       COUNT(*) AS total_rows
FROM Raw_Cargo
GROUP BY TripType;

-- Does it count as real cargo movement? (1 = yes)
SELECT RealCargoFlag,
       COUNT(*) AS total_rows
FROM Raw_Cargo
GROUP BY RealCargoFlag;
GO


-- FINDINGS 1.4.2: iron ore is written two ways
-- 17,303 rows say 2601 and 11,055 rows say 2601.0
-- DECISION: always include both. Using only 2601 would have missed 39% of the iron ore rows.


-- 1.4.3 Look for strange values
-- WHAT: this shows the 10 longest waits in the whole table, to see if any look impossible.
-- HOW: TRY_CONVERT(FLOAT, column) turns text into a number. If it can't, it gives NULL instead of crashing.
-- WHY WE NEED IT: as text, '9' sorts above '100', because text is compared one character at a time. As numbers, 100 is bigger.

-- The 10 longest waits
SELECT TOP 10
       VisitID,
       TRY_CONVERT(FLOAT, WaitHours) AS wait_hours,
       TRY_CONVERT(FLOAT, WaitHours) / 24 AS wait_days
FROM Raw_VisitTimes
ORDER BY wait_hours DESC;

-- Smallest, largest and average wait
SELECT MIN(TRY_CONVERT(FLOAT, WaitHours)) AS shortest_wait,
       MAX(TRY_CONVERT(FLOAT, WaitHours)) AS longest_wait,
       AVG(TRY_CONVERT(FLOAT, WaitHours)) AS average_wait
FROM Raw_VisitTimes;
GO


-- FINDINGS 1.4.3: some recorded waits can't be right
-- The longest recorded wait is 760 days (over 2 years), and the shortest is 1 minute
-- WHY IT MATTERS: these need checking before any average can be trusted


-- 1.4.4 Check what a blank wait really means
-- WHAT: finds the rows where the wait is blank, then checks if the ship parked at the same moment it arrived.
-- WHY: if both times match, the wait was really 0 hours, not missing.

SELECT COUNT(*) AS blank_waits,

       SUM(CASE WHEN a.ArrivedAt = a.ParkedAt THEN 1 ELSE 0 END) AS really_zero,

       SUM(CASE WHEN a.ArrivedAt IS NULL
                  OR a.ParkedAt IS NULL THEN 1 ELSE 0 END) AS dates_missing

FROM Raw_VisitTimes AS t
JOIN Raw_ShipVisits AS a
    ON t.VisitID = a.VisitID   -- match each wait to its ship visit
WHERE t.WaitHours IS NULL;      -- only the blank ones
GO


-- FINDINGS 1.4.4: 48,046 waits are blank, and blank doesn't always mean missing
-- 32,970 are really zero: the ship arrived and parked at the same time, so it didn't wait
-- 475 are truly missing: the arrival or parking date was never recorded
-- 14,601 are unexplained: both dates are there and they're different (checked in 1.4.5)
-- WHY IT MATTERS: AVG skips blanks, so leaving out the real zeros makes the average wait look too high


-- 1.4.5 Look at the blank waits we can't explain
-- WHAT: shows ships where both dates exist but the wait was left blank, and works out the wait ourselves.
-- HOW: TRY_CONVERT(DATETIME, column, 103) turns text into a date. 103 means day/month/year.
-- HOW: DATEDIFF(HOUR, start, end) counts the hours between two dates.

-- How long were these waits really?
SELECT COUNT(*) AS total_rows,
       MIN(DATEDIFF(HOUR, TRY_CONVERT(DATETIME, a.ArrivedAt, 103), TRY_CONVERT(DATETIME, a.ParkedAt, 103))) AS shortest_hours,
       MAX(DATEDIFF(HOUR, TRY_CONVERT(DATETIME, a.ArrivedAt, 103), TRY_CONVERT(DATETIME, a.ParkedAt, 103))) AS longest_hours
FROM Raw_VisitTimes AS t
JOIN Raw_ShipVisits AS a
    ON t.VisitID = a.VisitID
WHERE t.WaitHours IS NULL
AND a.ArrivedAt <> a.ParkedAt;   -- <> means "not equal to"

-- See 10 of them
SELECT TOP 10
       a.VisitID,
       a.PortName,
       a.ArrivedAt,      -- arrived
       a.ParkedAt,    -- parked at the loading spot
       DATEDIFF(HOUR, TRY_CONVERT(DATETIME, a.ArrivedAt, 103), TRY_CONVERT(DATETIME, a.ParkedAt, 103)) AS wait_hours
FROM Raw_VisitTimes AS t
JOIN Raw_ShipVisits AS a
    ON t.VisitID = a.VisitID
WHERE t.WaitHours IS NULL
AND a.ArrivedAt <> a.ParkedAt
ORDER BY wait_hours DESC;
GO

-- FINDINGS 1.4.5: 14,601 waits are blank even though both dates are there
-- The longest works out to 175,404 hours (20 years), which is impossible
-- The top ones look like typing mistakes, such as 2005 typed instead of 2025
-- The shortest is about 1 hour, so some normal waits were left blank too, and the data doesn't say why
-- DECISION: work out every wait ourselves from the dates, and mark impossible ones instead of deleting them

-- 1.5 Find the unique ID in each table
-- WHAT: checks that every row has its own ID, like a passport number. No repeats and no blanks.
-- LOOK FOR: total_rows and unique_ids should be the same, and missing_ids should be 0.
-- NOTE: the cargo table is huge, so this can take a minute or two.

SELECT 'Ship visits' AS table_name,
       COUNT(*) AS total_rows,
       COUNT(DISTINCT VisitID) AS unique_ids,
       SUM(CASE WHEN VisitID IS NULL THEN 1 ELSE 0 END) AS missing_ids
FROM Raw_ShipVisits
UNION ALL
SELECT 'Visit times',
       COUNT(*),
       COUNT(DISTINCT VisitID),
       SUM(CASE WHEN VisitID IS NULL THEN 1 ELSE 0 END)
FROM Raw_VisitTimes
UNION ALL
SELECT 'Stoppages',
       COUNT(*),
       COUNT(DISTINCT StoppageID),
       SUM(CASE WHEN StoppageID IS NULL THEN 1 ELSE 0 END)
FROM Raw_Stoppages
UNION ALL
SELECT 'Cargo',
       COUNT(*),
       COUNT(DISTINCT CargoID),
       SUM(CASE WHEN CargoID IS NULL THEN 1 ELSE 0 END)
FROM Raw_Cargo;
GO

-- FINDINGS 1.5: three tables are perfect, one has a repeated ID
-- Ship visits, visit times and cargo: every row has its own ID, with no repeats and no blanks
-- Stoppages: 787,452 rows but 787,451 unique IDs, so one ID appears twice
-- No table has a missing ID
-- WHY IT MATTERS: a repeated row could count the same stoppage twice

-- 1.5.3 Find the repeated stoppage
-- WHAT: finds the ID that appears more than once, then shows its full rows side by side.
-- LOOK FOR: are both rows exactly the same, or is something different?

SELECT *
FROM Raw_Stoppages
WHERE StoppageID IN (
    SELECT StoppageID          -- this inner part finds the repeated ID
    FROM Raw_Stoppages
    GROUP BY StoppageID
    HAVING COUNT(*) > 1               -- keep only IDs that appear more than once
);
GO
-- FINDINGS 1.5.3: the repeated ID is two different stoppages, not a duplicate
-- Row 1: ship visit 1563216, stopped for rain or bad weather on 24 March 2025
-- Row 2: ship visit 1563220, stopped waiting for road transport on 25 April 2025
-- DECISION: keep both, and give every stoppage a new ID of our own in the final table
-- WHY IT MATTERS: deleting by ID alone would have removed a real event


-- 1.6 Check the tables link together
-- WHAT: looks for rows with no partner, like a cargo record for a ship that doesn't exist.
-- HOW: LEFT JOIN keeps everything from the first table. If the second table has no match, its columns come back as NULL.
-- NOTE: this can take a minute, because the cargo table is huge.

-- Cargo with no ship visit (we want 0)
SELECT COUNT(*) AS cargo_with_no_ship
FROM Raw_Cargo AS c
LEFT JOIN Raw_ShipVisits AS a
    ON c.VisitID = a.VisitID
WHERE a.VisitID IS NULL;

-- Stoppages with no ship visit (we want 0)
SELECT COUNT(*) AS stoppages_with_no_ship
FROM Raw_Stoppages AS p
LEFT JOIN Raw_ShipVisits AS a
    ON p.VisitID = a.VisitID
WHERE a.VisitID IS NULL;

-- Ship visits with no cargo (some is normal, not every ship comes to load)
SELECT COUNT(*) AS ships_with_no_cargo
FROM Raw_ShipVisits AS a
LEFT JOIN Raw_Cargo AS c
    ON a.VisitID = c.VisitID
WHERE c.VisitID IS NULL;
GO


-- FINDINGS 1.6: the tables link together cleanly
-- Cargo with no ship visit: 0
-- Stoppages with no ship visit: 0
-- Ship visits with no cargo: 85,297 out of 481,304 (about 18%)
-- That can be normal: some visits aren't for cargo, like the "Marinha" (navy) visit
-- WHY IT MATTERS: we only keep ships that loaded iron ore, so visits with no cargo drop out by themselves


-- 1.6.4 Count how many cargo rows one ship can have
-- WHAT: counts the cargo rows for each ship visit and shows the 5 biggest.
-- WHY: if a ship has 1,000 cargo rows and we join the tables, its waiting time appears 1,000 times too.

-- The 5 ship visits with the most cargo rows
SELECT TOP 5
       VisitID,
       COUNT(*) AS cargo_rows
FROM Raw_Cargo
GROUP BY VisitID
ORDER BY cargo_rows DESC;

-- The average number of cargo rows per ship visit
SELECT AVG(cargo_rows) AS average_cargo_rows
FROM (
    SELECT VisitID,
           COUNT(*) AS cargo_rows
    FROM Raw_Cargo
    GROUP BY VisitID
) AS cargo_per_ship;
GO


-- 1.7 Save the starting numbers
-- WHAT: saves our starting totals in a small table, like taking a "before" photo.
-- WHY: after cleaning, we compare against it to prove nothing went missing.

DROP TABLE IF EXISTS Check_StartingTotals;  -- remove the old copy, so it's safe to run again

SELECT 'Ship visits' AS what_we_counted,
       CAST(COUNT(*) AS DECIMAL(18,2)) AS total
INTO Check_StartingTotals                   -- INTO saves the result as a new table
FROM Raw_ShipVisits
UNION ALL
SELECT 'Visit times', COUNT(*)
FROM Raw_VisitTimes
UNION ALL
SELECT 'Stoppages', COUNT(*)
FROM Raw_Stoppages
UNION ALL
SELECT 'Cargo rows', COUNT(*)
FROM Raw_Cargo
UNION ALL
SELECT 'Iron ore cargo rows', COUNT(*)
FROM Raw_Cargo
WHERE GoodsCode IN ('2601', '2601.0')    -- both ways iron ore is written
UNION ALL
SELECT 'Iron ore tonnes', CAST(SUM(TRY_CONVERT(FLOAT, WeightTonnes)) AS DECIMAL(18,2))
FROM Raw_Cargo
WHERE GoodsCode IN ('2601', '2601.0');

-- See what we saved
SELECT *
FROM Check_StartingTotals;
GO

-- FINDINGS 1.7: starting totals saved
-- Ship visits 481,304 | Visit times 481,304 | Stoppages 787,452 | Cargo rows 11,733,251
-- Iron ore: 28,358 cargo rows, about 1.94 billion tonnes
-- This includes all iron ore moved (loaded, unloaded, overseas and local). We narrow it to exports later.


-- ============================================================
-- PHASE 2: CLEAN THE DATA
-- ============================================================

-- 2.1 Make clean copies with only the iron ore ships
-- WHAT: copies just the rows we need into new Clean tables. The Raw tables stay untouched.
-- HOW: first keep the iron ore cargo, then keep only the ship visits, times and stoppages that belong to it.

DROP TABLE IF EXISTS Clean_Cargo;
DROP TABLE IF EXISTS Clean_ShipVisits;
DROP TABLE IF EXISTS Clean_VisitTimes;
DROP TABLE IF EXISTS Clean_Stoppages;

-- Iron ore cargo only
SELECT *
INTO Clean_Cargo
FROM Raw_Cargo
WHERE GoodsCode IN ('2601', '2601.0');

-- Only the ship visits that had iron ore
SELECT *
INTO Clean_ShipVisits
FROM Raw_ShipVisits
WHERE VisitID IN (SELECT VisitID FROM Clean_Cargo);

-- Only the times for those ships
SELECT *
INTO Clean_VisitTimes
FROM Raw_VisitTimes
WHERE VisitID IN (SELECT VisitID FROM Clean_Cargo);

-- Only the stoppages for those ships
SELECT *
INTO Clean_Stoppages
FROM Raw_Stoppages
WHERE VisitID IN (SELECT VisitID FROM Clean_Cargo);

-- Count what we kept
SELECT 'Cargo' AS table_name, COUNT(*) AS total_rows FROM Clean_Cargo
UNION ALL
SELECT 'Ship visits', COUNT(*) FROM Clean_ShipVisits
UNION ALL
SELECT 'Visit times', COUNT(*) FROM Clean_VisitTimes
UNION ALL
SELECT 'Stoppages', COUNT(*) FROM Clean_Stoppages;
GO

-- FINDINGS 2.1: clean copies made, iron ore only
-- Cargo went from 11,733,251 rows to 28,358, which matches our starting total
-- 21,390 ship visits carried iron ore, and all of them have a matching times row
-- 9,559 stoppages belong to those ships
-- The Raw tables are untouched, so we can start again at any time


-- 2.2 Look for duplicate cargo rows
-- WHAT: we know every cargo ID is unique, but the same cargo could be entered twice with a new ID. This looks for that.
-- HOW: PARTITION BY puts matching rows in a group, and ROW_NUMBER counts them 1, 2, 3. Anything above 1 is a repeat.
-- NOTE: this only looks. It doesn't delete anything.

-- How many possible repeats, and how many tonnes?
WITH cargo_check AS
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY VisitID, CameFrom, GoingTo, CargoMoveType, Direction, WeightTonnes
               ORDER BY CargoID
           ) AS row_num
    FROM Clean_Cargo
)
SELECT COUNT(*) AS possible_repeats,
       SUM(TRY_CONVERT(FLOAT, WeightTonnes)) AS tonnes_in_repeats
FROM cargo_check
WHERE row_num > 1;

-- See 10 of them, biggest first
WITH cargo_check AS
(
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY VisitID, CameFrom, GoingTo, CargoMoveType, Direction, WeightTonnes
               ORDER BY CargoID
           ) AS row_num
    FROM Clean_Cargo
)
SELECT TOP 10
       CargoID,
       VisitID,
       CameFrom,
       GoingTo,
       Direction,
       WeightTonnes,
       row_num
FROM cargo_check
WHERE row_num > 1
ORDER BY TRY_CONVERT(FLOAT, WeightTonnes) DESC;
GO


-- FINDINGS 2.2: 915 cargo rows look like repeats, worth 14.2 million tonnes (0.7% of the iron ore)
-- They match on ship, route, direction and weight, but each has its own cargo ID
-- They could be typing mistakes, or one load split evenly between two buyers
-- DECISION: don't delete yet, test them against the size of a real ship first

-- 2.2.4 Test if the repeats are real
-- WHAT: adds up the full load of every ship that has a repeat, then checks if any ship could really carry that much.
-- HOW: the biggest ore ships hold about 400,000 tonnes, so anything well above that is impossible.

WITH cargo_check AS
(
    SELECT VisitID,
           TRY_CONVERT(FLOAT, WeightTonnes) AS tonnes,
           ROW_NUMBER() OVER (
               PARTITION BY VisitID, CameFrom, GoingTo, CargoMoveType, Direction, WeightTonnes
               ORDER BY CargoID
           ) AS row_num
    FROM Clean_Cargo
),
ship_totals AS
(
    SELECT VisitID,
           SUM(tonnes) AS total_load,       -- the ship's load, counting every row
           MAX(row_num) AS most_repeats     -- above 1 means this ship has a repeat
    FROM cargo_check
    GROUP BY VisitID
)
SELECT COUNT(*) AS ships_with_repeats,
       MAX(total_load) AS biggest_load,
       SUM(CASE WHEN total_load > 400000 THEN 1 ELSE 0 END) AS ships_over_400k
FROM ship_totals
WHERE most_repeats > 1;
GO


-- FINDINGS 2.2.4: the repeats are possible, so we keep them
-- 237 ship visits have repeated-looking cargo rows
-- The biggest load is 390,232 tonnes, which a real ore ship can carry
-- 0 ships went over 400,000 tonnes
-- DECISION: keep all 915 rows, because there's no proof they're mistakes
-- LIMITATION: a few could still be real duplicates, but they're at most 0.7% of the tonnes

-- 2.3 Count the missing values
-- WHAT: counts the blanks in the columns we need most, now that we only have iron ore ships.
-- WHY: without an arrival date and a parking date, we can't work out how long a ship waited.

-- Ship visits
SELECT COUNT(*) AS total_visits,
       SUM(CASE WHEN ArrivedAt IS NULL THEN 1 ELSE 0 END) AS no_arrival,
       SUM(CASE WHEN ParkedAt IS NULL THEN 1 ELSE 0 END) AS no_parking,
       SUM(CASE WHEN LoadingStarted IS NULL THEN 1 ELSE 0 END) AS no_loading_start,
       SUM(CASE WHEN LoadingEnded IS NULL THEN 1 ELSE 0 END) AS no_loading_end,
       SUM(CASE WHEN LeftAt IS NULL THEN 1 ELSE 0 END) AS no_departure,
       SUM(CASE WHEN PortName IS NULL THEN 1 ELSE 0 END) AS no_port_name,
       SUM(CASE WHEN BerthID IS NULL THEN 1 ELSE 0 END) AS no_berth
FROM Clean_ShipVisits;

-- Cargo
SELECT COUNT(*) AS total_cargo_rows,
       SUM(CASE WHEN WeightTonnes IS NULL THEN 1 ELSE 0 END) AS no_weight,
       SUM(CASE WHEN GoingTo IS NULL THEN 1 ELSE 0 END) AS no_destination,
       SUM(CASE WHEN Direction IS NULL THEN 1 ELSE 0 END) AS no_direction
FROM Clean_Cargo;
GO


-- FINDINGS 2.3: no missing values in the columns we need
-- All 21,390 ship visits have all five dates, a port name and a loading spot
-- All 28,358 cargo rows have a weight, a destination and a direction
-- WHY IT MATTERS: we can work out the waiting time for every single iron ore ship


-- 2.4.2 Fix the IDs and the iron ore code
-- WHAT: removes the extra .0, so 1165349.0 becomes 1165349, and 2601.0 becomes 2601.
-- HOW: turn the text into a number (FLOAT), then into a whole number (INT). The .0 disappears.
-- THEN: ALTER COLUMN changes the column from text to a real number column.

-- Step 1: remove the .0
UPDATE Clean_ShipVisits
SET VisitID = TRY_CONVERT(INT, TRY_CONVERT(FLOAT, VisitID));

UPDATE Clean_VisitTimes
SET VisitID = TRY_CONVERT(INT, TRY_CONVERT(FLOAT, VisitID));

UPDATE Clean_Stoppages
SET VisitID = TRY_CONVERT(INT, TRY_CONVERT(FLOAT, VisitID)),
    StoppageID = TRY_CONVERT(INT, TRY_CONVERT(FLOAT, StoppageID));

UPDATE Clean_Cargo
SET VisitID = TRY_CONVERT(INT, TRY_CONVERT(FLOAT, VisitID)),
    CargoID = TRY_CONVERT(INT, TRY_CONVERT(FLOAT, CargoID)),
    GoodsCode = '2601';     -- every row here is iron ore, so write it one way

-- Step 2: make them real number columns
ALTER TABLE Clean_ShipVisits ALTER COLUMN VisitID INT;
ALTER TABLE Clean_VisitTimes ALTER COLUMN VisitID INT;
ALTER TABLE Clean_Stoppages ALTER COLUMN VisitID INT;
ALTER TABLE Clean_Stoppages ALTER COLUMN StoppageID INT;
ALTER TABLE Clean_Cargo ALTER COLUMN VisitID INT;
ALTER TABLE Clean_Cargo ALTER COLUMN CargoID INT;

-- Check 1: every cargo row should still find its ship (should be 28358)
SELECT COUNT(*) AS cargo_rows_matched
FROM Clean_Cargo AS c
JOIN Clean_ShipVisits AS a
    ON c.VisitID = a.VisitID;

-- Check 2: see the fixed IDs
SELECT TOP 5 CargoID, VisitID, GoodsCode
FROM Clean_Cargo;
GO


-- FINDINGS 2.4.2: IDs and iron ore code fixed
-- The .0 is gone from every ID, and the IDs are now real number columns
-- Iron ore is now written one way: 2601
-- All 28,358 cargo rows still find their ship, so nothing broke


-- 2.4.4 Turn the dates and weights into real dates and numbers
-- WHAT: right now 05/03/2021 is just text. SQL can't tell if it's 5 March or 3 May, and can't do maths with it.
-- HOW: 103 tells SQL to read it as day/month/year. 120 writes it back as year-month-day, which can't be mixed up.
-- THEN: ALTER COLUMN turns the text column into a real date column.


-- Step 1: rewrite the ship dates in a safe format
UPDATE Clean_ShipVisits
SET ArrivedAt         = CONVERT(VARCHAR(19), TRY_CONVERT(DATETIME2(0), ArrivedAt, 103), 120),
    ParkedAt       = CONVERT(VARCHAR(19), TRY_CONVERT(DATETIME2(0), ParkedAt, 103), 120),
    LoadingStarted  = CONVERT(VARCHAR(19), TRY_CONVERT(DATETIME2(0), LoadingStarted, 103), 120),
    LoadingEnded = CONVERT(VARCHAR(19), TRY_CONVERT(DATETIME2(0), LoadingEnded, 103), 120),
    LeftAt    = CONVERT(VARCHAR(19), TRY_CONVERT(DATETIME2(0), LeftAt, 103), 120);

-- Step 2: make them real date columns
ALTER TABLE Clean_ShipVisits ALTER COLUMN ArrivedAt DATETIME2(0);
ALTER TABLE Clean_ShipVisits ALTER COLUMN ParkedAt DATETIME2(0);
ALTER TABLE Clean_ShipVisits ALTER COLUMN LoadingStarted DATETIME2(0);
ALTER TABLE Clean_ShipVisits ALTER COLUMN LoadingEnded DATETIME2(0);
ALTER TABLE Clean_ShipVisits ALTER COLUMN LeftAt DATETIME2(0);

-- Stoppage dates are already year-month-day, so they can change straight away
ALTER TABLE Clean_Stoppages ALTER COLUMN StoppedAt DATETIME2(0);
ALTER TABLE Clean_Stoppages ALTER COLUMN RestartedAt DATETIME2(0);

-- Step 3: make the weight a real number (FLOAT first, then 3 decimal places)
ALTER TABLE Clean_Cargo ALTER COLUMN WeightTonnes FLOAT;
ALTER TABLE Clean_Cargo ALTER COLUMN WeightTonnes DECIMAL(18,3);
GO   -- finish everything above before reading what's below

-- Check 1: did we lose any dates? (should be 0)
SELECT COUNT(*) AS lost_dates
FROM Clean_ShipVisits
WHERE ArrivedAt IS NULL
OR ParkedAt IS NULL
OR LoadingStarted IS NULL
OR LoadingEnded IS NULL
OR LeftAt IS NULL;

-- Check 2: do the tonnes still match? (should be about 1944208683.03)
SELECT SUM(WeightTonnes) AS total_tonnes
FROM Clean_Cargo;

-- Check 3: see the real dates
SELECT TOP 5 VisitID, ArrivedAt, ParkedAt, LeftAt
FROM Clean_ShipVisits;
GO

-- FINDINGS 2.4.4: dates and weights are now real dates and numbers
-- 0 dates were lost in the change
-- Total weight is still 1,944,208,683 tonnes, the same as our starting total
-- WHY IT MATTERS: SQL can now work out the hours between two dates, which is how we get the waiting time


-- 2.5.1 List the text we need to fix
-- WHAT: shows every port name and every stoppage reason once, with how often each appears.
-- WHY: I can only fix the broken words if I can see them all.

-- Every port that handled iron ore
SELECT PortCode,              -- port code
       PortName,     -- port name
       StateCode,               -- state
       COUNT(*) AS ship_visits
FROM Clean_ShipVisits
GROUP BY PortCode, PortName, StateCode
ORDER BY ship_visits DESC;

-- Every reason loading stopped
SELECT ReasonPortuguese,
       COUNT(*) AS total_stoppages
FROM Clean_Stoppages
GROUP BY ReasonPortuguese
ORDER BY total_stoppages DESC;
GO


-- FINDINGS 2.5.1: the port names and stoppage reasons have broken Portuguese letters
-- Rain or bad weather is the most common reason loading stopped, with 3,952 stoppages
-- Porto Gregório Curvo has the most visits (8,918), more than double any other port
-- That doesn't make it the biggest: it's a river port, and river barges carry much less than ocean ships
-- WHY IT MATTERS: counting visits isn't the same as counting tonnes


-- 2.5.2 Fix the broken Portuguese letters
-- WHAT: swaps each broken pair for the right letter, so TubarÃ£o becomes Tubarão.
-- WHY IT HAPPENED: letters like ã were saved one way and opened another way, so one letter turned into two odd ones.
-- HOW: REPLACE(text, old, new), one inside the other. Each one fixes one letter.
-- HOW: COLLATE Latin1_General_BIN2 means "match exactly". Without it, SQL can treat similar letters as the same and swap good ones too.
-- HOW: NCHAR(173) is an invisible character. The broken í contains it, so I have to use its number.

-- Port names and loading spot names
UPDATE Clean_ShipVisits
SET PortName =
        REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
            PortName COLLATE Latin1_General_BIN2,
            N'Ã£', N'ã'), N'Ã§', N'ç'), N'Ã³', N'ó'), N'Ã¡', N'á'), N'Ã©', N'é'), N'Ãª', N'ê'),
            N'Ãµ', N'õ'), N'Ã¢', N'â'), N'Ãº', N'ú'), N'Ã´', N'ô'), N'Ã' + NCHAR(173), N'í'),
    BerthName =
        REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
            BerthName COLLATE Latin1_General_BIN2,
            N'Ã£', N'ã'), N'Ã§', N'ç'), N'Ã³', N'ó'), N'Ã¡', N'á'), N'Ã©', N'é'), N'Ãª', N'ê'),
            N'Ãµ', N'õ'), N'Ã¢', N'â'), N'Ãº', N'ú'), N'Ã´', N'ô'), N'Ã' + NCHAR(173), N'í');

-- Stoppage reasons
UPDATE Clean_Stoppages
SET ReasonPortuguese =
        REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
            ReasonPortuguese COLLATE Latin1_General_BIN2,
            N'Ã£', N'ã'), N'Ã§', N'ç'), N'Ã³', N'ó'), N'Ã¡', N'á'), N'Ã©', N'é'), N'Ãª', N'ê'),
            N'Ãµ', N'õ'), N'Ã¢', N'â'), N'Ãº', N'ú'), N'Ã´', N'ô'), N'Ã' + NCHAR(173), N'í');

-- Check 1: anything still broken? (we want no rows)
SELECT DISTINCT PortName AS still_broken
FROM Clean_ShipVisits
WHERE PortName COLLATE Latin1_General_BIN2 LIKE N'%Ã%'
UNION
SELECT DISTINCT BerthName
FROM Clean_ShipVisits
WHERE BerthName COLLATE Latin1_General_BIN2 LIKE N'%Ã%'
UNION
SELECT DISTINCT ReasonPortuguese
FROM Clean_Stoppages
WHERE ReasonPortuguese COLLATE Latin1_General_BIN2 LIKE N'%Ã%';

-- Check 2: see the fixed reasons
SELECT ReasonPortuguese,
       COUNT(*) AS total_stoppages
FROM Clean_Stoppages
GROUP BY ReasonPortuguese
ORDER BY total_stoppages DESC;
GO


-- FINDINGS 2.5.2: the Portuguese letters are fixed
-- All port names and stoppage reasons now read properly, like Tubarão and embarcação
-- The check found 4 loading spots still broken, because of a capital Ç I hadn't included
-- WHY IT MATTERS: always check after a fix, because the first try often misses something

-- 2.5.3 Remove stray spaces from the names
-- WHAT: 'Tubarão ' with a space at the end looks the same to us, but it can cause problems later.
-- HOW: LEN ignores spaces at the end, so I use DATALENGTH, which counts everything. TRIM removes spaces from both ends.

-- How many names have stray spaces?
SELECT SUM(CASE WHEN DATALENGTH(PortName) <> DATALENGTH(TRIM(PortName)) THEN 1 ELSE 0 END) AS ports_with_spaces,
       SUM(CASE WHEN DATALENGTH(BerthName) <> DATALENGTH(TRIM(BerthName)) THEN 1 ELSE 0 END) AS berths_with_spaces
FROM Clean_ShipVisits;

-- Remove them
UPDATE Clean_ShipVisits
SET PortName = TRIM(PortName),
    BerthName = TRIM(BerthName);

-- Check again (both should be 0)
SELECT SUM(CASE WHEN DATALENGTH(PortName) <> DATALENGTH(TRIM(PortName)) THEN 1 ELSE 0 END) AS ports_with_spaces,
       SUM(CASE WHEN DATALENGTH(BerthName) <> DATALENGTH(TRIM(BerthName)) THEN 1 ELSE 0 END) AS berths_with_spaces
FROM Clean_ShipVisits;
GO

-- FINDINGS 2.5.3: no stray spaces in the port or loading spot names
-- 0 port names and 0 loading spot names had extra spaces, before and after TRIM
-- WHY IT MATTERS: a check that finds nothing is still worth doing, because now I know it's clean and I'm not guessing


-- 2.5.4 Fix the last 4 names and turn the stoppage reasons into English
-- WHAT: fixes BERÇO, then adds a new column with each reason in plain English.
-- HOW: CASE checks each reason and gives the English version. Anything rare goes into 'Other'.

-- Fix the capital Ç (NCHAR(135) is another invisible character)
UPDATE Clean_ShipVisits
SET BerthName = REPLACE(BerthName COLLATE Latin1_General_BIN2, N'Ã' + NCHAR(135), N'Ç');

-- Add an empty column for the English reason
IF COL_LENGTH('Clean_Stoppages', 'ReasonEnglish') IS NULL
ALTER TABLE Clean_Stoppages ADD ReasonEnglish VARCHAR(50);
GO   -- the new column must exist before we can fill it

-- Fill it in
UPDATE Clean_Stoppages
SET ReasonEnglish =
    CASE
        WHEN ReasonPortuguese LIKE N'Chuva%' THEN 'Rain or bad weather'
        WHEN ReasonPortuguese LIKE N'Manobra%' THEN 'Moving the ship'
        WHEN ReasonPortuguese LIKE N'Arquea%' THEN 'Measuring the load'
        WHEN ReasonPortuguese LIKE N'Problema operacional da embarca%' THEN 'Problem with the ship'
        WHEN ReasonPortuguese LIKE N'Troca de turno%' THEN 'Shift change'
        WHEN ReasonPortuguese LIKE N'Mudan%por%' THEN 'Changing cargo hold'
        WHEN ReasonPortuguese LIKE N'Quebra de equipamento%' THEN 'Equipment breakdown'
        WHEN ReasonPortuguese LIKE N'Sem opera%'
         AND ReasonPortuguese LIKE N'%do operador%' THEN 'Operator chose to stop'
        WHEN ReasonPortuguese LIKE N'Falta de energia%' THEN 'Power cut'
        WHEN ReasonPortuguese LIKE N'Aguardando transporte rodovi%' THEN 'Waiting for trucks'
        WHEN ReasonPortuguese LIKE N'Aguardando carga%' THEN 'Waiting for cargo'
        WHEN ReasonPortuguese LIKE N'Manuten%' THEN 'Maintenance'
        WHEN ReasonPortuguese LIKE N'Motivo de seguran%' THEN 'Safety'
        WHEN ReasonPortuguese LIKE N'Limpeza%' THEN 'Cleaning'
        ELSE 'Other'
    END;

-- Check 1: are the 4 names fixed? (they should say BERÇO)
SELECT DISTINCT BerthName
FROM Clean_ShipVisits
WHERE BerthName LIKE N'%BER%LESTE%'
OR BerthName LIKE N'%BER%OESTE%'
OR BerthName LIKE N'TMUT%';

-- Check 2: the reasons in English
SELECT ReasonEnglish,
       COUNT(*) AS total_stoppages
FROM Clean_Stoppages
GROUP BY ReasonEnglish
ORDER BY total_stoppages DESC;
GO

-- FINDINGS 2.5.4: stoppage reasons are now in English
-- Rain or bad weather is number 1: 3,952 of 9,559 stoppages (41%)
-- Moving the ship is number 2 (2,680) and measuring the load is number 3 (1,639)
-- Those three make up 87% of all stoppages, and equipment breakdown is only 174
-- CAREFUL: this counts how OFTEN loading stopped, not how LONG. We work out the hours later.


-- 2.6 Look for dates and waits that can't be right
-- WHAT: a ship must arrive, park, start loading, finish loading, then leave, in that order. This counts any that break the order.
-- ALSO: counts very long waits, because some could be typing mistakes.

-- Dates in the wrong order (we want 0 everywhere)
SELECT SUM(CASE WHEN ParkedAt < ArrivedAt THEN 1 ELSE 0 END) AS parked_before_arriving,
       SUM(CASE WHEN LoadingStarted < ParkedAt THEN 1 ELSE 0 END) AS started_before_parking,
       SUM(CASE WHEN LoadingEnded < LoadingStarted THEN 1 ELSE 0 END) AS finished_before_starting,
       SUM(CASE WHEN LeftAt < LoadingEnded THEN 1 ELSE 0 END) AS left_before_finishing
FROM Clean_ShipVisits;

-- Very long waits
SELECT MAX(DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0) AS longest_wait_days,
       SUM(CASE WHEN DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0 > 30 THEN 1 ELSE 0 END) AS over_30_days,
       SUM(CASE WHEN DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0 > 60 THEN 1 ELSE 0 END) AS over_60_days,
       SUM(CASE WHEN DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0 > 365 THEN 1 ELSE 0 END) AS over_1_year
FROM Clean_ShipVisits;

-- The 10 longest waits
SELECT TOP 10
       VisitID,
       PortName,
       ArrivedAt,
       ParkedAt,
       DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0 AS wait_days   -- 24.0 keeps the decimals
FROM Clean_ShipVisits
ORDER BY wait_days DESC;
GO


-- FINDINGS 2.6: the date order is perfect, but 4 waits can't be right
-- 0 ships have their dates in the wrong order
-- 203 ships (about 1%) waited over 30 days, and 35 waited over 60 days
-- 4 waits are over 1 year. The longest is 7,213 days (almost 20 years).
-- 3 of the 4 are January arrivals about a year too early, so someone probably typed the old year
-- After those 4, the longest wait is 104 days, which is long but possible
-- DECISION: mark waits over 1 year as wrong. Don't delete them, and don't guess the right date.
-- WHY IT MATTERS: the dates were in the right order, so only checking the length caught these
-- LIMITATION: smaller typing mistakes could still be hiding in the long waits I kept


-- 2.6.2 Mark the 4 impossible waits
-- WHAT: adds a column called WaitLooksWrong. 1 means don't trust this wait, 0 means it's fine.
-- WHY: the ship and its tonnes are still real, so we keep the row and only leave out its wait.

-- Add the new column
IF COL_LENGTH('Clean_ShipVisits', 'WaitLooksWrong') IS NULL
ALTER TABLE Clean_ShipVisits ADD WaitLooksWrong INT;
GO   -- the new column must exist before we can fill it

-- Fill it in
UPDATE Clean_ShipVisits
SET WaitLooksWrong =
    CASE
        WHEN DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0 > 365 THEN 1
        ELSE 0
    END;

-- Check 1: we want 4 rows marked 1, and 21,386 marked 0
SELECT WaitLooksWrong,
       COUNT(*) AS total_visits
FROM Clean_ShipVisits
GROUP BY WaitLooksWrong;

-- Check 2: how much did 4 bad rows change the average wait?
SELECT AVG(DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0) AS avg_days_with_bad_rows,
       AVG(CASE WHEN WaitLooksWrong = 0 THEN DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0 END) AS avg_days_without
FROM Clean_ShipVisits;
GO

-- FINDINGS 2.6.2: 4 impossible waits are now marked
-- 4 visits marked as wrong, 21,386 are fine, and no rows were deleted
-- Average wait is 4.45 days with the 4 bad rows, and 4.06 days without them
-- So 4 rows added about 9 hours to the average wait of every ship
-- DECISION: use WaitLooksWrong = 0 whenever I work out waits
-- WHY IT MATTERS: averages get dragged around by a few extreme numbers, so I'll show the middle value (median) too
-- LIMITATION: 4.06 days still includes river ports, so it's not the final answer for export ships


-- 2.6.3 Check that loading times and tonnes make sense
-- WHAT: we checked the waits, so now we check how long loading took and how much was loaded.
-- LOOK FOR: loading that took 0 hours, loading that took weeks, or cargo with no weight.
-- NOTE: this only looks. It doesn't change anything.

-- Loading times
SELECT MIN(DATEDIFF(MINUTE, LoadingStarted, LoadingEnded) / 60.0) AS shortest_hours,
       AVG(DATEDIFF(MINUTE, LoadingStarted, LoadingEnded) / 60.0) AS average_hours,
       MAX(DATEDIFF(MINUTE, LoadingStarted, LoadingEnded) / 60.0) AS longest_hours,
       SUM(CASE WHEN DATEDIFF(MINUTE, LoadingStarted, LoadingEnded) < 60 THEN 1 ELSE 0 END) AS under_1_hour,
       SUM(CASE WHEN DATEDIFF(MINUTE, LoadingStarted, LoadingEnded) / 60.0 > 240 THEN 1 ELSE 0 END) AS over_10_days
FROM Clean_ShipVisits;

-- Tonnes on each cargo row
SELECT MIN(WeightTonnes) AS smallest_tonnes,
       MAX(WeightTonnes) AS biggest_tonnes,
       SUM(CASE WHEN WeightTonnes <= 0 THEN 1 ELSE 0 END) AS zero_or_less
FROM Clean_Cargo;

-- The 10 longest loading times
SELECT TOP 10
       VisitID,
       PortName,
       LoadingStarted,
       LoadingEnded,
       DATEDIFF(MINUTE, LoadingStarted, LoadingEnded) / 60.0 AS loading_hours
FROM Clean_ShipVisits
ORDER BY loading_hours DESC;
GO


-- FINDINGS 2.6.3: tonnes look fine, but some loading times look too short
-- 0 cargo rows have zero or negative weight
-- The biggest cargo row is 394,933 tonnes, about what the world's largest ore ships carry
-- Longest loading was 488 hours (about 20 days), and only 39 visits took over 10 days
-- PROBLEM: 1,626 visits (7.6%) loaded in under 1 hour, and the shortest took 1 minute
-- DECISION: keep the long ones, because they're possible. Look into the short ones next.
-- WHY IT MATTERS: loading speed is tonnes divided by hours, so a tiny number of hours gives a crazy speed


-- 2.6.4 Find out who is loading in under 1 hour
-- WHAT: shows which ports the 1,626 fast visits came from, and how much they loaded.
-- HOW: first add up the cargo so each ship has one total, then join it to the ship visits.
-- LOOK FOR: small loads at river ports are believable. Over 20,000 tonnes in under an hour is not.

WITH ShipTonnes AS
(
    -- one row per ship visit, with its total tonnes
    SELECT VisitID,
           SUM(WeightTonnes) AS total_tonnes
    FROM Clean_Cargo
    GROUP BY VisitID
)
SELECT a.PortName,
       COUNT(*) AS fast_visits,
       AVG(t.total_tonnes) AS average_tonnes,
       MAX(t.total_tonnes) AS biggest_tonnes,
       SUM(CASE WHEN t.total_tonnes > 20000 THEN 1 ELSE 0 END) AS over_20000_tonnes
FROM Clean_ShipVisits AS a
JOIN ShipTonnes AS t
    ON a.VisitID = t.VisitID
WHERE DATEDIFF(MINUTE, a.LoadingStarted, a.LoadingEnded) < 60
GROUP BY a.PortName
ORDER BY fast_visits DESC;
GO


-- FINDINGS 2.6.4: the fast loading is almost all small river loads
-- 1,624 of the 1,626 fast visits are at two river ports (Gregório Curvo and Ladário)
-- They loaded about 1,000 to 1,300 tonnes on average, so a short time is believable for many
-- 1 ship at Porto do Açu shows 174,751 tonnes in under an hour, which is impossible
-- 1 visit at Tubarão loaded only 482 tonnes, so it's small but possible
-- DECISION: check loading speed (tonnes per hour) on every ship, not just the fast ones
-- WHY IT MATTERS: 1,626 looked like a big problem, but checking by port showed it was mostly normal

-- 2.6.5 Mark loading speeds that are impossible
-- WHAT: adds a column called LoadingLooksWrong. 1 means don't trust the loading time, 0 means it's fine.
-- HOW: if a ship loaded more than 20,000 tonnes per hour, mark it as 1.
-- WHY 20,000: it's my own limit, set above what I'd expect even a very fast port to manage.

-- Add the new column
IF COL_LENGTH('Clean_ShipVisits', 'LoadingLooksWrong') IS NULL
ALTER TABLE Clean_ShipVisits ADD LoadingLooksWrong INT;
GO   -- the new column must exist before we can fill it

-- Fill it in
WITH ShipTonnes AS
(
    -- one row per ship visit, with its total tonnes
    SELECT VisitID,
           SUM(WeightTonnes) AS total_tonnes
    FROM Clean_Cargo
    GROUP BY VisitID
)
UPDATE a
SET a.LoadingLooksWrong =
    CASE
        -- tonnes loaded is more than 20,000 x the hours it took
        WHEN t.total_tonnes > 20000 * (DATEDIFF(MINUTE, a.LoadingStarted, a.LoadingEnded) / 60.0) THEN 1
        ELSE 0
    END
FROM Clean_ShipVisits AS a
JOIN ShipTonnes AS t
    ON a.VisitID = t.VisitID;

-- Check 1: how many are marked? (there should be no NULL row)
SELECT LoadingLooksWrong,
       COUNT(*) AS total_visits
FROM Clean_ShipVisits
GROUP BY LoadingLooksWrong;

-- Check 2: which ports are they from?
SELECT PortName,
       COUNT(*) AS marked_visits
FROM Clean_ShipVisits
WHERE LoadingLooksWrong = 1
GROUP BY PortName
ORDER BY marked_visits DESC;
GO


-- FINDINGS 2.6.5: 10 impossible loading speeds are now marked
-- 10 visits marked as wrong, 21,380 are fine, and no rows were deleted
-- 8 are at sea ports: Itaguaí 4, and 1 each at Porto Sudeste, Ilha Guaíba, Ponta Ubu and Porto do Açu
-- The other 2 are at the river port Gregório Curvo
-- Looking only at loading under 1 hour would have missed most of the sea port ones
-- DECISION: use LoadingLooksWrong = 0 whenever I work out loading time or speed
-- WHY IT MATTERS: checking speed (tonnes and time together) finds mistakes that time alone hides
-- LIMITATION: 20,000 tonnes per hour is my own limit, and it doesn't catch loading that looks too slow


-- 2.7 Check the clean tables still link together
-- WHAT: every cargo row, time row and stoppage must belong to a ship visit we have.
-- HOW: LEFT JOIN keeps every row from the first table. If there's no match, the second table shows NULL, and we count those.
-- LOOK FOR: 0 on every line.

SELECT 'Cargo with no ship visit' AS what_we_checked,
       COUNT(*) AS problems
FROM Clean_Cargo AS c
LEFT JOIN Clean_ShipVisits AS a
    ON c.VisitID = a.VisitID
WHERE a.VisitID IS NULL

UNION ALL

SELECT 'Ship visits with no cargo',
       COUNT(*)
FROM Clean_ShipVisits AS a
LEFT JOIN Clean_Cargo AS c
    ON a.VisitID = c.VisitID
WHERE c.VisitID IS NULL

UNION ALL

SELECT 'Times with no ship visit',
       COUNT(*)
FROM Clean_VisitTimes AS t
LEFT JOIN Clean_ShipVisits AS a
    ON t.VisitID = a.VisitID
WHERE a.VisitID IS NULL

UNION ALL

SELECT 'Stoppages with no ship visit',
       COUNT(*)
FROM Clean_Stoppages AS p
LEFT JOIN Clean_ShipVisits AS a
    ON p.VisitID = a.VisitID
WHERE a.VisitID IS NULL

UNION ALL

-- all rows minus different IDs = how many visits are repeated
SELECT 'Repeated ship visits',
       COUNT(*) - COUNT(DISTINCT VisitID)
FROM Clean_ShipVisits;
GO

-- FINDINGS 2.7: all the clean tables still link together
-- Every cargo row, time row and stoppage belongs to a ship visit
-- Every ship visit has cargo, and no visit is repeated
-- WHY IT MATTERS: no rows will go missing when I join these tables in Phase 3
-- NOTE: a ship can still have many cargo rows and many stoppages, so I add those up before joining


-- 2.8 Final check: did cleaning lose anything?
-- WHAT: compares the clean tables with the totals we saved at the end of Phase 1.
-- LOOK FOR: the iron ore rows and tonnes should be the same in both results.

-- Before: the totals we saved in Phase 1
SELECT *
FROM Check_StartingTotals;

-- After: the clean tables now
SELECT 'Clean cargo rows' AS what_we_counted,
       CAST(COUNT(*) AS DECIMAL(18,2)) AS total   -- CAST so rows and tonnes can share one column
FROM Clean_Cargo

UNION ALL

SELECT 'Clean iron ore tonnes',
       CAST(SUM(WeightTonnes) AS DECIMAL(18,2))
FROM Clean_Cargo

UNION ALL

SELECT 'Clean ship visits',
       COUNT(*)
FROM Clean_ShipVisits

UNION ALL

SELECT 'Clean times',
       COUNT(*)
FROM Clean_VisitTimes

UNION ALL

SELECT 'Clean stoppages',
       COUNT(*)
FROM Clean_Stoppages;
GO


-- FINDINGS 2.8: cleaning is finished and nothing was lost
-- Iron ore cargo rows: 28,358 before and 28,358 after
-- Iron ore tonnes: 1,944,208,683.03 before and after
-- The clean tables hold 21,390 ship visits and 9,559 stoppages, all iron ore
-- WHY IT MATTERS: the cleaning didn't change the totals

-- PHASE 2 SUMMARY
-- Fixed: iron ore code, data types, Portuguese letters, stoppage reasons in English
-- Marked, not deleted: 4 impossible waits and 10 impossible loading speeds
-- Kept, but noted: 915 cargo rows that might be repeats (0.7% of tonnes)


-- ============================================================
-- PHASE 3: SHAPE THE DATA
-- ============================================================

-- 3.1 See what happens when we join the tables two ways
-- WHAT: joins ships to cargo the wrong way, then the right way, so we can see the difference.
-- WHY: one ship can have many cargo rows. If we join straight away, that ship is repeated once for each cargo row.
-- HOW: the right way adds up the cargo first, so each ship has only one row to join to.
-- LOOK FOR: the wrong way has too many rows. The right way matches the 21,390 ship visits.
-- NOTE: this only looks. It doesn't change anything.

WITH ShipTonnes AS
(
    -- one row per ship visit, with its total tonnes
    SELECT VisitID,
           SUM(WeightTonnes) AS total_tonnes
    FROM Clean_Cargo
    GROUP BY VisitID
)

-- Before any join
SELECT '1. Ships only, no join' AS which_way,
       COUNT(*) AS total_rows,
       AVG(CASE WHEN WaitLooksWrong = 0 THEN DATEDIFF(HOUR, ArrivedAt, ParkedAt) / 24.0 END) AS average_wait_days
FROM Clean_ShipVisits

UNION ALL

-- The wrong way: join straight to the cargo rows
SELECT '2. Wrong way, joined to every cargo row',
       COUNT(*),
       AVG(CASE WHEN a.WaitLooksWrong = 0 THEN DATEDIFF(HOUR, a.ArrivedAt, a.ParkedAt) / 24.0 END)
FROM Clean_ShipVisits AS a
JOIN Clean_Cargo AS c
    ON a.VisitID = c.VisitID

UNION ALL

-- The right way: join to one total per ship
SELECT '3. Right way, cargo added up first',
       COUNT(*),
       AVG(CASE WHEN a.WaitLooksWrong = 0 THEN DATEDIFF(HOUR, a.ArrivedAt, a.ParkedAt) / 24.0 END)
FROM Clean_ShipVisits AS a
JOIN ShipTonnes AS t
    ON a.VisitID = t.VisitID

ORDER BY which_way;
GO


-- FINDINGS 3.1: joining the wrong way gives a wrong answer without any error
-- Ships only: 21,390 rows, average wait 4.06 days
-- Wrong way: 28,358 rows, average wait 3.92 days (6,968 extra rows)
-- Right way: 21,390 rows, average wait 4.06 days, same as before the join
-- DECISION: always add up the cargo to one row per ship before joining
-- WHY IT MATTERS: 3.92 looks believable, so nobody would notice it's wrong unless they checked the row count


-- 3.2.1 Look at which cargo is really an export
-- WHAT: splits the iron ore by direction, type of trip, and whether it counts in the official totals.
-- WHY: our question is about export ships, so river barges and ships unloading shouldn't be in it.
-- THE WORDS:
--     Direction: Embarcados = loaded onto the ship, Desembarcados = unloaded
--     TripType: Longo Curso = overseas trip, Cabotagem = along the coast, Interior = river
--     RealCargoFlag: 1.0 = counts in the official cargo totals, 0.0 = doesn't
-- LOOK FOR: one line with most of the tonnes: Embarcados + Longo Curso + 1.0
-- NOTE: don't add up the ship_visits column, because one ship can be on more than one line.

SELECT Direction,
       TripType,
       RealCargoFlag,
       COUNT(*) AS cargo_rows,
       COUNT(DISTINCT VisitID) AS ship_visits,
       SUM(WeightTonnes) AS total_tonnes
FROM Clean_Cargo
GROUP BY Direction,
         TripType,
         RealCargoFlag
ORDER BY total_tonnes DESC;
GO


-- FINDINGS 3.2.1: export ships carry almost all the iron ore
-- Loaded for overseas: 8,780 ship visits and 1,858,478,607 tonnes (95.6% of all iron ore)
-- River loading: 11,980 visits but only 24.7 million tonnes (1.3%), so lots of small barges
-- The rest is along the coast (cabotagem), plus a tiny amount unloaded in Brazil
-- Every iron ore row counts in the official totals (all 1.0), so that filter removes nothing
-- DECISION: keep Embarcados + Longo Curso only
-- WHY IT MATTERS: river barges are more than half of all visits, so they would have pulled the average wait the wrong way
-- LIMITATION: my answer is about export ships only, not river or coastal ones


-- 3.2.2 Build the main ship table
-- WHAT: makes a new table called Export_Ships, with one row for each export ship visit.
-- HOW: add up the export cargo for each ship, join it to the ship visits, then save the result with INTO.
-- WHY ENGLISH NAMES: I rename the columns with AS, so the rest of the project and Power BI are easy to read.
-- NOTE: safe to run twice. DROP TABLE IF EXISTS removes the old copy first.

DROP TABLE IF EXISTS Export_Ships;
GO

WITH ExportCargo AS
(
    -- one row per ship visit, export cargo only
    SELECT VisitID,
           SUM(WeightTonnes) AS total_tonnes
    FROM Clean_Cargo
    WHERE Direction = 'Embarcados'
    AND TripType = 'Longo Curso'
    GROUP BY VisitID
)
SELECT a.VisitID AS VisitID,
       a.PortCode AS PortCode,
       a.PortName AS PortName,
       a.StateCode AS StateCode,
       a.BerthID AS BerthID,
       a.BerthName AS BerthName,
       a.ArrivedAt AS ArrivedAt,
       a.ParkedAt AS ParkedAt,
       a.LoadingStarted AS LoadingStarted,
       a.LoadingEnded AS LoadingEnded,
       a.LeftAt AS LeftAt,
       a.WaitLooksWrong,
       a.LoadingLooksWrong,
       e.total_tonnes AS TotalTonnes
INTO Export_Ships          -- saves the result as a new table
FROM Clean_ShipVisits AS a
JOIN ExportCargo AS e
    ON a.VisitID = e.VisitID;
GO

-- Check: rows and different visits should both be 8,780
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT VisitID) AS different_visits,
       SUM(TotalTonnes) AS total_tonnes
FROM Export_Ships;

-- Have a look at 10 rows
SELECT TOP 10 *
FROM Export_Ships
ORDER BY ArrivedAt;
GO


-- FINDINGS 3.2.2: the main table is built, but one ship can have more than one row
-- 8,780 rows, no repeated VisitID, and 1,858,478,607 tonnes, same as before
-- Rows 1 and 2 have the same port and arrival time but different loading spots
-- So one row is one PARKING, and a ship that parks twice has two rows
-- PROBLEM: both rows count the wait from the same arrival, so the wait is counted twice
-- WHY IT MATTERS: totals can match perfectly and the table can still mislead, so always look at real rows


-- 3.2.3 Find ships that parked more than once
-- WHAT: counts how many times each ship parked after arriving once.
-- HOW: rows with the same ship number, port and arrival time are the same ship on the same trip.
-- THE WORD: ShipNumber is the ship's own ID number, like a number plate. It stays with the ship for life.
-- NOTE: this only looks. It doesn't change anything.

-- How many times did ships park on each trip?
WITH ShipTrips AS
(
    -- one row for each ship arrival
    SELECT a.ShipNumber,
           e.PortCode,
           e.ArrivedAt,
           COUNT(*) AS times_parked
    FROM Export_Ships AS e
    JOIN Clean_ShipVisits AS a
        ON e.VisitID = a.VisitID
    GROUP BY a.ShipNumber,
             e.PortCode,
             e.ArrivedAt
)
SELECT times_parked,
       COUNT(*) AS ship_arrivals,
       SUM(times_parked) AS table_rows
FROM ShipTrips
GROUP BY times_parked
ORDER BY times_parked;

-- Are any ship numbers missing?
SELECT COUNT(*) AS missing_ship_numbers
FROM Export_Ships AS e
JOIN Clean_ShipVisits AS a
    ON e.VisitID = a.VisitID
WHERE a.ShipNumber IS NULL
OR a.ShipNumber IN ('', '0', '0.0');

-- Look at some of the ships that parked more than once
WITH Numbered AS
(
    SELECT a.ShipNumber,
           e.PortName,
           e.BerthName,
           e.ArrivedAt,
           e.ParkedAt,
           e.LeftAt,
           e.TotalTonnes,
           COUNT(*) OVER (PARTITION BY a.ShipNumber, e.PortCode, e.ArrivedAt) AS times_parked
    FROM Export_Ships AS e
    JOIN Clean_ShipVisits AS a
        ON e.VisitID = a.VisitID
)
SELECT TOP 20 *
FROM Numbered
WHERE times_parked > 1
ORDER BY ArrivedAt, ShipNumber, ParkedAt;
GO

-- FINDINGS 3.2.3: 31 ships parked twice on the same trip
-- 8,718 ships parked once and 31 parked twice, so 8,749 ship arrivals made 8,780 rows
-- 0 ship numbers are missing, so I can trust this match
-- DECISION: keep both rows for now. For the second parking, start the wait when the ship left the first spot.
-- WHY IT MATTERS: the first ship arrived 22 Nov and parked again 19 Jan. Its second wait was about 5 days, not 58.
-- LIMITATION: if a port typed a slightly different arrival time for the second parking, I won't have caught it


-- 3.2.4 Fix the wait for ships that parked twice
-- WHAT: adds 3 columns: the ship's number, which parking this is (1st or 2nd), and when this wait really started.
-- HOW: ROW_NUMBER numbers each ship's parkings in order. LAG gets the time it left the spot before.
-- HOW: COALESCE uses the first value that isn't empty. No earlier parking means we use the arrival time.

-- Add the new columns
IF COL_LENGTH('Export_Ships', 'ShipNumber') IS NULL
ALTER TABLE Export_Ships
ADD ShipNumber VARCHAR(20),
    ParkingNumber INT,
    WaitStartedAt DATETIME2(0);
GO   -- the new columns must exist before we can fill them

-- Bring in the ship number, and remove the .0 at the end
UPDATE e
SET e.ShipNumber = REPLACE(a.ShipNumber, '.0', '')
FROM Export_Ships AS e
JOIN Clean_ShipVisits AS a
    ON e.VisitID = a.VisitID;

-- Number the parkings and work out when each wait started
WITH Parkings AS
(
    SELECT VisitID,
           ROW_NUMBER() OVER (PARTITION BY ShipNumber, PortCode, ArrivedAt ORDER BY ParkedAt) AS parking_number,
           LAG(LeftAt) OVER (PARTITION BY ShipNumber, PortCode, ArrivedAt ORDER BY ParkedAt) AS left_last_spot
    FROM Export_Ships
)
UPDATE e
SET e.ParkingNumber = p.parking_number,
    e.WaitStartedAt = COALESCE(p.left_last_spot, e.ArrivedAt)
FROM Export_Ships AS e
JOIN Parkings AS p
    ON e.VisitID = p.VisitID;

-- Check 1: we want 8,749 first parkings and 31 second parkings
SELECT ParkingNumber,
       COUNT(*) AS total_rows
FROM Export_Ships
GROUP BY ParkingNumber
ORDER BY ParkingNumber;

-- Check 2: no wait should start after the ship parked (we want 0)
SELECT COUNT(*) AS impossible_waits
FROM Export_Ships
WHERE WaitStartedAt > ParkedAt;

-- Check 3: look at the ship we found first
SELECT ShipNumber,
       BerthName,
       ParkingNumber,
       ArrivedAt,
       WaitStartedAt,
       ParkedAt,
       DATEDIFF(HOUR, WaitStartedAt, ParkedAt) / 24.0 AS wait_days
FROM Export_Ships
WHERE ShipNumber = '9827865'
AND ArrivedAt = '2020-11-22 10:38:00'
ORDER BY ParkingNumber;
GO


-- FINDINGS 3.2.4: second parkings now have their own wait, but 4 overlap
-- 8,749 first parkings and 31 second parkings, 8,780 rows in total
-- The example ship's second wait went from about 58 days to 5.25 days
-- PROBLEM: 4 second parkings started before the ship had left the first spot
-- DECISION: look at those 4 ships before changing anything


-- 3.2.5 Look at the 4 ships that seem to be in two places at once
-- WHAT: shows both parkings for each of the 4 ships, so we can compare them.
-- HOW: find the 4 problem rows first, then join back to get both rows for each ship.
-- LOOK FOR: are the times almost the same, or just overlapping a little? Is it the same loading spot?
-- NOTE: this only looks. It doesn't change anything.

WITH ProblemShips AS
(
    -- the 4 ships that failed the check
    SELECT ShipNumber,
           PortCode,
           ArrivedAt
    FROM Export_Ships
    WHERE WaitStartedAt > ParkedAt
)
SELECT e.ShipNumber,
       e.PortName,
       e.BerthName,
       e.ParkingNumber,
       e.ParkedAt,
       e.LoadingStarted,
       e.LoadingEnded,
       e.LeftAt,
       e.TotalTonnes
FROM Export_Ships AS e
JOIN ProblemShips AS p
    ON e.ShipNumber = p.ShipNumber
    AND e.PortCode = p.PortCode
    AND e.ArrivedAt = p.ArrivedAt
ORDER BY e.ShipNumber,
         e.ParkingNumber;
GO


-- FINDINGS 3.2.5: 3 of the 4 ships are real duplicates
-- 3 ships have two identical rows under different IDs (2 at Itaguaí, 1 at Ponta Ubu)
-- Those copies add 443,875 tonnes that were never really loaded
-- The 4th ship (9840477) is listed at two spots with overlapping times, and its two loads add up to more than any ship can carry
-- DECISION: remove the 3 copies from Export_Ships. Keep the 4th ship and set its second wait to 0.
-- WHY IT MATTERS: checking for repeated IDs couldn't find these, because every copy had its own ID
-- LIMITATION: I can't tell which tonnes are wrong for the 4th ship, so I left them. It's 1 ship out of 8,749.


-- 3.2.6 Remove the 3 copies and fix the overlapping ship
-- WHAT: deletes the 3 extra rows, then sets the overlapping ship's second wait to 0.
-- HOW: ROW_NUMBER gives matching rows a number. The first is 1 and the copy is 2, so we delete every 2.
-- NOTE: safe to run twice. This only changes Export_Ships, so the raw and clean tables still have every row.

-- Delete the 3 copies
WITH Copies AS
(
    SELECT *,
           ROW_NUMBER() OVER (PARTITION BY ShipNumber, PortCode, BerthID, ArrivedAt, ParkedAt,
                                           LoadingStarted, LoadingEnded, LeftAt, TotalTonnes
                              ORDER BY ParkingNumber) AS row_num
    FROM Export_Ships
)
DELETE FROM Copies
WHERE row_num > 1;

-- The overlapping ship never waited between spots, so its second wait is 0
UPDATE Export_Ships
SET WaitStartedAt = ParkedAt
WHERE WaitStartedAt > ParkedAt;

-- Check 1: the new totals
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN ParkingNumber = 1 THEN 1 ELSE 0 END) AS ship_arrivals,
       SUM(CASE WHEN ParkingNumber = 2 THEN 1 ELSE 0 END) AS second_parkings,
       SUM(CASE WHEN WaitStartedAt > ParkedAt THEN 1 ELSE 0 END) AS impossible_waits,
       SUM(TotalTonnes) AS total_tonnes
FROM Export_Ships;

-- Check 2: is any other ship listed twice at the same port and time? (we want no rows)
SELECT ShipNumber,
       PortName,
       ParkedAt,
       COUNT(*) AS times_listed
FROM Export_Ships
GROUP BY ShipNumber,
         PortName,
         ParkedAt
HAVING COUNT(*) > 1;
GO


-- FINDINGS 3.2.6: the main ship table is now correct
-- 3 copies removed, so 8,780 rows became 8,777
-- 8,749 ship arrivals, and 28 of those ships parked a second time
-- 0 impossible waits, and no ship is listed twice at the same port and time
-- Tonnes went from 1,858,478,607 to 1,858,034,732, and the 443,875 difference is exactly the 3 copies
-- DECISION: count ParkingNumber = 1 for ships, and count all rows for parkings
-- WHY IT MATTERS: the tonnes dropped by exactly the amount I expected, so I know nothing else was removed
-- NOTE: if I ever run 3.2.2 again, it rebuilds the table, so I must run 3.2.4 and 3.2.6 again after it


-- 3.3 Work out the times for each ship
-- WHAT: adds 6 columns: hours waiting, hours parked before loading, hours loading, hours parked after loading, total hours, and loading speed.
-- HOW: DATEDIFF counts the minutes between two dates, then / 60.0 turns them into hours.
-- WHY MINUTES: DATEDIFF in hours only counts whole hours, so minutes are more accurate.
-- WHY NULL: if a time was marked as wrong in Phase 2, I leave it empty. AVG skips empty values, so bad times can't affect the average.

-- Add the new columns
IF COL_LENGTH('Export_Ships', 'WaitHours') IS NULL
ALTER TABLE Export_Ships
ADD WaitHours DECIMAL(10,2),
    BeforeLoadingHours DECIMAL(10,2),
    LoadingHours DECIMAL(10,2),
    AfterLoadingHours DECIMAL(10,2),
    TotalHours DECIMAL(10,2),
    TonnesPerHour DECIMAL(10,2);
GO   -- the new columns must exist before we can fill them

-- Fill in the times
UPDATE Export_Ships
SET WaitHours = CASE WHEN WaitLooksWrong = 0 THEN DATEDIFF(MINUTE, WaitStartedAt, ParkedAt) / 60.0 END,
    BeforeLoadingHours = DATEDIFF(MINUTE, ParkedAt, LoadingStarted) / 60.0,
    LoadingHours = CASE WHEN LoadingLooksWrong = 0 THEN DATEDIFF(MINUTE, LoadingStarted, LoadingEnded) / 60.0 END,
    AfterLoadingHours = DATEDIFF(MINUTE, LoadingEnded, LeftAt) / 60.0,
    TotalHours = CASE WHEN WaitLooksWrong = 0 THEN DATEDIFF(MINUTE, WaitStartedAt, LeftAt) / 60.0 END;

-- Loading speed needs LoadingHours, so it goes second
UPDATE Export_Ships
SET TonnesPerHour = TotalTonnes / LoadingHours
WHERE LoadingHours > 0;

-- Check 1: how many were left empty, and do the 4 parts add up to the total?
SELECT COUNT(*) AS total_rows,
       SUM(CASE WHEN WaitHours IS NULL THEN 1 ELSE 0 END) AS empty_waits,
       SUM(CASE WHEN LoadingHours IS NULL THEN 1 ELSE 0 END) AS empty_loading,
       SUM(CASE WHEN ABS(TotalHours - (WaitHours + BeforeLoadingHours + LoadingHours + AfterLoadingHours)) > 0.05
                THEN 1 ELSE 0 END) AS parts_dont_add_up   -- 0.05 allows for rounding
FROM Export_Ships;

-- Check 2: where does the average ship's time go?
SELECT AVG(WaitHours) AS avg_waiting,
       AVG(BeforeLoadingHours) AS avg_before_loading,
       AVG(LoadingHours) AS avg_loading,
       AVG(AfterLoadingHours) AS avg_after_loading,
       AVG(TotalHours) AS avg_total,
       AVG(TonnesPerHour) AS avg_tonnes_per_hour
FROM Export_Ships;
GO


-- FINDINGS 3.3: ships spend most of their time waiting, not loading
-- The average ship waits 159.8 hours (6.7 days) but loads for only 43.7 hours (1.8 days)
-- Waiting is 76% of the total time, loading is 21%, and sitting parked before and after is 3%
-- The average ship spends 210 hours (8.8 days) in port from start to finish
-- 3 waits and 8 loading times were left empty because Phase 2 marked them as wrong
-- The 4 parts add up to the total on every ship I could check
-- WHY IT MATTERS: the biggest problem is before the ship even parks, so that's where to look first
-- CAREFUL: this doesn't rule out faster loading. If ships load faster, the spot is free sooner and the queue may shrink.
-- LIMITATION: averages are pulled up by a few very long waits, so I'll check the middle value in Phase 4


-- 3.4 Add the calendar and the wet season
-- WHAT: adds the year, quarter and month each ship arrived, the year it left, and whether it arrived in the wet season.
-- WHY ARRIVAL DATE: that's when the ship joins the queue, so it's the best date for studying waits.
-- WHY YEAR LEFT: some ships arrived in 2020 and left in 2021. The year they left is better for yearly tonnes.
-- THE SEASONS: Brazil is huge, so the rain comes at different times.
--     North (MA, PA, AP, CE): about January to June
--     Everywhere else, mostly the southeast (ES, RJ): about October to March

-- Add the new columns
IF COL_LENGTH('Export_Ships', 'ArrivedYear') IS NULL
ALTER TABLE Export_Ships
ADD ArrivedYear INT,
    ArrivedQuarter INT,
    ArrivedMonth INT,
    ArrivedMonthName VARCHAR(20),
    LeftYear INT,
    Season VARCHAR(10);
GO   -- the new columns must exist before we can fill them

-- Fill them in
UPDATE Export_Ships
SET ArrivedYear = YEAR(ArrivedAt),
    ArrivedQuarter = DATEPART(QUARTER, ArrivedAt),
    ArrivedMonth = MONTH(ArrivedAt),
    ArrivedMonthName = DATENAME(MONTH, ArrivedAt),
    LeftYear = YEAR(LeftAt),
    Season =
        CASE
            -- the north
            WHEN StateCode IN ('MA', 'PA', 'AP', 'CE') AND MONTH(ArrivedAt) BETWEEN 1 AND 6 THEN 'Wet'
            WHEN StateCode IN ('MA', 'PA', 'AP', 'CE') THEN 'Dry'
            -- everywhere else
            WHEN MONTH(ArrivedAt) IN (10, 11, 12, 1, 2, 3) THEN 'Wet'
            ELSE 'Dry'
        END;

-- Check 1: ships and tonnes for each year they left (we want only 2021 to 2025)
SELECT LeftYear,
       COUNT(*) AS total_parkings,
       SUM(TotalTonnes) AS total_tonnes,
       AVG(WaitHours) AS avg_wait_hours
FROM Export_Ships
GROUP BY LeftYear
ORDER BY LeftYear;

-- Check 2: which states do we have, and does the wet season look different?
SELECT StateCode,
       Season,
       COUNT(*) AS total_parkings,
       AVG(WaitHours) AS avg_wait_hours,
       AVG(LoadingHours) AS avg_loading_hours
FROM Export_Ships
GROUP BY StateCode,
         Season
ORDER BY StateCode,
         Season;
GO


-- FINDINGS 3.4: waits are falling, and the wet season hits the north hardest
-- Every ship left between 2021 and 2025, so all 5 years are covered
-- Average wait fell from 199 hours in 2021 to 113 hours in 2025 (43% less)
-- Tonnes went UP over the same time, from 354 million to 406 million (15% more)
-- Maranhão (MA): 291 hours in the wet season and 180 in the dry season, so 111 hours longer
-- Espírito Santo (ES): 136 hours wet and 134 dry, so almost no difference
-- WHY IT MATTERS: one fix may not suit every port. Stockpiling before the rain might help the north but not ES.
-- CAREFUL: longer waits in the wet season don't prove rain is the cause. I'll check rain stoppages in Phase 4.
-- LIMITATION: AP, BA and CE have very few ships, so I can't trust their averages much


-- 3.5 Put ships into groups
-- WHAT: gives each ship a wait group and a load size group.
-- HOW: CASE checks each line from top to bottom and stops at the first one that's true.
-- WHY THE NUMBERS: the 1, 2, 3 in front keep the groups in the right order, here and in Power BI.

-- Add the new columns
IF COL_LENGTH('Export_Ships', 'WaitGroup') IS NULL
ALTER TABLE Export_Ships
ADD WaitGroup VARCHAR(30),
    LoadSizeGroup VARCHAR(30);
GO   -- the new columns must exist before we can fill them

-- Fill them in
UPDATE Export_Ships
SET WaitGroup =
        CASE
            WHEN WaitHours IS NULL THEN '6. Unknown'
            WHEN WaitHours < 24 THEN '1. Under 1 day'
            WHEN WaitHours < 72 THEN '2. 1 to 3 days'
            WHEN WaitHours < 168 THEN '3. 3 to 7 days'
            WHEN WaitHours < 336 THEN '4. 7 to 14 days'
            ELSE '5. Over 14 days'
        END,
    LoadSizeGroup =
        CASE
            WHEN TotalTonnes < 100000 THEN '1. Small (under 100k tonnes)'
            WHEN TotalTonnes < 250000 THEN '2. Medium (100k to 250k)'
            ELSE '3. Large (over 250k)'
        END;

-- Check 1: how many ships are in each wait group, and how much of all the waiting is theirs?
SELECT WaitGroup,
       COUNT(*) AS total_parkings,
       SUM(WaitHours) / 24 AS total_wait_days,
       SUM(WaitHours) * 100 / (SELECT SUM(WaitHours) FROM Export_Ships) AS percent_of_all_waiting
FROM Export_Ships
GROUP BY WaitGroup
ORDER BY WaitGroup;

-- Check 2: do bigger loads wait longer?
SELECT LoadSizeGroup,
       COUNT(*) AS total_parkings,
       AVG(WaitHours) AS avg_wait_hours,
       AVG(LoadingHours) AS avg_loading_hours,
       AVG(TonnesPerHour) AS avg_tonnes_per_hour
FROM Export_Ships
GROUP BY LoadSizeGroup
ORDER BY LoadSizeGroup;

-- Check 3: Rio in the wet and dry season
SELECT StateCode,
       Season,
       COUNT(*) AS total_parkings,
       AVG(WaitHours) AS avg_wait_hours
FROM Export_Ships
WHERE StateCode = 'RJ'
GROUP BY StateCode,
         Season;
GO


-- FINDINGS 3.5: a small group of ships causes a big share of the waiting
-- 1,162 of 8,777 parkings (13%) waited over 14 days, and they make up 43% of all waiting time
-- Everything over 7 days is 34% of parkings but 75% of all waiting time
-- 1,733 parkings (20%) waited under 1 day, so long waits don't happen to everyone
-- Large loads waited 216 hours on average, and medium loads waited 138
-- Rio (RJ): 124 hours in the wet season and 113 in the dry season, so only 10% longer
-- WHY IT MATTERS: fixing the longest waits would help far more than shaving an hour off every ship
-- CAREFUL: large ships may wait longer because of which port they use, not their size. I'll check in Phase 4.


-- 3.5.3 Check the stoppage times before using them
-- WHAT: looks at the export ships' stoppages for impossible times, and shows how many ships have any recorded each year.
-- WHY: I checked the ship dates in Phase 2, but I haven't checked the stoppage dates yet.
-- LOOK FOR: 0 in ended_before_starting, and whether the percentage changes a lot between years.
-- NOTE: this only looks. It doesn't change anything.

-- Check 1: do the stoppage times make sense?
SELECT COUNT(*) AS total_stoppages,
       SUM(CASE WHEN p.RestartedAt < p.StoppedAt THEN 1 ELSE 0 END) AS ended_before_starting,
       SUM(CASE WHEN p.StoppedAt < e.ParkedAt THEN 1 ELSE 0 END) AS started_before_parking,
       SUM(CASE WHEN p.RestartedAt > e.LeftAt THEN 1 ELSE 0 END) AS ended_after_leaving,
       AVG(DATEDIFF(MINUTE, p.StoppedAt, p.RestartedAt) / 60.0) AS average_hours,
       MAX(DATEDIFF(MINUTE, p.StoppedAt, p.RestartedAt) / 60.0) AS longest_hours
FROM Clean_Stoppages AS p
JOIN Export_Ships AS e
    ON p.VisitID = e.VisitID;

-- Check 2: how many ships have at least one stoppage recorded each year?
WITH ShipsWithStops AS
(
    -- one row per ship, so ships don't repeat
    SELECT DISTINCT VisitID
    FROM Clean_Stoppages
)
SELECT e.LeftYear,
       COUNT(*) AS total_parkings,
       COUNT(s.VisitID) AS parkings_with_stoppages,
       COUNT(s.VisitID) * 100.0 / COUNT(*) AS percent_with_stoppages
FROM Export_Ships AS e
LEFT JOIN ShipsWithStops AS s
    ON e.VisitID = s.VisitID
GROUP BY e.LeftYear
ORDER BY e.LeftYear;
GO


-- FINDINGS 3.5.3: stoppage times are usable, but most ships have none recorded
-- 4,921 stoppages for export ships, lasting 1.3 hours on average
-- 0 end before they start, and 0 end after the ship left
-- 53 started before the ship parked, so they happened during the wait, not during loading
-- Only 1,850 of 8,777 parkings (21%) have a stoppage recorded
-- It was 16% to 21% from 2021 to 2024, then jumped to 30% in 2025
-- DECISION: no record means "don't know", not "no stoppages", so I leave it empty and not 0
-- WHY IT MATTERS: 2025 may look worse just because more was written down
-- LIMITATION: I can describe the stoppages that were recorded, but I can't speak for every ship


-- 3.5.4 Add the stoppages to each ship
-- WHAT: adds 3 columns: how many stoppages, how many hours stopped, and how many of those hours were rain.
-- HOW: add up the stoppages to one row per ship first, then join. Same rule as the cargo in 3.1.
-- WHY SKIP 53: they started before the ship parked, so they aren't loading stoppages.

-- Add the new columns
IF COL_LENGTH('Export_Ships', 'StoppageCount') IS NULL
ALTER TABLE Export_Ships
ADD StoppageCount INT,
    StoppageHours DECIMAL(10,2),
    RainHours DECIMAL(10,2);
GO   -- the new columns must exist before we can fill them

-- Fill them in
WITH ShipStops AS
(
    -- one row per ship, only stoppages that started after it parked
    SELECT p.VisitID,
           COUNT(*) AS stoppage_count,
           SUM(DATEDIFF(MINUTE, p.StoppedAt, p.RestartedAt) / 60.0) AS stoppage_hours,
           SUM(CASE WHEN p.ReasonEnglish = 'Rain or bad weather'
                    THEN DATEDIFF(MINUTE, p.StoppedAt, p.RestartedAt) / 60.0
                    ELSE 0 END) AS rain_hours
    FROM Clean_Stoppages AS p
    JOIN Export_Ships AS e
        ON p.VisitID = e.VisitID
    WHERE p.StoppedAt >= e.ParkedAt
    GROUP BY p.VisitID
)
UPDATE e
SET e.StoppageCount = s.stoppage_count,
    e.StoppageHours = s.stoppage_hours,
    e.RainHours = s.rain_hours
FROM Export_Ships AS e
JOIN ShipStops AS s
    ON e.VisitID = s.VisitID;

-- Check 1: total should be 4,868 (4,921 minus the 53), and no ship should be stopped longer than it was parked
SELECT SUM(StoppageCount) AS total_stoppages,
       AVG(StoppageHours) AS avg_hours_stopped,
       AVG(RainHours) AS avg_rain_hours,
       SUM(CASE WHEN StoppageHours > DATEDIFF(MINUTE, ParkedAt, LeftAt) / 60.0 + 0.05
                THEN 1 ELSE 0 END) AS stopped_longer_than_parked
FROM Export_Ships;

-- Check 2: which ports record their stoppages?
SELECT PortName,
       COUNT(*) AS total_parkings,
       COUNT(StoppageCount) AS parkings_with_stoppages,
       COUNT(StoppageCount) * 100.0 / COUNT(*) AS percent_recorded,
       AVG(StoppageHours) AS avg_hours_stopped,
       AVG(RainHours) AS avg_rain_hours
FROM Export_Ships
GROUP BY PortName
ORDER BY total_parkings DESC;
GO


-- FINDINGS 3.5.4: each ship now has its stoppages, but it depends on the port
-- 4,868 stoppages added, which is exactly what I expected (4,921 minus the 53 that started before parking)
-- Some ports record every ship: Imbituba 18 of 18, São Francisco do Sul 3 of 3
-- Some ports record none: Pecém 0 of 26, Inácio Barbosa 0 of 14
-- Santana recorded only 5 of its 35 ships
-- DECISION: only compare stoppages between ports that record them
-- WHY IT MATTERS: a port with no stoppages might look perfect when it just isn't writing them down
-- NOTE: the biggest ports are covered in 3.6


-- 3.6 Final checks on the main ship table
-- WHAT: tests the finished table one last time before we start finding answers.
-- LOOK FOR: should_be and i_got should match on every line.
-- NOTE: this only looks. It doesn't change anything.

SELECT '1. Repeated visit IDs' AS what_we_checked,
       CAST(0 AS DECIMAL(18,2)) AS should_be,
       CAST(COUNT(*) - COUNT(DISTINCT VisitID) AS DECIMAL(18,2)) AS i_got
FROM Export_Ships

UNION ALL

SELECT '2. Waits below zero', 0, COUNT(*)
FROM Export_Ships
WHERE WaitHours < 0

UNION ALL

SELECT '3. Time parts that do not add up', 0, COUNT(*)
FROM Export_Ships
WHERE ABS(TotalHours - (WaitHours + BeforeLoadingHours + LoadingHours + AfterLoadingHours)) > 0.05

UNION ALL

SELECT '4. Ships with no season or group', 0, COUNT(*)
FROM Export_Ships
WHERE Season IS NULL
OR WaitGroup IS NULL
OR LoadSizeGroup IS NULL

UNION ALL

SELECT '5. Stopped longer than it was parked', 0, COUNT(*)
FROM Export_Ships
WHERE StoppageHours > DATEDIFF(MINUTE, ParkedAt, LeftAt) / 60.0 + 0.05

UNION ALL

SELECT '6. Total tonnes', 1858034732.18, SUM(TotalTonnes)
FROM Export_Ships

ORDER BY what_we_checked;

-- The 8 biggest ports: do they record their stoppages?
SELECT TOP 8
       PortName,
       COUNT(*) AS total_parkings,
       COUNT(StoppageCount) * 100 / COUNT(*) AS percent_recorded,
       AVG(StoppageHours) AS avg_hours_stopped,
       AVG(RainHours) AS avg_rain_hours
FROM Export_Ships
GROUP BY PortName
ORDER BY total_parkings DESC;
GO


-- FINDINGS 3.6: the main ship table passed every check
-- 0 repeated visits, 0 waits below zero, and all the time parts add up
-- Tonnes match: 1,858,034,732
-- Ponta da Madeira, Tubarão and Ilha Guaíba only record rain, because hours stopped and rain hours are identical
-- Porto do Açu, Porto Sudeste and Ponta Ubu recorded no stoppages at all
-- When it rained, those 3 ports lost about 3.4 to 3.6 hours per ship
-- DECISION: don't say "rain is the main reason loading stops", because the biggest ports only record rain
-- WHY IT MATTERS: the data makes rain look like the biggest problem partly because it's the only thing being written down
-- LIMITATION: I can't measure breakdowns at the biggest ports


-- ============================================================
-- PHASE 4: EXPLORE THE DATA
-- ============================================================

-- 4.1 The big picture
-- WHAT: the main totals, then the average wait next to the middle wait.
-- WHY BOTH: a few very long waits pull the average up. The middle value (median) shows what a normal ship goes through.
-- HOW: line the ships up from shortest wait to longest with ROW_NUMBER, then pick the one in the middle.
-- LOOK FOR: if the average is much bigger than the median, a few ships are waiting a very long time.
-- NOTE: this only looks. It doesn't change anything.

-- Main totals
SELECT SUM(CASE WHEN ParkingNumber = 1 THEN 1 ELSE 0 END) AS ship_arrivals,
       COUNT(*) AS total_parkings,
       COUNT(DISTINCT PortCode) AS total_ports,
       SUM(TotalTonnes) / 1000000 AS million_tonnes,
       SUM(WaitHours) / 24 AS total_days_waiting
FROM Export_Ships;

-- Average wait against the middle wait
WITH Ordered AS
(
    SELECT WaitHours,
           ROW_NUMBER() OVER (ORDER BY WaitHours) AS row_num,   -- 1 = shortest wait
           COUNT(*) OVER () AS total_rows
    FROM Export_Ships
    WHERE WaitHours IS NOT NULL
)
SELECT AVG(WaitHours) / 24 AS average_wait_days,
       -- if there are two middle ships, this takes the average of both
       AVG(CASE WHEN row_num IN ((total_rows + 1) / 2, (total_rows + 2) / 2) THEN WaitHours END) / 24 AS median_wait_days,
       MAX(WaitHours) / 24 AS longest_wait_days
FROM Ordered;
GO


-- FINDINGS 4.1: a normal ship waits about 4 days, but a few wait far longer
-- 8,749 ship arrivals at 18 ports, carrying 1,858 million tonnes over 5 years
-- All ships together waited 58,411 days, which is about 160 years
-- The middle ship (median) waited 4.2 days, and the average is 6.7 days
-- The longest wait was 104 days
-- The average is 60% higher than the median, because a few very long waits pull it up
-- WHY IT MATTERS: "ships wait 6.7 days" is true, but half of them wait 4.2 days or less
-- DECISION: use the median for a normal ship, and the total days for the size of the problem

-- 4.2.1 Which ports have the longest waits?
-- WHAT: compares the big ports on their waits, and shows how much of all the waiting happens at each one.
-- HOW: PARTITION BY PortName makes a separate line of ships for each port, so each port gets its own median.
-- WHY 100 PARKINGS: ports with only a few ships give unreliable averages, so I leave them out with HAVING.
-- LOOK FOR: the port with the biggest percent_of_all_waiting. That's where a fix would help most.
-- NOTE: this only looks. It doesn't change anything.

WITH Ordered AS
(
    SELECT PortName,
           WaitHours,
           TotalTonnes,
           ROW_NUMBER() OVER (PARTITION BY PortName ORDER BY WaitHours) AS row_num,
           COUNT(*) OVER (PARTITION BY PortName) AS total_rows
    FROM Export_Ships
    WHERE WaitHours IS NOT NULL
)
SELECT PortName,
       COUNT(*) AS total_parkings,
       SUM(TotalTonnes) / 1000000 AS million_tonnes,
       AVG(WaitHours) / 24 AS average_wait_days,
       AVG(CASE WHEN row_num IN ((total_rows + 1) / 2, (total_rows + 2) / 2) THEN WaitHours END) / 24 AS median_wait_days,
       SUM(CASE WHEN WaitHours >= 336 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS percent_over_14_days,
       SUM(WaitHours) * 100 / (SELECT SUM(WaitHours) FROM Export_Ships) AS percent_of_all_waiting
FROM Ordered
GROUP BY PortName
HAVING COUNT(*) >= 100
ORDER BY percent_of_all_waiting DESC;
GO


-- FINDINGS 4.2.1: half of all the waiting happens at one port
-- Ponta da Madeira has 35% of the parkings but 51% of all the waiting
-- Its middle ship waits 7.1 days, and 23% of its ships wait over 14 days
-- The top 4 ports make up 92% of all the waiting: Ponta da Madeira, Tubarão, Itaguaí and Ilha Guaíba
-- Ilha Guaíba has the second longest waits (median 6.1 days) but fewer ships
-- Porto do Açu and Ponta Ubu are much better: their middle ship waits less than 1 day
-- WHY IT MATTERS: a fix at Ponta da Madeira could help more than fixes at all the small ports together
-- DECISION: focus on these 4 ports from here
-- CAREFUL: this shows WHERE ships wait, not WHY

-- 4.2.2 How busy is each loading spot?
-- WHAT: shows how much of the 5 years each loading spot had an iron ore export ship parked in it.
-- HOW: add up the parked hours, then divide by all the hours in 5 years (43,824).
-- LOOK FOR: a very high percent_time_used means the spot is nearly always full, so ships have to queue.
-- WHY IT HELPS: if the spots are full, more spots or faster loading could help. If they're often empty, ships are waiting for another reason.
-- NOTE: this only looks. It doesn't change anything.

SELECT PortName,
       BerthName,
       COUNT(*) AS total_parkings,
       SUM(DATEDIFF(MINUTE, ParkedAt, LeftAt) / 60.0) * 100 / 43824 AS percent_time_used,
       AVG(DATEDIFF(MINUTE, ParkedAt, LeftAt) / 60.0) AS avg_hours_parked,
       AVG(WaitHours) / 24 AS average_wait_days
FROM Export_Ships
WHERE PortCode IN ('BRMA002', 'BRES001', 'BRIGI', 'BRRJ001')   -- the 4 ports with 92% of the waiting
GROUP BY PortName,
         BerthName
HAVING COUNT(*) >= 50
ORDER BY PortName,
         percent_time_used DESC;
GO


-- FINDINGS 4.2.2: ships wait for days even though the loading spots aren't always full
-- Ponta da Madeira: its 5 spots were used 47% to 80% of the time (about 70% on average), but ships waited 9.5 days
-- Tubarão: its 3 spots were used 26% to 73% of the time, and ships waited 6.8 days
-- Itaguaí spot 102 is the busiest, used 88% of the time, so it's close to full
-- Ships stay parked longest at Ilha Guaíba: 72 to 85 hours, against 40 to 51 at most other spots
-- WHY IT MATTERS: if spots sit empty while ships queue, building more spots may not fix the wait
-- POSSIBLE REASONS: ore not ready, ships arriving in bunches, tides, or repairs. I can't prove which one yet.
-- LIMITATION: this only counts iron ore export ships. Other ships may use the same spots, so the real use could be higher.


-- 4.3 Ship size and loading speed
-- WHAT: checks if bigger loads wait longer at the SAME port, then compares how fast each port loads.
-- WHY THE SAME PORT: in 3.5 large loads waited longer, but that could just be because they use busier ports.
-- LOOK FOR: if large loads still wait longer inside one port, then size really matters.
-- HOW SPEED WORKS: total tonnes divided by total hours, so big ships count more than small ones.
-- NOTE: this only looks. It doesn't change anything.

-- 4.3.1 Do bigger loads wait longer at the same port?
SELECT PortName,
       LoadSizeGroup,
       COUNT(*) AS total_parkings,
       AVG(WaitHours) / 24 AS average_wait_days,
       AVG(LoadingHours) AS avg_loading_hours
FROM Export_Ships
WHERE PortCode IN ('BRMA002', 'BRES001', 'BRIGI', 'BRRJ001')
GROUP BY PortName,
         LoadSizeGroup
HAVING COUNT(*) >= 30
ORDER BY PortName,
         LoadSizeGroup;
GO

-- 4.3.2 Which ports load the fastest?
SELECT PortName,
       COUNT(*) AS total_parkings,
       SUM(TotalTonnes) / SUM(LoadingHours) AS tonnes_per_hour,
       AVG(LoadingHours) AS avg_loading_hours,
       AVG(BeforeLoadingHours + AfterLoadingHours) AS avg_hours_parked_not_loading
FROM Export_Ships
WHERE LoadingHours IS NOT NULL      -- skip the 8 wrong loading times
GROUP BY PortName
HAVING COUNT(*) >= 100
ORDER BY tonnes_per_hour DESC;
GO


-- FINDINGS 4.3: slow loading and ship size don't explain most of the waiting
-- Ponta da Madeira loads the fastest (6,101 tonnes an hour) but has the longest average wait (9.5 days)
-- Ilha Guaíba is the slowest of the 7 big ports
-- Tubarão: small, medium and large loads all wait about the same (6.5 to 7.1 days), so size doesn't matter there
-- Ilha Guaíba: large loads wait 10.1 days and medium loads 7.3, so size may matter there
-- Porto do Açu ships sit parked for 15 hours without loading, the most of the big ports
-- WHY IT MATTERS: if the fastest port has the longest queue, faster loading alone may not fix it
-- CAREFUL: Ponta da Madeira also loads some of the biggest ships, which helps its speed look good


-- 4.4 What stops the loading?
-- WHAT: shows the hours lost to each reason, then compares rain in the wet and dry seasons.
-- WHY HOURS: in Phase 2 we counted how OFTEN loading stopped. Hours show how much time was really lost.
-- NOTE: the 3 rain-only ports (Ponta da Madeira, Tubarão, Ilha Guaíba) don't record any other reason.
-- LOOK FOR: are the rain hours big enough to explain waits of 7 to 9 days?
-- NOTE: this only looks. It doesn't change anything.

-- 4.4.1 Hours lost to each reason
SELECT p.ReasonEnglish,
       COUNT(*) AS total_stoppages,
       COUNT(DISTINCT e.PortCode) AS ports_recording_it,
       SUM(DATEDIFF(MINUTE, p.StoppedAt, p.RestartedAt) / 60.0) AS total_hours_lost,
       AVG(DATEDIFF(MINUTE, p.StoppedAt, p.RestartedAt) / 60.0) AS avg_hours_each
FROM Clean_Stoppages AS p
JOIN Export_Ships AS e
    ON p.VisitID = e.VisitID
WHERE p.StoppedAt >= e.ParkedAt      -- only stoppages after the ship parked
GROUP BY p.ReasonEnglish
ORDER BY total_hours_lost DESC;
GO

-- 4.4.2 Rain at the 3 ports that record it, wet season against dry
SELECT PortName,
       Season,
       COUNT(*) AS total_parkings,
       SUM(CASE WHEN RainHours > 0 THEN 1 ELSE 0 END) * 100.0
           / COUNT(*) AS percent_with_rain,
       AVG(RainHours) AS avg_rain_hours,           -- only ships that had rain
       AVG(LoadingHours) AS avg_loading_hours,
       AVG(WaitHours) / 24 AS average_wait_days
FROM Export_Ships
WHERE PortCode IN ('BRMA002', 'BRES001', 'BRRJ001')
GROUP BY PortName,
         Season
ORDER BY PortName,
         Season;
GO

-- FINDINGS 4.4: a little rain goes with a much bigger queue
-- Rain cost 5,452 hours, far more than any other recorded reason, but the biggest ports only record rain
-- Ponta da Madeira: rain hit 68% of ships in the wet season and 12% in the dry season
-- Each ship that had rain lost about 4 hours, and average loading went from 41 to 49 hours
-- But the wait went from 7.5 to 12.1 days, which is 4.6 days longer
-- Tubarão: more rain in the wet season too (15% against 8%), but the wait hardly changed (6.9 against 6.7 days)
-- All 3 ports had more rain in my wet season months, so my season dates look right
-- WHY IT MATTERS: small delays may pile up. If each ship takes 8 hours longer, every ship behind it waits longer too.
-- CAREFUL: rain could also slow the mine or the trains, so there may be less ore ready. This data can't show that.


-- 4.5.1 Which months have the longest waits?
-- WHAT: compares each month at Ponta da Madeira with the other 3 busy ports together.
-- WHY: if waits rise at Ponta da Madeira but not at the others, it's something about that port, not the whole country.
-- LOOK FOR: do the longest waits come in the months with the most ships, or the months with the most rain?
-- NOTE: this only looks. It doesn't change anything.

SELECT ArrivedMonth,
       ArrivedMonthName,
       SUM(CASE WHEN PortCode = 'BRMA002' THEN 1 ELSE 0 END) AS madeira_ships,
       AVG(CASE WHEN PortCode = 'BRMA002' THEN WaitHours END) / 24 AS madeira_wait_days,
       COUNT(CASE WHEN PortCode = 'BRMA002' THEN RainHours END) * 100.0
           / SUM(CASE WHEN PortCode = 'BRMA002' THEN 1 ELSE 0 END) AS madeira_percent_with_rain,
       SUM(CASE WHEN PortCode <> 'BRMA002' THEN 1 ELSE 0 END) AS other_ships,
       AVG(CASE WHEN PortCode <> 'BRMA002' THEN WaitHours END) / 24 AS other_wait_days
FROM Export_Ships
WHERE PortCode IN ('BRMA002', 'BRES001', 'BRIGI', 'BRRJ001')
AND ArrivedYear >= 2021          -- only a few ships arrived in 2020, so leave them out
GROUP BY ArrivedMonth,
         ArrivedMonthName
ORDER BY ArrivedMonth;
GO


-- FINDINGS 4.5.1: the longest waits come in the rainy months, not the busy ones
-- Ponta da Madeira: August had the most ships (324) and the shortest wait (6.0 days)
-- March and April had fewer ships (215 and 211) but the longest waits (15.5 days)
-- In March and April, 82% of ships had rain while loading. In August it was 10%.
-- The other 3 ports follow a similar shape: longest in April (10.3 days), shortest in August (4.2 days)
-- Rain isn't the whole story: September to November had very little rain but still waited 8 to 9 days
-- WHY IT MATTERS: the port seems to load less in the wet months, so the queue grows even with fewer ships coming
-- THIS SUPPORTS: planning arrivals around the wet season, or building up ore before it starts
-- CAREFUL: the other ports also peak in April, when their own rainy season is over, so something else is going on too


-- 4.5.2 and 4.6 Waits by year, and where the very long waits happen
-- WHAT: first shows if each port is getting better or worse. Then it looks only at ships that waited over 14 days.
-- WHY: a fix is only worth paying for if the problem is still there today.
-- HOW: AVG(CASE...) gives each port its own column, so the years are easy to compare.
-- NOTE: this only looks. It doesn't change anything.

-- 4.5.2 Average wait in days, by year
SELECT LeftYear,
       AVG(CASE WHEN PortCode = 'BRMA002' THEN WaitHours END) / 24 AS madeira_days,
       AVG(CASE WHEN PortCode = 'BRES001' THEN WaitHours END) / 24 AS tubarao_days,
       AVG(CASE WHEN PortCode = 'BRIGI' THEN WaitHours END) / 24 AS itaguai_days,
       AVG(CASE WHEN PortCode = 'BRRJ001' THEN WaitHours END) / 24 AS ilha_guaiba_days,
       SUM(CASE WHEN PortCode = 'BRMA002' THEN 1 ELSE 0 END) AS madeira_ships,
       SUM(CASE WHEN PortCode = 'BRMA002' THEN TotalTonnes ELSE 0 END) / 1000000 AS madeira_million_tonnes
FROM Export_Ships
GROUP BY LeftYear
ORDER BY LeftYear;
GO

-- 4.6 Ships that waited over 14 days: which ports, and when?
SELECT PortName,
       COUNT(*) AS long_waits,
       SUM(CASE WHEN ArrivedMonth BETWEEN 2 AND 5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS percent_arrived_feb_to_may,
       SUM(CASE WHEN LeftYear = 2025 THEN 1 ELSE 0 END) AS long_waits_in_2025,
       SUM(WaitHours) / 24 AS total_wait_days
FROM Export_Ships
WHERE WaitGroup = '5. Over 14 days'
GROUP BY PortName
HAVING COUNT(*) >= 10
ORDER BY long_waits DESC;
GO

-- FINDINGS 4.5.2 and 4.6: waits are falling everywhere, but the problem isn't gone
-- Average wait, 2021 against 2025:
--     Ponta da Madeira: 11.6 days down to 6.5 (44% less)
--     Ilha Guaíba:      11.3 days down to 5.7 (50% less)
--     Itaguaí:           7.5 days down to 3.2 (57% less)
--     Tubarão:           7.3 days down to 5.6 (23% less)
-- Ponta da Madeira shipped a bit less in 2025 than in 2021 (169 against 178 million tonnes)
-- 61% of all waits over 14 days happened at Ponta da Madeira (713 of 1,162)
-- About half of its long waits arrived from February to May, which is only a third of the year
-- It still had 66 waits over 14 days in 2025
-- WHY IT MATTERS: things are already improving, so a very expensive fix is harder to justify
-- DECISION: use 2025 when I work out the cost, because older years would make the problem look bigger than it is now
-- LIMITATION: this data doesn't show what caused the improvement


-- 4.7 PHASE 4 SUMMARY
-- WHERE:      half of all the waiting is at Ponta da Madeira, and 4 ports make up 92%
-- WHEN:       March and April are the worst, August is the best
-- WHO:        13% of parkings waited over 14 days, and they make up 43% of all the waiting
-- NOT SIMPLY: too many ships (the busiest month has the shortest wait)
-- NOT SIMPLY: slow loading (the fastest port has the longest wait)
-- NOT SIMPLY: full loading spots (Ponta da Madeira's were used about 70% of the time)
-- BEST CLUE:  the long waits line up with the wet months
-- TREND:      waits have fallen 23% to 57% since 2021

-- ============================================================
-- PHASE 5: ANSWER THE QUESTION
-- ============================================================

-- 5.1 What does the waiting cost?
-- WHAT: adds up the waiting days in 2025 and multiplies them by a daily late fee.
-- THE WORD: that late fee is called demurrage. It's what a shipowner can charge when their ship is kept waiting too long.
-- MY ASSUMPTION: the fee isn't in the data, so I use $15,000 (low), $20,000 (middle) and $30,000 (high) US dollars a day.
-- WHY 2025: waits have been falling, so older years would make the problem look bigger than it is now.
-- NOTE: this only looks. It doesn't change anything.

SELECT PortName,
       COUNT(*) AS total_parkings,
       SUM(WaitHours) / 24 AS wait_days,
       SUM(WaitHours) / 24 * 15000 / 1000000 AS low_cost_million,
       SUM(WaitHours) / 24 * 20000 / 1000000 AS middle_cost_million,
       SUM(WaitHours) / 24 * 30000 / 1000000 AS high_cost_million
FROM Export_Ships
WHERE LeftYear = 2025
GROUP BY PortName
HAVING COUNT(*) >= 50

UNION ALL

-- One line for all 18 ports together
SELECT 'ALL PORTS',
       COUNT(*),
       SUM(WaitHours) / 24,
       SUM(WaitHours) / 24 * 15000 / 1000000,
       SUM(WaitHours) / 24 * 20000 / 1000000,
       SUM(WaitHours) / 24 * 30000 / 1000000
FROM Export_Ships
WHERE LeftYear = 2025

ORDER BY wait_days DESC;
GO


-- FINDINGS 5.1: waiting cost roughly $178 million in 2025, if the fee is $20,000 a day
-- 1,885 parkings waited 8,891 days in total
-- Cost range: $133 million (low), $178 million (middle), $267 million (high)
-- Ponta da Madeira is about $80 million of that (45%)
-- The top 4 ports make up 89% of the waiting days
-- WHY IT MATTERS: now I can compare the cost of a fix with the cost of doing nothing
-- LIMITATION: the fee is my assumption, and I charge it for every waiting day
-- Real contracts usually allow some free days, so the true bill is probably lower


-- 5.2 Were the loading spots free while ships were queuing?
-- WHAT: finds every gap between one ship leaving a spot and the next one parking, then checks if the next ship was already waiting.
--
--     Ship 1 leaves          Ship 2 parks
--          |----- spot is empty -----|
--     Was Ship 2 already here waiting? If yes, that time was lost.
--
-- HOW, IN 3 STEPS:
--     AllParkings: every ship at these spots, not only iron ore, so a spot isn't called empty when another ship was using it
--     Gaps:        for each ship, finds when the spot last became free
--     GapHours:    works out how long it was empty, and how much of that the next ship was already waiting
-- HOW: MAX(...) OVER (... ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) means "the latest leaving time of all the ships before this one"
--     It's like LAG, but it still works if two ships overlap.
-- WHY 6 HOURS: one ship has to leave and the next has to come in, so I allow 6 hours for that. It's my assumption.
-- NOTE: this only looks. It doesn't change anything.

WITH AllParkings AS
(
    SELECT PortCode AS PortCode,
           BerthID AS BerthID,
           TRY_CONVERT(DATETIME2(0), ArrivedAt, 103) AS ArrivedAt,
           TRY_CONVERT(DATETIME2(0), ParkedAt, 103) AS ParkedAt,
           TRY_CONVERT(DATETIME2(0), LeftAt, 103) AS LeftAt
    FROM Raw_ShipVisits
    WHERE PortCode IN ('BRMA002', 'BRES001', 'BRIGI', 'BRRJ001')
    AND BerthID IN (SELECT BerthID FROM Export_Ships)
),
Gaps AS
(
    SELECT PortCode,
           BerthID,
           ArrivedAt,
           ParkedAt,
           MAX(LeftAt) OVER (PARTITION BY BerthID ORDER BY ParkedAt
                             ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS FreeFrom
    FROM AllParkings
    WHERE ParkedAt IS NOT NULL
),
GapHours AS
(
    SELECT PortCode,
           DATEDIFF(MINUTE, FreeFrom, ParkedAt) / 60.0 AS empty_hours,
           CASE
               WHEN ArrivedAt <= FreeFrom THEN DATEDIFF(MINUTE, FreeFrom, ParkedAt) / 60.0   -- waiting the whole time
               ELSE DATEDIFF(MINUTE, ArrivedAt, ParkedAt) / 60.0                              -- arrived part way through
           END AS ship_waiting_hours,
           CASE WHEN ArrivedAt <= FreeFrom THEN 1 ELSE 0 END AS ship_already_waiting
    FROM Gaps
    WHERE ParkedAt > FreeFrom      -- only where there really was a gap
)
SELECT CASE PortCode
           WHEN 'BRMA002' THEN 'Ponta da Madeira'
           WHEN 'BRES001' THEN 'Tubarao'
           WHEN 'BRIGI' THEN 'Itaguai'
           WHEN 'BRRJ001' THEN 'Ilha Guaiba'
       END AS port,
       COUNT(*) AS total_gaps,
       AVG(CASE WHEN empty_hours <= 240 THEN empty_hours END) AS avg_hours_empty,
       SUM(ship_already_waiting) * 100.0 / COUNT(*) AS percent_ship_already_waiting,
       SUM(CASE WHEN empty_hours <= 240 AND ship_waiting_hours > 6
                THEN ship_waiting_hours - 6 ELSE 0 END) / 24 AS spot_days_lost,
       SUM(CASE WHEN empty_hours > 240 THEN 1 ELSE 0 END) AS gaps_over_10_days    -- probably closed for repairs, so left out
FROM GapHours
GROUP BY PortCode
ORDER BY spot_days_lost DESC;
GO


-- FINDINGS 5.2: spots sat empty while the next ship was already waiting
-- Ponta da Madeira: the next ship was already there 96% of the time, but the spot was empty for 13 hours on average
-- The other 3 ports: the next ship was there about 85% of the time, and spots were empty for 17 to 34 hours
-- After allowing 6 hours to swap ships, spot days lost in 5 years:
--     Ponta da Madeira 1,119 | Tubarão 923 | Ilha Guaíba 656 | Itaguaí 369
-- Ponta da Madeira's lost days equal about 60% of one extra loading spot, for all 5 years
-- WHY IT MATTERS: there may be room to do more with the spots they already have before building new ones
-- POSSIBLE REASONS: waiting for high tide, for the ore, for repairs or for a pilot. The data doesn't say which.
-- CAREFUL: there's nearly always a ship in the queue, so an extra spot could still help. It just isn't the first thing to try.
-- LIMITATION: the 6 hours is my assumption, and I left out gaps over 10 days because the spot was probably closed


-- 5.3 How long was the queue when each ship arrived?
-- WHAT: counts how many ships were already waiting each time a new ship turned up.
-- WHY: if a ship arrives behind 8 others, it could have sailed slower and come later. That's what better arrival planning means.
-- HOW, IN 2 STEPS:
--     Arrivals:   LAG gets the time the ship before it arrived, to see if ships come close together
--     QueueAhead: joins the table to itself to count the ships that arrived earlier and hadn't parked yet
-- THE WORD: joining a table to itself is called a SELF JOIN. Here, each ship is compared with the other ships at its port.
-- NOTE: this only looks. It doesn't change anything.

WITH Arrivals AS
(
    SELECT VisitID,
           PortCode,
           PortName,
           ArrivedAt,
           WaitHours,
           LAG(ArrivedAt) OVER (PARTITION BY PortCode ORDER BY ArrivedAt) AS ship_before_arrived
    FROM Export_Ships
    WHERE PortCode IN ('BRMA002', 'BRES001', 'BRIGI', 'BRRJ001')
    AND ParkingNumber = 1          -- count each ship once
    AND WaitLooksWrong = 0
),
QueueAhead AS
(
    SELECT a.VisitID,
           a.PortName,
           a.WaitHours,
           DATEDIFF(MINUTE, a.ship_before_arrived, a.ArrivedAt) / 60.0 AS hours_since_last_ship,
           COUNT(b.VisitID) AS ships_ahead
    FROM Arrivals AS a
    LEFT JOIN Export_Ships AS b
        ON a.PortCode = b.PortCode
        AND b.ParkingNumber = 1
        AND b.WaitLooksWrong = 0
        AND b.ArrivedAt < a.ArrivedAt      -- arrived before this ship
        AND b.ParkedAt > a.ArrivedAt       -- and was still waiting
    GROUP BY a.VisitID,
             a.PortName,
             a.WaitHours,
             a.ship_before_arrived,
             a.ArrivedAt
)
SELECT PortName,
       COUNT(*) AS total_arrivals,
       AVG(hours_since_last_ship) AS avg_hours_between_ships,
       SUM(CASE WHEN hours_since_last_ship <= 6 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS percent_within_6_hours,
       AVG(ships_ahead * 1.0) AS avg_ships_ahead,
       SUM(CASE WHEN ships_ahead >= 5 THEN 1 ELSE 0 END) * 100.0 / COUNT(*) AS percent_5_or_more_ahead,
       AVG(CASE WHEN ships_ahead < 5 THEN WaitHours END) / 24 AS wait_days_short_queue,
       AVG(CASE WHEN ships_ahead >= 5 THEN WaitHours END) / 24 AS wait_days_long_queue
FROM QueueAhead
GROUP BY PortName
ORDER BY avg_ships_ahead DESC;
GO


-- FINDINGS 5.3: ships keep arriving when the queue is already long
-- Ponta da Madeira: the average ship arrives behind 15 others, and 96% arrive with 5 or more waiting
-- Tubarão: 5 ships ahead on average. Itaguaí and Ilha Guaíba: about 3 to 4.
-- With 5 or more ahead, ships waited about twice as long at every port (9.8 days against 4.2 at Ponta da Madeira)
-- 36% of Ponta da Madeira ships arrive within 6 hours of the ship before
-- If ships arrived completely at random, that would be about 34%, so I see no sign of arrivals being spaced out
-- WHY IT MATTERS: ships are sailing to a queue. Slowing down and arriving later would cut the waiting without building anything.
-- CAREFUL: arriving later cuts the waiting, but it doesn't load any more ore
-- LIMITATION: some ships may come early on purpose to hold their place, and contracts may push them to


-- 5.4 Test the four fixes against each other
-- WHAT: estimates how many waiting days each fix could save at Ponta da Madeira in 2025.
-- WHY ONE PORT: it has the most waiting, and every fix gets tested on the same ships, so it's fair.
-- WHY LOW AND HIGH: these are estimates, not facts, so I give a careful version and a hopeful version of each.
-- MY ASSUMPTIONS:
--     A. One more spot (5 becomes 6): cuts each wait by 1/6 (low) or 1/3 (high)
--     B. Faster loading: 10% (low) or 20% (high), and each ship also gains from every ship ahead of it
--     C. Better arrival planning: a ship can arrive up to 2 days (low) or 4 days (high) later, but always keeps 1 day of waiting
--     D. Build up ore before the wet season: removes half (low) or all (high) of the extra wet season wait
-- NOTE: this only looks. It doesn't change anything.

WITH Ships AS
(
    -- each 2025 ship at Ponta da Madeira, with how many were ahead of it
    SELECT a.VisitID,
           a.Season,
           a.WaitHours,
           COUNT(b.VisitID) AS ships_ahead
    FROM Export_Ships AS a
    LEFT JOIN Export_Ships AS b
        ON a.PortCode = b.PortCode
        AND b.ParkingNumber = 1
        AND b.WaitLooksWrong = 0
        AND b.ArrivedAt < a.ArrivedAt
        AND b.ParkedAt > a.ArrivedAt
    WHERE a.PortCode = 'BRMA002'
    AND a.LeftYear = 2025
    AND a.ParkingNumber = 1
    AND a.WaitLooksWrong = 0
    GROUP BY a.VisitID,
             a.Season,
             a.WaitHours
),
Averages AS
(
    -- one row with the two averages the fixes need
    SELECT AVG(LoadingHours) AS avg_loading,
           AVG(CASE WHEN Season = 'Dry' THEN WaitHours END) AS avg_dry_wait
    FROM Export_Ships
    WHERE PortCode = 'BRMA002'
    AND LeftYear = 2025
    AND ParkingNumber = 1
),
Savings AS
(
    -- hours saved for each ship, for each fix
    SELECT s.WaitHours,
           s.WaitHours / 6 AS a_low,
           s.WaitHours / 3 AS a_high,
           s.ships_ahead / 5.0 * v.avg_loading * 0.10 AS b_low,      -- 5 spots share the queue
           s.ships_ahead / 5.0 * v.avg_loading * 0.20 AS b_high,
           CASE WHEN s.WaitHours <= 24 THEN 0
                WHEN s.WaitHours - 24 > 48 THEN 48
                ELSE s.WaitHours - 24 END AS c_low,
           CASE WHEN s.WaitHours <= 24 THEN 0
                WHEN s.WaitHours - 24 > 96 THEN 96
                ELSE s.WaitHours - 24 END AS c_high,
           CASE WHEN s.Season = 'Wet' THEN (s.WaitHours - v.avg_dry_wait) * 0.5 ELSE 0 END AS d_low,
           CASE WHEN s.Season = 'Wet' THEN s.WaitHours - v.avg_dry_wait ELSE 0 END AS d_high
    FROM Ships AS s
    CROSS JOIN Averages AS v        -- puts the two averages next to every ship
)
SELECT 'A. One more loading spot' AS fix,
       SUM(a_low) / 24 AS low_days_saved,
       SUM(a_high) / 24 AS high_days_saved,
       SUM(a_low) * 100 / SUM(WaitHours) AS low_percent,
       SUM(a_high) * 100 / SUM(WaitHours) AS high_percent,
       SUM(a_low) / 24 * 20000 / 1000000 AS low_million,
       SUM(a_high) / 24 * 20000 / 1000000 AS high_million
FROM Savings

UNION ALL

SELECT 'B. Faster loading',
       SUM(b_low) / 24, SUM(b_high) / 24,
       SUM(b_low) * 100 / SUM(WaitHours), SUM(b_high) * 100 / SUM(WaitHours),
       SUM(b_low) / 24 * 20000 / 1000000, SUM(b_high) / 24 * 20000 / 1000000
FROM Savings

UNION ALL

SELECT 'C. Better arrival planning',
       SUM(c_low) / 24, SUM(c_high) / 24,
       SUM(c_low) * 100 / SUM(WaitHours), SUM(c_high) * 100 / SUM(WaitHours),
       SUM(c_low) / 24 * 20000 / 1000000, SUM(c_high) / 24 * 20000 / 1000000
FROM Savings

UNION ALL

SELECT 'D. Build up ore before the wet season',
       SUM(d_low) / 24, SUM(d_high) / 24,
       SUM(d_low) * 100 / SUM(WaitHours), SUM(d_high) * 100 / SUM(WaitHours),
       SUM(d_low) / 24 * 20000 / 1000000, SUM(d_high) / 24 * 20000 / 1000000
FROM Savings

ORDER BY fix;
GO


-- FINDINGS 5.4: better arrival planning saves the most waiting days
-- Ponta da Madeira, 2025, using a $20,000 daily fee:
--     C. Better arrival planning: 954 to 1,637 days, $19m to $33m
--     A. One more loading spot:   665 to 1,329 days, $13m to $27m
--     B. Faster loading:          229 to 458 days,   $5m to $9m
--     D. Build up ore early:      161 to 322 days,   $3m to $6m
-- C and A overlap, so the days saved alone don't settle it
-- What settles it: C needs planning and agreement, but A needs years of building and a lot of money
-- D surprised me: the wet season gap was much smaller in 2025 than in the earlier years
-- LIMITATION: these come from my assumptions. A and B could save more than I show, because queues can shrink faster than this simple maths.


-- 5.5 RECOMMENDATION
-- QUESTION: Why do iron ore ships wait, and which one fix should be paid for?
--
-- WHY THEY WAIT: ships keep arriving behind a long queue (15 ahead at Ponta da Madeira),
--     and spots still sit empty for about 13 hours between ships
--
-- PAY FOR:   C. Better arrival planning, starting at Ponta da Madeira
-- HOW:       give each ship a loading date early, so it can slow down and arrive closer to it
-- WORTH:     about $19m to $33m a year in less waiting, if the fee is $20,000 a day
-- NEXT:      find out why spots sit empty for 13 hours before paying for a new one
-- NOT YET:   a new loading spot, because the spots they have aren't fully used
--
-- SEEN BEFORE: the Port of Newcastle (Australia) gave coal ships a suggested arrival time to stop them racing to join the queue
--
-- WHAT IT WON'T DO: it doesn't load any more ore. It only cuts the waiting.
-- WHAT COULD STOP IT: contracts that reward ships for arriving first
-- WHAT I'D ASK FOR NEXT: ore stock levels, tide times, repair dates and the real late fees

-- ============================================================
-- PHASE 6: FINAL TABLES FOR POWER BI
-- ============================================================

-- 6.1.1 Make the lookup tables
-- WHAT: makes 3 small tables: one row for each port, each loading spot and each day.
-- WHY: Power BI works best with one big table of events and small tables around it that describe them.
-- THE WORD: this layout is called a STAR SCHEMA. The big table is a FACT table, and the small ones are DIMENSION tables (Dim).
-- HOW THE DATES WORK: ROW_NUMBER makes a list 1, 2, 3... and DATEADD turns it into one row for each day.
-- NOTE: safe to run twice. It removes the old copies of these 3 tables first.

-- Ports
DROP TABLE IF EXISTS Dim_Port;

SELECT PortCode,
       MAX(PortName) AS PortName,
       CASE PortCode                              -- short names fit better on charts
           WHEN 'BRMA002' THEN 'Ponta da Madeira'
           WHEN 'BRES001' THEN N'Tubarão'
           WHEN 'BRIGI'   THEN N'Itaguaí'
           WHEN 'BRRJ001' THEN N'Ilha Guaíba'
           WHEN 'BRRJ020' THEN N'Porto do Açu'
           WHEN 'BRRJ023' THEN 'Porto Sudeste'
           ELSE MAX(PortName)
       END AS ShortName,
       MAX(StateCode) AS StateCode,
       CASE WHEN MAX(StateCode) IN ('MA', 'PA', 'AP', 'CE') THEN 'North' ELSE 'Rest of Brazil' END AS Region
INTO Dim_Port
FROM Export_Ships
GROUP BY PortCode;

-- Loading spots
DROP TABLE IF EXISTS Dim_Berth;

SELECT BerthID,
       MAX(BerthName) AS BerthName,
       MAX(PortCode) AS PortCode
INTO Dim_Berth
FROM Export_Ships
GROUP BY BerthID;

-- Dates: one row for every day from 1 Nov 2020 to 31 Dec 2025
DROP TABLE IF EXISTS Dim_Date;

WITH Numbers AS
(
    SELECT ROW_NUMBER() OVER (ORDER BY VisitID) AS n
    FROM Export_Ships
),
AllDays AS
(
    SELECT CAST(DATEADD(DAY, n - 1, '2020-11-01') AS DATE) AS FullDate
    FROM Numbers
    WHERE n <= 1887
)
SELECT FullDate,
       YEAR(FullDate) AS YearNumber,
       DATEPART(QUARTER, FullDate) AS QuarterNumber,
       MONTH(FullDate) AS MonthNumber,
       DATENAME(MONTH, FullDate) AS MonthName
INTO Dim_Date
FROM AllDays;
GO

-- Check: ports should be 18, dates should be 1,887 and end on 2025-12-31
SELECT 'Ports' AS table_name, COUNT(*) AS total_rows FROM Dim_Port
UNION ALL
SELECT 'Loading spots', COUNT(*) FROM Dim_Berth
UNION ALL
SELECT 'Dates', COUNT(*) FROM Dim_Date;

SELECT MIN(FullDate) AS first_day,
       MAX(FullDate) AS last_day
FROM Dim_Date;

SELECT *
FROM Dim_Port
ORDER BY PortName;
GO


-- 6.1.2 Make the main tables for Power BI
-- WHAT: makes 4 tables: ship visits, stoppages, empty loading spot times, and the four fixes.
-- WHY IN SQL: the hard work happens here, so Power BI only has to add things up and stays fast.
-- NOTE: safe to run twice. It removes the old copies of these 4 tables first.

-- Ship visits: one row for each parking, with how many ships were ahead of it
DROP TABLE IF EXISTS Fact_ShipVisit;

WITH QueueAhead AS
(
    SELECT a.VisitID,
           COUNT(b.VisitID) AS ShipsAhead
    FROM Export_Ships AS a
    LEFT JOIN Export_Ships AS b
        ON a.PortCode = b.PortCode
        AND b.ParkingNumber = 1
        AND b.WaitLooksWrong = 0
        AND b.ArrivedAt < a.ArrivedAt
        AND b.ParkedAt > a.ArrivedAt
    WHERE a.ParkingNumber = 1
    AND a.WaitLooksWrong = 0
    GROUP BY a.VisitID
)
SELECT e.VisitID,
       e.PortCode,
       e.BerthID,
       CAST(e.ArrivedAt AS DATE) AS ArrivedDate,
       CAST(e.LeftAt AS DATE) AS LeftDate,
       e.ShipNumber,
       e.ParkingNumber,
       e.TotalTonnes,
       e.WaitHours,
       e.BeforeLoadingHours,
       e.LoadingHours,
       e.AfterLoadingHours,
       e.TotalHours,
       e.WaitGroup,
       e.LoadSizeGroup,
       e.Season,
       e.StoppageHours,
       e.RainHours,
       q.ShipsAhead
INTO Fact_ShipVisit
FROM Export_Ships AS e
LEFT JOIN QueueAhead AS q
    ON e.VisitID = q.VisitID;

-- Stoppages: one row for each time loading stopped
DROP TABLE IF EXISTS Fact_Stoppage;

SELECT ROW_NUMBER() OVER (ORDER BY p.StoppedAt, p.StoppageID) AS StoppageID,   -- my own ID, because one original ID was repeated
       e.VisitID,
       e.PortCode,
       CAST(p.StoppedAt AS DATE) AS StartDate,
       p.ReasonEnglish AS Reason,
       DATEDIFF(MINUTE, p.StoppedAt, p.RestartedAt) / 60.0 AS StoppedHours
INTO Fact_Stoppage
FROM Clean_Stoppages AS p
JOIN Export_Ships AS e
    ON p.VisitID = e.VisitID
WHERE p.StoppedAt >= e.ParkedAt;

-- Empty spots: one row for each gap between two ships (same logic as 5.2)
DROP TABLE IF EXISTS Fact_SpotGap;

WITH AllParkings AS
(
    SELECT PortCode AS PortCode,
           BerthID AS BerthID,
           TRY_CONVERT(DATETIME2(0), ArrivedAt, 103) AS ArrivedAt,
           TRY_CONVERT(DATETIME2(0), ParkedAt, 103) AS ParkedAt,
           TRY_CONVERT(DATETIME2(0), LeftAt, 103) AS LeftAt
    FROM Raw_ShipVisits
    WHERE PortCode IN ('BRMA002', 'BRES001', 'BRIGI', 'BRRJ001')
    AND BerthID IN (SELECT BerthID FROM Export_Ships)
),
Gaps AS
(
    SELECT PortCode,
           BerthID,
           ArrivedAt,
           ParkedAt,
           MAX(LeftAt) OVER (PARTITION BY BerthID ORDER BY ParkedAt
                             ROWS BETWEEN UNBOUNDED PRECEDING AND 1 PRECEDING) AS FreeFrom
    FROM AllParkings
    WHERE ParkedAt IS NOT NULL
)
SELECT PortCode,
       BerthID,
       CAST(FreeFrom AS DATE) AS FreeFromDate,
       DATEDIFF(MINUTE, FreeFrom, ParkedAt) / 60.0 AS EmptyHours,
       CASE WHEN ArrivedAt <= FreeFrom THEN 1 ELSE 0 END AS ShipAlreadyWaiting
INTO Fact_SpotGap
FROM Gaps
WHERE ParkedAt > FreeFrom;

-- The four fixes: days saved, copied from my 5.4 results
DROP TABLE IF EXISTS Fix_Comparison;

SELECT 'A. One more loading spot' AS FixName, 665 AS LowDaysSaved, 1329 AS HighDaysSaved
INTO Fix_Comparison
UNION ALL
SELECT 'B. Faster loading', 229, 458
UNION ALL
SELECT 'C. Better arrival planning', 954, 1637
UNION ALL
SELECT 'D. Build up ore early', 161, 322;
GO

-- Check: the two number columns should match
SELECT 'Ship visits' AS table_name, 8777 AS should_be, COUNT(*) AS i_got FROM Fact_ShipVisit
UNION ALL
SELECT 'Stoppages', 4868, COUNT(*) FROM Fact_Stoppage
UNION ALL
SELECT 'Empty spot gaps', 7210, COUNT(*) FROM Fact_SpotGap
UNION ALL
SELECT 'Fixes', 4, COUNT(*) FROM Fix_Comparison
UNION ALL
SELECT 'Ports', 18, COUNT(*) FROM Dim_Port
UNION ALL
SELECT 'Dates', 1887, COUNT(*) FROM Dim_Date;


-- FINDINGS 6.1: the final tables are ready for Power BI
-- Lookup tables: 18 ports, 38 loading spots, 1,887 days
-- Main tables: 8,777 ship visits, 4,868 stoppages, 7,210 empty spot gaps
-- Plus 1 small table with the four fixes
-- Every count matched what I expected
-- WHY IT MATTERS: Power BI only loads these finished tables, so every chart uses numbers I've already checked

GO


-- 6.2.1 Make 3 views
-- WHAT: saves 3 queries with a name: main numbers, ports and months.
-- WHY: nobody has to rewrite the same query, and everyone gets the same numbers.

-- View 1: the main numbers
CREATE OR ALTER VIEW vw_MainNumbers AS
SELECT SUM(CASE WHEN ParkingNumber = 1 THEN 1 ELSE 0 END) AS ship_arrivals,
       COUNT(*) AS total_parkings,
       SUM(TotalTonnes) / 1000000 AS million_tonnes,
       AVG(WaitHours) / 24 AS average_wait_days,
       SUM(WaitHours) / 24 AS total_wait_days
FROM Fact_ShipVisit;
GO

-- View 2: one row for each port
CREATE OR ALTER VIEW vw_PortSummary AS
WITH Ordered AS
(
    SELECT PortCode,
           WaitHours,
           ROW_NUMBER() OVER (PARTITION BY PortCode ORDER BY WaitHours) AS row_num,
           COUNT(*) OVER (PARTITION BY PortCode) AS total_rows
    FROM Fact_ShipVisit
    WHERE WaitHours IS NOT NULL
),
Medians AS
(
    SELECT PortCode,
           AVG(WaitHours) / 24 AS median_wait_days
    FROM Ordered
    WHERE row_num IN ((total_rows + 1) / 2, (total_rows + 2) / 2)
    GROUP BY PortCode
)
SELECT p.ShortName AS port_name,
       COUNT(*) AS total_parkings,
       SUM(f.TotalTonnes) / 1000000 AS million_tonnes,
       AVG(f.WaitHours) / 24 AS average_wait_days,
       MAX(m.median_wait_days) AS median_wait_days,
       SUM(f.WaitHours) * 100 / (SELECT SUM(WaitHours) FROM Fact_ShipVisit) AS percent_of_all_waiting
FROM Fact_ShipVisit AS f
JOIN Dim_Port AS p
    ON f.PortCode = p.PortCode
LEFT JOIN Medians AS m
    ON f.PortCode = m.PortCode
GROUP BY p.ShortName;
GO

-- View 3: one row for each port and arrival month
CREATE OR ALTER VIEW vw_MonthSummary AS
SELECT p.ShortName AS port_name,
       d.MonthNumber AS month_number,
       d.MonthName AS month_name,
       COUNT(*) AS total_parkings,
       AVG(f.WaitHours) / 24 AS average_wait_days
FROM Fact_ShipVisit AS f
JOIN Dim_Port AS p
    ON f.PortCode = p.PortCode
JOIN Dim_Date AS d
    ON f.ArrivedDate = d.FullDate
WHERE d.YearNumber >= 2021
GROUP BY p.ShortName,
         d.MonthNumber,
         d.MonthName;
GO

-- Check all 3 views
SELECT *
FROM vw_MainNumbers;

SELECT *
FROM vw_PortSummary
ORDER BY percent_of_all_waiting DESC;

SELECT *
FROM vw_MonthSummary
WHERE port_name = 'Ponta da Madeira'
ORDER BY month_number;
GO


-- 6.2.2 Make a report I can run for any port and year
-- WHAT: a stored procedure. Give it a port, a year and a late fee, and it returns that port's report.
-- HOW: it checks the inputs, handles errors with TRY and CATCH, and writes every run to a log.

IF OBJECT_ID('Report_RunLog') IS NULL
    CREATE TABLE Report_RunLog
    (
        LogID INT IDENTITY(1,1) PRIMARY KEY,
        RunAt DATETIME2(0) DEFAULT SYSDATETIME(),
        PortName NVARCHAR(100),
        ReportYear INT,
        Result NVARCHAR(400)
    );
GO

CREATE OR ALTER PROCEDURE usp_PortReport
    @PortName NVARCHAR(100),
    @ReportYear INT = 2025,
    @DailyFee DECIMAL(10,2) = 20000
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        IF NOT EXISTS
        (
            SELECT 1
            FROM Fact_ShipVisit AS f
            JOIN Dim_Port AS p
                ON f.PortCode = p.PortCode
            WHERE p.ShortName = @PortName
            AND YEAR(f.LeftDate) = @ReportYear
        )
        BEGIN
            THROW 50001, 'No ships found. Check the port name and the year.', 1;
        END;

        SELECT p.ShortName AS port_name,
               @ReportYear AS report_year,
               SUM(CASE WHEN f.ParkingNumber = 1 THEN 1 ELSE 0 END) AS ship_arrivals,
               CAST(SUM(f.TotalTonnes) / 1000000 AS DECIMAL(10,1)) AS million_tonnes,
               CAST(AVG(f.WaitHours) / 24 AS DECIMAL(10,1)) AS average_wait_days,
               CAST(SUM(f.WaitHours) / 24 AS DECIMAL(10,0)) AS total_wait_days,
               CAST(SUM(f.WaitHours) / 24 * @DailyFee / 1000000 AS DECIMAL(10,1)) AS waiting_cost_million
        FROM Fact_ShipVisit AS f
        JOIN Dim_Port AS p
            ON f.PortCode = p.PortCode
        WHERE p.ShortName = @PortName
        AND YEAR(f.LeftDate) = @ReportYear
        GROUP BY p.ShortName;

        INSERT INTO Report_RunLog (PortName, ReportYear, Result)
        VALUES (@PortName, @ReportYear, 'Worked');
    END TRY
    BEGIN CATCH
        INSERT INTO Report_RunLog (PortName, ReportYear, Result)
        VALUES (@PortName, @ReportYear, 'Failed: ' + ERROR_MESSAGE());

        SELECT ERROR_MESSAGE() AS what_went_wrong;
    END CATCH;
END;
GO

-- Test 1: a real port
EXEC usp_PortReport @PortName = N'Ponta da Madeira', @ReportYear = 2025;

-- Test 2: a port that isn't in the data
EXEC usp_PortReport @PortName = N'Port Hedland', @ReportYear = 2025;

-- See the log
SELECT *
FROM Report_RunLog
ORDER BY LogID;
GO


-- 6.2.3 Add primary keys to the final tables
-- WHAT: marks the unique ID in each final table, so SQL Server blocks repeated or empty IDs.
-- WHY NO FOREIGN KEYS: these tables are rebuilt from scratch, and foreign keys would block that. Check 2 tests the links instead.

-- Step 1: these columns can't be empty
IF OBJECT_ID('PK_Dim_Port') IS NULL ALTER TABLE Dim_Port ALTER COLUMN PortCode VARCHAR(50) NOT NULL;
IF OBJECT_ID('PK_Dim_Berth') IS NULL ALTER TABLE Dim_Berth ALTER COLUMN BerthID VARCHAR(50) NOT NULL;
IF OBJECT_ID('PK_Dim_Date') IS NULL ALTER TABLE Dim_Date ALTER COLUMN FullDate DATE NOT NULL;
IF OBJECT_ID('PK_Fact_ShipVisit') IS NULL ALTER TABLE Fact_ShipVisit ALTER COLUMN VisitID INT NOT NULL;
IF OBJECT_ID('PK_Fact_Stoppage') IS NULL ALTER TABLE Fact_Stoppage ALTER COLUMN StoppageID BIGINT NOT NULL;
GO

-- Step 2: add the keys
IF OBJECT_ID('PK_Dim_Port') IS NULL ALTER TABLE Dim_Port ADD CONSTRAINT PK_Dim_Port PRIMARY KEY (PortCode);
IF OBJECT_ID('PK_Dim_Berth') IS NULL ALTER TABLE Dim_Berth ADD CONSTRAINT PK_Dim_Berth PRIMARY KEY (BerthID);
IF OBJECT_ID('PK_Dim_Date') IS NULL ALTER TABLE Dim_Date ADD CONSTRAINT PK_Dim_Date PRIMARY KEY (FullDate);
IF OBJECT_ID('PK_Fact_ShipVisit') IS NULL ALTER TABLE Fact_ShipVisit ADD CONSTRAINT PK_Fact_ShipVisit PRIMARY KEY (VisitID);
IF OBJECT_ID('PK_Fact_Stoppage') IS NULL ALTER TABLE Fact_Stoppage ADD CONSTRAINT PK_Fact_Stoppage PRIMARY KEY (StoppageID);
GO

-- Check 1: are all 5 keys there?
SELECT OBJECT_NAME(parent_object_id) AS table_name,
       name AS key_name
FROM sys.key_constraints
WHERE type = 'PK'
AND name IN ('PK_Dim_Port', 'PK_Dim_Berth', 'PK_Dim_Date', 'PK_Fact_ShipVisit', 'PK_Fact_Stoppage')
ORDER BY table_name;

-- Check 2: does every ship visit and stoppage link to something? (we want 0 everywhere)
SELECT 'Ship visits with no port' AS what_we_checked, COUNT(*) AS problems
FROM Fact_ShipVisit AS f
LEFT JOIN Dim_Port AS p
    ON f.PortCode = p.PortCode
WHERE p.PortCode IS NULL

UNION ALL

SELECT 'Ship visits with no loading spot', COUNT(*)
FROM Fact_ShipVisit AS f
LEFT JOIN Dim_Berth AS b
    ON f.BerthID = b.BerthID
WHERE b.BerthID IS NULL

UNION ALL

SELECT 'Ship visits with no leaving date', COUNT(*)
FROM Fact_ShipVisit AS f
LEFT JOIN Dim_Date AS d
    ON f.LeftDate = d.FullDate
WHERE d.FullDate IS NULL

UNION ALL

SELECT 'Stoppages with no ship visit', COUNT(*)
FROM Fact_Stoppage AS s
LEFT JOIN Fact_ShipVisit AS f
    ON s.VisitID = f.VisitID
WHERE f.VisitID IS NULL;
GO


-- 6.3 In Power BI
-- Loaded 7 tables from SQL Server and added a late fee slider table
-- Linked them with 9 relationships in a star schema
-- Added 24 measures, including the median wait, waiting cost and savings from each fix


-- FINDINGS 6.4: Power BI matches SQL
-- I compared 14 numbers side by side: row counts, waits, cost, rain hours and the links between tables
-- All 14 matched
-- WHY IT MATTERS: any number on the dashboard can be traced back to my SQL


-- ============================================================
-- PHASE 7: FINDINGS AND RECOMMENDATION
-- ============================================================

-- 7.1 FINDINGS, RISKS, OPPORTUNITIES AND RECOMMENDATION

-- THE QUESTION
-- Why do iron ore ships wait at Brazilian ports, and which one fix should be paid for?

-- THE ANSWER, IN ONE LINE
-- Ships keep sailing to a queue that's already long, so plan their arrivals first, starting at Ponta da Madeira.

-- KEY FINDINGS
-- 1. Ships spend 76% of their time in port waiting to park, and only 21% loading
-- 2. The average wait is 6.7 days, but the middle ship waits 4.2, because a few wait far longer
-- 3. 13% of parkings waited over 14 days, and they make up 43% of all the waiting
-- 4. One port, Ponta da Madeira, has 51% of all the waiting
-- 5. The average ship arrives there behind 15 others
-- 6. Its loading spots sat empty for 13 hours between ships, even though the next ship was already waiting 96% of the time
-- 7. Its waits peak in March and April (15.5 days) and are shortest in August (6.0 days), its busiest month
-- 8. Waits fell 43% from 2021 to 2025, but still cost about $178 million in 2025 at $20,000 a day

-- RECOMMENDATION
-- Pay for fix C: better arrival planning at Ponta da Madeira
-- Expected saving: 954 to 1,637 waiting days a year, or $19m to $33m

-- OPPORTUNITIES
-- 1. Find out why spots sit empty for 13 hours. Shorter gaps mean more ore loaded without building anything.
-- 2. If it works at Ponta da Madeira, try it at Tubarão, Itaguaí and Ilha Guaíba. The 4 ports have 92% of the waiting.
-- 3. Ask every port to record all its stoppages, not just rain

-- RISKS
-- 1. Contracts may reward ships for arriving first, so owners may not want to slow down
-- 2. If ships arrive too late, a loading spot could sit empty with nothing to load
-- 3. Waits are already falling, so the saving could shrink over time

-- LIMITATIONS
-- 1. The $20,000 daily fee is my assumption, not a real contract rate
-- 2. The savings are estimates from simple maths, not a full simulation
-- 3. I can't see ore stock, tides or repairs, so I can't prove why spots sat empty
-- 4. The biggest ports only recorded rain, so I can't compare rain with breakdowns
-- 5. This is Brazilian data. The method would work for Australian ports, but the numbers wouldn't be the same.

-- WHAT I'D DO NEXT WITH MORE DATA
-- Add ore stock levels, tide times, repair dates and real late fees, then test the plan at one port for one wet season
