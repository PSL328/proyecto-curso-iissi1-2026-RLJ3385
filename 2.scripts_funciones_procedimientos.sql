-- FUNCIONES:

-- Devuelve el número de clientes:
DELIMITER //
CREATE OR REPLACE FUNCTION fNumeroClientes()
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM clientes
    );
END //
DELIMITER ;

-- Valoración media de una película:
DELIMITER //
CREATE OR REPLACE FUNCTION fValoracionMedia(p_peliculaId INT)
RETURNS DECIMAL(3,2)
READS SQL DATA
BEGIN
    RETURN (
        SELECT AVG(l.valoracion)
        FROM logs l
        WHERE l.peliculaId = p_peliculaId
    );
END //
DELIMITER ;

-- Número de logs de un cliente:
DELIMITER //
CREATE OR REPLACE FUNCTION fNumLogsCliente(p_clienteId INT)
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM logs l
        WHERE l.clienteId = p_clienteId
    );
END //
DELIMITER ;

-- Número de seguidores de un cliente:
DELIMITER //
CREATE OR REPLACE FUNCTION fNumSeguidores(p_clienteId INT)
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM seguimientos s
        WHERE s.seguidoId = p_clienteId
    );
END //
DELIMITER ;

-- Número de likes de un log:
DELIMITER //
CREATE OR REPLACE FUNCTION fNumLikesLog(p_logId INT)
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (
        SELECT COUNT(*)
        FROM likesLogs ll
        WHERE ll.logId = p_logId
    );
END //
DELIMITER ;

-- Comprobar si un perfil es visible para un usuario:
DELIMITER //
CREATE OR REPLACE FUNCTION fEsPerfilVisible(p_clienteId INT, p_usuarioId INT)
RETURNS BOOLEAN
READS SQL DATA
BEGIN
    RETURN (
        p_clienteId = p_usuarioId
        OR EXISTS (
            SELECT *
            FROM administradores a
            WHERE a.usuarioId = p_usuarioId
        )
        OR EXISTS (
            SELECT *
            FROM clientes c
            WHERE c.usuarioId = p_clienteId
                AND c.esPrivado = FALSE
        )
    );
END //
DELIMITER ;

-- Calcular edad de un profesional:
DELIMITER //
CREATE OR REPLACE FUNCTION fEdadProfesional(p_profesionalId INT)
RETURNS INT
READS SQL DATA
BEGIN
    RETURN (
        SELECT TIMESTAMPDIFF(YEAR, pr.fechaNacimiento, CURDATE())
        FROM profesionales pr
        WHERE pr.profesionalId = p_profesionalId
    );
END //
DELIMITER ;

-- PROCEDIMIENTOS:

-- Registrar cliente:
DELIMITER //
CREATE OR REPLACE PROCEDURE pRegistrarCliente(
    IN p_nombreUsuario VARCHAR(50),
    IN p_correo VARCHAR(100),
    IN p_contrasena VARCHAR(200),
    IN p_esPrivado BOOLEAN
)
BEGIN
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO usuarios (nombreUsuario, correo, contrasena)
        VALUES (p_nombreUsuario, p_correo, SHA2(p_contrasena, 256));

        INSERT INTO clientes (usuarioId, esPrivado)
        VALUES (LAST_INSERT_ID(), p_esPrivado);
    COMMIT;
END //
DELIMITER ;

-- Crear película con su primera participación:
DELIMITER //
CREATE OR REPLACE PROCEDURE pCrearPelicula(
    IN p_titulo VARCHAR(100),
    IN p_fechaEstreno DATE,
    IN p_duracion INT,
    IN p_sinopsis VARCHAR(200),
    IN p_profesionalId INT,
    IN p_funcion VARCHAR(50),
    IN p_personaje VARCHAR(100)
)
BEGIN
    DECLARE vPeliculaId INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
        INSERT INTO peliculas (titulo, fechaEstreno, duracion, sinopsis)
        VALUES (p_titulo, p_fechaEstreno, p_duracion, p_sinopsis);

        SET vPeliculaId = LAST_INSERT_ID();

        INSERT INTO participaciones (peliculaId, profesionalId, funcion, personaje)
        VALUES (vPeliculaId, p_profesionalId, p_funcion, p_personaje);
    COMMIT;
