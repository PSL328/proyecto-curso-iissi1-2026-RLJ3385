-- Consultas:

-- Ficha completa de una película
SELECT p.peliculaId,
       p.titulo,
       p.fechaEstreno,
       p.duracion,
       p.sinopsis,
       (SELECT GROUP_CONCAT(t.nombre ORDER BY t.nombre SEPARATOR ', ')
        FROM peliculasTags pt
        JOIN tags t ON t.tagId = pt.tagId
        WHERE pt.peliculaId = p.peliculaId) AS tags,
       fValoracionMedia(p.peliculaId) AS valoracionMedia,
       (SELECT COUNT(*)
        FROM logs l
        WHERE l.peliculaId = p.peliculaId) AS numLogs
FROM peliculas p
WHERE p.peliculaId = 1;

-- Películas mejor valoradas
SELECT p.titulo,
       ROUND(AVG(l.valoracion), 2) AS valoracionMedia,
       COUNT(l.valoracion) AS numValoraciones
FROM peliculas p
JOIN logs l ON l.peliculaId = p.peliculaId
GROUP BY p.peliculaId, p.titulo
HAVING COUNT(l.valoracion) >= 2
ORDER BY valoracionMedia DESC;

-- Logs de una película visibles para un usuario
SELECT u.nombreUsuario,
       l.fechaHora,
       l.valoracion,
       l.comentario,
       l.esRewatch,
       fNumLikesLog(l.logId) AS numLikes
FROM logs l
JOIN usuarios u ON u.usuarioId = l.clienteId
WHERE l.peliculaId = 5
    AND fEsPerfilVisible(l.clienteId, 5)
ORDER BY l.fechaHora DESC;

-- Watchlist de un cliente
SELECT p.titulo,
       pv.prioridad,
       pv.fechaAnadida,
       pv.notas
FROM porVer pv
JOIN peliculas p ON p.peliculaId = pv.peliculaId
WHERE pv.clienteId = 3
ORDER BY pv.prioridad ASC, pv.fechaAnadida ASC;

-- Películas de una lista pública
SELECT l.nombre AS lista,
       u.nombreUsuario AS autor,
       lp.posicion,
       p.titulo
FROM listas l
JOIN usuarios u ON u.usuarioId = l.clienteId
JOIN listasPeliculas lp ON lp.listaId = l.listaId
JOIN peliculas p ON p.peliculaId = lp.peliculaId
WHERE l.listaId = 1
    AND l.esPrivada = FALSE
ORDER BY lp.posicion ASC;

-- Filmografía de un profesional
SELECT pr.nombre,
       pa.funcion,
       p.titulo,
       YEAR(p.fechaEstreno) AS anio
FROM participaciones pa
JOIN profesionales pr ON pr.profesionalId = pa.profesionalId
JOIN peliculas p ON p.peliculaId = pa.peliculaId
WHERE pa.profesionalId = 6
ORDER BY pa.funcion ASC, p.fechaEstreno ASC;

-- Reparto de una película
SELECT pr.nombre,
       pa.funcion,
       pa.personaje
FROM participaciones pa
JOIN profesionales pr ON pr.profesionalId = pa.profesionalId
WHERE pa.peliculaId = 6
ORDER BY pa.funcion ASC, pr.nombre ASC;

-- Actividad de los clientes a los que sigue un cliente
SELECT u.nombreUsuario,
       p.titulo,
       l.fechaHora,
       l.valoracion,
       l.comentario
FROM seguimientos s
JOIN clientes c ON c.usuarioId = s.seguidoId
JOIN usuarios u ON u.usuarioId = s.seguidoId
JOIN logs l ON l.clienteId = s.seguidoId
JOIN peliculas p ON p.peliculaId = l.peliculaId
WHERE s.seguidorId = 3
    AND c.esPrivado = FALSE
ORDER BY l.fechaHora DESC;

-- Número de películas por tag
SELECT t.nombre AS tag,
       COUNT(pt.peliculaId) AS numPeliculas
FROM tags t
LEFT JOIN peliculasTags pt ON pt.tagId = t.tagId
GROUP BY t.tagId, t.nombre
ORDER BY numPeliculas DESC, t.nombre ASC;

-- Películas sin ningún log
SELECT p.peliculaId,
       p.titulo,
       p.fechaEstreno
FROM peliculas p
LEFT JOIN logs l ON l.peliculaId = p.peliculaId
WHERE l.logId IS NULL;

-- Devuelva, para cada cliente con al menos 2 logs en 2024
SELECT u.Ok nombreUsuario, COUNT(l.logId) AS numeroLogs, ROUND(SUM(p.duracion)/ 60, 1) AS horasVistas, SUM(l.esRewatch) AS numeroRewatch,
CASE WHEN SUM(p.duracion) >=450 THEN 'Cinéfilo' WHEN SUM(p.duracion) >= 330 THEN 'Habitual' ELSE 'Ocasional' END AS tipoEspectador,
ROUND(AVG(l.valoracion), 2) AS valoracionMedia
FROM usuarios u 
JOIN logs l ON l.clienteId = u.usuarioId
JOIN peliculas p ON l.peliculaId = p.peliculaId
WHERE YEAR(l.fechaHora) = 2024
GROUP BY u.usuarioId, u.nombreUsuario
HAVING numeroLogs >= 2
ORDER BY horasVistas DESC;


-- Cursor: resumen de logs y seguidores de cada cliente
DELIMITER //
CREATE OR REPLACE PROCEDURE pResumenClientes()
BEGIN
    DECLARE vFin BOOLEAN DEFAULT FALSE;
    DECLARE vClienteId INT;
    DECLARE vNombreUsuario VARCHAR(50);

    DECLARE cClientes CURSOR FOR
        SELECT c.usuarioId, u.nombreUsuario
        FROM clientes c
        JOIN usuarios u ON u.usuarioId = c.usuarioId;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET vFin = TRUE;

    CREATE OR REPLACE TEMPORARY TABLE tResumenClientes (
        clienteId INT,
        nombreUsuario VARCHAR(50),
        numLogs INT,
        numSeguidores INT
    );

    OPEN cClientes;

    bucle: LOOP
        FETCH cClientes INTO vClienteId, vNombreUsuario;
        IF vFin THEN
            LEAVE bucle;
        END IF;

        INSERT INTO tResumenClientes (clienteId, nombreUsuario, numLogs, numSeguidores)
        VALUES (vClienteId, vNombreUsuario, fNumLogsCliente(vClienteId), fNumSeguidores(vClienteId));
    END LOOP;

    CLOSE cClientes;

    SELECT *
    FROM tResumenClientes
    ORDER BY numLogs DESC, numSeguidores DESC;
END //
DELIMITER ;

CALL pResumenClientes();
