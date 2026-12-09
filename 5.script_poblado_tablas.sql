-- 1. INSERTS EN TABLA USUARIOS
INSERT INTO usuarios (usuarioId, nombreUsuario, correo, contrasena) VALUES
(1, 'admin_lucia',   'lucia.admin@filmus.com',  SHA2('AdminLucia2025', 256)),
(2, 'admin_pablo',   'pablo.admin@filmus.com',  SHA2('AdminPablo2025', 256)),
(3, 'cinefila_ana',  'ana.garcia@gmail.com',    SHA2('anaCine88', 256)),
(4, 'jose_movies',   'jose.ruiz@hotmail.com',   SHA2('joseM_1234', 256)),
(5, 'marta_cine',    'marta.lopez@gmail.com',   SHA2('martita2001', 256)),
(6, 'dani_films',    'daniel.mora@outlook.com', SHA2('dfilms_99', 256)),
(7, 'elena_noir',    'elena.sanz@gmail.com',    SHA2('noirLover7', 256)),
(8, 'rober_popcorn', 'roberto.gil@yahoo.es',    SHA2('palomitas22', 256));

-- 2. INSERTS EN TABLA CLIENTES
INSERT INTO clientes (usuarioId, esPrivado) VALUES
(3, FALSE),
(4, FALSE),
(5, TRUE),
(6, FALSE),
(7, FALSE),
(8, TRUE);

-- 3. INSERTS EN TABLA ADMINISTRADORES
INSERT INTO administradores (usuarioId) VALUES
(1),
(2);

-- 4. INSERTS EN TABLA PELICULAS
INSERT INTO peliculas (peliculaId, titulo, fechaEstreno, duracion, sinopsis) VALUES
(1, 'El Padrino', '1972-03-24', 175,
 'El patriarca de una familia mafiosa de Nueva York cede poco a poco el control de su imperio a su hijo menor, que no quería formar parte de él.'),
(2, 'Pulp Fiction', '1994-10-14', 154,
 'Varias historias de criminales de Los Ángeles se cruzan de forma desordenada: dos sicarios, un boxeador, un gánster y su mujer.'),
(3, 'El laberinto del fauno', '2006-10-11', 118,
 'En la España de 1944, una niña que vive con su padrastro, un capitán franquista, descubre un mundo fantástico guiado por un fauno.'),
(4, 'Parásitos', '2019-05-30', 132,
 'Una familia pobre de Seúl se infiltra poco a poco en la vida de una familia rica, hasta que un secreto escondido en la casa lo cambia todo.'),
(5, 'Origen', '2010-07-16', 148,
 'Un ladrón especializado en robar secretos dentro de los sueños recibe un último encargo: implantar una idea en la mente de alguien.'),
(6, 'Interstellar', '2014-11-07', 169,
 'Con la Tierra al borde del colapso, un grupo de astronautas atraviesa un agujero de gusano en busca de un nuevo hogar para la humanidad.'),
(7, 'Dune: Parte Dos', '2024-03-01', 166,
 'Paul Atreides se une a los Fremen del planeta Arrakis para vengar a su familia mientras intenta evitar un futuro que solo él puede ver.'),
(8, 'La sociedad de la nieve', '2023-12-15', 144,
 'Basada en hechos reales: los supervivientes de un accidente aéreo en los Andes luchan durante semanas por sobrevivir en condiciones extremas.'),
(9, 'Oppenheimer', '2023-07-21', 180,
 'La historia del físico que dirigió el desarrollo de la bomba atómica y de las consecuencias personales y políticas que tuvo para él.');

-- 5. INSERTS EN TABLA PROFESIONALES
INSERT INTO profesionales (profesionalId, nombre, nacionalidad, fechaNacimiento) VALUES
(1,  'Francis Ford Coppola', 'Estadounidense', '1939-04-07'),
(2,  'Al Pacino',            'Estadounidense', '1940-04-25'),
(3,  'Quentin Tarantino',    'Estadounidense', '1963-03-27'),
(4,  'Guillermo del Toro',   'Mexicana',       '1964-10-09'),
(5,  'Bong Joon-ho',         'Surcoreana',     '1969-09-14'),
(6,  'Christopher Nolan',    'Británica',      '1970-07-30'),
(7,  'Denis Villeneuve',     'Canadiense',     '1967-10-03'),
(8,  'J. A. Bayona',         'Española',       '1975-05-09'),
(9,  'Leonardo DiCaprio',    'Estadounidense', '1974-11-11'),
(10, 'Timothée Chalamet',    'Estadounidense', '1995-12-27'),
(11, 'Matthew McConaughey',  'Estadounidense', '1969-11-04'),
(12, 'Uma Thurman',          'Estadounidense', '1970-04-29');

-- 6. INSERTS EN TABLA TAGS
INSERT INTO tags (tagId, nombre) VALUES
(1, 'Drama'),
(2, 'Crimen'),
(3, 'Ciencia ficción'),
(4, 'Fantasía'),
(5, 'Thriller'),
(6, 'Supervivencia');

-- 7. INSERTS EN TABLA PARTICIPACIONES
INSERT INTO participaciones (peliculaId, profesionalId, funcion, personaje) VALUES
(1, 1,  'Director',  NULL),
(1, 1,  'Guionista', NULL),
(1, 2,  'Actor',     'Michael Corleone'),
(2, 3,  'Director',  NULL),
(2, 3,  'Guionista', NULL),
(2, 12, 'Actriz',    'Mia Wallace'),
(3, 4,  'Director',  NULL),
(3, 4,  'Guionista', NULL),
(4, 5,  'Director',  NULL),
(4, 5,  'Guionista', NULL),
(5, 6,  'Director',  NULL),
(5, 6,  'Guionista', NULL),
(5, 9,  'Actor',     'Dom Cobb'),
(6, 6,  'Director',  NULL),
(6, 6,  'Guionista', NULL),
(6, 11, 'Actor',     'Cooper'),
(7, 7,  'Director',  NULL),
(7, 7,  'Guionista', NULL),
(7, 10, 'Actor',     'Paul Atreides'),
(8, 8,  'Director',  NULL),
(8, 8,  'Guionista', NULL),
(9, 6,  'Director',  NULL),
(9, 6,  'Guionista', NULL);