END //
DELIMITER ;

-- Moderar comentario de un log:
DELIMITER //
CREATE OR REPLACE PROCEDURE pModerarComentario(
    IN p_adminId INT,
    IN p_logId INT
)
BEGIN
    IF NOT EXISTS (SELECT * FROM administradores a WHERE a.usuarioId = p_adminId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo un administrador puede moderar comentarios.';
    ELSEIF NOT EXISTS (SELECT * FROM logs l WHERE l.logId = p_logId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El log indicado no existe.';
    END IF;

    UPDATE logs
    SET comentario = NULL
    WHERE logId = p_logId;
END //
DELIMITER ;

-- Añadir película a una lista:
DELIMITER //
CREATE OR REPLACE PROCEDURE pAnadirPeliculaLista(
    IN p_clienteId INT,
    IN p_listaId INT,
    IN p_peliculaId INT
)
BEGIN
    DECLARE vDueno INT;
    DECLARE vPosicion INT;

    SET vDueno = (
        SELECT l.clienteId
        FROM listas l
        WHERE l.listaId = p_listaId
    );

    IF vDueno IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La lista indicada no existe.';
    ELSEIF vDueno <> p_clienteId THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Solo el dueño de la lista puede añadir películas.';
    END IF;

    SET vPosicion = (
        SELECT COALESCE(MAX(lp.posicion), 0) + 1
        FROM listasPeliculas lp
        WHERE lp.listaId = p_listaId
    );

    INSERT INTO listasPeliculas (listaId, peliculaId, posicion)
    VALUES (p_listaId, p_peliculaId, vPosicion);
END //
DELIMITER ;

-- Añadir película favorita:
DELIMITER //
CREATE OR REPLACE PROCEDURE pAnadirFavorita(
    IN p_clienteId INT,
    IN p_peliculaId INT
)
BEGIN
    DECLARE vPosicion INT;

    IF EXISTS (
        SELECT *
        FROM favoritas f
        WHERE f.clienteId = p_clienteId
            AND f.peliculaId = p_peliculaId
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Esa película ya está entre las favoritas del cliente.';
    END IF;

    SET vPosicion = (
        SELECT MIN(pos.n)
        FROM (
            SELECT 1 AS n UNION ALL
            SELECT 2 UNION ALL
            SELECT 3 UNION ALL
            SELECT 4
        ) pos
        WHERE pos.n NOT IN (
            SELECT f.posicion
            FROM favoritas f
            WHERE f.clienteId = p_clienteId
        )
    );

    IF vPosicion IS NULL THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'El cliente ya tiene 4 películas favoritas. Debe retirar una antes de añadir otra.';
    END IF;

    INSERT INTO favoritas (clienteId, peliculaId, posicion)
    VALUES (p_clienteId, p_peliculaId, vPosicion);
END //
DELIMITER ;

DELIMITER //
CREATE OR REPLACE FUNCTION fNivelCliente(p_clienteId INT) RETURNS VARCHAR(20)
BEGIN
    DECLARE logsRegistrado INT;
    DECLARE sequidores INT;
    DECLARE likesRecibido INT;

    IF(NOT EXISTS (SELECT * FROM clientes c WHERE c.usuarioId = p_clienteId)) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'El cliente indicado no existe.';
    END IF;

    SET logsRegistrado = (
        SELECT COUNT(l.logId)
        FROM logs l
        WHERE l.clienteId = p_clienteId
    );

    SET sequidores = (
        SELECT COUNT(s.seguidorId)*2
        FROM seguimientos s
        WHERE s.seguidoId = p_clienteId
    );

    SET likesRecibido = (
        SELECT COUNT(lk.likeLogId) * 3
        FROM likesLogs lk
        JOIN logs l ON lk.logId = l.logId
        WHERE l.clienteId = p_clienteId
    );

    IF (logsRegistrado + sequidores + likesRecibido >= 16) THEN
        RETURN 'Leyenda';
    ELSEIF (logsRegistrado + sequidores + likesRecibido >= 10) THEN
        RETURN 'Crítico';
    ELSEIF (logsRegistrado + sequidores + likesRecibido >= 2) THEN
        RETURN 'Aficionado';
    ELSE
        RETURN 'Novato';
    END IF;
END //
DELIMITER ;