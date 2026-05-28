--1. Modelo de Base de Datos (Esquema Relacional)

-- Crear base de datos
CREATE DATABASE ProyectoPeliculas;
USE ProyectoPeliculas;

-- Tabla de Géneros
CREATE TABLE Generos (
    GeneroID INT PRIMARY KEY IDENTITY(1,1),
    NombreID VARCHAR(50) NOT NULL
);
    
-- Tabla de Peliculas
CREATE TABLE Peliculas (
    PeliculaID INT PRIMARY KEY IDENTITY(1,1),
    Titulo VARCHAR(255) NOT NULL,
    AñoEstreno INT,
    DuracionMinutos INT,
    Presupuesto DECIMAL(18,2),
    Ingresos DECIMAL(18,2)
);

-- Tabla Intermedia (Muchos a Muchos)
CREATE TABLE PeliculaGeneros (
    PeliculaID INT FOREIGN KEY REFERENCES Peliculas(PeliculaID),
    GeneroID INT FOREIGN KEY REFERENCES Generos(GeneroID),
    PRIMARY KEY (PeliculaID, GeneroID)
);

-- Tabla de Clasificaciones / Reseñas
CREATE TABLE Clasificaciones (
    ClasificacionID INT PRIMARY KEY IDENTITY(1,1),
    PeliculaID INT FOREIGN KEY REFERENCES Peliculas(PeliculaID),
    Puntuacion DECIMAL(3,1), -- Ejemplo: 8.5
    VotosTotales INT
);

--2. Consultas Clave de Análisis (Queries Analíticos)
SELECT 
    g.NombreID AS Genero,
    COUNT(p.PeliculaID) AS TotalPeliculas,
    ROUND(AVG(c.Puntuacion), 2) AS PromedioCalificacion,
    SUM(c.VotosTotales) AS TotalVotos
FROM Peliculas p
JOIN PeliculaGeneros pg ON p.PeliculaID = pg.PeliculaID
JOIN Generos g ON pg.GeneroID = g.GeneroID
JOIN Clasificaciones c ON p.PeliculaID = c.PeliculaID
GROUP BY g.NombreID
ORDER BY PromedioCalificacion DESC;

--B. Ranking de películas más votadas por año (Funciones de Ventana)
SELECT 
    AñoEstreno,
    Titulo,
    Puntuacion,
    DENSE_RANK() OVER (PARTITION BY AñoEstreno ORDER BY Puntuacion DESC) AS RankingAnual
FROM Peliculas p
JOIN Clasificaciones c ON p.PeliculaID = c.PeliculaID
WHERE c.VotosTotales > 10000; -- Filtrar ruido de pocas calificaciones

--C. Relación entre Presupuesto, Ingresos y Clasificación
SELECT 
    Titulo,
    Presupuesto,
    Ingresos,
    (Ingresos - Presupuesto) AS GananciaNeta,
    Puntuacion,
    CASE 
        WHEN Puntuacion >= 8.0 THEN 'Excelente'
        WHEN Puntuacion >= 6.0 THEN 'Buena / Aceptable'
        ELSE 'Mala / Crítica'
    END AS CategoriaCritica
FROM Peliculas p
JOIN Clasificaciones c ON p.PeliculaID = c.PeliculaID
WHERE Presupuesto IS NOT NULL AND Ingresos IS NOT NULL
ORDER BY GananciaNeta DESC;

--Insercion de datos
-- 1. Insertar Géneros cinematográficos
INSERT INTO Generos (NombreID) VALUES 
('Acción'),
('Ciencia Ficción'),
('Drama'),
('Fantasía'),
('Romance'),
('Suspenso');

-- 2. Insertar Películas (Presupuesto e Ingresos en millones)
INSERT INTO Peliculas (Titulo, AñoEstreno, DuracionMinutos, Presupuesto, Ingresos) VALUES 
('Inception', 2010, 148, 160000000.00, 836800000.00),
('The Dark Knight', 2008, 152, 185000000.00, 1006000000.00),
('Interstellar', 2014, 169, 165000000.00, 731000000.00),
('The Matrix', 1999, 136, 63000000.00, 467000000.00),
('The Shawshank Redemption', 1994, 142, 25000000.00, 73300000.00),
('Forrest Gump', 1994, 142, 55000000.00, 678200000.00),
('Titanic', 1997, 194, 200000000.00, 2264000000.00),
('Avatar', 2009, 162, 237000000.00, 2923000000.00),
('The Lord of the Rings: The Fellowship of the Ring', 2001, 178, 93000000.00, 898000000.00),
('Fight Club', 1999, 139, 63000000.00, 101200000.00);