-- 8. INSERTS EN TABLA PELICULASTAGS
INSERT INTO peliculasTags (peliculaId, tagId) VALUES
(1, 1), (1, 2),
(2, 2), (2, 5),
(3, 1), (3, 4),
(4, 1), (4, 5),
(5, 3), (5, 5),
(6, 1), (6, 3),
(7, 3),
(8, 1), (8, 6),
(9, 1);

-- 9. INSERTS EN TABLA LISTAS
INSERT INTO listas (listaId, clienteId, nombre, descripcion, esPrivada) VALUES
(1, 3, 'Clásicos imprescindibles', 'Películas que todo cinéfilo debería ver', FALSE),
(2, 4, 'Para pensar',              'Películas que te dejan dándole vueltas',  FALSE),
(3, 5, 'Mis guilty pleasures',     NULL,                                      TRUE),
(4, 6, 'Ciencia ficción top',      'Mi ranking personal del género',          FALSE);

-- 10. INSERTS EN TABLA LISTASPELICULAS
INSERT INTO listasPeliculas (listaId, peliculaId, posicion) VALUES
(1, 1, 1), (1, 2, 2), (1, 3, 3),
(2, 5, 1), (2, 4, 2), (2, 6, 3),
(3, 2, 1),
(4, 6, 1), (4, 7, 2), (4, 5, 3);

-- 11. INSERTS EN TABLA LOGS
INSERT INTO logs (logId, clienteId, peliculaId, fechaHora, valoracion, comentario) VALUES
(1,  3, 1, '2024-01-14 22:10:00', 5.0, 'Una obra maestra. Cada escena está medida al milímetro.'),
(2,  3, 5, '2024-02-03 21:00:00', 4.5, 'Hay que verla con atención, pero merece la pena.'),
(3,  4, 2, '2024-02-10 23:15:00', 4.5, 'Los diálogos son lo mejor. Me encanta el orden desordenado.'),
(4,  4, 4, '2024-03-02 20:30:00', 5.0, 'El giro de la segunda mitad me dejó sin palabras.'),
(5,  5, 3, '2024-03-20 19:45:00', 4.0, NULL),
(6,  6, 7, '2024-03-10 18:00:00', 4.5, 'Visualmente espectacular. El sonido en el cine es otro nivel.'),
(7,  6, 6, '2024-04-05 22:00:00', 3.5, 'Buena, aunque el final se me hizo algo largo.'),
(8,  7, 8, '2024-01-20 21:30:00', 4.0, 'Muy dura de ver, pero está contada con mucho respeto.'),
(9,  7, 1, '2024-05-11 22:00:00', 4.5, NULL),
(10, 3, 1, '2025-01-14 22:30:00', 5.0, 'Segunda vez y descubro detalles nuevos.'),
(11, 8, 5, '2024-06-01 23:00:00', NULL, 'Me perdí un poco con tantos niveles de sueño.'),
(12, 6, 7, '2025-02-01 20:00:00', 5.0, 'Al volver a verla me ha gustado todavía más.'),
(13, 4, 6, '2024-07-07 21:00:00', 4.0, 'La banda sonora hace la mitad del trabajo.'),
(14, 3, 4, '2024-08-15 22:00:00', 4.5, NULL);

-- 12. INSERTS EN TABLA LIKESLOGS
INSERT INTO likesLogs (clienteId, logId, fecha) VALUES
(4, 1,  '2024-01-15'),
(6, 1,  '2024-01-20'),
(5, 3,  '2024-02-11'),
(3, 4,  '2024-03-03'),
(6, 4,  '2024-03-05'),
(7, 6,  '2024-03-11'),
(3, 12, '2025-02-02');

-- 13. INSERTS EN TABLA LIKESPELICULAS
INSERT INTO likesPeliculas (clienteId, peliculaId, fecha) VALUES
(3, 1, '2024-01-14'),
(3, 4, '2024-08-15'),
(4, 4, '2024-03-02'),
(6, 7, '2024-03-10'),
(7, 8, '2024-01-20');

-- 14. INSERTS EN TABLA FAVORITAS
INSERT INTO favoritas (clienteId, peliculaId, posicion) VALUES
(3, 1, 1),
(3, 4, 2),
(3, 5, 3),
(3, 2, 4),
(6, 7, 1),
(6, 6, 2),
(7, 8, 1);

-- 15. INSERTS EN TABLA PORVER
INSERT INTO porVer (clienteId, peliculaId, fechaAnadida, prioridad, notas) VALUES
(3, 9, '2024-09-01', 1, 'Verla en versión original'),
(3, 6, '2024-09-02', 2, NULL),
(4, 7, '2024-04-01', 1, NULL),
(6, 9, '2024-08-10', 1, 'En cine si la reponen'),
(8, 1, '2024-05-21', 1, NULL),
(8, 3, '2024-05-22', 2, NULL);

-- 16. INSERTS EN TABLA SEGUIMIENTOS
INSERT INTO seguimientos (seguidorId, seguidoId, fecha) VALUES
(3, 4, '2024-01-10'),
(4, 3, '2024-01-11'),
(5, 3, '2024-02-01'),
(6, 3, '2024-02-15'),
(3, 6, '2024-03-12'),
(7, 4, '2024-04-01'),
(8, 6, '2024-05-20');
