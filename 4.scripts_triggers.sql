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