-- 3. Insertar Relaciones Película-Género (Muchos a Muchos)
-- Inception: Acción (1), Ciencia Ficción (2)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (1, 1), (1, 2);
-- The Dark Knight: Acción (1), Suspenso (6)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (2, 1), (2, 6);
-- Interstellar: Ciencia Ficción (2), Drama (3)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (3, 2), (3, 3);
-- The Matrix: Acción (1), Ciencia Ficción (2)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (4, 1), (4, 2);
-- The Shawshank Redemption: Drama (3)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (5, 3);
-- Forrest Gump: Drama (3), Romance (5)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (6, 3), (6, 5);
-- Titanic: Drama (3), Romance (5)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (7, 3), (7, 5);
-- Avatar: Acción (1), Ciencia Ficción (2)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (8, 1), (8, 2);
-- The Lord of the Rings: Acción (1), Fantasía (4)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (9, 1), (9, 4);
-- Fight Club: Drama (3), Suspenso (6)
INSERT INTO PeliculaGeneros (PeliculaID, GeneroID) VALUES (10, 3), (10, 6);

-- 4. Insertar Clasificaciones y Votos
INSERT INTO Clasificaciones (PeliculaID, Puntuacion, VotosTotales) VALUES 
(1, 8.8, 2400000), -- Inception
(2, 9.0, 2700000), -- The Dark Knight
(3, 8.7, 1900000), -- Interstellar
(4, 8.7, 2000000), -- The Matrix
(5, 9.3, 2800000), -- The Shawshank Redemption
(6, 8.8, 2100000), -- Forrest Gump
(7, 7.9, 1200000), -- Titanic
(8, 7.9, 1300000), -- Avatar
(9, 8.9, 1900000), -- The Lord of the Rings
(10, 8.8, 2200000); -- Fight Club
GO

--Procedimientos almacenados
CREATE PROCEDURE sp_RegistrarPelicula
    @Titulo VARCHAR(255),
    @AñoEstreno INT,
    @DuracionMinutos INT,
    @Presupuesto DECIMAL(18,2),
    @Ingresos DECIMAL(18,2),
    @Puntuacion DECIMAL(3,1),
    @VotosTotales INT
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Insertar la película
        INSERT INTO Peliculas (Titulo, AñoEstreno, DuracionMinutos, Presupuesto, Ingresos)
        VALUES (@Titulo, @AñoEstreno, @DuracionMinutos, @Presupuesto, @Ingresos);

        -- Capturar el ID asignado
        DECLARE @NuevaPeliculaID INT = SCOPE_IDENTITY();

        -- 2. Insertar la clasificación asociada
        INSERT INTO Clasificaciones (PeliculaID, Puntuacion, VotosTotales)
        VALUES (@NuevaPeliculaID, @Puntuacion, @VotosTotales);

        COMMIT TRANSACTION;
        PRINT 'Película y clasificación registradas con éxito.';
    END TRY
    BEGIN CATCH
        -- Deshacer cambios en caso de error
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        -- CORRECCIÓN: Declarar y lanzar el error correctamente
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- Crear el tipo de tabla si no existe
IF NOT EXISTS (SELECT * FROM sys.types WHERE name = 'ListaGenerosType' AND is_user_defined = 1)
BEGIN
    CREATE TYPE ListaGenerosType AS TABLE (
        GeneroID INT
    );
END;
GO

-- Procedimiento Almacenado Actualizado
IF OBJECT_ID('sp_RegistrarPeliculaCompleta', 'P') IS NOT NULL
    DROP PROCEDURE sp_RegistrarPeliculaCompleta;
GO

