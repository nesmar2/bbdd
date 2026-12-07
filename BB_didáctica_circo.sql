-- Base de datos didáctica CIRCO para MySQL Server 8.4
-- Material complementario para los ejemplos de programación almacenada.
-- Incluye estructura InnoDB, claves, restricciones y un conjunto mínimo de datos.

DROP DATABASE IF EXISTS circo;
CREATE DATABASE circo
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_0900_ai_ci;

USE circo;

CREATE TABLE PISTAS (
    nombre VARCHAR(50) NOT NULL,
    aforo SMALLINT UNSIGNED NOT NULL,
    CONSTRAINT pk_pistas PRIMARY KEY (nombre),
    CONSTRAINT chk_pistas_aforo CHECK (aforo BETWEEN 10 AND 1000)
) ENGINE = InnoDB;

CREATE TABLE ATRACCIONES (
    nombre VARCHAR(50) NOT NULL,
    fecha_inicio DATE NULL,
    ganancias DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    CONSTRAINT pk_atracciones PRIMARY KEY (nombre)
) ENGINE = InnoDB;

CREATE TABLE ARTISTAS (
    nif CHAR(9) NOT NULL,
    apellidos VARCHAR(100) NOT NULL,
    nombre VARCHAR(45) NOT NULL,
    nif_jefe CHAR(9) NULL,
    CONSTRAINT pk_artistas PRIMARY KEY (nif),
    CONSTRAINT fk_artistas_jefe
        FOREIGN KEY (nif_jefe)
        REFERENCES ARTISTAS (nif)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE ANIMALES (
    nombre VARCHAR(50) NOT NULL,
    tipo VARCHAR(30) NOT NULL,
    anhos TINYINT UNSIGNED NOT NULL,
    peso DECIMAL(7,2) NULL,
    estatura DECIMAL(4,2) NULL,
    nombre_atraccion VARCHAR(50) NULL,
    nombre_pista VARCHAR(50) NULL,
    CONSTRAINT pk_animales PRIMARY KEY (nombre),
    CONSTRAINT chk_animales_anhos CHECK (anhos <= 100),
    CONSTRAINT fk_animales_atraccion
        FOREIGN KEY (nombre_atraccion)
        REFERENCES ATRACCIONES (nombre)
        ON UPDATE CASCADE
        ON DELETE SET NULL,
    CONSTRAINT fk_animales_pista
        FOREIGN KEY (nombre_pista)
        REFERENCES PISTAS (nombre)
        ON UPDATE CASCADE
        ON DELETE SET NULL
) ENGINE = InnoDB;

CREATE TABLE ATRACCIONES_ARTISTAS (
    nombre_atraccion VARCHAR(50) NOT NULL,
    nif_artista CHAR(9) NOT NULL,
    fecha_inicio DATE NOT NULL,
    fecha_fin DATE NULL,
    CONSTRAINT pk_atracciones_artistas
        PRIMARY KEY (nombre_atraccion, nif_artista, fecha_inicio),
    CONSTRAINT chk_atracciones_artistas_fechas
        CHECK (fecha_fin IS NULL OR fecha_fin >= fecha_inicio),
    CONSTRAINT fk_aa_atraccion
        FOREIGN KEY (nombre_atraccion)
        REFERENCES ATRACCIONES (nombre)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_aa_artista
        FOREIGN KEY (nif_artista)
        REFERENCES ARTISTAS (nif)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE ANIMALES_ARTISTAS (
    nombre_animal VARCHAR(50) NOT NULL,
    nif_artista CHAR(9) NOT NULL,
    CONSTRAINT pk_animales_artistas
        PRIMARY KEY (nombre_animal, nif_artista),
    CONSTRAINT fk_anart_animal
        FOREIGN KEY (nombre_animal)
        REFERENCES ANIMALES (nombre)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CONSTRAINT fk_anart_artista
        FOREIGN KEY (nif_artista)
        REFERENCES ARTISTAS (nif)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE = InnoDB;

CREATE TABLE ATRACCION_DIA (
    nombre_atraccion VARCHAR(50) NOT NULL,
    fecha DATE NOT NULL,
    num_espectadores SMALLINT UNSIGNED NOT NULL,
    ganancias DECIMAL(12,2) NOT NULL,
    CONSTRAINT pk_atraccion_dia PRIMARY KEY (nombre_atraccion, fecha),
    CONSTRAINT chk_atraccion_dia_espectadores CHECK (num_espectadores >= 0),
    CONSTRAINT chk_atraccion_dia_ganancias CHECK (ganancias >= 0),
    CONSTRAINT fk_ad_atraccion
        FOREIGN KEY (nombre_atraccion)
        REFERENCES ATRACCIONES (nombre)
        ON UPDATE CASCADE
        ON DELETE CASCADE
) ENGINE = InnoDB;

-- Datos mínimos para las demostraciones
INSERT INTO PISTAS (nombre, aforo) VALUES
('CENTRAL', 800),
('LATERAL1', 300),
('SUPER', 950);

INSERT INTO ATRACCIONES (nombre, fecha_inicio) VALUES
('El gran felino', '2020-01-10'),
('El orangután', '2020-02-01'),
('La gigante', '2020-03-15');

INSERT INTO ARTISTAS (nif, apellidos, nombre, nif_jefe) VALUES
('11111111A', 'Soler Martí', 'Laura', NULL),
('22222222B', 'Ruiz Gómez', 'Carlos', '11111111A'),
('33333333C', 'Pérez León', 'Ana', '11111111A'),
('44444444D', 'Mora Gil', 'Luis', '22222222B');

INSERT INTO ANIMALES
(nombre, tipo, anhos, peso, estatura, nombre_atraccion, nombre_pista) VALUES
('Simba', 'León', 8, 190.00, 1.20, 'El gran felino', 'CENTRAL'),
('Bongo', 'Orangután', 6, 85.50, 1.40, 'El orangután', 'LATERAL1'),
('Jaim', 'Mono', 1, 15.00, 0.95, 'El orangután', 'SUPER');

INSERT INTO ATRACCIONES_ARTISTAS
(nombre_atraccion, nif_artista, fecha_inicio, fecha_fin) VALUES
('El gran felino', '22222222B', '2020-01-10', NULL),
('El orangután', '33333333C', '2020-02-01', NULL),
('La gigante', '44444444D', '2020-03-15', NULL);

INSERT INTO ANIMALES_ARTISTAS (nombre_animal, nif_artista) VALUES
('Simba', '22222222B'),
('Bongo', '33333333C'),
('Jaim', '44444444D');

INSERT INTO ATRACCION_DIA
(nombre_atraccion, fecha, num_espectadores, ganancias) VALUES
('El gran felino', '2026-01-10', 650, 28500.00),
('El gran felino', '2026-01-11', 720, 31750.00),
('El orangután', '2026-01-10', 240, 10000.00),
('La gigante', '2026-01-12', 480, 22500.00);

UPDATE ATRACCIONES AS a
SET a.ganancias = (
    SELECT COALESCE(SUM(ad.ganancias), 0.00)
    FROM ATRACCION_DIA AS ad
    WHERE ad.nombre_atraccion = a.nombre
);