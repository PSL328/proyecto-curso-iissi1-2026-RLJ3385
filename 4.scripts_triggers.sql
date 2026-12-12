DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_log_valido
BEFORE INSERT ON logs
FOR EACH ROW
BEGIN
    DECLARE vPeliculaEstrenada DATE;
    DECLARE vNumLogs INT;

    SELECT fechaEstreno INTO vPeliculaEstrenada 
    FROM peliculas p
    WHERE p.peliculaId = NEW.peliculaId;

    
    SET vNumLogs= (SELECT COUNT(*) 
        FROM logs l 
        WHERE NEW.clienteId = l.clienteId 
            AND NEW.peliculaId = l.peliculaId
            AND l.fechaHora < NEW.fechaHora
    );

    IF(NEW.fechaHora > NOW()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'La fecha del log no puede ser posterior al momento actual.';
    ELSEIF(DATE(NEW.fechaHora) < vPeliculaEstrenada) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'No se puede registrar un log de una película antes de su estreno.';
    ELSEIF(vNumLogs > 0) THEN
        SET NEW.esRewatch= TRUE;
    ELSE
        SET NEW.esRewatch= FALSE;
    END IF;
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_like_log_valido
BEFORE INSERT ON likesLogs
FOR EACH ROW
BEGIN
    DECLARE vOwnerLog INT;
    DECLARE vTimeLog DATETIME;

    SELECT clienteId INTO vOwnerLog
    FROM logs
    WHERE logId = NEW.logId;

    SELECT fechaHora INTO vTimeLog
    FROM logs
    WHERE logId = NEW.logId;

    IF(vOwnerLog = NEW.clienteId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'Un cliente no puede dar like a sus propios logs.';
    ELSEIF(DATE(vTimeLog) > NEW.fecha) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'La fecha del like no puede ser anterior a la del log.';
    ELSEIF(NEW.fecha > CURDATE()) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'La fecha del like no puede ser posterior a la fecha actual.';
    END IF;
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_cliente_no_admin
BEFORE INSERT ON clientes
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT * FROM administradores a WHERE a.usuarioId = NEW.usuarioId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'Un administrador no puede ser también cliente.';
    END IF;
END //
DELIMITER ;


DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_admin_no_cliente
BEFORE INSERT ON administradores
FOR EACH ROW
BEGIN
    IF EXISTS (SELECT * FROM clientes c WHERE c.usuarioId = NEW.usuarioId) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT= 'Un cliente no puede ser también administrador.';
    END IF;
END //
DELIMITER ;

DELIMITER //
CREATE OR REPLACE TRIGGER asegurar_privacidad_like
BEFORE INSERT ON likesLogs
FOR EACH ROW
BEGIN
    DECLARE vLogPrivado BOOLEAN;
    DECLARE vClienteFollow BOOLEAN;

    SELECT esPrivado INTO vLogPrivado
    FROM clientes c
    JOIN logs l ON c.usuarioId = l.clienteId
    WHERE NEW.logId = l.logId;

    SET vClienteFollow = EXISTS (SELECT * FROM seguimientos s
    WHERE NEW.clienteId = s.seguidorId AND s.seguidoId IN (
        SELECT l.clienteId
        FROM logs l
        WHERE l.logId = NEW.logId
    ));

    IF(vLogPrivado AND NOT vClienteFollow) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'No se puede dar like a un log de un perfil privado al que no sigues.';
    END IF;
END //
DELIMITER ;