CREATE PROCEDURE sp_RegistrarPeliculaCompleta
    @Titulo VARCHAR(255),
    @AnioEstreno INT,
    @DuracionMinutos INT,
    @Presupuesto DECIMAL(18,2),
    @Ingresos DECIMAL(18,2),
    @Puntuacion DECIMAL(3,1),
    @VotosTotales INT,
    @Generos ListaGenerosType READONLY -- Nuevo parámetro tipo tabla
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        BEGIN TRANSACTION;

        -- 1. Insertar la película
        INSERT INTO Peliculas (Titulo, AñoEstreno, DuracionMinutos, Presupuesto, Ingresos)
        VALUES (@Titulo, @AnioEstreno, @DuracionMinutos, @Presupuesto, @Ingresos);

        -- Capturar el ID asignado
        DECLARE @NuevaPeliculaID INT = SCOPE_IDENTITY();

        -- 2. Insertar la clasificación asociada
        INSERT INTO Clasificaciones (PeliculaID, Puntuacion, VotosTotales)
        VALUES (@NuevaPeliculaID, @Puntuacion, @VotosTotales);

        -- 3. Insertar las relaciones de géneros de forma masiva
        INSERT INTO PeliculaGeneros (PeliculaID, GeneroID)
        SELECT @NuevaPeliculaID, GeneroID
        FROM @Generos;

        COMMIT TRANSACTION;
        PRINT 'Película, clasificación y géneros registrados con éxito.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;

        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH
END;
GO

-- 1. Declarar la variable de géneros
DECLARE @MisGeneros ListaGenerosType;

-- 2. Agregar los IDs de los géneros (Oppenheimer: Acción[1], Drama[3], Suspenso[6])
INSERT INTO @MisGeneros (GeneroID) VALUES (1), (3), (6);

-- 3. Ejecutar el procedimiento completo
EXEC sp_RegistrarPeliculaCompleta
    @Titulo = 'Oppenheimer',
    @AnioEstreno = 2023,
    @DuracionMinutos = 180,
    @Presupuesto = 100000000.00,
    @Ingresos = 957000000.00,
    @Puntuacion = 8.4,
    @VotosTotales = 700000,
    @Generos = @MisGeneros; -- Pasamos la lista aquí

--Vista de Catálogo Completo (v_DetallePeliculas)
CREATE VIEW v_DetallePeliculas AS
SELECT 
    p.PeliculaID,
    p.Titulo,
    p.AñoEstreno,
    p.DuracionMinutos,
    p.Presupuesto,
    p.Ingresos,
    (p.Ingresos - p.Presupuesto) AS GananciaNeta,
    CASE 
        WHEN p.Presupuesto > 0 THEN ROUND((p.Ingresos - p.Presupuesto) / p.Presupuesto * 100, 2)
        ELSE 0 
    END AS PorcentajeROI,
    c.Puntuacion,
    c.VotosTotales
FROM Peliculas p
LEFT JOIN Clasificaciones c ON p.PeliculaID = c.PeliculaID;
GO

--Vista Analítica por Género (v_AnalisisPorGenero)
CREATE OR ALTER VIEW v_AnalisisPorGenero AS
SELECT 
    g.NombreID AS Genero,
    COUNT(p.PeliculaID) AS TotalPeliculas,
    ROUND(AVG(c.Puntuacion), 2) AS PromedioPuntuacion,
    SUM(c.VotosTotales) AS TotalVotos,
    SUM(p.Presupuesto) AS PresupuestoTotal,
    SUM(p.Ingresos) AS IngresosTotales,
    SUM(p.Ingresos - p.Presupuesto) AS GananciaTotal
FROM Generos g
JOIN PeliculaGeneros pg ON g.GeneroID = pg.GeneroID
JOIN Peliculas p ON pg.PeliculaID = p.PeliculaID
LEFT JOIN Clasificaciones c ON p.PeliculaID = c.PeliculaID
GROUP BY g.NombreID;
GO

--Vista de Tendencias Temporales (v_TendenciasPorAnio)
CREATE OR ALTER VIEW v_TendenciasPorAnio AS
SELECT 
    p.AñoEstreno, -- Agregado alias p. por buena práctica
    COUNT(p.PeliculaID) AS PeliculasLanzadas, -- CORRECCIÓN: Se especificó p.PeliculaID
    ROUND(AVG(p.DuracionMinutos), 1) AS DuracionPromedioMinutos,
    ROUND(AVG(c.Puntuacion), 2) AS CalificacionPromedioAnual,
    SUM(c.VotosTotales) AS InteraccionTotalAudiencia,
    SUM(p.Ingresos) AS TaquillaTotalAnual
FROM Peliculas p
LEFT JOIN Clasificaciones c ON p.PeliculaID = c.PeliculaID
GROUP BY p.AñoEstreno;
GO
SELECT * FROM v_TendenciasPorAnio;
