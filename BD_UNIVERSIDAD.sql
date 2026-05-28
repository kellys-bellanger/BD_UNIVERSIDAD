/* ================================================
   SCRIPT: bd_universidad
   Motor:  Microsoft SQL Server 2022
   Autor:  Kellys
   Fecha:  28/05/2026
   ================================================ */

--SECCIÓN DOWN (limpiar primero)
USE master;
GO

IF EXISTS (SELECT name FROM sys.databases WHERE name = N'bd_universidad')
BEGIN
    ALTER DATABASE bd_universidad SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE bd_universidad;
END
GO

--SECCIÓN UP
-- Ejercicio 01: Creación de la Base de Datos
CREATE DATABASE bd_universidad;
GO

USE bd_universidad;
GO

-- Ejercicio 02: Creación de Tablas Independientes
CREATE TABLE CARRERA (
    id_carrera     INT IDENTITY(1,1) PRIMARY KEY, 
    nombre         NVARCHAR(100) NOT NULL,
    duracion_anios TINYINT NOT NULL,
    modalidad      NVARCHAR(20) NOT NULL,
    
    CONSTRAINT ck_modalidad_carrera CHECK (modalidad IN (N'Presencial', N'Virtual', N'Semipresencial'))
);
GO

CREATE TABLE MATERIA (
    id_materia INT IDENTITY(1,1),
    codigo     NVARCHAR(10) NOT NULL UNIQUE,
    nombre     NVARCHAR(100) NOT NULL,
    creditos   TINYINT NOT NULL,
    semestre   TINYINT NOT NULL,
    
    CONSTRAINT pk_materia PRIMARY KEY (id_materia),
    CONSTRAINT ck_creditos_positivos CHECK (creditos > 0),
    CONSTRAINT ck_semestre CHECK (semestre BETWEEN 1 AND 10)
);
GO

-- Ejercicio 03: Creación de Tabla con FK
CREATE TABLE ESTUDIANTE (
    id_estudiante   INT IDENTITY(1,1) PRIMARY KEY,
    carnet          NVARCHAR(10)  NOT NULL UNIQUE,
    nombre_completo NVARCHAR(150) NOT NULL,
    fecha_nacimiento DATE          NULL,
    email           NVARCHAR(100) NOT NULL UNIQUE,
    id_carrera      INT           NOT NULL,
    
    CONSTRAINT fk_estudiante_carrera FOREIGN KEY (id_carrera)
        REFERENCES CARRERA (id_carrera)
        ON DELETE NO ACTION
        ON UPDATE CASCADE
);
GO

-- Ejercicio 04: Creación de Tabla Pivote N:M
CREATE TABLE INSCRIPCION (
    id_inscripcion INT IDENTITY(1,1) PRIMARY KEY,
    id_estudiante  INT NOT NULL,
    id_materia     INT NOT NULL,
    anio           SMALLINT NOT NULL,
    periodo        NVARCHAR(3) NOT NULL,
    nota_final     DECIMAL(4,2) NULL, 
    
    CONSTRAINT fk_inscripcion_estudiante FOREIGN KEY (id_estudiante) REFERENCES ESTUDIANTE (id_estudiante),
    CONSTRAINT fk_inscripcion_materia FOREIGN KEY (id_materia) REFERENCES MATERIA (id_materia),
    CONSTRAINT ck_periodo_valido CHECK (periodo IN (N'I', N'II', N'III')),
    CONSTRAINT ck_anio_valido CHECK (anio BETWEEN 2000 AND 2099),
    CONSTRAINT uq_inscripcion UNIQUE (id_estudiante, id_materia, anio, periodo)
);
GO

-- Ejercicio 05: Agregar Columnas Nuevas
ALTER TABLE ESTUDIANTE
    ADD telefono NVARCHAR(20) NULL;
GO

ALTER TABLE ESTUDIANTE
    ADD estado NVARCHAR(10) NOT NULL DEFAULT N'Activo',
        CONSTRAINT ck_estado_valido CHECK (estado IN (N'Activo', N'Inactivo'));
GO

ALTER TABLE MATERIA
    ADD descripcion NVARCHAR(MAX) NULL;
GO

-- Ejercicio 06: Modificar y Renombrar Columnas
ALTER TABLE ESTUDIANTE
    ALTER COLUMN telefono NVARCHAR(25) NULL;
GO

EXEC sp_rename N'CARRERA.duracion_anios', N'duracion', N'COLUMN';
GO

ALTER TABLE INSCRIPCION
    ALTER COLUMN nota_final DECIMAL(5,2) NULL;
GO

-- Ejercicio 07: Gestionar Restricciones e Índices
ALTER TABLE CARRERA
    ADD CONSTRAINT ck_duracion_carrera CHECK (duracion BETWEEN 3 AND 6);
GO

CREATE NONCLUSTERED INDEX IX_estudiante_email ON ESTUDIANTE (email);
GO

ALTER TABLE MATERIA
    ADD CONSTRAINT ck_semestre_valido CHECK (semestre BETWEEN 1 AND 10);
GO

-- Ejercicio 08: Eliminar Columnas
ALTER TABLE MATERIA
    DROP COLUMN descripcion;
GO