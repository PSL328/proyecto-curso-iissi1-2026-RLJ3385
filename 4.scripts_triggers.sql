-- Validar un log nuevo y marcar el rewatch (R.N.03, R.N.04):
DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_log_valido
BEFORE INSERT ON logs
FOR EACH ROW
BEGIN
    DECLARE vFechaEstreno DATE;
    DECLARE vNumLogsAnteriores INT;

    SET vFechaEstreno = (
        SELECT p.fechaEstreno
        FROM peliculas p
        WHERE p.peliculaId = NEW.peliculaId
    );

    SET vNumLogsAnteriores = (
        SELECT COUNT(*)
        FROM logs l
        WHERE l.clienteId = NEW.clienteId
            AND l.peliculaId = NEW.peliculaId
            AND l.fechaHora < NEW.fechaHora
    );

    IF (NEW.fechaHora > NOW()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha del log no puede ser posterior al momento actual.';
    ELSEIF (DATE(NEW.fechaHora) < vFechaEstreno) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede registrar un log de una película antes de su estreno.';
    END IF;

    SET NEW.esRewatch = (vNumLogsAnteriores > 0);
END //
DELIMITER ;


-- Validar un log modificado y recalcular el rewatch (R.N.03, R.N.04):
DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_log_valido_actualizado
BEFORE UPDATE ON logs
FOR EACH ROW
BEGIN
    DECLARE vFechaEstreno DATE;
    DECLARE vNumLogsAnteriores INT;

    SET vFechaEstreno = (
        SELECT p.fechaEstreno
        FROM peliculas p
        WHERE p.peliculaId = NEW.peliculaId
    );

    SET vNumLogsAnteriores = (
        SELECT COUNT(*)
        FROM logs l
        WHERE l.clienteId = NEW.clienteId
            AND l.peliculaId = NEW.peliculaId
            AND l.fechaHora < NEW.fechaHora
            AND l.logId <> NEW.logId
    );

    IF (NEW.fechaHora > NOW()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha del log no puede ser posterior al momento actual.';
    ELSEIF (DATE(NEW.fechaHora) < vFechaEstreno) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede registrar un log de una película antes de su estreno.';
    END IF;

    SET NEW.esRewatch = (vNumLogsAnteriores > 0);
END //
DELIMITER ;


-- Impedir likes a logs propios y likes con fechas incoherentes (R.N.07):
DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_like_log_valido
BEFORE INSERT ON likesLogs
FOR EACH ROW
BEGIN
    DECLARE vAutorLog INT;
    DECLARE vFechaLog DATETIME;

    SELECT l.clienteId, l.fechaHora
    INTO vAutorLog, vFechaLog
    FROM logs l
    WHERE l.logId = NEW.logId;

    IF (vAutorLog = NEW.clienteId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Un cliente no puede dar like a sus propios logs.';
    ELSEIF (NEW.fecha < DATE(vFechaLog)) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha del like no puede ser anterior a la del log.';
    ELSEIF (NEW.fecha > CURDATE()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'La fecha del like no puede ser posterior a la fecha actual.';
    END IF;
END //
DELIMITER ;


-- Impedir likes a logs de perfiles privados (R.N.09):
DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_privacidad_like
BEFORE INSERT ON likesLogs
FOR EACH ROW
BEGIN
    IF EXISTS (
        SELECT *
        FROM logs l
        JOIN clientes c ON c.usuarioId = l.clienteId
        WHERE l.logId = NEW.logId
            AND c.esPrivado = TRUE
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede dar like a un log de un perfil privado.';
    END IF;
END //
DELIMITER ;


-- Impedir que un administrador sea también cliente (jerarquía {disjunta}):
DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_cliente_no_admin
BEFORE INSERT ON clientes
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT * FROM administradores a WHERE a.usuarioId = NEW.usuarioId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Un administrador no puede ser también cliente.';
    END IF;
END //
DELIMITER ;


-- Impedir que un cliente sea también administrador (jerarquía {disjunta}):
DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_admin_no_cliente
BEFORE INSERT ON administradores
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT * FROM clientes c WHERE c.usuarioId = NEW.usuarioId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Un cliente no puede ser también administrador.';
    END IF;
END //
DELIMITER ;
