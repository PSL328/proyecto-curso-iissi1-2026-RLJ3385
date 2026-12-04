DROP TABLE IF EXISTS seguimientos;
DROP TABLE IF EXISTS likesPeliculas;
DROP TABLE IF EXISTS likesLogs;
DROP TABLE IF EXISTS porVer;
DROP TABLE IF EXISTS favoritas;
DROP TABLE IF EXISTS listasPeliculas;
DROP TABLE IF EXISTS peliculasTags;
DROP TABLE IF EXISTS participaciones;
DROP TABLE IF EXISTS logs;
DROP TABLE IF EXISTS listas;
DROP TABLE IF EXISTS tags;
DROP TABLE IF EXISTS profesionales;
DROP TABLE IF EXISTS peliculas;
DROP TABLE IF EXISTS administradores;
DROP TABLE IF EXISTS clientes;
DROP TABLE IF EXISTS usuarios;

CREATE TABLE usuarios(
    usuarioId INT PRIMARY KEY AUTO_INCREMENT,
    nombreUsuario VARCHAR(50) UNIQUE NOT NULL,
    correo VARCHAR(100) UNIQUE NOT NULL,
    contrasena VARCHAR(200) NOT NULL
);

CREATE TABLE clientes(
    usuarioId INT PRIMARY KEY,
    esPrivado BOOLEAN NOT NULL,
    FOREIGN KEY (usuarioId) REFERENCES usuarios(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE administradores(
    usuarioId INT PRIMARY KEY,
    FOREIGN KEY (usuarioId) REFERENCES usuarios(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE peliculas(
    peliculaId INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(100) NOT NULL,
    fechaEstreno DATE NOT NULL,
    duracion INT NOT NULL,
    sinopsis VARCHAR(200) NOT NULL,
    CHECK (duracion > 0)
);

CREATE TABLE profesionales(
    profesionalId INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(100) NOT NULL,
    nacionalidad VARCHAR(100) NOT NULL,
    fechaNacimiento DATE NOT NULL
);

CREATE TABLE tags(
    tagId INT PRIMARY KEY AUTO_INCREMENT,
    nombre VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE listas(
    listaId INT PRIMARY KEY AUTO_INCREMENT,
    clienteId INT NOT NULL,
    nombre VARCHAR(50) NOT NULL,
    descripcion VARCHAR(200),
    esPrivada BOOLEAN NOT NULL,
    FOREIGN KEY (clienteId) REFERENCES clientes(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE
);

CREATE TABLE logs(
    logId INT PRIMARY KEY AUTO_INCREMENT,
    clienteId INT NOT NULL,
    peliculaId INT NOT NULL,
    fechaHora DATETIME NOT NULL,
    valoracion DECIMAL(2,1),
    comentario TEXT,
    esRewatch BOOLEAN NOT NULL DEFAULT FALSE,
    FOREIGN KEY (clienteId) REFERENCES clientes(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (peliculaId) REFERENCES peliculas(peliculaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    CHECK (valoracion*2 = FLOOR(valoracion*2) AND valoracion BETWEEN 0.5 AND 5)
);

CREATE TABLE participaciones(
    participacionId INT PRIMARY KEY AUTO_INCREMENT,
    peliculaId INT NOT NULL,
    profesionalId INT NOT NULL,
    funcion VARCHAR(50) NOT NULL,
    personaje VARCHAR(100),
    FOREIGN KEY (peliculaId) REFERENCES peliculas(peliculaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (profesionalId) REFERENCES profesionales(profesionalId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (peliculaId, profesionalId, funcion)
);

CREATE TABLE peliculasTags(
    peliculaTagId INT PRIMARY KEY AUTO_INCREMENT,
    peliculaId INT NOT NULL,
    tagId INT NOT NULL,
    FOREIGN KEY (peliculaId) REFERENCES peliculas(peliculaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (tagId) REFERENCES tags(tagId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (peliculaId, tagId)
);

CREATE TABLE listasPeliculas(
    listaPeliculaId INT PRIMARY KEY AUTO_INCREMENT,
    listaId INT NOT NULL,
    peliculaId INT NOT NULL,
    posicion INT NOT NULL,
    FOREIGN KEY (listaId) REFERENCES listas(listaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (peliculaId) REFERENCES peliculas(peliculaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (listaId, peliculaId),
    UNIQUE (listaId, posicion),
    CHECK (posicion > 0)
);

CREATE TABLE favoritas(
    favoritaId INT PRIMARY KEY AUTO_INCREMENT,
    clienteId INT NOT NULL,
    peliculaId INT NOT NULL,
    posicion INT NOT NULL,
    FOREIGN KEY (clienteId) REFERENCES clientes(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (peliculaId) REFERENCES peliculas(peliculaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (clienteId, peliculaId),
    UNIQUE (clienteId, posicion),
    CHECK (posicion BETWEEN 1 AND 4)
);

CREATE TABLE porVer(
    porVerId INT PRIMARY KEY AUTO_INCREMENT,
    clienteId INT NOT NULL,
    peliculaId INT NOT NULL,
    fechaAnadida DATE NOT NULL,
    prioridad INT NOT NULL,
    notas VARCHAR(200),
    FOREIGN KEY (clienteId) REFERENCES clientes(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (peliculaId) REFERENCES peliculas(peliculaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (clienteId, peliculaId),
    CHECK (prioridad > 0)
);

CREATE TABLE likesLogs(
    likeLogId INT PRIMARY KEY AUTO_INCREMENT,
    clienteId INT NOT NULL,
    logId INT NOT NULL,
    fecha DATE NOT NULL,
    FOREIGN KEY (clienteId) REFERENCES clientes(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (logId) REFERENCES logs(logId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (clienteId, logId)
);

CREATE TABLE likesPeliculas(
    likePeliculaId INT PRIMARY KEY AUTO_INCREMENT,
    clienteId INT NOT NULL,
    peliculaId INT NOT NULL,
    fecha DATE NOT NULL,
    FOREIGN KEY (clienteId) REFERENCES clientes(usuarioId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    FOREIGN KEY (peliculaId) REFERENCES peliculas(peliculaId)
        ON UPDATE CASCADE
        ON DELETE CASCADE,
    UNIQUE (clienteId, peliculaId)
);

CREATE TABLE seguimientos(
    seguimientoId INT PRIMARY KEY AUTO_INCREMENT,
    seguidorId INT NOT NULL,
    seguidoId INT NOT NULL,
    fecha DATE NOT NULL,
    FOREIGN KEY (seguidorId) REFERENCES clientes(usuarioId)
        ON DELETE CASCADE,
    FOREIGN KEY (seguidoId) REFERENCES clientes(usuarioId)
        ON DELETE CASCADE,
    UNIQUE (seguidorId, seguidoId),
    CHECK (seguidorId <> seguidoId)
);
